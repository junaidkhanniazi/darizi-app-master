import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';

/// Returns the correct back-arrow glyph for the current text direction.
///
/// IconlyLight arrows are NOT auto-mirroring (unlike Material's `arrow_back`),
/// so in an RTL locale (Urdu) we must explicitly use the right-pointing arrow.
/// Use this for every owner-side back button so navigation reads correctly in
/// both English (LTR) and Urdu (RTL).
HugeIconData backArrowIcon(BuildContext context) {
  return Directionality.of(context) == TextDirection.rtl
      ? HugeIcons.strokeRoundedArrowRight01
      : HugeIcons.strokeRoundedArrowLeft01;
}
