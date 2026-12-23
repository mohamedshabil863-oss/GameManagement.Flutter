import 'package:management_app/import_bindings.dart';

/// Login for every role. [AppGate] switches to Home once [AuthCubit] is
/// authenticated.
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  String? _error;

  AuthCubit get _cubit => context.read<AuthCubit>();

  @override
  void initState() {
    super.initState();
    // Reason for the last logout (session expired, blocked …).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final message = _cubit.state.message;
      if (message != null && mounted) {
        AppSnack.show(context, message);
        _cubit.clearMessage();
      }
    });
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    final error = await _cubit.login(username: _username.text, password: _password.text);
    if (mounted) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.select((AuthCubit c) => c.state.isSubmitting);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppStyles.topBarGutter.w, vertical: AppStyles.spacing24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LoginHeader(),
                AppStyles.spacing32.verticalSpace,
                AppCard(
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        WordField(
                          controller: _username,
                          label: 'Username',
                          hintText: 'Enter username',
                          enabled: !isSubmitting,
                          maxLength: 32,
                          autofillHints: const [AutofillHints.username],
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icon(Icons.person_outline_rounded, size: AppStyles.iconSize.r),
                          onChanged: (_) => _error == null ? null : setState(() => _error = null),
                          onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                        ),
                        AppStyles.spacing16.verticalSpace,
                        WordField.password(
                          controller: _password,
                          focusNode: _passwordFocus,
                          enabled: !isSubmitting,
                          textInputAction: TextInputAction.done,
                          errorText: _error,
                          onChanged: (_) => _error == null ? null : setState(() => _error = null),
                          onFieldSubmitted: (_) => _login(),
                        ),
                        AppStyles.spacing24.verticalSpace,
                        Button.filled(
                          title: 'Login',
                          icon: Icons.login_rounded,
                          isLoading: isSubmitting,
                          onTap: _login,
                        ),
                      ],
                    ),
                  ),
                ),
                AppStyles.spacing16.verticalSpace,
                Text(
                  'Forgot password? Contact your admin.',
                  textAlign: TextAlign.center,
                  style: AppStyles.text12Px.w500.secondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}