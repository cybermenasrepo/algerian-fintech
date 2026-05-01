import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/rural_theme.dart';

class SimpleHistoryPage extends StatefulWidget {
  const SimpleHistoryPage({super.key});

  @override
  State<SimpleHistoryPage> createState() => _SimpleHistoryPageState();
}

class _SimpleHistoryPageState extends State<SimpleHistoryPage> {
  String _filter = 'tous';

  static final _all = [
    _Tx('Sonelgaz',          'سونلغاز',         -3240, Icons.bolt_rounded,               const Color(0xFFFF9800), 'Hier',          'facture'),
    _Tx('Yacine B.',         'ياسين ب.',         5000, Icons.person_rounded,              const Color(0xFF00D97E), "Aujourd'hui",   'envoi'),
    _Tx('Vignette Auto',     'فينيات',           -2500, Icons.directions_car_rounded,      const Color(0xFF6366F1), 'Il y a 3j',     'facture'),
    _Tx('Djezzy',            'جيزي',             -1000, Icons.signal_cellular_alt_rounded, const Color(0xFFF59E0B), 'Il y a 4j',     'facture'),
    _Tx('Sara M.',           'سارة م.',          -3500, Icons.person_rounded,              const Color(0xFFEC4899), 'Il y a 5j',     'envoi'),
    _Tx('ADE',               'المياه',           -870,  Icons.water_drop_rounded,          const Color(0xFF3B82F6), 'Il y a 7j',     'facture'),
    _Tx('Karim A.',          'كريم أ.',           2000, Icons.person_rounded,              const Color(0xFF3B82F6), 'Il y a 9j',     'envoi'),
  ];

  List<_Tx> get _filtered => _filter == 'tous'
      ? _all
      : _all.where((t) => t.type == _filter).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RC.bg,
      appBar: AppBar(
        backgroundColor: RC.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Historique  ·  السجل', style: RT.headingLg),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Summary row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Expanded(child: _SumCard(label: 'Reçu  ·  مستلم',  dzd: 7000, positive: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _SumCard(label: 'Envoyé  ·  مرسل', dzd: 11110, positive: false)),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Filter chips — simple, 3 options only
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _FilterChip(label: 'Tout  ·  الكل',      id: 'tous',    active: _filter == 'tous',    onTap: () => setState(() => _filter = 'tous')),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Envois  ·  تحويلات', id: 'envoi',   active: _filter == 'envoi',   onTap: () => setState(() => _filter = 'envoi')),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Factures  ·  فواتير',id: 'facture', active: _filter == 'facture', onTap: () => setState(() => _filter = 'facture')),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Transaction list
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (_, i) => _TxCard(tx: _filtered[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SumCard extends StatelessWidget {
  const _SumCard({required this.label, required this.dzd, required this.positive});
  final String label;
  final int dzd;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final color = positive ? RC.green : RC.red;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(kCardRadius),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: RT.caption),
          const SizedBox(height: 4),
          Text(
            '${positive ? '+' : '-'} ${_fmt(dzd)} DZD',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }

  static String _fmt(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.id, required this.active, required this.onTap});
  final String label;
  final String id;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: active ? RC.greenDim : RC.surface,
              borderRadius: BorderRadius.circular(kChipRadius),
              border: Border.all(color: active ? RC.green : RC.border2, width: active ? 2 : 1),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11, fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                color: active ? RC.green : RC.textSecond,
              ),
            ),
          ),
        ),
      );
}

class _TxCard extends StatelessWidget {
  const _TxCard({required this.tx});
  final _Tx tx;

  @override
  Widget build(BuildContext context) {
    final isPos = tx.amountDzd > 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RC.surface,
        borderRadius: BorderRadius.circular(kCardRadius),
        border: Border.all(color: RC.border),
      ),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: tx.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(tx.icon, color: tx.color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.name, style: RT.headingMd.copyWith(fontSize: 16)),
                const SizedBox(height: 2),
                Text('${tx.arabicName}  ·  ${tx.date}', style: RT.caption),
              ],
            ),
          ),
          Text(
            '${isPos ? '+' : ''}${_fmt(tx.amountDzd)} DZD',
            style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700,
              color: isPos ? RC.green : RC.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  static String _fmt(int v) {
    final s = v.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return (v < 0 ? '-' : '') + buf.toString();
  }
}

class _Tx {
  const _Tx(this.name, this.arabicName, this.amountDzd, this.icon, this.color, this.date, this.type);
  final String name;
  final String arabicName;
  final int amountDzd;
  final IconData icon;
  final Color color;
  final String date;
  final String type;
}
