
import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: ScriptStore
    @State private var showDeleteConfirmation = false
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var contentMaxWidth: CGFloat {
        horizontalSizeClass == .regular ? 760 : .infinity
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.records.isEmpty {
                    emptyState
                } else {
                    historyList
                }
            }
            .frame(maxWidth: contentMaxWidth)
            .frame(maxWidth: .infinity)
            .navigationTitle("我的脚本库")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if !store.records.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("清空", role: .destructive) {
                            showDeleteConfirmation = true
                        }
                    }
                }
            }
            .confirmationDialog(
                "确定清空全部脚本记录吗？",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("清空全部记录", role: .destructive) {
                    store.deleteAll()
                }

                Button("取消", role: .cancel) { }
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("还没有脚本", systemImage: "doc.text")
        } description: {
            Text("生成的短视频脚本会自动保存在这里。")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var historyList: some View {
        List {
            ForEach(store.records) { record in
                NavigationLink {
                    ScriptDetailView(record: record)
                } label: {
                    VStack(alignment: .leading, spacing: 9) {
                        Text(record.title)
                            .font(.headline)
                            .foregroundStyle(BrandStyle.ink)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)

                        ViewThatFits(in: .horizontal) {
                            tagRow(record)

                            VStack(alignment: .leading, spacing: 7) {
                                tagRow(record)
                                Text(record.dateText)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.vertical, 7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
            }
            .onDelete { offsets in
                for index in offsets {
                    let record = store.records[index]
                    store.delete(record)
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func tagRow(_ record: ScriptRecord) -> some View {
        HStack(spacing: 7) {
            SmallTag(text: record.mode.rawValue)
            SmallTag(text: record.focus.rawValue)

            Spacer(minLength: 4)

            Text(record.dateText)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize()
        }
    }
}

struct SmallTag: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption2.weight(.medium))
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(BrandStyle.gold.opacity(0.14))
            .foregroundStyle(BrandStyle.ink)
            .clipShape(Capsule())
            .fixedSize()
    }
}
