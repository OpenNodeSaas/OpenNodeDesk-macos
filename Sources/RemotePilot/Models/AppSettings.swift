import Foundation
import SwiftUI

enum ThemeMode: String, Codable, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return L("跟随系统")
        case .light: return L("浅色")
        case .dark: return L("深色")
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case zh
    case zhTW = "zh-TW"
    case en
    case ja
    case ko
    case de
    case fr
    case es
    case pt
    case ru
    case th
    case id
    case vi

    var id: String { rawValue }

    /// 语言自称：菜单里始终以母语显示，避免用户在自己的语言下认不出选项
    var title: String {
        switch self {
        case .zh: return "简体中文"
        case .zhTW: return "繁體中文"
        case .en: return "English"
        case .ja: return "日本語"
        case .ko: return "한국어"
        case .de: return "Deutsch"
        case .fr: return "Français"
        case .es: return "Español"
        case .pt: return "Português"
        case .ru: return "Русский"
        case .th: return "ไทย"
        case .id: return "Bahasa Indonesia"
        case .vi: return "Tiếng Việt"
        }
    }

    /// 侧边栏按钮上的短标识（宽度固定 28pt，取 1–2 字符）
    var shortLabel: String {
        switch self {
        case .zh: return "中"
        case .zhTW: return "繁"
        case .en: return "EN"
        case .ja: return "日"
        case .ko: return "한"
        case .de: return "DE"
        case .fr: return "FR"
        case .es: return "ES"
        case .pt: return "PT"
        case .ru: return "RU"
        case .th: return "TH"
        case .id: return "ID"
        case .vi: return "VI"
        }
    }
}

enum ViewMode: String, Codable, CaseIterable, Identifiable {
    case table
    case grid

    var id: String { rawValue }

    var title: String {
        switch self {
        case .table: return L("表格")
        case .grid: return L("宫格")
        }
    }
}

/// 列表字号（列设置浮层）
enum ListFontSize: String, Codable, CaseIterable, Identifiable {
    case small
    case medium
    case large

    var id: String { rawValue }

    var title: String {
        switch self {
        case .small: return L("小")
        case .medium: return L("中")
        case .large: return L("大")
        }
    }

    var points: CGFloat {
        switch self {
        case .small: return 11
        case .medium: return 12
        case .large: return 13
        }
    }

    var rowHeight: CGFloat {
        switch self {
        case .small: return 38
        case .medium: return 42
        case .large: return 46
        }
    }
}

/// SSH 终端配色方案（设置页预览色块即时跟随）
enum SSHColorScheme: String, Codable, CaseIterable, Identifiable {
    case dark
    case green
    case light

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dark: return L("深色")
        case .green: return L("绿色")
        case .light: return L("浅色")
        }
    }

    /// 终端背景 / 前景色（以 sRGB 分量表达，便于 SwiftUI 与 AppKit 共用）
    var background: (r: CGFloat, g: CGFloat, b: CGFloat) {
        switch self {
        case .dark: return (0.10, 0.10, 0.10)
        case .green: return (0.02, 0.08, 0.03)
        case .light: return (0.99, 0.99, 0.99)
        }
    }

    var foreground: (r: CGFloat, g: CGFloat, b: CGFloat) {
        switch self {
        case .dark: return (0.93, 0.93, 0.93)
        case .green: return (0.42, 0.94, 0.45)
        case .light: return (0.12, 0.12, 0.12)
        }
    }
}

/// 全局设置（随资产一同持久化）
struct AppSettings: Codable {
    var theme: ThemeMode = .system
    var language: AppLanguage = .zh
    var viewMode: ViewMode = .table

    // 第二层命令栏：作用于「下一次连接」
    var windowMode: WindowMode = .windowed
    var redirects = RedirectionOptions()
    var colorDepth: ColorDepth = .bpp24

    // 右侧详情面板
    /// 自动探测间隔（秒）；0 = 关闭。默认关闭：只有用户手动探测才发起 TCP 连接，
    /// 避免启动 / 唤醒瞬间的批量短连接被目标视作扫描源，导致本机 IP 被拉黑
    var probeInterval: Int = AppSettings.probeDefaultInterval
    var rememberPassword: Bool = true   // macOS：由系统钥匙串保存

    // 承载客户端（帮助手册中配置）
    var rdpClientPath: String = ""
    var rdpClientArgs: String = ""
    var vncClientPath: String = ""
    var vncClientArgs: String = "{host}::{display}"
    var sshExtraArgs: String = ""

    // 分辨率快速配置
    var displayWidth: Int = 1920
    var displayHeight: Int = 1080

    // SSH 终端外观（设置页）
    var sshTerminalFontSize: Int = 13
    var sshColorScheme: SSHColorScheme = .dark
    /// SSH 以独立窗口打开（不再占用工作台标签与分屏）
    var sshUsesIndependentWindow: Bool = false

    // 资产表格列设置
    var hiddenColumns: Set<String> = []
    var columnOrder: [String] = AssetColumn.allCases.map(\.rawValue)
    var listFontSize: ListFontSize = .medium
    /// 用户拖拽表头后的列宽（键为 AssetColumn.rawValue）；缺失表示用列默认宽
    var columnWidths: [String: Double] = [:]

    // 云端同步
    var syncEndpoint: String = ""
    var syncToken: String = ""

    // 导航/面板状态
    var sidebarCollapsed: Bool = false
    var inspectorShown: Bool = false

    // 保护口令（自动锁定）：口令与恢复口令均只保存盐 + PBKDF2 哈希
    var protectionEnabled: Bool = false
    var protectionIdleMinutes: Int = 10
    var protectionSalt: String = ""
    var protectionHash: String = ""
    var protectionRecoverySalt: String = ""
    var protectionRecoveryHash: String = ""
    /// 口令与恢复口令连续输错达上限后是否自动清空本地数据（默认关闭：仅提供手动清空入口）
    var protectionAutoWipe: Bool = false

    static let defaultRDPArgs = ""
    static let defaultVNCArgs = "{host}::{display}"
    /// SSH 窗口大小兜底值（资产与模板均未设置时）
    static let defaultSSHWindowWidth = 1000
    static let defaultSSHWindowHeight = 640
    /// 空闲锁定时长可选档位（分钟）
    static let protectionIdleOptions = [1, 5, 10, 15, 30, 60]
    static let protectionDefaultIdleMinutes = 10
    /// 口令与恢复口令的最大尝试次数（固定值，锁定覆盖层与提示文案共用）
    static let protectionMaxAttempts = 5
    /// 自动探测：默认关闭（0，不做任何后台探测）；开启后最短间隔固定为 10 分钟（600 秒），
    /// 因为探测过密会被目标当作扫描源、导致本机 IP 被拉黑
    static let probeDefaultInterval = 0
    static let probeMinInterval = 600
    /// 探测间隔可选档位（秒）：关闭 / 10 分钟 / 30 分钟 / 1 小时 / 6 小时；详情面板与归一化共用
    static let probeIntervalOptions: [Int] = [0, 600, 1800, 3600, 21600]
    /// 自动探测的并发上限：同时发起的 TCP 连接数
    static let probeConcurrency = 4

    /// 归一化探测间隔：0 / 负数保持关闭，其余抬到最小间隔（10 分钟）以上
    static func normalizeProbeInterval(_ value: Int) -> Int {
        value <= 0 ? 0 : max(value, probeMinInterval)
    }

    enum CodingKeys: String, CodingKey {
        case theme, language, viewMode
        case windowMode, redirects, colorDepth
        case probeInterval, rememberPassword
        case rdpClientPath, rdpClientArgs, vncClientPath, vncClientArgs, sshExtraArgs
        case displayWidth, displayHeight
        case sshTerminalFontSize, sshColorScheme, sshUsesIndependentWindow
        case hiddenColumns, columnOrder, listFontSize, columnWidths
        case syncEndpoint, syncToken
        case sidebarCollapsed, inspectorShown
        case protectionEnabled, protectionIdleMinutes
        case protectionSalt, protectionHash
        case protectionRecoverySalt, protectionRecoveryHash
        case protectionAutoWipe
    }
}

extension AppSettings {
    /// 逐字段 decodeIfPresent：旧配置文件缺字段时回落默认值，避免整份设置被重置
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let fallback = AppSettings()
        theme = try c.decodeIfPresent(ThemeMode.self, forKey: .theme) ?? fallback.theme
        language = try c.decodeIfPresent(AppLanguage.self, forKey: .language) ?? fallback.language
        viewMode = try c.decodeIfPresent(ViewMode.self, forKey: .viewMode) ?? fallback.viewMode
        windowMode = try c.decodeIfPresent(WindowMode.self, forKey: .windowMode) ?? fallback.windowMode
        redirects = try c.decodeIfPresent(RedirectionOptions.self, forKey: .redirects) ?? fallback.redirects
        colorDepth = try c.decodeIfPresent(ColorDepth.self, forKey: .colorDepth) ?? fallback.colorDepth
        probeInterval = AppSettings.normalizeProbeInterval(try c.decodeIfPresent(Int.self, forKey: .probeInterval) ?? fallback.probeInterval)
        rememberPassword = try c.decodeIfPresent(Bool.self, forKey: .rememberPassword) ?? fallback.rememberPassword
        rdpClientPath = try c.decodeIfPresent(String.self, forKey: .rdpClientPath) ?? fallback.rdpClientPath
        rdpClientArgs = try c.decodeIfPresent(String.self, forKey: .rdpClientArgs) ?? fallback.rdpClientArgs
        vncClientPath = try c.decodeIfPresent(String.self, forKey: .vncClientPath) ?? fallback.vncClientPath
        vncClientArgs = try c.decodeIfPresent(String.self, forKey: .vncClientArgs) ?? fallback.vncClientArgs
        sshExtraArgs = try c.decodeIfPresent(String.self, forKey: .sshExtraArgs) ?? fallback.sshExtraArgs
        displayWidth = try c.decodeIfPresent(Int.self, forKey: .displayWidth) ?? fallback.displayWidth
        displayHeight = try c.decodeIfPresent(Int.self, forKey: .displayHeight) ?? fallback.displayHeight
        sshTerminalFontSize = try c.decodeIfPresent(Int.self, forKey: .sshTerminalFontSize) ?? fallback.sshTerminalFontSize
        sshColorScheme = try c.decodeIfPresent(SSHColorScheme.self, forKey: .sshColorScheme) ?? fallback.sshColorScheme
        sshUsesIndependentWindow = try c.decodeIfPresent(Bool.self, forKey: .sshUsesIndependentWindow) ?? fallback.sshUsesIndependentWindow
        hiddenColumns = try c.decodeIfPresent(Set<String>.self, forKey: .hiddenColumns) ?? fallback.hiddenColumns
        columnOrder = try c.decodeIfPresent([String].self, forKey: .columnOrder) ?? fallback.columnOrder
        listFontSize = try c.decodeIfPresent(ListFontSize.self, forKey: .listFontSize) ?? fallback.listFontSize
        columnWidths = try c.decodeIfPresent([String: Double].self, forKey: .columnWidths) ?? fallback.columnWidths
        syncEndpoint = try c.decodeIfPresent(String.self, forKey: .syncEndpoint) ?? fallback.syncEndpoint
        syncToken = try c.decodeIfPresent(String.self, forKey: .syncToken) ?? fallback.syncToken
        sidebarCollapsed = try c.decodeIfPresent(Bool.self, forKey: .sidebarCollapsed) ?? fallback.sidebarCollapsed
        inspectorShown = try c.decodeIfPresent(Bool.self, forKey: .inspectorShown) ?? fallback.inspectorShown

        protectionEnabled = try c.decodeIfPresent(Bool.self, forKey: .protectionEnabled) ?? false
        protectionSalt = try c.decodeIfPresent(String.self, forKey: .protectionSalt) ?? ""
        protectionHash = try c.decodeIfPresent(String.self, forKey: .protectionHash) ?? ""
        protectionRecoverySalt = try c.decodeIfPresent(String.self, forKey: .protectionRecoverySalt) ?? ""
        protectionRecoveryHash = try c.decodeIfPresent(String.self, forKey: .protectionRecoveryHash) ?? ""
        protectionAutoWipe = try c.decodeIfPresent(Bool.self, forKey: .protectionAutoWipe) ?? false

        // 归一化：非法档位回落默认；启用但缺凭据时回落关闭（避免永远无法解锁）
        let minutes = try c.decodeIfPresent(Int.self, forKey: .protectionIdleMinutes) ?? AppSettings.protectionDefaultIdleMinutes
        protectionIdleMinutes = AppSettings.protectionIdleOptions.contains(minutes) ? minutes : AppSettings.protectionDefaultIdleMinutes
        if protectionEnabled && (protectionSalt.isEmpty || protectionHash.isEmpty) {
            protectionEnabled = false
        }
    }
}

extension AppSettings {
    /// 全部列的持久化顺序：先按用户顺序，再补齐新增列
    var allColumnsInOrder: [AssetColumn] {
        let known = columnOrder.compactMap { AssetColumn(rawValue: $0) }
        let missing = AssetColumn.allCases.filter { !columnOrder.contains($0.rawValue) }
        return known + missing
    }

    /// 实际渲染的列：必要的隐藏项被忽略
    var visibleColumns: [AssetColumn] {
        allColumnsInOrder.filter { !hiddenColumns.contains($0.rawValue) || $0.isRequired }
    }

    func isColumnHidden(_ column: AssetColumn) -> Bool {
        !column.isRequired && hiddenColumns.contains(column.rawValue)
    }

    mutating func setColumn(_ column: AssetColumn, hidden: Bool) {
        guard !column.isRequired else { return }
        if hidden { hiddenColumns.insert(column.rawValue) } else { hiddenColumns.remove(column.rawValue) }
    }

    /// 将列在顺序中上移 / 下移一位
    mutating func moveColumn(_ column: AssetColumn, up: Bool) {
        var order = allColumnsInOrder
        guard let index = order.firstIndex(of: column) else { return }
        let target = up ? index - 1 : index + 1
        guard order.indices.contains(target) else { return }
        order.swapAt(index, target)
        columnOrder = order.map(\.rawValue)
    }

    func canMoveColumn(_ column: AssetColumn, up: Bool) -> Bool {
        let order = allColumnsInOrder
        guard let index = order.firstIndex(of: column) else { return false }
        return order.indices.contains(up ? index - 1 : index + 1)
    }

    /// 列宽：用户拖拽值优先，否则用列默认宽；名称列无拖拽值时返回 0（表示保持弹性）
    func columnWidth(_ column: AssetColumn) -> CGFloat {
        if let stored = columnWidths[column.rawValue] {
            return min(max(CGFloat(stored), AssetColumn.minResizeWidth), AssetColumn.maxWidth)
        }
        return column.width ?? 0
    }

    mutating func setColumnWidth(_ width: CGFloat, for column: AssetColumn) {
        columnWidths[column.rawValue] = Double(min(max(width, AssetColumn.minResizeWidth), AssetColumn.maxWidth))
    }

    mutating func resetColumnWidths() {
        columnWidths.removeAll()
    }

    /// 已启用保护口令且持有所需凭据
    var hasProtectionCredential: Bool {
        protectionEnabled && !protectionSalt.isEmpty && !protectionHash.isEmpty
    }

    /// 存在可用的恢复口令凭据
    var hasRecoveryCredential: Bool {
        !protectionRecoverySalt.isEmpty && !protectionRecoveryHash.isEmpty
    }
}
