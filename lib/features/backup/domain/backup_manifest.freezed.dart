// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_manifest.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ManifestLog {

 String get id; String get name; int get entryCount; int get mediaBytes;
/// Create a copy of ManifestLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManifestLogCopyWith<ManifestLog> get copyWith => _$ManifestLogCopyWithImpl<ManifestLog>(this as ManifestLog, _$identity);

  /// Serializes this ManifestLog to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ManifestLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManifestLog&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.entryCount, _this.entryCount) || other.entryCount == _this.entryCount)&&(identical(other.mediaBytes, _this.mediaBytes) || other.mediaBytes == _this.mediaBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ManifestLog;
  return Object.hash(runtimeType,_this.id,_this.name,_this.entryCount,_this.mediaBytes);
}

@override
String toString() {
  final _this = this as ManifestLog;
  return 'ManifestLog(id: ${_this.id}, name: ${_this.name}, entryCount: ${_this.entryCount}, mediaBytes: ${_this.mediaBytes})';
}


}

/// @nodoc
abstract mixin class $ManifestLogCopyWith<$Res>  {
  factory $ManifestLogCopyWith(ManifestLog value, $Res Function(ManifestLog) _then) = _$ManifestLogCopyWithImpl;
@useResult
$Res call({
 String id, String name, int entryCount, int mediaBytes
});




}
/// @nodoc
class _$ManifestLogCopyWithImpl<$Res>
    implements $ManifestLogCopyWith<$Res> {
  _$ManifestLogCopyWithImpl(this._self, this._then);

  final ManifestLog _self;
  final $Res Function(ManifestLog) _then;

/// Create a copy of ManifestLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? entryCount = null,Object? mediaBytes = null,}) {
  return _then(ManifestLog(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,entryCount: null == entryCount ? _self.entryCount : entryCount // ignore: cast_nullable_to_non_nullable
as int,mediaBytes: null == mediaBytes ? _self.mediaBytes : mediaBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ManifestLog].
extension ManifestLogPatterns on ManifestLog {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManifestLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManifestLog() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManifestLog value)  $default,){
final _that = this;
switch (_that) {
case _ManifestLog():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManifestLog value)?  $default,){
final _that = this;
switch (_that) {
case _ManifestLog() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int entryCount,  int mediaBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManifestLog() when $default != null:
return $default(_that.id,_that.name,_that.entryCount,_that.mediaBytes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int entryCount,  int mediaBytes)  $default,) {final _that = this;
switch (_that) {
case _ManifestLog():
return $default(_that.id,_that.name,_that.entryCount,_that.mediaBytes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int entryCount,  int mediaBytes)?  $default,) {final _that = this;
switch (_that) {
case _ManifestLog() when $default != null:
return $default(_that.id,_that.name,_that.entryCount,_that.mediaBytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ManifestLog implements ManifestLog {
  const _ManifestLog({required this.id, required this.name, this.entryCount = 0, this.mediaBytes = 0});
  factory _ManifestLog.fromJson(Map<String, dynamic> json) => _$ManifestLogFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  int entryCount;
@override@JsonKey() final  int mediaBytes;

/// Create a copy of ManifestLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManifestLogCopyWith<_ManifestLog> get copyWith => __$ManifestLogCopyWithImpl<_ManifestLog>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ManifestLogToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManifestLog&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.entryCount, entryCount) || other.entryCount == entryCount)&&(identical(other.mediaBytes, mediaBytes) || other.mediaBytes == mediaBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,entryCount,mediaBytes);
}

@override
String toString() {
    return 'ManifestLog(id: $id, name: $name, entryCount: $entryCount, mediaBytes: $mediaBytes)';
}


}

/// @nodoc
abstract mixin class _$ManifestLogCopyWith<$Res> implements $ManifestLogCopyWith<$Res> {
  factory _$ManifestLogCopyWith(_ManifestLog value, $Res Function(_ManifestLog) _then) = __$ManifestLogCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int entryCount, int mediaBytes
});




}
/// @nodoc
class __$ManifestLogCopyWithImpl<$Res>
    implements _$ManifestLogCopyWith<$Res> {
  __$ManifestLogCopyWithImpl(this._self, this._then);

  final _ManifestLog _self;
  final $Res Function(_ManifestLog) _then;

/// Create a copy of ManifestLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? entryCount = null,Object? mediaBytes = null,}) {
  return _then(_ManifestLog(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,entryCount: null == entryCount ? _self.entryCount : entryCount // ignore: cast_nullable_to_non_nullable
as int,mediaBytes: null == mediaBytes ? _self.mediaBytes : mediaBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$BackupManifest {

 int get formatVersion; int get schemaVersion; DateTime get createdAt; String get deviceName; String get appVersion; List<ManifestLog> get logs;
/// Create a copy of BackupManifest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupManifestCopyWith<BackupManifest> get copyWith => _$BackupManifestCopyWithImpl<BackupManifest>(this as BackupManifest, _$identity);

  /// Serializes this BackupManifest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BackupManifest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupManifest&&(identical(other.formatVersion, _this.formatVersion) || other.formatVersion == _this.formatVersion)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.deviceName, _this.deviceName) || other.deviceName == _this.deviceName)&&(identical(other.appVersion, _this.appVersion) || other.appVersion == _this.appVersion)&&const DeepCollectionEquality().equals(other.logs, _this.logs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BackupManifest;
  return Object.hash(runtimeType,_this.formatVersion,_this.schemaVersion,_this.createdAt,_this.deviceName,_this.appVersion,const DeepCollectionEquality().hash(_this.logs));
}

@override
String toString() {
  final _this = this as BackupManifest;
  return 'BackupManifest(formatVersion: ${_this.formatVersion}, schemaVersion: ${_this.schemaVersion}, createdAt: ${_this.createdAt}, deviceName: ${_this.deviceName}, appVersion: ${_this.appVersion}, logs: ${_this.logs})';
}


}

/// @nodoc
abstract mixin class $BackupManifestCopyWith<$Res>  {
  factory $BackupManifestCopyWith(BackupManifest value, $Res Function(BackupManifest) _then) = _$BackupManifestCopyWithImpl;
@useResult
$Res call({
 int formatVersion, int schemaVersion, DateTime createdAt, String deviceName, String appVersion, List<ManifestLog> logs
});




}
/// @nodoc
class _$BackupManifestCopyWithImpl<$Res>
    implements $BackupManifestCopyWith<$Res> {
  _$BackupManifestCopyWithImpl(this._self, this._then);

  final BackupManifest _self;
  final $Res Function(BackupManifest) _then;

/// Create a copy of BackupManifest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? formatVersion = null,Object? schemaVersion = null,Object? createdAt = null,Object? deviceName = null,Object? appVersion = null,Object? logs = null,}) {
  return _then(BackupManifest(
formatVersion: null == formatVersion ? _self.formatVersion : formatVersion // ignore: cast_nullable_to_non_nullable
as int,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String,appVersion: null == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String,logs: null == logs ? _self.logs : logs // ignore: cast_nullable_to_non_nullable
as List<ManifestLog>,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupManifest].
extension BackupManifestPatterns on BackupManifest {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupManifest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupManifest() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupManifest value)  $default,){
final _that = this;
switch (_that) {
case _BackupManifest():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupManifest value)?  $default,){
final _that = this;
switch (_that) {
case _BackupManifest() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int formatVersion,  int schemaVersion,  DateTime createdAt,  String deviceName,  String appVersion,  List<ManifestLog> logs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupManifest() when $default != null:
return $default(_that.formatVersion,_that.schemaVersion,_that.createdAt,_that.deviceName,_that.appVersion,_that.logs);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int formatVersion,  int schemaVersion,  DateTime createdAt,  String deviceName,  String appVersion,  List<ManifestLog> logs)  $default,) {final _that = this;
switch (_that) {
case _BackupManifest():
return $default(_that.formatVersion,_that.schemaVersion,_that.createdAt,_that.deviceName,_that.appVersion,_that.logs);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int formatVersion,  int schemaVersion,  DateTime createdAt,  String deviceName,  String appVersion,  List<ManifestLog> logs)?  $default,) {final _that = this;
switch (_that) {
case _BackupManifest() when $default != null:
return $default(_that.formatVersion,_that.schemaVersion,_that.createdAt,_that.deviceName,_that.appVersion,_that.logs);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _BackupManifest implements BackupManifest {
  const _BackupManifest({required this.formatVersion, required this.schemaVersion, required this.createdAt, required this.deviceName, required this.appVersion,  List<ManifestLog> logs = const []}): _logs = logs;
  factory _BackupManifest.fromJson(Map<String, dynamic> json) => _$BackupManifestFromJson(json);

@override final  int formatVersion;
@override final  int schemaVersion;
@override final  DateTime createdAt;
@override final  String deviceName;
@override final  String appVersion;
 final  List<ManifestLog> _logs;
@override@JsonKey() List<ManifestLog> get logs {
  if (_logs is EqualUnmodifiableListView) return _logs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_logs);
}


/// Create a copy of BackupManifest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupManifestCopyWith<_BackupManifest> get copyWith => __$BackupManifestCopyWithImpl<_BackupManifest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupManifestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupManifest&&(identical(other.formatVersion, formatVersion) || other.formatVersion == formatVersion)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&const DeepCollectionEquality().equals(other.logs, _logs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,formatVersion,schemaVersion,createdAt,deviceName,appVersion,const DeepCollectionEquality().hash(_logs));
}

@override
String toString() {
    return 'BackupManifest(formatVersion: $formatVersion, schemaVersion: $schemaVersion, createdAt: $createdAt, deviceName: $deviceName, appVersion: $appVersion, logs: $logs)';
}


}

/// @nodoc
abstract mixin class _$BackupManifestCopyWith<$Res> implements $BackupManifestCopyWith<$Res> {
  factory _$BackupManifestCopyWith(_BackupManifest value, $Res Function(_BackupManifest) _then) = __$BackupManifestCopyWithImpl;
@override @useResult
$Res call({
 int formatVersion, int schemaVersion, DateTime createdAt, String deviceName, String appVersion, List<ManifestLog> logs
});




}
/// @nodoc
class __$BackupManifestCopyWithImpl<$Res>
    implements _$BackupManifestCopyWith<$Res> {
  __$BackupManifestCopyWithImpl(this._self, this._then);

  final _BackupManifest _self;
  final $Res Function(_BackupManifest) _then;

/// Create a copy of BackupManifest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? formatVersion = null,Object? schemaVersion = null,Object? createdAt = null,Object? deviceName = null,Object? appVersion = null,Object? logs = null,}) {
  return _then(_BackupManifest(
formatVersion: null == formatVersion ? _self.formatVersion : formatVersion // ignore: cast_nullable_to_non_nullable
as int,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String,appVersion: null == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String,logs: null == logs ? _self._logs : logs // ignore: cast_nullable_to_non_nullable
as List<ManifestLog>,
  ));
}


}

// dart format on
