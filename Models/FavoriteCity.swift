import Foundation

struct FavoriteCity: Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let latitude: Double
    let longitude: Double
    let note: String
    let createdAtMs: Int64
    let createdBy: String

    // Compatibility with UI code
    var displayName: String {
        subtitle.isEmpty ? name : "\(name), \(subtitle)"
    }

    var createdAt: Date {
        Date(timeIntervalSince1970: TimeInterval(createdAtMs) / 1000.0)
    }

    // Robust parsing from Firebase dict
    static func fromDict(id: String, dict: [String: Any]) -> FavoriteCity? {
        guard
            let name = dict["name"] as? String,
            let subtitle = dict["subtitle"] as? String,
            let createdBy = dict["createdBy"] as? String
        else {
            return nil
        }

        let note = (dict["note"] as? String) ?? ""

        guard
            let lat = toDouble(dict["latitude"]),
            let lon = toDouble(dict["longitude"])
        else {
            return nil
        }

        let createdAtMs = toInt64(dict["createdAt"]) ?? 0

        return FavoriteCity(
            id: id,
            name: name,
            subtitle: subtitle,
            latitude: lat,
            longitude: lon,
            note: note,
            createdAtMs: createdAtMs,
            createdBy: createdBy
        )
    }

    private static func toDouble(_ any: Any?) -> Double? {
        if let d = any as? Double { return d }
        if let i = any as? Int { return Double(i) }
        if let i64 = any as? Int64 { return Double(i64) }
        if let n = any as? NSNumber { return n.doubleValue }
        if let s = any as? String { return Double(s) }
        return nil
    }

    private static func toInt64(_ any: Any?) -> Int64? {
        if let i64 = any as? Int64 { return i64 }
        if let i = any as? Int { return Int64(i) }
        if let d = any as? Double { return Int64(d) }
        if let n = any as? NSNumber { return n.int64Value }
        if let s = any as? String, let v = Int64(s) { return v }
        return nil
    }
}
