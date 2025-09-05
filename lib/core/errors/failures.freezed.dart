// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failures.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Failure {
  String get message => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message, int? statusCode) network,
    required TResult Function(String message, int? statusCode) server,
    required TResult Function(String message) authentication,
    required TResult Function(String message, Duration? retryAfter) rateLimited,
    required TResult Function(String message, String? rawJson) jsonParse,
    required TResult Function(String message, Map<String, String>? fieldErrors)
        validation,
    required TResult Function(String message) storage,
    required TResult Function(String message, Object? error) unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message, int? statusCode)? network,
    TResult? Function(String message, int? statusCode)? server,
    TResult? Function(String message)? authentication,
    TResult? Function(String message, Duration? retryAfter)? rateLimited,
    TResult? Function(String message, String? rawJson)? jsonParse,
    TResult? Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult? Function(String message)? storage,
    TResult? Function(String message, Object? error)? unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message, int? statusCode)? network,
    TResult Function(String message, int? statusCode)? server,
    TResult Function(String message)? authentication,
    TResult Function(String message, Duration? retryAfter)? rateLimited,
    TResult Function(String message, String? rawJson)? jsonParse,
    TResult Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult Function(String message)? storage,
    TResult Function(String message, Object? error)? unknown,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkFailure value) network,
    required TResult Function(ServerFailure value) server,
    required TResult Function(AuthenticationFailure value) authentication,
    required TResult Function(RateLimitedFailure value) rateLimited,
    required TResult Function(JsonParseFailure value) jsonParse,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(StorageFailure value) storage,
    required TResult Function(UnknownFailure value) unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(ServerFailure value)? server,
    TResult? Function(AuthenticationFailure value)? authentication,
    TResult? Function(RateLimitedFailure value)? rateLimited,
    TResult? Function(JsonParseFailure value)? jsonParse,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(StorageFailure value)? storage,
    TResult? Function(UnknownFailure value)? unknown,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkFailure value)? network,
    TResult Function(ServerFailure value)? server,
    TResult Function(AuthenticationFailure value)? authentication,
    TResult Function(RateLimitedFailure value)? rateLimited,
    TResult Function(JsonParseFailure value)? jsonParse,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(StorageFailure value)? storage,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $FailureCopyWith<Failure> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FailureCopyWith<$Res> {
  factory $FailureCopyWith(Failure value, $Res Function(Failure) then) =
      _$FailureCopyWithImpl<$Res, Failure>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class _$FailureCopyWithImpl<$Res, $Val extends Failure>
    implements $FailureCopyWith<$Res> {
  _$FailureCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_value.copyWith(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NetworkFailureImplCopyWith<$Res>
    implements $FailureCopyWith<$Res> {
  factory _$$NetworkFailureImplCopyWith(_$NetworkFailureImpl value,
          $Res Function(_$NetworkFailureImpl) then) =
      __$$NetworkFailureImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message, int? statusCode});
}

/// @nodoc
class __$$NetworkFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$NetworkFailureImpl>
    implements _$$NetworkFailureImplCopyWith<$Res> {
  __$$NetworkFailureImplCopyWithImpl(
      _$NetworkFailureImpl _value, $Res Function(_$NetworkFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? statusCode = freezed,
  }) {
    return _then(_$NetworkFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      statusCode: freezed == statusCode
          ? _value.statusCode
          : statusCode // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class _$NetworkFailureImpl implements NetworkFailure {
  const _$NetworkFailureImpl({required this.message, this.statusCode});

  @override
  final String message;
  @override
  final int? statusCode;

  @override
  String toString() {
    return 'Failure.network(message: $message, statusCode: $statusCode)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NetworkFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.statusCode, statusCode) ||
                other.statusCode == statusCode));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, statusCode);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NetworkFailureImplCopyWith<_$NetworkFailureImpl> get copyWith =>
      __$$NetworkFailureImplCopyWithImpl<_$NetworkFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message, int? statusCode) network,
    required TResult Function(String message, int? statusCode) server,
    required TResult Function(String message) authentication,
    required TResult Function(String message, Duration? retryAfter) rateLimited,
    required TResult Function(String message, String? rawJson) jsonParse,
    required TResult Function(String message, Map<String, String>? fieldErrors)
        validation,
    required TResult Function(String message) storage,
    required TResult Function(String message, Object? error) unknown,
  }) {
    return network(message, statusCode);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message, int? statusCode)? network,
    TResult? Function(String message, int? statusCode)? server,
    TResult? Function(String message)? authentication,
    TResult? Function(String message, Duration? retryAfter)? rateLimited,
    TResult? Function(String message, String? rawJson)? jsonParse,
    TResult? Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult? Function(String message)? storage,
    TResult? Function(String message, Object? error)? unknown,
  }) {
    return network?.call(message, statusCode);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message, int? statusCode)? network,
    TResult Function(String message, int? statusCode)? server,
    TResult Function(String message)? authentication,
    TResult Function(String message, Duration? retryAfter)? rateLimited,
    TResult Function(String message, String? rawJson)? jsonParse,
    TResult Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult Function(String message)? storage,
    TResult Function(String message, Object? error)? unknown,
    required TResult orElse(),
  }) {
    if (network != null) {
      return network(message, statusCode);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkFailure value) network,
    required TResult Function(ServerFailure value) server,
    required TResult Function(AuthenticationFailure value) authentication,
    required TResult Function(RateLimitedFailure value) rateLimited,
    required TResult Function(JsonParseFailure value) jsonParse,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(StorageFailure value) storage,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return network(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(ServerFailure value)? server,
    TResult? Function(AuthenticationFailure value)? authentication,
    TResult? Function(RateLimitedFailure value)? rateLimited,
    TResult? Function(JsonParseFailure value)? jsonParse,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(StorageFailure value)? storage,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return network?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkFailure value)? network,
    TResult Function(ServerFailure value)? server,
    TResult Function(AuthenticationFailure value)? authentication,
    TResult Function(RateLimitedFailure value)? rateLimited,
    TResult Function(JsonParseFailure value)? jsonParse,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(StorageFailure value)? storage,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (network != null) {
      return network(this);
    }
    return orElse();
  }
}

abstract class NetworkFailure implements Failure {
  const factory NetworkFailure(
      {required final String message,
      final int? statusCode}) = _$NetworkFailureImpl;

  @override
  String get message;
  int? get statusCode;
  @override
  @JsonKey(ignore: true)
  _$$NetworkFailureImplCopyWith<_$NetworkFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ServerFailureImplCopyWith<$Res>
    implements $FailureCopyWith<$Res> {
  factory _$$ServerFailureImplCopyWith(
          _$ServerFailureImpl value, $Res Function(_$ServerFailureImpl) then) =
      __$$ServerFailureImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message, int? statusCode});
}

/// @nodoc
class __$$ServerFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$ServerFailureImpl>
    implements _$$ServerFailureImplCopyWith<$Res> {
  __$$ServerFailureImplCopyWithImpl(
      _$ServerFailureImpl _value, $Res Function(_$ServerFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? statusCode = freezed,
  }) {
    return _then(_$ServerFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      statusCode: freezed == statusCode
          ? _value.statusCode
          : statusCode // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class _$ServerFailureImpl implements ServerFailure {
  const _$ServerFailureImpl({required this.message, this.statusCode});

  @override
  final String message;
  @override
  final int? statusCode;

  @override
  String toString() {
    return 'Failure.server(message: $message, statusCode: $statusCode)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ServerFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.statusCode, statusCode) ||
                other.statusCode == statusCode));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, statusCode);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ServerFailureImplCopyWith<_$ServerFailureImpl> get copyWith =>
      __$$ServerFailureImplCopyWithImpl<_$ServerFailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message, int? statusCode) network,
    required TResult Function(String message, int? statusCode) server,
    required TResult Function(String message) authentication,
    required TResult Function(String message, Duration? retryAfter) rateLimited,
    required TResult Function(String message, String? rawJson) jsonParse,
    required TResult Function(String message, Map<String, String>? fieldErrors)
        validation,
    required TResult Function(String message) storage,
    required TResult Function(String message, Object? error) unknown,
  }) {
    return server(message, statusCode);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message, int? statusCode)? network,
    TResult? Function(String message, int? statusCode)? server,
    TResult? Function(String message)? authentication,
    TResult? Function(String message, Duration? retryAfter)? rateLimited,
    TResult? Function(String message, String? rawJson)? jsonParse,
    TResult? Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult? Function(String message)? storage,
    TResult? Function(String message, Object? error)? unknown,
  }) {
    return server?.call(message, statusCode);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message, int? statusCode)? network,
    TResult Function(String message, int? statusCode)? server,
    TResult Function(String message)? authentication,
    TResult Function(String message, Duration? retryAfter)? rateLimited,
    TResult Function(String message, String? rawJson)? jsonParse,
    TResult Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult Function(String message)? storage,
    TResult Function(String message, Object? error)? unknown,
    required TResult orElse(),
  }) {
    if (server != null) {
      return server(message, statusCode);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkFailure value) network,
    required TResult Function(ServerFailure value) server,
    required TResult Function(AuthenticationFailure value) authentication,
    required TResult Function(RateLimitedFailure value) rateLimited,
    required TResult Function(JsonParseFailure value) jsonParse,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(StorageFailure value) storage,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return server(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(ServerFailure value)? server,
    TResult? Function(AuthenticationFailure value)? authentication,
    TResult? Function(RateLimitedFailure value)? rateLimited,
    TResult? Function(JsonParseFailure value)? jsonParse,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(StorageFailure value)? storage,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return server?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkFailure value)? network,
    TResult Function(ServerFailure value)? server,
    TResult Function(AuthenticationFailure value)? authentication,
    TResult Function(RateLimitedFailure value)? rateLimited,
    TResult Function(JsonParseFailure value)? jsonParse,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(StorageFailure value)? storage,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (server != null) {
      return server(this);
    }
    return orElse();
  }
}

abstract class ServerFailure implements Failure {
  const factory ServerFailure(
      {required final String message,
      final int? statusCode}) = _$ServerFailureImpl;

  @override
  String get message;
  int? get statusCode;
  @override
  @JsonKey(ignore: true)
  _$$ServerFailureImplCopyWith<_$ServerFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$AuthenticationFailureImplCopyWith<$Res>
    implements $FailureCopyWith<$Res> {
  factory _$$AuthenticationFailureImplCopyWith(
          _$AuthenticationFailureImpl value,
          $Res Function(_$AuthenticationFailureImpl) then) =
      __$$AuthenticationFailureImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$AuthenticationFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$AuthenticationFailureImpl>
    implements _$$AuthenticationFailureImplCopyWith<$Res> {
  __$$AuthenticationFailureImplCopyWithImpl(_$AuthenticationFailureImpl _value,
      $Res Function(_$AuthenticationFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$AuthenticationFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$AuthenticationFailureImpl implements AuthenticationFailure {
  const _$AuthenticationFailureImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'Failure.authentication(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthenticationFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthenticationFailureImplCopyWith<_$AuthenticationFailureImpl>
      get copyWith => __$$AuthenticationFailureImplCopyWithImpl<
          _$AuthenticationFailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message, int? statusCode) network,
    required TResult Function(String message, int? statusCode) server,
    required TResult Function(String message) authentication,
    required TResult Function(String message, Duration? retryAfter) rateLimited,
    required TResult Function(String message, String? rawJson) jsonParse,
    required TResult Function(String message, Map<String, String>? fieldErrors)
        validation,
    required TResult Function(String message) storage,
    required TResult Function(String message, Object? error) unknown,
  }) {
    return authentication(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message, int? statusCode)? network,
    TResult? Function(String message, int? statusCode)? server,
    TResult? Function(String message)? authentication,
    TResult? Function(String message, Duration? retryAfter)? rateLimited,
    TResult? Function(String message, String? rawJson)? jsonParse,
    TResult? Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult? Function(String message)? storage,
    TResult? Function(String message, Object? error)? unknown,
  }) {
    return authentication?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message, int? statusCode)? network,
    TResult Function(String message, int? statusCode)? server,
    TResult Function(String message)? authentication,
    TResult Function(String message, Duration? retryAfter)? rateLimited,
    TResult Function(String message, String? rawJson)? jsonParse,
    TResult Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult Function(String message)? storage,
    TResult Function(String message, Object? error)? unknown,
    required TResult orElse(),
  }) {
    if (authentication != null) {
      return authentication(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkFailure value) network,
    required TResult Function(ServerFailure value) server,
    required TResult Function(AuthenticationFailure value) authentication,
    required TResult Function(RateLimitedFailure value) rateLimited,
    required TResult Function(JsonParseFailure value) jsonParse,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(StorageFailure value) storage,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return authentication(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(ServerFailure value)? server,
    TResult? Function(AuthenticationFailure value)? authentication,
    TResult? Function(RateLimitedFailure value)? rateLimited,
    TResult? Function(JsonParseFailure value)? jsonParse,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(StorageFailure value)? storage,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return authentication?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkFailure value)? network,
    TResult Function(ServerFailure value)? server,
    TResult Function(AuthenticationFailure value)? authentication,
    TResult Function(RateLimitedFailure value)? rateLimited,
    TResult Function(JsonParseFailure value)? jsonParse,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(StorageFailure value)? storage,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (authentication != null) {
      return authentication(this);
    }
    return orElse();
  }
}

abstract class AuthenticationFailure implements Failure {
  const factory AuthenticationFailure({required final String message}) =
      _$AuthenticationFailureImpl;

  @override
  String get message;
  @override
  @JsonKey(ignore: true)
  _$$AuthenticationFailureImplCopyWith<_$AuthenticationFailureImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$RateLimitedFailureImplCopyWith<$Res>
    implements $FailureCopyWith<$Res> {
  factory _$$RateLimitedFailureImplCopyWith(_$RateLimitedFailureImpl value,
          $Res Function(_$RateLimitedFailureImpl) then) =
      __$$RateLimitedFailureImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message, Duration? retryAfter});
}

/// @nodoc
class __$$RateLimitedFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$RateLimitedFailureImpl>
    implements _$$RateLimitedFailureImplCopyWith<$Res> {
  __$$RateLimitedFailureImplCopyWithImpl(_$RateLimitedFailureImpl _value,
      $Res Function(_$RateLimitedFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? retryAfter = freezed,
  }) {
    return _then(_$RateLimitedFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      retryAfter: freezed == retryAfter
          ? _value.retryAfter
          : retryAfter // ignore: cast_nullable_to_non_nullable
              as Duration?,
    ));
  }
}

/// @nodoc

class _$RateLimitedFailureImpl implements RateLimitedFailure {
  const _$RateLimitedFailureImpl({required this.message, this.retryAfter});

  @override
  final String message;
  @override
  final Duration? retryAfter;

  @override
  String toString() {
    return 'Failure.rateLimited(message: $message, retryAfter: $retryAfter)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RateLimitedFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.retryAfter, retryAfter) ||
                other.retryAfter == retryAfter));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, retryAfter);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RateLimitedFailureImplCopyWith<_$RateLimitedFailureImpl> get copyWith =>
      __$$RateLimitedFailureImplCopyWithImpl<_$RateLimitedFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message, int? statusCode) network,
    required TResult Function(String message, int? statusCode) server,
    required TResult Function(String message) authentication,
    required TResult Function(String message, Duration? retryAfter) rateLimited,
    required TResult Function(String message, String? rawJson) jsonParse,
    required TResult Function(String message, Map<String, String>? fieldErrors)
        validation,
    required TResult Function(String message) storage,
    required TResult Function(String message, Object? error) unknown,
  }) {
    return rateLimited(message, retryAfter);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message, int? statusCode)? network,
    TResult? Function(String message, int? statusCode)? server,
    TResult? Function(String message)? authentication,
    TResult? Function(String message, Duration? retryAfter)? rateLimited,
    TResult? Function(String message, String? rawJson)? jsonParse,
    TResult? Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult? Function(String message)? storage,
    TResult? Function(String message, Object? error)? unknown,
  }) {
    return rateLimited?.call(message, retryAfter);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message, int? statusCode)? network,
    TResult Function(String message, int? statusCode)? server,
    TResult Function(String message)? authentication,
    TResult Function(String message, Duration? retryAfter)? rateLimited,
    TResult Function(String message, String? rawJson)? jsonParse,
    TResult Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult Function(String message)? storage,
    TResult Function(String message, Object? error)? unknown,
    required TResult orElse(),
  }) {
    if (rateLimited != null) {
      return rateLimited(message, retryAfter);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkFailure value) network,
    required TResult Function(ServerFailure value) server,
    required TResult Function(AuthenticationFailure value) authentication,
    required TResult Function(RateLimitedFailure value) rateLimited,
    required TResult Function(JsonParseFailure value) jsonParse,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(StorageFailure value) storage,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return rateLimited(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(ServerFailure value)? server,
    TResult? Function(AuthenticationFailure value)? authentication,
    TResult? Function(RateLimitedFailure value)? rateLimited,
    TResult? Function(JsonParseFailure value)? jsonParse,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(StorageFailure value)? storage,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return rateLimited?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkFailure value)? network,
    TResult Function(ServerFailure value)? server,
    TResult Function(AuthenticationFailure value)? authentication,
    TResult Function(RateLimitedFailure value)? rateLimited,
    TResult Function(JsonParseFailure value)? jsonParse,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(StorageFailure value)? storage,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (rateLimited != null) {
      return rateLimited(this);
    }
    return orElse();
  }
}

abstract class RateLimitedFailure implements Failure {
  const factory RateLimitedFailure(
      {required final String message,
      final Duration? retryAfter}) = _$RateLimitedFailureImpl;

  @override
  String get message;
  Duration? get retryAfter;
  @override
  @JsonKey(ignore: true)
  _$$RateLimitedFailureImplCopyWith<_$RateLimitedFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$JsonParseFailureImplCopyWith<$Res>
    implements $FailureCopyWith<$Res> {
  factory _$$JsonParseFailureImplCopyWith(_$JsonParseFailureImpl value,
          $Res Function(_$JsonParseFailureImpl) then) =
      __$$JsonParseFailureImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message, String? rawJson});
}

/// @nodoc
class __$$JsonParseFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$JsonParseFailureImpl>
    implements _$$JsonParseFailureImplCopyWith<$Res> {
  __$$JsonParseFailureImplCopyWithImpl(_$JsonParseFailureImpl _value,
      $Res Function(_$JsonParseFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? rawJson = freezed,
  }) {
    return _then(_$JsonParseFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      rawJson: freezed == rawJson
          ? _value.rawJson
          : rawJson // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$JsonParseFailureImpl implements JsonParseFailure {
  const _$JsonParseFailureImpl({required this.message, this.rawJson});

  @override
  final String message;
  @override
  final String? rawJson;

  @override
  String toString() {
    return 'Failure.jsonParse(message: $message, rawJson: $rawJson)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$JsonParseFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.rawJson, rawJson) || other.rawJson == rawJson));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, rawJson);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$JsonParseFailureImplCopyWith<_$JsonParseFailureImpl> get copyWith =>
      __$$JsonParseFailureImplCopyWithImpl<_$JsonParseFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message, int? statusCode) network,
    required TResult Function(String message, int? statusCode) server,
    required TResult Function(String message) authentication,
    required TResult Function(String message, Duration? retryAfter) rateLimited,
    required TResult Function(String message, String? rawJson) jsonParse,
    required TResult Function(String message, Map<String, String>? fieldErrors)
        validation,
    required TResult Function(String message) storage,
    required TResult Function(String message, Object? error) unknown,
  }) {
    return jsonParse(message, rawJson);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message, int? statusCode)? network,
    TResult? Function(String message, int? statusCode)? server,
    TResult? Function(String message)? authentication,
    TResult? Function(String message, Duration? retryAfter)? rateLimited,
    TResult? Function(String message, String? rawJson)? jsonParse,
    TResult? Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult? Function(String message)? storage,
    TResult? Function(String message, Object? error)? unknown,
  }) {
    return jsonParse?.call(message, rawJson);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message, int? statusCode)? network,
    TResult Function(String message, int? statusCode)? server,
    TResult Function(String message)? authentication,
    TResult Function(String message, Duration? retryAfter)? rateLimited,
    TResult Function(String message, String? rawJson)? jsonParse,
    TResult Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult Function(String message)? storage,
    TResult Function(String message, Object? error)? unknown,
    required TResult orElse(),
  }) {
    if (jsonParse != null) {
      return jsonParse(message, rawJson);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkFailure value) network,
    required TResult Function(ServerFailure value) server,
    required TResult Function(AuthenticationFailure value) authentication,
    required TResult Function(RateLimitedFailure value) rateLimited,
    required TResult Function(JsonParseFailure value) jsonParse,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(StorageFailure value) storage,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return jsonParse(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(ServerFailure value)? server,
    TResult? Function(AuthenticationFailure value)? authentication,
    TResult? Function(RateLimitedFailure value)? rateLimited,
    TResult? Function(JsonParseFailure value)? jsonParse,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(StorageFailure value)? storage,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return jsonParse?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkFailure value)? network,
    TResult Function(ServerFailure value)? server,
    TResult Function(AuthenticationFailure value)? authentication,
    TResult Function(RateLimitedFailure value)? rateLimited,
    TResult Function(JsonParseFailure value)? jsonParse,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(StorageFailure value)? storage,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (jsonParse != null) {
      return jsonParse(this);
    }
    return orElse();
  }
}

abstract class JsonParseFailure implements Failure {
  const factory JsonParseFailure(
      {required final String message,
      final String? rawJson}) = _$JsonParseFailureImpl;

  @override
  String get message;
  String? get rawJson;
  @override
  @JsonKey(ignore: true)
  _$$JsonParseFailureImplCopyWith<_$JsonParseFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ValidationFailureImplCopyWith<$Res>
    implements $FailureCopyWith<$Res> {
  factory _$$ValidationFailureImplCopyWith(_$ValidationFailureImpl value,
          $Res Function(_$ValidationFailureImpl) then) =
      __$$ValidationFailureImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message, Map<String, String>? fieldErrors});
}

/// @nodoc
class __$$ValidationFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$ValidationFailureImpl>
    implements _$$ValidationFailureImplCopyWith<$Res> {
  __$$ValidationFailureImplCopyWithImpl(_$ValidationFailureImpl _value,
      $Res Function(_$ValidationFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? fieldErrors = freezed,
  }) {
    return _then(_$ValidationFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      fieldErrors: freezed == fieldErrors
          ? _value._fieldErrors
          : fieldErrors // ignore: cast_nullable_to_non_nullable
              as Map<String, String>?,
    ));
  }
}

/// @nodoc

class _$ValidationFailureImpl implements ValidationFailure {
  const _$ValidationFailureImpl(
      {required this.message, final Map<String, String>? fieldErrors})
      : _fieldErrors = fieldErrors;

  @override
  final String message;
  final Map<String, String>? _fieldErrors;
  @override
  Map<String, String>? get fieldErrors {
    final value = _fieldErrors;
    if (value == null) return null;
    if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'Failure.validation(message: $message, fieldErrors: $fieldErrors)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ValidationFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality()
                .equals(other._fieldErrors, _fieldErrors));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, message, const DeepCollectionEquality().hash(_fieldErrors));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ValidationFailureImplCopyWith<_$ValidationFailureImpl> get copyWith =>
      __$$ValidationFailureImplCopyWithImpl<_$ValidationFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message, int? statusCode) network,
    required TResult Function(String message, int? statusCode) server,
    required TResult Function(String message) authentication,
    required TResult Function(String message, Duration? retryAfter) rateLimited,
    required TResult Function(String message, String? rawJson) jsonParse,
    required TResult Function(String message, Map<String, String>? fieldErrors)
        validation,
    required TResult Function(String message) storage,
    required TResult Function(String message, Object? error) unknown,
  }) {
    return validation(message, fieldErrors);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message, int? statusCode)? network,
    TResult? Function(String message, int? statusCode)? server,
    TResult? Function(String message)? authentication,
    TResult? Function(String message, Duration? retryAfter)? rateLimited,
    TResult? Function(String message, String? rawJson)? jsonParse,
    TResult? Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult? Function(String message)? storage,
    TResult? Function(String message, Object? error)? unknown,
  }) {
    return validation?.call(message, fieldErrors);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message, int? statusCode)? network,
    TResult Function(String message, int? statusCode)? server,
    TResult Function(String message)? authentication,
    TResult Function(String message, Duration? retryAfter)? rateLimited,
    TResult Function(String message, String? rawJson)? jsonParse,
    TResult Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult Function(String message)? storage,
    TResult Function(String message, Object? error)? unknown,
    required TResult orElse(),
  }) {
    if (validation != null) {
      return validation(message, fieldErrors);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkFailure value) network,
    required TResult Function(ServerFailure value) server,
    required TResult Function(AuthenticationFailure value) authentication,
    required TResult Function(RateLimitedFailure value) rateLimited,
    required TResult Function(JsonParseFailure value) jsonParse,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(StorageFailure value) storage,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return validation(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(ServerFailure value)? server,
    TResult? Function(AuthenticationFailure value)? authentication,
    TResult? Function(RateLimitedFailure value)? rateLimited,
    TResult? Function(JsonParseFailure value)? jsonParse,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(StorageFailure value)? storage,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return validation?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkFailure value)? network,
    TResult Function(ServerFailure value)? server,
    TResult Function(AuthenticationFailure value)? authentication,
    TResult Function(RateLimitedFailure value)? rateLimited,
    TResult Function(JsonParseFailure value)? jsonParse,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(StorageFailure value)? storage,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (validation != null) {
      return validation(this);
    }
    return orElse();
  }
}

abstract class ValidationFailure implements Failure {
  const factory ValidationFailure(
      {required final String message,
      final Map<String, String>? fieldErrors}) = _$ValidationFailureImpl;

  @override
  String get message;
  Map<String, String>? get fieldErrors;
  @override
  @JsonKey(ignore: true)
  _$$ValidationFailureImplCopyWith<_$ValidationFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$StorageFailureImplCopyWith<$Res>
    implements $FailureCopyWith<$Res> {
  factory _$$StorageFailureImplCopyWith(_$StorageFailureImpl value,
          $Res Function(_$StorageFailureImpl) then) =
      __$$StorageFailureImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$StorageFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$StorageFailureImpl>
    implements _$$StorageFailureImplCopyWith<$Res> {
  __$$StorageFailureImplCopyWithImpl(
      _$StorageFailureImpl _value, $Res Function(_$StorageFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$StorageFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$StorageFailureImpl implements StorageFailure {
  const _$StorageFailureImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'Failure.storage(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StorageFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$StorageFailureImplCopyWith<_$StorageFailureImpl> get copyWith =>
      __$$StorageFailureImplCopyWithImpl<_$StorageFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message, int? statusCode) network,
    required TResult Function(String message, int? statusCode) server,
    required TResult Function(String message) authentication,
    required TResult Function(String message, Duration? retryAfter) rateLimited,
    required TResult Function(String message, String? rawJson) jsonParse,
    required TResult Function(String message, Map<String, String>? fieldErrors)
        validation,
    required TResult Function(String message) storage,
    required TResult Function(String message, Object? error) unknown,
  }) {
    return storage(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message, int? statusCode)? network,
    TResult? Function(String message, int? statusCode)? server,
    TResult? Function(String message)? authentication,
    TResult? Function(String message, Duration? retryAfter)? rateLimited,
    TResult? Function(String message, String? rawJson)? jsonParse,
    TResult? Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult? Function(String message)? storage,
    TResult? Function(String message, Object? error)? unknown,
  }) {
    return storage?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message, int? statusCode)? network,
    TResult Function(String message, int? statusCode)? server,
    TResult Function(String message)? authentication,
    TResult Function(String message, Duration? retryAfter)? rateLimited,
    TResult Function(String message, String? rawJson)? jsonParse,
    TResult Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult Function(String message)? storage,
    TResult Function(String message, Object? error)? unknown,
    required TResult orElse(),
  }) {
    if (storage != null) {
      return storage(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkFailure value) network,
    required TResult Function(ServerFailure value) server,
    required TResult Function(AuthenticationFailure value) authentication,
    required TResult Function(RateLimitedFailure value) rateLimited,
    required TResult Function(JsonParseFailure value) jsonParse,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(StorageFailure value) storage,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return storage(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(ServerFailure value)? server,
    TResult? Function(AuthenticationFailure value)? authentication,
    TResult? Function(RateLimitedFailure value)? rateLimited,
    TResult? Function(JsonParseFailure value)? jsonParse,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(StorageFailure value)? storage,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return storage?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkFailure value)? network,
    TResult Function(ServerFailure value)? server,
    TResult Function(AuthenticationFailure value)? authentication,
    TResult Function(RateLimitedFailure value)? rateLimited,
    TResult Function(JsonParseFailure value)? jsonParse,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(StorageFailure value)? storage,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (storage != null) {
      return storage(this);
    }
    return orElse();
  }
}

abstract class StorageFailure implements Failure {
  const factory StorageFailure({required final String message}) =
      _$StorageFailureImpl;

  @override
  String get message;
  @override
  @JsonKey(ignore: true)
  _$$StorageFailureImplCopyWith<_$StorageFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$UnknownFailureImplCopyWith<$Res>
    implements $FailureCopyWith<$Res> {
  factory _$$UnknownFailureImplCopyWith(_$UnknownFailureImpl value,
          $Res Function(_$UnknownFailureImpl) then) =
      __$$UnknownFailureImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message, Object? error});
}

/// @nodoc
class __$$UnknownFailureImplCopyWithImpl<$Res>
    extends _$FailureCopyWithImpl<$Res, _$UnknownFailureImpl>
    implements _$$UnknownFailureImplCopyWith<$Res> {
  __$$UnknownFailureImplCopyWithImpl(
      _$UnknownFailureImpl _value, $Res Function(_$UnknownFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? error = freezed,
  }) {
    return _then(_$UnknownFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      error: freezed == error ? _value.error : error,
    ));
  }
}

/// @nodoc

class _$UnknownFailureImpl implements UnknownFailure {
  const _$UnknownFailureImpl({required this.message, this.error});

  @override
  final String message;
  @override
  final Object? error;

  @override
  String toString() {
    return 'Failure.unknown(message: $message, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UnknownFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other.error, error));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, message, const DeepCollectionEquality().hash(error));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UnknownFailureImplCopyWith<_$UnknownFailureImpl> get copyWith =>
      __$$UnknownFailureImplCopyWithImpl<_$UnknownFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message, int? statusCode) network,
    required TResult Function(String message, int? statusCode) server,
    required TResult Function(String message) authentication,
    required TResult Function(String message, Duration? retryAfter) rateLimited,
    required TResult Function(String message, String? rawJson) jsonParse,
    required TResult Function(String message, Map<String, String>? fieldErrors)
        validation,
    required TResult Function(String message) storage,
    required TResult Function(String message, Object? error) unknown,
  }) {
    return unknown(message, error);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message, int? statusCode)? network,
    TResult? Function(String message, int? statusCode)? server,
    TResult? Function(String message)? authentication,
    TResult? Function(String message, Duration? retryAfter)? rateLimited,
    TResult? Function(String message, String? rawJson)? jsonParse,
    TResult? Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult? Function(String message)? storage,
    TResult? Function(String message, Object? error)? unknown,
  }) {
    return unknown?.call(message, error);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message, int? statusCode)? network,
    TResult Function(String message, int? statusCode)? server,
    TResult Function(String message)? authentication,
    TResult Function(String message, Duration? retryAfter)? rateLimited,
    TResult Function(String message, String? rawJson)? jsonParse,
    TResult Function(String message, Map<String, String>? fieldErrors)?
        validation,
    TResult Function(String message)? storage,
    TResult Function(String message, Object? error)? unknown,
    required TResult orElse(),
  }) {
    if (unknown != null) {
      return unknown(message, error);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkFailure value) network,
    required TResult Function(ServerFailure value) server,
    required TResult Function(AuthenticationFailure value) authentication,
    required TResult Function(RateLimitedFailure value) rateLimited,
    required TResult Function(JsonParseFailure value) jsonParse,
    required TResult Function(ValidationFailure value) validation,
    required TResult Function(StorageFailure value) storage,
    required TResult Function(UnknownFailure value) unknown,
  }) {
    return unknown(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkFailure value)? network,
    TResult? Function(ServerFailure value)? server,
    TResult? Function(AuthenticationFailure value)? authentication,
    TResult? Function(RateLimitedFailure value)? rateLimited,
    TResult? Function(JsonParseFailure value)? jsonParse,
    TResult? Function(ValidationFailure value)? validation,
    TResult? Function(StorageFailure value)? storage,
    TResult? Function(UnknownFailure value)? unknown,
  }) {
    return unknown?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkFailure value)? network,
    TResult Function(ServerFailure value)? server,
    TResult Function(AuthenticationFailure value)? authentication,
    TResult Function(RateLimitedFailure value)? rateLimited,
    TResult Function(JsonParseFailure value)? jsonParse,
    TResult Function(ValidationFailure value)? validation,
    TResult Function(StorageFailure value)? storage,
    TResult Function(UnknownFailure value)? unknown,
    required TResult orElse(),
  }) {
    if (unknown != null) {
      return unknown(this);
    }
    return orElse();
  }
}

abstract class UnknownFailure implements Failure {
  const factory UnknownFailure(
      {required final String message,
      final Object? error}) = _$UnknownFailureImpl;

  @override
  String get message;
  Object? get error;
  @override
  @JsonKey(ignore: true)
  _$$UnknownFailureImplCopyWith<_$UnknownFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
