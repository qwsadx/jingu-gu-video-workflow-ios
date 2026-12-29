
import SwiftUI
import UIKit

struct ScriptDetailView: View {
    @EnvironmentObject private var store: ScriptStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    let record: ScriptRecord

    @State private var showCopied = false

    private var contentMaxWidth: CGFloat {
        horizontalSizeClass == .regular ? 760 : .infinity
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                headerCard
                markdownCard
                exportButton
            }
            .frame(maxWidth: contentMaxWidth)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 28)
        }
        .background(BrandStyle.pale.ignoresSafeArea())
        .navigationTitle("脚本详情")
        .navigationBarTitleDisplayMode(.inline)
        .alert("已复制", isPresented: $showCopied) {
            Button("好的", role: .cancel) { }
        } message: {
            Text("Markdown 全文已复制到剪贴板。")
        }
    }

    // MARK: - 标题信息

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(record.title)
                .font(.title2.weight(.bold))
                .foregroundStyle(BrandStyle.ink)
                .fixedSize(horizontal: false, vertical: true)

            ViewThatFits(in: .horizontal) {
                tagRow

                VStack(alignment: .leading, spacing: 8) {
                    tagRow
                }
            }

            Text(record.dateText)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(BrandStyle.cream)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var tagRow: some View {
        HStack(spacing: 7) {
            SmallTag(text: record.mode.rawValue)
            SmallTag(text: record.focus.rawValue)
            SmallTag(text: record.duration.rawValue)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Markdown 正文

    private var markdownCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Label("Markdown 脚本正文", systemImage: "doc.richtext")
                    .font(.headline)
                    .foregroundStyle(BrandStyle.ink)

                Spacer(minLength: 4)

                Button(action: copyMarkdown) {
                    Label("复制", systemImage: "doc.on.doc")
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .tint(BrandStyle.gold)
            }

            Divider()

            markdownContent
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    @ViewBuilder
    private var markdownContent: some View {
        if let attributed = try? AttributedString(markdown: record.markdown) {
            Text(attributed)
                .font(.body)
                .foregroundStyle(BrandStyle.ink)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            Text(record.markdown)
                .font(.body.monospaced())
                .foregroundStyle(BrandStyle.ink)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - 导出分享

    @ViewBuilder
    private var exportButton: some View {
        if let fileURL = store.markdownURL(for: record) {
            ShareLink(
                item: fileURL,
                preview: SharePreview(record.fileName)
            ) {
                Label(
                    "导出 / 分享 Markdown 文件",
                    systemImage: "square.and.arrow.up"
                )
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(BrandStyle.red)
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - 复制

    private func copyMarkdown() {
        UIPasteboard.general.string = record.markdown
        showCopied = true
    }
}
