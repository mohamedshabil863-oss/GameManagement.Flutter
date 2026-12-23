import 'package:management_app/import_bindings.dart';

import '_limits_provider.dart';

class SetBookingCountView extends StatelessWidget {
  const SetBookingCountView({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return LimitsProvider(
      role: role,
      child: LimitsPage(
        title: 'Set Booking Number Count',
        chip: 'Booking Limits',
        description: 'Configure maximum booking threshold counts and auto- calculated limits across assigned games.',
        childRole: role.childRole!,
        content: (context, state) => BookingCountEditor(
          initial: state.limits!.bookingCount,
          isSaving: state.isSaving,
          onSave: context.read<UserLimitsCubit>().saveBookingCount,
        ),
      ),
    );
  }
}
