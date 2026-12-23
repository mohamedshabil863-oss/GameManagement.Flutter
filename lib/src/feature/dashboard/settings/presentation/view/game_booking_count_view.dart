import 'package:management_app/import_bindings.dart';

/// Master booking number count for the selected game.
class GameBookingCountView extends StatelessWidget {
  const GameBookingCountView({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsBody(
      title: 'Booking Number Count',
      content: (context, state) => BookingCountEditor(
        initial: state.settings!.bookingCount,
        isSaving: state.isSaving,
        onSave: context.read<SettingsCubit>().saveBookingCount,
      ),
    );
  }
}
