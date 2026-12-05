import SwiftUI

struct ContentView: View {
    @EnvironmentObject var reader: NFCReader

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                heroCard
                if let error = reader.lastError {
                    Text(error)
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(.tangerine600)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .card()
                }
                historySection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color.cream100.ignoresSafeArea())
        .sheet(item: $reader.selected) { tag in
            TagDetailView(tag: tag)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text("Sanba").font(.system(size: 28, weight: .heavy)).foregroundColor(.cocoa900)
                    Text("CORE NFC")
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Color.cream200).foregroundColor(.tangerine600)
                        .clipShape(Capsule())
                }
                Text(reader.isAvailable ? "Reader ready" : "NFC not available on this device")
                    .font(.caption.weight(.medium)).foregroundColor(.cocoa700.opacity(0.8))
            }
            Spacer()
        }
    }

    private var heroCard: some View {
        VStack(spacing: 10) {
            MascotView(size: 120)
            Text("Tap & Discover Tags").font(.headline).foregroundColor(.cocoa900)
            Text("Tap Scan, then hold the top edge of your iPhone near an NFC tag, card or sticker.")
                .font(.caption).foregroundColor(.cocoa700.opacity(0.85))
                .multilineTextAlignment(.center).frame(maxWidth: 260)
            Button(action: reader.beginScan) {
                Label("Scan NFC Tag", systemImage: "wave.3.right")
                    .font(.subheadline.weight(.bold))
                    .frame(maxWidth: .infinity).padding(.vertical, 15)
                    .background(Color.tangerine500).foregroundColor(.white)
                    .clipShape(Capsule())
                    .shadow(color: Color.tangerine500.opacity(0.35), radius: 10, y: 6)
            }
            .disabled(!reader.isAvailable)
            .padding(.top, 8)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(LinearGradient(colors: [.white, Color.cream200.opacity(0.7)], startPoint: .top, endPoint: .bottom))
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 32, style: .continuous).stroke(Color.cream300, lineWidth: 1))
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("THIS SESSION'S SCANS")
                .font(.caption.weight(.bold)).foregroundColor(.cocoa700.opacity(0.7))
                .padding(.leading, 4)
            if reader.history.isEmpty {
                VStack(spacing: 6) {
                    Text("🍊").font(.largeTitle)
                    Text("No tags scanned yet").font(.footnote.weight(.bold)).foregroundColor(.cocoa900)
                    Text("Scans are kept until you close the app.").font(.caption2).foregroundColor(.cocoa700.opacity(0.7))
                }
                .frame(maxWidth: .infinity).padding(28).card()
            } else {
                ForEach(reader.history) { tag in
                    Button { reader.selected = tag } label: { TagRow(tag: tag) }
                        .buttonStyle(.plain)
                }
            }
        }
    }
}

struct TagRow: View {
    let tag: ScannedTag
    var body: some View {
        HStack(spacing: 12) {
            Text(tag.icon).font(.title2)
                .frame(width: 44, height: 44)
                .background(Color.cream200)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(tag.title).font(.footnote.weight(.bold)).foregroundColor(.cocoa900).lineLimit(1)
                Text(tag.uid).font(.system(size: 11, design: .monospaced)).foregroundColor(.cocoa700.opacity(0.7)).lineLimit(1)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundColor(.cocoa700.opacity(0.4))
        }
        .padding(14)
        .card()
    }
}
