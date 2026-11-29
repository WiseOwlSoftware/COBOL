## The architecture census computes DESIGN-architecture-review §8.2 rules 2 and 3 (PB2351)

**What was missing.** §8.2 rule 6 asked the census to compute rules 1-3 so their counts stop being text scans; only
rule 1 (`folderNamespace`) was computed. Re-probed on this tree: neither `tools/ArchCensus` nor `scripts/arch/census.py`
carried any accessibility, base or file-name fact, the newest record (`bf3660ef65bc`) had no layout column, and
`file_census_notes.py` knew no rule 2 or 3 kind, so the design's "178 multi-type files, 22 misnamed" were still the R1
text scan and no note could be filed for them.

**The facts (host).** `RawType` gains the type's declared `Accessibility`, its direct `Bases` (the base class unless
object, ValueType or Enum, and the interfaces its own base list names; a record's synthesized `IEquatable<itself>`
excluded) and `Closed` (the C# `closed` modifier, read from the declaration's syntax). Two new rule-fixture arms plant
a closed root, a leaf, a record, an interface, an enum and a generic base and read both facts back; the first run
caught the synthesized `IEquatable` and the fixture now pins its exclusion.

**The rule (census.py).** `file_layouts` is the one statement: per authored file, its top-level types, the public ones,
the ones it is named for (`names_file`: the stem is the type's name, or the name and a partial's concern), and its
family. A public type beside the file's own type is in the family when it names that type as a direct base (the rule
`SharedHarnessLayoutDriftTests` already held for tests/_shared/). A file named for none of its types is a family file
of a closed root declared elsewhere when the one `closed` base most of its public types share, at least two, is that
root. That is the design's `BoundCall.cs` example, leaves of `BoundStatement`. The first census run required all
public types to share the root, which made `BoundCall.cs` misnamed because of its `BoundCallArg`; the second makes
`BoundCallArg` the one stray, the companion case only the Move wave can judge. Rule 2 breaks when more than one type
is public and one is outside the family; rule 3 when the file is named for no type and is no family file. The record's
type table gains `files`, `publicTypesInFile` (one count per file) and `fileNameMatches` (null for a nested or
generated type), its summary `authoredFiles`, `multiTypeFiles` and `misnamedFiles`, and the findings one
`multi-type-file` or `misnamed-file` entry per file. These are the kinds the targets record's `BoundTree.cs` claim
names. Five new self-test arms.

**The filing (file_census_notes.py).** Both kinds file one note per (kind, folder), because a split or rename inside
one folder keeps every namespace. They file ONLY with `--targets`: without the design claims, `BoundTree.cs` (claimed
by PB2393/PB2394) would be filed twice, so a run without it reports them `layout-needs-targets`. A claim on a path the
tree lacks is now refused, as a step's file already was, because it would match no finding. The self-test drives all
of it.

**The record.** Census `ea506a02d2de` (RECORDED): 1,075 authored files, 186 break rule 2 (in 35 folders) and 32 break
rule 3 (in 19), so filing them would make 54 notes. `architecture-edges.json` is ratcheted to the record
(`WISEOWL_COBOL_ARCH_EDGES_RATCHET=1`); only the key changed. DESIGN-architecture-review §8.2 rules 2, 3, 5 and 6 and the
§8.7 row now carry the computed rule and counts.

**Not filed yet.** The one targets record names 116 paths the tree lacks (pre-PB3837 `Cobol.Net.*` names, and files
later waves moved), so `--targets` refuses today. Refreshing it is a design-record task, reported as a lead.

**Self-review.** Architecture: the host reports facts only and `census.py` owns the policy. `simple_name` is now shared
with `responsibilities` instead of a second copy. The tests/_shared rule stays in its drift test until the columns
reach the reader projects (§8.2 Tests). Full code: the family arms agree between the census and the drift test for an
own-type family. Performance: one pass over the types, with no hot path. Duplication: none added.

**Tests.** `census.py --self-test` PASS (35 arms); `ArchCensus --self-test` PASS (7 arms); `file_census_notes.py
--self-test` OK / R2 OK; RepoDrift `ArchCensusDriftTests|ArchitectureEdgesDriftTests|ArchReviewFleetDriftTests|
SelfTestArmSource` 19/19 passed. The new `TheNewestRecord_ComputesTheLayoutRules` was red on the old record ("has no
column for [files, publicTypesInFile, fileNameMatches]").
