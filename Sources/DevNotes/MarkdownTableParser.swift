import Foundation

enum MarkdownTableParser {
    static func parse(_ source: String) -> [[String]]? {
        let lines = source
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        guard lines.count >= 2 else { return nil }

        let header = cells(in: lines[0])
        let separator = cells(in: lines[1])
        guard header.count >= 2,
              separator.count == header.count,
              separator.allSatisfy(isSeparatorCell) else { return nil }

        var result = [header]
        for line in lines.dropFirst(2) {
            var row = cells(in: line)
            guard !row.isEmpty else { continue }
            if row.count < header.count {
                row.append(contentsOf: Array(repeating: "", count: header.count - row.count))
            } else if row.count > header.count {
                row = Array(row.prefix(header.count))
            }
            result.append(row)
        }
        return result.map { $0.map(plainText) }
    }

    private static func cells(in line: String) -> [String] {
        // A pipe inside a matched code span belongs to the cell.
        var parts = [""]
        var rest = line[...]
        var trailingDelimiter = false
        while let first = rest.first {
            trailingDelimiter = first == "|"
            if first == "|" {
                parts.append("")
                rest.removeFirst()
            } else if let span = codeSpan(in: rest) {
                parts[parts.count - 1] += span
                rest = rest[span.endIndex...]
            } else {
                rest.removeFirst()
                if first == "\\", let next = rest.first {
                    if next != "|" { parts[parts.count - 1].append(first) }
                    parts[parts.count - 1].append(rest.removeFirst())
                } else {
                    parts[parts.count - 1].append(first)
                }
            }
        }
        if trailingDelimiter { parts.removeLast() }
        if line.hasPrefix("|") { parts.removeFirst() }
        return parts.map { $0.trimmingCharacters(in: .whitespaces) }
    }

    private static func codeSpan(in text: Substring) -> Substring? {
        guard text.first == "`" else { return nil }
        let fence = text.prefix { $0 == "`" }
        var tail = text[fence.endIndex...]
        while let start = tail.firstIndex(of: "`") {
            let run = tail[start...].prefix { $0 == "`" }
            if run == fence { return text[..<run.endIndex] }
            tail = tail[run.endIndex...]
        }
        return nil
    }

    private static func plainText(_ cell: String) -> String {
        var rest = cell[...]
        var pieces = [""]
        var open: [(marker: String, index: Int)] = []
        while let first = rest.first {
            if let span = codeSpan(in: rest) {
                let width = span.prefix { $0 == "`" }.count
                pieces[pieces.count - 1] += span.dropFirst(width).dropLast(width)
                rest = rest[span.endIndex...]
            } else if first == "<", let tag = ["<br>", "<br/>", "<br />"].first(where: {
                rest.prefix($0.count).lowercased() == $0
            }) {
                pieces[pieces.count - 1].append("\n")
                rest = rest.dropFirst(tag.count)
            } else if first == "*" {
                let marker = String(rest.prefix { $0 == "*" })
                let previous = rest.startIndex == cell.startIndex ? nil : cell[cell.index(before: rest.startIndex)]
                rest = rest.dropFirst(marker.count)
                let next = rest.first
                if let last = open.last, last.marker == marker, previous?.isWhitespace == false,
                   next == nil || next == "<" || next?.isWhitespace == true || next?.isPunctuation == true {
                    pieces[last.index] = ""
                    open.removeLast()
                } else if marker.count <= 2, next?.isWhitespace == false,
                          previous == nil || previous?.isWhitespace == true || "([«“>".contains(previous ?? " ") {
                    open.append((marker, pieces.count))
                    pieces += [marker, ""]
                } else {
                    pieces[pieces.count - 1] += marker
                }
            } else {
                pieces[pieces.count - 1].append(rest.removeFirst())
                if first == "\\", !rest.isEmpty {
                    pieces[pieces.count - 1].append(rest.removeFirst())
                }
            }
        }
        return pieces.joined()
    }

    private static func isSeparatorCell(_ cell: String) -> Bool {
        let value = cell
            .trimmingCharacters(in: .whitespaces)
            .trimmingCharacters(in: CharacterSet(charactersIn: ":"))
        return value.count >= 3 && value.allSatisfy { $0 == "-" }
    }
}
