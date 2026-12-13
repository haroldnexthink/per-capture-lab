import Foundation

struct CapturedQuestion: Codable, Identifiable {
    var id: Int { number }
    var number: Int
    var statement: String
    var options: [String: String]
    var observations: Int = 1
    var closed: Bool
    var conflict: Bool = false
    var issues: [String] {
        var result: [String] = []
        if statement.count < 12 { result.append("Enunciado demasiado corto") }
        for key in ["a", "b", "c", "d"] where (options[key] ?? "").isEmpty {
            result.append("Falta opción \(key)")
        }
        if !closed { result.append("Final de la opción d sin confirmar; puede estar recortado") }
        if conflict { result.append("Lecturas incompatibles: revisar o separar modelos de examen") }
        return result
    }
    var complete: Bool { issues.isEmpty }
}

struct ExamCapture: Codable {
    var questions: [CapturedQuestion] = []
    var uniqueScreens: Int = 0
    var ignoredScreens: Int = 0
    var recentTexts: [String] = []
    var lastFingerprint = ""
    var completeNumbers: [Int] { questions.filter { $0.complete }.map { $0.number }.sorted() }
    var incompleteNumbers: [Int] { questions.filter { !$0.complete }.map { $0.number }.sorted() }
    var missingNumbers: [Int] { (1...45).filter { n in !questions.contains { $0.number == n } } }

    static func normalize(_ value: String) -> String {
        value.lowercased().folding(options: [.diacriticInsensitive], locale: Locale(identifier: "es"))
            .components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator: " ")
    }
    private static func match(_ pattern: String, _ line: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let found = regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) else { return nil }
        return (1..<found.numberOfRanges).map { index in
            Range(found.range(at: index), in: line).map { String(line[$0]) } ?? ""
        }
    }
    mutating func ingest(_ text: String, bottomClipped: Bool = false) {
        // Never feed the laboratory's own accumulated report back into itself.
        if text.contains("Captura PER") && text.contains("Prueba local") { ignoredScreens += 1; return }
        let fingerprint = Self.normalize(text)
        guard fingerprint != lastFingerprint, !fingerprint.isEmpty else { return }
        lastFingerprint = fingerprint
        uniqueScreens += 1
        recentTexts.append(String(text.prefix(16000)))
        if recentTexts.count > 120 { recentTexts.removeFirst(recentTexts.count - 120) }
        var current: CapturedQuestion?
        var activeOption: String?
        var lastOption = ""
        var candidates: [CapturedQuestion] = []
        let headings = ["seguridad", "legislacion", "balizamiento", "nomenclatura nautica", "elementos de amarre y fondeo", "meteorologia", "navegacion", "carta de navegacion", "ripa", "maniobra", "emergencias en la mar"]
        for raw in text.components(separatedBy: .newlines) {
            let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty || headings.contains(Self.normalize(line)) { continue }
            if Self.match("^([0-9]+)\\s+de\\s+([0-9]+)$", line) != nil { continue }
            if let parts = Self.match("^([0-9]{1,2})[.)º°]?\\s+(.+)$", line),
               let number = Int(parts[0]), (1...45).contains(number),
               parts[1].first?.isLetter == true {
                if var q = current {
                    q.closed = lastOption == "d" && !(q.options["d"] ?? "").isEmpty
                    candidates.append(q)
                }
                current = CapturedQuestion(number: number, statement: parts[1], options: [:], closed: false)
                activeOption = nil; lastOption = ""
            } else if let parts = Self.match("^([a-dA-D])[).]\\s*(.*)$", line), current != nil {
                let key = parts[0].lowercased()
                if current?.options[key] != nil || (!lastOption.isEmpty && key < lastOption) { current?.conflict = true }
                current?.options[key] = parts[1]
                activeOption = key; lastOption = key
            } else if current != nil {
                if let key = activeOption {
                    current?.options[key, default: ""] += " " + line
                } else { current?.statement += " " + line }
            }
        }
        if var q = current {
            let ending = q.options["d"]?.trimmingCharacters(in: .whitespacesAndNewlines).last
            q.closed = lastOption == "d" && !bottomClipped && ending.map { ".?!;".contains($0) } == true
            candidates.append(q)
        }
        for candidate in candidates { merge(candidate) }
        questions.sort { $0.number < $1.number }
    }
    private mutating func merge(_ incoming: CapturedQuestion) {
        guard let index = questions.firstIndex(where: { $0.number == incoming.number }) else {
            questions.append(incoming); return
        }
        var saved = questions[index]
        saved.observations += 1
        let old = Self.normalize(saved.statement), new = Self.normalize(incoming.statement)
        // Only combine options when the numbered statement is identical. No fuzzy bank match.
        guard old == new else {
            let a = Set(old.split(separator: " ")), b = Set(new.split(separator: " "))
            let similarity = Double(a.intersection(b).count) / Double(max(1, a.union(b).count))
            if similarity < 0.75 || (saved.complete && incoming.complete) { saved.conflict = true }
            if !saved.complete && incoming.complete && !saved.conflict {
                var replacement = incoming; replacement.observations = saved.observations
                questions[index] = replacement
            } else { questions[index] = saved }
            return
        }
        for (key, value) in incoming.options {
            guard let existing = saved.options[key], !existing.isEmpty else { saved.options[key] = value; continue }
            let x = Self.normalize(existing), y = Self.normalize(value)
            if x == y { continue }
            if y.hasPrefix(x + " ") { saved.options[key] = value }
            else if !x.hasPrefix(y + " ") { saved.conflict = true }
        }
        saved.closed = saved.closed || incoming.closed
        questions[index] = saved
    }
}
