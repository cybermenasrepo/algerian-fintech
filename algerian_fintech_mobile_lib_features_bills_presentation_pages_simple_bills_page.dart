import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/rural_theme.dart';
import '../../../shared/widgets/big_button.dart';

/// Rural-first bill payment screen.
/// Key simplifications:
///   1. Big 2-column tiles — icon dominates, text is secondary
///   2. Grouped by category so users recognize their bill type by icon
///   3. Preset reference formats shown as hints (e.g. "N° de compteur: XXXXXXXXXX")
///   4. Preset amounts where applicable (mobile recharge: 500/1000/2000)
///   5. Bilingual labels on every element
class SimpleBillsPage extends StatefulWidget {
  const SimpleBillsPage({super.key});

  @override
  State<SimpleBillsPage> createState() => _SimpleBillsPageState();
}

class _SimpleBillsPageState extends State<SimpleBillsPage> {
  _Service? _selected;
  bool _success = false;

  static final _services = [
    // Énergie & Eau — most common rural bills
    _Service('Sonelgaz',       'سونلغاز',      Icons.bolt_rounded,             const Color(0xFFFF9800), 'Électricité', 'الكهرباء',      'N° de compteur',        '00XXXXXXXXX'),
    _Service('ADE / Algérienne des Eaux', 'المياه', Icons.water_drop_rounded,  const Color(0xFF3B82F6), 'Eau',          'الماء',          'N° de contrat',         'XXXXXXXXXX'),
    // Téléphone
    _Service('Mobilis',        'موبيليس',      Icons.phone_android_rounded,    const Color(0xFFEC4899), 'Mobile',       'الهاتف',         'Numéro de téléphone',   '07XXXXXXXX'),
    _Service('Djezzy',         'جيزي',         Icons.signal_cellular_alt_rounded, const Color(0xFFF59E0B), 'Mobile',   'الهاتف',         'Numéro de téléphone',   '07XXXXXXXX'),
    _Service('Ooredoo',        'أوريدو',       Icons.wifi_rounded,             const Color(0xFFEF4444), 'Mobile',       'الهاتف',         'Numéro de téléphone',   '07XXXXXXXX'),
    // Fiscal
    _Service('Impôts (DGI)',   'الضرائب',      Icons.account_balance_rounded,  const Color(0xFF10B981), 'Fiscal',       'الضريبة',        'N° d\'article fiscal',  'XXXXXXXXXX'),
    _Service('Vignette Auto',  'فينيات السيارة', Icons.directions_car_rounded, const Color(0xFF6366F1), 'Vignette',    'الفينيات',       'N° d\'immatriculation', 'XX-XXX-XX'),
    // Amendes
    _Service('Amende PV',      'غرامة',        Icons.gavel_rounded,            const Color(0xFFFF3D5A), 'Amende',       'المخالفة',       'N° de PV',              'XXXXXXXXXX'),
  ];

  @override
  Widget build(BuildContext context) {
    if (_success) return _SuccessScreen(service: _selected!, onDone: () {
      setState(() { _selected = null; _success = false; });
    });

    if (_selected != null) return _PayForm(
      service: _selected!,
      onBack: () => setState(() => _selected = null),
      onPaid: () => setState(() => _success = true),
    );

    return Scaffold(
      backgroundColor: RC.bg,
      appBar: AppBar(
        backgroundColor: RC.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Payer  ·  دفع الفواتير', style: RT.headingLg),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Guidance banner
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: RC.surface, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: RC.border),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.touch_app_rounded, color: RC.green, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Appuyez sur votre type de facture  ·  اضغط على نوع الفاتورة',
                        style: TextStyle(fontSize: 14, color: RC.textSecond),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 2-column grid — big tiles
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemCount: _services.length,
                itemBuilder: (_, i) {
                  final s = _services[i];
                  return GestureDetector(
                    onTap: () => setState(() => _selected = s),
                    child: Container(
                      decoration: BoxDecoration(
                        color: s.color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(kCardRadius),
                        border: Border.all(color: s.color.withOpacity(0.25)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 56, height: 56,
                            decoration: BoxDecoration(
                              color: s.color.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(s.icon, color: s.color, size: 28),
                          ),
                          const SizedBox(height: 10),
                          Text(s.name.split(' ').first, // Shorter label
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: RC.textPrimary)),
                          const SizedBox(height: 2),
                          Text(s.arabicName,
                              style: TextStyle(fontSize: 12, color: s.color, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Pay Form — simple reference + amount ─────────────────────────────────────
class _PayForm extends StatefulWidget {
  const _PayForm({required this.service, required this.onBack, required this.onPaid});
  final _Service service;
  final VoidCallback onBack;
  final VoidCallback onPaid;

  @override
  State<_PayForm> createState() => _PayFormState();
}

class _PayFormState extends State<_PayForm> {
  final _refCtrl = TextEditingController();
  int _amount = 0;
  bool _customAmt = false;
  final _amtCtrl = TextEditingController();

  // Common mobile recharge amounts — no typing for most users
  static const _mobilePresets = [500, 1000, 2000];

  bool get _isMobile => widget.service.categoryFr == 'Mobile';
  bool get _canPay => _refCtrl.text.isNotEmpty && _amount > 0;

  @override
  void dispose() {
    _refCtrl.dispose();
    _amtCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RC.bg,
      appBar: AppBar(
        backgroundColor: RC.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: widget.onBack,
        ),
        title: Row(
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: widget.service.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(widget.service.icon, color: widget.service.color, size: 18),
            ),
            const SizedBox(width: 10),
            Text(widget.service.name.split(' ').first, style: RT.headingMd),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Reference input with example hint
              Text('${widget.service.refLabel}  ·  ${widget.service.arabicName}', style: RT.label),
              const SizedBox(height: 8),
              TextField(
                controller: _refCtrl,
                keyboardType: TextInputType.text,
                style: RT.headingMd,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: widget.service.refExample,
                  hintStyle: RT.body.copyWith(color: RC.textDim),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Icon(Icons.tag_rounded, color: RC.textSecond, size: 22),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // Amount
              Text('Montant à payer  ·  المبلغ', style: RT.label),
              const SizedBox(height: 10),

              if (_isMobile) ...[
                // Preset recharge amounts for mobile
                Row(
                  children: _mobilePresets.map((v) {
                    final sel = _amount == v && !_customAmt;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: v != _mobilePresets.last ? 10 : 0),
                        child: GestureDetector(
                          onTap: () => setState(() { _amount = v; _customAmt = false; }),
                          child: Container(
                            height: 64,
                            decoration: BoxDecoration(
                              color: sel ? RC.greenDim : RC.surface,
                              borderRadius: BorderRadius.circular(kChipRadius),
                              border: Border.all(color: sel ? RC.green : RC.border2, width: sel ? 2 : 1),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('$v', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: sel ? RC.green : RC.textPrimary)),
                                Text('DZD', style: TextStyle(fontSize: 11, color: sel ? RC.green : RC.textSecond)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
              ],

              TextField(
                controller: _amtCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: RT.amount,
                textAlign: TextAlign.center,
                onChanged: (v) => setState(() { _amount = int.tryParse(v) ?? 0; _customAmt = true; }),
                decoration: InputDecoration(
                  hintText: _isMobile ? 'Autre montant' : '0',
                  hintStyle: RT.amount.copyWith(color: RC.textDim),
                  suffixText: 'DZD',
                  suffixStyle: RT.headingLg.copyWith(color: RC.textSecond),
                ),
              ),

              const SizedBox(height: 8),
              // Fee info
              Center(
                child: Text(
                  'Frais: 10 DZD par opération  ·  رسوم: 10 دج',
                  style: RT.caption,
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 28),

              BigButton(
                label: _canPay ? 'Payer ${_amount > 0 ? "$_amount DZD" : ""}' : 'Payer',
                subLabel: 'دفع الفاتورة',
                icon: Icons.check_circle_outline_rounded,
                onPressed: _canPay ? widget.onPaid : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Success ───────────────────────────────────────────────────────────────────
class _SuccessScreen extends StatelessWidget {
  const _SuccessScreen({required this.service, required this.onDone});
  final _Service service;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RC.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(color: RC.green, borderRadius: BorderRadius.circular(28)),
                child: const Icon(Icons.check_rounded, color: Colors.black, size: 56),
              ),
              const SizedBox(height: 28),
              const Text('Facture payée !', style: RT.headingXL),
              Text('تم دفع فاتورة ${service.arabicName}', style: RT.headingMd),
              const SizedBox(height: 48),
              BigButton(
                label: 'Payer une autre facture',
                subLabel: 'دفع فاتورة أخرى',
                icon: Icons.receipt_long_rounded,
                onPressed: onDone,
              ),
              const SizedBox(height: 12),
              BigButton(
                label: 'Retour à l\'accueil',
                subLabel: 'العودة للرئيسية',
                icon: Icons.home_rounded,
                outlined: true,
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Service {
  const _Service(
    this.name, this.arabicName, this.icon, this.color,
    this.categoryFr, this.categoryAr, this.refLabel, this.refExample,
  );
  final String name;
  final String arabicName;
  final IconData icon;
  final Color color;
  final String categoryFr;
  final String categoryAr;
  final String refLabel;
  final String refExample;
}
