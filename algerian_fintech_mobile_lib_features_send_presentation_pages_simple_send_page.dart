import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/rural_theme.dart';
import '../../../shared/widgets/big_button.dart';

/// Rural-first send money screen.
/// Key simplifications vs. original:
///   1. Preset amounts (500 / 1000 / 2000 / 5000 / 10000) — no keyboard for most users
///   2. Contact shown with LARGE avatar + name — confirms recipient visually
///   3. Only 2 steps: pick contact → confirm (merged amount + confirm)
///   4. Bilingual labels throughout
///   5. 48dp touch targets on all interactive elements
class SimpleSendPage extends StatefulWidget {
  const SimpleSendPage({super.key});

  @override
  State<SimpleSendPage> createState() => _SimpleSendPageState();
}

class _SimpleSendPageState extends State<SimpleSendPage> {
  _Contact? _selected;
  int _amountDzd = 0;
  bool _customAmount = false;
  final _customCtrl = TextEditingController();
  bool _success = false;

  final _contacts = const [
    _Contact('Yacine B.',  'ياسين ب.',  '+213 550 12 34 56', 'YB', Color(0xFF00D97E)),
    _Contact('Sara M.',   'سارة م.',   '+213 661 98 76 54', 'SM', Color(0xFFEC4899)),
    _Contact('Karim A.',  'كريم أ.',   '+213 770 43 21 09', 'KA', Color(0xFF3B82F6)),
    _Contact('Amira L.',  'أميرة ل.',  '+213 553 87 65 43', 'AL', Color(0xFFF59E0B)),
    _Contact('Nassim T.', 'نسيم ت.',   '+213 559 11 22 33', 'NT', Color(0xFFA855F7)),
  ];

  static const _presets = [500, 1000, 2000, 5000, 10000];

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_success) return _SuccessScreen(
      contact: _selected!,
      amountDzd: _amountDzd,
      onDone: () => context.go('/home'),
    );

    return Scaffold(
      backgroundColor: RC.bg,
      appBar: AppBar(
        backgroundColor: RC.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => _selected == null ? context.pop() : setState(() { _selected = null; _amountDzd = 0; }),
        ),
        title: Text(
          _selected == null
              ? 'Envoyer  ·  إرسال'
              : 'Montant  ·  المبلغ',
          style: RT.headingLg,
        ),
        // Step indicator
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _StepDots(step: _selected == null ? 0 : 1),
          ),
        ],
      ),
      body: SafeArea(
        child: _selected == null
            ? _ContactPicker(
                contacts: _contacts,
                onPick: (c) => setState(() => _selected = c),
              )
            : _AmountConfirm(
                contact: _selected!,
                presets: _presets,
                selectedAmount: _amountDzd,
                customCtrl: _customCtrl,
                showCustom: _customAmount,
                onSelectPreset: (v) => setState(() {
                  _amountDzd = v;
                  _customAmount = false;
                }),
                onToggleCustom: () => setState(() {
                  _customAmount = !_customAmount;
                  _amountDzd = 0;
                }),
                onCustomChange: (v) => setState(() {
                  _amountDzd = int.tryParse(v) ?? 0;
                }),
                onConfirm: () => setState(() => _success = true),
              ),
      ),
    );
  }
}

// ── Step indicator dots ───────────────────────────────────────────────────────
class _StepDots extends StatelessWidget {
  const _StepDots({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(2, (i) => Container(
        width: i == step ? 20 : 8,
        height: 8,
        margin: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(
          color: i == step ? RC.green : RC.textDim,
          borderRadius: BorderRadius.circular(4),
        ),
      )),
    );
  }
}

// ── Step 1: Contact Picker ────────────────────────────────────────────────────
class _ContactPicker extends StatelessWidget {
  const _ContactPicker({required this.contacts, required this.onPick});
  final List<_Contact> contacts;
  final ValueChanged<_Contact> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Instructional header — bilingual
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RC.greenDim,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: RC.greenBorder),
            ),
            child: const Row(
              children: [
                Icon(Icons.touch_app_rounded, color: RC.green, size: 22),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Appuyez sur un contact  ·  اضغط على جهة اتصال',
                    style: TextStyle(fontSize: 14, color: RC.green, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Contact list — large rows, easy to tap
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: contacts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final c = contacts[i];
              return _ContactTile(contact: c, onTap: () => onPick(c));
            },
          ),
        ),

        // Phone number entry option
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: BigButton(
            label: 'Entrer un numéro',
            subLabel: 'إدخال رقم الهاتف',
            icon: Icons.dialpad_rounded,
            outlined: true,
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({required this.contact, required this.onTap});
  final _Contact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: RC.surface,
          borderRadius: BorderRadius.circular(kCardRadius),
          border: Border.all(color: RC.border),
        ),
        child: Row(
          children: [
            // Large avatar — easy to identify
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: contact.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  contact.initials,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: contact.color),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contact.name, style: RT.headingMd),
                  const SizedBox(height: 2),
                  Text(contact.arabicName, style: RT.caption),
                  const SizedBox(height: 2),
                  Text(contact.phone, style: RT.bodySm.copyWith(color: RC.textSecond)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: RC.textDim, size: 28),
          ],
        ),
      ),
    );
  }
}

// ── Step 2: Amount + Confirm ──────────────────────────────────────────────────
class _AmountConfirm extends StatelessWidget {
  const _AmountConfirm({
    required this.contact,
    required this.presets,
    required this.selectedAmount,
    required this.customCtrl,
    required this.showCustom,
    required this.onSelectPreset,
    required this.onToggleCustom,
    required this.onCustomChange,
    required this.onConfirm,
  });

  final _Contact contact;
  final List<int> presets;
  final int selectedAmount;
  final TextEditingController customCtrl;
  final bool showCustom;
  final ValueChanged<int> onSelectPreset;
  final VoidCallback onToggleCustom;
  final ValueChanged<String> onCustomChange;
  final VoidCallback onConfirm;

  static const fee = 10;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Recipient confirmation card
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RC.greenDim,
              borderRadius: BorderRadius.circular(kCardRadius),
              border: Border.all(color: RC.greenBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: contact.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      contact.initials,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: contact.color),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Envoyer à  ·  إرسال إلى', style: RT.caption),
                    const SizedBox(height: 2),
                    Text(contact.name, style: RT.headingMd),
                    Text(contact.phone, style: RT.caption),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Preset amounts — no typing needed for most amounts
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Choisir un montant  ·  اختر المبلغ', style: RT.label),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10, runSpacing: 10,
                children: presets.map((v) {
                  final isSelected = selectedAmount == v && !showCustom;
                  return GestureDetector(
                    onTap: () => onSelectPreset(v),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? RC.greenDim : RC.surface,
                        borderRadius: BorderRadius.circular(kChipRadius),
                        border: Border.all(
                          color: isSelected ? RC.green : RC.border2,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${_fmt(v)}',
                            style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700,
                              color: isSelected ? RC.green : RC.textPrimary,
                            ),
                          ),
                          Text('DZD', style: TextStyle(fontSize: 11, color: isSelected ? RC.green : RC.textSecond)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 12),

              // Custom amount toggle
              GestureDetector(
                onTap: onToggleCustom,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: showCustom ? RC.greenDim : RC.surface,
                    borderRadius: BorderRadius.circular(kChipRadius),
                    border: Border.all(color: showCustom ? RC.green : RC.border2,
                        width: showCustom ? 2 : 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.edit_rounded, size: 18,
                          color: showCustom ? RC.green : RC.textSecond),
                      const SizedBox(width: 8),
                      Text(
                        'Autre montant  ·  مبلغ آخر',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                            color: showCustom ? RC.green : RC.textSecond),
                      ),
                    ],
                  ),
                ),
              ),

              if (showCustom) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: customCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  autofocus: true,
                  onChanged: onCustomChange,
                  style: RT.amount,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: '0',
                    hintStyle: RT.amount.copyWith(color: RC.textDim),
                    suffixText: 'DZD',
                    suffixStyle: RT.headingLg.copyWith(color: RC.textSecond),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: RC.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: RC.green, width: 2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        const Spacer(),

        // Summary + confirm button
        if (selectedAmount > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                // Fee disclosure — clear, simple
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: RC.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: RC.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total  ·  الإجمالي', style: RT.label),
                      Text(
                        '${_fmt(selectedAmount + fee)} DZD',
                        style: RT.headingLg.copyWith(color: RC.green),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Tiny fee disclosure
                Text(
                  'Frais inclus: $fee DZD  ·  يشمل رسوم: $fee دج',
                  style: RT.caption,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                BigButton(
                  label: 'Confirmer l\'envoi',
                  subLabel: 'تأكيد الإرسال',
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: onConfirm,
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _fmt(int dzd) {
    final s = dzd.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

// ── Success screen ────────────────────────────────────────────────────────────
class _SuccessScreen extends StatelessWidget {
  const _SuccessScreen({required this.contact, required this.amountDzd, required this.onDone});
  final _Contact contact;
  final int amountDzd;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RC.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Big checkmark
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(color: RC.green, borderRadius: BorderRadius.circular(28)),
                child: const Icon(Icons.check_rounded, color: Colors.black, size: 56),
              ),
              const SizedBox(height: 28),

              const Text('Envoi réussi !', style: RT.headingXL),
              const Text('تم الإرسال بنجاح', style: RT.headingMd),
              const SizedBox(height: 16),

              // Amount — large and green
              Text(
                '${_fmt(amountDzd)} DZD',
                style: RT.display.copyWith(color: RC.green),
              ),
              const SizedBox(height: 8),
              Text(
                'Envoyé à ${contact.name}  ·  أُرسل إلى ${contact.arabicName}',
                style: RT.body.copyWith(color: RC.textSecond),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 48),

              BigButton(
                label: 'Retour à l\'accueil',
                subLabel: 'العودة للرئيسية',
                icon: Icons.home_rounded,
                onPressed: onDone,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmt(int dzd) {
    final s = dzd.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _Contact {
  const _Contact(this.name, this.arabicName, this.phone, this.initials, this.color);
  final String name;
  final String arabicName;
  final String phone;
  final String initials;
  final Color color;
}
