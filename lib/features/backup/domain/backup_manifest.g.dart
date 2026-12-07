// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_manifest.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ManifestLog _$ManifestLogFromJson(Map<String, dynamic> json) => _ManifestLog(
  id: json['id'] as String,
  name: json['name'] as String,
  entryCount: (json['entryCount'] as num?)?.toInt() ?? 0,
  mediaBytes: (json['mediaBytes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ManifestLogToJson(_ManifestLog instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'entryCount': instance.entryCount,
      'mediaBytes': instance.mediaBytes,
    };

_BackupManifest _$BackupManifestFromJson(Map<String, dynamic> json) =>
    _BackupManifest(
      formatVersion: (json['formatVersion'] as num).toInt(),
      schemaVersion: (json['schemaVersion'] as num).toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      deviceName: json['deviceName'] as String,
      appVersion: json['appVersion'] as String,
      logs:
          (json['logs'] as List<dynamic>?)
              ?.map((e) => ManifestLog.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$BackupManifestToJson(_BackupManifest instance) =>
    <String, dynamic>{
      'formatVersion': instance.formatVersion,
      'schemaVersion': instance.schemaVersion,
      'createdAt': instance.createdAt.toIso8601String(),
      'deviceName': instance.deviceName,
      'appVersion': instance.appVersion,
      'logs': instance.logs.map((e) => e.toJson()).toList(),
    };
