import XCTest

final class LocalizationCoverageTests: XCTestCase {
    private let languages = ["pt-BR", "en", "es", "zh-Hans", "ja", "de", "fr"]
    private let pluralOneLanguages: Set<String> = ["pt-BR", "en", "es", "de", "fr"]
    private let dayPluralKeys = [
        "countup.elapsed %lld",
        "countup.phrase %lld %@",
        "countup.years %lld",
        "countup.year.phrase %lld %@",
        "countup.notif.phrase %lld %@",
        "countup.notif.year %lld %@",
        "ach.countup.day %lld",
        "ach.countup.year %lld",
        "ach.remaining %lld",
        "ach.ahead %lld",
        "ach.celebrate.more %lld"
    ]
    private let dayWordKeys = [
        "unit.days.one",
        "unit.days.other",
        "unit.past.days.one",
        "unit.past.days.other",
        "milestone.days.one",
        "milestone.days.other"
    ]

    func testEveryL10nKeyExistsInAllLanguages() throws {
        let source = try l10nSource()
        let keys = catalogKeys(in: source)
        XCTAssertGreaterThan(keys.count, 40)
        let bundle = try catalogBundle()
        var missing: [String] = []
        for language in languages {
            let translated = try translatedKeys(in: bundle, language: language)
            for key in keys.sorted() where !translated.contains(key) {
                missing.append("\(language): \(key)")
            }
        }
        XCTAssertEqual(missing, [], missing.joined(separator: "\n"))
    }

    func testDayPluralsExistForEveryLanguage() throws {
        let bundle = try catalogBundle()
        for language in languages {
            let flat = try flatStrings(in: bundle, language: language)
            for key in dayWordKeys {
                let value = flat[key] ?? ""
                XCTAssertFalse(value.isEmpty, "\(language) \(key)")
            }
            if pluralOneLanguages.contains(language) {
                XCTAssertNotEqual(flat["unit.days.one"], flat["unit.days.other"], language)
                XCTAssertNotEqual(flat["milestone.days.one"], flat["milestone.days.other"], language)
            }
            for key in dayPluralKeys {
                let variants = try pluralVariants(in: bundle, language: language, key: key)
                XCTAssertTrue(variants.contains("other"), "\(language) \(key) \(variants)")
                if pluralOneLanguages.contains(language) {
                    XCTAssertTrue(variants.contains("one"), "\(language) \(key) \(variants)")
                }
            }
        }
    }

    private func catalogBundle() throws -> Bundle {
        let candidates = [Bundle(for: LocalizationCoverageTests.self), Bundle.main]
        for bundle in candidates where Set(languages).isSubset(of: Set(bundle.localizations)) {
            return bundle
        }
        XCTFail("String catalog is missing a language: \(candidates.map(\.localizations))")
        throw CocoaError(.fileNoSuchFile)
    }

    private func l10nSource() throws -> String {
        let bundles = [Bundle(for: LocalizationCoverageTests.self), Bundle.main]
        for bundle in bundles {
            if let url = bundle.url(forResource: "L10n", withExtension: "swift")
                ?? bundle.url(forResource: "L10n", withExtension: "swift", subdirectory: nil) {
                return try String(contentsOf: url, encoding: .utf8)
            }
        }
        struct MissingSource: Error {}
        XCTFail("L10n.swift is not in the test bundle")
        throw MissingSource()
    }

    private func catalogKeys(in source: String) -> Set<String> {
        var found = Set<String>()
        let patterns = [
            #"t\(\s*"([^"\\]+)"#,
            #"String\(\s*localized:\s*"([^"]+)""#
        ]
        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let ns = source as NSString
            for match in regex.matches(in: source, range: NSRange(location: 0, length: ns.length)) {
                let raw = ns.substring(with: match.range(at: 1))
                found.insert(catalogKey(from: raw))
            }
        }
        return found
    }

    private func catalogKey(from raw: String) -> String {
        var result = ""
        var rest = Substring(raw)
        while let slash = rest.range(of: "\\(") {
            result += rest[..<slash.lowerBound]
            guard let end = rest[slash.upperBound...].firstIndex(of: ")") else { break }
            let token = rest[slash.upperBound..<end]
            result += token == "count" ? "%lld" : "%@"
            rest = rest[rest.index(after: end)...]
        }
        result += rest
        return result
    }

    private func translatedKeys(in bundle: Bundle, language: String) throws -> Set<String> {
        Set(try flatStrings(in: bundle, language: language).keys).union(try pluralKeys(in: bundle, language: language))
    }

    private func flatStrings(in bundle: Bundle, language: String) throws -> [String: String] {
        guard let url = bundle.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language),
              let dictionary = NSDictionary(contentsOf: url) as? [String: String] else {
            XCTFail("No Localizable.strings for \(language)")
            return [:]
        }
        return dictionary
    }

    private func pluralKeys(in bundle: Bundle, language: String) throws -> Set<String> {
        guard let table = try stringsTable(in: bundle, language: language) else { return [] }
        return Set(table.keys)
    }

    private func pluralVariants(in bundle: Bundle, language: String, key: String) throws -> Set<String> {
        guard let table = try stringsTable(in: bundle, language: language),
              let entry = table[key] as? [String: Any] else {
            return []
        }
        var variants = Set<String>()
        for value in entry.values {
            guard let dict = value as? [String: Any],
                  dict["NSStringFormatSpecTypeKey"] as? String == "NSStringPluralRuleType" else { continue }
            for name in ["zero", "one", "two", "few", "many", "other"] where dict[name] != nil {
                variants.insert(name)
            }
        }
        return variants
    }

    private func stringsTable(in bundle: Bundle, language: String) throws -> [String: Any]? {
        guard let url = bundle.url(forResource: "Localizable", withExtension: "stringsdict", subdirectory: nil, localization: language) else {
            return nil
        }
        let data = try Data(contentsOf: url)
        return try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
    }
}
