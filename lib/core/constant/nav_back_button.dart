import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';

/// Returns the correct back-arrow glyph for the current text direction.
///
/// IconlyLight arrows are NOT auto-mirroring (unlike Material's `arrow_back`),
/// so in an RTL locale (Urdu) we must explicitly use the right-pointing arrow.
/// Use this for every owner-side back button so navigation reads correctly in
/// both English (LTR) and Urdu (RTL).
IconData backArrowIcon(BuildContext context) {
  return Directionality.of(context) == TextDirection.rtl
      ? IconlyLight.arrow_right_2
      : IconlyLight.arrow_left;
}
