import { IsNotEmpty, IsString } from 'class-validator';

export class CreateCallSessionDto {
  @IsNotEmpty()
  @IsString()
  callerId: string;

  @IsNotEmpty()
  @IsString()
  calleeId: string;

  @IsNotEmpty()
  @IsString()
  callerLanguage: string;

  @IsNotEmpty()
  @IsString()
  calleeLanguage: string;
}
