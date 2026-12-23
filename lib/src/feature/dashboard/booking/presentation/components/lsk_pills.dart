import 'package:management_app/import_bindings.dart';

/// A B C ALL / AB BC AC ALL / SUPER BOX BOTH in the game colour. Tap = add.
/// First pill solid, the rest soft tint.
class LskPills extends StatelessWidget {
  const LskPills({super.key, required this.game, required this.digits, required this.onTap});

  final Game game;
  final int digits;
  final ValueChanged<List<Lsk>> onTap;

  @override
  Widget build(BuildContext context) {
    final pills = Lsk.pillsFor(digits);
    return Row(
      children: [
        for (var i = 0; i < pills.length; i++) ...[
          if (i > 0) AppStyles.spacing8.horizontalSpace,
          Expanded(
            child: i == 0
                ? Button.filled(title: pills[i].$1, color: game.dark, height: 40.h, onTap: () => onTap(pills[i].$2))
                : Button.tonal(title: pills[i].$1, color: game.dark, height: 40.h, onTap: () => onTap(pills[i].$2)),
          ),
        ],
      ],
    );
  }
}
