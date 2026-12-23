part of 'settings_cubit.dart';

@freezed
abstract class SettingsState with _$SettingsState {
  const SettingsState._();

  const factory SettingsState({
    required Game game,
    @Default(true) bool isLoading,
    GameSettings? settings,
    @Default(false) bool isSaving,
    String? error,
  }) = _SettingsState;

  bool get isReady => settings != null;
}
