import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_nu_mart_app/pages/webview_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
    ));

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NU Mart',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const WebviewPage(),
    );
  }
}
