# PB5658: the 2002 table SORT's subscripted key data-name stays refused (decision, 2026-12-10, account 1)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. It answers the question wave 20262448 A asked
(`2026-12-10-2002-operands-landed.md`, "Departed from the PB6984 table").

**The two readings.** PB6984's refuter reads §2002:14.8.36.2 SR14 and §2002:8.4.1.2.2 SR5d: no 2002 rule refuses a subscript on a
table-format key data-name, so the text admits it. Wave 20262448 A reads §2002:14.8.36.3 GR18: the key names the key data item of
every element ("the table element containing the key data item with the lower value has the lower occurrence number"), and the
integer-literal subscript a clause operand takes would name one element's key, which no ordering of the elements can use.

**Both are right, and they answer different questions.** The 2002 text admits the subscript and gives it no meaning: GR18 orders the
elements by each element's own key, and nothing says what a key fixed to one occurrence orders. COBOL-2014 names this gap among the
2002 changes, "Sufficient rules were not introduced at that time to prohibit subscripting" where it "would lead to undesirable run time
semantics" (§2014:E.2, item 25), and refuses the subscript in words: "Key data items shall not be subscripted" (§2014:14.9.36.2 SR14b).

**Decision: refuse it at 2002, loudly (COBOL2024), as legal source this implementation declines.** Accepting it would require
inventing a meaning the standard does not state, and any meaning chosen would differ between implementations. The refusal names
its 2002 reading and points to the later editions' rule. The row records DOCUMENTED-NON-SUPPORT for this one operand, and
`docs/conformance/3/D-CLAUSE-SUBSCRIPT.md` states the departure from PB6984's table (written by wave 20262448 A). Every other 2002
cell of PB6984's table stands. A future edition or an interpretation that gives the subscript a meaning reopens this.

Citations, each `cite.py --check` OK: §2002:14.8.36.3 GR18, §2014:E.2 (item 25), §2014:14.9.36.2 SR14b.
