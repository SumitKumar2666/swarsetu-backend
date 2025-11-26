import {
  ConnectedSocket,
  MessageBody,
  OnGatewayConnection,
  OnGatewayDisconnect,
  OnGatewayInit,
  SubscribeMessage,
  WebSocketGateway,
  WebSocketServer,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';
import { Logger, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { UserService } from '../../user/user.service';
import { CallService } from '../../call/call.service';

@WebSocketGateway({
  cors: {
    origin: process.env.FRONTEND_URL?.split(',') || ['http://localhost:3000'],
    credentials: true,
  },
})
export class VoiceGateway implements OnGatewayInit, OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer() server: Server;
  private logger: Logger = new Logger('VoiceGateway');
  private userSockets: Map<string, string> = new Map(); // userId -> socketId

  constructor(
    private jwtService: JwtService,
    private userService: UserService,
    private callService: CallService,
  ) {}

  afterInit() {
    this.logger.log('WebSocket Gateway initialized');
  }

  async handleConnection(client: Socket) {
    try {
      // Authenticate the user from token in handshake
      const token = client.handshake.auth?.token || client.handshake.query?.token;

      if (!token) {
        throw new UnauthorizedException('No token provided');
      }

      const payload = this.jwtService.verify(token);
      const user = await this.userService.findOneById(payload.sub);

      if (!user) {
        throw new UnauthorizedException('User not found');
      }

      // Store user data in socket
      client.data.userId = user._id.toString();
      client.data.username = user.username;
      client.data.email = user.email;

      // Map user to socket
      this.userSockets.set(user._id.toString(), client.id);

      // Join room with user ID
      client.join(user._id.toString());

      // Update user status to online
      await this.userService.updateStatus(user._id.toString(), 'online');

      this.logger.log(`User ${user.username} (${user._id}) connected with socket ${client.id}`);

      // Notify user of successful connection
      client.emit('connected', {
        userId: user._id,
        username: user.username,
        status: 'online',
      });

      // Broadcast user online status to all connected clients
      this.server.emit('user:status', {
        userId: user._id,
        username: user.username,
        status: 'online',
      });
    } catch (error) {
      this.logger.error(`Connection error: ${error.message}`);
      client.emit('error', { message: 'Authentication failed' });
      client.disconnect();
    }
  }

  async handleDisconnect(client: Socket) {
    const userId = client.data.userId;
    const username = client.data.username;

    if (userId) {
      // Remove user socket mapping
      this.userSockets.delete(userId);

      // Update user status to offline
      await this.userService.updateStatus(userId, 'offline');

      this.logger.log(`User ${username} (${userId}) disconnected`);

      // Broadcast user offline status
      this.server.emit('user:status', {
        userId: userId,
        username: username,
        status: 'offline',
      });
    }
  }

  @SubscribeMessage('call')
  async handleCall(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { calleeUsername: string; rtcMessage: any },
  ): Promise<void> {
    try {
      const callerId = client.data.userId;
      const callerUsername = client.data.username;

      // Find callee by username
      const callee = await this.userService.findByUsername(data.calleeUsername);
      if (!callee) {
        client.emit('call:error', { message: 'User not found' });
        return;
      }

      const calleeId = callee._id.toString();
      const calleeSocketId = this.userSockets.get(calleeId);

      if (!calleeSocketId) {
        client.emit('call:error', { message: 'User is offline' });
        return;
      }

      // Get caller and callee info for languages
      const caller = await this.userService.findOneById(callerId);

      // Create call session in database
      const callSession = await this.callService.create({
        callerId: callerId,
        calleeId: calleeId,
        callerLanguage: caller.preferredLanguage,
        calleeLanguage: callee.preferredLanguage,
      });

      // Update user status
      await this.userService.updateStatus(callerId, 'in-call');

      // Emit to callee
      this.server.to(calleeId).emit('newCall', {
        callSessionId: callSession._id,
        callerId: callerId,
        callerUsername: callerUsername,
        rtcMessage: data.rtcMessage,
        callerLanguage: caller.preferredLanguage,
        calleeLanguage: callee.preferredLanguage,
      });

      // Confirm to caller
      client.emit('call:initiated', {
        callSessionId: callSession._id,
        calleeId: calleeId,
        calleeUsername: data.calleeUsername,
      });

      this.logger.log(`Call initiated from ${callerUsername} to ${data.calleeUsername}`);
    } catch (error) {
      this.logger.error(`Error in handleCall: ${error.message}`);
      client.emit('call:error', { message: 'Failed to initiate call' });
    }
  }

  @SubscribeMessage('answerCall')
  async handleAnswerCall(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { callSessionId: string; callerId: string; rtcMessage: any },
  ): Promise<void> {
    try {
      const calleeId = client.data.userId;
      const calleeUsername = client.data.username;

      // Update call session status
      await this.callService.update(data.callSessionId, { status: 'active' });

      // Update user status
      await this.userService.updateStatus(calleeId, 'in-call');

      // Emit to caller
      this.server.to(data.callerId).emit('callAnswered', {
        callSessionId: data.callSessionId,
        calleeId: calleeId,
        calleeUsername: calleeUsername,
        rtcMessage: data.rtcMessage,
      });

      this.logger.log(`Call answered by ${calleeUsername}`);
    } catch (error) {
      this.logger.error(`Error in handleAnswerCall: ${error.message}`);
      client.emit('call:error', { message: 'Failed to answer call' });
    }
  }

  @SubscribeMessage('rejectCall')
  async handleRejectCall(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { callSessionId: string; callerId: string },
  ): Promise<void> {
    try {
      const calleeUsername = client.data.username;

      // Update call session status
      await this.callService.update(data.callSessionId, {
        status: 'rejected',
        endTime: new Date(),
      });

      // Emit to caller
      this.server.to(data.callerId).emit('callRejected', {
        callSessionId: data.callSessionId,
        message: `${calleeUsername} rejected the call`,
      });

      this.logger.log(`Call rejected by ${calleeUsername}`);
    } catch (error) {
      this.logger.error(`Error in handleRejectCall: ${error.message}`);
    }
  }

  @SubscribeMessage('endCall')
  async handleEndCall(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { callSessionId: string; otherUserId: string },
  ): Promise<void> {
    try {
      const userId = client.data.userId;

      // End call session
      await this.callService.endCall(data.callSessionId);

      // Update user status
      await this.userService.updateStatus(userId, 'online');
      if (data.otherUserId) {
        await this.userService.updateStatus(data.otherUserId, 'online');
      }

      // Notify other user
      if (data.otherUserId) {
        this.server.to(data.otherUserId).emit('callEnded', {
          callSessionId: data.callSessionId,
        });
      }

      // Confirm to caller
      client.emit('callEnded', {
        callSessionId: data.callSessionId,
      });

      this.logger.log(`Call ${data.callSessionId} ended`);
    } catch (error) {
      this.logger.error(`Error in handleEndCall: ${error.message}`);
    }
  }

  @SubscribeMessage('ICEcandidate')
  handleICECandidate(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { targetUserId: string; rtcMessage: any },
  ): void {
    // Forward ICE candidate to target user
    this.server.to(data.targetUserId).emit('ICEcandidate', {
      senderId: client.data.userId,
      rtcMessage: data.rtcMessage,
    });
  }

  @SubscribeMessage('translation:chunk')
  async handleTranslationChunk(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: {
      callSessionId: string;
      text: string;
      translatedText: string;
      targetUserId: string
    },
  ): Promise<void> {
    try {
      // Store in call transcript
      await this.callService.addTranscript(data.callSessionId, {
        text: data.text,
        translatedText: data.translatedText,
        speaker: client.data.userId,
      });

      // Forward to other user
      this.server.to(data.targetUserId).emit('translation:chunk', {
        text: data.text,
        translatedText: data.translatedText,
      });
    } catch (error) {
      this.logger.error(`Error in handleTranslationChunk: ${error.message}`);
    }
  }

  @SubscribeMessage('status:update')
  async handleStatusUpdate(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { status: string },
  ): Promise<void> {
    try {
      const userId = client.data.userId;
      const username = client.data.username;

      await this.userService.updateStatus(userId, data.status);

      // Broadcast status update
      this.server.emit('user:status', {
        userId: userId,
        username: username,
        status: data.status,
      });

      this.logger.log(`User ${username} status updated to ${data.status}`);
    } catch (error) {
      this.logger.error(`Error in handleStatusUpdate: ${error.message}`);
    }
  }
}
