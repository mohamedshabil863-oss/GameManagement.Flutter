import 'package:management_app/import_bindings.dart';

/// Master blocked numbers for the selected game.
class GameBlockNumbersView extends StatelessWidget {
  const GameBlockNumbersView({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsBody(
      title: 'Block Booking Number',
      content: (context, state) => BlockNumbersEditor(
        title: 'Restricted Numbers',
        initial: state.settings!.blockedNumbers,
        isSaving: state.isSaving,
        onSave: context.read<SettingsCubit>().saveBlockedNumbers,
      ),
    );
  }
}
