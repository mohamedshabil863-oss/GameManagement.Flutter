import 'package:management_app/import_bindings.dart';

class UsersListView extends StatelessWidget {
  const UsersListView({super.key, required this.role});

  /// Logged-in user's role.
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UsersCubit(childRole: role.childRole!)..load(),
      child: _UsersListBody(role: role),
    );
  }
}

class _UsersListBody extends StatefulWidget {
  const _UsersListBody({required this.role});
  final UserRole role;

  @override
  State<_UsersListBody> createState() => _UsersListBodyState();
}

class _UsersListBodyState extends State<_UsersListBody> {
  final _searchFocus = FocusNode();
  final _search = TextEditingController();

  UserRole get _child => widget.role.childRole!;

  @override
  void dispose() {
    _searchFocus.dispose();
    _search.dispose();
    super.dispose();
  }

  /// Pushes [screen] with the same UsersCubit.
  void _open(Widget screen) {
    final cubit = context.read<UsersCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BlocProvider.value(value: cubit, child: screen)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UsersCubit>();

    return GameScreen(
      title: '${_child.label}s',
      showGameChip: false,
      actions: [
        IconButton(
          onPressed: _searchFocus.requestFocus,
          icon: Icon(Icons.search_rounded, size: 20.r, color: AppColors.textBody),
        ),
      ],
      bottom: Button.filled(
        title: 'Add ${_child.label}',
        icon: Icons.person_add_alt_outlined,
        onTap: () => _open(UserFormView(role: widget.role)),
      ),
      body: BlocBuilder<UsersCubit, UsersState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: WordField(
                    controller: _search,
                    focusNode: _searchFocus,
                    hintText: 'Search users...',
                    textInputAction: TextInputAction.search,
                    prefixIcon: Icon(Icons.search_rounded, size: 18.r),
                    onChanged: cubit.search,
                  ),
                ),
                if (state.isLoading && state.users.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 80.h),
                    child: const Center(child: CircularProgressIndicator()),
                  )
                else if (state.error != null && state.users.isEmpty)
                  EmptyState.error(message: state.error, onRetry: cubit.load)
                else ...[
                  UsersCountHeader(total: state.users.length, blocked: state.blockedCount, childRole: _child),
                  if (state.filtered.isEmpty)
                    const EmptyState()
                  else
                    for (final user in state.filtered) ...[
                      UserListItem(
                        user: user,
                        onTap: () => _open(UserDetailsView(role: widget.role, userId: user.id)),
                      ),
                      AppStyles.spacing12.verticalSpace,
                    ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
