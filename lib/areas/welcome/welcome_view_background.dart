import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

// the page canvas of the QuestPDF website, with the same gradients at the same positions as on its features overview.
// Light: a pale blue that melts into the page, with a soft light behind the title.
// Dark: a blue glow in each top corner, and a grain tile that keeps them from banding.
class WelcomeViewBackground extends StatelessWidget {
  const WelcomeViewBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RepaintBoundary(
      child: CustomPaint(
        painter: isDark ? const _DarkCanvasPainter() : const _LightCanvasPainter(),
        child: isDark
            ? const DecoratedBox(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/grain-dark.png'),
                    repeat: ImageRepeat.repeat,
                    alignment: Alignment.topLeft,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

// the opacities of a bell curve in even steps: a straight fade shows an edge where it ends
const _bellCurve = [1.0, 0.97, 0.882, 0.749, 0.589, 0.42, 0.265, 0.139, 0.053, 0.01, 0.0];

// reads a list of opacities, given in even steps from position 0 to 1
double _opacityAt(double position, List<double> curve) {
  final step = position.clamp(0.0, 1.0) * (curve.length - 1);
  final index = math.min(step.floor(), curve.length - 2);

  return ui.lerpDouble(curve[index], curve[index + 1], step - index)!;
}

// the distance from the center of an ellipse: 0 in the center, 1 on the edge
double _distanceInRadii(Offset point, Offset center, Size radii) {
  return Offset((point.dx - center.dx) / radii.width, (point.dy - center.dy) / radii.height).distance;
}

Color _blend(Color color, double opacity, Color background) {
  if (opacity <= 0) return background;
  return Color.alphaBlend(color.withValues(alpha: opacity), background);
}

// Flutter dithers every gradient with the same fixed pattern, so a stack of them adds up to a visible weave.
// The layers are therefore blended here, at the points of a fine mesh, and painted at once as its vertex colors.
abstract class _CanvasPainter extends CustomPainter {
  static const int meshColumns = 96;
  static const int meshRows = 64;

  static final Uint16List meshIndices = _buildMeshIndices();

  const _CanvasPainter();

  Color colorAt(Offset point, Size size);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    const pointCount = (meshColumns + 1) * (meshRows + 1);
    final positions = Float32List(pointCount * 2);
    final colors = Int32List(pointCount);

    for (var row = 0, i = 0; row <= meshRows; row++) {
      for (var column = 0; column <= meshColumns; column++, i++) {
        final point = Offset(size.width * column / meshColumns, size.height * row / meshRows);

        positions[i * 2] = point.dx;
        positions[i * 2 + 1] = point.dy;
        colors[i] = colorAt(point, size).toARGB32();
      }
    }

    final mesh = ui.Vertices.raw(VertexMode.triangles, positions, colors: colors, indices: meshIndices);

    // the vertices carry the only colors, so the paint is ignored
    canvas.drawVertices(mesh, BlendMode.dst, Paint());
    mesh.dispose();
  }

  // two triangles for every cell of the mesh
  static Uint16List _buildMeshIndices() {
    final indices = Uint16List(meshColumns * meshRows * 6);

    for (var row = 0, i = 0; row < meshRows; row++) {
      for (var column = 0; column < meshColumns; column++, i += 6) {
        final topLeft = row * (meshColumns + 1) + column;
        final bottomLeft = topLeft + meshColumns + 1;

        indices.setAll(i, [topLeft, topLeft + 1, bottomLeft, topLeft + 1, bottomLeft + 1, bottomLeft]);
      }
    }

    return indices;
  }

  // every color and position is a constant, and Flutter itself repaints for a new size or another painter class
  @override
  bool shouldRepaint(_CanvasPainter oldDelegate) => false;
}

class _LightCanvasPainter extends _CanvasPainter {
  static const pageColor = Color(0xFFF5F8FD);
  static const glowColor = Color(0xFFC8DCFD);
  static const double glowHeight = 1064;

  // the light behind the title, in fractions of the view width and the glow height
  static const titleLightCenter = Offset(0.5, 0.17);
  static const titleLightRadii = Size(0.46, 0.7);
  static const double titleLightOpacity = 0.85;

  // a white veil holds the blue back at the top: slowly behind the navigation bar, then faster below it
  static const double navigationBarHeight = 64;
  static const double veilHeight = 360;
  static const barVeil = [0.4, 0.34];
  static const veil = [0.34, 0.16, 0.04, 0.0];

  const _LightCanvasPainter();

  @override
  Color colorAt(Offset point, Size size) {
    final glow = _opacityAt(point.dy / glowHeight, _bellCurve);
    var color = _blend(glowColor, glow, pageColor);

    final center = Offset(titleLightCenter.dx * size.width, titleLightCenter.dy * glowHeight);
    final radii = Size(titleLightRadii.width * size.width, titleLightRadii.height * glowHeight);
    final distance = _distanceInRadii(point, center, radii);
    final titleLight = titleLightOpacity * _opacityAt(distance, _bellCurve);
    color = _blend(pageColor, titleLight, color);

    final veilOpacity = point.dy < navigationBarHeight
        ? _opacityAt(point.dy / navigationBarHeight, barVeil)
        : _opacityAt((point.dy - navigationBarHeight) / veilHeight, veil);

    return _blend(Colors.white, veilOpacity, color);
  }
}

class _DarkCanvasPainter extends _CanvasPainter {
  static const pageColor = Color(0xFF0C1118);
  static const glowColor = Color(0xFF2258C0);
  static const double glowHeight = 800;

  // a glow in each top corner, whose width is a fraction of the view width
  static const double glowWidth = 0.7;
  static const double glowOpacity = 0.32;

  // the same blue from the top down, so the middle is blue too
  static const wash = [0.12, 0.09, 0.045, 0.015, 0.0];

  const _DarkCanvasPainter();

  @override
  Color colorAt(Offset point, Size size) {
    final washOpacity = _opacityAt(point.dy / glowHeight, wash);
    var color = _blend(glowColor, washOpacity, pageColor);

    for (final corner in [Offset(size.width, 0), Offset.zero]) {
      final distance = _distanceInRadii(point, corner, Size(glowWidth * size.width, glowHeight));
      final opacity = glowOpacity * _opacityAt(distance, _bellCurve);
      color = _blend(glowColor, opacity, color);
    }

    return color;
  }
}
