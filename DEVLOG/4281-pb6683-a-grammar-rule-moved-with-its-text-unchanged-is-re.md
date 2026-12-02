## Entry 4281 — 2026-12-02 09:11 PST — PB6683: a grammar rule moved with its text unchanged is re-sited, not re-read

The PB6614 re-site keeps a stored 1985 code read when the member it names moved with its text unchanged. It took only C#
members. When branch 57f-1 (PB2410) moved every rule out of `CobolParserCore.g4`, 54 of the 61 reads it owes named grammar
rules. Each was sent to a full reader-and-refuter re-read, about 3 weekly points. A grammar rule now has a text of its own:
its tokens from its name to the `;` that ends it, actions and predicates included, without comments or white space. THE
grammar reader finds it (`grammar_source.parse`, new `rule_tokens`); `code_location.grammar_rule_digest` hashes it. `Tree.member_digest`, `Tree.equal_members` and `code_reads.pin_digest` take `.g4` files, so `resite`
finds a moved rule and the landing check offers RE-SITE for it. What counts as a move is unchanged. New self-test case 32;
with the grammar arm removed it is RED. DESIGN-spec-conformance-review §10.6.1 records the rule.

The same branch fixes the PB6641 instrument: its first KILLED-TAIL showed a `git ls-files -z` that had written output and
not exited, but kept a long line's first 400 characters. A long line now keeps its end, and each stream reports its character
count, so the next hang shows whether the list was complete.

