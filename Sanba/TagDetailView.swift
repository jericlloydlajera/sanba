import SwiftUI
import UIKit

struct TagDetailView: View {
    let tag: ScannedTag
    @Environment(\.dismiss) private var dismiss
    @State private var copied: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        Text(tag.icon).font(.largeTitle)
                            .frame(width: 56, height: 56)
                            .background(Color.cream200)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(tag.title).font(.headline).foregroundColor(.cocoa900)
                            Text("Scanned \(tag.date.formatted(date: .abbreviated, time: .shortened))")
                                .font(.caption).foregroundColor(.cocoa700.opacity(0.7))
                        }
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        spec("IC / Tag Type", tag.chipType)
                        spec("Memory", tag.memory)
                        spec("Technology", tag.tech)
                        spec("NDEF", tag.ndefStatus)
                    }

                    if !tag.isQR {
                    VStack(alignment: .leading, spacing: 4) {
                        label("SERIAL NUMBER (UID)")
                        Text(tag.uid)
                            .font(.system(.footnote, design: .monospaced).weight(.semibold))
                            .foregroundColor(.tangerine600)
                            .textSelection(.enabled)
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading).card()
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        label(tag.isQR ? "QR CONTENT" : "NDEF RECORDS (\(tag.records.count))")
                        if tag.records.isEmpty {
                            Text("No NDEF records on this tag.").font(.caption).foregroundColor(.cocoa700)
                        }
                        ForEach(tag.records) { record in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(record.type).font(.caption2.weight(.bold)).foregroundColor(.cocoa700.opacity(0.7))
                                Text(record.value.isEmpty ? "(empty)" : record.value)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundColor(.cocoa900)
                                    .textSelection(.enabled)
                                    .padding(10)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color.cream100)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                        }
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading).card()

                    HStack(spacing: 10) {
                        if !tag.isQR {
                            actionButton("Copy UID", filled: true) { copy(tag.uid, "UID copied") }
                        }
                        if let first = tag.records.first, !first.value.isEmpty {
                            actionButton(tag.isQR ? "Copy Content" : "Copy Payload", filled: tag.isQR) { copy(first.value, "Payload copied") }
                        }
                    }
                    if let url = tag.openableURL {
                        Link(destination: url) {
                            Text("Open Link ↗").font(.footnote.weight(.bold))
                                .frame(maxWidth: .infinity).padding(.vertical, 13)
                                .background(Color.white).foregroundColor(.cocoa900)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(Color.cream300))
                        }
                    }
                    if let copied = copied {
                        Text(copied).font(.caption.weight(.semibold)).foregroundColor(.tangerine600)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(20)
            }
            .background(Color.cream100.ignoresSafeArea())
            .navigationTitle("Tag Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.foregroundColor(.tangerine600)
                }
            }
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.caption2.weight(.bold)).foregroundColor(.cocoa700.opacity(0.6))
    }

    private func spec(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            label(title.uppercased())
            Text(value).font(.caption.weight(.bold)).foregroundColor(.cocoa900)
        }
        .padding(12).frame(maxWidth: .infinity, minHeight: 64, alignment: .topLeading).card()
    }

    private func actionButton(_ title: String, filled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.footnote.weight(.bold))
                .frame(maxWidth: .infinity).padding(.vertical, 13)
                .background(filled ? Color.tangerine500 : Color.cream200)
                .foregroundColor(filled ? .white : .cocoa900)
                .clipShape(Capsule())
        }
    }

    private func copy(_ text: String, _ message: String) {
        UIPasteboard.general.string = text
        copied = message
    }
}
