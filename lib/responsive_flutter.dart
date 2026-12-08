import 'package:flutter/material.dart';

class ResponsiveFlutter {
  final BuildContext context;
  final MediaQueryData _mediaQueryData;
  final double _baseHeight = 52.0; // iPhone X height
  final double _baseWidth = 375.0;  // iPhone X width

  ResponsiveFlutter.of(this.context) : _mediaQueryData = MediaQuery.of(context);

  /// Get device screen width
  double get width => _mediaQueryData.size.width;

  /// Get device screen height
  double get height => _mediaQueryData.size.height;

  /// Get responsive width based on device size
  double wp(double percentage) {
    return (percentage / 100) * width;
  }

  /// Get responsive height based on device size
  double hp(double percentage) {
    return (percentage / 100) * height;
  }

  /// Get responsive font size
  double fontSize(double size) {
    double scale = (height / _baseHeight + width / _baseWidth) / 2;
    return size * scale;
  }

  /// Static helper (optional, similar to the package style)
  static ResponsiveFlutter ofContext(BuildContext context) {
    return ResponsiveFlutter.of(context);
  }
}
