// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'monitor_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$MonitorState {
  Game get game => throw _privateConstructorUsedError;
  MonitorLimits? get limits => throw _privateConstructorUsedError;
  List<MonitorEntry> get entries => throw _privateConstructorUsedError;

  /// null = all categories.
  LskFilter get lsk => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isSaving => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $MonitorStateCopyWith<MonitorState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MonitorStateCopyWith<$Res> {
  factory $MonitorStateCopyWith(
          MonitorState value, $Res Function(MonitorState) then) =
      _$MonitorStateCopyWithImpl<$Res, MonitorState>;
  @useResult
  $Res call(
      {Game game,
      MonitorLimits? limits,
      List<MonitorEntry> entries,
      LskFilter lsk,
      DateTime? updatedAt,
      bool isLoading,
      bool isSaving,
      String? error});
}

/// @nodoc
class _$MonitorStateCopyWithImpl<$Res, $Val extends MonitorState>
    implements $MonitorStateCopyWith<$Res> {
  _$MonitorStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? game = null,
    Object? limits = freezed,
    Object? entries = null,
    Object? lsk = null,
    Object? updatedAt = freezed,
    Object? isLoading = null,
    Object? isSaving = null,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      game: null == game
          ? _value.game
          : game // ignore: cast_nullable_to_non_nullable
              as Game,
      limits: freezed == limits
          ? _value.limits
          : limits // ignore: cast_nullable_to_non_nullable
              as MonitorLimits?,
      entries: null == entries
          ? _value.entries
          : entries // ignore: cast_nullable_to_non_nullable
              as List<MonitorEntry>,
      lsk: null == lsk
          ? _value.lsk
          : lsk // ignore: cast_nullable_to_non_nullable
              as LskFilter,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSaving: null == isSaving
          ? _value.isSaving
          : isSaving // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MonitorStateImplCopyWith<$Res>
    implements $MonitorStateCopyWith<$Res> {
  factory _$$MonitorStateImplCopyWith(
          _$MonitorStateImpl value, $Res Function(_$MonitorStateImpl) then) =
      __$$MonitorStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {Game game,
      MonitorLimits? limits,
      List<MonitorEntry> entries,
      LskFilter lsk,
      DateTime? updatedAt,
      bool isLoading,
      bool isSaving,
      String? error});
}

/// @nodoc
class __$$MonitorStateImplCopyWithImpl<$Res>
    extends _$MonitorStateCopyWithImpl<$Res, _$MonitorStateImpl>
    implements _$$MonitorStateImplCopyWith<$Res> {
  __$$MonitorStateImplCopyWithImpl(
      _$MonitorStateImpl _value, $Res Function(_$MonitorStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? game = null,
    Object? limits = freezed,
    Object? entries = null,
    Object? lsk = null,
    Object? updatedAt = freezed,
    Object? isLoading = null,
    Object? isSaving = null,
    Object? error = freezed,
  }) {
    return _then(_$MonitorStateImpl(
      game: null == game
          ? _value.game
          : game // ignore: cast_nullable_to_non_nullable
              as Game,
      limits: freezed == limits
          ? _value.limits
          : limits // ignore: cast_nullable_to_non_nullable
              as MonitorLimits?,
      entries: null == entries
          ? _value._entries
          : entries // ignore: cast_nullable_to_non_nullable
              as List<MonitorEntry>,
      lsk: null == lsk
          ? _value.lsk
          : lsk // ignore: cast_nullable_to_non_nullable
              as LskFilter,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSaving: null == isSaving
          ? _value.isSaving
          : isSaving // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$MonitorStateImpl extends _MonitorState with DiagnosticableTreeMixin {
  const _$MonitorStateImpl(
      {required this.game,
      this.limits,
      final List<MonitorEntry> entries = const <MonitorEntry>[],
      this.lsk = LskFilter.all,
      this.updatedAt,
      this.isLoading = false,
      this.isSaving = false,
      this.error})
      : _entries = entries,
        super._();

  @override
  final Game game;
  @override
  final MonitorLimits? limits;
  final List<MonitorEntry> _entries;
  @override
  @JsonKey()
  List<MonitorEntry> get entries {
    if (_entries is EqualUnmodifiableListView) return _entries;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_entries);
  }

  /// null = all categories.
  @override
  @JsonKey()
  final LskFilter lsk;
  @override
  final DateTime? updatedAt;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isSaving;
  @override
  final String? error;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'MonitorState(game: $game, limits: $limits, entries: $entries, lsk: $lsk, updatedAt: $updatedAt, isLoading: $isLoading, isSaving: $isSaving, error: $error)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'MonitorState'))
      ..add(DiagnosticsProperty('game', game))
      ..add(DiagnosticsProperty('limits', limits))
      ..add(DiagnosticsProperty('entries', entries))
      ..add(DiagnosticsProperty('lsk', lsk))
      ..add(DiagnosticsProperty('updatedAt', updatedAt))
      ..add(DiagnosticsProperty('isLoading', isLoading))
      ..add(DiagnosticsProperty('isSaving', isSaving))
      ..add(DiagnosticsProperty('error', error));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MonitorStateImpl &&
            (identical(other.game, game) || other.game == game) &&
            (identical(other.limits, limits) || other.limits == limits) &&
            const DeepCollectionEquality().equals(other._entries, _entries) &&
            (identical(other.lsk, lsk) || other.lsk == lsk) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSaving, isSaving) ||
                other.isSaving == isSaving) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      game,
      limits,
      const DeepCollectionEquality().hash(_entries),
      lsk,
      updatedAt,
      isLoading,
      isSaving,
      error);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$MonitorStateImplCopyWith<_$MonitorStateImpl> get copyWith =>
      __$$MonitorStateImplCopyWithImpl<_$MonitorStateImpl>(this, _$identity);
}

abstract class _MonitorState extends MonitorState {
  const factory _MonitorState(
      {required final Game game,
      final MonitorLimits? limits,
      final List<MonitorEntry> entries,
      final LskFilter lsk,
      final DateTime? updatedAt,
      final bool isLoading,
      final bool isSaving,
      final String? error}) = _$MonitorStateImpl;
  const _MonitorState._() : super._();

  @override
  Game get game;
  @override
  MonitorLimits? get limits;
  @override
  List<MonitorEntry> get entries;
  @override

  /// null = all categories.
  LskFilter get lsk;
  @override
  DateTime? get updatedAt;
  @override
  bool get isLoading;
  @override
  bool get isSaving;
  @override
  String? get error;
  @override
  @JsonKey(ignore: true)
  _$$MonitorStateImplCopyWith<_$MonitorStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
