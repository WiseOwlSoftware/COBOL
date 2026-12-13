## Entry 4741 — 2026-12-13 01:15 PST — Design: three types the R2 review found get their §8.3 entries; two are cut, KeyedConnector is not

`ArithmeticEmitter`, `KeyedConnector` and `MetadataRepositoryProvider` each had an open R2 note (PB6372, PB6432, PB6676) and no
entry in DESIGN-architecture-review §8.3. This change designs each one from its members at origin/main 622b2a89e5 and records
the designs. No code changes.

**What landed.**
- §8.3 entries (22) to (24) in `docs/rearchitecture/DESIGN-architecture-review.md`, with the paragraph that introduces them.
- Five `designed` records appended to the second targets file,
  `docs/rearchitecture/evidence/arch-census/targets/ea506a02d2dedbc580a3fab85b1a6eee211ac680.json`, and the five Extract notes
  `file_census_notes.py` renders from them: PB7107, PB7108, PB7109 (`ArithmeticEmitter`) and PB7110, PB7111
  (`MetadataRepositoryProvider`).
- The decision note PB7106. PB6372, PB6432 and PB6676 are retired, each with a dated note beside it.
- PB7112 was allocated and is unused: the step it was for was refuted (below).

**The verdicts.**
- (22) `ArithmeticEmitter`: three steps. The numeric store leaves first (nine emitters that are no arithmetic statement took
  the whole type only to call `StoreArith`), then the size-error scope, then DIVIDE REMAINDER.
- (23) `KeyedConnector`: not cut further. Its collaborators with a seam are types already.
- (24) `MetadataRepositoryProvider`: two steps. The files and the target-file probe, then the class and interface import.

**What the refuters found.** Two Opus refuters read the draft entries against the code.

On (23), the draft cut the kept state (`_kept`, `_givenBack`, `_unpublishedBySettle`) into a type `KeptAttachment` whose
operations took what they acted on as arguments. The refuter overturned it:
1. `_givenBack` and `_unpublishedBySettle` are state of the OPEN in progress, reset with `FileConnector`'s own
   (`KeyedConnector.cs:266`). Accepted.
2. `KeptFile` already owns the kept record and its endings. Accepted.
3. `KeptGivenBack` and `RetakeKeptHandle` need the connector whole (`StoreHandle.Take`, `Attach`, the store mutex), so the
   "taken again" half of the rule would stay behind. Accepted.
4. A kept state implies an attachment, and four members keep the two paired. Accepted.
5. The draft said seventeen members read the three fields; the refuter's list names twenty-four. Accepted: the entry
   states no count.
6. It held that an in-place edit of `OpenCore` owes a re-read of its stored 1985 reads. Not accepted:
   `code_read_landing.py` refuses a change that MOVES a member a read names, and a member edited in place still resolves.
The answer to 1 to 4 is the verdict: the step was withdrawn, and the entry records the tested cut and why it fails.

On (22), one finding: `EditCfg` is a private forwarder of `EmitContext.EditCfg`, so moving it would keep a forwarder alive.
Accepted: step 1 deletes it.

On (24), five findings, all accepted:
1. The explicit `IOoImporter.Refused` and `IOoImporter.Searched` were missing from the importer's members.
2. `KindWord` is used by `Locate`, which moves, and `ByName`, which stays. It joins `RepositoryFamily`.
3. The moved members read the provider's private `Table`. The seam now states it: the importer reads the provider's table.
4. `NamespaceCollision` reads `OutputAssemblyName`. The steps were reordered: the files and the output facts move first.
5. `CompilerDriver.cs` and `RepositoryPrototypeBinder.cs` name the moved types and were missing from the sites.

**Checked along the way.**
- `resite` compares a member's digest without its accessibility modifiers (`code_location.py` `member_digest`), so a private
  member that becomes callable from the type it left is still a pure move.
- The five citations in the entries pass `python scripts/spec/cite.py --check`.

**Not settled.**
- Whether `CarryKeptOver` and `KeptFile.Release` can be one ending with two forms. They differ in which record locks they
  release and whose store they read, so it is a question of behaviour, not of structure.
- The new type names (`NumericStoreEmitter`, `SizeErrorScope`, `DivideRemainderEmitter`, `RepositoryOoImporter`,
  `ExpansionTargetFile`) are the design's proposals; a wave may find a better noun.

