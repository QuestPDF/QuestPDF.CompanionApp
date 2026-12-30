import 'package:flutter/material.dart';

// the colors of everything on top of the welcome screen background, taken from the QuestPDF website
@immutable
class WelcomeViewColors {
  // the see-through surface of the title bar, and the line below it
  final Color bar;
  final Color barLine;

  final Color title;
  final List<Shadow> titleShadows;
  final Color textSecondary;

  final Color card;

  // the border fades from the top color to the other one, halfway down the card
  final Color cardBorderTop;
  final Color cardBorder;

  final Color cardDivider;
  final List<BoxShadow> cardShadows;

  const WelcomeViewColors._({
    required this.bar,
    required this.barLine,
    required this.title,
    required this.titleShadows,
    required this.textSecondary,
    required this.card,
    required this.cardBorderTop,
    required this.cardBorder,
    required this.cardDivider,
    required this.cardShadows,
  });

  static const light = WelcomeViewColors._(
    bar: Color(0x66FFFFFF),
    barLine: Color(0x241446A0),
    title: Color(0xFF142630),
    // a faint white glow lifts the title off the blue
    titleShadows: [
      Shadow(color: Color(0x59FFFFFF), blurRadius: 4),
      Shadow(color: Color(0x99FFFFFF), blurRadius: 20),
    ],
    textSecondary: Color(0xFF47505A),
    card: Color(0xFFFFFFFF),
    cardBorderTop: Color(0x331446A0),
    cardBorder: Color(0x331446A0),
    cardDivider: Color(0xFFD3DFF2),
    cardShadows: [
      BoxShadow(color: Color(0x0A101828), offset: Offset(0, 1), blurRadius: 2),
      BoxShadow(color: Color(0x29101828), offset: Offset(0, 16), blurRadius: 40, spreadRadius: -20),
    ],
  );

  static const dark = WelcomeViewColors._(
    bar: Color(0x4005090F),
    barLine: Color(0x1F92BDFB),
    title: Color(0xFFF3F6FB),
    titleShadows: [],
    textSecondary: Color(0xFFA9B6C1),
    // the see-through card of the website: #141921 on the plain page, and bluer where the glows show through.
    // A shadow would show through as well.
    card: Color(0x45282E38),
    cardBorderTop: Color(0x29D0D8E4),
    cardBorder: Color(0x1AD0D8E4),
    cardDivider: Color(0x1AD0D8E4),
    cardShadows: [],
  );

  static WelcomeViewColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
