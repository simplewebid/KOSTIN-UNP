import 'package:flutter/material.dart';

abstract final class Design {
  static const green = Color(0xff126b57),
      ink = Color(0xff172420),
      muted = Color(0xff5e6b65),
      paper = Color(0xfff7f8f6),
      line = Color(0xffdde4df),
      mint = Color(0xffe7f2ed);
  static const inset = EdgeInsets.all(16),
      gap = SizedBox(height: 8),
      section = SizedBox(height: 24);
  static const radius = BorderRadius.all(Radius.circular(10));
  static const icon = 20.0, motion = Duration(milliseconds: 160);
  static const title = TextStyle(
          fontSize: 26, height: 1.15, fontWeight: FontWeight.w600, color: ink),
      heading = TextStyle(
          fontSize: 18, height: 1.25, fontWeight: FontWeight.w600, color: ink),
      price =
          TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: green),
      meta = TextStyle(fontSize: 14, height: 1.4, color: muted);
  static ThemeData get theme {
    const border = OutlineInputBorder(
        borderRadius: radius, borderSide: BorderSide(color: line));
    return ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(
            seedColor: green,
            primary: green,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: ink,
            secondaryContainer: mint),
        appBarTheme: const AppBarTheme(
            backgroundColor: paper,
            foregroundColor: ink,
            centerTitle: false,
            scrolledUnderElevation: 0,
            titleTextStyle: heading),
        dividerTheme: const DividerThemeData(color: line, thickness: 1),
        inputDecorationTheme: const InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: border,
            enabledBorder: border,
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
        filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
                minimumSize: const Size(48, 48),
                shape: const RoundedRectangleBorder(borderRadius: radius))),
        outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                shape: const RoundedRectangleBorder(borderRadius: radius))),
        chipTheme: const ChipThemeData(
            selectedColor: mint,
            shape: RoundedRectangleBorder(borderRadius: radius)),
        cardTheme: const CardThemeData(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: radius, side: BorderSide(color: line))),
        snackBarTheme: const SnackBarThemeData(
            backgroundColor: ink, behavior: SnackBarBehavior.floating));
  }
}

class ReadingWidth extends StatelessWidget {
  const ReadingWidth({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680), child: child));
}
