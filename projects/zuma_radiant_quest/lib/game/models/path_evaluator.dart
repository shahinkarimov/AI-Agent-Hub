import 'dart:math' as math;
import 'package:flutter/material.dart';

class BezierSegment {
  final Offset p0;
  final Offset p1;
  final Offset p2;
  final Offset p3;

  const BezierSegment(this.p0, this.p1, this.p2, this.p3);

  Offset evaluate(double t) {
    final double u = 1.0 - t;
    final double tt = t * t;
    final double uu = u * u;
    final double uuu = uu * u;
    final double ttt = tt * t;

    final double x = uuu * p0.dx + 3 * uu * t * p1.dx + 3 * u * tt * p2.dx + ttt * p3.dx;
    final double y = uuu * p0.dy + 3 * uu * t * p1.dy + 3 * u * tt * p2.dy + ttt * p3.dy;
    return Offset(x, y);
  }
}

class PathEvaluator {
  final List<BezierSegment> segments;
  final List<Offset> _points = [];
  final List<double> _arcLengths = [];
  double _totalLength = 0.0;
  Path? _cachedPath;

  PathEvaluator(this.segments) {
    _computeArcLengths();
  }

  double get totalLength => _totalLength;
  Offset get startPoint => _points.isNotEmpty ? _points.first : Offset.zero;
  Offset get skullPoint => _points.isNotEmpty ? _points.last : Offset.zero;

  void _computeArcLengths() {
    _points.clear();
    _arcLengths.clear();

    const int samplesPerSegment = 200;
    _points.add(segments.first.p0);
    _arcLengths.add(0.0);

    double currentDist = 0.0;
    Offset previousPoint = segments.first.p0;

    for (final seg in segments) {
      for (int i = 1; i <= samplesPerSegment; i++) {
        final double t = i / samplesPerSegment;
        final Offset pt = seg.evaluate(t);
        final double stepDist = (pt - previousPoint).distance;
        currentDist += stepDist;

        _points.add(pt);
        _arcLengths.add(currentDist);
        previousPoint = pt;
      }
    }
    _totalLength = currentDist;
  }

  /// Binary search to find point along curve at physical distance
  Offset getPointAtDistance(double distance) {
    if (_points.isEmpty) return Offset.zero;
    if (distance <= 0) return _points.first;
    if (distance >= _totalLength) return _points.last;

    int low = 0;
    int high = _arcLengths.length - 1;

    while (low <= high) {
      final int mid = (low + high) >> 1;
      final double midDist = _arcLengths[mid];

      if (midDist < distance) {
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }

    final int i = (low - 1).clamp(0, _arcLengths.length - 2);
    final double d0 = _arcLengths[i];
    final double d1 = _arcLengths[i + 1];
    final double t = (d1 > d0) ? ((distance - d0) / (d1 - d0)).clamp(0.0, 1.0) : 0.0;

    return Offset.lerp(_points[i], _points[i + 1], t)!;
  }

  /// Calculates tangent angle (in radians) at distance
  double getAngleAtDistance(double distance) {
    final double d1 = math.max(0.0, distance - 4.0);
    final double d2 = math.min(_totalLength, distance + 4.0);
    final Offset p1 = getPointAtDistance(d1);
    final Offset p2 = getPointAtDistance(d2);
    final Offset diff = p2 - p1;
    return math.atan2(diff.dy, diff.dx);
  }

  /// Returns Flutter Path representation of the groove track
  Path getVisualPath() {
    if (_cachedPath != null) return _cachedPath!;
    final Path path = Path();
    if (_points.isEmpty) return path;

    path.moveTo(_points.first.dx, _points.first.dy);
    for (int i = 1; i < _points.length; i++) {
      path.lineTo(_points[i].dx, _points[i].dy);
    }
    _cachedPath = path;
    return path;
  }
}
