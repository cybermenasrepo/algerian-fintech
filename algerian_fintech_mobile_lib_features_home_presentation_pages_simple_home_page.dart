import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/rural_theme.dart';
import '../../../shared/widgets/big_button.dart';

/// Rural-first home screen.
/// Design rules:
///   1. Balance is the ONLY number on screen — no noise
///   2. Three actions only — Envoyer, Payer, Historique
///   3. Icons lead, labels follow (works for low-literacy users)
///   4. Arabic + French — both always visible
///   5. Last 3 transactions only — not overwhelming
class SimpleHomePage extends StatefulWidget {
  const SimpleHomePage({super.key, this.balanceDzd = 24750});
  final int balanceDzd;

  @override
  State<SimpleHomePage> createState() => _SimpleHomePageState();
}

class _SimpleHomePageState extends State<SimpleHomePage> {
  bool _showBalance = true;

  // Stub recent transactions — replace with WalletCubit in production
  final _recent = const [
    _Tx(name: 'Sonelgaz', label: 'سونلغاز', amountDzd: -3240, icon: Icons.bolt_rounded, color: Color(0xFFFF9800)),
    _Tx(name: 'Yacine B.', label: 'ياسين ب.', amountDzd: 5000,  icon: Icons.person_rounded,  color: Color(0xFF00D97E)),
    _Tx(name: 'Vignette',  label: 'فينيات',   amountDzd: -2500, icon: Icons.directions_car_rounded, color: Color(0xFF6366F1)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RC.bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Greeting bar ─────────────────────────────────────────────
            _GreetingBar(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // ── Balance Card ──────────────────────────────────────
                    _BalanceCard(
                      balanceDzd: widget.balanceDzd,
                      visible: _showBalance,
                      onToggle: () => setState(() => _showBalance = !_showBalance),
                    ),

                    const SizedBox(height: 24),

                    // ── Primary actions — BIG, impossible to miss ─────────
                    _ActionGrid(),

                    const SizedBox(height: 28),

                    // ── Recent transactions — max 3, simple list ──────────
                    _RecentSection(transactions: _recent),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Greeting ──────────────────────────────────────────────────────────────────
class _GreetingBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          // App logo
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: RC.green, borderRadius: BorderRadius.circular(12)),
            child: const Center(
              child: Text('S', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.black)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bilingual greeting
                const Text('مرحباً  ·  Bonjour', style: TextStyle(fontSize: 13, color: RC.textSecond)),
                const Text('Amine Meziane', style: RT.headingMd),
              ],
            ),
          ),
          // Notification bell — simple, always visible
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: RC.surface, borderRadius: BorderRadius.circular(12),
                border: Border.all(color: RC.border),
              ),
              child: const Icon(Icons.notifications_none_rounded, color: RC.textPrimary, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Balance Card ──────────────────────────────────────────────────────────────
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.balanceDzd,
    required this.visible,
    required this.onToggle,
  });
  final int balanceDzd;
  final bool visible;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: RC.elevated,
        borderRadius: BorderRadius.circular(kCardRadius),
        border: Border.all(color: RC.greenBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bilingual label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('رصيدك  ·  Votre solde', style: RT.label),
              GestureDetector(
                onTap: onToggle,
                child: Icon(
                  visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: RC.textSecond, size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // BIG balance — most important element on the screen
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: visible
                ? Text(
                    key: const ValueKey('v'),
                    '${_fmt(balanceDzd)} DZD',
                    style: RT.display,
                  )
                : const Text(
                    key: ValueKey('h'),
                    '•••••• DZD',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: RC.textSecond, letterSpacing: 4),
                  ),
          ),

          const SizedBox(height: 14),
          // Card hint
          const Text('بطاقة SELEK Cash  ·  Carte SELEK Cash',
              style: TextStyle(fontSize: 13, color: RC.textDim)),
        ],
      ),
    );
  }

  static String _fmt(int dzd) {
    final s = dzd.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return dzd < 0 ? '-${buf.toString()}' : buf.toString();
  }
}

// ── Action Grid — 3 large tiles ───────────────────────────────────────────────
class _ActionGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // SEND — biggest action, full width
        BigButton(
          label: 'Envoyer de l\'argent',
          subLabel: 'إرسال الأموال',
          icon: Icons.send_rounded,
          onPressed: () => context.push('/send'),
        ),
        const SizedBox(height: 12),

        // PAY BILL + HISTORY — side by side
        Row(
          children: [
            Expanded(
              child: _TileButton(
                label: 'Payer',
                subLabel: 'دفع الفواتير',
                icon: Icons.receipt_long_rounded,
                color: const Color(0xFF3B82F6),
                onTap: () => context.go('/bills'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TileButton(
                label: 'Historique',
                subLabel: 'السجل',
                icon: Icons.access_time_rounded,
                color: const Color(0xFFA855F7),
                onTap: () => context.go('/history'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // RECHARGE — secondary action
        BigButton(
          label: 'Recharger mon compte',
          subLabel: 'شحن الحساب',
          icon: Icons.add_circle_outline_rounded,
          outlined: true,
          onPressed: () {},
        ),
      ],
    );
  }
}

class _TileButton extends StatelessWidget {
  const _TileButton({
    required this.label,
    required this.subLabel,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String label;
  final String subLabel;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 88,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(kCardRadius),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
            Text(subLabel, style: TextStyle(fontSize: 11, color: color.withOpacity(0.7))),
          ],
        ),
      ),
    );
  }
}

// ── Recent Transactions (max 3, simple) ───────────────────────────────────────
class _RecentSection extends StatelessWidget {
  const _RecentSection({required this.transactions});
  final List<_Tx> transactions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Dernières opérations  ·  آخر العمليات', style: RT.label),
            GestureDetector(
              onTap: () => context.go('/history'),
              child: const Text(
                'Voir tout ←',
                style: TextStyle(fontSize: 13, color: RC.green, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Container(
          decoration: BoxDecoration(
            color: RC.surface,
            borderRadius: BorderRadius.circular(kCardRadius),
            border: Border.all(color: RC.border),
          ),
          child: Column(
            children: transactions.indexed.map(((int i, _Tx tx) pair) {
              final (i, tx) = pair;
              return _TxRow(
                tx: tx,
                showDivider: i < transactions.length - 1,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _TxRow extends StatelessWidget {
  const _TxRow({required this.tx, required this.showDivider});
  final _Tx tx;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final isPos = tx.amountDzd > 0;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Icon circle
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: tx.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(tx.icon, color: tx.color, size: 22),
              ),
              const SizedBox(width: 12),
              // Name (bilingual)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx.name, style: RT.headingMd.copyWith(fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(tx.label, style: RT.caption),
                  ],
                ),
              ),
              // Amount — large, clear color coding
              Text(
                '${isPos ? '+' : ''}${_fmt(tx.amountDzd)} DZD',
                style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700,
                  color: isPos ? RC.green : RC.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(height: 1, thickness: 1, color: RC.border, indent: 16, endIndent: 16),
      ],
    );
  }

  static String _fmt(int dzd) {
    final abs = dzd.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < abs.length; i++) {
      if (i > 0 && (abs.length - i) % 3 == 0) buf.write(' ');
      buf.write(abs[i]);
    }
    return buf.toString();
  }
}

class _Tx {
  const _Tx({
    required this.name,
    required this.label,
    required this.amountDzd,
    required this.icon,
    required this.color,
  });
  final String name;
  final String label;   // Arabic label
  final int amountDzd;
  final IconData icon;
  final Color color;
}
