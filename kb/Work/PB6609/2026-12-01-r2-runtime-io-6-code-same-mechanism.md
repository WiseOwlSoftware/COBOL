**2026-12-01, folded at filing (account 1).** R2 batch 4ga upheld this as a separate finding, filed for a moment as PB6610. Its target is the same mechanism as PB6609, so it is recorded here and PB6610 is not used. Its text follows.


r2_ids: runtime-io-6--code--f1#1
r2_members: WiseOwl.Cobol.Runtime.IO.Store.PagedFile.PromoteAt, WiseOwl.Cobol.Runtime.IO.Store.PagedFile.Retire, WiseOwl.Cobol.Runtime.IO.Store.PagedFile.Reserve, WiseOwl.Cobol.Runtime.IO.Store.PageStatement, WiseOwl.Cobol.Runtime.IO.Store.Reservation
census_refs: R0-0074

**Wave kind:** extract. **Model:** Opus (an extract wave: kb/Work R69 §4; `model_rules.json` routes area architecture to Opus).

**Sites:**
- `src/WiseOwl.Cobol.Runtime/IO/Store/PagedFile.cs:63-933` (`PagedFile`)
- `src/WiseOwl.Cobol.Runtime/IO/Store/PagedFile.cs:935-1117` (`BoundaryAt`, `PageOrigin`, `Reservation`, `StatementBound`, `PageStatement`)

**Moves or changes:** `WiseOwl.Cobol.Runtime.IO.Store.PagedFile.PromoteAt`, `WiseOwl.Cobol.Runtime.IO.Store.PagedFile.Retire`, `WiseOwl.Cobol.Runtime.IO.Store.PagedFile.Reserve`, `WiseOwl.Cobol.Runtime.IO.Store.PageStatement`, `WiseOwl.Cobol.Runtime.IO.Store.Reservation`.

**Its file set is computed, never listed** (DESIGN-architecture-review §8.7): the files this note names, plus every file `scripts/arch/member_index.py` finds using or emitting what it moves or changes (the names above and every member of their types its target names), on the index of the current tree; `plan_wave.py --cluster` admits the wave on that set, an admission estimate the landing never compares with (git's merge is the authority on a conflict, and the landing check only names an in-flight branch whose edits meet the landing's: kb/Work PB4452), and `python scripts/arch/member_index.py --note <id>` prints it.

**Rule it breaks:** DESIGN-architecture-review §5.1 single responsibility, DESIGN-architecture-review §8.2 rules 2 and 3 (one top-level type per file, file named for its type), DESIGN-architecture-review §8.3

**Scenario:** PagedFile.cs (1117 lines) holds StoreStatus, WorkSlotClass, Adoption, IoCounters, PagedFile, BoundaryAt, PageOrigin, Reservation, StatementBound and PageStatement. PagedFile itself carries five concerns in 23 fields: creation and undo (Create, UndoCreation), the OPEN adoption rule (Open, FreshPagesVerify), the coherent entry and restart rule (Enter, ResolvePromotion), promotion and retirement (PromoteAt twice, Retire, Commit, RollBackUnacknowledged, with the _reversalLanded flag declared mid-class at line 633) and reservation (Reserve, TakeLowest). A change to the R5 promotion rule re-reviews the R2 reservation rule in the same type, and a reader of a stack trace naming PageStatement or Reservation cannot find it by file name.

**Measured how:** R2 batch finding `runtime-io-6--code--f1#1` (pair runtime-io-6--code), read in the pinned tree at 9e65164eb3a9; skeptics rule upheld, scenario upheld, site upheld.

**Target:** Extract a promotion/retirement type (PromoteAt, Retire, Commit, RollBackUnacknowledged, ResolvePromotion, FlushRestored, WriteBookkeeping) and a reservation type (Reserve, TakeLowest, Reservation, StatementBound, BoundaryAt, PageOrigin) from PagedFile, leaving it the medium, mints, cache and meta state; give StoreStatus, Adoption, IoCounters, WorkSlotClass and PageStatement each their own file in IO/Store.

**Design reference:** DESIGN-architecture-review §8.3.

**The wave's contract:** every caller changes in the same change (CLAUDE.md rule 4: no alias, shim or forwarder); the drift test that pinned the thing goes with it, or a new boundary gets one; the DESIGN-architecture-review §4 oracle (`python scripts/arch/compare_oracle.py`) proves neutrality; a change that changes behavior is a `kind: defect` lead for the fix lane, never part of the wave (PB2119).
