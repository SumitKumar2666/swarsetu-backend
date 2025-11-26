import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

export type CallSessionDocument = CallSession & Document;

@Schema({ timestamps: true })
export class CallSession extends Document {
  @Prop({ type: Types.ObjectId, ref: 'User', required: true })
  callerId: Types.ObjectId;

  @Prop({ type: Types.ObjectId, ref: 'User', required: true })
  calleeId: Types.ObjectId;

  @Prop({ type: String, enum: ['initiating', 'ringing', 'active', 'ended', 'rejected', 'missed'], default: 'initiating' })
  status: string;

  @Prop({ type: Date, default: Date.now })
  startTime: Date;

  @Prop({ type: Date })
  endTime: Date;

  @Prop({ type: Number })
  duration: number;

  @Prop({ type: String })
  callerLanguage: string;

  @Prop({ type: String })
  calleeLanguage: string;

  @Prop({ type: [{ text: String, translatedText: String, speaker: String, timestamp: Date }], default: [] })
  transcript: Array<{
    text: string;
    translatedText: string;
    speaker: string;
    timestamp: Date;
  }>;
}

export const CallSessionSchema = SchemaFactory.createForClass(CallSession);
CallSessionSchema.index({ callerId: 1, calleeId: 1 });
CallSessionSchema.index({ status: 1 });
