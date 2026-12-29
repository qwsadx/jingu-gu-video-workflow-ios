import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: ScriptStore
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            Group {
                if store.records.isEmpty {
                    ContentUnavailableView {
                        Label("还没有脚本", systemImage: "doc.text")
                    } description: {
                        Text("生成的短视频脚本会自动保存在这里。")
                    }
                } else {
                    List {
                        ForEach(store.records) { record in
                            NavigationLink {
                                ScriptDetailView(record: record)
                            } label: {
                                VStack(alignment: .leading, spacing: 7) {
                                    Text(record.title)
                                        .font(.headline)
                                        .foregroundStyle(BrandStyle.ink)
                                        .lineLimit(2)
                                    HStack(spacing: 7) {
                                        SmallTag(text: record.mode.rawValue)
                                        SmallTag(text: record.focus.rawValue)
                                        Spacer(minLength: 0)
                                        Text(record.dateText)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 5)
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
            }
            .navigationTitle("我的脚本库")
            .toolbar {
                if !store.records.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("清空", role: .destructive) { showDeleteConfirmation = true }
                    }
                }
            }
            .confirmationDialog("确定清空全部脚本记录吗？", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
                Button("清空全部记录", role: .destructive) { store.deleteAll() }
                Button("取消", role: .cancel) { }
            }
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
    }
}
