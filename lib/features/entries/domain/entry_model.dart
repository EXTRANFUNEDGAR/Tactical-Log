// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'entry_model.freezed.dart';
part 'entry_model.g.dart';

@freezed
abstract class GeoPoint with _$GeoPoint {
  const factory GeoPoint({
    required double latitude,
    required double longitude,
    double? altitude,
    double? accuracy,
  }) = _GeoPoint;

  factory GeoPoint.fromJson(Map<String, dynamic> json) =>
      _$GeoPointFromJson(json);
}

@freezed
abstract class AttachmentModel with _$AttachmentModel {
  const factory AttachmentModel({
    required String id, // UUID
    required String path, // relativo: "<log>/<entry>/<id>.jpg"
    String? thumbPath,
    @Default('image/jpeg') String mimeType,
    @Default(0) int sizeBytes,
    int? width,
    int? height,
  }) = _AttachmentModel;

  factory AttachmentModel.fromJson(Map<String, dynamic> json) =>
      _$AttachmentModelFromJson(json);
}

@freezed
abstract class EntryModel with _$EntryModel {
  @JsonSerializable(explicitToJson: true)
  const factory EntryModel({
    required String id, // UUID: clave para la fusión inteligente
    required String logId,
    required DateTime occurredAt, // guárdala siempre con .toUtc()
    @Default('') String title,
    @Default('') String notesMd,
    @Default([]) List<String> tags,
    @Default({}) Map<String, dynamic> values, // { fieldId: valor }
    GeoPoint? location,
    @Default([]) List<AttachmentModel> attachments,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _EntryModel;

  factory EntryModel.fromJson(Map<String, dynamic> json) =>
      _$EntryModelFromJson(json);
}