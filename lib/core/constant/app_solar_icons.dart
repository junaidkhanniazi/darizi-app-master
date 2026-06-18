import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';

/// Modern outline icon system for the app.
///
/// Background: the app moved off `hugeicons`. The original `solar_icons`
/// package is **incompatible with this Flutter SDK** — it subclasses the now
/// `final` `IconData`, which fails to compile. We therefore back the same
/// Solar-style outline aesthetic with `iconsax_plus` (linear), which exposes
/// plain [IconData] and compiles cleanly.
///
/// [SolarIconsOutline] below is a thin compatibility shim: the icon migration
/// rewrote every call site to `SolarIconsOutline.<name>`, so keeping that class
/// name (now mapped to Iconsax linear glyphs) means no call site has to change.
/// New code should prefer the semantic [AppIcons] map and the standard-sized
/// [AppIcon] widget.
class SolarIconsOutline {
  SolarIconsOutline._();

  // Arrows / chrome
  static const IconData altArrowDown = IconsaxPlusLinear.arrow_down_1;
  static const IconData altArrowLeft = IconsaxPlusLinear.arrow_left_2;
  static const IconData altArrowRight = IconsaxPlusLinear.arrow_right_2;
  static const IconData hamburgerMenu = IconsaxPlusLinear.menu;
  static const IconData home = IconsaxPlusLinear.home_2;
  static const IconData magnifier = IconsaxPlusLinear.search_normal_1;
  static const IconData closeCircle = IconsaxPlusLinear.close_circle;
  static const IconData filter = IconsaxPlusLinear.filter;
  static const IconData sortVertical = IconsaxPlusLinear.sort;
  static const IconData bell = IconsaxPlusLinear.notification;
  static const IconData addCircle = IconsaxPlusLinear.add_circle;
  static const IconData logout = IconsaxPlusLinear.logout;
  static const IconData infoCircle = IconsaxPlusLinear.info_circle;
  static const IconData dangerTriangle = IconsaxPlusLinear.warning_2;
  static const IconData download = IconsaxPlusLinear.import_1;
  static const IconData share = IconsaxPlusLinear.share;
  static const IconData pen = IconsaxPlusLinear.edit_2;
  static const IconData trashBinMinimalistic_2 = IconsaxPlusLinear.trash;
  static const IconData eye = IconsaxPlusLinear.eye;
  static const IconData eyeClosed = IconsaxPlusLinear.eye_slash;
  static const IconData global = IconsaxPlusLinear.global;
  static const IconData sun = IconsaxPlusLinear.sun_1;
  static const IconData refresh = IconsaxPlusLinear.refresh;
  static const IconData checkSquare = IconsaxPlusLinear.tick_square;
  static const IconData recordSquare = IconsaxPlusLinear.stop;

  // Domain
  static const IconData user = IconsaxPlusLinear.user;
  static const IconData userCheckRounded = IconsaxPlusLinear.user_tick;
  static const IconData usersGroupRounded = IconsaxPlusLinear.profile_2user;
  static const IconData widget = IconsaxPlusLinear.category;
  static const IconData chart = IconsaxPlusLinear.chart;
  static const IconData billList = IconsaxPlusLinear.receipt_text;
  static const IconData ticket = IconsaxPlusLinear.ticket;
  static const IconData ticketSale = IconsaxPlusLinear.ticket_star;
  static const IconData wallet = IconsaxPlusLinear.wallet;
  static const IconData bag = IconsaxPlusLinear.shopping_bag;
  static const IconData box = IconsaxPlusLinear.box;
  static const IconData calendar = IconsaxPlusLinear.calendar;
  static const IconData calendarMark = IconsaxPlusLinear.calendar_tick;
  static const IconData clockCircle = IconsaxPlusLinear.clock;
  static const IconData stopwatch = IconsaxPlusLinear.timer_1;
  static const IconData phone = IconsaxPlusLinear.call;
  static const IconData chatRound = IconsaxPlusLinear.message;
  static const IconData letter = IconsaxPlusLinear.sms;
  static const IconData mapPoint = IconsaxPlusLinear.location;
  static const IconData camera = IconsaxPlusLinear.camera;
  static const IconData gallery = IconsaxPlusLinear.gallery;
  static const IconData lockPassword = IconsaxPlusLinear.lock;
}

/// Semantic icon names for new code (preferred over [SolarIconsOutline.*]).
class AppIcons {
  AppIcons._();

  static const IconData menu = SolarIconsOutline.hamburgerMenu;
  static const IconData back = SolarIconsOutline.altArrowLeft;
  static const IconData forward = SolarIconsOutline.altArrowRight;
  static const IconData chevronDown = SolarIconsOutline.altArrowDown;
  static const IconData home = SolarIconsOutline.home;
  static const IconData search = SolarIconsOutline.magnifier;
  static const IconData close = SolarIconsOutline.closeCircle;
  static const IconData filter = SolarIconsOutline.filter;
  static const IconData sort = SolarIconsOutline.sortVertical;
  static const IconData notification = SolarIconsOutline.bell;
  static const IconData add = SolarIconsOutline.addCircle;
  static const IconData logout = SolarIconsOutline.logout;
  static const IconData info = SolarIconsOutline.infoCircle;
  static const IconData alert = SolarIconsOutline.dangerTriangle;
  static const IconData download = SolarIconsOutline.download;
  static const IconData share = SolarIconsOutline.share;
  static const IconData edit = SolarIconsOutline.pen;
  static const IconData delete = SolarIconsOutline.trashBinMinimalistic_2;
  static const IconData view = SolarIconsOutline.eye;
  static const IconData viewOff = SolarIconsOutline.eyeClosed;
  static const IconData translate = SolarIconsOutline.global;
  static const IconData sun = SolarIconsOutline.sun;

  static const IconData user = SolarIconsOutline.user;
  static const IconData users = SolarIconsOutline.usersGroupRounded;
  static const IconData userCheck = SolarIconsOutline.userCheckRounded;
  static const IconData dashboard = SolarIconsOutline.widget;
  static const IconData analytics = SolarIconsOutline.chart;
  static const IconData invoice = SolarIconsOutline.billList;
  static const IconData ticket = SolarIconsOutline.ticket;
  static const IconData ticketStar = SolarIconsOutline.ticketSale;
  static const IconData wallet = SolarIconsOutline.wallet;
  static const IconData orders = SolarIconsOutline.bag;
  static const IconData deliveryBox = SolarIconsOutline.box;
  static const IconData calendar = SolarIconsOutline.calendar;
  static const IconData calendarCheck = SolarIconsOutline.calendarMark;
  static const IconData time = SolarIconsOutline.clockCircle;
  static const IconData timer = SolarIconsOutline.stopwatch;
  static const IconData phone = SolarIconsOutline.phone;
  static const IconData chat = SolarIconsOutline.chatRound;
  static const IconData mail = SolarIconsOutline.letter;
  static const IconData location = SolarIconsOutline.mapPoint;
  static const IconData camera = SolarIconsOutline.camera;
  static const IconData image = SolarIconsOutline.gallery;
  static const IconData lock = SolarIconsOutline.lockPassword;
  static const IconData check = SolarIconsOutline.checkSquare;
  static const IconData loading = SolarIconsOutline.refresh;
}

/// Standard-sized icon. Defaults to [AppDimens.iconMd] (22) so icons are
/// visually consistent app-wide instead of one-off 40/48/56px sizes.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = AppDimens.iconMd,
    this.color = AppColors.textColor,
  });

  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Icon(icon, size: size, color: color);
}
