import SwiftUI

/// The block structure of a model's Markdown answer. Line-based and forgiving, so a half-streamed answer (an open
/// code fence, a table missing rows) still renders; inline styles (bold, italics, code, links) are left to
/// `AttributedString` inside each block.
enum MarkdownBlock: Equatable {
    struct ListItem: Equatable {
        var depth: Int
        /// "•" for bullets, or the number as written ("1.").
        var marker: String
        var text: String
    }

    case heading(level: Int, text: String)
    /// Line breaks kept as written: models often put one item per line without list markers.
    case paragraph(String)
    case list([ListItem])
    case quote(String)
    case code(String)
    /// Column alignment from the separator row: ":--" leading, ":-:" center, "--:" trailing.
    enum ColumnAlignment: Equatable { case leading, center, trailing }

    case table(header: [String], alignments: [ColumnAlignment], rows: [[String]])
    case rule

    static func parse(_ source: String) -> [MarkdownBlock] {
        var blocks: [MarkdownBlock] = []
        var paragraph: [String] = [], quote: [String] = []
        var code: [String]?
        var previousBlank = true
        let lines = source.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")

        func flush() {
            if !paragraph.isEmpty { blocks.append(.paragraph(paragraph.joined(separator: "\n"))); paragraph = [] }
            if !quote.isEmpty { blocks.append(.quote(quote.joined(separator: "\n"))); quote = [] }
        }

        var index = 0
        while index < lines.count {
            let line = lines[index]
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            index += 1
            defer { previousBlank = trimmed.isEmpty }

            if code != nil {
                if trimmed.hasPrefix("```") { blocks.append(.code(code!.joined(separator: "\n"))); code = nil } else { code!.append(line) }
                continue
            }
            if trimmed.hasPrefix("```") { flush(); code = []; continue }
            if trimmed.isEmpty { flush(); continue }

            if let match = trimmed.firstMatch(of: #/^(#{1,6})\s+(.*?)\s*#*$/#) {
                flush()
                blocks.append(.heading(level: match.1.count, text: String(match.2)))
                continue
            }
            if trimmed.wholeMatch(of: #/([-*_])(\s*\1){2,}/#) != nil {
                flush()
                blocks.append(.rule)
                continue
            }
            // A table: a row of cells followed by a separator row like |---|:---:|.
            if trimmed.hasPrefix("|"), index < lines.count, isTableSeparator(lines[index]) {
                flush()
                let header = cells(trimmed)
                let alignments = cells(lines[index].trimmingCharacters(in: .whitespaces)).map { cell -> ColumnAlignment in
                    cell.hasSuffix(":") ? (cell.hasPrefix(":") ? .center : .trailing) : .leading
                }
                var rows: [[String]] = []
                index += 1
                while index < lines.count, lines[index].trimmingCharacters(in: .whitespaces).hasPrefix("|") {
                    let row = cells(lines[index].trimmingCharacters(in: .whitespaces))
                    rows.append(Array((row + Array(repeating: "", count: max(0, header.count - row.count))).prefix(header.count)))
                    index += 1
                }
                blocks.append(.table(header: header, alignments: header.indices.map { $0 < alignments.count ? alignments[$0] : .leading }, rows: rows))
                continue
            }
            if let match = line.firstMatch(of: #/^(\s*)([-*+]|\d{1,3}[.)])\s+(.*)$/#) {
                flush()
                let indent = match.1.reduce(0) { $0 + ($1 == "\t" ? 4 : 1) }
                let depth = min(indent / 2, 4)
                let marker = match.2.first!.isNumber ? String(match.2) : (depth == 0 ? "•" : "◦")
                let item = ListItem(depth: depth, marker: marker, text: String(match.3))
                if case .list(var items) = blocks.last {
                    items.append(item)
                    blocks[blocks.count - 1] = .list(items)
                } else {
                    blocks.append(.list([item]))
                }
                continue
            }
            if let match = trimmed.firstMatch(of: #/^>\s?(.*)$/#) {
                if !paragraph.isEmpty { blocks.append(.paragraph(paragraph.joined(separator: "\n"))); paragraph = [] }
                quote.append(String(match.1))
                continue
            }
            // A wrapped or indented line right after a list item continues that item.
            if paragraph.isEmpty, quote.isEmpty, case .list(var items) = blocks.last, !previousBlank || line.first?.isWhitespace == true {
                items[items.count - 1].text += "\n" + trimmed
                blocks[blocks.count - 1] = .list(items)
                continue
            }
            if !quote.isEmpty { flush() }
            paragraph.append(trimmed)
        }
        // Still streaming: show the open code block as it is so far.
        if let code { blocks.append(.code(code.joined(separator: "\n"))) }
        flush()
        return blocks
    }

    private static func isTableSeparator(_ line: String) -> Bool {
        line.trimmingCharacters(in: .whitespaces).wholeMatch(of: #/\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?/#) != nil
    }

    private static func cells(_ row: String) -> [String] {
        var row = Substring(row)
        if row.hasPrefix("|") { row = row.dropFirst() }
        if row.hasSuffix("|") { row = row.dropLast() }
        return row.split(separator: "|", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
    }

    /// Inline Markdown (bold, italics, code, links), or the text as is when it doesn't parse.
    static func inline(_ text: String) -> AttributedString {
        (try? AttributedString(markdown: text, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(text)
    }

    /// Whether rendering changes anything, so plain answers don't get a pointless "plain text" switch.
    static func hasFormatting(_ text: String) -> Bool {
        parse(text).contains { block in
            if case .paragraph(let paragraph) = block { return String(inline(paragraph).characters) != paragraph }
            return true
        }
    }
}

/// A model's answer rendered as Markdown: headings, lists, tables, code, quotes and rules.
struct MarkdownText: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(MarkdownBlock.parse(text).enumerated()), id: \.offset) { _, block in
                view(for: block)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func view(for block: MarkdownBlock) -> some View {
        switch block {
        case .heading(let level, let text):
            Text(MarkdownBlock.inline(text))
                .font(level == 1 ? .title2.weight(.semibold) : level == 2 ? .title3.weight(.semibold) : .headline)
                .padding(.top, 2)
        case .paragraph(let text):
            Text(MarkdownBlock.inline(text))
        case .list(let items):
            VStack(alignment: .leading, spacing: 3) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(item.marker).monospacedDigit().foregroundStyle(.secondary)
                        Text(MarkdownBlock.inline(item.text))
                    }
                    .padding(.leading, CGFloat(item.depth) * 16)
                }
            }
        case .quote(let text):
            Text(MarkdownBlock.inline(text))
                .foregroundStyle(.secondary)
                .padding(.leading, 10)
                .overlay(alignment: .leading) { RoundedRectangle(cornerRadius: 1).fill(.tertiary).frame(width: 3) }
        case .code(let code):
            ScrollView(.horizontal, showsIndicators: false) {
                Text(code).font(.callout.monospaced()).padding(8)
            }
            .background(.quaternary.opacity(0.6), in: RoundedRectangle(cornerRadius: 6))
        case .table(let header, let alignments, let rows):
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 4) {
                GridRow {
                    ForEach(Array(header.enumerated()), id: \.offset) { column, cell in
                        Text(MarkdownBlock.inline(cell)).fontWeight(.semibold)
                            .gridColumnAlignment(Self.horizontal(alignments[column]))
                    }
                }
                Divider()
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    GridRow {
                        ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                            Text(MarkdownBlock.inline(cell)).monospacedDigit()
                        }
                    }
                }
            }
        case .rule:
            Divider()
        }
    }

    private static func horizontal(_ alignment: MarkdownBlock.ColumnAlignment) -> HorizontalAlignment {
        switch alignment {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }
}
