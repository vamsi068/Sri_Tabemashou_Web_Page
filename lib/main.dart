import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'state/storefront_controller.dart';
import 'theme/app_theme.dart';

void main() => runApp(const TabemashouApp());

class TabemashouApp extends StatelessWidget {
  const TabemashouApp({super.key, this.controller});

  final StorefrontController? controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sri Tabemashou',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.cream,
      ),
      home: HomePage(controller: controller),
    );
  }
}
