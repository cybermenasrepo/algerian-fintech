import { Controller, Get, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator';
import { WalletsService } from './wallets.service';

@Controller('wallet')
@UseGuards(JwtAuthGuard)
export class WalletsController {
  constructor(private readonly walletsService: WalletsService) {}

  // ── GET /wallet ────────────────────────────────────────────────────────────
  @Get()
  async getWallet(@CurrentUser() user: JwtPayload) {
    const wallet = await this.walletsService.getByUserId(user.sub);
    return this.walletsService.serializeWallet(wallet);
  }

  // ── GET /wallet/stats ──────────────────────────────────────────────────────
  @Get('stats')
  async getStats(@CurrentUser() user: JwtPayload) {
    const [wallet, stats] = await Promise.all([
      this.walletsService.getByUserId(user.sub),
      this.walletsService.getMonthlyStats(user.sub),
    ]);

    return {
      ...this.walletsService.serializeWallet(wallet),
      monthly: {
        total_received_dzd: Math.floor(stats.totalReceived / 100),
        total_spent_dzd: Math.floor(stats.totalSpent / 100),
        tx_count: stats.txCount,
      },
    };
  }
}
