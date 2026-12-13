import Foundation

struct NDEFRecordInfo: Identifiable, Hashable {
    let id = UUID()
    let type: String
    let value: String
}

struct ScannedTag: Identifiable, Hashable {
    let id = UUID()
    var date = Date()
    var uid: String
    var chipType: String
    var tech: String
    var memory: String = "—"
    var writable: Bool = false
    var ndefStatus: String = "Not checked"
    var records: [NDEFRecordInfo] = []
    var isQR: Bool = false

    var title: String {
        if let first = records.first, !first.value.isEmpty {
            let line = first.value.split(separator: "\n").first.map(String.init) ?? first.value
            return line.count > 40 ? String(line.prefix(40)) + "…" : line
        }
        return chipType
    }

    var icon: String {
        guard let first = records.first else { return "🏷️" }
        let t = first.type.lowercased()
        if t.contains("uri") || t.contains("link") || first.value.hasPrefix("http") { return "🔗" }
        if t.contains("vcard") { return "🍊" }
        if t.contains("phone") { return "📞" }
        if t.contains("email") { return "✉️" }
        if t.contains("wsc") || t.contains("wifi") { return "📶" }
        if t.contains("text") { return "📝" }
        return "📡"
    }

    var openableURL: URL? {
        for r in records {
            if let url = URL(string: r.value), let s = url.scheme?.lowercased(), s == "https" || s == "http" {
                return url
            }
        }
        return nil
    }
}
