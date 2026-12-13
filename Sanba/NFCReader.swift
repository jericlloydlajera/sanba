import Foundation
import CoreNFC

/// Reads NFC tags with Apple CoreNFC: serial number (UID), chip type and NDEF records.
final class NFCReader: NSObject, ObservableObject {
    @Published var history: [ScannedTag] = []
    @Published var selected: ScannedTag?
    @Published var lastError: String?

    private var session: NFCTagReaderSession?

    var isAvailable: Bool { NFCTagReaderSession.readingAvailable }

    func beginScan() {
        lastError = nil
        guard NFCTagReaderSession.readingAvailable else {
            lastError = "NFC reading is not available on this device."
            return
        }
        session = NFCTagReaderSession(pollingOption: [.iso14443, .iso15693], delegate: self, queue: nil)
        session?.alertMessage = "Hold the top of your iPhone near an NFC tag."
        session?.begin()
    }

    /// Adds a QR code result to the same history as NFC scans.
    func addQR(_ text: String) {
        let item = ScannedTag(uid: "QR Code", chipType: "QR Code", tech: "Camera (VisionKit)",
                              memory: "\(text.utf8.count) bytes", writable: false,
                              ndefStatus: "Not applicable", records: [QRParser.record(for: text)], isQR: true)
        history.insert(item, at: 0)
        selected = item
    }

    // MARK: - Reading

    private func read(_ tag: NFCTag, in session: NFCTagReaderSession) {
        switch tag {
        case .miFare(let t):
            var base = ScannedTag(uid: Self.hex(t.identifier), chipType: Self.mifareName(t.mifareFamily), tech: "ISO 14443-3A (NFC-A)")
            if t.mifareFamily == .ultralight {
                // NTAG21x GET_VERSION (0x60) tells NTAG213 / 215 / 216 apart.
                t.sendMiFareCommand(commandPacket: Data([0x60])) { response, error in
                    if error == nil, let name = Self.ntagName(response) { base.chipType = name }
                    self.readNDEF(from: t, base: base, in: session)
                }
            } else {
                readNDEF(from: t, base: base, in: session)
            }
        case .iso7816(let t):
            readNDEF(from: t, base: ScannedTag(uid: Self.hex(t.identifier), chipType: "ISO 7816 smart card", tech: "ISO 14443-4"), in: session)
        case .iso15693(let t):
            readNDEF(from: t, base: ScannedTag(uid: Self.hex(t.identifier), chipType: "ISO 15693 (ICODE / Type 5)", tech: "ISO 15693 (NFC-V)"), in: session)
        case .feliCa(let t):
            readNDEF(from: t, base: ScannedTag(uid: Self.hex(t.currentIDm), chipType: "FeliCa", tech: "JIS X 6319-4 (NFC-F)"), in: session)
        @unknown default:
            session.invalidate(errorMessage: "This tag type is not supported.")
        }
    }

    private func readNDEF(from tag: NFCNDEFTag, base: ScannedTag, in session: NFCTagReaderSession) {
        var item = base
        tag.queryNDEFStatus { status, capacity, error in
            if error != nil || status == .notSupported {
                item.ndefStatus = "Not NDEF formatted"
                self.finish(item, in: session)
                return
            }
            item.writable = (status == .readWrite)
            item.ndefStatus = status == .readWrite ? "Read / Write" : "Read-Only"
            tag.readNDEF { message, _ in
                if let message = message {
                    item.records = message.records.map(Self.describe)
                    item.memory = "\(message.length) / \(capacity) bytes"
                } else {
                    item.memory = "0 / \(capacity) bytes"
                    item.records = []
                }
                self.finish(item, in: session)
            }
        }
    }

    private func finish(_ item: ScannedTag, in session: NFCTagReaderSession) {
        session.alertMessage = "Tag read ✓"
        session.invalidate()
        DispatchQueue.main.async {
            self.history.insert(item, at: 0)
            self.selected = item
        }
    }

    // MARK: - Helpers

    static func hex(_ data: Data) -> String {
        data.map { String(format: "%02X", $0) }.joined(separator: ":")
    }

    static func mifareName(_ family: NFCMiFareFamily) -> String {
        switch family {
        case .ultralight: return "MIFARE Ultralight / NTAG"
        case .plus: return "MIFARE Plus"
        case .desfire: return "MIFARE DESFire"
        default: return "MIFARE (other)"
        }
    }

    /// Decodes the 8-byte GET_VERSION response of NXP NTAG21x chips.
    static func ntagName(_ r: Data) -> String? {
        let b = [UInt8](r)
        guard b.count >= 8, b[1] == 0x04, b[2] == 0x04 else { return nil }
        switch b[6] {
        case 0x0F: return "NXP NTAG213"
        case 0x11: return "NXP NTAG215"
        case 0x13: return "NXP NTAG216"
        default: return "NXP NTAG"
        }
    }

    static func describe(_ r: NFCNDEFPayload) -> NDEFRecordInfo {
        let typeString = String(decoding: r.type, as: UTF8.self)
        let utf8 = String(data: r.payload, encoding: .utf8)
        switch r.typeNameFormat {
        case .nfcWellKnown:
            if let url = r.wellKnownTypeURIPayload() {
                return NDEFRecordInfo(type: "Well-Known URI", value: url.absoluteString)
            }
            let (text, locale) = r.wellKnownTypeTextPayload()
            if let text = text {
                return NDEFRecordInfo(type: "Well-Known Text (\(locale?.identifier ?? "?"))", value: text)
            }
            return NDEFRecordInfo(type: "Well-Known \"\(typeString)\"", value: hex(r.payload))
        case .media:
            return NDEFRecordInfo(type: "MIME \(typeString)", value: utf8 ?? hex(r.payload))
        case .absoluteURI:
            return NDEFRecordInfo(type: "Absolute URI", value: typeString)
        case .nfcExternal:
            return NDEFRecordInfo(type: "External \(typeString)", value: utf8 ?? hex(r.payload))
        case .empty:
            return NDEFRecordInfo(type: "Empty record", value: "")
        default:
            return NDEFRecordInfo(type: "Unknown record", value: hex(r.payload))
        }
    }
}

// MARK: - CoreNFC delegate

extension NFCReader: NFCTagReaderSessionDelegate {
    func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {}

    func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
        let code = (error as? NFCReaderError)?.code
        let quiet = code == .readerSessionInvalidationErrorUserCanceled
            || code == .readerSessionInvalidationErrorFirstNDEFTagRead
        DispatchQueue.main.async {
            if !quiet { self.lastError = error.localizedDescription }
            self.session = nil
        }
    }

    func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
        guard let tag = tags.first else { return }
        if tags.count > 1 {
            session.alertMessage = "More than one tag found. Please hold only one tag."
            session.restartPolling()
            return
        }
        session.connect(to: tag) { error in
            if let error = error {
                session.invalidate(errorMessage: "Could not connect: \(error.localizedDescription)")
                return
            }
            self.read(tag, in: session)
        }
    }
}
