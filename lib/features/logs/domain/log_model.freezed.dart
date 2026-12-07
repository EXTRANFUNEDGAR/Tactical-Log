// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'log_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FieldDef {

 String get id; String get label; String get type; String? get unit; List<String> get options; bool get isRequired; int get sortOrder;
/// Create a copy of FieldDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FieldDefCopyWith<FieldDef> get copyWith => _$FieldDefCopyWithImpl<FieldDef>(this as FieldDef, _$identity);

  /// Serializes this FieldDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FieldDef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FieldDef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.isRequired, _this.isRequired) || other.isRequired == _this.isRequired)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FieldDef;
  return Object.hash(runtimeType,_this.id,_this.label,_this.type,_this.unit,const DeepCollectionEquality().hash(_this.options),_this.isRequired,_this.sortOrder);
}

@override
String toString() {
  final _this = this as FieldDef;
  return 'FieldDef(id: ${_this.id}, label: ${_this.label}, type: ${_this.type}, unit: ${_this.unit}, options: ${_this.options}, isRequired: ${_this.isRequired}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $FieldDefCopyWith<$Res>  {
  factory $FieldDefCopyWith(FieldDef value, $Res Function(FieldDef) _then) = _$FieldDefCopyWithImpl;
@useResult
$Res call({
 String id, String label, String type, String? unit, List<String> options, bool isRequired, int sortOrder
});




}
/// @nodoc
class _$FieldDefCopyWithImpl<$Res>
    implements $FieldDefCopyWith<$Res> {
  _$FieldDefCopyWithImpl(this._self, this._then);

  final FieldDef _self;
  final $Res Function(FieldDef) _then;

/// Create a copy of FieldDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? type = null,Object? unit = freezed,Object? options = null,Object? isRequired = null,Object? sortOrder = null,}) {
  return _then(FieldDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<String>,isRequired: null == isRequired ? _self.isRequired : isRequired // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FieldDef].
extension FieldDefPatterns on FieldDef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FieldDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FieldDef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FieldDef value)  $default,){
final _that = this;
switch (_that) {
case _FieldDef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FieldDef value)?  $default,){
final _that = this;
switch (_that) {
case _FieldDef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String label,  String type,  String? unit,  List<String> options,  bool isRequired,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FieldDef() when $default != null:
return $default(_that.id,_that.label,_that.type,_that.unit,_that.options,_that.isRequired,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String label,  String type,  String? unit,  List<String> options,  bool isRequired,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _FieldDef():
return $default(_that.id,_that.label,_that.type,_that.unit,_that.options,_that.isRequired,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String label,  String type,  String? unit,  List<String> options,  bool isRequired,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _FieldDef() when $default != null:
return $default(_that.id,_that.label,_that.type,_that.unit,_that.options,_that.isRequired,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FieldDef implements FieldDef {
  const _FieldDef({required this.id, required this.label, required this.type, this.unit,  List<String> options = const [], this.isRequired = false, this.sortOrder = 0}): _options = options;
  factory _FieldDef.fromJson(Map<String, dynamic> json) => _$FieldDefFromJson(json);

@override final  String id;
@override final  String label;
@override final  String type;
@override final  String? unit;
 final  List<String> _options;
@override@JsonKey() List<String> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override@JsonKey() final  bool isRequired;
@override@JsonKey() final  int sortOrder;

/// Create a copy of FieldDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FieldDefCopyWith<_FieldDef> get copyWith => __$FieldDefCopyWithImpl<_FieldDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FieldDefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FieldDef&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.type, type) || other.type == type)&&(identical(other.unit, unit) || other.unit == unit)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.isRequired, isRequired) || other.isRequired == isRequired)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,label,type,unit,const DeepCollectionEquality().hash(_options),isRequired,sortOrder);
}

@override
String toString() {
    return 'FieldDef(id: $id, label: $label, type: $type, unit: $unit, options: $options, isRequired: $isRequired, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$FieldDefCopyWith<$Res> implements $FieldDefCopyWith<$Res> {
  factory _$FieldDefCopyWith(_FieldDef value, $Res Function(_FieldDef) _then) = __$FieldDefCopyWithImpl;
@override @useResult
$Res call({
 String id, String label, String type, String? unit, List<String> options, bool isRequired, int sortOrder
});




}
/// @nodoc
class __$FieldDefCopyWithImpl<$Res>
    implements _$FieldDefCopyWith<$Res> {
  __$FieldDefCopyWithImpl(this._self, this._then);

  final _FieldDef _self;
  final $Res Function(_FieldDef) _then;

/// Create a copy of FieldDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? type = null,Object? unit = freezed,Object? options = null,Object? isRequired = null,Object? sortOrder = null,}) {
  return _then(_FieldDef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,isRequired: null == isRequired ? _self.isRequired : isRequired // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$LogModel {

 String get id; String get name; String get icon; int get accentColor; String? get description; List<FieldDef> get fields; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of LogModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LogModelCopyWith<LogModel> get copyWith => _$LogModelCopyWithImpl<LogModel>(this as LogModel, _$identity);

  /// Serializes this LogModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LogModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LogModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.accentColor, _this.accentColor) || other.accentColor == _this.accentColor)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LogModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.icon,_this.accentColor,_this.description,const DeepCollectionEquality().hash(_this.fields),_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as LogModel;
  return 'LogModel(id: ${_this.id}, name: ${_this.name}, icon: ${_this.icon}, accentColor: ${_this.accentColor}, description: ${_this.description}, fields: ${_this.fields}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $LogModelCopyWith<$Res>  {
  factory $LogModelCopyWith(LogModel value, $Res Function(LogModel) _then) = _$LogModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String icon, int accentColor, String? description, List<FieldDef> fields, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$LogModelCopyWithImpl<$Res>
    implements $LogModelCopyWith<$Res> {
  _$LogModelCopyWithImpl(this._self, this._then);

  final LogModel _self;
  final $Res Function(LogModel) _then;

/// Create a copy of LogModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? accentColor = null,Object? description = freezed,Object? fields = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(LogModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<FieldDef>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LogModel].
extension LogModelPatterns on LogModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LogModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LogModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LogModel value)  $default,){
final _that = this;
switch (_that) {
case _LogModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LogModel value)?  $default,){
final _that = this;
switch (_that) {
case _LogModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String icon,  int accentColor,  String? description,  List<FieldDef> fields,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LogModel() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.accentColor,_that.description,_that.fields,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String icon,  int accentColor,  String? description,  List<FieldDef> fields,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _LogModel():
return $default(_that.id,_that.name,_that.icon,_that.accentColor,_that.description,_that.fields,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String icon,  int accentColor,  String? description,  List<FieldDef> fields,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _LogModel() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.accentColor,_that.description,_that.fields,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _LogModel implements LogModel {
  const _LogModel({required this.id, required this.name, this.icon = 'article', this.accentColor = 0xFF7CFC9A, this.description,  List<FieldDef> fields = const [], required this.createdAt, required this.updatedAt}): _fields = fields;
  factory _LogModel.fromJson(Map<String, dynamic> json) => _$LogModelFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String icon;
@override@JsonKey() final  int accentColor;
@override final  String? description;
 final  List<FieldDef> _fields;
@override@JsonKey() List<FieldDef> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}

@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of LogModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LogModelCopyWith<_LogModel> get copyWith => __$LogModelCopyWithImpl<_LogModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LogModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LogModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.accentColor, accentColor) || other.accentColor == accentColor)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.fields, _fields)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,icon,accentColor,description,const DeepCollectionEquality().hash(_fields),createdAt,updatedAt);
}

@override
String toString() {
    return 'LogModel(id: $id, name: $name, icon: $icon, accentColor: $accentColor, description: $description, fields: $fields, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$LogModelCopyWith<$Res> implements $LogModelCopyWith<$Res> {
  factory _$LogModelCopyWith(_LogModel value, $Res Function(_LogModel) _then) = __$LogModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String icon, int accentColor, String? description, List<FieldDef> fields, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$LogModelCopyWithImpl<$Res>
    implements _$LogModelCopyWith<$Res> {
  __$LogModelCopyWithImpl(this._self, this._then);

  final _LogModel _self;
  final $Res Function(_LogModel) _then;

/// Create a copy of LogModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? accentColor = null,Object? description = freezed,Object? fields = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_LogModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,accentColor: null == accentColor ? _self.accentColor : accentColor // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<FieldDef>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
