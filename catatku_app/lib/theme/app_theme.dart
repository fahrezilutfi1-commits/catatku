import 'package:flutter/material.dart';

/// Palet warna bertema "buku catatan keuangan" — konsisten dengan versi web.
class AppColors {
  static const paper = Color(0xFFF6F1E4);
  static const paper2 = Color(0xFFEFE8D6);
  static const ink = Color(0xFF1E2A22);
  static const inkSoft = Color(0xFF4A5A4E);
  static const green = Color(0xFF2F5233);
  static const greenDeep = Color(0xFF1F3A24);
  static const gold = Color(0xFFC99A2E);
  static const goldSoft = Color(0xFFE9D9A8);
  static const rose = Color(0xFF9C3F2C);
  static const line = Color(0xFFD3C7A6);
  static const white = Color(0xFFFFFDF7);
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.paper,
    fontFamily: 'Roboto',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.green,
      primary: AppColors.green,
      secondary: AppColors.gold,
      surface: AppColors.white,
      error: AppColors.rose,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.greenDeep,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: 'Georgia',
        fontWeight: FontWeight.w700,
        fontSize: 22,
        color: AppColors.greenDeep,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: const BorderSide(color: AppColors.ink, width: 1.6),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.paper,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppColors.ink, width: 1.6),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppColors.ink, width: 1.6),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: AppColors.green, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: AppColors.ink, width: 1.6),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontFamily: 'Georgia',
        fontWeight: FontWeight.w700,
        color: AppColors.greenDeep,
      ),
      titleMedium: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
      bodyMedium: TextStyle(color: AppColors.inkSoft),
    ),
  );
}

/// Label kotak kuning kecil (dipakai sebagai judul tiap bagian, sesuai
/// format tugas: setiap bagian punya "eyebrow" berwarna kuning).
class YellowLabel extends StatelessWidget {
  final String text;
  const YellowLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.02,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.gold,
          border: Border.all(color: AppColors.ink, width: 1.6),
          boxShadow: const [
            BoxShadow(color: AppColors.ink, offset: Offset(2.5, 2.5)),
          ],
        ),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.w700,
            fontSize: 11,
            letterSpacing: 1.2,
            color: AppColors.greenDeep,
          ),
        ),
      ),
    );
  }
}
