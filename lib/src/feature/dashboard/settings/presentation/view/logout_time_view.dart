import 'package:management_app/import_bindings.dart';

/// Global idle-logout and user-purge intervals (minutes).
class LogoutTimeView extends StatefulWidget {
  const LogoutTimeView({super.key});

  @override
  State<LogoutTimeView> createState() => _LogoutTimeViewState();
}

class _LogoutTimeViewState extends State<LogoutTimeView> {
  static const _idlePresets = [5, 15, 30, 60];
  static const _purgePresets = [0, 1440, 10080, 43200]; // never, 1 day, 7 days, 30 days

  final _repo = SettingsRepo.instance;
  final _idle = TextEditingController();
  final _purge = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _idle.addListener(_refresh);
    _purge.addListener(_refresh);
    _load();
  }

  void _refresh() => setState(() {});

  Future<void> _load() async {
    final s = await _repo.fetchSecurity();
    if (!mounted) return;
    _idle.text = '${s.idleLogoutMinutes}';
    _purge.text = '${s.purgeMinutes}';
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _idle.dispose();
    _purge.dispose();
    super.dispose();
  }

  String _purgeLabel(int v) => switch (v) {
        0 => 'Never',
        1440 => '1 day',
        10080 => '7 days',
        43200 => '30 days',
        _ => '$v min',
      };

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await _repo.saveSecurity(SecuritySettings(
        idleLogoutMinutes: int.tryParse(_idle.text.trim()) ?? 0,
        purgeMinutes: int.tryParse(_purge.text.trim()) ?? 0,
      ));
      if (mounted) AppSnack.show(context, 'Logout time saved');
    } catch (e, s) {
      AppLogger.error(e, s);
      if (mounted) AppSnack.show(context, AppException.messageOf(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScreen(
      title: 'Logout Time',
      showGameChip: false,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
              children: [
                Row(
                  children: [
                    const IconTile(icon: Icons.timer_outlined, size: 24),
                    AppStyles.spacing8.horizontalSpace,
                    Text(
                      'Session & Retention',
                      style: AppStyles.text16Px.w700.dark,
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(32.w, 4.h, 0, 20.h),
                  child: Text(
                    'Configure automatic inactivity logout and user retention threshold in minutes.',
                    style: AppStyles.text13Px.w500.secondary,
                  ),
                ),
                AppCard(
                  title: 'Idle Logout Interval',
                  subtitle: 'System will automatically terminate idle sessions after this duration.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StepperField(label: 'Minutes', controller: _idle, step: 5, suffix: 'min'),
                      AppStyles.spacing12.verticalSpace,
                      PresetPills(
                        values: _idlePresets,
                        selected: int.tryParse(_idle.text),
                        labelBuilder: (v) => '$v min',
                        onTap: (v) => _idle.text = '$v',
                      ),
                    ],
                  ),
                ),
                AppStyles.spacing16.verticalSpace,
                AppCard(
                  title: 'User Retention / Purge Interval',
                  subtitle: 'Retention duration before unverified or inactive user records are permanently purged.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StepperField(label: 'Minutes', controller: _purge, step: 60, suffix: 'min'),
                      AppStyles.spacing12.verticalSpace,
                      PresetPills(
                        values: _purgePresets,
                        selected: int.tryParse(_purge.text),
                        labelBuilder: _purgeLabel,
                        onTap: (v) => _purge.text = '$v',
                      ),
                    ],
                  ),
                ),
                AppStyles.spacing24.verticalSpace,
                Button.filled(title: 'Save', icon: Icons.check_rounded, isLoading: _saving, onTap: _save),
              ],
            ),
    );
  }
}
