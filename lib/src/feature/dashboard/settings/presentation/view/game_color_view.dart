import 'package:management_app/import_bindings.dart';

/// Pick a gradient for each game. Global (not per selected game).
class GameColorView extends StatefulWidget {
  const GameColorView({super.key});

  @override
  State<GameColorView> createState() => _GameColorViewState();
}

class _GameColorViewState extends State<GameColorView> {
  final _repo = SettingsRepo.instance;

  Map<Game, GamePalette>? _palettes;
  Game _active = Game.dr1;
  late GamePalette _pending;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final palettes = await _repo.fetchPalettes();
    if (!mounted) return;
    setState(() {
      _palettes = palettes;
      _pending = palettes[_active]!;
    });
  }

  void _selectGame(Game game) => setState(() {
        _active = game;
        _pending = _palettes![game]!;
      });

  void _apply() => setState(() => _palettes![_active] = _pending);

  void _reset() => setState(() {
        _palettes![_active] = GamePalette.of(_active);
        _pending = _palettes![_active]!;
      });

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await _repo.savePalettes(_palettes!);
      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnack.show(context, 'Game colours saved');
    } catch (e, s) {
      AppLogger.error(e, s);
      if (mounted) AppSnack.show(context, AppException.messageOf(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palettes = _palettes;

    return GameScreen(
      title: 'Set Game Color',
      showGameChip: false,
      body: palettes == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              children: [
                for (final g in Game.values) ...[
                  GamePaletteCard(
                    game: g,
                    palette: palettes[g]!,
                    isActive: g == _active,
                    onTap: () => _selectGame(g),
                  ),
                  AppStyles.spacing12.verticalSpace,
                ],
                AppStyles.spacing4.verticalSpace,
                AppCard(
                  title: 'Editing ${_active.label}',
                  trailing: TextButton(onPressed: _reset, child: const Text('Reset')),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 64.h,
                        padding: EdgeInsets.symmetric(horizontal: AppStyles.spacing16.w),
                        decoration: BoxDecoration(
                          gradient: _pending.gradient,
                          borderRadius: BorderRadius.circular(AppStyles.radiusButton.r),
                        ),
                        child: Row(
                          children: [
                            Icon(_active.icon, size: 22.r, color: Colors.white),
                            AppStyles.spacing10.horizontalSpace,
                            Text(
                              '${_active.label} Draw Session',
                              style: AppStyles.text16Px.w700.light,
                            ),
                          ],
                        ),
                      ),
                      AppStyles.spacing16.verticalSpace,
                      ColorPresetGrid(selected: _pending, onSelect: (p) => setState(() => _pending = p)),
                      AppStyles.spacing16.verticalSpace,
                      Button.tonal(
                        title: 'Apply to ${_active.label}',
                        isDisabled: _pending.sameAs(palettes[_active]!),
                        onTap: _apply,
                      ),
                    ],
                  ),
                ),
                AppStyles.spacing24.verticalSpace,
                Button.filled(title: 'Save Colours', icon: Icons.check_rounded, isLoading: _saving, onTap: _save),
                CancelButton(enabled: !_saving),
              ],
            ),
    );
  }
}
