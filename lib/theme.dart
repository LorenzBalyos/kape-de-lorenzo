import 'package:flutter/material.dart';

/// Warm, café-inspired palette.
class AppColors {
  static const cream = Color(0xFFF6EFE6);
  static const latte = Color(0xFFE9DCCB);
  static const sand = Color(0xFFD8C3A5);
  static const caramel = Color(0xFFC0884F);
  static const mocha = Color(0xFF8A5A3C);
  static const espresso = Color(0xFF2B1B14);
  static const muted = Color(0xFF8C7B6E);

  /// Warm caramel-brown of the printed menu board.
  static const board = Color(0xFF8F5B1B);
}

/// Elegant serif used for headings.
TextStyle serif(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.espresso,
  double height = 1.1,
}) {
  return TextStyle(
    // Bundled DM Serif Display, so headings look the same on phone and web.
    fontFamily: 'DMSerif',
    // Roboto fills in symbols the serif font lacks, like ₱.
    fontFamilyFallback: const ['Roboto'],
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: 0,
  );
}

String peso(num value) => '₱${_commas(value.round().toString())}';

/// Receipt-style money: 1234.5 → "1,234.50"
String money(num value) {
  final parts = value.toStringAsFixed(2).split('.');
  return '${_commas(parts[0])}.${parts[1]}';
}

String _commas(String digits) => digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
