import 'package:flutter/material.dart';

/// Responsive breakpoints and helpers for web/desktop/tablet/mobile layouts.
class Responsive {
  const Responsive._();

  static const double mobileBreakpoint = 700;
  static const double desktopBreakpoint = 1040;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= mobileBreakpoint && w < desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  static EdgeInsets pagePadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= desktopBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 28, vertical: 24);
    }
    if (w >= mobileBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 20, vertical: 20);
    }
    return const EdgeInsets.symmetric(horizontal: 16, vertical: 16);
  }
}
