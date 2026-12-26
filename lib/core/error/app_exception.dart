import 'package:management_app/core/constants/app_env.dart';

/// An error whose [message] is safe to show to the user.
///
/// Repositories throw this (or a subclass) for expected failures. Anything
/// else is shown with a generic message in production builds; development
/// and staging builds add the error itself so testers can report it.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  static const genericMessage = 'Something went wrong. Please try again.';

  static String messageOf(Object error) {
    if (error is AppException) return error.message;
    if (AppEnv.isProduction) return genericMessage;
    final detail = '$error';
    return '$genericMessage\n(${error.runtimeType}: ${detail.length > 200 ? detail.substring(0, 200) : detail})';
  }

  @override
  String toString() => message;
}
