## PB6954: WOCA0006 judges members, the unit the family table owns

**The mechanism.** The emit families own members (`FamilySource.Member`), but analyzer WOCA0006
(`ConvertedFamilyRawTextAnalyzer`, PB6857) judged whole files from `Tree/ConvertedFamilySources.txt`, while the ratchet's
`NoMemberOfAConvertedOrLoweredFamilyWritesRawText` re-judged the same rule per member at test time. Two mechanisms, two
granularities: a file that holds two families' members (`Verbs/AcceptDisplayEmitter.cs`, Display and Accept;
`DispatchEmitter.EmitDispatchMethod`, the ProgramShell member that opens every statement family's text run) could not
hold a Converted family beside an Unconverted member, and that blocked plan r2 P3's wiring (PB6939).

**The re-probe.** On this tree the old analyzer read a table line `path#Member` as a path and refused it as stale
(WOCA0008): the table could not name a member. With the fix, a planted table line
`src/WiseOwl.Cobol.Lowering/Verbs/AcceptDisplayEmitter.cs#AcceptDisplayEmitter.EmitDisplay` over the real lowering build
refused exactly `EmitDisplay`'s two raw calls (`AcceptDisplayEmitter.cs(55,13)` `CodeWriter.Node`, `(61,9)` `CodeWriter.Line`)
and none of `EmitAccept`, `EmitAcceptDevice` or `EmitAcceptTemporal`, and a line naming `#AcceptDisplayEmitter.EmitGone`
was refused WOCA0008 "names no member of its file". The probe line was removed.

**The fix.** One granularity, one mechanism. A table line is a path (the whole file) or `path#Type.Member`, written from
`FamilySource.TableEntry`; `ConvertedFamilyRawTextAnalyzer.Owns` states what a member entry owns (the member, its
overloads, a nested type's members), and `MemberKey` keys a raw-text site by the member that holds it (a lambda or local
function by its member, an accessor by its property or event) in the ratchet's key shape. WOCA0008 also refuses a member
entry that owns no member of its file. The analyzer now covers every raw-text form the ratchet counts (a run's `Close`, the
builder's hatch doors, a hatch node by `new`), so the ratchet's test-side copy (`SitesOfConvertedFamilies` and its two
tests) and `FamilySource.Owns` are deleted. `AcceptDisplayEmitter.cs` is partitioned by member between the Display and
Accept rows. DESIGN-emit-tree.md section 9 states the rule; DESIGN-backend-abstraction.md and the implementer's agent
definition follow.

**Tests.** `ConvertedFamilyRawTextAnalyzerTests` gains a shared-file test (owned overloads, a lambda, a property accessor,
a nested type's local function refused; another family's member and a name-prefix member accepted), the ownership rule,
the run/hatch-door/hatch-node forms and a stale member entry; `EmitFamiliesDriftTests` holds the table equal to
`TableEntry` of every Converted and Lowered source. No inventory row: process only.
