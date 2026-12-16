import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Warna kategori meminjam warna pecahan uang kertas.
const cats = [
  ('Makan', Color(0xFFE8B04A)),
  ('Transport', Color(0xFF5B9BE0)),
  ('Belanja', Color(0xFFB58AE0)),
  ('Tagihan', Color(0xFFE8604F)),
  ('Hiburan', Color(0xFF6CCBA2)),
  ('Lainnya', Color(0xFFA8B3AB)),
];

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

class Txn {
  Txn(this.amount, this.cat, this.income, this.at);
  final int amount, cat;
  final bool income;
  final DateTime at;

  Map<String, dynamic> toJson() => {'a': amount, 'c': cat, 'i': income, 't': at.millisecondsSinceEpoch};
  factory Txn.fromJson(Map<String, dynamic> j) => Txn(j['a'], j['c'], j['i'], DateTime.fromMillisecondsSinceEpoch(j['t']));
}

class Store extends ChangeNotifier {
  Store(this._p)
      : budget = _p.getInt('budget') ?? 5000000,
        txns = [for (final e in jsonDecode(_p.getString('txns') ?? '[]')) Txn.fromJson(e)] {
    txns.sort((a, b) => b.at.compareTo(a.at));
  }

  final SharedPreferences _p;
  final List<Txn> txns;
  int budget;

  DateTime get _now => DateTime.now();
  Iterable<Txn> get _month => txns.where((t) => t.at.year == _now.year && t.at.month == _now.month);
  int _sum(Iterable<Txn> l, bool income) => l.where((t) => t.income == income).fold(0, (s, t) => s + t.amount);

  int get spent => _sum(_month, false);
  int get earned => _sum(_month, true);
  int get spentToday => _sum(txns.where((t) => sameDay(t.at, _now)), false);
  int get daysLeft => DateUtils.getDaysInMonth(_now.year, _now.month) - _now.day + 1;

  /// Jatah harian: sisa anggaran sebelum hari ini, dibagi hari yang tersisa (termasuk hari ini).
  int get allowance {
    final a = ((budget - (spent - spentToday)) / daysLeft).floor();
    return a < 0 ? 0 : a;
  }

  int get todayLeft => allowance - spentToday;
  List<int> get week => [for (var i = 6; i >= 0; i--) _sum(txns.where((t) => sameDay(t.at, _now.subtract(Duration(days: i)))), false)];
  List<int> get byCat => [for (var c = 0; c < cats.length; c++) _month.where((t) => !t.income && t.cat == c).fold(0, (s, t) => s + t.amount)];

  void add(Txn t) {
    txns
      ..add(t)
      ..sort((a, b) => b.at.compareTo(a.at));
    _save();
  }

  void remove(Txn t) {
    txns.remove(t);
    _save();
  }

  void setBudget(int v) {
    if (v > 0) {
      budget = v;
      _save();
    }
  }

  void _save() {
    _p.setInt('budget', budget);
    _p.setString('txns', jsonEncode([for (final t in txns) t.toJson()]));
    notifyListeners();
  }
}
