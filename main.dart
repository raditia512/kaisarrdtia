import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light, systemNavigationBarColor: C.bg));
  runApp(MaterialApp(
    title: 'Sisa',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: Home(Store(await SharedPreferences.getInstance())),
  ));
}
