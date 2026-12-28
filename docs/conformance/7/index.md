---
heading: "## 7. Annex A.1 — implementor-defined language element register (§2023:4.2.5 / §2023:4.2.16)"
columns: ["A.1 item", "Element", "Our determination", "Pinned by"]
---
Annex A.1 of ISO/IEC 1989:2023 lists 222 language elements that depend on the implementor: 164 are required, 30 are
optional and 27 are conditionally required; item 176, the payload of a NaN that SET stores, has its class in prose. For
199 of them the annex says "This item shall be documented in the implementor's user documentation". §2023:4.2.5 asks the
implementor to specify every required element and to document every element so marked.

This section is that documentation. It answers every item but one, with one row or more an item, keyed `DOC-A.1-<n>`:

* A row states the value or the behavior itself, also where another document or the host system governs it.
* A row that opens **Not provided.** is an optional element that Wise Owl COBOL does not provide.
* A row that opens **Condition absent.** is a conditionally required element whose condition does not exist in Wise Owl
  COBOL.
* A row whose number has a letter after it is a further answer to the same item.
* Some items are documented although the annex does not ask for it.

Item 47, the default encoding of the standard decimal floating-point usages, has no row. It belongs to a
processor-dependent facility that is not claimed (§2, A.3 items 13 and 19), and the annex says of such an item "the item is
not required if the optional or processor-dependent feature is not implemented".

What a COBOL developer most often needs is the form of an item in storage: items 205 to 209, 211 and 215 give the width,
the radix and the byte order of each usage, with an example.

<!-- maintainers:
**STATUS: every documentation obligation is discharged — but a documented determination is
not always what the compiler does yet: a row whose ⚠ names a kb/Work note states the INTENDED behaviour, and its
traceability-inventory verdict (DIVERGES / PARTIAL / NOT-IMPLEMENTED) is held open by that note.**
Annex A.1 lists **222** implementor-defined language elements: **164 required · 30 optional · 27
conditionally required · 1 whose class the standard states in prose rather than the usual sentence
(item 176, the SET NaN payload)**, of which **199 carry the obligation "This item shall be documented in the
implementor's user documentation"** and 23 explicitly do not. §2023:4.2.5 requires the implementor to *specify*
every element identified as required and to *document* every element identified as requiring documentation.
**MEASURED — this register discharges 198 of the 198 in scope, and 0 obligations remain**;
221 items carry a determination, twenty-three of them (**35**, **60**, **61**, **63**, **69**, **81**, **90**, **92**,
**104**, **113**, **118**, **119**, **123**, **125**, **138**, **144**, **169**, **170**, **186**, **194**, **200**,
**201**, **220**) documented voluntarily where A.1 does not require it. ⚙ The numbers and the item list are
`python scripts/spec/audit_annex_a1.py`'s output; the script prints the list (`--json`'s `filed`), so no
enumeration of the discharged items is kept here.
The rows below are the register itself, and they are what the script reads. Notable among them are the
**storage-representation items 205–209, 211 and 215** that V59 pinned (BINARY · the BINARY-CHAR family ·
COMPUTATIONAL · INDEX · PACKED-DECIMAL: the byte width, the radix, the byte order and a worked example for
each, since a COBOL developer reading this needs to know what lands on disk).
⛔ **ONE OF THE 199 CANNOT ARISE, so the denominator is 198** — by owner
decision R43, the one item of a declined PROCESSOR-DEPENDENT facility: **47** (default encoding for the
standard decimal floating-point usages, Annex A.3 items 13 and 19). (Item **212**, USAGE MESSAGE-TAG, belongs to the
asynchronous messaging facility of A.3 item 4 and is documented as §7's item 212; item **86**, format validation,
is documented since the VALIDATE facility of A.4.14 is implemented.) Annex A.1's own preamble is the licence, not an inference from the Annex A.4 modules' §2023:4.2.7 non-claim: *"Required: The
element shall be provided by the implementor. **When the element is part of a feature that is optional or
processor-dependent, the item is not required if the optional or processor-dependent feature is not
implemented.**"* A.3 items 13 and 19 are Not claimed
(§2), so this obligation cannot be incurred;
§7 carries no row for it, and it carries DOCUMENTED-NON-SUPPORT in the traceability inventory, on the
negative golden that diagnoses its declined construct. The ten items of screen handling (**3**, **4**, **11**, **27**,
**41**, **45**, **83**, **91**, **172** and **199**) have rows: the module is claimed (§5, A.4.2). ⚠ The exclusion is **derived, not listed**:
`audit_annex_a1.py` reads the same `derived-verdicts` selectors the inventory batch and the C# drift test read,
so the next declined module is handled with no edit here, and this counter and the inventory give one answer
about each item.
⚠ The MODULE-NAME row is item **135** (§2023:15.65.4 RV4); item **213** is USAGE NATIONAL, and the audit's
number/element cross-check refuses a row filed under the wrong item.
⚠ **The two item-92 rows are VOLUNTARY**, and each has its OWN key: the row keyed by the item's bare id is the
returned value's characteristics, representation and text image, and the row keyed with the suffix `b` is the evaluation
of an exact-family function whose argument is floating-point. A row key is unique (a lettered key whose item
has no row of its own); a second determination of any item takes the item's id plus a letter, so a code comment that
cites a determination names one row. A.1-92 is one of the 23 elements the standard says need *not* be
documented. They are kept because the determination is load-bearing for users, but they discharge no
obligation.
A row documents the INTENDED determination and never the wrong behaviour: where today's
compiler differs, the row's ⚠ says how and names the kb/Work note that owns the fix.
A determination is filed under the item its clause names: the §2023:15.3.3.2 fractional-seconds determination is **item 202**, not item 87 (*FORMATTED-CURRENT-DATE
(accuracy of returned time)*). `audit_annex_a1.py --check` re-derives every number here against the catalog parsed
straight out of Annex A.1, so a misfiled row cannot pass silently.

⚙ **THE ITEM KEY IS THE INVENTORY RULE-ID, AND THAT IS WHAT MAKES A ROW ADDRESSABLE.** Each row's first cell is
`DOC-A.1-<n>` — the `rule-id` of the P14 traceability-inventory row for A.1 item *n* — or `DOC-A.1-<n><letter>` for a
further determination of the same item, which is no inventory rule-id: the inventory row's computed `code-location`
resolves the bare key alone, and `audit_annex_a1.py` holds a lettered key to a bare row of its item and to a key of
its own. The bare key is the address because that row's
`code-location` is **computed** as `docs/CONFORMANCE.md#DOC-A.1-<n>` from its own rule-id. A determination therefore cannot
be filed under a neighbouring item and still resolve: the anchor is derived, never typed. The bare number would
not do — `#7` matched the digit 7 anywhere in this document, and five live inventory rows were closed on it.
Prose elsewhere still cites items as *A.1 item N* / *A.1-N*, which is deliberate: the `DOC-A.1-<n>` token
appears **only as a REGISTER ROW KEY** — here, or as the `DRV-`-prefixed key of the §8 derivation row that
closes the same inventory row — and `audit_annex_a1.py` fails if it appears anywhere else in the file, so a
passing mention can never masquerade as a filed determination.

⚙ **`Pinned by` names the SPEC-DERIVED test(s) that pin the determination, machine-readably** — in the
inventory's own `test-ref` vocabulary (`conformance:<edition>/<case>`, `unit:<Class>.<Method>`), `—` when
nothing pins it yet. `audit_annex_a1.py --check` compares each cell with the inventory row's own
spec-derived `test-ref`. A NIST golden or a `*_MatchesLegacy` differential is corroboration and is not listed
here. A `—` means the determination is written and no golden pins it yet.

⚙ **A determination may cite the document that governs it, but it shall also STATE THE VALUE** — owner
decision, `kb/Work/PB280` Q3. §2023:4.2.16 permits an implementor to meet a documentation requirement
"by reference to other documents", and A.1's own preamble likewise allows a row to "reference other
documentation that fulfills this requirement"; this register takes the narrower path deliberately, because a
by-reference row states no value a test could pin. Where the answer is the host's (the .NET case-mapping table, the
Unicode version, an OS limit), the row names the document *and its version* **and** states the resulting value; the
value is what the `Pinned by` golden asserts.

⚙ **An element the standard marks OPTIONAL that we do not provide is recorded here as `Not provided.` and
carries DOCUMENTED-NON-SUPPORT in the traceability inventory** — owner decision, `kb/Work/PB280` Q1. A.1's preamble conditions the duty on provision ("Documentation required: **If the element is
provided by the implementor**, the implementor's user documentation shall document the element…") read with §2023:4.2.5
¶1, the clause that governs the A.1 list (*"The provisions of this clause apply to required normative elements … and
to optional language elements for which an implementor claims support"*), so stating the non-provision IS the
determination (§2023:4.2.7 is not this arm's ground: its first sentence scopes it to the Annex A.4 list) —
which is why the row stays here rather than being withdrawn the way item 47 above is. The verdict is
applied by a predicate, not row by row: `inventory-schema.json` → `derived-verdicts.a1-optional-not-provided`
selects on the requirement class plus this cell's opening words. Items **7**, **64**, **106**, **127**, **143**, **150**, **193** and **196** today.

⚙ **An element the standard marks CONDITIONALLY REQUIRED whose condition does not exist in Wise Owl COBOL is recorded
here as `Condition absent.` and carries DOCUMENTED-NON-SUPPORT in the traceability inventory** — owner decision
`kb/Work/R43` item 3, answering `kb/Work/PB1536` Q1. A.1's preamble makes such an item owed only
while its condition holds ("Conditionally required: If the associated feature or language element is
implemented then this element is also required." — `cite.py --check A.1` → OK), so the row states WHICH
condition is absent and WHY, names the code that makes it absent, and is pinned by a witness that observes the
absence. ⛔ The disposition is **contingent**: if the capability is ever added, the item becomes owed and the
row is re-adjudicated. The verdict is applied by a predicate, not row by row: `inventory-schema.json` →
`derived-verdicts.a1-condition-absent` selects on the requirement class `conditionally required` plus this
cell's opening words, the same AND-gate as the optional selector above. Items **13**, **15**, **30**, **34**,
**37**, **88**, **96**, **98**, **142**, **149**, **152** and **200** today.
-->
