import 'package:management_app/import_bindings.dart';

/// Creates the UserLimitsCubit for a limits screen (same for all 5).
class LimitsProvider extends StatelessWidget {
  const LimitsProvider({super.key, required this.role, required this.child, this.withSaleLimits = false});

  /// Logged-in user's role.
  final UserRole role;
  final Widget child;
  final bool withSaleLimits;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserLimitsCubit(
        childRole: role.childRole!,
        preferredGame: context.read<GameCubit>().state.selected,
      )..init(withSaleLimits: withSaleLimits),
      child: child,
    );
  }
}
