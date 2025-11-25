import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { VoiceGateway } from './voice/voice.gateway';
import { UserModule } from '../user/user.module';
import { CallModule } from '../call/call.module';

@Module({
  imports: [
    UserModule,
    CallModule,
    JwtModule.register({
      secret: process.env.JWT_SECRET || 'default-secret-key-change-in-production',
      signOptions: { expiresIn: '7d' },
    }),
  ],
  providers: [VoiceGateway],
})
export class VoiceHandlingModule {}
