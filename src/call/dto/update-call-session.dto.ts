import { PartialType } from '@nestjs/mapped-types';
import { CreateCallSessionDto } from './create-call-session.dto';
import { IsOptional, IsString, IsNumber, IsObject } from 'class-validator';

export class UpdateCallSessionDto extends PartialType(CreateCallSessionDto) {
  @IsOptional()
  @IsString()
  status?: string;

  @IsOptional()
  endTime?: Date;

  @IsOptional()
  @IsNumber()
  duration?: number;
}

export class AddTranscriptDto {
  @IsString()
  text: string;

  @IsString()
  translatedText: string;

  @IsString()
  speaker: string;
}
