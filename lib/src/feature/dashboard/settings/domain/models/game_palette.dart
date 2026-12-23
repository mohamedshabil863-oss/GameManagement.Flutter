import 'package:management_app/import_bindings.dart';

/// Gradient colours for one game (light → dark).
class GamePalette {
  const GamePalette(this.light, this.dark);

  final Color light;
  final Color dark;

  factory GamePalette.of(Game game) => GamePalette(game.light, game.dark);

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [dark, light],
      );

  /// Needs Flutter 3.27+. On older Flutter use `.value`.
  bool sameAs(GamePalette other) =>
      light.toARGB32() == other.light.toARGB32() && dark.toARGB32() == other.dark.toARGB32();

  /// 12 preset shades in the picker.
  static const presets = <GamePalette>[
    GamePalette(Color(0xFFF97316), Color(0xFFC2410C)), // orange
    GamePalette(Color(0xFF10B981), Color(0xFF047857)), // emerald
    GamePalette(Color(0xFFD946EF), Color(0xFF9333EA)), // magenta
    GamePalette(Color(0xFF2563EB), Color(0xFF1E40AF)), // royal blue
    GamePalette(Color(0xFFEF4444), Color(0xFFB91C1C)), // red
    GamePalette(Color(0xFFF59E0B), Color(0xFFB45309)), // amber
    GamePalette(Color(0xFF14B8A6), Color(0xFF0F766E)), // teal
    GamePalette(Color(0xFF06B6D4), Color(0xFF0E7490)), // cyan
    GamePalette(Color(0xFF6366F1), Color(0xFF4338CA)), // indigo
    GamePalette(Color(0xFF8B5CF6), Color(0xFF6D28D9)), // violet
    GamePalette(Color(0xFFEC4899), Color(0xFFBE185D)), // pink
    GamePalette(Color(0xFF64748B), Color(0xFF334155)), // slate
  ];
}
