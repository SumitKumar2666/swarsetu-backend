import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { CallService } from './call.service';
import { CallController } from './call.controller';
import { CallSession, CallSessionSchema } from './entities/call-session.entity';

@Module({
  imports: [
    MongooseModule.forFeature([
      { name: CallSession.name, schema: CallSessionSchema },
    ]),
  ],
  controllers: [CallController],
  providers: [CallService],
  exports: [CallService],
})
export class CallModule {}
