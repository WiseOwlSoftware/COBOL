## Entry 4144 — 2026-11-29 14:02 PST — Four data-binder rules each edition states for itself: a level-88 table VALUE, a national group's sign, ANY LENGTH with VALUE, and the citations of the name-table refusals

Wave 20262150, group B (kb/Work PB5713, PB5711, PB5708, PB5978). Every note was re-probed on a build of 7ea61d2e85 first; all four
reproduced.

**PB5713 (a crash).** `88 A-ONE VALUE 1 FROM (1).` parsed, because the grammar admits every VALUE format through one rule, and
`DataBinder.BindCondition` read only the clause's `valueItem`s. The literals sat in the table phrase, so the condition bound with no
value; `IF A-ONE` tested false in silence and `SET A-ONE (3) TO TRUE` indexed the empty list and crashed the emitter
(ArgumentOutOfRangeException in `SetEmitter.EmitSet`, at 2002 and 2023). The table format is not a condition-name format:
§2002:13.16.61.2 SR9 and §2014:13.18.63.2 SR10 say so ("Formats 1 and 2 shall not be specified in a condition-name entry"), and
§2023:13.16.2 Format 3 says it by the general format ("where value-clause is described in 13.18.63, VALUE clause (condition-name
format)"). BindCondition now refuses the table phrase (new COBOL7987) and binds no value; below 2002 the table format's own edition
gate is the one refusal. Witnesses `g2-value-sr9-table-format-condition` and `pb5713-condition-name-table-value`.

**PB5711 (under-rejection).** SR3 of GROUP-USAGE NATIONAL ends "Any signed numeric data items shall be described with the SIGN IS
SEPARATE clause" in all three editions, and nothing asked it. The note pointed at the usage walk, but a group's SIGN clause satisfies
the rule, and only the SIGN inheritance walk knows the clause an item is described with, so the screen
(`DataBinder.ScreenNationalGroupSign`, COBOL1653) is asked there, at each elementary item whose parent is national (written or
implied). Witnesses: a refusal at 2002, a refusal at 2002/2014/2023 where an item's own SIGN LEADING overrides the group's SEPARATE one,
and a run at 2002 of the conforming spelling (`-012 007+ 005`).

**PB5708 (an edition difference).** COBOL-2002 lets an ANY LENGTH entry write only the level-number, entry-name, PICTURE and USAGE
(§2002:13.14.2 SR16); 2014 added VALUE. The co-permitted set was 2023's at every edition. The difference is a register row,
`DialectBehavior.AnyLengthAdmitsValue` (VCR 7.130, both edges quoted), asked by `DataBinder.AnyLengthCoPermitted`; COBOL5978 cites
each edition's rule. Witnesses: refused at 2002, and at 2014 a run that shows the VALUE taking effect only through INITIALIZE
(§2014:13.18.63.3 GR3).

**PB5978 (the 2002 and 2014 halves).** The 1985 half had shaped the citations as `EditionInfo.Cite` calls; the 2002 and 2014 halves
are their `y2002` / `y2014` arguments: COBOL2692 (§2002:8.3.1.1.1, §2014:8.3.1.1.1), every `DeclarationFact.ClassPhrase` clause,
the TYPEDEF arms of `DeclaredAs`, COBOL2326 (§2002:14.8.35.2, §2014:14.9.35.2), and, in the same sentences, the uniqueness-of-reference
tail of every COBOL1639 (§2002:8.4.1, §2014:8.4.1) and the qualification arms (§2002:8.4.1.1, §2014:8.4.1.1). Six witnesses pin
the message at 2002 and at 2014.

Every citation written was checked with `scripts/spec/cite.py --check` in its own edition. Inventory: 2002-SR-13.16.61.2-9,
2002-SR-13.16.27.2-3 and 2002-SR-13.14.2-16 recorded CONFORMS (2002 GAP 1161 to 1158); SR-13.18.29.3-3 PARTIAL to CONFORMS
(2023 GAP 2 to 1).

**Found on the way.** The gate's second run of the conformance target failed `WarningSuppressionTests.TheTurnWarning_IsReportedWithoutTheOption`
deterministically, though the first had passed: the test-side compiled-program cache stored each diagnostic without its
descriptor (the identity `--suppress` names since kb/Work PB2652), so every cache hit returned a record with none. The cache now
stores the descriptor's id and restores it from `DiagnosticCatalog.All` (format 6). Two older tests wrote what SR3 now refuses or
what the Muted pin did not yet allow: the SIGN placement test's national group writes SEPARATE, and `EditionMutedDriftTests` admits
`ScreenNationalGroupSign` with its proof (the SIGN walk, like the usage walk, walks every TYPE declaration).

**Not done here (kb/Work PB5658, PB6038).** Reading each data-name-n caller's 2002 and 2014 rule showed an open design question
first: the operand tables of all three later editions (§2002:5.1.3, §2014:5.2.3, §2023:5.2.4) say a user-defined word operand
includes "subscription if needed", so a clause with no rule of its own against a subscript (ASSIGN USING, RECORD DEPENDING ON,
APPLY COMMIT, PADDING) may admit one at 2014 and 2023 as well as at 2002, and every admitting clause needs its consumer to carry
the occurrence as PB5602's FILE STATUS and keys do. Those two notes go back to the queue with that question.

Gate: `=== BUILD-LOCAL GATE: GREEN — Conformance 29,210/29,210 ran · Unit up to date · RepoDrift 241/241 ran · Characterization up
to date ... (run 000004-20261123T135259Z) ===`.

