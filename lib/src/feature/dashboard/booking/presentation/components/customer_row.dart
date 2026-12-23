import 'package:management_app/import_bindings.dart';

/// Customer name field. Dealer also gets a "Sub Dealer" button beside it.
class CustomerRow extends StatelessWidget {
  const CustomerRow({
    super.key,
    required this.controller,
    required this.game,
    this.subDealerName,
    this.onSubDealer,
  });

  final TextEditingController controller;
  final Game game;
  final String? subDealerName;

  /// Null = Sub Dealer screen (no button, field is full width).
  final VoidCallback? onSubDealer;

  @override
  Widget build(BuildContext context) {
    final field = WordField(
      controller: controller,
      label: onSubDealer == null ? 'Customer Name' : null,
      hintText: 'Customer Name',
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      prefixIcon: const Icon(Icons.person_outline_rounded),
    );

    if (onSubDealer == null) return field;

    return Row(
      children: [
        Expanded(child: field),
        AppStyles.spacing8.horizontalSpace,
        Button.outlined(
          title: subDealerName ?? 'Sub Dealer',
          color: game.dark,
          width: 112.w,
          style: AppStyles.text12Px.w700.kcolor(game.dark),
          onTap: onSubDealer!,
        ),
      ],
    );
  }
}
