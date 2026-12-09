import 'package:flutter_test/flutter_test.dart';

import 'package:sesame_notes/core/logging/logger_service.dart';
import 'package:sesame_notes/features/settings/infrastructure/diagnostics_log_export.dart';

void main() {
  test('导出文本包含环境、条数与全部日志条目', () {
    final text = buildDiagnosticsLogText(
      entries: [
        LogEntry(
          timestamp: DateTime.utc(2026, 12, 9, 3, 15),
          level: LogLevel.error,
          platform: LogPlatform.flutter,
          tag: 'AuthRefresh',
          message: '认证失效，请重新登录 | code=INVALID_REFRESH_TOKEN',
        ),
      ],
      exportedAt: DateTime.utc(2026, 12, 9, 4, 0),
      environment: 'prod',
    );

    expect(text, startsWith('sesame-notes diagnostics'));
    expect(text, contains('exported_at=2026-12-09T04:00:00.000Z'));
    expect(text, contains('environment=prod'));
    expect(text, contains('entries=1'));
    expect(text, contains('AuthRefresh'));
    expect(text, contains('INVALID_REFRESH_TOKEN'));
  });

  test('空日志也能生成只有表头的文本', () {
    final text = buildDiagnosticsLogText(
      entries: const [],
      exportedAt: DateTime.utc(2026, 12, 9, 4, 0),
      environment: 'test',
    );
    expect(text, contains('entries=0'));
  });

  test('文件名只使用导出时间，不含账号或设备信息', () {
    expect(
      diagnosticsLogFileName(DateTime(2026, 12, 9, 15, 4, 5)),
      'sesame-notes-logs-20261209-150405.txt',
    );
  });
}
