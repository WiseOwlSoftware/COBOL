**2026-12-01, folded at filing (account 1).** R2 batch 4ga upheld this as a separate finding, filed for a moment as PB6612. Its target is the same mechanism as PB6611, so it is recorded here and PB6612 is not used. Its text follows.


r2_ids: runtime-io-6--duplication--f2#1
r2_members: WiseOwl.Cobol.Runtime.IO.Store.TreeChange, WiseOwl.Cobol.Runtime.IO.Store.IRestoringTrees, WiseOwl.Cobol.Runtime.IO.Store.PagedFile.FlushRestored, WiseOwl.Cobol.Runtime.IO.Store.PagedFile.Retire, WiseOwl.Cobol.Runtime.IO.Store.StatementLanding.Complete, WiseOwl.Cobol.Runtime.IO.KeyedStore.RollBack
census_refs: R0-0074

**Wave kind:** unify. **Model:** Opus (an extract wave: kb/Work R69 §4; `model_rules.json` routes area architecture to Opus).

**Sites:**
- `src/WiseOwl.Cobol.Runtime/IO/Store/StatementLanding.cs:7-10` (whole: the R2 finder named the file without a member)
- `src/WiseOwl.Cobol.Runtime/IO/Store/StatementLanding.cs:50-85` (`StatementLanding.Complete`)
- `src/WiseOwl.Cobol.Runtime/IO/Store/Transactions.cs:248-258` (`IRestoringTrees`)
- `src/WiseOwl.Cobol.Runtime/IO/Store/PagedFile.cs:719-727` (`PagedFile.FlushRestored`)
- `src/WiseOwl.Cobol.Runtime/IO/KeyedStore.cs:401-425` (`KeyedStore.RollBack`)
- `src/WiseOwl.Cobol.Runtime/IO/Store/PagedFile.cs:693-715` (`PagedFile.Retire`)

**Moves or changes:** `WiseOwl.Cobol.Runtime.IO.Store.TreeChange`, `WiseOwl.Cobol.Runtime.IO.Store.IRestoringTrees`, `WiseOwl.Cobol.Runtime.IO.Store.PagedFile.FlushRestored`, `WiseOwl.Cobol.Runtime.IO.Store.PagedFile.Retire`, `WiseOwl.Cobol.Runtime.IO.Store.StatementLanding.Complete`, `WiseOwl.Cobol.Runtime.IO.KeyedStore.RollBack`.

**Its file set is computed, never listed** (DESIGN-architecture-review §8.7): the files this note names, plus every file `scripts/arch/member_index.py` finds using or emitting what it moves or changes (the names above and every member of their types its target names), on the index of the current tree; `plan_wave.py --cluster` admits the wave on that set, an admission estimate the landing never compares with (git's merge is the authority on a conflict, and the landing check only names an in-flight branch whose edits meet the landing's: kb/Work PB4452), and `python scripts/arch/member_index.py --note <id>` prints it.

**Rule it breaks:** one rule in one place (DESIGN-architecture-review §5.2; dimensions.md 4): one mechanism per job

**Scenario:** StatementLanding.cs defines TreeChange(Tree, Root) with PrimeRoot = -1 and Complete(), which Begins a statement, flushes each tree and calls SetPrimeRoot or SetAlternateRoot by the root value. Transactions.cs:248-257 defines IRestoringTrees with its own PrimeRoot = -1 and Edited as a (BTree Tree, int Root) tuple list. PagedFile.FlushRestored (PagedFile.cs:719) repeats the flush-and-route loop for that tuple. KeyedStore.RollBack (KeyedStore.cs:401-425) repeats Begin, discard-on-refusal and flush a third time, and PagedFile.Retire (PagedFile.cs:650) a fourth. A change to how a root is routed, for example a new root kind such as the HOLDINGS root, or the discard order after a refused flush, must be made in each loop. The two PrimeRoot constants can drift apart silently, and IndexedConnector.PrimeKey (IndexedConnector.cs:67) aliases only the TreeChange one.

**Measured how:** R2 batch finding `runtime-io-6--duplication--f2#1` (pair runtime-io-6--duplication), read in the pinned tree at 9e65164eb3a9; skeptics rule upheld, scenario upheld, site upheld.

**Skeptics' corrections applied:** site lens: sites ["src/WiseOwl.Cobol.Runtime/IO/Store/StatementLanding.cs:7-10", "src/WiseOwl.Cobol.Runtime/IO/Store/StatementLanding.cs:50-85 (StatementLanding.Complete)", "src/WiseOwl.Cobol.Runtime/IO/Store/Transactions.cs:248-258 (IRestoringTrees)", "src/WiseOwl.Cobol.Runtime/IO/Store/PagedFile.cs:719-727 (PagedFile.FlushRestored)"] -> ["src/WiseOwl.Cobol.Runtime/IO/Store/StatementLanding.cs:7-10", "src/WiseOwl.Cobol.Runtime/IO/Store/StatementLanding.cs:50-85 (StatementLanding.Complete)", "src/WiseOwl.Cobol.Runtime/IO/Store/Transactions.cs:248-258 (IRestoringTrees)", "src/WiseOwl.Cobol.Runtime/IO/Store/PagedFile.cs:719-727 (PagedFile.FlushRestored)", "src/WiseOwl.Cobol.Runtime/IO/KeyedStore.cs:401-425 (KeyedStore.RollBack)", "src/WiseOwl.Cobol.Runtime/IO/Store/PagedFile.cs:693-715 (PagedFile.Retire)"] | site lens: members ["WiseOwl.Cobol.Runtime.IO.Store.TreeChange", "WiseOwl.Cobol.Runtime.IO.Store.IRestoringTrees", "WiseOwl.Cobol.Runtime.IO.Store.PagedFile.FlushRestored", "WiseOwl.Cobol.Runtime.IO.Store.StatementLanding.Complete"] -> ["WiseOwl.Cobol.Runtime.IO.Store.TreeChange", "WiseOwl.Cobol.Runtime.IO.Store.IRestoringTrees", "WiseOwl.Cobol.Runtime.IO.Store.PagedFile.FlushRestored", "WiseOwl.Cobol.Runtime.IO.Store.PagedFile.Retire", "WiseOwl.Cobol.Runtime.IO.Store.StatementLanding.Complete", "WiseOwl.Cobol.Runtime.IO.KeyedStore.RollBack"]

**Target:** IRestoringTrees.Edited returns IReadOnlyList<TreeChange> and its PrimeRoot constant is deleted; PagedFile.FlushRestored and the StatementLanding.Complete loop become one TreeChange flush-and-route method on PageStatement or StatementLanding; KeyedStore.RollBack and PagedFile.Retire call it

**Design reference:** DESIGN-architecture-review §8.1.

**The wave's contract:** every caller changes in the same change (CLAUDE.md rule 4: no alias, shim or forwarder); the drift test that pinned the thing goes with it, or a new boundary gets one; the DESIGN-architecture-review §4 oracle (`python scripts/arch/compare_oracle.py`) proves neutrality; a change that changes behavior is a `kind: defect` lead for the fix lane, never part of the wave (PB2119).
