import 'package:management_app/import_bindings.dart';

import '_limits_provider.dart';

class SetTicketPriceView extends StatelessWidget {
  const SetTicketPriceView({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final child = role.childRole!;
    return LimitsProvider(
      role: role,
      child: LimitsPage(
        title: 'Set Ticket Price',
        chip: '${child.label} Pricing',
        description: 'Configure tiered lottery stake amounts across assigned regional administrative channels.',
        childRole: child,
        content: (context, state) => TicketPriceEditor(
          initial: state.limits!.ticketPrice,
          isSaving: state.isSaving,
          onSave: context.read<UserLimitsCubit>().saveTicketPrice,
        ),
      ),
    );
  }
}
