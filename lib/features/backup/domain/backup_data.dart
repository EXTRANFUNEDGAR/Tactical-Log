import '../../entries/domain/entry_model.dart';
import '../../logs/domain/log_model.dart';

class BackupData {
  const BackupData({required this.logs, required this.entries});

  final List<LogModel> logs;
  final List<EntryModel> entries;

  Map<String, dynamic> toJson() => {
        'logs': logs.map((e) => e.toJson()).toList(),
        'entries': entries.map((e) => e.toJson()).toList(),
      };

  factory BackupData.fromJson(Map<String, dynamic> json) => BackupData(
        logs: (json['logs'] as List)
            .map((e) => LogModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        entries: (json['entries'] as List)
            .map((e) => EntryModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}