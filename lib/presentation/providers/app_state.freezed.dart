// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AppState {
  bool get isOffline => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get showDebugOverlay => throw _privateConstructorUsedError;
  String? get currentUserId => throw _privateConstructorUsedError;
  String? get userName => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $AppStateCopyWith<AppState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AppStateCopyWith<$Res> {
  factory $AppStateCopyWith(AppState value, $Res Function(AppState) then) =
      _$AppStateCopyWithImpl<$Res, AppState>;
  @useResult
  $Res call(
      {bool isOffline,
      bool isLoading,
      bool showDebugOverlay,
      String? currentUserId,
      String? userName});
}

/// @nodoc
class _$AppStateCopyWithImpl<$Res, $Val extends AppState>
    implements $AppStateCopyWith<$Res> {
  _$AppStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isOffline = null,
    Object? isLoading = null,
    Object? showDebugOverlay = null,
    Object? currentUserId = freezed,
    Object? userName = freezed,
  }) {
    return _then(_value.copyWith(
      isOffline: null == isOffline
          ? _value.isOffline
          : isOffline // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      showDebugOverlay: null == showDebugOverlay
          ? _value.showDebugOverlay
          : showDebugOverlay // ignore: cast_nullable_to_non_nullable
              as bool,
      currentUserId: freezed == currentUserId
          ? _value.currentUserId
          : currentUserId // ignore: cast_nullable_to_non_nullable
              as String?,
      userName: freezed == userName
          ? _value.userName
          : userName // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AppStateImplCopyWith<$Res>
    implements $AppStateCopyWith<$Res> {
  factory _$$AppStateImplCopyWith(
          _$AppStateImpl value, $Res Function(_$AppStateImpl) then) =
      __$$AppStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isOffline,
      bool isLoading,
      bool showDebugOverlay,
      String? currentUserId,
      String? userName});
}

/// @nodoc
class __$$AppStateImplCopyWithImpl<$Res>
    extends _$AppStateCopyWithImpl<$Res, _$AppStateImpl>
    implements _$$AppStateImplCopyWith<$Res> {
  __$$AppStateImplCopyWithImpl(
      _$AppStateImpl _value, $Res Function(_$AppStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isOffline = null,
    Object? isLoading = null,
    Object? showDebugOverlay = null,
    Object? currentUserId = freezed,
    Object? userName = freezed,
  }) {
    return _then(_$AppStateImpl(
      isOffline: null == isOffline
          ? _value.isOffline
          : isOffline // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      showDebugOverlay: null == showDebugOverlay
          ? _value.showDebugOverlay
          : showDebugOverlay // ignore: cast_nullable_to_non_nullable
              as bool,
      currentUserId: freezed == currentUserId
          ? _value.currentUserId
          : currentUserId // ignore: cast_nullable_to_non_nullable
              as String?,
      userName: freezed == userName
          ? _value.userName
          : userName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$AppStateImpl implements _AppState {
  const _$AppStateImpl(
      {this.isOffline = false,
      this.isLoading = false,
      this.showDebugOverlay = false,
      this.currentUserId,
      this.userName});

  @override
  @JsonKey()
  final bool isOffline;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool showDebugOverlay;
  @override
  final String? currentUserId;
  @override
  final String? userName;

  @override
  String toString() {
    return 'AppState(isOffline: $isOffline, isLoading: $isLoading, showDebugOverlay: $showDebugOverlay, currentUserId: $currentUserId, userName: $userName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AppStateImpl &&
            (identical(other.isOffline, isOffline) ||
                other.isOffline == isOffline) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.showDebugOverlay, showDebugOverlay) ||
                other.showDebugOverlay == showDebugOverlay) &&
            (identical(other.currentUserId, currentUserId) ||
                other.currentUserId == currentUserId) &&
            (identical(other.userName, userName) ||
                other.userName == userName));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isOffline, isLoading,
      showDebugOverlay, currentUserId, userName);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AppStateImplCopyWith<_$AppStateImpl> get copyWith =>
      __$$AppStateImplCopyWithImpl<_$AppStateImpl>(this, _$identity);
}

abstract class _AppState implements AppState {
  const factory _AppState(
      {final bool isOffline,
      final bool isLoading,
      final bool showDebugOverlay,
      final String? currentUserId,
      final String? userName}) = _$AppStateImpl;

  @override
  bool get isOffline;
  @override
  bool get isLoading;
  @override
  bool get showDebugOverlay;
  @override
  String? get currentUserId;
  @override
  String? get userName;
  @override
  @JsonKey(ignore: true)
  _$$AppStateImplCopyWith<_$AppStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ChatState {
  List<ChatMessage> get messages => throw _privateConstructorUsedError;
  bool get isStreaming => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  String? get currentItinerary => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ChatStateCopyWith<ChatState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatStateCopyWith<$Res> {
  factory $ChatStateCopyWith(ChatState value, $Res Function(ChatState) then) =
      _$ChatStateCopyWithImpl<$Res, ChatState>;
  @useResult
  $Res call(
      {List<ChatMessage> messages,
      bool isStreaming,
      bool isLoading,
      String? currentItinerary,
      String? error});
}

/// @nodoc
class _$ChatStateCopyWithImpl<$Res, $Val extends ChatState>
    implements $ChatStateCopyWith<$Res> {
  _$ChatStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? messages = null,
    Object? isStreaming = null,
    Object? isLoading = null,
    Object? currentItinerary = freezed,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      messages: null == messages
          ? _value.messages
          : messages // ignore: cast_nullable_to_non_nullable
              as List<ChatMessage>,
      isStreaming: null == isStreaming
          ? _value.isStreaming
          : isStreaming // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      currentItinerary: freezed == currentItinerary
          ? _value.currentItinerary
          : currentItinerary // ignore: cast_nullable_to_non_nullable
              as String?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChatStateImplCopyWith<$Res>
    implements $ChatStateCopyWith<$Res> {
  factory _$$ChatStateImplCopyWith(
          _$ChatStateImpl value, $Res Function(_$ChatStateImpl) then) =
      __$$ChatStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<ChatMessage> messages,
      bool isStreaming,
      bool isLoading,
      String? currentItinerary,
      String? error});
}

/// @nodoc
class __$$ChatStateImplCopyWithImpl<$Res>
    extends _$ChatStateCopyWithImpl<$Res, _$ChatStateImpl>
    implements _$$ChatStateImplCopyWith<$Res> {
  __$$ChatStateImplCopyWithImpl(
      _$ChatStateImpl _value, $Res Function(_$ChatStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? messages = null,
    Object? isStreaming = null,
    Object? isLoading = null,
    Object? currentItinerary = freezed,
    Object? error = freezed,
  }) {
    return _then(_$ChatStateImpl(
      messages: null == messages
          ? _value._messages
          : messages // ignore: cast_nullable_to_non_nullable
              as List<ChatMessage>,
      isStreaming: null == isStreaming
          ? _value.isStreaming
          : isStreaming // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      currentItinerary: freezed == currentItinerary
          ? _value.currentItinerary
          : currentItinerary // ignore: cast_nullable_to_non_nullable
              as String?,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ChatStateImpl implements _ChatState {
  const _$ChatStateImpl(
      {final List<ChatMessage> messages = const [],
      this.isStreaming = false,
      this.isLoading = false,
      this.currentItinerary,
      this.error})
      : _messages = messages;

  final List<ChatMessage> _messages;
  @override
  @JsonKey()
  List<ChatMessage> get messages {
    if (_messages is EqualUnmodifiableListView) return _messages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_messages);
  }

  @override
  @JsonKey()
  final bool isStreaming;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  final String? currentItinerary;
  @override
  final String? error;

  @override
  String toString() {
    return 'ChatState(messages: $messages, isStreaming: $isStreaming, isLoading: $isLoading, currentItinerary: $currentItinerary, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatStateImpl &&
            const DeepCollectionEquality().equals(other._messages, _messages) &&
            (identical(other.isStreaming, isStreaming) ||
                other.isStreaming == isStreaming) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.currentItinerary, currentItinerary) ||
                other.currentItinerary == currentItinerary) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_messages),
      isStreaming,
      isLoading,
      currentItinerary,
      error);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatStateImplCopyWith<_$ChatStateImpl> get copyWith =>
      __$$ChatStateImplCopyWithImpl<_$ChatStateImpl>(this, _$identity);
}

abstract class _ChatState implements ChatState {
  const factory _ChatState(
      {final List<ChatMessage> messages,
      final bool isStreaming,
      final bool isLoading,
      final String? currentItinerary,
      final String? error}) = _$ChatStateImpl;

  @override
  List<ChatMessage> get messages;
  @override
  bool get isStreaming;
  @override
  bool get isLoading;
  @override
  String? get currentItinerary;
  @override
  String? get error;
  @override
  @JsonKey(ignore: true)
  _$$ChatStateImplCopyWith<_$ChatStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ChatMessage {
  String get id => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  MessageType get type => throw _privateConstructorUsedError;
  DateTime get timestamp => throw _privateConstructorUsedError;
  bool get isStreaming => throw _privateConstructorUsedError;
  int? get tokenCount => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ChatMessageCopyWith<ChatMessage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatMessageCopyWith<$Res> {
  factory $ChatMessageCopyWith(
          ChatMessage value, $Res Function(ChatMessage) then) =
      _$ChatMessageCopyWithImpl<$Res, ChatMessage>;
  @useResult
  $Res call(
      {String id,
      String content,
      MessageType type,
      DateTime timestamp,
      bool isStreaming,
      int? tokenCount});
}

/// @nodoc
class _$ChatMessageCopyWithImpl<$Res, $Val extends ChatMessage>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? content = null,
    Object? type = null,
    Object? timestamp = null,
    Object? isStreaming = null,
    Object? tokenCount = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as MessageType,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isStreaming: null == isStreaming
          ? _value.isStreaming
          : isStreaming // ignore: cast_nullable_to_non_nullable
              as bool,
      tokenCount: freezed == tokenCount
          ? _value.tokenCount
          : tokenCount // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ChatMessageImplCopyWith<$Res>
    implements $ChatMessageCopyWith<$Res> {
  factory _$$ChatMessageImplCopyWith(
          _$ChatMessageImpl value, $Res Function(_$ChatMessageImpl) then) =
      __$$ChatMessageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String content,
      MessageType type,
      DateTime timestamp,
      bool isStreaming,
      int? tokenCount});
}

/// @nodoc
class __$$ChatMessageImplCopyWithImpl<$Res>
    extends _$ChatMessageCopyWithImpl<$Res, _$ChatMessageImpl>
    implements _$$ChatMessageImplCopyWith<$Res> {
  __$$ChatMessageImplCopyWithImpl(
      _$ChatMessageImpl _value, $Res Function(_$ChatMessageImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? content = null,
    Object? type = null,
    Object? timestamp = null,
    Object? isStreaming = null,
    Object? tokenCount = freezed,
  }) {
    return _then(_$ChatMessageImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      content: null == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as MessageType,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isStreaming: null == isStreaming
          ? _value.isStreaming
          : isStreaming // ignore: cast_nullable_to_non_nullable
              as bool,
      tokenCount: freezed == tokenCount
          ? _value.tokenCount
          : tokenCount // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class _$ChatMessageImpl implements _ChatMessage {
  const _$ChatMessageImpl(
      {required this.id,
      required this.content,
      required this.type,
      required this.timestamp,
      this.isStreaming = false,
      this.tokenCount});

  @override
  final String id;
  @override
  final String content;
  @override
  final MessageType type;
  @override
  final DateTime timestamp;
  @override
  @JsonKey()
  final bool isStreaming;
  @override
  final int? tokenCount;

  @override
  String toString() {
    return 'ChatMessage(id: $id, content: $content, type: $type, timestamp: $timestamp, isStreaming: $isStreaming, tokenCount: $tokenCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatMessageImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.isStreaming, isStreaming) ||
                other.isStreaming == isStreaming) &&
            (identical(other.tokenCount, tokenCount) ||
                other.tokenCount == tokenCount));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, id, content, type, timestamp, isStreaming, tokenCount);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatMessageImplCopyWith<_$ChatMessageImpl> get copyWith =>
      __$$ChatMessageImplCopyWithImpl<_$ChatMessageImpl>(this, _$identity);
}

abstract class _ChatMessage implements ChatMessage {
  const factory _ChatMessage(
      {required final String id,
      required final String content,
      required final MessageType type,
      required final DateTime timestamp,
      final bool isStreaming,
      final int? tokenCount}) = _$ChatMessageImpl;

  @override
  String get id;
  @override
  String get content;
  @override
  MessageType get type;
  @override
  DateTime get timestamp;
  @override
  bool get isStreaming;
  @override
  int? get tokenCount;
  @override
  @JsonKey(ignore: true)
  _$$ChatMessageImplCopyWith<_$ChatMessageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ItineraryState {
  List<Itinerary> get savedItineraries => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isSaving => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ItineraryStateCopyWith<ItineraryState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ItineraryStateCopyWith<$Res> {
  factory $ItineraryStateCopyWith(
          ItineraryState value, $Res Function(ItineraryState) then) =
      _$ItineraryStateCopyWithImpl<$Res, ItineraryState>;
  @useResult
  $Res call(
      {List<Itinerary> savedItineraries,
      bool isLoading,
      bool isSaving,
      String? error});
}

/// @nodoc
class _$ItineraryStateCopyWithImpl<$Res, $Val extends ItineraryState>
    implements $ItineraryStateCopyWith<$Res> {
  _$ItineraryStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? savedItineraries = null,
    Object? isLoading = null,
    Object? isSaving = null,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      savedItineraries: null == savedItineraries
          ? _value.savedItineraries
          : savedItineraries // ignore: cast_nullable_to_non_nullable
              as List<Itinerary>,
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
abstract class _$$ItineraryStateImplCopyWith<$Res>
    implements $ItineraryStateCopyWith<$Res> {
  factory _$$ItineraryStateImplCopyWith(_$ItineraryStateImpl value,
          $Res Function(_$ItineraryStateImpl) then) =
      __$$ItineraryStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<Itinerary> savedItineraries,
      bool isLoading,
      bool isSaving,
      String? error});
}

/// @nodoc
class __$$ItineraryStateImplCopyWithImpl<$Res>
    extends _$ItineraryStateCopyWithImpl<$Res, _$ItineraryStateImpl>
    implements _$$ItineraryStateImplCopyWith<$Res> {
  __$$ItineraryStateImplCopyWithImpl(
      _$ItineraryStateImpl _value, $Res Function(_$ItineraryStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? savedItineraries = null,
    Object? isLoading = null,
    Object? isSaving = null,
    Object? error = freezed,
  }) {
    return _then(_$ItineraryStateImpl(
      savedItineraries: null == savedItineraries
          ? _value._savedItineraries
          : savedItineraries // ignore: cast_nullable_to_non_nullable
              as List<Itinerary>,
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

class _$ItineraryStateImpl implements _ItineraryState {
  const _$ItineraryStateImpl(
      {final List<Itinerary> savedItineraries = const [],
      this.isLoading = false,
      this.isSaving = false,
      this.error})
      : _savedItineraries = savedItineraries;

  final List<Itinerary> _savedItineraries;
  @override
  @JsonKey()
  List<Itinerary> get savedItineraries {
    if (_savedItineraries is EqualUnmodifiableListView)
      return _savedItineraries;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_savedItineraries);
  }

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isSaving;
  @override
  final String? error;

  @override
  String toString() {
    return 'ItineraryState(savedItineraries: $savedItineraries, isLoading: $isLoading, isSaving: $isSaving, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ItineraryStateImpl &&
            const DeepCollectionEquality()
                .equals(other._savedItineraries, _savedItineraries) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSaving, isSaving) ||
                other.isSaving == isSaving) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_savedItineraries),
      isLoading,
      isSaving,
      error);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ItineraryStateImplCopyWith<_$ItineraryStateImpl> get copyWith =>
      __$$ItineraryStateImplCopyWithImpl<_$ItineraryStateImpl>(
          this, _$identity);
}

abstract class _ItineraryState implements ItineraryState {
  const factory _ItineraryState(
      {final List<Itinerary> savedItineraries,
      final bool isLoading,
      final bool isSaving,
      final String? error}) = _$ItineraryStateImpl;

  @override
  List<Itinerary> get savedItineraries;
  @override
  bool get isLoading;
  @override
  bool get isSaving;
  @override
  String? get error;
  @override
  @JsonKey(ignore: true)
  _$$ItineraryStateImplCopyWith<_$ItineraryStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$Itinerary {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;
  List<Day> get days => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  int get tokenUsage => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ItineraryCopyWith<Itinerary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ItineraryCopyWith<$Res> {
  factory $ItineraryCopyWith(Itinerary value, $Res Function(Itinerary) then) =
      _$ItineraryCopyWithImpl<$Res, Itinerary>;
  @useResult
  $Res call(
      {String id,
      String title,
      DateTime startDate,
      DateTime endDate,
      List<Day> days,
      DateTime createdAt,
      DateTime updatedAt,
      int tokenUsage});
}

/// @nodoc
class _$ItineraryCopyWithImpl<$Res, $Val extends Itinerary>
    implements $ItineraryCopyWith<$Res> {
  _$ItineraryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? days = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? tokenUsage = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      days: null == days
          ? _value.days
          : days // ignore: cast_nullable_to_non_nullable
              as List<Day>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      tokenUsage: null == tokenUsage
          ? _value.tokenUsage
          : tokenUsage // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ItineraryImplCopyWith<$Res>
    implements $ItineraryCopyWith<$Res> {
  factory _$$ItineraryImplCopyWith(
          _$ItineraryImpl value, $Res Function(_$ItineraryImpl) then) =
      __$$ItineraryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      DateTime startDate,
      DateTime endDate,
      List<Day> days,
      DateTime createdAt,
      DateTime updatedAt,
      int tokenUsage});
}

/// @nodoc
class __$$ItineraryImplCopyWithImpl<$Res>
    extends _$ItineraryCopyWithImpl<$Res, _$ItineraryImpl>
    implements _$$ItineraryImplCopyWith<$Res> {
  __$$ItineraryImplCopyWithImpl(
      _$ItineraryImpl _value, $Res Function(_$ItineraryImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? days = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? tokenUsage = null,
  }) {
    return _then(_$ItineraryImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      days: null == days
          ? _value._days
          : days // ignore: cast_nullable_to_non_nullable
              as List<Day>,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      tokenUsage: null == tokenUsage
          ? _value.tokenUsage
          : tokenUsage // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$ItineraryImpl implements _Itinerary {
  const _$ItineraryImpl(
      {required this.id,
      required this.title,
      required this.startDate,
      required this.endDate,
      required final List<Day> days,
      required this.createdAt,
      required this.updatedAt,
      this.tokenUsage = 0})
      : _days = days;

  @override
  final String id;
  @override
  final String title;
  @override
  final DateTime startDate;
  @override
  final DateTime endDate;
  final List<Day> _days;
  @override
  List<Day> get days {
    if (_days is EqualUnmodifiableListView) return _days;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_days);
  }

  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  @JsonKey()
  final int tokenUsage;

  @override
  String toString() {
    return 'Itinerary(id: $id, title: $title, startDate: $startDate, endDate: $endDate, days: $days, createdAt: $createdAt, updatedAt: $updatedAt, tokenUsage: $tokenUsage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ItineraryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            const DeepCollectionEquality().equals(other._days, _days) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.tokenUsage, tokenUsage) ||
                other.tokenUsage == tokenUsage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      title,
      startDate,
      endDate,
      const DeepCollectionEquality().hash(_days),
      createdAt,
      updatedAt,
      tokenUsage);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ItineraryImplCopyWith<_$ItineraryImpl> get copyWith =>
      __$$ItineraryImplCopyWithImpl<_$ItineraryImpl>(this, _$identity);
}

abstract class _Itinerary implements Itinerary {
  const factory _Itinerary(
      {required final String id,
      required final String title,
      required final DateTime startDate,
      required final DateTime endDate,
      required final List<Day> days,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final int tokenUsage}) = _$ItineraryImpl;

  @override
  String get id;
  @override
  String get title;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;
  @override
  List<Day> get days;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  int get tokenUsage;
  @override
  @JsonKey(ignore: true)
  _$$ItineraryImplCopyWith<_$ItineraryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$Day {
  String get date => throw _privateConstructorUsedError;
  String get summary => throw _privateConstructorUsedError;
  List<Activity> get items => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $DayCopyWith<Day> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DayCopyWith<$Res> {
  factory $DayCopyWith(Day value, $Res Function(Day) then) =
      _$DayCopyWithImpl<$Res, Day>;
  @useResult
  $Res call({String date, String summary, List<Activity> items});
}

/// @nodoc
class _$DayCopyWithImpl<$Res, $Val extends Day> implements $DayCopyWith<$Res> {
  _$DayCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? summary = null,
    Object? items = null,
  }) {
    return _then(_value.copyWith(
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      summary: null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as String,
      items: null == items
          ? _value.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<Activity>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DayImplCopyWith<$Res> implements $DayCopyWith<$Res> {
  factory _$$DayImplCopyWith(_$DayImpl value, $Res Function(_$DayImpl) then) =
      __$$DayImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String date, String summary, List<Activity> items});
}

/// @nodoc
class __$$DayImplCopyWithImpl<$Res> extends _$DayCopyWithImpl<$Res, _$DayImpl>
    implements _$$DayImplCopyWith<$Res> {
  __$$DayImplCopyWithImpl(_$DayImpl _value, $Res Function(_$DayImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? summary = null,
    Object? items = null,
  }) {
    return _then(_$DayImpl(
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      summary: null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as String,
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<Activity>,
    ));
  }
}

/// @nodoc

class _$DayImpl implements _Day {
  const _$DayImpl(
      {required this.date,
      required this.summary,
      required final List<Activity> items})
      : _items = items;

  @override
  final String date;
  @override
  final String summary;
  final List<Activity> _items;
  @override
  List<Activity> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  String toString() {
    return 'Day(date: $date, summary: $summary, items: $items)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DayImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality().equals(other._items, _items));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, date, summary, const DeepCollectionEquality().hash(_items));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DayImplCopyWith<_$DayImpl> get copyWith =>
      __$$DayImplCopyWithImpl<_$DayImpl>(this, _$identity);
}

abstract class _Day implements Day {
  const factory _Day(
      {required final String date,
      required final String summary,
      required final List<Activity> items}) = _$DayImpl;

  @override
  String get date;
  @override
  String get summary;
  @override
  List<Activity> get items;
  @override
  @JsonKey(ignore: true)
  _$$DayImplCopyWith<_$DayImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$Activity {
  String get time => throw _privateConstructorUsedError;
  String get activity => throw _privateConstructorUsedError;
  String get location =>
      throw _privateConstructorUsedError; // "latitude,longitude"
  String? get description => throw _privateConstructorUsedError;
  String? get mapUrl => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ActivityCopyWith<Activity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ActivityCopyWith<$Res> {
  factory $ActivityCopyWith(Activity value, $Res Function(Activity) then) =
      _$ActivityCopyWithImpl<$Res, Activity>;
  @useResult
  $Res call(
      {String time,
      String activity,
      String location,
      String? description,
      String? mapUrl});
}

/// @nodoc
class _$ActivityCopyWithImpl<$Res, $Val extends Activity>
    implements $ActivityCopyWith<$Res> {
  _$ActivityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? time = null,
    Object? activity = null,
    Object? location = null,
    Object? description = freezed,
    Object? mapUrl = freezed,
  }) {
    return _then(_value.copyWith(
      time: null == time
          ? _value.time
          : time // ignore: cast_nullable_to_non_nullable
              as String,
      activity: null == activity
          ? _value.activity
          : activity // ignore: cast_nullable_to_non_nullable
              as String,
      location: null == location
          ? _value.location
          : location // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      mapUrl: freezed == mapUrl
          ? _value.mapUrl
          : mapUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ActivityImplCopyWith<$Res>
    implements $ActivityCopyWith<$Res> {
  factory _$$ActivityImplCopyWith(
          _$ActivityImpl value, $Res Function(_$ActivityImpl) then) =
      __$$ActivityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String time,
      String activity,
      String location,
      String? description,
      String? mapUrl});
}

/// @nodoc
class __$$ActivityImplCopyWithImpl<$Res>
    extends _$ActivityCopyWithImpl<$Res, _$ActivityImpl>
    implements _$$ActivityImplCopyWith<$Res> {
  __$$ActivityImplCopyWithImpl(
      _$ActivityImpl _value, $Res Function(_$ActivityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? time = null,
    Object? activity = null,
    Object? location = null,
    Object? description = freezed,
    Object? mapUrl = freezed,
  }) {
    return _then(_$ActivityImpl(
      time: null == time
          ? _value.time
          : time // ignore: cast_nullable_to_non_nullable
              as String,
      activity: null == activity
          ? _value.activity
          : activity // ignore: cast_nullable_to_non_nullable
              as String,
      location: null == location
          ? _value.location
          : location // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      mapUrl: freezed == mapUrl
          ? _value.mapUrl
          : mapUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ActivityImpl implements _Activity {
  const _$ActivityImpl(
      {required this.time,
      required this.activity,
      required this.location,
      this.description,
      this.mapUrl});

  @override
  final String time;
  @override
  final String activity;
  @override
  final String location;
// "latitude,longitude"
  @override
  final String? description;
  @override
  final String? mapUrl;

  @override
  String toString() {
    return 'Activity(time: $time, activity: $activity, location: $location, description: $description, mapUrl: $mapUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ActivityImpl &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.activity, activity) ||
                other.activity == activity) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.mapUrl, mapUrl) || other.mapUrl == mapUrl));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, time, activity, location, description, mapUrl);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ActivityImplCopyWith<_$ActivityImpl> get copyWith =>
      __$$ActivityImplCopyWithImpl<_$ActivityImpl>(this, _$identity);
}

abstract class _Activity implements Activity {
  const factory _Activity(
      {required final String time,
      required final String activity,
      required final String location,
      final String? description,
      final String? mapUrl}) = _$ActivityImpl;

  @override
  String get time;
  @override
  String get activity;
  @override
  String get location;
  @override // "latitude,longitude"
  String? get description;
  @override
  String? get mapUrl;
  @override
  @JsonKey(ignore: true)
  _$$ActivityImplCopyWith<_$ActivityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TokenUsageState {
  int get currentSessionTokens => throw _privateConstructorUsedError;
  int get totalTokens => throw _privateConstructorUsedError;
  double get estimatedCost => throw _privateConstructorUsedError;
  List<TokenUsageEntry> get history => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $TokenUsageStateCopyWith<TokenUsageState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TokenUsageStateCopyWith<$Res> {
  factory $TokenUsageStateCopyWith(
          TokenUsageState value, $Res Function(TokenUsageState) then) =
      _$TokenUsageStateCopyWithImpl<$Res, TokenUsageState>;
  @useResult
  $Res call(
      {int currentSessionTokens,
      int totalTokens,
      double estimatedCost,
      List<TokenUsageEntry> history});
}

/// @nodoc
class _$TokenUsageStateCopyWithImpl<$Res, $Val extends TokenUsageState>
    implements $TokenUsageStateCopyWith<$Res> {
  _$TokenUsageStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentSessionTokens = null,
    Object? totalTokens = null,
    Object? estimatedCost = null,
    Object? history = null,
  }) {
    return _then(_value.copyWith(
      currentSessionTokens: null == currentSessionTokens
          ? _value.currentSessionTokens
          : currentSessionTokens // ignore: cast_nullable_to_non_nullable
              as int,
      totalTokens: null == totalTokens
          ? _value.totalTokens
          : totalTokens // ignore: cast_nullable_to_non_nullable
              as int,
      estimatedCost: null == estimatedCost
          ? _value.estimatedCost
          : estimatedCost // ignore: cast_nullable_to_non_nullable
              as double,
      history: null == history
          ? _value.history
          : history // ignore: cast_nullable_to_non_nullable
              as List<TokenUsageEntry>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TokenUsageStateImplCopyWith<$Res>
    implements $TokenUsageStateCopyWith<$Res> {
  factory _$$TokenUsageStateImplCopyWith(_$TokenUsageStateImpl value,
          $Res Function(_$TokenUsageStateImpl) then) =
      __$$TokenUsageStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int currentSessionTokens,
      int totalTokens,
      double estimatedCost,
      List<TokenUsageEntry> history});
}

/// @nodoc
class __$$TokenUsageStateImplCopyWithImpl<$Res>
    extends _$TokenUsageStateCopyWithImpl<$Res, _$TokenUsageStateImpl>
    implements _$$TokenUsageStateImplCopyWith<$Res> {
  __$$TokenUsageStateImplCopyWithImpl(
      _$TokenUsageStateImpl _value, $Res Function(_$TokenUsageStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentSessionTokens = null,
    Object? totalTokens = null,
    Object? estimatedCost = null,
    Object? history = null,
  }) {
    return _then(_$TokenUsageStateImpl(
      currentSessionTokens: null == currentSessionTokens
          ? _value.currentSessionTokens
          : currentSessionTokens // ignore: cast_nullable_to_non_nullable
              as int,
      totalTokens: null == totalTokens
          ? _value.totalTokens
          : totalTokens // ignore: cast_nullable_to_non_nullable
              as int,
      estimatedCost: null == estimatedCost
          ? _value.estimatedCost
          : estimatedCost // ignore: cast_nullable_to_non_nullable
              as double,
      history: null == history
          ? _value._history
          : history // ignore: cast_nullable_to_non_nullable
              as List<TokenUsageEntry>,
    ));
  }
}

/// @nodoc

class _$TokenUsageStateImpl implements _TokenUsageState {
  const _$TokenUsageStateImpl(
      {this.currentSessionTokens = 0,
      this.totalTokens = 0,
      this.estimatedCost = 0.0,
      final List<TokenUsageEntry> history = const []})
      : _history = history;

  @override
  @JsonKey()
  final int currentSessionTokens;
  @override
  @JsonKey()
  final int totalTokens;
  @override
  @JsonKey()
  final double estimatedCost;
  final List<TokenUsageEntry> _history;
  @override
  @JsonKey()
  List<TokenUsageEntry> get history {
    if (_history is EqualUnmodifiableListView) return _history;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_history);
  }

  @override
  String toString() {
    return 'TokenUsageState(currentSessionTokens: $currentSessionTokens, totalTokens: $totalTokens, estimatedCost: $estimatedCost, history: $history)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TokenUsageStateImpl &&
            (identical(other.currentSessionTokens, currentSessionTokens) ||
                other.currentSessionTokens == currentSessionTokens) &&
            (identical(other.totalTokens, totalTokens) ||
                other.totalTokens == totalTokens) &&
            (identical(other.estimatedCost, estimatedCost) ||
                other.estimatedCost == estimatedCost) &&
            const DeepCollectionEquality().equals(other._history, _history));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      currentSessionTokens,
      totalTokens,
      estimatedCost,
      const DeepCollectionEquality().hash(_history));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$TokenUsageStateImplCopyWith<_$TokenUsageStateImpl> get copyWith =>
      __$$TokenUsageStateImplCopyWithImpl<_$TokenUsageStateImpl>(
          this, _$identity);
}

abstract class _TokenUsageState implements TokenUsageState {
  const factory _TokenUsageState(
      {final int currentSessionTokens,
      final int totalTokens,
      final double estimatedCost,
      final List<TokenUsageEntry> history}) = _$TokenUsageStateImpl;

  @override
  int get currentSessionTokens;
  @override
  int get totalTokens;
  @override
  double get estimatedCost;
  @override
  List<TokenUsageEntry> get history;
  @override
  @JsonKey(ignore: true)
  _$$TokenUsageStateImplCopyWith<_$TokenUsageStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TokenUsageEntry {
  DateTime get timestamp => throw _privateConstructorUsedError;
  int get tokens => throw _privateConstructorUsedError;
  String get operation => throw _privateConstructorUsedError;
  double get cost => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $TokenUsageEntryCopyWith<TokenUsageEntry> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TokenUsageEntryCopyWith<$Res> {
  factory $TokenUsageEntryCopyWith(
          TokenUsageEntry value, $Res Function(TokenUsageEntry) then) =
      _$TokenUsageEntryCopyWithImpl<$Res, TokenUsageEntry>;
  @useResult
  $Res call({DateTime timestamp, int tokens, String operation, double cost});
}

/// @nodoc
class _$TokenUsageEntryCopyWithImpl<$Res, $Val extends TokenUsageEntry>
    implements $TokenUsageEntryCopyWith<$Res> {
  _$TokenUsageEntryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? timestamp = null,
    Object? tokens = null,
    Object? operation = null,
    Object? cost = null,
  }) {
    return _then(_value.copyWith(
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      tokens: null == tokens
          ? _value.tokens
          : tokens // ignore: cast_nullable_to_non_nullable
              as int,
      operation: null == operation
          ? _value.operation
          : operation // ignore: cast_nullable_to_non_nullable
              as String,
      cost: null == cost
          ? _value.cost
          : cost // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TokenUsageEntryImplCopyWith<$Res>
    implements $TokenUsageEntryCopyWith<$Res> {
  factory _$$TokenUsageEntryImplCopyWith(_$TokenUsageEntryImpl value,
          $Res Function(_$TokenUsageEntryImpl) then) =
      __$$TokenUsageEntryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({DateTime timestamp, int tokens, String operation, double cost});
}

/// @nodoc
class __$$TokenUsageEntryImplCopyWithImpl<$Res>
    extends _$TokenUsageEntryCopyWithImpl<$Res, _$TokenUsageEntryImpl>
    implements _$$TokenUsageEntryImplCopyWith<$Res> {
  __$$TokenUsageEntryImplCopyWithImpl(
      _$TokenUsageEntryImpl _value, $Res Function(_$TokenUsageEntryImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? timestamp = null,
    Object? tokens = null,
    Object? operation = null,
    Object? cost = null,
  }) {
    return _then(_$TokenUsageEntryImpl(
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      tokens: null == tokens
          ? _value.tokens
          : tokens // ignore: cast_nullable_to_non_nullable
              as int,
      operation: null == operation
          ? _value.operation
          : operation // ignore: cast_nullable_to_non_nullable
              as String,
      cost: null == cost
          ? _value.cost
          : cost // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _$TokenUsageEntryImpl implements _TokenUsageEntry {
  const _$TokenUsageEntryImpl(
      {required this.timestamp,
      required this.tokens,
      required this.operation,
      required this.cost});

  @override
  final DateTime timestamp;
  @override
  final int tokens;
  @override
  final String operation;
  @override
  final double cost;

  @override
  String toString() {
    return 'TokenUsageEntry(timestamp: $timestamp, tokens: $tokens, operation: $operation, cost: $cost)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TokenUsageEntryImpl &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.tokens, tokens) || other.tokens == tokens) &&
            (identical(other.operation, operation) ||
                other.operation == operation) &&
            (identical(other.cost, cost) || other.cost == cost));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, timestamp, tokens, operation, cost);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$TokenUsageEntryImplCopyWith<_$TokenUsageEntryImpl> get copyWith =>
      __$$TokenUsageEntryImplCopyWithImpl<_$TokenUsageEntryImpl>(
          this, _$identity);
}

abstract class _TokenUsageEntry implements TokenUsageEntry {
  const factory _TokenUsageEntry(
      {required final DateTime timestamp,
      required final int tokens,
      required final String operation,
      required final double cost}) = _$TokenUsageEntryImpl;

  @override
  DateTime get timestamp;
  @override
  int get tokens;
  @override
  String get operation;
  @override
  double get cost;
  @override
  @JsonKey(ignore: true)
  _$$TokenUsageEntryImplCopyWith<_$TokenUsageEntryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
