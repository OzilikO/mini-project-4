import 'package:material_ui/material_ui.dart';

/// Colors of the app, taken from the Mini Project 4 layout: a dark brown top
/// that fades into a warm orange, dark rounded boxes, and a sunflower-yellow
/// accent for Vincent van Gogh.
class StudioColors {
  static const backgroundTop = Color(0xFF241510);
  static const backgroundMiddle = Color(0xFF6B3A22);
  static const backgroundBottom = Color(0xFFE9A26C);
  static const boxTop = Color(0xFF3B1F12);
  static const boxBottom = Color(0xFF120804);
  static const cream = Color(0xFFF5E6CC);
  static const muted = Color(0xFFC9AE91);
  static const sunflower = Color(0xFFF2B632);
  static const starryBlue = Color(0xFF2E4A8B);
  static const error = Color(0xFFFF8A80);
}

/// The background gradient of the whole screen.
const studioBackground = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    StudioColors.backgroundTop,
    StudioColors.backgroundMiddle,
    StudioColors.backgroundBottom,
  ],
  stops: [0.0, 0.55, 1.0],
);

/// The look of the dark boxes (image, prompt, chat, message input).
BoxDecoration studioBox({double radius = 18}) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  gradient: const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [StudioColors.boxTop, StudioColors.boxBottom],
  ),
  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
  boxShadow: const [
    BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 4)),
  ],
);

ThemeData buildStudioTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    // "serif" is the Noto Serif font that comes with Android.
    fontFamily: 'serif',
    colorScheme: ColorScheme.fromSeed(
      seedColor: StudioColors.sunflower,
      brightness: Brightness.dark,
      primary: StudioColors.sunflower,
    ),
    scaffoldBackgroundColor: StudioColors.backgroundTop,
    inputDecorationTheme: const InputDecorationTheme(
      border: InputBorder.none,
      hintStyle: TextStyle(
        color: StudioColors.muted,
        fontStyle: FontStyle.italic,
      ),
    ),
  );
}
