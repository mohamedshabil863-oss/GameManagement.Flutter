import 'package:management_app/import_bindings.dart';

import '_limits_provider.dart';

class BlockNumbersView extends StatelessWidget {
  const BlockNumbersView({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return LimitsProvider(
      role: role,
      child: LimitsPage(
        title: 'Block Booking Numbers',
        chip: 'Restricted Numbers',
        description: 'Configure restricted booking limits and blocked quota per number across assigned games.',
        childRole: role.childRole!,
        content: (context, state) => BlockNumbersEditor(
          initial: state.limits!.blockedNumbers,
          isSaving: state.isSaving,
          onSave: context.read<UserLimitsCubit>().saveBlockedNumbers,
        ),
      ),
    );
  }
}
