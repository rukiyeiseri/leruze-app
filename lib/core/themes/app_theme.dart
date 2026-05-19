import 'package:flutter/material.dart';

class AppColors {
  // ── Nötr taban ─────────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF5F4FA);   // hafif lavanta-beyaz
  static const Color surface = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF12101F);       // koyu indigo (metin, ikon)
  static const Color secondary = Color(0xFF545270);     // mat indigo-gri
  static const Color hint = Color(0xFF9E9CB8);          // açık indigo-gri
  static const Color divider = Color(0xFFEEEDF8);       // neredeyse görünmez

  // ── Marka aksanı (interaktif: buton, seçili durum, odak) ───────────────────
  static const Color accent = Color(0xFF6F6DE8);        // #6F6DE8 canlı mor
  static const Color accentLight = Color(0xFFEEEDFF);   // mor badge arka planı

  // ── Koyu banner üzerinde soluk metin ────────────────────────────────────────
  static const Color onPrimaryMuted = Color(0xFFB8B7E0); // lavanta-gri

  // ── Semantik renkler ────────────────────────────────────────────────────────
  static const Color boycottRed = Color(0xFFFF4D7A);    // sıcak pembe-kırmızı
  static const Color boycottRedLight = Color(0xFFFFE8F0);
  static const Color warningYellow = Color(0xFFB87800); // koyu amber (metin)
  static const Color warningYellowLight = Color(0xFFFFD996); // #FFD996 altın (arka plan)
  static const Color ecoGreen = Color(0xFF008F64);      // #008F64 koyu zümrüt
  static const Color ecoGreenLight = Color(0xFF9FF3BE); // #9FF3BE nane (arka plan)

  // ── Bölüm renkleri (her sekme farklı canlı renk) ────────────────────────────
  static const Color sectionPanel = Color(0xFF6F6DE8);      // Panel    → mor
  static const Color sectionAktivite = Color(0xFF79F2FF);   // Aktivite → cyan
  static const Color sectionTakvim = Color(0xFFFFD996);     // Takvim   → altın
  static const Color sectionRehber = Color(0xFF9FF3BE);     // Rehber   → nane
  static const Color sectionBoykot = Color(0xFFFFB0F6);     // Boykot   → pembe

  // ── Kategori grafik renkleri (6 palet rengi) ────────────────────────────────
  static const Color catGiyim = Color(0xFF6F6DE8);      // mor
  static const Color catTeknoloji = Color(0xFF79F2FF);  // cyan
  static const Color catEnerji = Color(0xFFFFD996);     // altın
  static const Color catGida = Color(0xFF008F64);       // yeşil
  static const Color catUlasim = Color(0xFFFFB0F6);     // pembe
  static const Color catDiger = Color(0xFF9FF3BE);      // nane
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.background,
        cardTheme: const CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.surface,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            elevation: 0,
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
          ),
          hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: IconThemeData(color: AppColors.primary),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
            letterSpacing: -2,
            height: 1,
          ),
          headlineLarge: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            letterSpacing: -0.5,
          ),
          headlineMedium: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            letterSpacing: -0.3,
          ),
          titleLarge: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
            letterSpacing: -0.2,
          ),
          titleMedium: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
          bodyLarge: TextStyle(
            fontSize: 15,
            color: AppColors.primary,
            height: 1.5,
          ),
          bodyMedium: TextStyle(
            fontSize: 13,
            color: AppColors.secondary,
            height: 1.5,
          ),
          labelSmall: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.secondary,
            letterSpacing: 1.0,
          ),
        ),
      );
}
