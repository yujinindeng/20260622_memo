import 'package:flutter/material.dart';
import 'package:memo/pages/splash_page.dart';
import 'pages/splash_page.dart';

void main() {
  runApp(const MemoApp());
}

class MemoApp extends StatelessWidget {
  const MemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Memo",
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xffF8F8F6),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xffF2E9D6),
        ),

        fontFamily: "Pretendard",
      ),

      home: const SplashPage(),
    );
  }
}