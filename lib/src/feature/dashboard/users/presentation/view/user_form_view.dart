import 'package:management_app/import_bindings.dart';

/// Creates a child user, or edits [user]. Needs a [UsersCubit] above it.
///
/// Username and password are required on create and at least one game must
/// be allotted. The server validates everything again.
class UserFormView extends StatefulWidget {
  const UserFormView({super.key, required this.role, this.user});

  /// Logged-in user's role.
  final UserRole role;
  final ManagedUser? user;

  @override
  State<UserFormView> createState() => _UserFormViewState();
}

class _UserFormViewState extends State<UserFormView> {
  late final TextEditingController _username;
  final _password = TextEditingController();
  late Set<UserPermission> _permissions;
  late Set<Game> _games;
  late final List<Game> _allowed;

  String? _usernameError;
  String? _passwordError;
  String? _gamesError;

  UserRole get _child => widget.role.childRole!;
  bool get _isEdit => widget.user != null;
  bool get _isMaster => widget.role == UserRole.master;

  @override
  void initState() {
    super.initState();
    _allowed = context.read<GameCubit>().state.visibleGames;
    final u = widget.user;
    _username = TextEditingController(text: u?.username ?? '');
    // Create: every switch starts OFF. Edit: the user's saved switches.
    final shown = UserPermission.forChild(_child);
    _permissions = {...?u?.permissions.where(shown.contains)};
    _games = {...?u?.games.where(_allowed.contains)};
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  bool _validate() {
    final username = _username.text.trim();
    final password = _password.text;
    setState(() {
      // Create: both required. Edit: username is locked, empty password = keep current.
      _usernameError = !_isEdit && username.isEmpty ? 'Required' : null;
      _passwordError = !_isEdit && password.trim().isEmpty ? 'Required' : null;
      _gamesError = _games.isEmpty ? 'Select at least one game' : null;
    });
    return _usernameError == null && _passwordError == null && _gamesError == null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_validate()) return;

    final password = _password.text;
    final draft = UserDraft(
      username: _username.text.trim(),
      password: password.trim().isEmpty ? null : password,
      permissions: _permissions,
      games: Game.values.where(_games.contains).toList(),
    );

    final error = await context.read<UsersCubit>().save(draft, existing: widget.user);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      AppSnack.show(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = context.select((UsersCubit c) => c.state.isBusy);

    return GameScreen(
      title: _isEdit ? 'Edit ${_child.label}' : 'Create ${_child.label}',
      showGameChip: false,
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          if (_isMaster && !_isEdit) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Text(
                'New Administrator',
                style: AppStyles.text20Px.w800.dark,
              ),
            ),
            AppStyles.spacing4.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Text(
                'Configure security credentials and lottery tier privileges.',
                style: AppStyles.text13Px.w500.secondary,
              ),
            ),
            AppStyles.spacing24.verticalSpace,
          ],

          // Credentials
          const SectionLabel('Account Credentials'),
          WordField(
            controller: _username,
            label: _isMaster ? 'Username' : '${_child.label} Username',
            hintText: 'Enter username',
            enabled: !_isEdit,
            maxLength: 32,
            textInputAction: TextInputAction.next,
            prefixIcon: const Icon(Icons.person_outline_rounded),
            errorText: _usernameError,
            onChanged: (_) => setState(() => _usernameError = null),
          ),
          AppStyles.spacing16.verticalSpace,
          WordField.password(
            controller: _password,
            label: _isMaster ? 'Password' : 'Security Passcode',
            hintText: _isEdit ? 'Leave blank to keep current' : 'Enter password',
            errorText: _passwordError,
            onChanged: (_) => setState(() => _passwordError = null),
          ),
          AppStyles.spacing24.verticalSpace,

          // Permissions
          SectionLabel(
            '${_child.label} Permissions',
            trailing: Text(
              '${_permissions.length} ON',
              style: AppStyles.text11Px.w700.primary,
            ),
          ),
          PermissionSwitches(
            options: UserPermission.forChild(_child),
            selected: _permissions,
            onChanged: (p, on) => setState(() => on ? _permissions.add(p) : _permissions.remove(p)),
          ),
          AppStyles.spacing24.verticalSpace,

          // Allotted games
          const SectionLabel('Allot Game'),
          GameAllotSelector(
            allowed: _allowed,
            selected: _games,
            errorText: _gamesError,
            onToggle: (g) => setState(() {
              _games.contains(g) ? _games.remove(g) : _games.add(g);
              _gamesError = null;
            }),
          ),
          AppStyles.spacing24.verticalSpace,

          Button.filled(
            title: _isEdit ? 'Save Changes' : 'Save ${_child.label}',
            icon: Icons.check_rounded,
            isLoading: isBusy,
            onTap: _submit,
          ),
          CancelButton(enabled: !isBusy),
        ],
      ),
    );
  }
}