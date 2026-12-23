import 'package:management_app/import_bindings.dart';

/// Returned after a successful submit.
class BookingReceipt {
  const BookingReceipt({
    required this.billId,
    required this.count,
    required this.dAmount,
    required this.cAmount,
    required this.createdAt,
  });

  final String billId;
  final int count;
  final double dAmount;
  final double cAmount;
  final DateTime createdAt;
}

/// Booking is disabled or the draw has closed.
class DrawClosedException extends AppException {
  const DrawClosedException([super.message = 'Booking is closed for this draw']);
}