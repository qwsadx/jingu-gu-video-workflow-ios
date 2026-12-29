
import Foundation
import Security
import SwiftUI

// MARK: - Brand and workflow options

enum ProductionMode: String, CaseIterable, Identifiable, Codable {
    case real = "真人实拍"
    case ai = "AI生成"

    var id: String { rawValue }
}

enum MarketingFocus: String, CaseIterable, Identifiable, Codable {
    case random = "随机创意"
    case story = "剧情故事类"
    case ingredients = "食材与制作展示类"
    case product = "产品口味种草类"
    case store = "门店宣传引流类"
    case philosophy = "品牌经营理念类"
    case franchise = "加盟招商宣传类"
    case behindScenes = "员工日常与幕后类"

    var id: String { rawValue }
}

enum VideoDuration: String, CaseIterable, Identifiable, Codable {
    case short = "15—20秒"
    case medium = "30—45秒"
    case oneMinute = "60秒"
    case ninety = "90秒"

    var id: String { rawValue }
}

enum PublishingPlatform: String, CaseIterable, Identifiable, Codable {
    case douyin = "抖音"
    case wechat = "视频号"
    case xiaohongshu = "小红书"
    case all = "多平台通用"

    var id: String { rawValue }
}

enum VideoStyle: String, CaseIterable, Identifiable, Codable {
    case story = "有剧情、有记忆点"
    case daily = "真实接地气、生活化"
    case funny = "搞笑、反转、幽默"
    case cinematic = "电影感、精致商业广告"
    case owner = "老板出镜、真实讲述"
    case food = "美食治愈、食欲冲击"

    var id: String { rawValue }
}

// MARK: - Script record

struct ScriptRecord: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var createdAt: Date
    var mode: ProductionMode
    var focus: MarketingFocus
    var duration: VideoDuration
    var platform: PublishingPlatform
    var markdown: String
    var fileName: String

    init(
        title: String,
        mode: ProductionMode,
        focus: MarketingFocus,
        duration: VideoDuration,
        platform: PublishingPlatform,
        markdown: String
    ) {
        self.id = UUID()
        self.title = title
        self.createdAt = Date()
        self.mode = mode
        self.focus = focus
        self.duration = duration
        self.platform = platform
        self.markdown = markdown

        let stamp = ISO8601DateFormatter()
            .string(from: Date())
            .replacingOccurrences(of: ":", with: "-")

        self.fileName = "金咕咕短视频脚本_\(stamp).md"
    }

    var dateText: String {
        Self.dateFormatter.string(from: createdAt)
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        return formatter
    }()
}

// MARK: - Secure API key storage

enum KeychainStore {
    private static let service = "com.jingugu.video-workflow"
    private static let account = "llm-api-key"

    static func read() -> String {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: CFTypeRef?
        let status = SecItemCopyMatching(
            query as CFDictionary,
            &result
        )

        guard status == errSecSuccess,
              let data = result as? Data else {
            return ""
        }

        return String(data: data, encoding: .utf8) ?? ""
    }

    @discardableResult
    static func save(_ value: String) -> Bool {
        let data = Data(value.utf8)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let attributes: [String: Any] = [
            kSecValueData as String: data
        ]

        let updateStatus = SecItemUpdate(
            query as CFDictionary,
            attributes as CFDictionary
        )

        if updateStatus == errSecSuccess {
            return true
        }

        if updateStatus == errSecItemNotFound {
            var insert = query

            insert[kSecValueData as String] = data
            insert[kSecAttrAccessible as String] =
                kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

            return SecItemAdd(insert as CFDictionary, nil) == errSecSuccess
        }

        return false
    }

    static func delete() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Settings

@MainActor
final class AppSettings: ObservableObject {
    @Published var baseURL: String {
        didSet {
            UserDefaults.standard.set(baseURL, forKey: "apiBaseURL")
        }
    }

    @Published var model: String {
        didSet {
            UserDefaults.standard.set(model, forKey: "apiModel")
        }
    }

    @Published var apiKey: String

    @Published var disableThinking: Bool {
        didSet {
            UserDefaults.standard.set(
                disableThinking,
                forKey: "disableThinking"
            )
        }
    }

    init() {
        self.baseURL = UserDefaults.standard.string(
            forKey: "apiBaseURL"
        ) ?? "https://api.qnaigc.com/v1"

        self.model = UserDefaults.standard.string(
            forKey: "apiModel"
        ) ?? "deepseek/deepseek-v4.1-flash-1214"

        self.apiKey = KeychainStore.read()

        self.disableThinking = UserDefaults.standard.object(
            forKey: "disableThinking"
        ) as? Bool ?? true
    }

    @discardableResult
    func saveKey() -> Bool {
        let key = apiKey.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        // 不允许空输入覆盖或删除原有密钥
        guard !key.isEmpty else {
            return false
        }

        return KeychainStore.save(key)
    }
}

// MARK: - Local script history

@MainActor
final class ScriptStore: ObservableObject {
    @Published private(set) var records: [ScriptRecord] = []

    private let folderName = "金咕咕炸鸡短视频脚本"

    init() {
        load()
    }

    private var folderURL: URL {
        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]

        return documents.appendingPathComponent(
            folderName,
            isDirectory: true
        )
    }

    private var indexURL: URL {
        folderURL.appendingPathComponent("history.json")
    }

    func load() {
        do {
            try FileManager.default.createDirectory(
                at: folderURL,
                withIntermediateDirectories: true
            )

            let data = try Data(contentsOf: indexURL)

            records = try JSONDecoder().decode(
                [ScriptRecord].self,
                from: data
            )
        } catch {
            records = []
        }

        records.sort {
            $0.createdAt > $1.createdAt
        }
    }

    func add(_ record: ScriptRecord) throws {
        try FileManager.default.createDirectory(
            at: folderURL,
            withIntermediateDirectories: true
        )

        let fileURL = folderURL.appendingPathComponent(
            record.fileName
        )

        try Data(record.markdown.utf8).write(
            to: fileURL,
            options: .atomic
        )

        records.insert(record, at: 0)

        if records.count > 100 {
            records = Array(records.prefix(100))
        }

        try persistIndex()
    }

    func markdownURL(for record: ScriptRecord) -> URL? {
        let url = folderURL.appendingPathComponent(
            record.fileName
        )

        if FileManager.default.fileExists(atPath: url.path) {
            return url
        }

        do {
            try FileManager.default.createDirectory(
                at: folderURL,
                withIntermediateDirectories: true
            )

            try Data(record.markdown.utf8).write(
                to: url,
                options: .atomic
            )

            return url
        } catch {
            return nil
        }
    }

    func delete(_ record: ScriptRecord) {
        if let url = markdownURL(for: record) {
            try? FileManager.default.removeItem(at: url)
        }

        records.removeAll {
            $0.id == record.id
        }

        try? persistIndex()
    }

    func deleteAll() {
        for record in records {
            let url = folderURL.appendingPathComponent(
                record.fileName
            )

            try? FileManager.default.removeItem(at: url)
        }

        records = []

        try? persistIndex()
    }

    private func persistIndex() throws {
        let encoder = JSONEncoder()

        encoder.outputFormatting = [
            .prettyPrinted,
            .sortedKeys
        ]

        let data = try encoder.encode(records)

        try data.write(
            to: indexURL,
            options: .atomic
        )
    }
}

// MARK: - Prompt construction

enum PromptBuilder {
    static func build(
        mode: ProductionMode,
        focus: MarketingFocus,
        duration: VideoDuration,
        platform: PublishingPlatform,
        style: VideoStyle,
        extra: String
    ) -> String {

        let modeInstruction: String

        if mode == .real {
            modeInstruction = """
            真人实拍模式：提供演员人数与角色、拍摄场地、道具、逐镜头时间、景别、机位、运镜、演员动作、完整台词、屏幕字幕、现场收音、剪辑转场和低成本拍摄替代方案。脚本必须能由普通小餐饮门店直接执行。
            """
        } else {
            modeInstruction = """
            AI视频生成模式：提供统一的人物/吉祥物/场景设定，每个镜头分别给出可直接粘贴到AI视频工具的中文提示词（主体、动作、环境、光线、构图、镜头运动、风格、时长），并给出负面提示词、配音文案、后期字幕和素材衔接方案。品牌LOGO、菜单文字和复杂中文不要让视频模型直接生成，建议后期叠加真实素材。
            """
        }

        let focusInstruction = focus == .random
            ? "请自行选择一个适合当前餐饮品牌、与常见炸鸡硬广不同的创意角度。"
            : "本次重点方向为：\(focus.rawValue)。"

        return """
        请为「金咕咕炸鸡」创作一条全新、具体、可执行的餐饮营销短视频脚本，并严格输出结构清晰的 Markdown 文档。

        ## 品牌事实与产品资料
        - 品牌：金咕咕炸鸡；视觉识别：用户提供的皇冠小鸡 LOGO。
        - 产品系列：韩式炸鸡、中式炸鸡。
        - 韩式口味：芝芝BHC炸鸡、蜂蜜芥末、琥珀甜辣、海盐柠檬、酸奶芝士、酱油蒜香、小辣鸡、山葵芥末、黄油芝士、芝士奶香、蜂蜜蛋黄、葱鸡、雪花芝士。
        - 中式口味：原味、孜然、辣椒、甘梅、蒜香。
        - 经营理念：鲜鸡、每日现腌、中草药腌制、不卖冷冻货、不卖隔夜货。品牌不使用“现点现炸”作为宣传表述。
        - 发展规划：先做好直营门店，再逐步发展加盟。不要将规划描述成已经实现的规模。

        ## 营销与真实性要求
        1. 创作目的：获取本地顾客关注、提升到店意愿、建立品牌记忆；适合时再自然介绍品牌发展或加盟。
        2. 开头3秒必须有钩子：悬念、反差、生活痛点、人物冲突、提问或强食欲画面任选其一。
        3. 剧情必须有起因、发展、转折/高潮和自然收尾；产品展示必须讲清画面要拍什么，而非只有形容词。
        4. 不要编造价格、销量、顾客评价、门店数量、加盟费、投资回报、检测认证、供应链来源等未提供事实。
        5. 不要承诺加盟收益、回本时间或经营成功。加盟内容应表达品牌规划、产品结构、标准化思路和合作沟通邀请。
        6. 避免空洞口号、流水账和强行推销；每次重新设计主题、人物关系、开场方式和镜头组织，避免重复套路。
        7. 口语自然，适合短视频，不使用过度夸张或无法证实的食品功效描述。

        ## 本次创作配置
        - 制作方式：\(mode.rawValue)
        - 营销方向：\(focus.rawValue)
        - 视频时长：\(duration.rawValue)
        - 发布平台：\(platform.rawValue)
        - 视频风格：\(style.rawValue)
        - 补充要求：\(extra.isEmpty ? "无" : extra)
        - 执行要求：\(modeInstruction)
        - 创意方向：\(focusInstruction)

        ## Markdown 输出格式（必须遵守）
        # 金咕咕炸鸡｜短视频脚本：《创意标题》
        > 一句话概念 / 目标受众 / 核心营销目标 / 建议时长

        ## 01. 创意概述
        说明创意差异点、观众为什么愿意看完、品牌如何自然出现。

        ## 02. 人物与场景
        列出角色、地点、道具、服装或视觉设定。

        ## 03. 开场钩子（前3秒）
        写清第一画面、第一句台词或声音设计。

        ## 04. 逐镜头执行脚本
        每个镜头使用独立小节，不要使用宽表格。每镜头必须包含：
        ### 镜头1｜时间范围｜镜头目的
        - 画面：
        - 景别与运镜：
        - 人物动作：
        - 台词/旁白：
        - 屏幕字幕：
        - 音效/音乐：
        - 拍摄或生成提示：
        按此格式写完全部镜头。

        ## 05. 完整口播台词
        按实际播放顺序给出连续可读的台词；无口播时明确说明。

        ## 06. 制作执行方案
        真人实拍：拍摄顺序、机位、道具、现场收音、补拍清单。
        AI生成：统一角色设定、逐镜头提示词、负面提示词、配音和后期合成建议。

        ## 07. 剪辑与包装
        节奏、转场、字幕规范、封面画面、品牌LOGO出现位置。

        ## 08. 发布文案
        - 标题备选：3条
        - 发布正文：1份
        - 话题标签：5—8个
        - 评论区互动引导：1条
        - 封面文字：1条

        ## 09. 拍摄检查清单
        用 Markdown 复选框列出开拍前和发布前检查项。

        ## 10. 真实性核对
        列明脚本使用了哪些已知品牌事实；任何需要门店补充确认的内容标注为“拍摄前确认”，不要自行补全。

        请直接给出完整 Markdown 正文，不要解释创作过程，不要输出 JSON，不要使用大宽表格。
        """
    }
}

// MARK: - API client

enum APIError: LocalizedError {
    case invalidURL
    case missingKey
    case http(Int, String)
    case emptyContent(String)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "API 地址无效。请在设置中检查接口地址。"

        case .missingKey:
            return "还没有填写 API Key。请先进入“设置”填写并保存。"

        case .http(let code, let message):
            return "接口返回 HTTP \(code)：\n\(message)"

        case .emptyContent(let detail):
            return "模型没有返回可用的脚本文本。\n\(detail)"

        case .invalidResponse:
            return "接口返回格式无法识别，请检查模型或接口兼容性。"
        }
    }
}

struct OpenAICompatibleClient {
    static func generate(
        prompt: String,
        baseURL: String,
        model: String,
        apiKey: String,
        disableThinking: Bool
    ) async throws -> String {

        guard !apiKey.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty else {
            throw APIError.missingKey
        }

        let endpoint = try makeEndpoint(baseURL)

        let systemPrompt = """
        你是金咕咕炸鸡的短视频创意总监、餐饮品牌营销策划和短视频导演。你擅长输出结构清晰、可执行的中文 Markdown 脚本。严格遵守用户给出的品牌事实，不得编造经营数据。
        """

        var payload: [String: Any] = [
            "model": model,
            "messages": [
                [
                    "role": "system",
                    "content": systemPrompt
                ],
                [
                    "role": "user",
                    "content": prompt
                ]
            ],
            "max_tokens": 5000,
            "stream": false
        ]

        if disableThinking {
            payload["thinking"] = [
                "type": "disabled"
            ]
        }

        var (data, http) = try await send(
            payload: payload,
            endpoint: endpoint,
            apiKey: apiKey
        )

        if http.statusCode == 400 && disableThinking {
            let firstError = (
                String(data: data, encoding: .utf8) ?? ""
            ).lowercased()

            if firstError.contains("thinking")
                || firstError.contains("unknown parameter")
                || firstError.contains("unsupported parameter") {

                payload.removeValue(forKey: "thinking")

                (data, http) = try await send(
                    payload: payload,
                    endpoint: endpoint,
                    apiKey: apiKey
                )
            }
        }

        if !(200...299).contains(http.statusCode) {
            let body = String(
                data: data,
                encoding: .utf8
            ) ?? "无法读取错误详情"

            throw APIError.http(
                http.statusCode,
                body
            )
        }

        guard
            let object = try? JSONSerialization.jsonObject(
                with: data
            ) as? [String: Any],
            let choices = object["choices"] as? [[String: Any]],
            let first = choices.first,
            let message = first["message"] as? [String: Any]
        else {
            throw APIError.invalidResponse
        }

        let content = extractText(message["content"])

        if let text = content,
           !text.trimmingCharacters(
                in: .whitespacesAndNewlines
           ).isEmpty {

            return normalizeMarkdown(text)
        }

        let reasoning = extractText(
            message["reasoning_content"]
        )

        let finish = first["finish_reason"] as? String ?? "未知"

        throw APIError.emptyContent(
            "finish_reason：\(finish)\ncontent：空\nreasoning_content：\(String(reasoning?.prefix(500) ?? Substring("无")))"
        )
    }

    private static func send(
        payload: [String: Any],
        endpoint: URL,
        apiKey: String
    ) async throws -> (Data, HTTPURLResponse) {

        var request = URLRequest(url: endpoint)

        request.httpMethod = "POST"
        request.timeoutInterval = 180

        request.setValue(
            "Bearer \(apiKey)",
            forHTTPHeaderField: "Authorization"
        )

        request.setValue(
            "application/json; charset=utf-8",
            forHTTPHeaderField: "Content-Type"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        request.httpBody = try JSONSerialization.data(
            withJSONObject: payload,
            options: [.fragmentsAllowed]
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        return (data, http)
    }

    private static func makeEndpoint(_ raw: String) throws -> URL {
        var text = raw.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        while text.hasSuffix("/") {
            text.removeLast()
        }

        if text.hasSuffix("/chat/completions") {
            guard let url = URL(string: text) else {
                throw APIError.invalidURL
            }

            return url
        }

        guard let url = URL(
            string: text + "/chat/completions"
        ) else {
            throw APIError.invalidURL
        }

        return url
    }

    private static func extractText(_ value: Any?) -> String? {
        if let string = value as? String {
            return string
        }

        if let parts = value as? [[String: Any]] {
            return parts.compactMap { part -> String? in
                if let text = part["text"] as? String {
                    return text
                }

                if let content = part["content"] as? String {
                    return content
                }

                return nil
            }.joined(separator: "\n")
        }

        return nil
    }

    private static func normalizeMarkdown(_ text: String) -> String {
        let cleaned = text.replacingOccurrences(
            of: "\r\n",
            with: "\n"
        )

        return cleaned.trimmingCharacters(
            in: .whitespacesAndNewlines
        ) + "\n"
    }
}

// MARK: - Shared formatting helpers

enum BrandStyle {
    static let ink = Color(
        red: 0.20,
        green: 0.13,
        blue: 0.09
    )

    static let gold = Color(
        red: 0.83,
        green: 0.59,
        blue: 0.19
    )

    static let cream = Color(
        red: 0.99,
        green: 0.96,
        blue: 0.88
    )

    static let pale = Color(
        red: 1.00,
        green: 0.985,
        blue: 0.95
    )

    static let red = Color(
        red: 0.78,
        green: 0.20,
        blue: 0.13
    )
}
