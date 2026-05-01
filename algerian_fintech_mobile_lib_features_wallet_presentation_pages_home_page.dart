import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../domain/entities/transaction_entity.dart';
import '../cubit/wallet_cubit.dart';
import '../cubit/wallet_state.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<WalletCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocBuilder<WalletCubit, WalletState>(
          builder: (context, state) {
            return RefreshIndicator(
              onRefresh: () => context.read<WalletCubit>().refresh(),
              color: AppColors.green,
              backgroundColor: AppColors.surface1,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _TopBar()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                      child: state is WalletLoaded
                          ? _BalanceCard(state: state)
                          : const _BalanceCardSkeleton(),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                      child: _QuickActions(),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 18),
                      child: _ServicesSection(),
                    ),
                  ),
                  if (state is WalletLoaded)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                        child: _MonthlySummary(state: state),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                      child: state is WalletLoaded
                          ? _TransactionsList(state: state)
                          : state is WalletError
                              ? _ErrorTile(
                                  message: state.message,
                                  onRetry: () => context.read<WalletCubit>().load(),
                                )
                              : const _TransactionsSkeleton(),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Top Bar ───────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc b) =>
        b.state is AuthAuthenticated ? (b.state as AuthAuthenticated).user : null);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bonsoir 👋', style: AppTypography.bodySm),
                const SizedBox(height: 2),
                Text(user?.fullName ?? '—', style: AppTypography.headingMd),
              ],
            ),
          ),
          _NavIcon(icon: Icons.notifications_none_rounded, onTap: () {}),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: AppColors.green,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                child: Text(
                  user?.initials ?? '??',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Balance Card ──────────────────────────────────────────────────────────────
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.state});
  final WalletLoaded state;

  @override
  Widget build(BuildContext context) {
    final visible = state.isBalanceVisible;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.greenBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SOLDE DISPONIBLE', style: AppTypography.label),
              GestureDetector(
                onTap: () => context.read<WalletCubit>().toggleBalanceVisibility(),
                child: Icon(
                  visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: AppColors.textSecond, size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: visible
                ? RichText(
                    key: const ValueKey('v'),
                    text: TextSpan(children: [
                      TextSpan(
                        text: CurrencyFormatter.formatNoUnit(state.balanceDzd * 100),
                        style: AppTypography.balanceLg,
                      ),
                      TextSpan(
                        text: '  DZD',
                        style: AppTypography.bodyLg.copyWith(color: AppColors.textSecond),
                      ),
                    ]),
                  )
                : Text(
                    '•••••• DZD',
                    key: const ValueKey('h'),
                    style: AppTypography.balanceLg.copyWith(color: AppColors.textSecond, letterSpacing: 3),
                  ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.greenDim,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: AppColors.greenBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.trending_up, color: AppColors.green, size: 12),
                const SizedBox(width: 4),
                Text(
                  '+${CurrencyFormatter.formatNoUnit(state.stats.monthlyReceivedDzd * 100)} ce mois',
                  style: AppTypography.caption.copyWith(color: AppColors.green, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '•••• •••• •••• ${state.wallet.cardNumber ?? '----'}',
                style: AppTypography.bodyMd.copyWith(color: AppColors.textDim, letterSpacing: 2),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: state.wallet.isActive ? AppColors.green : AppColors.red,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  state.wallet.isActive ? 'ACTIF' : 'SUSPENDU',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.black),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceCardSkeleton extends StatelessWidget {
  const _BalanceCardSkeleton();

  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
        baseColor: AppColors.surface2,
        highlightColor: AppColors.surface1,
        child: Container(
          height: 148,
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      );
}

// ── Quick Actions ─────────────────────────────────────────────────────────────
class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const actions = [
      (label: 'Envoyer',  icon: Icons.send_rounded,              color: AppColors.green,  bg: AppColors.greenDim,  border: AppColors.greenBorder, route: '/send'),
      (label: 'Recevoir', icon: Icons.call_received_rounded,     color: AppColors.blue,   bg: AppColors.blueDim,   border: Color(0x333B82F6),     route: '/home'),
      (label: 'QR Pay',   icon: Icons.qr_code_2_rounded,         color: AppColors.purple, bg: AppColors.purpleDim, border: Color(0x33A855F7),     route: '/qr'),
      (label: 'Recharger',icon: Icons.add_circle_outline_rounded,color: AppColors.gold,   bg: AppColors.goldDim,   border: AppColors.goldBorder,  route: '/home'),
    ];

    return Row(
      children: actions.indexed.map(((int i, dynamic a) entry) {
        final (i, a) = entry;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < actions.length - 1 ? 10 : 0),
            child: GestureDetector(
              onTap: () => context.go(a.route),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: a.bg, borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: a.border),
                ),
                child: Column(children: [
                  Icon(a.icon, color: a.color, size: 20),
                  const SizedBox(height: 6),
                  Text(a.label, style: TextStyle(fontSize: 11, color: a.color, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Services ──────────────────────────────────────────────────────────────────
class _ServicesSection extends StatelessWidget {
  const _ServicesSection();

  static const _s = [
    (label: 'Sonelgaz', icon: Icons.bolt_rounded,            color: Color(0xFFFF9800)),
    (label: 'ADE',      icon: Icons.water_drop_rounded,      color: Color(0xFF3B82F6)),
    (label: 'Impôts',   icon: Icons.account_balance_rounded, color: Color(0xFF8B5CF6)),
    (label: 'Mobile',   icon: Icons.phone_android_rounded,   color: Color(0xFFEC4899)),
    (label: 'Amende',   icon: Icons.warning_amber_rounded,   color: Color(0xFFEF4444)),
  ];

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Paiements rapides', style: AppTypography.headingSm),
                GestureDetector(
                  onTap: () => context.go('/bills'),
                  child: Text('Voir tout',
                      style: AppTypography.bodySm.copyWith(color: AppColors.green, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _s.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => context.go('/bills'),
                child: Container(
                  width: 66,
                  decoration: BoxDecoration(
                    color: AppColors.surface1,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 38, height: 38,
                        decoration: BoxDecoration(
                          color: _s[i].color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(_s[i].icon, color: _s[i].color, size: 18),
                      ),
                      const SizedBox(height: 5),
                      Text(_s[i].label, style: AppTypography.caption),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
}

// ── Monthly Summary ────────────────────────────────────────────────────────────
class _MonthlySummary extends StatelessWidget {
  const _MonthlySummary({required this.state});
  final WalletLoaded state;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: _StatCard(label: 'REÇU CE MOIS', dzd: state.stats.monthlyReceivedDzd, positive: true)),
          const SizedBox(width: 10),
          Expanded(child: _StatCard(label: 'DÉPENSÉ CE MOIS', dzd: state.stats.monthlySpentDzd, positive: false)),
        ],
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.dzd, required this.positive});
  final String label;
  final int dzd;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final color  = positive ? AppColors.green : AppColors.red;
    final bg     = positive ? AppColors.greenDim : AppColors.redDim;
    final border = positive ? AppColors.greenBorder : AppColors.redBorder;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(height: 4),
          Text(
            '${positive ? '+' : '-'}${CurrencyFormatter.formatNoUnit(dzd * 100)} DZD',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}

// ── Transactions ──────────────────────────────────────────────────────────────
class _TransactionsList extends StatelessWidget {
  const _TransactionsList({required this.state});
  final WalletLoaded state;

  @override
  Widget build(BuildContext context) {
    final txns = state.recentTransactions;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Transactions récentes', style: AppTypography.headingSm),
            GestureDetector(
              onTap: () => context.go('/history'),
              child: Text('Tout voir',
                  style: AppTypography.bodySm.copyWith(color: AppColors.green, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (txns.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                Icon(Icons.receipt_long_outlined, color: AppColors.textDim, size: 40),
                const SizedBox(height: 12),
                Text('Aucune transaction', style: AppTypography.bodySm),
              ],
            ),
          )
        else
          ...txns.indexed.map(((int i, TransactionEntity tx) e) =>
              _TxTile(tx: e.$2, isLast: e.$1 == txns.length - 1)),
      ],
    );
  }
}

class _TxTile extends StatelessWidget {
  const _TxTile({required this.tx, required this.isLast});
  final TransactionEntity tx;
  final bool isLast;

  static Color _color(TxCategory c) => switch (c) {
        TxCategory.p2pSend || TxCategory.p2pReceive => AppColors.green,
        TxCategory.bill    => const Color(0xFFFF9800),
        TxCategory.qrPay   => AppColors.purple,
        TxCategory.recharge=> AppColors.gold,
        _                  => AppColors.textSecond,
      };

  static IconData _icon(TxCategory c) => switch (c) {
        TxCategory.p2pSend    => Icons.send_rounded,
        TxCategory.p2pReceive => Icons.call_received_rounded,
        TxCategory.bill       => Icons.receipt_rounded,
        TxCategory.qrPay      => Icons.qr_code_2_rounded,
        TxCategory.recharge   => Icons.add_circle_outline_rounded,
        _                     => Icons.info_outline_rounded,
      };

  static String _date(DateTime dt) {
    final d = DateTime.now().difference(dt).inDays;
    final t = '${dt.hour.toString().padLeft(2,'0')}h${dt.minute.toString().padLeft(2,'0')}';
    if (d == 0) return "Aujourd'hui · $t";
    if (d == 1) return "Hier · $t";
    return "Il y a ${d}j";
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(tx.category);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: isLast ? null : const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(13)),
            child: Icon(_icon(tx.category), color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tx.displayName, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(_date(tx.createdAt), style: AppTypography.caption),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(
              '${tx.isCredit ? '+' : '-'}${CurrencyFormatter.formatNoUnit(tx.amountDzd * 100)}',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                  color: tx.isCredit ? AppColors.green : AppColors.textPrimary),
            ),
            Text('DZD', style: AppTypography.caption),
          ]),
        ],
      ),
    );
  }
}

class _TransactionsSkeleton extends StatelessWidget {
  const _TransactionsSkeleton();

  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
        baseColor: AppColors.surface2, highlightColor: AppColors.surface1,
        child: Column(
          children: List.generate(4, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(13))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(height: 13, width: 120, decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 6),
                Container(height: 10, width: 80, decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(4))),
              ])),
              Container(height: 13, width: 70, decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(4))),
            ]),
          )),
        ),
      );
}

class _ErrorTile extends StatelessWidget {
  const _ErrorTile({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.redDim,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.redBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.red, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: AppTypography.bodySm.copyWith(color: AppColors.red))),
            GestureDetector(
              onTap: onRetry,
              child: Text('Réessayer', style: AppTypography.bodySm.copyWith(color: AppColors.green, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: AppColors.surface1, borderRadius: BorderRadius.circular(11),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon, color: AppColors.textPrimary, size: 18),
        ),
      );
}
