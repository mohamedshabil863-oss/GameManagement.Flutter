import 'package:management_app/import_bindings.dart';

/// Change own password. Works for every role.
class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;

  String? _currentError;
  String? _nextError;
  String? _confirmError;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // Passwords are compared as typed; spaces are part of a password.
  bool _validate() {
    final current = _current.text;
    final next = _next.text;
    setState(() {
      _currentError = current.isEmpty ? 'Enter current password' : null;
      _nextError = next.length < 4
          ? 'Minimum 4 characters'
          : (next == current ? 'New password must be different' : null);
      _confirmError = _confirm.text != next ? 'Passwords do not match' : null;
    });
    return _currentError == null && _nextError == null && _confirmError == null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_validate()) return;
    setState(() => _saving = true);
    final error = await context.read<AuthCubit>().changePassword(current: _current.text, next: _next.text);
    if (!mounted) return;
    // On success AppGate closes this screen and shows Login.
    setState(() {
      _saving = false;
      _currentError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScreen(
      title: 'Change Password',
      showGameChip: false,
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
        children: [
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const IconTile(icon: Icons.shield_outlined),
                AppStyles.spacing12.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Security Update',
                        style: AppStyles.text16Px.w700.dark,
                      ),
                      AppStyles.spacing4.verticalSpace,
                      Text(
                        'Update your password regularly to keep your account secure.',
                        style: AppStyles.text13Px.w500.secondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AppStyles.spacing16.verticalSpace,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WordField.password(
                  label: 'Current Password',
                  controller: _current,
                  hintText: 'Enter current password',
                  errorText: _currentError,
                  onChanged: (_) => setState(() => _currentError = null),
                ),
                AppStyles.spacing16.verticalSpace,
                WordField.password(
                  label: 'New Password',
                  controller: _next,
                  hintText: 'Enter new password',
                  errorText: _nextError,
                  onChanged: (_) => setState(() => _nextError = null),
                ),
                AppStyles.spacing16.verticalSpace,
                WordField.password(
                  label: 'Confirm Password',
                  controller: _confirm,
                  hintText: 'Re-enter new password',
                  errorText: _confirmError,
                  onChanged: (_) => setState(() => _confirmError = null),
                ),
              ],
            ),
          ),
          AppStyles.spacing24.verticalSpace,
          Button.filled(title: 'Update Password', icon: Icons.check_rounded, isLoading: _saving, onTap: _submit),
          CancelButton(enabled: !_saving),
        ],
      ),
    );
  }
}
