import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var showSaved = false
    @State private var testRunning = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("https://api.qnaigc.com/v1", text: $settings.baseURL)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                    TextField("deepseek/deepseek-v4.1-flash-1214", text: $settings.model)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("粘贴你的 API Key", text: $settings.apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Toggle("尝试关闭模型思考模式", isOn: $settings.disableThinking)
                    Text("默认使用七牛云兼容接口。也可以填写其他 OpenAI 兼容服务的 API 地址、模型 ID 和 Key。API Key 保存在 iPhone 钥匙串，不会写进脚本文档。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("大模型接口")
                }

                Section {
                    Button {
                        let ok = settings.saveKey()
                        alertTitle = ok ? "设置已保存" : "保存失败"
                        alertMessage = ok ? "API Key 已保存到 iPhone 钥匙串。" : "无法写入钥匙串，请重试。"
                        showAlert = true
                    } label: {
                        Label("保存接口设置", systemImage: "lock.shield")
                    }
                    .fontWeight(.semibold)

                    Button {
                        Task { await testConnection() }
                    } label: {
                        HStack {
                            if testRunning { ProgressView() }
                            Label("测试模型连接", systemImage: "network")
                        }
                    }
                    .disabled(testRunning)
                } header: {
                    Text("连接测试")
                }

                Section {
                    Label("脚本本地保存", systemImage: "internaldrive")
                    Text("脚本会保存到本机 App 文稿目录。可在脚本详情页使用系统分享菜单，导出 .md 文件或发送到其他应用。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Label("API Key 安全", systemImage: "key.horizontal")
                    Text("请勿将 API Key 截图或发送给他人。若密钥曾公开，应在服务商控制台撤销并重新生成。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("隐私与存储")
                }

                Section {
                    HStack {
                        Text("应用名称")
                        Spacer()
                        Text("金咕咕炸鸡短视频工作台")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("关于")
                }
            }
            .navigationTitle("设置")
            .alert(alertTitle, isPresented: $showAlert) {
                Button("知道了", role: .cancel) { }
            } message: { Text(alertMessage) }
        }
    }

    @MainActor
    private func testConnection() async {
        guard settings.saveKey() else {
            alertTitle = "API Key 保存失败"
            alertMessage = "请重新填写 API Key。"
            showAlert = true
            return
        }
        testRunning = true
        defer { testRunning = false }
        do {
            let text = try await OpenAICompatibleClient.generate(
                prompt: "请只回复四个字：接口正常",
                baseURL: settings.baseURL,
                model: settings.model,
                apiKey: settings.apiKey,
                disableThinking: settings.disableThinking
            )
            alertTitle = "连接成功"
            alertMessage = "模型已正常返回内容：\n\(text)"
        } catch {
            alertTitle = "连接失败"
            alertMessage = error.localizedDescription
        }
        showAlert = true
    }
}
