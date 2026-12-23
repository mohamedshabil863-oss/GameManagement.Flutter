import 'package:management_app/import_bindings.dart';

/// Master DC (Dealer Commission) for the selected game.
class GameDcView extends StatelessWidget {
  const GameDcView({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsBody(
      title: 'Set DC',
      content: (context, state) => DcTableEditor(
        initial: state.settings!.dc,
        isSaving: state.isSaving,
        onSave: context.read<SettingsCubit>().saveDc,
      ),
    );
  }
}