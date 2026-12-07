/// 当前客户端能力级别；服务端据此投影与合并当前客户端无法识别的未来字段。
const currentClientLevel = 1;

/// 能力级别请求头名称，由全局 API 客户端统一注入。
const clientLevelHeader = 'x-sesame-client-level';
