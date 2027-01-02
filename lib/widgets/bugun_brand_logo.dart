import 'package:flutter/material.dart';

/// Uses the original BUGÜN wordmark when the image asset is present.
/// A branded text-and-star fallback keeps headers readable when it is absent.
class BugunBrandLogo extends StatelessWidget {
  final double width;
  final double height;
  final double? fontSize;

  const BugunBrandLogo({
    super.key,
    this.width = 260,
    this.height = 104,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final imageWidth = fontSize == null ? width : fontSize! * 8.8;
    final imageHeight = fontSize == null ? height : fontSize! * 4.1;
    final textSize = fontSize ?? 30;
    return Semantics(
      label: 'BUGÜN',
      image: true,
      child: SizedBox(
        width: imageWidth,
        height: imageHeight,
        child: Image.asset(
          'assets/images/bugun_brand_wordmark.png.png',
          width: imageWidth,
          height: imageHeight,
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(
                Icons.star_rounded,
                color: const Color(0xFFE97824),
                size: textSize * 1.25,
              ),
              const SizedBox(width: 3),
              Text(
                'BUGÜN',
                style: TextStyle(
                  color: const Color(0xFF263B50),
                  fontSize: textSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared, fixed-size city/profile action used by all main app bars.
class BugunHeaderActionButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  const BugunHeaderActionButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        iconSize: 24,
        alignment: Alignment.center,
        splashRadius: 22,
        visualDensity: VisualDensity.standard,
        icon: Icon(icon),
      ),
    );
  }
}

/// One shared app-bar layout for all four primary sections.
class BugunMainAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;
  final Color backgroundColor;

  const BugunMainAppBar({
    super.key,
    required this.title,
    required this.actions,
    this.bottom,
    this.backgroundColor = const Color(0xFFFFF0DF),
  });

  static const double toolbarHeight = 104;

  @override
  Size get preferredSize => Size.fromHeight(
        toolbarHeight + (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    return AppBar(
      primary: true,
      toolbarHeight: toolbarHeight,
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 16,
      actionsPadding: const EdgeInsets.only(right: 8),
      backgroundColor: backgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      title: title,
      actions: actions,
      bottom: bottom,
    );
  }
}
