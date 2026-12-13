import SwiftUI
import VisionKit

/// Live camera QR scanner (Apple VisionKit, iOS 16+, iPhone XS/XR or newer).
struct QRScannerView: UIViewControllerRepresentable {
    var onFound: (String) -> Void

    static var isAvailable: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let vc = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.qr])],
            qualityLevel: .balanced,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        vc.delegate = context.coordinator
        DispatchQueue.main.async { try? vc.startScanning() }
        return vc
    }

    func updateUIViewController(_ vc: DataScannerViewController, context: Context) {}

    static func dismantleUIViewController(_ vc: DataScannerViewController, coordinator: Coordinator) {
        vc.stopScanning()
    }

    func makeCoordinator() -> Coordinator { Coordinator(onFound: onFound) }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onFound: (String) -> Void
        private var done = false
        init(onFound: @escaping (String) -> Void) { self.onFound = onFound }

        func dataScanner(_ dataScanner: DataScannerViewController,
                         didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            guard !done else { return }
            for item in addedItems {
                if case .barcode(let code) = item, let text = code.payloadStringValue, !text.isEmpty {
                    done = true
                    dataScanner.stopScanning()
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    onFound(text)
                    return
                }
            }
        }
    }
}

/// Full-screen sheet around the scanner, with the Sanba look.
struct QRScanSheet: View {
    @Environment(\.dismiss) private var dismiss
    var onFound: (String) -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            QRScannerView { text in
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { onFound(text) }
            }
            .ignoresSafeArea()

            VStack(spacing: 12) {
                Text("Point the camera at a QR code")
                    .font(.footnote.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Color.black.opacity(0.55))
                    .clipShape(Capsule())
                Button { dismiss() } label: {
                    Text("Cancel").font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity).padding(.vertical, 15)
                        .background(Color.cream200).foregroundColor(.cocoa900)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 30)
        }
    }
}

/// Turns QR text into the same record format used for NFC tags.
enum QRParser {
    static func record(for text: String) -> NDEFRecordInfo {
        let upper = text.uppercased()
        if upper.hasPrefix("WIFI:") { return NDEFRecordInfo(type: "Wi-Fi network", value: text) }
        if upper.hasPrefix("BEGIN:VCARD") { return NDEFRecordInfo(type: "vCard contact", value: text) }
        if upper.hasPrefix("MAILTO:") { return NDEFRecordInfo(type: "Email", value: text) }
        if upper.hasPrefix("TEL:") { return NDEFRecordInfo(type: "Phone number", value: text) }
        if let url = URL(string: text), let s = url.scheme?.lowercased(), s == "http" || s == "https" {
            return NDEFRecordInfo(type: "Web link (URI)", value: text)
        }
        return NDEFRecordInfo(type: "Text", value: text)
    }
}
