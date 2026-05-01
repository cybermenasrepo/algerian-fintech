import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../shared/widgets/selek_button.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Brand header
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'S',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'SELEKCash',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),

              // Mini app preview card
              Expanded(
                child: Center(child: _PreviewCard()),
              ),

              // Stats row
              Row(
                children: [
                  _StatChip(value: '850K+', label: 'Utilisateurs'),
                  const SizedBox(width: 8),
                  _StatChip(value: '12M+', label: 'Transactions'),
                  const SizedBox(width: 8),
                  _StatChip(value: '15+', label: 'Partenaires'),
                ],
              ),

              const SizedBox(height: 24),

              // Headline
              RichText(
                text: TextSpan(
                  style: AppTypography.displayMd,
                  children: const [
                    TextSpan(text: 'Le portefeuille numérique\n'),
                    TextSpan(
                      text: "de l'Algérie",
                      style: TextStyle(color: AppColors.green),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Envoyez, payez, recevez — simple, sécurisé et instantané.',
                style: AppTypography.bodyMd
                    .copyWith(color: AppColors.textSecond, height: 1.6),
              ),

              const SizedBox(height: 28),

              // CTAs
              SelekButton(
                label: 'Créer un compte',
                onPressed: () => context.push('/auth/login'),
              ),
              const SizedBox(height: 10),
              SelekButton(
                label: 'Se connecter',
                variant: SelekButtonVariant.ghost,
                onPressed: () => context.push('/auth/login'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bonsoir, Amine', style: AppTypography.caption),
          const SizedBox(height: 2),
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: '24 750',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: '  DZD',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecond,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '+5 000 aujourd\'hui',
            style: AppTypography.caption.copyWith(color: AppColors.green),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniAction(label: 'Envoyer', active: true),
              const SizedBox(width: 6),
              _MiniAction(label: 'Recevoir'),
              const SizedBox(width: 6),
              _MiniAction(label: 'QR Pay'),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 10),
          _TxRow(name: 'Sonelgaz', amount: '-3 240', positive: false),
          const SizedBox(height: 8),
          _TxRow(name: 'Yacine B.', amount: '+5 000', positive: true),
        ],
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({required this.label, this.active = false});
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: active ? AppColors.greenDim : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: active
                ? Border.all(color: AppColors.greenBorder)
                : Border.all(color: AppColors.border),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              color: active ? AppColors.green : AppColors.textSecond,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      );
}

class _TxRow extends StatelessWidget {
  const _TxRow({required this.name, required this.amount, required this.positive});
  final String name;
  final String amount;
  final bool positive;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontSize: 10, color: AppColors.textPrimary)),
          Text(
            amount,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: positive ? AppColors.green : AppColors.textPrimary,
            ),
          ),
        ],
      );
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surface1,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 2),
              Text(label, style: AppTypography.caption),
            ],
          ),
        ),
      );
}
