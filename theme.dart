import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet dari uang kertas rupiah: hijau tua sebagai alas, kertas gading sebagai tinta.
class C {
  static const bg = Color(0xFF0E2A23), sheet = Color(0xFF15382F), line = Color(0xFF2F5A4C);
  static const ink = Color(0xFFEFE9D8), mute = Color(0xFF8FA79B), dash = Color(0x99EFE9D8), warn = Color(0xFFF2594B);
}

const mon = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];

String rp(int v) {
  final s = v.abs().toString(), b = StringBuffer(v < 0 ? '-Rp ' : 'Rp ');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

/// Satu keluarga huruf (Bricolage Grotesque), dibedakan lewat bobot dan ukuran.
TextStyle ty(double size, {FontWeight w = FontWeight.w500, Color c = C.ink, double? ls, double? h}) =>
    GoogleFonts.bricolageGrotesque(fontSize: size, fontWeight: w, color: c, letterSpacing: ls, height: h);

ThemeData buildTheme() => ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: C.bg,
      colorScheme: const ColorScheme.dark(primary: C.ink, onPrimary: C.bg, surface: C.sheet, onSurface: C.ink, error: C.warn),
      textTheme: GoogleFonts.bricolageGrotesqueTextTheme(ThemeData.dark().textTheme).apply(bodyColor: C.ink, displayColor: C.ink),
    );
