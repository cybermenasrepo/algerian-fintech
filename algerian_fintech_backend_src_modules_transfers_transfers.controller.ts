import {
  Controller, Post, Get, Param, Body, UseGuards, HttpCode, HttpStatus,
} from '@nestjs/common';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator';
import { TransfersService } from './transfers.service';
import { CreateTransferDto } from './dto/create-transfer.dto';
import { Throttle } from '@nestjs/throttler';

@Controller('transfers')
@UseGuards(JwtAuthGuard)
export class TransfersController {
  constructor(private readonly transfersService: TransfersService) {}

  // ── POST /transfers ────────────────────────────────────────────────────────
  @Post()
  @HttpCode(HttpStatus.CREATED)
  @Throttle({ default: { ttl: 60_000, limit: 10 } }) // 10 transfers per minute
  create(
    @Body() dto: CreateTransferDto,
    @CurrentUser() user: JwtPayload,
  ) {
    return this.transfersService.create(
      user.sub,
      dto.to_phone,
      dto.amount_dzd,
      dto.pin,
      dto.note,
    );
  }

  // ── GET /transfers/:id ─────────────────────────────────────────────────────
  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.transfersService.findById(id);
  }
}
