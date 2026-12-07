// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'log_model.freezed.dart';
part 'log_model.g.dart';

@freezed
abstract class FieldDef with _$FieldDef {
  const factory FieldDef({
    required String id, // UUID
    required String label,
    required String type, // text|number|select|checkbox|datetime|gps
    String? unit,
    @Default([]) List<String> options,
    @Default(false) bool isRequired,
    @Default(0) int sortOrder,
  }) = _FieldDef;

  factory FieldDef.fromJson(Map<String, dynamic> json) =>
      _$FieldDefFromJson(json);
}

@freezed
abstract class LogModel with _$LogModel {
  @JsonSerializable(explicitToJson: true)
  const factory LogModel({
    required String id, // UUID
    required String name,
    @Default('article') String icon,
    @Default(0xFF7CFC9A) int accentColor,
    String? description,
    @Default([]) List<FieldDef> fields,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _LogModel;

  factory LogModel.fromJson(Map<String, dynamic> json) =>
      _$LogModelFromJson(json);
}