import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/features/settings/infrastructure/diagnostics_log_export.dart';

/// 诊断日志导出：把当前保留的日志写成文本文件并交给系统分享。
final diagnosticsLogActionsProvider = Provider<DiagnosticsLogActions>(
  (ref) => DiagnosticsLogActions(),
);

class DiagnosticsLogActions {
  /// 生成并交付一次；返回 false 表示当前没有可导出的日志。
  Future<bool> export() async {
    final entries = logger.logs;
    if (entries.isEmpty) return false;
    Directory? outputDirectory;
    try {
      // 每次导出独占目录，交付结束后统一回收，失败时也清理残片。
      outputDirectory = await (await getTemporaryDirectory()).createTemp(
        'diagnostics-log-',
      );
      final exportedAt = DateTime.now();
      final file = File(
        '${outputDirectory.path}/${diagnosticsLogFileName(exportedAt)}',
      );
      await file.writeAsString(
        buildDiagnosticsLogText(entries: entries, exportedAt: exportedAt),
        flush: true,
      );
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
      return true;
    } catch (error, stackTrace) {
      logger.error(
        'DiagnosticsLog',
        '导出诊断日志失败',
        safeErrorSummary(error),
        stackTrace,
      );
      rethrow;
    } finally {
      try {
        if (outputDirectory != null && await outputDirectory.exists()) {
          await outputDirectory.delete(recursive: true);
        }
      } catch (error, stackTrace) {
        logger.error(
          'DiagnosticsLog',
          '清理诊断日志临时目录失败',
          safeErrorSummary(error),
          stackTrace,
        );
      }
    }
  }
}
