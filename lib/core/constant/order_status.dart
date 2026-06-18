import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:flutter/material.dart';

/// Single source of truth for the order lifecycle.
///
/// The business workflow is intentionally just three stages:
///
///   Pending → Ready → Completed
///
/// * Pending   — order taken, work not yet finished.
/// * Ready     — garment finished, customer can collect / deliver.
/// * Completed — handed over, lifecycle finished.
///
/// Firestore historically stored many overlapping values (Received, Active,
/// Stitching, Upcoming, Past Due, In Progress…). [canonical] folds every legacy
/// value into one of the three stages so old data keeps counting correctly
/// without a migration. New orders are written as [pending].
class OrderStatus {
  OrderStatus._();

  static const String pending = 'Pending';
  static const String ready = 'Ready';
  static const String completed = 'Completed';

  /// The only statuses the UI offers, in workflow order.
  static const List<String> workflow = [pending, ready, completed];

  /// Normalize any stored/legacy status string to the canonical 3-stage value.
  static String canonical(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'completed':
      case 'delivered':
        return completed;
      case 'ready':
      case 'ready for delivery':
        return ready;
      default:
        // received, active, stitching, upcoming, past due, in progress,
        // pending and empty all map to the single "Pending" stage.
        return pending;
    }
  }

  static bool isCompleted(String s) => canonical(s) == completed;
  static bool isReady(String s) => canonical(s) == ready;
  static bool isPending(String s) => canonical(s) == pending;

  /// Consistent color for a status, from the design-system palette.
  static Color color(String s) {
    switch (canonical(s)) {
      case completed:
        return AppColors.successColor;
      case ready:
        return AppColors.statusReady;
      default:
        return AppColors.statusPending;
    }
  }
}

/// Status- and payment-derived figures for an order, used everywhere so the
/// numbers stay consistent. A **Completed** order is treated as fully collected
/// (handover = paid in full), which is what moves a balance out of "Outstanding"
/// and into "Collected" the moment it is marked done.
extension OrderFinance on OrderModel {
  bool get isCompleted => OrderStatus.isCompleted(status);
  bool get isReady => OrderStatus.isReady(status);
  bool get isPending => OrderStatus.isPending(status);

  /// Money counted as received: the full total once completed, otherwise the
  /// advance taken so far.
  double get collectedAmount => isCompleted ? totalAmount : advancedAmount;

  /// Money still owed: nothing once completed, otherwise the stored due amount.
  double get outstandingAmount => isCompleted ? 0 : dueAmount;
}
