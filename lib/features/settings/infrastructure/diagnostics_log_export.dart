import 'package:sesame_notes/core/environment/app_environment.dart';
import 'package:sesame_notes/core/logging/logger_service.dart';

/// 诊断日志文本：导出环境与全部日志条目，内容已由日志层脱敏。
///
/// 只导出日志本身与构建环境，不附加账号、设备或任何凭证信息。
String buildDiagnosticsLogText({
  required List<LogEntry> entries,
  required DateTime exportedAt,
  String environment = AppEnvironment.name,
}) {
  final buffer = StringBuffer()
    ..writeln('sesame-notes diagnostics')
    ..writeln('exported_at=${exportedAt.toUtc().toIso8601String()}')
    ..writeln('environment=$environment')
    ..writeln('entries=${entries.length}')
    ..writeln('---');
  for (final entry in entries) {
    buffer.writeln(entry.toFormattedString());
  }
  return buffer.toString();
}

/// 诊断日志文件名：只用导出时间戳，不含账号或设备信息。
String diagnosticsLogFileName(DateTime exportedAt) {
  String two(int value) => value.toString().padLeft(2, '0');
  final stamp =
      '${exportedAt.year}${two(exportedAt.month)}${two(exportedAt.day)}'
      '-${two(exportedAt.hour)}${two(exportedAt.minute)}${two(exportedAt.second)}';
  return 'sesame-notes-logs-$stamp.txt';
}
