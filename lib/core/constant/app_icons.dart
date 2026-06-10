/// Central icon API for the app.
///
/// The app uses the **hugeicons** package (stroke-rounded style) instead of
/// Iconly. HugeIcons constants are SVG path data — NOT [IconData] — so they
/// must be rendered with the `HugeIcon` widget (re-exported here), and any
/// field/parameter/return that carries one is typed [HugeIconData].
library;

export 'package:hugeicons/hugeicons.dart';

/// The type of a HugeIcons icon constant (SVG path data).
typedef HugeIconData = List<List<dynamic>>;
