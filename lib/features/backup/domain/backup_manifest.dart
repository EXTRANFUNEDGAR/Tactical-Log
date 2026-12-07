// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_manifest.freezed.dart';
part 'backup_manifest.g.dart';

@freezed
abstract class ManifestLog with _$ManifestLog {
  const factory ManifestLog({
    required String id, // UUID de la bitácora
    required String name,
    @Default(0) int entryCount,
    @Default(0) int mediaBytes,
  }) = _ManifestLog;

  factory ManifestLog.fromJson(Map<String, dynamic> json) =>
      _$ManifestLogFromJson(json);
}

@freezed
abstract class BackupManifest with _$BackupManifest {
  @JsonSerializable(explicitToJson: true)
  const factory BackupManifest({
    required int formatVersion, // versión del paquete .zip
    required int schemaVersion, // versión del esquema de BD
    required DateTime createdAt,
    required String deviceName,
    required String appVersion,
    @Default([]) List<ManifestLog> logs,
  }) = _BackupManifest;

  factory BackupManifest.fromJson(Map<String, dynamic> json) =>
      _$BackupManifestFromJson(json);
}