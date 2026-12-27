import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Self-writing "invaro" logo used as a loading indicator.
///
/// The logo's outline is written left to right and each letter fills in as
/// soon as its outline closes. The full name is held briefly so it is
/// readable, then erased in the same direction, on a continuous loop. When
/// the system asks to remove animations, the whole filled logo is shown
/// instead and nothing animates.
class BrandLoader extends StatefulWidget {
  const BrandLoader({
    super.key,
    this.width = 160,
    this.color,
    this.strokeWidth = 1.5,
    this.semanticsLabel,
    this.startAt = Duration.zero,
  });

  /// Logo width in logical pixels. The height follows the logo's proportions.
  final double width;

  /// Logo colour. Defaults to [AppColors.titleInk].
  final Color? color;

  /// Outline thickness in logical pixels, whatever the [width].
  final double strokeWidth;

  /// What screen readers announce. Defaults to "Loading" in the user's
  /// language (English when the app has no translations).
  final String? semanticsLabel;

  /// How far into the animation to start, so a loader that replaces another
  /// one can pick up where the first left off. Wraps around
  /// [brandLoaderCycle].
  final Duration startAt;

  @override
  State<BrandLoader> createState() => _BrandLoaderState();
}

class _BrandLoaderState extends State<BrandLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: brandLoaderCycle,
  );
  bool _appliedStartAt = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      // Reduce motion: park on the hold, where the whole filled logo shows.
      _controller
        ..stop()
        ..value = (_fillEnd + _holdEnd) / 2;
    } else if (!_controller.isAnimating) {
      if (!_appliedStartAt) {
        _appliedStartAt = true;
        final cycle = brandLoaderCycle.inMicroseconds;
        _controller.value = (widget.startAt.inMicroseconds % cycle) / cycle;
      }
      _controller.repeat(); // continues from the current value
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          widget.semanticsLabel ??
          Localizations.of<AppLocalizations>(
            context,
            AppLocalizations,
          )?.loadingLabel ??
          'Loading',
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size(widget.width, widget.width * _logoAspect),
          painter: BrandLoaderPainter(
            progress: _controller,
            color: widget.color ?? AppColors.titleInk,
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    );
  }
}

/// One full write / fill / hold / erase cycle.
const Duration brandLoaderCycle = Duration(milliseconds: 2800);

/// Time from the start of a cycle until the name is written, filled and
/// held: how long a loader should stay up so the name is always complete.
const Duration brandLoaderMinimumShow = Duration(milliseconds: 2000);

// Cycle phases, as fractions of [brandLoaderCycle]:
// outline 0-1.3 s; each letter fills over 0.2 s once its outline closes, so
// the last one is filled at 1.5 s; hold to 2.0 s; erase 2.0-2.8 s.
const double _cycleSeconds = 2.8;
const double _writeEnd = 1.3 / _cycleSeconds;
const double _fillFade = 0.2 / _cycleSeconds;
const double _fillEnd = _writeEnd + _fillFade;
const double _holdEnd = 2.0 / _cycleSeconds;

/// What is visible at cycle position [t] (0-1): the visible part of the
/// outline, as fractions of its total length (`start == end` means none),
/// and the fill opacity (0-1) of each letter, in writing order.
@visibleForTesting
({double start, double end, List<double> fills}) brandLoaderFrame(double t) {
  final letters = _logo.letters;
  if (t < _holdEnd) {
    final end = t < _writeEnd
        ? Curves.easeInOutCubic.transform(t / _writeEnd)
        : 1.0;
    return (
      start: 0,
      end: end,
      fills: [
        for (final l in letters)
          ((t - l.writtenAt) / _fillFade).clamp(0.0, 1.0),
      ],
    );
  }
  final erase = ((t - _holdEnd) / (1 - _holdEnd)).clamp(0.0, 1.0);
  final start = Curves.easeInCubic.transform(erase);
  return (
    start: start,
    end: 1,
    fills: [
      // A letter's fill fades while the eraser passes over its outline.
      for (final l in letters)
        1 - ((start - l.start) / (l.end - l.start)).clamp(0.0, 1.0),
    ],
  );
}

/// Draws the logo as given by [brandLoaderFrame]: the filled letters, then
/// the visible part of the outline on top.
@visibleForTesting
class BrandLoaderPainter extends CustomPainter {
  BrandLoaderPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = brandLoaderFrame(progress.value);
    final scale = size.width / _logoWidth;

    canvas.save();
    canvas.scale(scale);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < brandLogoPaths.length; i++) {
      final opacity = frame.fills[i];
      if (opacity <= 0) continue;
      fillPaint.color = color.withValues(alpha: color.a * opacity);
      canvas.drawPath(brandLogoPaths[i], fillPaint);
    }

    if (frame.end > frame.start) {
      final strokePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        // Divided by the scale so the stroke stays [strokeWidth] on screen.
        ..strokeWidth = strokeWidth / scale;

      final from = frame.start * _logo.length;
      final to = frame.end * _logo.length;
      // Contours in order (letters left to right), each one drawing its
      // share of the visible window.
      var offset = 0.0;
      for (final metric in _logo.contours) {
        final contourEnd = offset + metric.length;
        final a = from > offset ? from : offset;
        final b = to < contourEnd ? to : contourEnd;
        if (b > a) {
          canvas.drawPath(
            metric.extractPath(a - offset, b - offset),
            strokePaint,
          );
        }
        offset = contourEnd;
        if (offset >= to) break;
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BrandLoaderPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}

// ── Logo geometry ────────────────────────────────────────────────────────────

/// The logo's letters, parsed once and shared by every [BrandLoader].
/// Even-odd filled, like the SVG, so the holes in "a" and "o" stay open.
@visibleForTesting
final List<Path> brandLogoPaths = [
  for (final d in _logoPathData)
    parseBrandPathData(d)..fillType = PathFillType.evenOdd,
];

/// Every contour of the logo in drawing order and their total length, plus
/// for each letter where its outline starts and ends (as fractions of the
/// total length) and the cycle position at which its outline is written.
/// Computed once, on first use.
final ({
  List<PathMetric> contours,
  double length,
  List<({double start, double end, double writtenAt})> letters,
})
_logo = () {
  final perLetter = [
    for (final path in brandLogoPaths) path.computeMetrics().toList(),
  ];
  final contours = [for (final c in perLetter) ...c];
  final length = contours.fold<double>(0, (sum, m) => sum + m.length);

  final letters = <({double start, double end, double writtenAt})>[];
  var offset = 0.0;
  for (final c in perLetter) {
    final start = offset / length;
    offset += c.fold<double>(0, (sum, m) => sum + m.length);
    final end = offset / length;
    letters.add((
      start: start,
      end: end,
      writtenAt: _writeEnd * _inverseEaseInOutCubic(end),
    ));
  }
  return (contours: contours, length: length, letters: letters);
}();

/// The x for which `Curves.easeInOutCubic.transform(x) == y`.
double _inverseEaseInOutCubic(double y) {
  if (y >= 1) return 1;
  var lo = 0.0, hi = 1.0;
  for (var i = 0; i < 40; i++) {
    final mid = (lo + hi) / 2;
    if (Curves.easeInOutCubic.transform(mid) < y) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return (lo + hi) / 2;
}

// viewBox of the original invaro logo SVG.
const double _logoWidth = 229.9;
const double _logoHeight = 56.402;
const double _logoAspect = _logoHeight / _logoWidth;

final RegExp _pathToken = RegExp(r'[A-Za-z]|-?\d*\.?\d+(?:[eE][-+]?\d+)?');
final RegExp _command = RegExp(r'^[A-Za-z]$');

/// Parses SVG path data that uses only absolute `M`, `L`, `Q` and `Z`
/// commands (all the logo needs). Throws [ArgumentError] on anything else,
/// so a changed logo can't fail silently.
@visibleForTesting
Path parseBrandPathData(String data) {
  final tokens = [for (final m in _pathToken.allMatches(data)) m.group(0)!];
  final path = Path();
  var i = 0;

  double next() {
    if (i >= tokens.length) {
      throw ArgumentError('Path data ended early: $data');
    }
    final value = double.tryParse(tokens[i++]);
    if (value == null) throw ArgumentError('Expected a number in: $data');
    return value;
  }

  String? command;
  while (i < tokens.length) {
    if (_command.hasMatch(tokens[i])) {
      command = tokens[i++];
    } else if (command == null) {
      throw ArgumentError('Expected a command in: $data');
    }
    switch (command) {
      case 'M':
        path.moveTo(next(), next());
        command = 'L'; // extra coordinate pairs after M are line-tos
      case 'L':
        path.lineTo(next(), next());
      case 'Q':
        path.quadraticBezierTo(next(), next(), next(), next());
      case 'Z':
        path.close();
        command = null; // Z takes no numbers; the next token must be a command
      default:
        throw ArgumentError('Unsupported path command "$command"');
    }
  }
  return path;
}

/// Path data copied from the invaro logo SVG (viewBox 229.9 x 56.402), one
/// string per letter, in writing order.
const List<String> _logoPathData = [
  // i
  'M 26.5 35.5 L 27.4 36.5 Q 24.5 45.1 19.05 49.7 Q 13.6 54.3 7.7 54.3 '
      'Q 3.8 54.3 1.9 51.85 Q 0 49.4 0 45.9 Q 0 43.6 0.85 40.1 '
      'Q 1.7 36.6 3.1 32.75 Q 4.5 28.9 6.35 25.5 Q 8.2 22.1 10.3 19.95 '
      'Q 12.4 17.8 14.4 17.8 Q 15.3 17.8 15.95 18.35 Q 16.6 18.9 16.6 20 '
      'Q 16.6 21.2 15.05 23.9 Q 13.5 26.6 11.4 30.1 Q 9.3 33.6 7.75 37.45 '
      'Q 6.2 41.3 6.2 44.8 Q 6.2 48.4 7.4 49.6 Q 8.6 50.8 11.1 50.8 '
      'Q 14.5 50.8 18.35 47.4 Q 22.2 44 26.5 35.5 Z '
      'M 19.7 8.5 Q 18.1 8.5 16.85 7.7 Q 15.6 6.9 15.6 5.2 '
      'Q 15.6 3.1 18.05 1.55 Q 20.5 0 22.9 0 Q 24.4 0 25.3 0.7 '
      'Q 26.2 1.4 26.2 3.1 Q 26.2 5 24.15 6.75 Q 22.1 8.5 19.7 8.5 Z',
  // n
  'M 73.1 35.5 L 74.2 36.8 Q 72.1 41.7 69.5 45.5 Q 66.9 49.3 63.8 51.5 '
      'Q 60.7 53.7 56.9 53.7 Q 53.4 53.7 51.65 51.9 Q 49.9 50.1 49.9 47.3 '
      'Q 49.9 45.2 50.65 42.9 Q 51.4 40.6 52.1 38.15 Q 52.8 35.7 52.8 33.4 '
      'Q 52.8 30.6 51.65 29.55 Q 50.5 28.5 48.8 28.5 Q 45.7 28.5 42.5 31.05 '
      'Q 39.3 33.6 36.3 37.55 Q 33.3 41.5 30.7 45.7 Q 28.1 49.9 26.1 53.2 '
      'Q 24.5 53.2 23.05 52.65 Q 21.6 52.1 20.8 51 Q 20.8 50.5 21.85 47.9 '
      'Q 22.9 45.3 24.3 41.5 Q 25.7 37.7 26.8 33.7 Q 27.9 29.7 27.9 26.4 '
      'Q 28.5 25.7 29.8 25 Q 31.1 24.3 32.5 24.3 Q 35.2 24.3 35.2 26.9 '
      'Q 35.2 28.5 34.3 32.25 Q 33.4 36 32 40.1 Q 34.7 36 38.05 31.95 '
      'Q 41.4 27.9 45.2 25.2 Q 49 22.5 52.8 22.5 Q 56.7 22.5 58.45 25.3 '
      'Q 60.2 28.1 60.2 31.5 Q 60.2 34.6 59.2 37.25 Q 58.2 39.9 57.15 42.35 '
      'Q 56.1 44.8 56.1 47.3 Q 56.1 49.4 56.95 50.25 Q 57.8 51.1 59.1 51.1 '
      'Q 61.6 51.1 64.1 48.75 Q 66.6 46.4 68.95 42.8 Q 71.3 39.2 73.1 35.5 Z',
  // v
  'M 113.8 35.9 L 115.1 36.9 Q 112.9 41.9 110.25 43.6 '
      'Q 107.6 45.3 105.2 45.3 Q 101.9 45.3 99.7 42.9 Q 97.5 40.5 96.8 35.6 '
      'Q 94.4 40.5 91.15 45.05 Q 87.9 49.6 84.4 52.6 Q 80.9 55.6 77.7 55.6 '
      'Q 74.6 55.6 73.4 52.55 Q 72.2 49.5 72.2 44.6 Q 72.2 44.4 72.3 41.45 '
      'Q 72.4 38.5 72.8 31.5 Q 73 28.8 73.4 27.8 Q 73.8 26.8 76 26.8 '
      'Q 77.7 26.8 78.15 27.45 Q 78.6 28.1 78.6 30 Q 78.6 33.3 78.15 37.75 '
      'Q 77.7 42.2 77.7 46.1 Q 77.7 49 78.2 50.35 Q 78.7 51.7 80 51.7 '
      'Q 81.8 51.7 84 49.65 Q 86.2 47.6 88.5 44.25 Q 90.8 40.9 92.85 37.1 '
      'Q 94.9 33.3 96.5 29.8 Q 96.7 23 97.95 20.75 Q 99.2 18.5 101.1 18.5 '
      'Q 103 18.5 103.85 19.85 Q 104.7 21.2 104.7 22.3 Q 104.7 23.6 103.85 25 '
      'Q 103 26.4 102.1 28.8 Q 101.2 31.2 101.2 35.7 Q 101.2 37.3 101.5 39.1 '
      'Q 101.8 40.9 102.8 42.1 Q 103.8 43.3 105.9 43.3 Q 108 43.3 109.95 41.65 '
      'Q 111.9 40 113.8 35.9 Z',
  // a
  'M 157.5 35.5 L 158.5 36.5 Q 156.4 41.9 153.1 46 Q 149.8 50.1 146.05 52.4 '
      'Q 142.3 54.7 138.7 54.7 Q 135 54.7 133.25 52.5 Q 131.5 50.3 131.5 47.7 '
      'Q 131.5 47.1 131.6 46.35 Q 131.7 45.6 131.8 44.8 Q 127.5 50.6 123.95 53.5 '
      'Q 120.4 56.4 116.7 56.4 Q 113.6 56.4 111.45 54.35 Q 109.3 52.3 109.3 48.1 '
      'Q 109.3 44.5 110.9 40.35 Q 112.5 36.2 115.3 32.15 Q 118.1 28.1 121.65 24.75 '
      'Q 125.2 21.4 129.15 19.4 Q 133.1 17.4 137 17.4 Q 140.9 17.4 143.5 19.45 '
      'Q 146.1 21.5 146.1 24.9 Q 146.1 27.4 144.75 28.3 Q 143.4 29.2 141.2 29.2 '
      'Q 141.4 28.4 141.55 27.45 Q 141.7 26.5 141.7 25.7 Q 141.7 23.4 140.6 21.75 '
      'Q 139.5 20.1 136.8 20.1 Q 134 20.1 131.1 22.05 Q 128.2 24 125.5 27.25 '
      'Q 122.8 30.5 120.7 34.3 Q 118.6 38.1 117.4 41.8 Q 116.2 45.5 116.2 48.4 '
      'Q 116.2 52.3 118.9 52.3 Q 121.2 52.3 123.9 50.15 Q 126.6 48 129.45 44.65 '
      'Q 132.3 41.3 134.9 37.7 Q 137.5 34.1 139.5 31.1 Q 139.9 30.5 140 30.5 '
      'Q 140.6 30.6 141.55 30.9 Q 142.5 31.2 143.2 31.7 Q 143.9 32.2 143.9 33 '
      'Q 143.9 33.9 143 35.45 Q 142.1 37 141 39 Q 139.9 41 139 43.05 '
      'Q 138.1 45.1 138.1 46.9 Q 138.1 48.4 138.9 49.85 Q 139.7 51.3 141.5 51.3 '
      'Q 144.2 51.3 148.6 47.35 Q 153 43.4 157.5 35.5 Z',
  // r
  'M 156.5 40.7 L 155.6 39 Q 157 36.4 159.25 31.4 Q 161.5 26.4 163.7 20 '
      'Q 162.7 19 162.7 17.6 Q 162.7 14.6 164.4 12.7 Q 166.1 10.8 166.9 10.8 '
      'Q 168 10.8 168.15 11.75 Q 168.3 12.7 168.3 13.2 Q 168.3 13.7 167.75 15.15 '
      'Q 167.2 16.6 167.2 16.9 Q 167.2 18.3 168.75 19.45 Q 170.3 20.6 172.3 22.05 '
      'Q 174.3 23.5 175.85 25.55 Q 177.4 27.6 177.4 30.8 Q 177.4 33.8 176.15 36.9 '
      'Q 174.9 40 173.65 42.8 Q 172.4 45.6 172.4 47.7 Q 172.4 49.5 173.3 50.1 '
      'Q 174.2 50.7 175.4 50.7 Q 177.8 50.7 180.35 49.2 Q 182.9 47.7 185.3 45.4 '
      'Q 187.7 43.1 189.6 40.55 Q 191.5 38 192.4 35.8 L 193.7 36.8 '
      'Q 191.8 41 188.5 45.05 Q 185.2 49.1 181.15 51.7 Q 177.1 54.3 172.8 54.3 '
      'Q 169.4 54.3 167.45 52.5 Q 165.5 50.7 165.5 47.8 Q 165.5 44.8 166.9 41.5 '
      'Q 168.3 38.2 169.65 34.95 Q 171 31.7 171 29.1 Q 171 25.9 169.15 24.35 '
      'Q 167.3 22.8 165.4 21.5 Q 163.1 27.4 160.6 32.7 Q 158.1 38 156.5 40.7 Z',
  // o
  'M 228.7 35.8 L 229.9 36.8 Q 227.9 41.5 224.25 43.45 Q 220.6 45.4 217.3 45.4 '
      'Q 216 45.4 214.8 45.15 Q 213.6 44.9 212.5 44.4 Q 209.1 48.9 205.05 51.9 '
      'Q 201 54.9 197.2 54.9 Q 192.9 54.9 191.1 52.25 Q 189.3 49.6 189.3 45.8 '
      'Q 189.3 42.7 190.3 39.4 Q 191.3 36.1 192.95 33.2 Q 194.6 30.3 196.65 28.5 '
      'Q 198.7 26.7 200.8 26.7 Q 201.3 26.7 201.85 26.85 Q 202.4 27 202.9 27.2 '
      'Q 202 28 200.75 30.15 Q 199.5 32.3 198.4 35.05 Q 197.3 37.8 196.55 40.5 '
      'Q 195.8 43.2 195.8 45.1 Q 195.8 48.1 196.8 49.45 Q 197.8 50.8 199.4 50.8 '
      'Q 201.5 50.8 204.4 48.55 Q 207.3 46.3 210.1 42.8 Q 207.3 40.5 205.75 36.75 '
      'Q 204.2 33 204.2 29.1 Q 204.2 25.8 205.35 22.9 Q 206.5 20 208.7 18.25 '
      'Q 210.9 16.5 214 16.5 Q 218.1 16.5 219.5 18.7 Q 220.9 20.9 220.9 24.2 '
      'Q 220.9 28.1 219 32.85 Q 217.1 37.6 214.2 42 Q 216 43 218 43 '
      'Q 219.6 43 221.6 42.35 Q 223.6 41.7 225.55 40.1 Q 227.5 38.5 228.7 35.8 Z '
      'M 211.9 40.2 Q 210.2 38.2 209.35 35.25 Q 208.5 32.3 208.5 29.4 '
      'Q 208.5 25 210.6 22.1 Q 212.7 19.2 214.7 19.2 Q 216 19.2 216.85 20.55 '
      'Q 217.7 21.9 217.7 24.8 Q 217.7 28.4 216.05 32.45 Q 214.4 36.5 211.9 40.2 Z',
];
