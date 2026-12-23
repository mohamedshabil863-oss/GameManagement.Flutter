/// An error whose [message] is safe to show to the user.
///
/// Repositories throw this (or a subclass) for expected failures. Anything
/// else is treated as unexpected and shown with a generic message, so raw
/// server or platform errors never reach the screen.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  static const genericMessage = 'Something went wrong. Please try again.';

  static String messageOf(Object error) => error is AppException ? error.message : genericMessage;

  @override
  String toString() => message;
}
