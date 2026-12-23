import 'package:management_app/import_bindings.dart';

import '_limits_provider.dart';

/// Set DC for a child user (Master → Admin, Admin → Dealer, Dealer → Sub Dealer).
class SetDcView extends StatelessWidget {
  const SetDcView({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return LimitsProvider(
      role: role,
      child: LimitsPage(
        title: 'Set DC',
        chip: 'Dealer Commission',
        description: 'Configure tiered dealer commission points (DC) across assigned regional channels.',
        childRole: role.childRole!,
        content: (context, state) => DcTableEditor(
          initial: state.limits!.dc,
          isSaving: state.isSaving,
          onSave: context.read<UserLimitsCubit>().saveDc,
        ),
      ),
    );
  }
}