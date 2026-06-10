import 'package:flutter/widgets.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';

/// Maps a STORED status value (always English in Firestore) to its localized
/// display label. Stored values and Firestore queries stay English; only the
/// text shown to the user is translated.
String localizedOrderStatus(BuildContext context, String status) {
  final l = AppLocalizations.of(context);
  switch (status.toLowerCase().trim()) {
    case 'received':
      return l.statusReceived;
    case 'active':
      return l.statusActive;
    case 'upcoming':
      return l.statusUpcoming;
    case 'past due':
      return l.statusPastDue;
    case 'completed':
      return l.statusCompleted;
    default:
      return status;
  }
}

String localizedSubscriptionStatus(BuildContext context, String status) {
  final l = AppLocalizations.of(context);
  switch (status.toLowerCase().trim()) {
    case 'active':
      return l.statusActive;
    case 'pending':
      return l.statusPending;
    case 'expired':
      return l.statusExpired;
    case 'inactive':
      return l.statusInactive;
    case 'approved':
      return l.statusApproved;
    case 'rejected':
      return l.statusRejected;
    case 'cancel':
    case 'cancelled':
      return l.statusCancelled;
    default:
      return status;
  }
}
