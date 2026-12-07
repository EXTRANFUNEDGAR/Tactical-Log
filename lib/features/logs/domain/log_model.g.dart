// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'log_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FieldDef _$FieldDefFromJson(Map<String, dynamic> json) => _FieldDef(
  id: json['id'] as String,
  label: json['label'] as String,
  type: json['type'] as String,
  unit: json['unit'] as String?,
  options:
      (json['options'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  isRequired: json['isRequired'] as bool? ?? false,
  sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$FieldDefToJson(_FieldDef instance) => <String, dynamic>{
  'id': instance.id,
  'label': instance.label,
  'type': instance.type,
  'unit': instance.unit,
  'options': instance.options,
  'isRequired': instance.isRequired,
  'sortOrder': instance.sortOrder,
};

_LogModel _$LogModelFromJson(Map<String, dynamic> json) => _LogModel(
  id: json['id'] as String,
  name: json['name'] as String,
  icon: json['icon'] as String? ?? 'article',
  accentColor: (json['accentColor'] as num?)?.toInt() ?? 0xFF7CFC9A,
  description: json['description'] as String?,
  fields:
      (json['fields'] as List<dynamic>?)
          ?.map((e) => FieldDef.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$LogModelToJson(_LogModel instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'icon': instance.icon,
  'accentColor': instance.accentColor,
  'description': instance.description,
  'fields': instance.fields.map((e) => e.toJson()).toList(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
