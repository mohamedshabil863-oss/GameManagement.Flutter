// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$GameState {
  /// Currently selected game (applies to all game-specific screens).
  Game? get selected => throw _privateConstructorUsedError;

  /// Games allotted to the logged-in user. Empty = not loaded yet.
  List<Game> get allotted => throw _privateConstructorUsedError;

  /// Live card info, keyed by game. Not cached.
  Map<Game, GameOverview> get overview => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $GameStateCopyWith<GameState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GameStateCopyWith<$Res> {
  factory $GameStateCopyWith(GameState value, $Res Function(GameState) then) =
      _$GameStateCopyWithImpl<$Res, GameState>;
  @useResult
  $Res call(
      {Game? selected,
      List<Game> allotted,
      Map<Game, GameOverview> overview,
      bool isLoading});
}

/// @nodoc
class _$GameStateCopyWithImpl<$Res, $Val extends GameState>
    implements $GameStateCopyWith<$Res> {
  _$GameStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? selected = freezed,
    Object? allotted = null,
    Object? overview = null,
    Object? isLoading = null,
  }) {
    return _then(_value.copyWith(
      selected: freezed == selected
          ? _value.selected
          : selected // ignore: cast_nullable_to_non_nullable
              as Game?,
      allotted: null == allotted
          ? _value.allotted
          : allotted // ignore: cast_nullable_to_non_nullable
              as List<Game>,
      overview: null == overview
          ? _value.overview
          : overview // ignore: cast_nullable_to_non_nullable
              as Map<Game, GameOverview>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$GameStateImplCopyWith<$Res>
    implements $GameStateCopyWith<$Res> {
  factory _$$GameStateImplCopyWith(
          _$GameStateImpl value, $Res Function(_$GameStateImpl) then) =
      __$$GameStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {Game? selected,
      List<Game> allotted,
      Map<Game, GameOverview> overview,
      bool isLoading});
}

/// @nodoc
class __$$GameStateImplCopyWithImpl<$Res>
    extends _$GameStateCopyWithImpl<$Res, _$GameStateImpl>
    implements _$$GameStateImplCopyWith<$Res> {
  __$$GameStateImplCopyWithImpl(
      _$GameStateImpl _value, $Res Function(_$GameStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? selected = freezed,
    Object? allotted = null,
    Object? overview = null,
    Object? isLoading = null,
  }) {
    return _then(_$GameStateImpl(
      selected: freezed == selected
          ? _value.selected
          : selected // ignore: cast_nullable_to_non_nullable
              as Game?,
      allotted: null == allotted
          ? _value._allotted
          : allotted // ignore: cast_nullable_to_non_nullable
              as List<Game>,
      overview: null == overview
          ? _value._overview
          : overview // ignore: cast_nullable_to_non_nullable
              as Map<Game, GameOverview>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$GameStateImpl extends _GameState with DiagnosticableTreeMixin {
  const _$GameStateImpl(
      {this.selected,
      final List<Game> allotted = const <Game>[],
      final Map<Game, GameOverview> overview = const <Game, GameOverview>{},
      this.isLoading = false})
      : _allotted = allotted,
        _overview = overview,
        super._();

  /// Currently selected game (applies to all game-specific screens).
  @override
  final Game? selected;

  /// Games allotted to the logged-in user. Empty = not loaded yet.
  final List<Game> _allotted;

  /// Games allotted to the logged-in user. Empty = not loaded yet.
  @override
  @JsonKey()
  List<Game> get allotted {
    if (_allotted is EqualUnmodifiableListView) return _allotted;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allotted);
  }

  /// Live card info, keyed by game. Not cached.
  final Map<Game, GameOverview> _overview;

  /// Live card info, keyed by game. Not cached.
  @override
  @JsonKey()
  Map<Game, GameOverview> get overview {
    if (_overview is EqualUnmodifiableMapView) return _overview;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_overview);
  }

  @override
  @JsonKey()
  final bool isLoading;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'GameState(selected: $selected, allotted: $allotted, overview: $overview, isLoading: $isLoading)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'GameState'))
      ..add(DiagnosticsProperty('selected', selected))
      ..add(DiagnosticsProperty('allotted', allotted))
      ..add(DiagnosticsProperty('overview', overview))
      ..add(DiagnosticsProperty('isLoading', isLoading));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GameStateImpl &&
            (identical(other.selected, selected) ||
                other.selected == selected) &&
            const DeepCollectionEquality().equals(other._allotted, _allotted) &&
            const DeepCollectionEquality().equals(other._overview, _overview) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      selected,
      const DeepCollectionEquality().hash(_allotted),
      const DeepCollectionEquality().hash(_overview),
      isLoading);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$GameStateImplCopyWith<_$GameStateImpl> get copyWith =>
      __$$GameStateImplCopyWithImpl<_$GameStateImpl>(this, _$identity);
}

abstract class _GameState extends GameState {
  const factory _GameState(
      {final Game? selected,
      final List<Game> allotted,
      final Map<Game, GameOverview> overview,
      final bool isLoading}) = _$GameStateImpl;
  const _GameState._() : super._();

  @override

  /// Currently selected game (applies to all game-specific screens).
  Game? get selected;
  @override

  /// Games allotted to the logged-in user. Empty = not loaded yet.
  List<Game> get allotted;
  @override

  /// Live card info, keyed by game. Not cached.
  Map<Game, GameOverview> get overview;
  @override
  bool get isLoading;
  @override
  @JsonKey(ignore: true)
  _$$GameStateImplCopyWith<_$GameStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
