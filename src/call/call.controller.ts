import { Controller, Get, Post, Body, Patch, Param, Delete, UseGuards } from '@nestjs/common';
import { CallService } from './call.service';
import { CreateCallSessionDto } from './dto/create-call-session.dto';
import { UpdateCallSessionDto, AddTranscriptDto } from './dto/update-call-session.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';

@Controller('call')
@UseGuards(JwtAuthGuard)
export class CallController {
  constructor(private readonly callService: CallService) {}

  @Post()
  create(@Body() createCallSessionDto: CreateCallSessionDto) {
    return this.callService.create(createCallSessionDto);
  }

  @Get()
  findAll() {
    return this.callService.findAll();
  }

  @Get('active')
  findActiveCalls() {
    return this.callService.findActiveCalls();
  }

  @Get('user/:userId')
  findByUser(@Param('userId') userId: string) {
    return this.callService.findByUser(userId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.callService.findOne(id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateCallSessionDto: UpdateCallSessionDto) {
    return this.callService.update(id, updateCallSessionDto);
  }

  @Post(':id/end')
  endCall(@Param('id') id: string) {
    return this.callService.endCall(id);
  }

  @Post(':id/transcript')
  addTranscript(@Param('id') id: string, @Body() transcriptDto: AddTranscriptDto) {
    return this.callService.addTranscript(id, transcriptDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.callService.remove(id);
  }
}
