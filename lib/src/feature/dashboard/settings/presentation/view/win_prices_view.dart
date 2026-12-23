import 'package:management_app/import_bindings.dart';

/// Win amount matrix for the selected game.
class WinPricesView extends StatelessWidget {
  const WinPricesView({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsBody(
      title: 'Win Prices',
      content: (context, state) => WinPricesEditor(
        initial: state.settings!.winPrices,
        isSaving: state.isSaving,
        onSave: context.read<SettingsCubit>().saveWinPrices,
      ),
    );
  }
}
