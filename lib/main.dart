import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:byd_properties/core/supabase_service.dart';
import 'package:byd_properties/core/app_router.dart';

// ── BYD Brand Colors ────────────────────────────────────────────────────────
const kNavy      = Color(0xFF1C2D37);
const kNavyDark  = Color(0xFF0B132B);
const kNavyLight = Color(0xFF243845);
const kGold      = Color(0xFFDF9F3D);
const kGoldLight = Color(0xFFE8B35A);
const kCream     = Color(0xFFF4F1EC);
const kCreamDark = Color(0xFFE8E3D8);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  runApp(
    const ProviderScope(
      child: BydPropertiesApp(),
    ),
  );
}

class BydPropertiesApp extends ConsumerWidget {
  const BydPropertiesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'BYD Properties',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kNavy,
          primary: kNavy,
          secondary: kGold,
          surface: Colors.white,
        ).copyWith(
          primary: kNavy,
          secondary: kGold,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: kCream,
        // Playfair Display for headlines, Inter for body
        textTheme: GoogleFonts.interTextTheme().copyWith(
          displayLarge: GoogleFonts.playfairDisplay(
            fontSize: 48, fontWeight: FontWeight.w700, color: kNavy, height: 1.1),
          displayMedium: GoogleFonts.playfairDisplay(
            fontSize: 36, fontWeight: FontWeight.w700, color: kNavy, height: 1.2),
          displaySmall: GoogleFonts.playfairDisplay(
            fontSize: 28, fontWeight: FontWeight.w700, color: kNavy, height: 1.2),
          headlineMedium: GoogleFonts.playfairDisplay(
            fontSize: 22, fontWeight: FontWeight.w700, color: kNavy),
          headlineSmall: GoogleFonts.playfairDisplay(
            fontSize: 18, fontWeight: FontWeight.w700, color: kNavy),
          titleLarge: GoogleFonts.inter(
            fontSize: 16, fontWeight: FontWeight.w600, color: kNavy),
          bodyLarge: GoogleFonts.inter(
            fontSize: 15, fontWeight: FontWeight.w400, color: kNavy),
          bodyMedium: GoogleFonts.inter(
            fontSize: 13, fontWeight: FontWeight.w400, color: kNavy),
          labelSmall: GoogleFonts.inter(
            fontSize: 10, fontWeight: FontWeight.w700,
            letterSpacing: 1.5, color: kNavy),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: kNavy),
          titleTextStyle: GoogleFonts.playfairDisplay(
            color: kNavy, fontSize: 20, fontWeight: FontWeight.w700),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kGold,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
            elevation: 0,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: kGold,
            side: const BorderSide(color: kGold, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withOpacity(0.9),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide: const BorderSide(color: kGold, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          hintStyle: GoogleFonts.inter(color: Colors.grey[400], fontSize: 14),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: kNavy,
          indicatorColor: kGold.withOpacity(0.2),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: kGold, size: 24);
            }
            return IconThemeData(color: Colors.white.withOpacity(0.5), size: 24);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return GoogleFonts.inter(
                color: kGold, fontSize: 11, fontWeight: FontWeight.w700);
            }
            return GoogleFonts.inter(
              color: Colors.white.withOpacity(0.5), fontSize: 11);
          }),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          height: 64,
        ),
      ),
      routerConfig: router,
    );
  }
}
