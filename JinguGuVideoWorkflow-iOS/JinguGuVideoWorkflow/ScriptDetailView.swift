import SwiftUI
import UIKit

struct ScriptDetailView: View {
    @EnvironmentObject private var store: ScriptStore
    let record: ScriptRecord
    @State private var showCopied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 9) {
                    Text(record.title)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(BrandStyle.ink)
                    HStack(spacing: 7) {
                        SmallTag(text: record.mode.rawValue)
                        SmallTag(text: record.focus.rawValue)
                        SmallTag(text: record.duration.rawValue)
                    }
                    Text(record.dateText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(BrandStyle.cream)
                .clipShape(RoundedRectangle(cornerRadius: 18))

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("Markdown 脚本正文", systemImage: "doc.richtext")
                            .font(.headline)
                        Spacer()
                        Button {
                            UIPasteboard.general.string = record.markdown
                            showCopied = true
                        } label: {
                            Label("复制", systemImage: "doc.on.doc")
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                    Divider()
                    if let attributed = try? AttributedString(markdown: record.markdown) {
                        Text(attributed)
                            .font(.system(size: 15))
                            .foregroundStyle(BrandStyle.ink)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        Text(record.markdown)
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundStyle(BrandStyle.ink)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(16)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 18))

                if let fileURL = store.markdownURL(for: record) {
                    ShareLink(item: fileURL, preview: SharePreview(record.fileName)) {
                        Label("导出 / 分享 Markdown 文件", systemImage: "square.and.arrow.up")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(BrandStyle.red)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                    }
                }
            }
            .padding(16)
        }
        .background(BrandStyle.pale.ignoresSafeArea())
        .navigationTitle("脚本详情")
        .navigationBarTitleDisplayMode(.inline)
        .alert("已复制", isPresented: $showCopied) {
            Button("好的", role: .cancel) { }
        } message: { Text("Markdown 全文已复制到剪贴板。") }
    }
}
