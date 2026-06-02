import Foundation

/// Toleranter ISO-8601 Decoder, der mit Mikrosekunden und mit/ohne Timezone klarkommt.
/// Backend liefert Datums von Pydantic in unterschiedlichen Formaten:
///   - "2026-06-02T18:00:00+00:00"        (mit Timezone)
///   - "2026-06-02T18:00:00.123456+00:00" (mit Fractional + tz)
///   - "2026-06-02T18:00:00"              (naive, falls jemand vergisst tz zu setzen)
///   - "2026-06-02T18:00:00.123456"
/// Apples `.iso8601` ist zu streng. Wir nehmen mehrere Formatter und probieren der Reihe nach.
enum DateCoders {
    private static let formatters: [ISO8601DateFormatter] = {
        let withFractionalAndTZ = ISO8601DateFormatter()
        withFractionalAndTZ.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        let withTZ = ISO8601DateFormatter()
        withTZ.formatOptions = [.withInternetDateTime]

        return [withFractionalAndTZ, withTZ]
    }()

    private static let naiveFormatters: [DateFormatter] = {
        let withFractional = DateFormatter()
        withFractional.calendar = Calendar(identifier: .iso8601)
        withFractional.locale = Locale(identifier: "en_US_POSIX")
        withFractional.timeZone = TimeZone(secondsFromGMT: 0)
        withFractional.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSS"

        let plain = DateFormatter()
        plain.calendar = Calendar(identifier: .iso8601)
        plain.locale = Locale(identifier: "en_US_POSIX")
        plain.timeZone = TimeZone(secondsFromGMT: 0)
        plain.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"

        return [withFractional, plain]
    }()

    static func decodeDate(_ decoder: Decoder) throws -> Date {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        for fmt in formatters {
            if let date = fmt.date(from: raw) { return date }
        }
        for fmt in naiveFormatters {
            if let date = fmt.date(from: raw) { return date }
        }
        throw DecodingError.dataCorruptedError(
            in: container,
            debugDescription: "Datum '\(raw)' passt zu keinem bekannten Format"
        )
    }

    private static let encodingFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    static func encodeDate(_ date: Date, _ encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(encodingFormatter.string(from: date))
    }

    static func makeJSONDecoder() -> JSONDecoder {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .custom(decodeDate)
        return d
    }

    static func makeJSONEncoder() -> JSONEncoder {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .custom(encodeDate)
        return e
    }
}
