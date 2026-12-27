import Foundation

extension Note {
    mutating func pasteChecklist(_ source: String, at blockID: UUID, selection: NSRange) -> UUID? {
        guard let index = blocks.firstIndex(where: { $0.id == blockID && $0.kind == .checklist }) else { return nil }
        let original = blocks[index]
        let text = original.text as NSString
        guard selection.location <= text.length, selection.length <= text.length - selection.location else { return nil }

        var tasks: [NoteBlock] = []
        var hasMarker = false
        for line in source.split(whereSeparator: \.isNewline) {
            var title = line.trimmingCharacters(in: .whitespaces)
            guard !title.isEmpty else { continue }
            if let marker = title.first, "-*+•".contains(marker), title.dropFirst().first?.isWhitespace == true {
                title = String(title.dropFirst()).trimmingCharacters(in: .whitespaces)
                hasMarker = true
            }
            if let range = title.range(of: #"^[0-9]+[.)]\s+"#, options: .regularExpression) {
                title.removeSubrange(range)
                hasMarker = true
            }
            var task = tasks.isEmpty ? original : NoteBlock.checklist()
            let box = title.prefix(3).lowercased()
            if ["[ ]", "[x]"].contains(box), title.count == 3 || title.dropFirst(3).first?.isWhitespace == true {
                task.isChecked = box == "[x]"
                title = String(title.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                hasMarker = true
            }
            task.text = title
            tasks.append(task)
        }
        guard !tasks.isEmpty, tasks.count > 1 || hasMarker else { return nil }
        tasks[0].text = text.substring(to: selection.location) + tasks[0].text
        tasks[tasks.count - 1].text += text.substring(from: NSMaxRange(selection))
        blocks.replaceSubrange(index...index, with: tasks)
        return tasks.last?.id
    }
}
