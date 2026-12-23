// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BookingState {
  Game get game => throw _privateConstructorUsedError;
  int get digits => throw _privateConstructorUsedError;
  BookingMode get mode => throw _privateConstructorUsedError;
  BookingRates? get rates => throw _privateConstructorUsedError;
  List<BookingEntry> get entries => throw _privateConstructorUsedError;

  /// Dealer only: booking on behalf of this Sub Dealer.
  ManagedUser? get subDealer => throw _privateConstructorUsedError;
  bool get isSubmitting => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $BookingStateCopyWith<BookingState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BookingStateCopyWith<$Res> {
  factory $BookingStateCopyWith(
          BookingState value, $Res Function(BookingState) then) =
      _$BookingStateCopyWithImpl<$Res, BookingState>;
  @useResult
  $Res call(
      {Game game,
      int digits,
      BookingMode mode,
      BookingRates? rates,
      List<BookingEntry> entries,
      ManagedUser? subDealer,
      bool isSubmitting});
}

/// @nodoc
class _$BookingStateCopyWithImpl<$Res, $Val extends BookingState>
    implements $BookingStateCopyWith<$Res> {
  _$BookingStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? game = null,
    Object? digits = null,
    Object? mode = null,
    Object? rates = freezed,
    Object? entries = null,
    Object? subDealer = freezed,
    Object? isSubmitting = null,
  }) {
    return _then(_value.copyWith(
      game: null == game
          ? _value.game
          : game // ignore: cast_nullable_to_non_nullable
              as Game,
      digits: null == digits
          ? _value.digits
          : digits // ignore: cast_nullable_to_non_nullable
              as int,
      mode: null == mode
          ? _value.mode
          : mode // ignore: cast_nullable_to_non_nullable
              as BookingMode,
      rates: freezed == rates
          ? _value.rates
          : rates // ignore: cast_nullable_to_non_nullable
              as BookingRates?,
      entries: null == entries
          ? _value.entries
          : entries // ignore: cast_nullable_to_non_nullable
              as List<BookingEntry>,
      subDealer: freezed == subDealer
          ? _value.subDealer
          : subDealer // ignore: cast_nullable_to_non_nullable
              as ManagedUser?,
      isSubmitting: null == isSubmitting
          ? _value.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BookingStateImplCopyWith<$Res>
    implements $BookingStateCopyWith<$Res> {
  factory _$$BookingStateImplCopyWith(
          _$BookingStateImpl value, $Res Function(_$BookingStateImpl) then) =
      __$$BookingStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {Game game,
      int digits,
      BookingMode mode,
      BookingRates? rates,
      List<BookingEntry> entries,
      ManagedUser? subDealer,
      bool isSubmitting});
}

/// @nodoc
class __$$BookingStateImplCopyWithImpl<$Res>
    extends _$BookingStateCopyWithImpl<$Res, _$BookingStateImpl>
    implements _$$BookingStateImplCopyWith<$Res> {
  __$$BookingStateImplCopyWithImpl(
      _$BookingStateImpl _value, $Res Function(_$BookingStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? game = null,
    Object? digits = null,
    Object? mode = null,
    Object? rates = freezed,
    Object? entries = null,
    Object? subDealer = freezed,
    Object? isSubmitting = null,
  }) {
    return _then(_$BookingStateImpl(
      game: null == game
          ? _value.game
          : game // ignore: cast_nullable_to_non_nullable
              as Game,
      digits: null == digits
          ? _value.digits
          : digits // ignore: cast_nullable_to_non_nullable
              as int,
      mode: null == mode
          ? _value.mode
          : mode // ignore: cast_nullable_to_non_nullable
              as BookingMode,
      rates: freezed == rates
          ? _value.rates
          : rates // ignore: cast_nullable_to_non_nullable
              as BookingRates?,
      entries: null == entries
          ? _value._entries
          : entries // ignore: cast_nullable_to_non_nullable
              as List<BookingEntry>,
      subDealer: freezed == subDealer
          ? _value.subDealer
          : subDealer // ignore: cast_nullable_to_non_nullable
              as ManagedUser?,
      isSubmitting: null == isSubmitting
          ? _value.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$BookingStateImpl extends _BookingState with DiagnosticableTreeMixin {
  const _$BookingStateImpl(
      {required this.game,
      this.digits = 1,
      this.mode = BookingMode.book,
      this.rates,
      final List<BookingEntry> entries = const <BookingEntry>[],
      this.subDealer,
      this.isSubmitting = false})
      : _entries = entries,
        super._();

  @override
  final Game game;
  @override
  @JsonKey()
  final int digits;
  @override
  @JsonKey()
  final BookingMode mode;
  @override
  final BookingRates? rates;
  final List<BookingEntry> _entries;
  @override
  @JsonKey()
  List<BookingEntry> get entries {
    if (_entries is EqualUnmodifiableListView) return _entries;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_entries);
  }

  /// Dealer only: booking on behalf of this Sub Dealer.
  @override
  final ManagedUser? subDealer;
  @override
  @JsonKey()
  final bool isSubmitting;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'BookingState(game: $game, digits: $digits, mode: $mode, rates: $rates, entries: $entries, subDealer: $subDealer, isSubmitting: $isSubmitting)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'BookingState'))
      ..add(DiagnosticsProperty('game', game))
      ..add(DiagnosticsProperty('digits', digits))
      ..add(DiagnosticsProperty('mode', mode))
      ..add(DiagnosticsProperty('rates', rates))
      ..add(DiagnosticsProperty('entries', entries))
      ..add(DiagnosticsProperty('subDealer', subDealer))
      ..add(DiagnosticsProperty('isSubmitting', isSubmitting));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BookingStateImpl &&
            (identical(other.game, game) || other.game == game) &&
            (identical(other.digits, digits) || other.digits == digits) &&
            (identical(other.mode, mode) || other.mode == mode) &&
            (identical(other.rates, rates) || other.rates == rates) &&
            const DeepCollectionEquality().equals(other._entries, _entries) &&
            (identical(other.subDealer, subDealer) ||
                other.subDealer == subDealer) &&
            (identical(other.isSubmitting, isSubmitting) ||
                other.isSubmitting == isSubmitting));
  }

  @override
  int get hashCode => Object.hash(runtimeType, game, digits, mode, rates,
      const DeepCollectionEquality().hash(_entries), subDealer, isSubmitting);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BookingStateImplCopyWith<_$BookingStateImpl> get copyWith =>
      __$$BookingStateImplCopyWithImpl<_$BookingStateImpl>(this, _$identity);
}

abstract class _BookingState extends BookingState {
  const factory _BookingState(
      {required final Game game,
      final int digits,
      final BookingMode mode,
      final BookingRates? rates,
      final List<BookingEntry> entries,
      final ManagedUser? subDealer,
      final bool isSubmitting}) = _$BookingStateImpl;
  const _BookingState._() : super._();

  @override
  Game get game;
  @override
  int get digits;
  @override
  BookingMode get mode;
  @override
  BookingRates? get rates;
  @override
  List<BookingEntry> get entries;
  @override

  /// Dealer only: booking on behalf of this Sub Dealer.
  ManagedUser? get subDealer;
  @override
  bool get isSubmitting;
  @override
  @JsonKey(ignore: true)
  _$$BookingStateImplCopyWith<_$BookingStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
