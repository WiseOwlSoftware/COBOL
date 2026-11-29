# PB6274, 2026-11-29: this note is step 3 of the SymbolTable decomposition

The design is DESIGN-architecture-review §8.3 (10) (decision record kb/Work PB6476). This file was written beside the note, which was not edited (CLAUDE.md rule 8).

**Runs after step 2 (PB6291).** The note's `blocked_by` reads `[]` because the note was not edited; the dispatch that
takes it sets `blocked_by: ["PB6291"]`. The design decides the note's open alternative:

- **A token, not a union.** `NameClassOf<T>`, one `static readonly` token per identifiable class in `NameClasses`
  (`NameClasses.Constant` is a `NameClassOf<ConstantDef>`), and `SymbolTable.Identify<T>(written, NameClassOf<T>, report, …)`
  answering `IdentifiedName<T>?`. A token holds its `NameClass`, how its name is read (one word, or a reference rule's context)
  and its typed resolver, so `SymbolTable.SymbolNamed`, `SymbolTable.ReportSymbolNamed` and `SymbolTable.ConfigurationNamed` are
  gone. Reasons: a union of the symbol kinds is still one answer type every caller switches over; C# 15 unions are not adopted
  here (kb/Work PB6168); a union boxes.
- **The one sum:** a procedure-name's answer (`ParagraphDefinition`, `SectionInfo` or `ProcedureCandidates`) becomes the `closed`
  record `ProcedureIdentification` with three cases; `ProcedureTableBuilder`'s switch over it needs no default arm
  (DESIGN-architecture-review §8.5).
- **Unchanged:** the enum `NameClass` (the snapshot's and the listing's), the typed funnels that already answer no `object`
  (`IdentifyDataName`, `IdentifyConditionName`, `IdentifyIndexName`, `IdentifyFile`, `IdentifyReport`), the occurrence each
  identification records, and the constructor's refusal of an answer with no entry.
- **Pinning test:** new `IdentificationAnswerDriftTests`, through the semantic model: every `NameClass` member is the class of
  exactly one `NameClasses` token or is listed with the typed funnel that answers it; no member of the namespace answers an
  `object` symbol; planted violations of both. `NameTableShape.MadeOnlyByTable` names `IdentifiedName<T>`.
- **Behaviour-neutral how:** each arm's lookup is the same expression behind a typed resolver; a caller's `as`/`is` on the right
  type becomes a read. A caller that tested a type its class never answers was always taking its not-declared branch; if one is
  found, it is a `kind: defect` lead, not part of the wave.

**The order:** 1 PB6258 · 2 PB6291 · 3 PB6274 · 4 PB6275 · 5 PB6477 · 6 PB6478 · 7 PB6479 · 8 PB6480 · 9 PB6481 · 10 PB6482 · 11 PB6483 · 12 PB6484 · 13 PB6485. Each step is one wave, proven by `python scripts/arch/compare_oracle.py` IDENTICAL against its base.
