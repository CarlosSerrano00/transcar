import 'package:material_ui/material_ui.dart';

abstract final class TranscarColors {
  static const background = Color(0xff100c0b);
  static const warmBrown = Color(0xff50342f);
  static const surface = Color(0xe63a2b29);
  static const surfaceDark = Color(0xf21e1817);
  static const border = Color(0x55d1bcb2);
  static const text = Color(0xfff9f4f1);
  static const muted = Color(0xffcbbab2);
  static const alert = Color(0xffec6a43);
  static const alertBackground = Color(0xff4b2520);
}

ThemeData transcarTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xffd4c2b9),
        brightness: Brightness.dark,
      ).copyWith(
        primary: TranscarColors.text,
        surface: TranscarColors.surfaceDark,
        error: TranscarColors.alert,
        onSurface: TranscarColors.text,
      );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: TranscarColors.background,
    fontFamily: 'Roboto',
    textTheme: Typography.material2021(platform: TargetPlatform.android).white
        .apply(
          bodyColor: TranscarColors.text,
          displayColor: TranscarColors.text,
        ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: TranscarColors.text,
      inactiveTrackColor: TranscarColors.border,
      thumbColor: TranscarColors.text,
      overlayColor: Color(0x22ffffff),
    ),
  );
}

class TranscarBackground extends StatelessWidget {
  const TranscarBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          TranscarColors.warmBrown,
          TranscarColors.background,
          Colors.black,
        ],
        stops: [0, 0.68, 1],
      ),
    ),
    child: child,
  );
}

class TranscarCard extends StatelessWidget {
  const TranscarCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: TranscarColors.surface,
      borderRadius: BorderRadius.circular(26),
      border: Border.all(color: TranscarColors.border),
    ),
    child: child,
  );
}

class TranscarBadge extends StatelessWidget {
  const TranscarBadge({super.key, required this.label, this.alert = false});
  final String label;
  final bool alert;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
    decoration: BoxDecoration(
      color: alert
          ? TranscarColors.alertBackground
          : TranscarColors.surfaceDark,
      borderRadius: BorderRadius.circular(30),
      border: Border.all(
        color: alert ? TranscarColors.alert : TranscarColors.border,
      ),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: alert ? const Color(0xffffb69d) : TranscarColors.text,
      ),
    ),
  );
}

class TranscarButton extends StatelessWidget {
  const TranscarButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.secondary = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool secondary;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: secondary
            ? TranscarColors.surfaceDark
            : TranscarColors.text,
        foregroundColor: secondary
            ? TranscarColors.text
            : TranscarColors.background,
        disabledBackgroundColor: const Color(0xff4c4240),
        disabledForegroundColor: const Color(0xffa99c98),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: secondary ? TranscarColors.border : Colors.transparent,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20),
            const SizedBox(width: 10),
          ],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    ),
  );
}
