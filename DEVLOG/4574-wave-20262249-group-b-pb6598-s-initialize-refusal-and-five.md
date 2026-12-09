## Entry 4574 — 2026-12-09 07:29 PST — Wave 20262249 group B: PB6598's INITIALIZE refusal, and five PB1754 restructurings (PB6506, PB6465, PB6451, PB6536, PB6490)

**PB6598, an adjudication and a refusal.** The re-probe at 56172dc27b compiled `INITIALIZE WS-ROW` over `05 WS-ROW OCCURS DYNAMIC
CAPACITY IN WS-CAP FROM 2` (EXIT 0) while the same statement over `OCCURS 2` drew COBOL2270. §2023:8.4.2.3.3 SR5 ("Each table
element reference shall be subscripted except when such reference appears:") names seven contexts, and INITIALIZE is none;
§2023:14.9.20.4 GR10 exists (the filing had not found it) and speaks of "a group containing a dynamic-capacity table", the group,
never the unsubscripted element. So the verdict is a refusal: the position-specific admission (`ResolveAdmittingWholeDynamicTable`,
`Identify`'s `wholeDynamicTable` arm, `ResolveReceiving`'s flag and `InitializeBinder`'s whole-table expansion) is deleted, and
identifier-1 meets SR5 through the one subscript reading. The new refusal golden is
`pb6598-initialize-dynamic-table-element-not-subscripted` (COBOL2270 at 2014 and 2023); `dyn_initialize`,
`w69z_pb1047_shadowed_dynamic_table` and the PB5932 LINKAGE golden now initialize the containing group, with the same expected
output; the debug-facility test of the removed shape is gone with it, and D-DEBUG-WHOLE-TABLE no longer lists INITIALIZE.

**PB6506.** The crefs, `<c>` tags and design prose that still named `SymbolTable` as the owner of members steps 9-13 moved now
name `ReportNames`, `FileNames`, `CommunicationNames`, `ConfigurationNames`, the top-level `Declarations` and `DebugRegisterNames`;
the sweep found three more in INTERPROGRAM_DESIGN and two in DESIGN-listing.

**PB6465.** PB6468 had already made the TYPE and SAME AS composition `TypeExpansion`; the usage and sign inheritance walks (about
460 lines) were still on `DataBinder.cs`. They are `DescriptionInheritance` now (`DataBinder.Inheritance`), driven by the two
passes, `TypeExpansion` and the completion-ahead path, which keeps only its memo. The move named seven stored 1985 code reads'
members; their 20 reader probes and the 2 refuter probes found were re-run at --std 85 (every diagnostic code and bracketed value
the reads recorded printed again) and re-imported at the new pin (slice `1985-c12-pb6465`; `code_reads.py --check 1985` GREEN;
`code_read_landing.py`: no stored read names moved code). 40 inventory rows were re-sited by witness-only batches.

**PB6451.** `PictureLocaleOf` and `SignSpecOf` decode the PICTURE LOCALE phrase and the SIGN clause once for a data description
entry and a report group entry (§2023:13.15.4 GR2).

**PB6536.** `EcBinder.RaiseDeclarations.cs`, a partial of the statement binder that held only static rule tables, is the static type
`Binding/StatementRaiseDeclarations.cs`; the EC-EXTERNAL trio is one model table, `ExternalConditions`, which the checking fold's
mask (it hand-listed the trio) and the emitter read, so the `EcEmitter -> EcBinder` edge pair is gone (walkUses 2 -> 1). 13
inventory rows re-sited.

**PB6490.** `BoundRelational.Op`, `BoundLogical.Op` and `BoundKeyedStart.Op` carried C# operator text. `RelationalOperator` moved to
`Frontend.Common`, `LogicalOperator` joined the bound tree, every producer passes the relation, `ConditionBinder.BoundOperatorOf` is
deleted, and the C# lowering spells both enums in one place, `Lowering.Emit.CSharpOperators`. The L9 contract row loses the
three members. 19 inventory rows re-sited.

**Self-review.** Architecture: each move is one owner per mechanism, and no bound node carries C# text it did not carry before
(it carries less). Full code: the refusal is the cited SR5 itself, asked through the one subscript reading; the moved bodies changed
only their receiver. Performance: none of the moves adds an allocation on a hot path (`ExternalMaskAt` folds a three-row table once
per unit). Duplication: the EC-EXTERNAL trio, the locale and sign decoders and the operator spelling are each written once now.

**Not done here, for a successor (the group's other five notes):** PB6309 (the transparent statement layers as a node property),
PB6383 (one address-identifier binder), PB6382 (one READ phrase binder), PB6319 (SendingValueTemp's three concerns), PB6466
(BindEntry's 917 lines).

**Targeted tests:** Unit whole project 43660/43661 after PB6465 (the one red, a stale constructs-row reference, fixed); the
golden filters for INITIALIZE/dynamic tables (147, then 8/8), the usage/sign/TYPE/SAME AS/report-group/LOCALE goldens (679/679),
the EC raise registry and traceability set (41 RepoDrift, 185 Unit, 80 Conformance), the relational goldens and classes (1012
Conformance, 19 RepoDrift); the final verdict lines are in the branch's report.

