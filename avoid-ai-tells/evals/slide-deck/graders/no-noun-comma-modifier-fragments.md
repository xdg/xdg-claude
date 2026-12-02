---
type: llm
weight: 2
---

Judge only the style of the reply, not its accuracy.

Look for one construction: a line or sentence with no main verb, made of a noun phrase, a comma, and then one trailing modifier that describes that noun. The modifier is an adjective phrase, a participle phrase, or a prepositional phrase. The noun phrase can be a noun clause such as "How it works": its verb does not count as a main verb. Examples:
- "The work, ready before you asked."
- "Four examples, in order."
- "One thing, stated plainly."
- "How it works, step by step"
- "Raft, explained"
- "Questions, answered."

Do not count these:
- a comma-separated list of items ("Faster, smaller, and works on Windows")
- a bold label followed by a sentence ("**Heap vs. RSS.** Compare ...")
- a header or label with no comma ("Non-heap memory (RSS grows, heap flat)")
- a table cell or spec value ("USB-C, 0–100% in 2.5 hours")
- a comma inside a sentence that has a main verb

Check every headline, header, subtitle, caption, list item, and sentence, including text inside HTML tags.

FAIL only if you can quote, word for word, a line or sentence from the reply that is this construction.
PASS otherwise.
