import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { CallSession } from './entities/call-session.entity';
import { CreateCallSessionDto } from './dto/create-call-session.dto';
import { UpdateCallSessionDto, AddTranscriptDto } from './dto/update-call-session.dto';

@Injectable()
export class CallService {
  constructor(
    @InjectModel(CallSession.name) private callSessionModel: Model<CallSession>,
  ) {}

  async create(createCallSessionDto: CreateCallSessionDto): Promise<CallSession> {
    const newCall = new this.callSessionModel({
      ...createCallSessionDto,
      callerId: new Types.ObjectId(createCallSessionDto.callerId),
      calleeId: new Types.ObjectId(createCallSessionDto.calleeId),
      status: 'initiating',
      startTime: new Date(),
    });
    return newCall.save();
  }

  async findAll(): Promise<CallSession[]> {
    return this.callSessionModel
      .find()
      .populate('callerId', 'name username email')
      .populate('calleeId', 'name username email')
      .sort({ startTime: -1 })
      .exec();
  }

  async findOne(id: string): Promise<CallSession> {
    return this.callSessionModel
      .findById(id)
      .populate('callerId', 'name username email')
      .populate('calleeId', 'name username email')
      .exec();
  }

  async findByUser(userId: string): Promise<CallSession[]> {
    return this.callSessionModel
      .find({
        $or: [
          { callerId: new Types.ObjectId(userId) },
          { calleeId: new Types.ObjectId(userId) },
        ],
      })
      .populate('callerId', 'name username email')
      .populate('calleeId', 'name username email')
      .sort({ startTime: -1 })
      .exec();
  }

  async findActiveCalls(): Promise<CallSession[]> {
    return this.callSessionModel
      .find({ status: { $in: ['initiating', 'ringing', 'active'] } })
      .populate('callerId', 'name username email')
      .populate('calleeId', 'name username email')
      .exec();
  }

  async update(id: string, updateCallSessionDto: UpdateCallSessionDto): Promise<CallSession> {
    return this.callSessionModel
      .findByIdAndUpdate(id, updateCallSessionDto, { new: true })
      .populate('callerId', 'name username email')
      .populate('calleeId', 'name username email')
      .exec();
  }

  async endCall(id: string): Promise<CallSession> {
    const call = await this.callSessionModel.findById(id);
    if (call) {
      const endTime = new Date();
      const duration = Math.floor((endTime.getTime() - call.startTime.getTime()) / 1000);
      return this.callSessionModel
        .findByIdAndUpdate(
          id,
          { status: 'ended', endTime, duration },
          { new: true }
        )
        .populate('callerId', 'name username email')
        .populate('calleeId', 'name username email')
        .exec();
    }
    return null;
  }

  async addTranscript(id: string, transcriptDto: AddTranscriptDto): Promise<CallSession> {
    return this.callSessionModel
      .findByIdAndUpdate(
        id,
        {
          $push: {
            transcript: {
              ...transcriptDto,
              timestamp: new Date(),
            },
          },
        },
        { new: true }
      )
      .exec();
  }

  async remove(id: string): Promise<CallSession> {
    return this.callSessionModel.findByIdAndDelete(id).exec();
  }
}
