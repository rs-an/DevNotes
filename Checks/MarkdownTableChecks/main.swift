import Foundation

let table = MarkdownTableParser.parse(#"""
| **Заголовок**<BR>2 | *Пример* |
| :--- | ---: |
| один<br/>два<Br />три | Вызов `parse_name()`. |
| `a|b<br>**x**\d+` | A\|B |
| a*b*c | \d+\s*\w+ |
| \*буквально\* | **код `a*b`** |
"""#)
precondition(table == [
    ["Заголовок\n2", "Пример"],
    ["один\nдва\nтри", "Вызов parse_name()."],
    [#"a|b<br>**x**\d+"#, "A|B"],
    ["a*b*c", #"\d+\s*\w+"#],
    [#"\*буквально\*"#, "код a*b"]
])
precondition(MarkdownTableParser.parse("a|b\n**---**|---") == nil)
print("PASS: Markdown table import")
