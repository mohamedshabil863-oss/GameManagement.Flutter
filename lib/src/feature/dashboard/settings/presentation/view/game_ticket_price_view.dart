import 'package:management_app/import_bindings.dart';

/// Master ticket price for the selected game.
class GameTicketPriceView extends StatelessWidget {
  const GameTicketPriceView({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsBody(
      title: 'Ticket Price',
      content: (context, state) => TicketPriceEditor(
        initial: state.settings!.ticketPrice,
        isSaving: state.isSaving,
        onSave: context.read<SettingsCubit>().saveTicketPrice,
        layout: TicketPriceLayout.table,
        saveLabel: 'Save Ticket Prices',
      ),
    );
  }
}
