---
heading: "## 8. Rules with no observable obligation — signed derivations (§2023:4.4 / Annex A.2; the rule's own text for 1985)"
columns: ["Rule", "Arm", "Names", "The derivation", "Signed", "Refuted"]
---
Some rules of the standard ask for nothing that a conforming program can observe, so no test can show them. This section
names those rules, for every edition, with the reason:

* `undefined-A.2`: the annex of undefined elements, *"a list of the COBOL language elements within this Working
  Draft International Standard that are explicitly undefined"* (§2023:A.2), lists the result as undefined. Of these
  the standard says: *"A COBOL run unit that allows these situations to happen is a conforming run unit, although the
  resultant execution is not defined by standard COBOL."* (§2023:4.4 GR2).
* `undefined-in-rule`: the rule's own text says that the result is undefined or unpredictable.
* `unpopulatable-antecedent`: no program can bring about the rule's condition.
* `indistinguishable-consequent`: a program sees the same result whether the rule is applied or not.
* `unfalsifiable-under-determination`: this statement's own answer to an implementor-defined element decides the rule.
* `informative`: the text describes the standard itself, such as its appendices and its notation.
* `definitional`: the rule defines a property of the user's program and asks nothing of the compiler.

Where an item of Annex A.1 is listed here, section 7's determination of it still applies.

<!-- maintainers:
Some normative rules impose no obligation a conforming program can observe (decision `kb/Work/PB386`;
`docs/rearchitecture/DESIGN-spec-conformance-review.md` §1.1). For those a covering test cannot be written: any
golden would pin an IMPLEMENTATION CHOICE as though it were the standard's answer. A row here records why the rule
has no observable obligation; for an Annex A.1 rule the §7 determination still stands beside it.

⚙ **The row key is `DRV-` plus the inventory `rule-id`, and the inventory row's `derivation` field carries
`docs/CONFORMANCE.md#DRV-<rule-id>` COMPUTED from that same id** — never typed, for the reason §7's key is
computed: a determination filed against a neighbouring rule cannot be *spelled*. Every cell below is machine
read: `scripts/spec/audit_derivations.py` evaluates the arm, and
`Schema.state_for` refuses to close a row whose determination does not stand. A row of EVERY held edition may
stand here: an older edition's rule-id carries its year (`DRV-1985-…`), each row is checked against
its own edition's catalog, and a row here that no row of a held edition claims is refused, never skipped.

⚙ **Five arms, and two of them are MECHANICAL.**
· **`undefined-A.2`** is MECHANICAL. Annex A.2 is *"a list of the COBOL language elements within this Working
Draft International Standard that are explicitly undefined"* (§2023:A.2), and §2023:4.4 GR2 makes the point that matters
here: *"A COBOL run unit that allows these situations to happen is a conforming run unit, although the
resultant execution is not defined by standard COBOL."* Each A.2 item ends in the standard's own citation of
the rule it is about, so `scripts/spec/extract_annex_a2.py` resolves item → `rule-id` and the checker requires
the named item to cover **this** row. Naming a real item about a different rule is refused.
· **`undefined-in-rule`** is MECHANICAL too (kb/Work PB5373 class 1), for an edition with no Annex A.2
(1985): the rule's OWN text declares the result undefined or unpredictable. The `Names` cell quotes those words
in double quotes (four words or more, containing *undefined* or *unpredictable*), and the checker requires the
quotation to lie inside the row's own catalog text. A row Annex A.2 lists is refused this arm and keeps
`undefined-A.2`: one fact, one arm.
· **`unpopulatable-antecedent`** and **`indistinguishable-consequent`** are reviewed ARGUMENTS. Their shape is
checked — the closed set is STATED, the named rule EXISTS and is not this one. The `Signed` cell records
who read the argument and the `Refuted` cell the refuter's record where one ran; the audit requires
neither.
· **`definitional`** (owner decision `kb/Work/R43` item 4, extending `PB386` — answers `PB468`
Q9) is a reviewed argument too: the rule DEFINES a property of the USER'S program and imposes no obligation on
the implementation, so there is nothing an implementation can do that a program could observe as meeting or
failing it. The `Names` cell must open `defines` and state the property and whose it is; a rule that says what
an implementation or implementor SHALL do is never this arm. Its first population was §2023:4.4 GR1/GR2; the owner
extended it to a CONSTRAINT on the
user's run unit that no rule gives a consequence (§2023:4.4 GR2 then leaves a violation undefined) and to a TERM
DEFINITION that no other rule reads.

⚖ **This does not reverse `kb/Work/PB280` Q2.** An Annex A.1 row asks the implementor to STATE a choice, so
"there is nothing to observe" is unfalsifiable there and still cannot close a row: the A.1 row below is
admitted because its determination **is** stated, in §7, and it names implementing code — only its WITNESS is
impossible. `Schema.state_for` encodes that by ORDER, charging a DOC row's anchor and observability costs
before it ever consults this register.
-->
