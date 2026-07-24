// Centralised, user-facing error handling.
//
// The golden rule: NEVER show a raw exception / backend message in the UI.
// Firebase throws things like `[firebase_auth/email-already-in-use] The email
// address is already in use by another account.` — surfacing that verbatim is
// confusing and leaks implementation details. Instead, every catch block that
// talks to the user should route through [friendlyError], which maps known
// error codes to a short, human message and falls back to a safe generic line.
//
// Layers:
//  - Services throw [AppException] carrying an already-friendly message (so a
//    specific code like `email-already-in-use` isn't lost on the way up).
//  - Providers/screens call `showToast(friendlyError(e))` in their catch.
//    [friendlyError] is idempotent: an [AppException] just returns its message.

import 'package:firebase_auth/firebase_auth.dart';

/// An error whose [message] is already safe to show to the user as-is.
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Generic fallback shown when we can't map an error to something specific.
/// Deliberately vague so we never leak raw backend text.
const String kGenericErrorMessage = 'Something went wrong. Please try again.';

/// Converts any thrown [error] into a short, user-friendly message.
///
/// Handles [AppException] (returns its message), [FirebaseAuthException] and
/// [FirebaseException] (mapped by `code`), and anything else (returns
/// [fallback] or [kGenericErrorMessage]). It never returns raw exception text.
String friendlyError(Object? error, {String? fallback}) {
  if (error == null) return fallback ?? kGenericErrorMessage;

  // Already-friendly message from our own layer.
  if (error is AppException) return error.message;

  // Firebase Authentication errors (login / signup / password / account).
  if (error is FirebaseAuthException) {
    return _authMessage(error.code) ?? fallback ?? kGenericErrorMessage;
  }

  // Firestore / Storage / other Firebase service errors.
  if (error is FirebaseException) {
    return _firebaseMessage(error.code) ?? fallback ?? kGenericErrorMessage;
  }

  return fallback ?? kGenericErrorMessage;
}

String? _authMessage(String code) {
  switch (code) {
    case 'email-already-in-use':
      return 'This email is already registered. Please use another email or log in.';
    case 'invalid-email':
      return 'Please enter a valid email address.';
    case 'weak-password':
      return 'Password is too weak. Please use at least 6 characters.';
    case 'user-not-found':
      return 'No account found for that email.';
    case 'wrong-password':
      return 'Incorrect password. Please try again.';
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return 'Incorrect email or password.';
    case 'user-disabled':
      return 'This account has been disabled. Please contact support.';
    case 'too-many-requests':
      return 'Too many attempts. Please wait a moment and try again.';
    case 'network-request-failed':
      return 'Network error. Please check your internet connection.';
    case 'requires-recent-login':
      return 'For security, please log in again to complete this action.';
    case 'operation-not-allowed':
      return 'This sign-in method is not enabled. Please contact support.';
    case 'expired-action-code':
    case 'invalid-action-code':
      return 'This link has expired or is invalid. Please request a new one.';
    case 'account-exists-with-different-credential':
      return 'An account already exists with this email using a different sign-in method.';
    default:
      return null;
  }
}

String? _firebaseMessage(String code) {
  switch (code) {
    case 'permission-denied':
      return 'You don\'t have permission to perform this action.';
    case 'unauthenticated':
      return 'Please log in to continue.';
    case 'unavailable':
      return 'Service is temporarily unavailable. Please try again.';
    case 'not-found':
      return 'The requested information could not be found.';
    case 'already-exists':
      return 'This item already exists.';
    case 'deadline-exceeded':
    case 'timeout':
      return 'The request timed out. Please try again.';
    case 'cancelled':
      return 'The operation was cancelled. Please try again.';
    case 'resource-exhausted':
      return 'Too many requests. Please try again later.';
    case 'failed-precondition':
      return 'This action can\'t be completed right now. Please try again.';
    default:
      return null;
  }
}
