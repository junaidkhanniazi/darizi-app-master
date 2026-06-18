import 'package:flutter/widgets.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';

/// Maps a STORED status value (always English in Firestore) to its localized
/// display label. Stored values and Firestore queries stay English; only the
/// text shown to the user is translated.
String localizedOrderStatus(BuildContext context, String status) {
  final l = AppLocalizations.of(context);
  // Collapse every stored/legacy value into the canonical 3-stage workflow
  // (Pending → Ready → Completed) so the UI never shows the old sprawl.
  switch (status.toLowerCase().trim()) {
    case 'completed':
    case 'delivered':
      return l.statusCompleted;
    case 'ready':
    case 'ready for delivery':
      return l.statusReady;
    default:
      // received, active, stitching, upcoming, past due, in progress, pending…
      return l.statusPending;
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
