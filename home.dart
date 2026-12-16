import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'store.dart';
import 'theme.dart';

class Home extends StatelessWidget {
  const Home(this.s, {super.key});
  final Store s;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: s,
        builder: (context, _) => Scaffold(
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showModalBottomSheet(
                context: context, isScrollControlled: true, showDragHandle: true, backgroundColor: C.sheet, builder: (_) => AddSheet(s)),
            backgroundColor: C.ink,
            foregroundColor: C.bg,
            elevation: 0,
            shape: const StadiumBorder(),
            icon: const Icon(Icons.add_rounded),
            label: Text('Catat', style: ty(16, w: FontWeight.w800, c: C.bg)),
          ),
          body: SafeArea(
            child: ListView(padding: const EdgeInsets.fromLTRB(24, 12, 24, 120), children: [
              Row(children: [
                Text('Sisa', style: ty(22, w: FontWeight.w800)),
                const Spacer(),
                Text('${mon[DateTime.now().month - 1]} ${DateTime.now().year}', style: ty(14, c: C.mute)),
              ]),
              const SizedBox(height: 36),
              _hero(),
              const SizedBox(height: 28),
              _ledger(context),
              const SizedBox(height: 44),
              _week(),
              ..._cats(),
              const SizedBox(height: 44),
              ..._list(context),
            ]),
          ),
        ),
      );

  // Angka utamanya ditulis sebagai kalimat, supaya terbaca seperti jawaban, bukan dasbor.
  Widget _hero() {
    final l = s.todayLeft;
    final line = l > 0
        ? 'Hari ini kamu masih bisa pakai ${rp(l)}.'
        : l == 0
            ? 'Jatah hari ini sudah habis.'
            : 'Hari ini kamu lewat ${rp(-l)} dari jatah.';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(line, style: ty(42, w: FontWeight.w700, c: l < 0 ? C.warn : C.ink, ls: -1.5, h: 1.05)),
      const SizedBox(height: 14),
      Text('Jatah harian ${rp(s.allowance)}, dari sisa anggaran dibagi ${s.daysLeft} hari tersisa.', style: ty(14, c: C.mute, h: 1.4)),
    ]);
  }

  Widget _ledger(BuildContext context) {
    final used = (s.spent / s.budget).clamp(0.0, 1.0).toDouble();
    Widget row(String k, String v, {VoidCallback? tap}) => InkWell(
          onTap: tap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(children: [
              Text(k, style: ty(15, c: C.mute)),
              const Spacer(),
              Text(v, style: ty(16, w: FontWeight.w700)),
              if (tap != null) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.edit_outlined, size: 15, color: C.mute)),
            ]),
          ),
        );
    return Column(children: [
      LinearProgressIndicator(value: used, minHeight: 3, backgroundColor: C.line, color: used > .9 ? C.warn : C.ink),
      row('Sisa anggaran bulan ini', rp(s.budget - s.spent), tap: () => _budget(context)),
      const Divider(height: 1, color: C.line),
      row('Pemasukan bulan ini', rp(s.earned)),
    ]);
  }

  void _budget(BuildContext context) {
    final c = TextEditingController(text: '${s.budget}');
    showDialog(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: C.sheet,
        title: Text('Anggaran bulanan', style: ty(20, w: FontWeight.w700)),
        content: TextField(
            controller: c,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(prefixText: 'Rp ')),
        actions: [
          TextButton(
              onPressed: () {
                s.setBudget(int.tryParse(c.text) ?? 0);
                Navigator.pop(d);
              },
              child: const Text('Simpan'))
        ],
      ),
    );
  }

  Widget _week() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('Seminggu terakhir', style: ty(20, w: FontWeight.w700)),
          const Spacer(),
          Text('garis putus = jatah harian', style: ty(12, c: C.mute)),
        ]),
        const SizedBox(height: 18),
        SizedBox(
          height: 140,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (_, t, __) => CustomPaint(size: Size.infinite, painter: _Week(s.week, s.allowance, t)),
          ),
        ),
      ]);

  List<Widget> _cats() {
    final t = s.byCat, sum = t.fold(0, (a, b) => a + b);
    if (sum == 0) return [];
    return [
      const SizedBox(height: 44),
      Text('Bulan ini habis untuk', style: ty(20, w: FontWeight.w700)),
      const SizedBox(height: 18),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Row(children: [
          for (var i = 0; i < t.length; i++)
            if (t[i] > 0) Expanded(flex: t[i], child: Container(height: 14, color: cats[i].$2)),
        ]),
      ),
      const SizedBox(height: 8),
      for (var i = 0; i < t.length; i++)
        if (t[i] > 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(children: [
              Container(width: 9, height: 9, decoration: BoxDecoration(color: cats[i].$2, shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Text(cats[i].$1, style: ty(15)),
              const Spacer(),
              Text(rp(t[i]), style: ty(15, w: FontWeight.w700)),
            ]),
          ),
    ];
  }

  List<Widget> _list(BuildContext context) {
    if (s.txns.isEmpty) {
      return [Text('Belum ada catatan. Ketuk Catat setiap kali uang keluar, jatah harianmu langsung terhitung.', style: ty(18, c: C.mute, h: 1.4))];
    }
    final g = <DateTime, List<Txn>>{};
    for (final t in s.txns) {
      (g[DateTime(t.at.year, t.at.month, t.at.day)] ??= []).add(t);
    }
    final now = DateTime.now(), today = DateTime(now.year, now.month, now.day);
    String name(DateTime d) {
      final k = today.difference(d).inDays;
      return k == 0
          ? 'Hari ini'
          : k == 1
              ? 'Kemarin'
              : '${d.day} ${mon[d.month - 1]}';
    }

    return [
      for (final e in g.entries) ...[
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 4),
          child: Row(children: [
            Text(name(e.key), style: ty(20, w: FontWeight.w700)),
            const Spacer(),
            Text(rp(e.value.where((t) => !t.income).fold(0, (a, t) => a + t.amount)), style: ty(14, c: C.mute)),
          ]),
        ),
        for (final t in e.value)
          Dismissible(
            key: ObjectKey(t),
            direction: DismissDirection.endToStart,
            background: Container(alignment: Alignment.centerRight, child: const Icon(Icons.delete_outline_rounded, color: C.warn)),
            onDismissed: (_) {
              s.remove(t);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Dihapus'), action: SnackBarAction(label: 'Urungkan', onPressed: () => s.add(t))));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(children: [
                Container(width: 9, height: 9, decoration: BoxDecoration(color: cats[t.cat].$2, shape: BoxShape.circle)),
                const SizedBox(width: 14),
                Text(t.income ? 'Pemasukan' : cats[t.cat].$1, style: ty(16)),
                const Spacer(),
                Text('${t.income ? '+' : '−'}${rp(t.amount)}', style: ty(16, w: FontWeight.w700)),
              ]),
            ),
          ),
      ],
    ];
  }
}

class _Week extends CustomPainter {
  _Week(this.v, this.cap, this.t);
  final List<int> v;
  final int cap;
  final double t;
  static const d = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];

  @override
  void paint(Canvas c, Size z) {
    final mx = [...v, cap, 1].reduce((a, b) => a > b ? a : b) * 1.15, h = z.height - 24, w = z.width / 7;
    for (var i = 0; i < 7; i++) {
      final today = i == 6, bh = (h * v[i] / mx * t).clamp(3.0, h).toDouble();
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(i * w + w * .2, h - bh, w * .6, bh), const Radius.circular(5)),
          Paint()..color = today ? (v[i] > cap ? C.warn : C.ink) : C.line);
      final p = TextPainter(
          text: TextSpan(text: d[DateTime.now().subtract(Duration(days: 6 - i)).weekday - 1], style: ty(12, w: FontWeight.w700, c: today ? C.ink : C.mute)),
          textDirection: TextDirection.ltr)
        ..layout();
      p.paint(c, Offset(i * w + (w - p.width) / 2, z.height - 15));
    }
    final y = h - h * cap / mx;
    for (var x = 0.0; x < z.width; x += 9) {
      c.drawLine(Offset(x, y), Offset(x + 4, y), Paint()..color = C.dash..strokeWidth = 1.2);
    }
  }

  @override
  bool shouldRepaint(_Week o) => true;
}

class AddSheet extends StatefulWidget {
  const AddSheet(this.s, {super.key});
  final Store s;
  @override
  State<AddSheet> createState() => _AddState();
}

class _AddState extends State<AddSheet> {
  String d = '';
  bool income = false;
  int cat = 0;

  void _key(String k) {
    HapticFeedback.selectionClick();
    setState(() {
      if (k == '⌫') {
        if (d.isNotEmpty) d = d.substring(0, d.length - 1);
      } else if (d.length + k.length <= 9) {
        d = d.isEmpty && k.startsWith('0') ? '' : d + k;
      }
    });
  }

  void _save() {
    widget.s.add(Txn(int.parse(d), income ? 5 : cat, income, DateTime.now()));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final v = int.tryParse(d) ?? 0;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            for (final e in [(false, 'Keluar'), (true, 'Masuk')])
              Padding(
                padding: const EdgeInsets.only(right: 22),
                child: GestureDetector(
                    onTap: () => setState(() => income = e.$1),
                    child: Text(e.$2, style: ty(17, w: FontWeight.w800, c: income == e.$1 ? C.ink : C.mute))),
              ),
          ]),
          const SizedBox(height: 16),
          Align(alignment: Alignment.centerLeft, child: Text(rp(v), style: ty(52, w: FontWeight.w700, c: v == 0 ? C.mute : C.ink, ls: -1.5))),
          const SizedBox(height: 16),
          if (!income)
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < cats.length; i++)
                ChoiceChip(
                  label: Text(cats[i].$1),
                  selected: cat == i,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => cat = i),
                  selectedColor: cats[i].$2,
                  backgroundColor: Colors.transparent,
                  side: BorderSide(color: cat == i ? cats[i].$2 : C.line),
                  shape: const StadiumBorder(),
                  labelStyle: ty(14, w: FontWeight.w700, c: cat == i ? C.bg : C.ink),
                ),
            ]),
          const SizedBox(height: 8),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            childAspectRatio: 2.3,
            children: [
              for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '000', '0', '⌫'])
                TextButton(onPressed: () => _key(k), child: Text(k, style: ty(26))),
            ],
          ),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: v == 0 ? null : _save,
              style: FilledButton.styleFrom(backgroundColor: C.ink, foregroundColor: C.bg, shape: const StadiumBorder()),
              child: Text(income ? 'Catat pemasukan' : 'Catat pengeluaran', style: ty(16, w: FontWeight.w800, c: C.bg)),
            ),
          ),
        ]),
      ),
    );
  }
}
