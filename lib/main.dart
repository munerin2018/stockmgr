// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、在庫一覧画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'app/stock_screen.dart';

void main() {
  runApp(const StockApp());
}

class StockApp extends StatelessWidget {
  const StockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '在庫管理ソフト',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const StockScreen(),
    );
  }
}
