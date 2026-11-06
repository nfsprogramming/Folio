import 'package:flutter/material.dart';

class AppRadii {
  static const double small = 6.0; // Small controls, chips
  static const double input = 12.0; // Input fields
  static const double card = 16.0; // Standard cards
  static const double panel = 24.0; // Larger panels
  static const double sheet = 24.0; // Bottom sheets, dialogs
  static const double floatingNav = 32.0; // Floating navigation surfaces

  static final BorderRadius smallRadius = BorderRadius.circular(small);
  static final BorderRadius inputRadius = BorderRadius.circular(input);
  static final BorderRadius cardRadius = BorderRadius.circular(card);
  static final BorderRadius panelRadius = BorderRadius.circular(panel);
  static final BorderRadius sheetTopRadius = const BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static final BorderRadius floatingNavRadius = BorderRadius.circular(
    floatingNav,
  );
}
