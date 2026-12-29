
import SwiftUI
import UIKit

struct CreateScriptView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: ScriptStore

    @State private var mode: ProductionMode = .real
    @State private var focus: MarketingFocus = .random
    @State private var duration: VideoDuration = .medium
    @State private var platform: PublishingPlatform = .douyin
    @State private var style: VideoStyle = .story
    @State private var extra = ""
    @State private var isGenerating = false
    @State private var generatedRecord: ScriptRecord?
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var contentWidth: CGFloat {
        horizontalSizeClass == .regular ? 680 : .infinity
    }

    private var horizontalPadding: CGFloat {
        horizontalSizeClass == .regular ? 28 : 16
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 18) {
                        brandHeader
                        configurationCard
                        extraCard
                        generateButton

                        Text("每次生成都会创建一份独立的 Markdown 文档，并保存到本机脚本库。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 12)
                    }
                    .frame(maxWidth: contentWidth)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                    .frame(minHeight: geometry.size.height, alignment: .top)
                }
                .scrollIndicators(.visible)
                .background(BrandStyle.cream.ignoresSafeArea())
            }
            .navigationTitle("短视频工作台")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $generatedRecord) { record in
                NavigationStack {
                    ScriptDetailView(record: record)
                }
            }
            .alert(alertTitle, isPresented: $showAlert) {
                Button("知道了", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }

    private var brandHeader: some View {
        HStack(spacing: 14) {
            Image("BrandLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 76, height: 76)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(BrandStyle.gold.opacity(0.35), lineWidth: 1)
                }

            VStack(alignment: .leading, spacing: 5) {
                Text("金咕咕炸鸡")
                    .font(.system(size: 23, weight: .heavy, design: .rounded))
                    .foregroundStyle(BrandStyle.ink)
                    .minimumScaleFactor(0.85)
                    .lineLimit(1)

                Text("短视频营销工作台")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(BrandStyle.gold)

                Text("真人拍摄 · AI创作 · Markdown脚本")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(BrandStyle.pale)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(BrandStyle.gold.opacity(0.22), lineWidth: 1)
        }
    }

    private var configurationCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            cardTitle("创作设置", subtitle: "选择本次视频的制作方向")

            PickerCard(title: "制作方式", icon: "camera.aperture") {
                Picker("制作方式", selection: $mode) {
                    ForEach(ProductionMode.allCases) { value in
                        Text(value.rawValue).tag(value)
                    }
                }
                .pickerStyle(.segmented)
            }

            PickerCard(title: "营销方向", icon: "target") {
                Picker("营销方向", selection: $focus) {
                    ForEach(MarketingFocus.allCases) { value in
                        Text(value.rawValue).tag(value)
                    }
                }
                .pickerStyle(.menu)
                .tint(BrandStyle.ink)
            }

            PickerCard(title: "视频时长", icon: "timer") {
                Picker("视频时长", selection: $duration) {
                    ForEach(VideoDuration.allCases) { value in
                        Text(value.rawValue).tag(value)
                    }
                }
                .pickerStyle(.segmented)
            }

            PickerCard(title: "发布平台", icon: "paperplane") {
                Picker("发布平台", selection: $platform) {
                    ForEach(PublishingPlatform.allCases) { value in
                        Text(value.rawValue).tag(value)
                    }
                }
                .pickerStyle(.menu)
                .tint(BrandStyle.ink)
            }

            PickerCard(title: "视频风格", icon: "wand.and.stars") {
                Picker("视频风格", selection: $style) {
                    ForEach(VideoStyle.allCases) { value in
                        Text(value.rawValue).tag(value)
                    }
                }
                .pickerStyle(.menu)
                .tint(BrandStyle.ink)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(BrandStyle.gold.opacity(0.18), lineWidth: 1)
        }
    }

    private var extraCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            cardTitle("补充要求", subtitle: "选填，例如指定产品、演员或拍摄场景")

            TextEditor(text: $extra)
                .frame(minHeight: 110)
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(BrandStyle.cream.opacity(0.65))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(alignment: .topLeading) {
                    if extra.isEmpty {
                        Text("例如：老板出镜，重点展示蒜香鸡叉骨；突出每日现腌的制作细节。")
                            .font(.subheadline)
                            .foregroundStyle(.tertiary)
                            .padding(.horizontal, 13)
                            .padding(.vertical, 16)
                            .allowsHitTesting(false)
                    }
                }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(BrandStyle.gold.opacity(0.18), lineWidth: 1)
        }
    }

    private var generateButton: some View {
        Button {
            Task {
                await generateScript()
            }
        } label: {
            HStack(spacing: 10) {
                if isGenerating {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: "clapperboard.fill")
                }

                Text(isGenerating ? "正在创作脚本…" : "生成全新短视频脚本")
                    .font(.system(size: 17, weight: .bold))
                    .minimumScaleFactor(0.85)
                    .lineLimit(1)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(BrandStyle.red)
            .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isGenerating)
        .opacity(isGenerating ? 0.75 : 1)
    }

    private func cardTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(BrandStyle.ink)

            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @MainActor
    private func generateScript() async {
        guard settings.saveKey() else {
            alertTitle = "API Key 保存失败"
            alertMessage = "请检查设置页面中的 API Key，然后重新保存。"
            showAlert = true
            return
        }

        isGenerating = true
        defer { isGenerating = false }

        let prompt = PromptBuilder.build(
            mode: mode,
            focus: focus,
            duration: duration,
            platform: platform,
            style: style,
            extra: extra.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        do {
            let markdown = try await OpenAICompatibleClient.generate(
                prompt: prompt,
                baseURL: settings.baseURL,
                model: settings.model,
                apiKey: settings.apiKey,
                disableThinking: settings.disableThinking
            )

            let title = markdown.split(separator: "\n")
                .first(where: { $0.hasPrefix("# ") })
                .map {
                    String($0.dropFirst(2))
                        .trimmingCharacters(in: .whitespaces)
                } ?? "金咕咕炸鸡短视频脚本"

            let record = ScriptRecord(
                title: title,
                mode: mode,
                focus: focus,
                duration: duration,
                platform: platform,
                markdown: markdown
            )

            try store.add(record)
            generatedRecord = record

        } catch {
            alertTitle = "生成失败"
            alertMessage = error.localizedDescription
            showAlert = true
        }
    }
}

private struct PickerCard<Content: View>: View {
    let title: String
    let icon: String
    let content: Content

    init(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.icon = icon
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(BrandStyle.ink)

            content
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
