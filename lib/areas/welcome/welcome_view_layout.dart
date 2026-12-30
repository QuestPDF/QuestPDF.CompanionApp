import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/font_awesome_icons.dart';
import '../../shared/questpdf_urls.dart';
import '../../theme/app_theme.dart';
import 'welcome_view_automatic_launch.dart';
import 'welcome_view_background.dart';
import 'welcome_view_connection_error.dart';
import 'welcome_view_button.dart';
import 'welcome_view_colors.dart';
import 'welcome_view_settings.dart';
import 'welcome_view_update.dart';
import 'welcome_view_version.dart';

class WelcomeViewLayout extends StatelessWidget {
  const WelcomeViewLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = WelcomeViewColors.of(context);

    return Stack(
      children: [
        const Positioned.fill(child: WelcomeViewBackground()),
        Positioned(top: 0, left: 0, right: 0, height: AppSizes.barHeight, child: buildTitlebarSurface(colors)),
        // the background reaches behind the title bar, but the content stays below it
        Positioned.fill(
          top: AppSizes.barHeight,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Companion App",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontSize: 36,
                        letterSpacing: -0.9,
                        height: 1.125,
                        color: colors.title,
                        shadows: colors.titleShadows,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 36),
                    buildMenuCard(context),
                    const SizedBox(height: 30),
                    const WelcomeViewVersion(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // The title bar is see-through, like the navigation bar of the website.
  // The line starts where the surface ends, so the surface does not dull its color.
  Widget buildTitlebarSurface(WelcomeViewColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: ColoredBox(color: colors.bar)),
        SizedBox(height: 1, child: ColoredBox(color: colors.barLine)),
      ],
    );
  }

  Widget buildMenuCard(BuildContext context) {
    final colors = WelcomeViewColors.of(context);
    final borderRadius = BorderRadius.circular(16);

    final card = Card(
      color: colors.card,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      child: Column(
        children: [
          WelcomeViewButton(
            label: "Getting started",
            icon: FontAwesomeIcons.rocket,
            onClick: () => launchUrl(Uri.parse(QuestPdfUrls.companionGettingStarted)),
          ),
          const Divider(),
          WelcomeViewButton(
            label: "License",
            icon: FontAwesomeIcons.license,
            onClick: () => launchUrl(Uri.parse(QuestPdfUrls.pricing)),
          ),
          const Divider(),
          WelcomeViewButton(
            label: "Shortcuts",
            icon: FontAwesomeIcons.keyboard,
            onClick: () => launchUrl(Uri.parse(QuestPdfUrls.companionShortcuts)),
          ),
          const Divider(),
          const WelcomeViewSettings(),
          const WelcomeViewConnectionError(),
          const WelcomeViewAutomaticLaunch(),
          const WelcomeViewUpdate(),
        ],
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: borderRadius, boxShadow: colors.cardShadows),
      child: DividerTheme(
        data: DividerTheme.of(context).copyWith(color: colors.cardDivider),
        child: CustomPaint(
          foregroundPainter: _CardBorderPainter(
            topColor: colors.cardBorderTop,
            color: colors.cardBorder,
            borderRadius: borderRadius,
          ),
          child: card,
        ),
      ),
    );
  }
}

// a border lit a little from above, as Flutter's own borders cannot have a gradient
class _CardBorderPainter extends CustomPainter {
  final Color topColor;
  final Color color;
  final BorderRadius borderRadius;

  const _CardBorderPainter({required this.topColor, required this.color, required this.borderRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final outline = borderRadius.toRRect(bounds);

    final paint = Paint()..color = color;

    // Flutter dithers a gradient even between equal colors
    if (topColor != color) {
      final gradient = LinearGradient(begin: Alignment.topCenter, end: Alignment.center, colors: [topColor, color]);

      paint
        ..color = Colors.black
        ..shader = gradient.createShader(bounds);
    }

    canvas.drawDRRect(outline, outline.deflate(1), paint);
  }

  @override
  bool shouldRepaint(_CardBorderPainter oldDelegate) {
    return oldDelegate.topColor != topColor || oldDelegate.color != color || oldDelegate.borderRadius != borderRadius;
  }
}
