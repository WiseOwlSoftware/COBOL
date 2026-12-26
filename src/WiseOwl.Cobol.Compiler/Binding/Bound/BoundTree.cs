// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Frontend.Common;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
//  The WiseOwl COBOL bound semantic tree (DESIGN §2). The binder resolves every reference to a Place, every
//  literal to typed text, and every condition/expression to a bound node ONCE — so the backend (and future
//  desugar passes + the G4 PC dispatcher) walk this tree WITHOUT re-touching the ANTLR parse tree. No bound node
//  holds a raw parse context. Control-flow *emission* (sequential paragraph calls now, the dispatcher at G4) is the
//  backend's concern; this tree faithfully represents the program's paragraph/statement structure.
// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════

/// <summary>A bound program unit: its paragraphs in source order — declarative sections FIRST (sharing the one
/// pc space, DESIGN §14.5), then the nondeclarative body starting at <paramref name="EntryPc"/>
/// (ISO §2023:14.2.3 GR1 — execution begins with the first nondeclarative procedure). <paramref name="Declaratives"/>
/// carries the program's USE AFTER STANDARD ERROR/EXCEPTION sections (ISO §2023:14.9.49; empty/null when none).</summary>
public sealed record BoundProgram(
    IReadOnlyList<BoundParagraph> Paragraphs,
    int EntryPc = 0,
    IReadOnlyList<BoundDeclarative>? Declaratives = null,
    EcFeatures? Ec = null,
    IReadOnlyList<BoundMethod>? Methods = null,
    IReadOnlyList<BoundDebugSubject>? DebugSubjects = null,
    // The data-name, ALL REFERENCES OF and cd-name USE FOR DEBUGGING targets (X3.23-1985 USE FOR DEBUGGING general rules 5, 6 and 8;
    // docs/CONTROL_FLOW_DESIGN.md D20) and the DEBUG-CONTENTS width the register is declared with (general rule 15).
    IReadOnlyList<BoundDebugTarget>? DebugTargets = null,
    int DebugContentsWidth = DebugItem.MinContentsWidth,
    // The DEBUG-SUB-n members (general rule 10: PICTURE S9999 SIGN IS LEADING SEPARATE): the emitter declares each profile.
    IReadOnlyList<DataItem>? DebugSubRegisters = null,
    // The exception-checking (Format-3) PERFORM handler pc-ranges (imp-2/3/4) appended above the main pc space
    // (ISO §2023:14.9.28.4 GR17). F3HandlerBasePc is the first such pc (null when the unit has none — the byte-identity
    // gate: a non-F3 unit adds zero synthetic pcs and needs no fall-through wall); F3HandlerOwners[pc - base] is the
    // owning PERFORM's PerformId (the EXIT-PERFORM / handler-region context). Set by the pc-range synthesis wave.
    int? F3HandlerBasePc = null,
    IReadOnlyList<int>? F3HandlerOwners = null,
    // The unit's PROCEDURE DIVISION header RAISING phrase (§2023:14.2.1), every element in written order. Its object-class and
    // interface targets are the "applicable class or interface … specified in the RAISING phrase of the procedure
    // division header in the activating element" §2023:14.6.13.1.5's EXIT/GOBACK item 3 tests when automatic propagation
    // re-propagates an exception OBJECT; the whole phrase is §2023:8.13's "exceptions that may be raised by
    // the runtime element", which the unit's repository record states (DESIGN-external-repository §6.1).
    // Empty for a class unit: each METHOD carries its own (OoMethodSymbol.Raising).
    IReadOnlyList<RaisingTarget>? Raising = null,
    // The COBOL-85 segment-number of each pc's section (§1985:XVI.3.2.4 GR1), null unless a section of the
    // unit is an independent segment (50 through 99, GR3), which only COBOL-85 can write: the emitter returns an independent
    // segment's ALTERed GO TOs to their initial state when control enters it from another segment (§1985:XVI.1.4.3;
    // docs/CONTROL_FLOW_DESIGN.md D4). Built by ProcedureTableBuilder.SegmentsPerPc.
    IReadOnlyList<int>? Segments = null);

/// <summary>One <c>USE FOR DEBUGGING ON procedure-name / ALL PROCEDURES</c> subject procedure (X3.23-1985 debug
/// module; deleted 2002, absent ISO 2023 — modeled only at <c>--std 85</c>, VCR Table 7 row 7.17). The emitter
/// injects, at <paramref name="SubjectPc"/>'s dispatcher entry, a call that space-fills DEBUG-ITEM, sets
/// DEBUG-LINE (<paramref name="SourceLine"/>) / DEBUG-NAME (<paramref name="SubjectName"/>) / DEBUG-CONTENTS (the
/// transfer cause), then runs the debugging declarative body over the bounded pc range
/// [<paramref name="SectionStartPc"/>..<paramref name="SectionEndPc"/>]. A subject is never in a debugging section: a
/// debugging declarative is never debugged, matching ALL PROCEDURES's exclusion of the debugging sections themselves
/// (DB101A "USE PROCEDURE NOT EXECUTED"); a USE procedure of another declarative section is a subject
/// (§1985:XV.3.2.4 GR21). A SECTION subject (<paramref name="IsSection"/>) triggers at the section's first pc, named by the
/// section; a paragraph subject at its own pc: one procedure-name is one trigger point, so several subjects share a pc
/// (a section and its first paragraph). A section subject runs only when control reaches the section from OUTSIDE it (<paramref name="SubjectEndPc"/>
/// is the section's last pc, -1 for a paragraph subject): a transfer from one of its own paragraphs, a loop back to its first paragraph,
/// is no new execution of the section (§1985:XV.3.2.4 GR3a). The data-name, ALL REFERENCES OF and cd-name
/// targets are <see cref="BoundDebugTarget"/>s (docs/CONTROL_FLOW_DESIGN.md D20), and so is the file-name target.</summary>
public sealed record BoundDebugSubject(
    int SubjectPc,
    string SubjectName,
    int SourceLine,
    int SectionStartPc,
    int SectionEndPc,
    bool IsSection = false,
    int SubjectEndPc = -1);

/// <summary>The kind of a <see cref="BoundDebugTarget"/> (X3.23-1985 USE FOR DEBUGGING general format).</summary>
public enum DebugTargetKind
{
    /// <summary><c>USE FOR DEBUGGING ON identifier-1</c> — general rule 6: the section runs after a statement that changes the item.</summary>
    DataName,
    /// <summary><c>USE FOR DEBUGGING ON ALL REFERENCES OF identifier-1</c> — general rule 5: the section runs after every statement
    /// that explicitly references the item.</summary>
    AllReferences,
    /// <summary><c>USE FOR DEBUGGING ON cd-name-1</c> — general rule 8: the section runs after the communication statements it lists.</summary>
    CdName,
    /// <summary><c>USE FOR DEBUGGING ON file-name-1</c> — general rule 2: the section runs after the OPEN, CLOSE, READ, DELETE and START
    /// that reference the file.</summary>
    FileName,
}

/// <summary>One <c>USE FOR DEBUGGING</c> target that is a data item, a communication description or a file, with the debugging section
/// it runs (X3.23-1985 debug module general rules 2, 5, 6 and 8; docs/CONTROL_FLOW_DESIGN.md D20). <paramref name="Name"/> is what
/// DEBUG-NAME holds (general rule 13): the name as written, its qualifiers joined by OF or IN. Exactly one of
/// <paramref name="Item"/> (the data item), <paramref name="CdKey"/> (the communication description's key) and <paramref name="File"/>
/// (the file) is set, by <paramref name="Kind"/>. The section runs over the bounded pc range [<paramref name="SectionStartPc"/>..<paramref name="SectionEndPc"/>].
/// <paramref name="Register"/> is set when identifier-1 is a runtime-sourced counter register (LINAGE-COUNTER, LINE-COUNTER, PAGE-COUNTER), which is
/// no <see cref="Place"/>: the <see cref="BoundLinageCounterRef"/> or <see cref="BoundReportCounterRef"/> a statement's read of that register binds to
/// (<see cref="BoundReferences"/> yields it as a register reference), the identity the planner matches and DEBUG-CONTENTS reads. A PAGE-COUNTER target
/// also carries <paramref name="Item"/>, the report's counter item, which the receiving <see cref="ReportPageCounterPlace"/> of a store names.</summary>
public sealed record BoundDebugTarget(
    DebugTargetKind Kind,
    string Name,
    DataItem? Item,
    string? CdKey,
    int SectionStartPc,
    int SectionEndPc,
    FileModel? File = null,
    BoundExpr? Register = null)
{
    /// <summary>Whether <paramref name="read"/> is a read of the counter register this target names: the same file's LINAGE-COUNTER, or the same
    /// report's LINE-COUNTER or PAGE-COUNTER.</summary>
    public bool NamesRegister(BoundExpr read) => (Register, read) switch
    {
        (BoundLinageCounterRef mine, BoundLinageCounterRef theirs) => ReferenceEquals(mine.File, theirs.File),
        (BoundReportCounterRef mine, BoundReportCounterRef theirs) => ReferenceEquals(mine.Report, theirs.Report) && mine.IsPage == theirs.IsPage,
        _ => false,
    };
}

/// <summary>When a <see cref="DebugFire"/> runs relative to the statement it was planned for (X3.23-1985 USE FOR DEBUGGING general
/// rules 5, 6 and 8).</summary>
public enum DebugWhen
{
    /// <summary>Immediately after the statement (rule 5 d, rule 6 c, rule 8).</summary>
    After,
    /// <summary>After the verb's own action and before the imperative statements of its conditional phrases: a RECEIVE that took
    /// its data (rule 8 b: "that does not result in the execution of the NO DATA imperative-statement"). The verb's emitter lands it.</summary>
    AfterAction,
    /// <summary>Immediately before the I-O of a WRITE or REWRITE and after the implicit move of its FROM phrase (rule 5 a, 6 a). The
    /// verb's emitter lands it.</summary>
    BeforeIo,
    /// <summary>Immediately before the statement transfers control (rule 5 b: GO TO DEPENDING ON).</summary>
    Before,
    /// <summary>After each initialization of a PERFORM VARYING or AFTER level's induction variable (rule 5 c, 6 b).</summary>
    LoopInit,
    /// <summary>After each modification of a PERFORM VARYING or AFTER level's induction variable (rule 5 c, 6 b).</summary>
    LoopAugment,
    /// <summary>After each evaluation of a PERFORM UNTIL, VARYING or AFTER level's condition (rule 5 c, 6 b).</summary>
    LoopTest,
}

/// <summary>One run of a debugging section that a statement causes: <paramref name="Target"/> is the USE target,
/// <paramref name="Referenced"/> the place through which the statement references it (DEBUG-CONTENTS reads it, DEBUG-SUB-n are its
/// occurrence numbers), <paramref name="When"/> the moment, and <paramref name="Level"/> the PERFORM level a loop-phase fire belongs to.
/// <paramref name="Phrases"/> are the indices (<see cref="IBoundEvaluatedPhrases"/>) of the conditional phrases the referenced operand is written in, or null when
/// the statement evaluates the operand outright: the section runs only when one of those phrases was evaluated (rules 5 and 6: "If identifier-1 is
/// specified in a phrase that is not executed or evaluated, the associated debugging section is not executed"). A file-name fire references no
/// place: <paramref name="Referenced"/> is null and <paramref name="Contents"/> says what DEBUG-CONTENTS holds (general rule 23 c and d).
/// <paramref name="WhenStored"/>: the fire of the item alone (general rule 6 c: the statement "causes the content of the data item … to be changed"), which an
/// ON SIZE ERROR path that left the item unchanged does not cause (§1985:VI.6.4.2): it runs only when the statement stored into the item.</summary>
public sealed record DebugFire(BoundDebugTarget Target, Place? Referenced, DebugWhen When, int Level = 0, IReadOnlyList<int>? Phrases = null,
    DebugContents Contents = DebugContents.Referenced, bool WhenStored = false);

/// <summary>What DEBUG-CONTENTS holds for a <see cref="DebugFire"/> (X3.23-1985 USE FOR DEBUGGING general rules 23 and 24).</summary>
public enum DebugContents
{
    /// <summary>The image of <see cref="DebugFire.Referenced"/>: the data item (rule 24 c) or the cd-name's area (rule 23 e).</summary>
    Referenced,
    /// <summary>The file's record area: "For READ, DEBUG-CONTENTS contains the entire record read" (rule 23 c).</summary>
    FileRecord,
    /// <summary>Spaces: "For all other references to file-name-1, DEBUG-CONTENTS contains spaces" (rule 23 d).</summary>
    Spaces,
    /// <summary>The storage image of a counter register (<see cref="BoundDebugTarget.Register"/>): "the content of the data item referenced by
    /// identifier-1" (rule 24 c), which no place stands for.</summary>
    Register,
}

/// <summary>⛔ A STATEMENT THAT CAUSES DEBUGGING SECTIONS TO RUN (X3.23-1985 USE FOR DEBUGGING general rules 5-8; docs/CONTROL_FLOW_DESIGN.md
/// D20). Made by <c>StatementBinder.BindStatement</c>, the one funnel every statement passes through, exactly when a data-name,
/// ALL REFERENCES OF or cd-name target is referenced by the statement ITSELF — a statement nested in it is a statement of its own
/// (rule 7: "each individual occurrence of an imperative verb identifies a separate statement for the purpose of debugging") and
/// carries its own node. The planner (<c>DebugTriggerPlanner</c>) decides every <see cref="DebugFire"/>; the emitter only places them.
/// A program without such a target binds byte-identically (no node).
///
/// <para>⛔ THE REFERENCES A FIRE DESCRIBES ARE IDENTIFIED ONCE, WHEN THE STATEMENT BEGINS (§1985:IV.4.3.8: a subscript is "evaluated only once as the first operation of the
/// execution of that statement"; §1985:XV.3.2.4 GR14 and GR24): <see cref="Identify"/> is the identification point (<see cref="BoundIdentify"/>) that evaluates each
/// run-time address fragment of those references into a statement local before anything of the statement runs, and every <see cref="DebugFire.Referenced"/> reads the
/// locals. <see cref="Identifications"/> holds, for each reference the statement itself holds, what a rule that identifies it AGAIN reads or runs.</para></summary>
public sealed record BoundDebugTriggered(BoundStatement Inner, IReadOnlyList<DebugFire> Fires, int SourceLine) : BoundStatement, IBoundStatementLayer
{
    /// <inheritdoc/>
    public IEnumerable<BoundStatement> Layered() => [Inner];

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with { Inner = map(Inner) };

    /// <summary>The statement-start identification of the fires' references; null when no fire's reference holds a run-time fragment.</summary>
    public BoundIdentify? Identify { get; init; }

    /// <summary>The re-identifications of the references the statement holds; empty when <see cref="Identify"/> is null.</summary>
    public IReadOnlyList<DebugIdentification> Identifications { get; init; } = [];
}

/// <summary>⛔ ONE REFERENCE OF A DEBUG-TRIGGERING STATEMENT IDENTIFIED AGAIN (§1985:IV.4.3.8, "unless otherwise specified by the rules for a statement"): <paramref name="Written"/> is the
/// place the statement holds (by reference identity), <paramref name="AtStore"/> that place with each run-time fragment assigned into the local its statement-start
/// identification evaluated it into (<see cref="IdentifyingLocal"/>) — the place a verb whose rules identify a receiver "immediately before the data is moved to the respective
/// data item" (§1985:VI.6.19.4 GR2; §1985:VI.6.4.6 GR2; §1985:VI.6.11.4 GR4; §1985:VI.6.23.4 GR3d) stores through, so the store and the section share one identification — and
/// <paramref name="Again"/> the step that assigns those locals where an implicit statement of its own begins (INITIALIZE's, §2023:14.9.20.4 GR3).</summary>
public sealed record DebugIdentification(Place Written, Place AtStore, BoundIdentify Again);

/// <summary>One bound METHOD of a class body (ISO §2023:11.7; OO deep-dive — the emit-into-a-type spine): its
/// contiguous pc range in the class's ONE dispatch space. The emitted public method runs
/// <c>__Dispatch(EntryPc, EndPc)</c> — the exit bound IS the method's LAST paragraph, so falling off the end
/// is the implicit method return, never a run into a sibling method's paragraphs (the legacy trap-#4 guard,
/// ported from CilEmitter's exit-bounded ranges). <paramref name="EntryPc"/> &gt; <paramref name="EndPc"/> ⇔
/// an empty method body (emitted as an empty C# method — no dispatch call at all). <paramref name="ClrName"/> is the
/// method's allocated CLR name (<c>OoMethodSymbol.ClrName</c>), the same for every backend.
/// <paramref name="Declaratives"/> are the method's own USE declaratives in source order (ISO §2023:14.2.2 SR10 admits
/// Format 1 in a method definition): §2023:14.9.49.4 GR3 selects over "the USE statements in the source element", and GR4 a) makes the
/// method the source element for its statements; a method is contained in no source element with a procedure division of its own
/// (§2023:14.2.2 SR12, SR13), so no GR4 b) GLOBAL walk exists. They sit on the bound method, beside its statements, never on the method's
/// signature record.</summary>
public sealed record BoundMethod(string CobolName, string ClrName, int EntryPc, int EndPc, IReadOnlyList<BoundDeclarative> Declaratives);

/// <summary>What of the EC exception-condition model (ISO §2023:14.6.13; CONDITIONS_EXCEPTIONS_DESIGN) a
/// bound program actually USES — the emitter's gating summary: every piece of EC machinery (the int-returning
/// <c>__RunUse</c>, <c>__EcDispatch</c>, <c>__IoCheckEc</c>, the entry-wrapper fatal catch, the
/// <c>WiseOwl.Cobol.Runtime.Exceptions</c> using) is emitted ONLY when the group uses the feature, so an EC-free
/// program's generated source is byte-identical to a pre-EC build (the zero-scaffolding invariant, SSOT §18.16).</summary>
public sealed record EcFeatures(
    bool HasChecked,      // any statement bound under enabled >>TURN checking (a BoundEcChecked with an enabled name exists)
    bool HasIoChecked,    // any I-O statement with an enabled EC-I-O name (needs the generated __IoCheckEc)
    bool HasRaise,        // a RAISE statement (§2023:14.9.29)
    bool HasResume,       // a RESUME statement (§2023:14.9.33)
    bool HasF3,           // a USE AFTER EXCEPTION CONDITION declarative (§2023:14.9.49 F3 — needs __EcDispatch)
    bool HasEcFunctions,  // a FUNCTION EXCEPTION-STATUS/-LOCATION/-STATEMENT reference (§2023:15.28–15.33)
    bool HasRaising,      // a GOBACK/EXIT … RAISING (§2023:14.9.18 / §2023:14.9.14)
    bool HasF3Perform = false)  // an exception-checking (Format-3) PERFORM (§2023:14.9.28 F3 — installs __EcPerform + the frame stack)
{
    /// <summary>Any EC-model feature present (drives the group-level <c>_ecActive</c> gate). HasF3Perform is
    /// included so the int-returning <c>__RunUse</c> (the pc-range handler invoker the interceptor depends on) is
    /// emitted even for an F3 PERFORM whose imp-1 uses no OTHER EC feature (e.g. <c>PERFORM CONTINUE WHEN
    /// EC-BOUND-SUBSCRIPT CONTINUE END-PERFORM</c>) — §2023:14.9.28.4.</summary>
    public bool Any => HasChecked || HasIoChecked || HasRaise || HasResume || HasF3 || HasEcFunctions || HasRaising || HasF3Perform;
}

/// <summary>One USE declarative section (ISO §2023:14.9.49): the pc <paramref name="Range"/> its use procedure spans
/// and its trigger scope. Format 1 (AFTER STANDARD ERROR/EXCEPTION): file-scoped (GR3a/GR5,
/// <paramref name="Files"/> non-empty) or open-mode-scoped (GR3b/GR6b–e, <paramref name="ModeIndex"/> = the
/// runtime <c>FileOpenMode</c> ordinal). Format 2 (BEFORE REPORTING): <paramref name="ReportGroup"/> names the
/// report group the procedure runs just before (GR8 — wired into the report engine's per-group hook at emission).
/// <paramref name="Global"/> is parsed and recorded; cross-program dispatch (GR4) is the post-CALL wave.
/// <para>⛔ <b>THE RANGE IS THE SECTION — there is no second, shape-derived "handler end"</b>.
/// §2023:14.9.49.3 SR1 makes the use procedure "the remainder of the section", §2023:14.4.2 ends that section only at the
/// next section header or END DECLARATIVES, and §2023:14.9.14.4 GR7's NOTE places the USE return mechanism after the
/// section's LAST paragraph ("an unnamed empty paragraph immediately following the last paragraph of the current
/// section, preceding any return mechanisms for that section" — the NOTE names USE as one of them). A handler end
/// chosen from paragraph SHAPE — a trivial EXIT/CONTINUE paragraph followed by a STOP RUN tail — executed the
/// selected declarative only in part on EVERY invocation path, so it is gone: this is the section's own
/// <see cref="PcRange"/>, produced once by <c>SectionInfo.CloseAt</c>.</para></summary>
public sealed record BoundDeclarative(
    string SectionName,
    PcRange Range,
    IReadOnlyList<FileModel> Files,
    int? ModeIndex,
    bool Global,
    ReportGroupModel? ReportGroup = null,
    IReadOnlyList<BoundExceptionSelector>? EcEntries = null,
    BoundEoOperand? Eo = null)
{
    /// <summary>Is <paramref name="pc"/> a paragraph of THIS declarative section — the "am I binding inside this
    /// declarative?" test (§2023:14.9.49.4 GR2 / the EXCEPTION-STATUS and BEFORE REPORTING scope questions). A
    /// declarative section is a physically contiguous run of the pc space (§2023:14.4.2: paragraphs flatten in source
    /// order and the section ends at the next section header or END DECLARATIVES), which is what makes the
    /// arithmetic test legal HERE and nowhere else — an arbitrary <see cref="PcRange"/> may be a legal INVERTED
    /// THRU range (§2023:14.9.28.4 GR6) for which containment means nothing.</summary>
    public bool Contains(int pc) => !Range.IsEmpty && pc >= Range.Start && pc <= Range.End;
}
// EcEntries: the Format-3 scope (ISO §2023:14.9.49.2 — USE AFTER {EXCEPTION CONDITION | EC} {ec-name [FILE f]…}…):
// each entry is one (exception-name, optional file) selector carrying its GR3 tier (BoundExceptionSelector, the shape a
// Format-3 PERFORM WHEN operand shares), consumed by the generated __EcDispatch selector's GR3c–g tiers. Null for Format 1/2 declaratives; an F3 declarative has empty Files / null ModeIndex,
// so the F1 __IoCheck switches naturally exclude it.
// Eo: Format 4's ONE operand (USE AFTER {EXCEPTION OBJECT | EO} {object-class-name-1 | interface-name-1},
// §2023:14.9.49.2 — the EC-OO wave). See BoundEoOperand: the two alternatives are ONE discriminated value, never
// two nullable fields, because §2023:14.9.49.4 GR14 tests them in two SEPARATE passes and a shape that lets one arm
// be forgotten is the shape that lost SR17 for a year. Each alternative carries its RESOLVED COBOL SYMBOL, never
// a rendered C# type name: choosing the C# spelling — and how MANY spellings one COBOL name selects — is the
// emitter's job.

/// <summary>The single operand of a Format-4 USE statement (ISO §2023:14.9.49.2): WHICH alternative of the format's
/// brace group was written, carrying that alternative's RESOLVED symbol. §2023:14.9.49.4 GR14 gives the two
/// alternatives two DIFFERENT tests in two SEPARATE passes — a) every object-class-name-1 in source order, and
/// only "otherwise, all of the USE statements in the source element are analyzed again" for b) every
/// interface-name-1 — so the discriminator is load-bearing at EMIT, not decoration.
/// <para>Both alternatives render as a C# type test over the alternative's own census of emitted types (see the
/// two cases); the pass structure and the per-pass census are the emitter's, in <c>EcEmitter</c>.</para></summary>
public closed record BoundEoOperand;

/// <summary>The object-class-name-1 alternative — ISO §2023:14.9.49.3 SR16, selected by §2023:14.9.49.4 GR14a: the
/// exception object "is a factory object or instance object of object-class-name-1 or of a subclass of
/// object-class-name-1". ONE clause naming BOTH object kinds, and a COBOL class is emitted as TWO DISJOINT C#
/// hierarchies (the instance class and its sibling <c>__FACTORY_…</c> singleton, each rooted at its base's
/// corresponding half) — so one COBOL class-name selects a SET of C# types, and the selector renders
/// <see cref="OoClassSymbol.FactoryOrInstanceClrNames"/>, the ONE census, as one C# or-pattern
/// (testing only the instance half would select no declarative for any factory exception object).</summary>
public sealed record BoundEoClass(OoClassSymbol Symbol) : BoundEoOperand;

/// <summary>The interface-name-1 alternative — ISO §2023:14.9.49.3 SR17, selected by §2023:14.9.49.4 GR14b: the
/// exception object "is described with an IMPLEMENTS clause that references interface-name-1". §2023:11.8.4 GR2
/// (instance objects) and §2023:11.4.4 GR2 (factory objects) make that a CLOSURE — a) the object's own IMPLEMENTS,
/// b) "the instance object implements an interface that inherits intf-1", c) "the class containing the instance
/// object inherits a class whose instance object implements intf-1" — and the emitter renders each emitted half
/// of a class with exactly that closure as its C# interface list (a COBOL INTERFACE-ID emits ONE C# interface,
/// carrying its own INHERITS as C# bases), so one test against
/// <see cref="OoInterfaceSymbol.ImplementedClrNames"/> realizes all three legs for both halves
/// (the interface alternative resolves through this one test, never through SR16's diagnostic).</summary>
public sealed record BoundEoInterface(OoInterfaceSymbol Symbol) : BoundEoOperand;

/// <summary>A bound paragraph: its COBOL name and its SENTENCES (each a statement list — the separator-period
/// boundaries are semantic: NEXT SENTENCE transfers to the point after the current sentence, ISO §2023:14.9.19.4 GR4
/// (the THEN phrase) and GR6 (the ELSE phrase) — the SAME transfer, stated once per arm).
/// Its pc index is its position in <see cref="BoundProgram.Paragraphs"/> — the G4 PC dispatcher transfers control
/// by that index. <paramref name="EndsSection"/>: the unnamed empty paragraph at the end of a section, where an EXIT SECTION
/// transfers control (§2023:14.9.14.4 GR7).</summary>
public sealed record BoundParagraph(string CobolName, IReadOnlyList<IReadOnlyList<BoundStatement>> Sentences,
    int SourceLine = 0, bool EndsSection = false)
{
    // SourceLine: the paragraph's LAST executable statement's source line — the X3.23-1985 DEBUG-LINE value when a
    // debug subject is reached by sequential FALL THROUGH (the causing statement is the one that completed and fell
    // through; DB101A "FALL-THROUGH-TEST" pins it to the preceding "MOVE 0 TO RESULT-FLAG.", :403-407). 0 when the
    // debug facility is inactive / the paragraph is empty (never read then). VCR Table 7 row 7.17.
    /// <summary>All statements in order (sentence boundaries flattened) — for consumers that don't care.</summary>
    public IEnumerable<BoundStatement> Statements => Sentences.SelectMany(s => s);
}

// ── Numeric expressions (scale-tracked at render time by the backend) ──────────────────────────────────────────

/// <summary>A bound numeric expression — a tree of resolved operands and operators (no parse context).</summary>
[BoundNode]
public closed record BoundExpr
{
    /// <summary>⛔ THE ARITHMETIC IN FORCE FOR THE OPERATION THIS EXPRESSION IS: under ARITHMETIC IS
    /// STANDARD, set on the root of an arithmetic expression or numeric or integer function that is an operation of its own
    /// (<c>NativeArithmeticOperations.IsOwnOperation</c>): true when one of its own operands has a usage of binary-char …
    /// float-extended (§2002:8.8.1.3), false when none has. Null otherwise: a nested expression is evaluated by the operation
    /// that covers it, and an expression of another arithmetic by what is in force. The binder bound it under the same
    /// decision (<c>BinderContext.OperationArithmetic</c>); the numeric and intrinsic renderers push it, so a statement whose
    /// operations disagree evaluates each by its own arithmetic.</summary>
    public bool? NativeArithmeticOperation { get; init; }

    /// <summary>Where the source writes it (<see cref="WrittenPositions"/>); unset for a node the compiler made.</summary>
    public WrittenAt WrittenAt { get; init; }
}

/// <summary>A numeric literal, kept as raw source text (e.g. <c>"3.5"</c>, <c>"-12"</c>); the backend scales it.
/// <paramref name="Carrier"/> is set only where the value is a BINARY floating-point carrier value that the text
/// merely images — the §2023:15.43 / §2023:15.58 / §2023:15.83 fold of a binary32 or binary64 usage's extreme.
/// The text is then the shortest decimal that ROUNDS to that value, the image a DISPLAY of the item shows, and is not the value:
/// the greatest binary32 is 340282346638528859811704183484516925440, which <c>3.4028235E+38</c> is above, and the greatest binary64
/// has 309 digits. §2023:15.43.4 RV2 returns the value "that may be represented in argument-1", so the backend evaluates such a
/// literal as an item holding that value is evaluated (<c>NumericRenderer.CarrierLiteral</c>), in every position, and reads the text
/// only for its characters.</summary>
public sealed record BoundNumLiteral(string Text, BinaryFloatCarrier? Carrier = null) : BoundExpr
{
    /// <summary>True when this literal is a FUNCTION-IDENTIFIER's value folded at bind time (a LENGTH of a fixed item,
    /// an algebraic extreme, a constant function) rather than a literal the source wrote. The fold keeps its origin
    /// because every syntax rule that asks "is this operand a literal?" is about the operand AS WRITTEN: a
    /// function-identifier references "the unique data item that results from the evaluation of a function"
    /// (§2023:8.4.3.2.1), never a literal, whatever the compiler can compute of its value. Set once, where every bound
    /// function result passes (<c>IntrinsicBinder.BindIntrinsicCore</c>), and carried to the operand by
    /// <c>IntrinsicBinder.OperandOf</c>.</summary>
    public bool FunctionValue { get; init; }

    /// <summary>True when the source wrote the figurative constant ZERO as the arithmetic operand (§2023:8.8.1.1), set by its one
    /// reading (<c>ExpressionBinder.ZeroOperand</c>). Enclosed in parentheses it is a boolean expression too
    /// (§2023:8.8.2), which the literal 0 is not: <c>RelationConditionBinder.CheckedRelational</c> asks it.</summary>
    public bool FigurativeZero { get; init; }

    /// <summary>The §2023:15.2 type of the folded function, set where the fold is made (<c>IntrinsicBinder.Folded</c>);
    /// null for a literal the source wrote. The folded TEXT does not carry the type: HIGHEST-ALGEBRAIC of a PIC ZZ9
    /// item folds to <c>999</c> and is a NUMERIC function (§2023:15.43.1), which §2023:8.4.3.2.3 SR11 refuses where an integer
    /// is required "even though a particular reference … might yield an integer value".</summary>
    public IntrinsicType? FunctionType { get; init; }

    /// <summary>The folded function (LENGTH, HIGHEST-ALGEBRAIC …), set where the fold is made
    /// (<c>IntrinsicBinder.Folded</c>); null for a literal the source wrote. DISPLAY's device form asks it: a fold GnuCOBOL
    /// makes too (<see cref="FunctionDeviceForm.Literal"/>) shows as the literal it is, and any other folded value shows as the
    /// returned value of the call it replaced.</summary>
    public IntrinsicFunction? FoldedFunction { get; init; }

    /// <summary>The decimal separator the source wrote the literal with — see
    /// <see cref="BoundNumericLiteral.DecimalSeparator"/>, to which <c>IntrinsicBinder.OperandOf</c> carries it.</summary>
    public char DecimalSeparator { get; init; } = '.';

    /// <summary>The operand this literal is - THE ONE mapping from a bound literal expression to its operand
    /// (<c>IntrinsicBinder.OperandOf</c>, <see cref="BoundComputedOperand.EnclosedOperand"/>): a folded function keeps saying so, and its
    /// type, and the source's decimal separator travels.</summary>
    public BoundNumericLiteral AsOperand() =>
        new(Text) { Carrier = Carrier, FunctionValue = FunctionValue, FunctionType = FunctionType, FoldedFunction = FoldedFunction, DecimalSeparator = DecimalSeparator };
}

/// <summary>The ISO/IEC 60559 binary interchange format a <see cref="BoundNumLiteral"/>'s value is exactly a value
/// of (binary32: COMP-1 / FLOAT-SHORT / FLOAT-BINARY-32; binary64: the other binary float usages).</summary>
public enum BinaryFloatCarrier { Binary32, Binary64 }

/// <summary>A reference to a numeric data item.</summary>
public sealed record BoundNumRef(Place Place) : BoundExpr
{
    /// <summary>The operand this reference is - THE ONE mapping from a bound item reference to its operand
    /// (<c>IntrinsicBinder.OperandOf</c>, <see cref="BoundComputedOperand.EnclosedOperand"/>).</summary>
    public BoundFieldOperand AsOperand() => new(Place);
}

/// <summary>A binary arithmetic node (<c>+ - * /</c>).</summary>
public sealed record BoundBinary(BoundExpr Left, char Op, BoundExpr Right) : BoundExpr;

/// <summary>Arithmetic negation.</summary>
public sealed record BoundNegate(BoundExpr Operand) : BoundExpr;

/// <summary>Exponentiation (<c>base ** exp</c>). <see cref="NegativeBaseRealRoots"/>: the COBOL-85 rule for a negative base is in
/// force, §1985:VI.6.2.3 GR5c's size error only when no real number is the result, rather than the integer-exponent rule of
/// §2023:8.8.1.2 GR6c (<c>DialectBehavior.NegativeBaseRequiresIntegerExponent</c>).</summary>
public sealed record BoundPower(BoundExpr Base, BoundExpr Exp, bool NegativeBaseRealRoots) : BoundExpr;

/// <summary>An INDEXED BY index-name read as its 1-based occurrence number (the C# <c>long</c> index field,
/// DESIGN §3.5). Valid in SET senders, SEARCH, relation conditions, and subscripts (ISO §2023:13.18.38).</summary>
public sealed record BoundIndexRef(string IndexField) : BoundExpr;

/// <summary>The LINAGE-COUNTER special register of <paramref name="File"/> (ISO §2023:8.4.3.14): a READ-ONLY unsigned
/// integer the I-O control system alone modifies (§2023:13.18.34.4 GR7b) — the current line within the page body. It is
/// runtime-sourced (the connector's counter, DESIGN's register-attaches-to-its-subsystem rule), never a
/// synthesized storage item; SR2 bars it from receiving positions (receiving resolution already fails loud).</summary>
public sealed record BoundLinageCounterRef(FileModel File) : BoundExpr;

/// <summary>A report's LINE-COUNTER or PAGE-COUNTER register (ISO §2023:8.4.3.15): an unsigned integer the Report
/// Writer Control System alone maintains (GR1–GR4) — runtime-sourced from the report's engine instance (the
/// register-attaches-to-its-subsystem rule, the <see cref="BoundLinageCounterRef"/> precedent), never a storage
/// item. SR3 bars LINE-COUNTER from receiving positions (receiving resolution rejects at bind).</summary>
public sealed record BoundReportCounterRef(ReportModel Report, bool IsPage, int Depth = 0) : BoundExpr
{
    /// <summary>The index of the report's engine among its declaring program's reports (<see cref="ReportModel.CsIndex"/>), the one fact of the report the lowering of a counter
    /// read needs.</summary>
    public int ReportIndex => Report.CsIndex;
}

// ⛔ THERE IS DELIBERATELY NO `BoundReportSumRef`: a SECOND way to read a sum counter, alongside the ordinary
// identifier machinery, would carry the counter's identity as a STRING — the entry's data-name — and two entries that
// legally share a name would share one counter. A sum counter is `Model.ReportSumCounterPlace`: one
// identity (the entry's ordinal, §2023:13.18.54.4 GR1), one accessor, and a RECEIVING side, which is what §2023:13.18.54.4
// GR12 ("It is permissible for procedure division statements to alter the content of sum counters") needs and a
// read-only BoundExpr could never have.

/// <summary>A report VARYING counter read (ISO §2023:13.18.64.4 GR3/GR4 — the per-repetition counter persists
/// through its occurrence and acts as a source item): a scale-0 integer, <paramref name="Counter"/> the compose-local
/// counter by its identity (<see cref="MethodLocal"/>), which the backend names where it declares it.
/// Produced only by the report-section compose emission (a counter is referable only within its entry, §2023:13.18.64.3
/// SR2).</summary>
public sealed record BoundVaryingCounterRef(MethodLocal Counter) : BoundExpr;

/// <summary>The value of one position of the place model (<see cref="Position"/>: a subscript's occurrence number, a cell table's component
/// ordinal, a window's byte offset), as the place's own access evaluates it: a scale-0 integer. The VALIDATE statement compares a condition's
/// reference with the occurrence of a table identifier-1 names through it (<see cref="StorageExtent.WithinAtRunTime"/>), so a reference to an
/// occurrence inside the operand reads the default value established for it and one outside reads the content (§2023:13.18.17.4 GR1).</summary>
public sealed record BoundPositionRead(Position Value) : BoundExpr;

/// <summary>An OCCURS DEPENDING table's CURRENT extent (ISO §2023:13.18.38.4 GR8 — "the rules of the OCCURS clause for a
/// sending data item", which §2023:15.50.4 RV4b / §2023:15.14.4 RV2b invoke): <paramref name="FixedWidth"/> plus
/// data-name-1's value × <paramref name="ElemWidth"/>, the value clamped to [<paramref name="MinOccurs"/>,
/// <paramref name="MaxOccurs"/>] with EC-BOUND-ODO set outside them (§2023:13.18.38.4 GR7). A scale-0 integer,
/// runtime-sourced from <paramref name="Depending"/> (data-name-1's place). Produced only by the LENGTH /
/// BYTE-LENGTH variable-length-group builder; the backend renders <c>CobolTable.OdoExtent</c> — the SAME helper
/// the group's sending image slices with, so the two extents cannot disagree. The widths are in the group's own
/// position unit: characters, or — in a group holding USAGE BIT items (§2023:8.5.1.6.3) — BIT positions,
/// with <paramref name="PositionsPerCharacter"/> positions to a character (8) so the extent rounds up to whole
/// characters (<c>CobolTable.OdoExtentChars</c>, the image channel's rounding), or 1 when the positions ARE the
/// answer (a bit group's LENGTH in boolean positions, §2023:15.50.4 RV1). <paramref name="TrailingWidth"/> is the padding of
/// the table's LAST occurrence that its <paramref name="ElemWidth"/> stride counts and its extent does not (a bit table's
/// with an ALIGNED subject or member, §2023:13.18.1.4 GR2; <c>BitLayout.TrailingFillerBits</c>): given back once an occurrence exists, so the
/// answer is the one the same table fixed at that many occurrences has.</summary>
public sealed record BoundOdoExtent(Place Depending, int MinOccurs, int MaxOccurs, int FixedWidth, int ElemWidth,
    int TrailingWidth, int PositionsPerCharacter = 1) : BoundExpr
{
    /// <summary>The BASED entry's data-address field (<c>__addr_X</c>) when the group is a BASED record whose data-name-1 is
    /// INSIDE it: §2023:15.50.4 RV4a / §2023:15.14.4 RV2a — "if argument-1 is a based entry not associated with actual data … the
    /// length of argument-1 is determined in accordance with the rules of the OCCURS clause for a receiving data item", which for
    /// data-name-1 inside the group is §2023:13.18.38.4 GR8b's MAXIMUM; only an ASSOCIATED entry reads data-name-1 (r4b). A
    /// data-name-1 outside the group reads its value either way (GR8a), so it carries none. The renderer tests the pointer for null
    /// BEFORE anything under the entry is dereferenced (a null data address traps in <c>CobolPtr.Deref</c>).</summary>
    public string? BasedAddress { get; init; }
}

/// <summary>⛔ THE ONE FAILURE A BOUND ERROR NODE CARRIES, IN EVERY VALUE CHANNEL. An error node
/// can never compile SILENTLY into a run-time abort: it is obtained only as a REFUSAL (the source is wrong and the site
/// reported the rule; the one statement funnel fails the compile with the ledger's descriptor if the statement drew no
/// error), as an UNBUILT shape (WiseOwl COBOL's gap, announced by that funnel as COBOL1756), or CARRIED from another channel's
/// node already on the ledger. The rule is written here once; each channel's error node (<see cref="BoundExprError"/>,
/// <see cref="BoundOperandError"/>, <see cref="BoundBoolError"/>, <see cref="BoundConditionError"/>) wraps one and keeps a
/// private constructor, so every channel has the same four factories and the same unbuilt mark. The four copies this
/// replaced had drifted: the boolean channel had no Report or Unbuilt, and the condition node no unbuilt mark at all.</summary>
public readonly record struct BoundFailure
{
    /// <summary>What could not be bound — the text of the run-time guard.</summary>
    public string Feature { get; }

    /// <summary>True for a shape WiseOwl COBOL has not built; false for a refusal of the source.</summary>
    public bool IsUnbuilt { get; }

    private BoundFailure(string feature, bool unbuilt) { Feature = feature; IsUnbuilt = unbuilt; }

    /// <summary>The source is wrong and the caller has reported the rule it breaks: the refusal goes on the ledger under the
    /// channel's descriptor (<see cref="IBoundErrorNode{TSelf}.RefusalLedger"/>: COBOL2362, <c>UnreportedRefusal</c>, unless the
    /// channel names its own), which fails the compile if nothing else did.</summary>
    public static TNode Refused<TNode>(EditionContext edition, string feature) where TNode : IBoundErrorNode<TNode>
    {
        edition.NoteRefusal(TNode.RefusalLedger, TNode.RefusalNote(feature));
        return TNode.Of(new(feature, unbuilt: false));
    }

    /// <summary>Report <paramref name="message"/> under <paramref name="rule"/> and return the refusal — the operand twin of
    /// <see cref="BoundRejected.Report(EditionContext, Editions.Diagnostics.DiagnosticDescriptor, string)"/>.</summary>
    public static TNode Report<TNode>(EditionContext edition, Editions.Diagnostics.DiagnosticDescriptor rule,
        string message, string feature) where TNode : IBoundErrorNode<TNode>
    {
        edition.Error(rule, message);
        return Refused<TNode>(edition, feature);
    }

    /// <summary>A legal shape WiseOwl COBOL has not built — announced by the statement funnel (COBOL1756).</summary>
    public static TNode Unbuilt<TNode>(EditionContext edition, string feature) where TNode : IBoundErrorNode<TNode>
    {
        edition.NoteUnbuilt(feature);
        return TNode.Of(new(feature, unbuilt: true));
    }

    /// <summary>The SAME failure carried into another value channel — already on the ledger, so not re-noted.</summary>
    public static TNode Carry<TNode>(string feature, bool unbuilt) where TNode : IBoundErrorNode<TNode> =>
        TNode.Of(new(feature, unbuilt));
}

/// <summary>A value channel's error node (<see cref="BoundFailure"/>): it wraps the one failure, and only
/// <see cref="BoundFailure"/>'s factories make one (<see cref="Of"/> is implemented explicitly, so it is reachable only through
/// the constraint those factories carry).</summary>
public interface IBoundErrorNode<TSelf> where TSelf : IBoundErrorNode<TSelf>
{
    /// <summary>The node carrying <paramref name="failure"/>.</summary>
    static abstract TSelf Of(BoundFailure failure);

    /// <summary>The descriptor an unreported refusal in this channel fails the compile under.</summary>
    static virtual Editions.Diagnostics.DiagnosticDescriptor RefusalLedger => Editions.Diagnostics.DiagnosticCatalog.UnreportedRefusal;

    /// <summary>The ledger's wording of a refused <paramref name="feature"/>.</summary>
    static virtual string RefusalNote(string feature) => feature;
}

/// <summary>An operand the binder could not give a meaning to — the backend emits a loud runtime guard (§1.4).
/// ⛔ THE WRONG USE IS UNREPRESENTABLE: the constructor is private, and the node is obtainable
/// only as a <see cref="Refused"/> (the SOURCE is wrong and the site reported the rule — the one statement funnel
/// fails the compile with COBOL2362 if the statement drew no error) or as an <see cref="Unbuilt"/> shape
/// (WiseOwl COBOL's gap, announced by that funnel as COBOL1756). Either way it can never compile SILENTLY into a
/// run-time abort, which is what a STRING sending ALL literal (§2023:14.9.43.3 SR2) did before.</summary>
public sealed record BoundExprError : BoundExpr, IBoundErrorNode<BoundExprError>
{
    /// <summary>The failure this node carries (<see cref="BoundFailure"/>).</summary>
    public BoundFailure Failure { get; }

    /// <summary>What could not be bound — the text of the run-time guard.</summary>
    public string Feature => Failure.Feature;

    /// <summary>True for a shape WiseOwl COBOL has not built; false for a refusal of the source.</summary>
    public bool IsUnbuilt => Failure.IsUnbuilt;

    private BoundExprError(BoundFailure failure) { Failure = failure; }

    static BoundExprError IBoundErrorNode<BoundExprError>.Of(BoundFailure failure) => new(failure);
}

/// <summary>The EXPRESSION twin of <see cref="BoundUdfEvaluated"/>: an operand carrying the function
/// <paramref name="Activations"/> its <paramref name="Inner"/> expression consumes, for an operand window the
/// statement evaluates REPEATEDLY — each activation runs once per evaluation of THAT window, not once per
/// statement (ISO §2023:8.4.3.2.4 GR1/GR6a "the value … is determined when the function is referenced at runtime";
/// §2023:8.8.4.13 GR2). The windows that produce it today are §2023:14.9.28.4 GR12's: "Item identification for
/// identifier-3, identifier-4, identifier-6, identifier-7, index-name-2, and index-name-4 is done each time the
/// content … is used in a setting or augmenting operation" — a PERFORM VARYING BY operand (per augment) and an
/// AFTER level's FROM operand (per outer-augment re-initialization).
/// <para>THE CONSUMER EMITS THE ACTIVATIONS AS STATEMENTS, IT DOES NOT RENDER AN IIFE. <see cref="BoundUdfEvaluated"/>
/// must be an immediately-invoked <c>Func&lt;bool&gt;</c> because a condition sits in a C# loop HEADER where no
/// statement can precede it per iteration; the set/augment windows ARE statement positions, so the consumer
/// (<c>ControlFlowEmitter.RenderPerEvaluation</c>) emits each activation through the ONE statement emitter
/// immediately before the operation that reads the value — once per operation. Either way every step is an
/// <see cref="BoundStatement.OperandEvaluation"/>, and a RESUME for a condition it raises or propagates leaves
/// through the carrying statement's <see cref="BoundActivationSite"/>.</para>
/// <para>Like its condition twin, <paramref name="Activations"/> is <see cref="BoundStatement"/> so it carries
/// BOTH pending pre-op kinds: a user-function activation and a §2023:15.4 function-bearing-subscript temporary
/// store. A rendering site that does NOT own the window fails LOUD rather than dropping the
/// activations (<c>NumericRenderer.Visit</c>).</para></summary>
public sealed record BoundUdfEvaluatedExpr(IReadOnlyList<BoundStatement> Activations, BoundExpr Inner) : BoundExpr;

/// <summary>A resolved intrinsic-function call (ISO §15; INTRINSICS_DESIGN D2): the catalog row (already
/// category-resolved for the polymorphic MAX/MIN families) plus the typed bound arguments — table(ALL) expanded,
/// the §2023:15.68.3 AR3 default currency injected — never a pre-rendered C# fragment. <paramref name="Args"/> are
/// <see cref="BoundOperand"/>s, NOT <see cref="BoundExpr"/>s: the string-argument functions (NUMVAL, ORD,
/// LOWER-CASE …) take alphanumeric operands the expression tree cannot represent; numeric argument expressions
/// wrap as <see cref="BoundComputedOperand"/> (the documented deviation from the deep-dive's original sketch —
/// recorded there). <paramref name="Collate"/> marks a CHAR/ORD call bound under a NON-identity PROGRAM COLLATING
/// SEQUENCE (§2023:15.15.4 RV2 / §2023:15.70.4) — the backend then passes its collating-weights table; when false the field
/// does not even exist (hazard H5).</summary>
public sealed record BoundIntrinsicCall(
    IntrinsicSig Sig, IReadOnlyList<BoundOperand> Args, PicCategory ResultCategory, bool Collate = false) : BoundExpr
{
    /// <summary>⛔ THE CALL'S §2023:15.2 TYPE, DECIDED ONCE — FROM THE ARGUMENTS AS WRITTEN — WHEN THE CALL IS BOUND. Every reader asks THIS (the Integer-position screens, <c>IsIntegerOperand</c>, the value lane), none
    /// re-derives it from <see cref="Args"/>: <c>OperandOrder.Window.Settle</c> swaps a frozen argument for the
    /// compiler temporary that holds its value (§2023:8.4.3.2.4 GR2), and an arithmetic expression held in a scale-0
    /// temporary is an integer DATA ITEM where the expression it replaced was not, so a type re-read from the swapped
    /// <see cref="Args"/> made one call Integer or Numeric by whether a LATER argument activated a user-defined function.
    /// The <c>with</c> that settles a call copies this property, so the type stays the one the arguments as written
    /// gave (§15.x.1's result-type tables). It is decided when <see cref="Arithmetic"/> is set, because whether an argument
    /// expression is an integer depends on the arithmetic that evaluates it.</summary>
    public IntrinsicType ResultType
    {
        get => _resultType
            ?? throw new InvalidOperationException($"FUNCTION {Sig.Name} was bound without the arithmetic in force, so its type is undecided");
        // The type of a call whose arguments were refused, which no reading of them gives (IntrinsicResultType.KnownWithRefusedArguments).
        internal init => _resultType = value;
    }

    /// <summary>⛔ THE ARITHMETIC IN FORCE FOR THE STATEMENT THAT REFERENCES THE FUNCTION (§2023:11.9.5, the ARITHMETIC clause). Required, so no call is bound without it: whether an argument such as <c>B27 / 0.0001 / 16384 * 16384</c> is
    /// always an integer depends on the digits that arithmetic keeps (<see cref="IntrinsicArgumentRules.IsAlwaysIntegral"/>), and the
    /// call's type (MAX of an integer argument is an integer function) is decided from it, once, here.</summary>
    public required ArithmeticMode Arithmetic
    {
        get => _arithmetic;
        init
        {
            _arithmetic = value;
            _resultType ??= IntrinsicResultType.Resolve(Sig, Args, value);
            _carrierFacts ??= IntrinsicResultType.CarrierFacts(Sig, Args, _resultType.Value);
        }
    }

    /// <summary>⛔ THE CATALOG FACTS THAT DECIDE THE CALL'S CARRIER, DECIDED ONCE WITH ITS TYPE: the data the
    /// bound layer's carrier prediction (<see cref="FunctionValueLane"/>) and lane rule (<see cref="NumericLanes.LaneOf"/>) read of a call,
    /// from the arguments as written (a frozen argument's temporary keeps them, as it keeps <see cref="ResultType"/>).</summary>
    internal IntrinsicCarrierFacts CarrierFacts => _carrierFacts
        ?? throw new InvalidOperationException($"FUNCTION {Sig.Name} was bound without the arithmetic in force, so its carrier facts are undecided");

    private readonly IntrinsicCarrierFacts? _carrierFacts;

    private readonly ArithmeticMode _arithmetic;
    private readonly IntrinsicType? _resultType;

    /// <summary>CHAR-NATIONAL / ORD-over-a-national-argument bound under a NON-native NATIONAL program collating
    /// sequence (an <c>ALPHABET … FOR NATIONAL</c> literal phrase; §2023:15.16.4 / §2023:15.70.4 RV2) — the backend then
    /// passes the emitted <c>__COLLATE_NAT</c> table; when false the field does not even exist (the H5 twin).
    /// Never true together with <see cref="Collate"/> — each call reads exactly one class's sequence.</summary>
    public bool CollateNat { get; init; }

    /// <summary>CHAR bound under an identity alphanumeric program collating sequence over fewer characters than the native set
    /// (STANDARD-1 / STANDARD-2 or the ASCII code-name: <see cref="AlphabetDef.BoundedIdentityPositions"/>): the number of
    /// positions in that sequence, which bounds argument-1 (§2002:15.13.2 AR2, §2023:15.15.3 AR2). Null for every other
    /// call, CHAR under the native order or a carrier (<see cref="Collate"/>, whose own count bounds it) included.</summary>
    public int? CharPositions { get; init; }

    /// <summary>MAX, MIN, ORD-MAX or ORD-MIN whose arguments are compared as STRINGS: every argument is alphanumeric,
    /// national or class-neutral and at least one is not neutral, so the class all arguments share (§2023:15.59.3 AR2: "All arguments
    /// shall be of the same class") is a string class, and the comparisons "are made according to the rules for simple conditions"
    /// (§2023:15.59.4 RV1) between strings, by the program collating sequence (<see cref="Collate"/> / <see cref="CollateNat"/>). ORD-MAX
    /// and ORD-MIN still return an ordinal ("The type of this function is integer", §2023:15.71.1), so this is a fact about the
    /// comparison and not the type. The binder decides it once (<c>IntrinsicBinder</c>); false for every other call.</summary>
    public bool ComparesStrings { get; init; }

    /// <summary>DATE-OF-INTEGER, DAY-OF-INTEGER, INTEGER-OF-DATE or INTEGER-OF-DAY bound for an edition whose integer date form has
    /// no upper bound: the 1989 intrinsic function module, where the year is bounded below only (§1989:A.2.16.3 AR1;
    /// <c>DialectBehavior.IntegerDateFormBounded</c> inactive). False for every other call.</summary>
    public bool IntegerDateFormUnbounded { get; init; }

    /// <summary>NUMVAL-C bound for an edition that puts no rule on the CONTENT of argument-2: the 1989 intrinsic function module
    /// asks only its class (§1989:A.2.30.3 AR4; <c>DialectBehavior.NumvalCCurrencyContentRules</c> inactive),
    /// so the run-time body scans for the currency string as written. False for every other call.</summary>
    public bool CurrencyContentUnrestricted { get; init; }

    /// <summary>A reference modification applied to this function's RESULT — <c>FUNCTION CURRENT-DATE (1:4)</c>,
    /// <c>FUNCTION UPPER-CASE("abc") (1:2)</c>, and their keyword-omitted twins. ISO §2023:8.4.3.1.2
    /// Format 3 composes an identifier from an identifier plus a reference-modifier, and §2023:8.4.3.3.3 SR2 admits a
    /// function-identifier as identifier-1; §2023:8.4.3.1.4 GR1 (f)→(g) fixes the order — the argument list binds to
    /// the name first, THEN the reference modifier applies to the identifier on its left.
    /// <para>⛔ A RIDER ON THIS NODE, NOT A WRAPPER AROUND IT, and that is a deliberate structural choice. The
    /// alphanumeric string channel is selected by pattern-matching <c>BoundComputedOperand { Expr:
    /// BoundIntrinsicCall }</c> at several sites (<c>OperandCharacters.AsString</c>, the nested-argument visitor,
    /// <c>IntrinsicArgumentRules</c>, <c>EcBinder</c>); a wrapper node would have silently stopped matching at
    /// every one of them, and the failure mode is not a compile error but a DROPPED ref-mod — the exact silent
    /// wrong answer this fix exists to remove. The rider also keeps <see cref="ResultCategory"/> correct with no
    /// extra rule: §2023:8.4.3.3.4 GR6 preserves class and category for the three categories SR2 admits (alphanumeric,
    /// boolean, national), so a ref-modified result has the SAME category as the unmodified one.</para>
    /// <para>Null for every unmodified call, which is nearly all of them. SR2 confines this to alphanumeric /
    /// boolean / national functions — all of which render through the ONE <c>IntrinsicRenderer.RenderString</c> —
    /// so exactly one emit site has to honour it, and a numeric-result call can never carry one.</para></summary>
    public RefModSpec? RefMod { get; init; }

    /// <summary>EXCEPTION-FILE / EXCEPTION-FILE-N with a file-connector-name argument (§2023:15.28.4 RV2 / §2023:15.29.4 RV2,
    /// COBOL-2023): the resolved FD <see cref="FileModel"/> the function reports the I-O status of. Non-null only
    /// for the arg form; the renderer passes its <c>FileKeyExpr</c> so the runtime reads the NAMED connector's
    /// status (not the last exception's). Null for the no-argument form and every other function.</summary>
    public FileModel? FileArg { get; init; }

    /// <summary>TRIM (§2023:15.96.4): 0 = both leading and trailing (rule 3), 1 = LEADING (rule 1), 2 = TRAILING
    /// (rule 2) — the LEADING/TRAILING phrase keyword, extracted at bind time. Zero for every other function.</summary>
    public int TrimMode { get; init; }

    /// <summary>STANDARD-COMPARE (§2023:15.85.2's optional <c>ordering-name-1</c>): the DECODED literal-9 of the
    /// SPECIAL-NAMES ORDER TABLE clause the name resolves to (§2023:12.3.7.4 GR17 — literal-9 identifies the cultural
    /// ordering table), captured at bind time from <c>SpecialNamesBinder.OrderTables</c>; when no ordering-name was
    /// written, the name of the default ordering table of the edition in force (§2023:15.85.3 AR5). <see langword="null"/> for
    /// every other function.
    /// <para>⚠ The NAME is not carried: §2023:12.3.7.3 SR9 confines an ordering-name to this one function, so it
    /// identifies nothing outside the SPECIAL-NAMES paragraph, and a bound node carries complete semantics
    /// (the backend never asks the configuration model anything).</para></summary>
    public string? OrderingTable { get; init; }

    /// <summary>The LOCALE functions (§2023:15.51–§2023:15.54): the optional <c>locale-name-1</c> resolved at
    /// bind to the ONE <see cref="LocaleRef"/> — <see cref="LocaleRef.Current"/> when no name was written (§2023:14.6.6 GR7/r8:
    /// the locale current for LC_COLLATE / LC_TIME at use, or the one <see cref="HeldLocale"/> holds), the named symbol otherwise (its L1-normalized tag travels
    /// to the runtime; availability is decided at use — EC-LOCALE-MISSING). <see cref="LocaleRef.Current"/> for every
    /// other function.</summary>
    public LocaleRef Locale { get; init; } = LocaleRef.Current;

    /// <summary>⛔ THE LOCALE CATEGORY THIS CALL READS FROM THE LOCALE ITEM IDENTIFICATION IDENTIFIES (§2023:14.6.4 step 1), or null for a call that
    /// reads none: LC_COLLATE for LOCALE-COMPARE (§2023:14.6.6 GR7), LC_TIME for the LOCALE date and time functions (§2023:14.6.6 GR8;
    /// §2023:15.54.4 RV1), LC_MONETARY for NUMVAL-C and TEST-NUMVAL-C with the LOCALE keyword (§2023:15.68.3 AR5a), each when no locale-name-1 was
    /// written. The one list the binder's hold and the renderer's locale argument ask.
    /// <para>No other function is here, by the text. UPPER-CASE and LOWER-CASE name their locale or use the character classification, which is fixed
    /// at the activation of the runtime element (§2023:14.6.6 GR2), as the ANYCASE keyword's folding does. The functions of the program collating
    /// sequence (MAX, MIN, ORD-MAX, ORD-MIN, ORD, CHAR, CHAR-NATIONAL) compare by "the locale current at the time the collating sequence is used
    /// at runtime" (§2023:12.3.6.4 GR12), a time of its own, as the editing of a LOCALE picture is (§2023:14.6.6 GR6).</para></summary>
#pragma warning disable CS8524 // every member has an arm, and Sig.Id holds no other value
    public LocaleCategory? CurrentLocaleCategory => Locale.Named is not null ? null : Sig.Id switch
    {
        IntrinsicFunction.LocaleCompare => LocaleCategory.Collate,
        IntrinsicFunction.LocaleDate or IntrinsicFunction.LocaleTime or IntrinsicFunction.LocaleTimeFromSeconds => LocaleCategory.Time,
        IntrinsicFunction.NumvalC or IntrinsicFunction.TestNumvalC => LocaleWritten ? LocaleCategory.Monetary : null,
        IntrinsicFunction.Abs or IntrinsicFunction.Acos or IntrinsicFunction.Annuity or IntrinsicFunction.Asin or IntrinsicFunction.Atan
            or IntrinsicFunction.Baseconvert or IntrinsicFunction.BooleanOfInteger or IntrinsicFunction.ByteLength or IntrinsicFunction.Char
            or IntrinsicFunction.CharNational or IntrinsicFunction.CombinedDatetime or IntrinsicFunction.Concat or IntrinsicFunction.Convert
            or IntrinsicFunction.Cos or IntrinsicFunction.CurrentDate or IntrinsicFunction.DateOfInteger or IntrinsicFunction.DateToYyyymmdd
            or IntrinsicFunction.DayOfInteger or IntrinsicFunction.DayToYyyyddd or IntrinsicFunction.DisplayOf or IntrinsicFunction.E
            or IntrinsicFunction.ExceptionFile or IntrinsicFunction.ExceptionFileN or IntrinsicFunction.ExceptionLocation
            or IntrinsicFunction.ExceptionLocationN or IntrinsicFunction.ExceptionStatement or IntrinsicFunction.ExceptionStatus
            or IntrinsicFunction.Exp or IntrinsicFunction.Exp10 or IntrinsicFunction.Factorial or IntrinsicFunction.FindString
            or IntrinsicFunction.FormattedCurrentDate or IntrinsicFunction.FormattedDate or IntrinsicFunction.FormattedDatetime
            or IntrinsicFunction.FormattedTime or IntrinsicFunction.FractionPart or IntrinsicFunction.HighestAlgebraic or IntrinsicFunction.Integer
            or IntrinsicFunction.IntegerOfBoolean or IntrinsicFunction.IntegerOfDate or IntrinsicFunction.IntegerOfDay
            or IntrinsicFunction.IntegerOfFormattedDate or IntrinsicFunction.IntegerPart or IntrinsicFunction.Length or IntrinsicFunction.Log
            or IntrinsicFunction.Log10 or IntrinsicFunction.LowerCase or IntrinsicFunction.LowestAlgebraic or IntrinsicFunction.Max
            or IntrinsicFunction.Mean or IntrinsicFunction.Median or IntrinsicFunction.Midrange or IntrinsicFunction.Min or IntrinsicFunction.Mod
            or IntrinsicFunction.ModuleName or IntrinsicFunction.NationalOf or IntrinsicFunction.Numval or IntrinsicFunction.NumvalF
            or IntrinsicFunction.Ord or IntrinsicFunction.OrdMax or IntrinsicFunction.OrdMin or IntrinsicFunction.Pi
            or IntrinsicFunction.PresentValue or IntrinsicFunction.Random or IntrinsicFunction.Range or IntrinsicFunction.Rem
            or IntrinsicFunction.Reverse or IntrinsicFunction.SecondsFromFormattedTime or IntrinsicFunction.SecondsPastMidnight
            or IntrinsicFunction.Sign or IntrinsicFunction.Sin or IntrinsicFunction.SmallestAlgebraic or IntrinsicFunction.Sqrt
            or IntrinsicFunction.StandardCompare or IntrinsicFunction.StandardDeviation or IntrinsicFunction.Substitute or IntrinsicFunction.Sum
            or IntrinsicFunction.Tan or IntrinsicFunction.TestDateYyyymmdd or IntrinsicFunction.TestDayYyyyddd
            or IntrinsicFunction.TestFormattedDatetime or IntrinsicFunction.TestNumval or IntrinsicFunction.TestNumvalF or IntrinsicFunction.Trim
            or IntrinsicFunction.UpperCase or IntrinsicFunction.Variance or IntrinsicFunction.WhenCompiled or IntrinsicFunction.YearToYyyy => null,
    };
#pragma warning restore CS8524

    /// <summary>A call that reads the current locale (<see cref="CurrentLocaleCategory"/>) and whose arguments activate a function: the data-pointer
    /// temporary into which the statement saved the locale before those arguments were evaluated (a <see cref="BoundSaveLocale"/> registered ahead
    /// of their activations), so the function uses the locale identified for it, not one an argument switched to (§2002:14.5.4; §2023:14.6.4).
    /// Null for every other call.</summary>
    public Place? HeldLocale { get; init; }

    /// <summary>NUMVAL-C / TEST-NUMVAL-C: the LOCALE KEYWORD was written (§2023:15.68.2 — <c>argument-1 LOCALE
    /// [locale-name-1]</c>, the §2023:15.68.3 AR5 arm). ⛔ Needed because <see cref="Locale"/> DEFAULTS to
    /// <see cref="LocaleRef.Current"/> on every node, so a bare <c>LOCALE</c> (r5a's current-locale form) and NO
    /// phrase at all (the r3/r4 arm — a DIFFERENT accepted language) would reach the renderer identically. The case functions dodge this only because their phrase requires a name.</summary>
    public bool LocaleWritten { get; init; }

    /// <summary>FIND-STRING (§2023:15.37.2): the <c>LAST</c> phrase keyword — seek the LAST occurrence of argument-2
    /// (rule 1) rather than the first. False for every other function.</summary>
    public bool FindLast { get; init; }

    /// <summary>The ANYCASE phrase was present — FIND-STRING's case-folded search (§2023:15.37.4 RV4: case-insensitive
    /// matching, as if both arguments were lowered per LOWER-CASE) and the NUMVAL-C / TEST-NUMVAL-C case-folded
    /// currency match (§2023:15.68.3 AR4f) share the ONE flag. False for every other function.</summary>
    public bool Anycase { get; init; }

    /// <summary>SUBSTITUTE (§2023:15.87.2): one mode flag per (argument-2, argument-3) pair — bit 0 = FIRST (rule 3.a),
    /// bit 1 = LAST (rule 3.b), bit 2 = ANYCASE (rule 5); 0 = replace ALL occurrences. <see cref="Args"/> holds
    /// [argument-1, from₁, to₁, from₂, to₂, …]; this list has one entry per pair. Null for every other function.
    /// <para>When <see cref="SubstituteFlat"/> is set (a table(ALL) argument, §2023:15.3),
    /// the pairing is a RUN-TIME fact: <see cref="Args"/> holds [part₀, part₁, …] where a part is a written
    /// operand or a table(ALL) enumeration and the first element of all is argument-1, and this list has one flag PER
    /// PART — the keywords preceding it, which attach to the pair the part's FIRST element starts (a written operand is
    /// its own first element; no keyword precedes argument-1, so part₀'s flag is 0).</para></summary>
    public IReadOnlyList<int>? SubstituteModes { get; init; }

    /// <summary>SUBSTITUTE with a table(ALL) argument in any position: argument-1 and the argument-2 / argument-3 pairs are formed at run
    /// time from the enumerated elements (<c>CobolIntrinsics.SubstituteFlat</c>); see <see cref="SubstituteModes"/>.</summary>
    public bool SubstituteFlat { get; init; }

    /// <summary>FUNCTION LENGTH measured in BYTES over the argument's storage image: §2023:15.50.4 RV6
    /// gives a DYNAMIC LENGTH elementary item its "current length … in bytes" — for a national item 2 × its
    /// character positions — where every other LENGTH runtime shape is a character-position count over the string
    /// image. The renderer's Length arm reads the storage channel when this is set.</summary>
    public bool LengthInBytes { get; init; }

    /// <summary>FUNCTION LENGTH / BYTE-LENGTH of a VARIABLE-LENGTH GROUP, measured over its CURRENT-EXTENT IMAGE:
    /// §2023:15.50.4 RV7 / §2023:15.14.4 RV6 sum the group's fixed parts and every variable-length
    /// member's current length, which for a table of variable-length ELEMENTS under OCCURS DEPENDING or dynamic
    /// capacity is a per-occurrence loop over run-time storage that the binder's term-by-term sum
    /// (<c>IntrinsicBinder.VariableLengthGroupSum</c>) cannot write down. The group's own <c>CurrentImage</c> IS that
    /// sum by construction (A.1 item 57: <c>LENGTH(G)</c> equals the displayed width), so the renderer takes its
    /// length — the image is in storage characters, which are bytes.</summary>
    public bool OverCurrentImage { get; init; }

    /// <summary>CONCAT (§2023:15.18.4 RV3): the returned value is ALPHABETIC — argument-1 is usage display and every
    /// argument is class alphabetic (a PIC A item, or a nested CONCAT carrying this same rider). The RESULT
    /// CATEGORY stays <see cref="PicCategory.Alphanumeric"/> — the deliberate PIC A fold (PicInfo) is not
    /// reopened, because this is per-CALL derived state, not a declarable category, and no §2023:15.3 argument rule
    /// admits class alphabetic — so the rider carries Table 16's finer row to its ONE consumer
    /// (<c>Table16Operand</c>, whose IsAlphabetic axis already exists; RV-15.18.4-3). False for every other function.</summary>
    public bool ResultIsAlphabetic { get; init; }

    /// <summary>BASECONVERT (§2023:15.12.3 AR1): argument-1 is "an unsigned integer data item or literal"
    /// (<c>IntrinsicArgumentRules.UnsignedIntegerItemOrLiteralViolation</c>), which the rule requires when the base in
    /// argument-2 is less than 11. A literal base is screened at bind; under a data-item base the run time raises
    /// EC-ARGUMENT-FUNCTION when this is false and the base's value is below 11. False for every other function.</summary>
    public bool BaseConvertIntegerSource { get; init; }

    /// <summary>CONVERT (§2023:15.19.2) source-format: 0 = ANY, 1 = ANUM/ALPHANUMERIC, 2 = HEX, 3 = NAT/NATIONAL.
    /// Zero for every other function (== ANY, unused there).</summary>
    public int ConvertSource { get; init; }

    /// <summary>CONVERT (§2023:15.19.2) destination base-format: 1 = ANUM, 3 = NAT, 4 = BYTE. Zero for every other
    /// function.</summary>
    public int ConvertDest { get; init; }

    /// <summary>CONVERT (§2023:15.19.2): the HEX destination modifier (§2023:15.19.4 RV2/r4). False for every other function.</summary>
    public bool ConvertDestHex { get; init; }

    /// <summary>MODULE-NAME (§2023:15.65.2): the keyword argument, the runtime's own type. Null for every other
    /// function.</summary>
    public ModuleNameKeyword? ModuleNameKeyword { get; init; }
}

// ── General operands (DISPLAY / MOVE source / comparison) — render as string or number per context ─────────────

/// <summary>A bound operand usable where either a string image or a numeric value may be required.</summary>
[BoundNode]
public closed record BoundOperand
{
    /// <summary>True when the operand is an EXPRESSION AS WRITTEN - an arithmetic expression with an operator, a unary sign or
    /// enclosing parentheses (§2023:8.8.1.1, "an arithmetic expression enclosed in parentheses"), or a boolean expression enclosed in
    /// parentheses (§2023:8.8.2) - the binder's statement for it, as <see cref="BoundComputedOperand.FunctionValue"/> is for a
    /// function-identifier and <see cref="BoundComputedOperand.CounterRegisterValue"/> for a register.
    /// §2023:8.8.1.2 GR1 makes a parenthesized value "a single operand", not the data item. The expression binder drops grouping
    /// parentheses, so <c>(FUNCTION ABS(I2))</c> and <c>(LINAGE-COUNTER)</c> carry the same tree as the function-identifier and the
    /// register written sole, and <c>(B1)</c> the same field operand as <c>B1</c>; a screen that must tell identifier-1 from an
    /// expression (a class condition's subject, §2023:8.8.4.4.2) asks THIS, never the tree's shape. Set only by
    /// <c>RelationConditionBinder.CompoundOperand</c>, <c>BooleanExpressionBinder.EnclosedBooleanOperand</c> and EVALUATE's boolean-expression
    /// subject (<c>EvaluateSubjectBinder.BindSubjectValue</c>), the wrappers of an expression operand.</summary>
    public bool ExpressionAsWritten { get; init; }

    /// <summary>Where the source writes it (<see cref="WrittenPositions"/>); unset for a node the compiler made.</summary>
    public WrittenAt WrittenAt { get; init; }
}

/// <summary>A non-numeric literal, already decoded to its character value. <paramref name="Category"/> carries
/// the literal's data category — Alphanumeric for a plain <c>"…"</c>, National for <c>N"…"</c> (§2023:8.3.3.5),
/// Boolean for <c>B"…"</c> (§2023:8.3.3.4) — the ONE literal node for all three (feedback_one_mechanism_per_job); the
/// category drives MOVE legality (§2023:14.9.25.3 Table 16), relation-class checks, and store fills.</summary>
public sealed record BoundStringLiteral(string Value) : BoundOperand
{
    /// <summary>The literal's data category (default Alphanumeric — every pre-2002 site is untouched).</summary>
    public PicCategory Category { get; init; } = PicCategory.Alphanumeric;

    /// <summary>⛔ A LITERAL ITS EDITION GATE REFUSES (kb/Work PB7431): a national or boolean literal below COBOL-2002 is no
    /// literal of the edition, refused once by its format gate (<c>LiteralScreen.GateFormat</c>). It has no category a rule
    /// may judge — the literal twin of a refused description (<c>PicInfo.IsRecovery</c>, <c>PicInfo.RefusedByGate</c>) — so
    /// the operand classifiers (<c>IntrinsicResultType.OperandCategory</c>, <c>IntrinsicArgumentRules.CandidateClasses</c>,
    /// <c>MoveTable16.SenderPosition</c>) answer "not statically decidable" for it, and every rule they serve fails open.
    /// <see cref="Category"/> stays the written one for the storage a generated program would use. Set by
    /// <c>ConcatFolder.StringLiteral</c>, the one constructor from a written literal.</summary>
    public bool IsRefused { get; init; }

    /// <summary>The written literal's content breaks its format (<c>X"GG"</c>, <c>NX"00G1"</c>), so it denotes no value and
    /// <see cref="Value"/> is best-effort: LiteralScreen's report is the one report, and no rule of a value or its length is asked
    /// (<see cref="IsZeroLength"/>, <c>IntrinsicArgumentRules</c>' width predicates).</summary>
    public bool NoValue { get; init; }

    /// <summary>A zero-length literal (§2023:3.178), which a literal that denotes no value is not.</summary>
    public bool IsZeroLength => Value.Length == 0 && !NoValue;
}

/// <summary>A numeric literal operand, kept as raw source text.</summary>
public sealed record BoundNumericLiteral(string Text) : BoundOperand
{
    /// <summary>The binary floating-point carrier whose value the text images, else null: see <see cref="BoundNumLiteral.Carrier"/>.</summary>
    public BinaryFloatCarrier? Carrier { get; init; }

    /// <summary>True when the operand is a FUNCTION-IDENTIFIER's value folded at bind time, not a literal the source
    /// wrote — see <see cref="BoundNumLiteral.FunctionValue"/>. Value-wise it IS the literal (every renderer reads
    /// <see cref="Text"/>, or the value <see cref="Carrier"/> says it images); only the syntax rules that name a literal, or a data item, tell the two apart.</summary>
    public bool FunctionValue { get; init; }

    /// <summary>The folded function's §2023:15.2 type — see <see cref="BoundNumLiteral.FunctionType"/>.</summary>
    public IntrinsicType? FunctionType { get; init; }

    /// <summary>The folded function: see <see cref="BoundNumLiteral.FoldedFunction"/>.</summary>
    public IntrinsicFunction? FoldedFunction { get; init; }

    /// <summary>The decimal separator the SOURCE wrote this literal with: the comma under DECIMAL-POINT IS COMMA
    /// (ISO §2023:12.3.7.4 GR14a): "The character written in numeric literals to represent the decimal separator shall
    /// be the comma"; a contained program inherits it, §2023:12.3.4 GR1), else the period. <see cref="Text"/> is always
    /// the canonical dot-decimal value spelling the numeric decoders read; this is only the spelling of the
    /// literal's CHARACTER image (<see cref="Image"/>). Default '.', which is right for every literal the compiler
    /// synthesizes (a count, a zero placeholder). Set by <c>ExpressionBinder.NumericLiteralOperand</c>, the one
    /// producer of a literal the program wrote.</summary>
    public char DecimalSeparator { get; init; } = '.';

    /// <summary>The literal's character image as the program wrote it (DOC-A.1-56: a numeric literal displays as
    /// written, the program's decimal separator included, as GnuCOBOL does outside its vendor configurations that
    /// set <c>pretty-display: no</c>): <see cref="Text"/> with its decimal point spelled
    /// <see cref="DecimalSeparator"/>, and the sign of a ZERO value written <c>-</c> shown as <c>+</c>:
    /// §2023:14.9.11.4 GR1 leaves the literal's device conversion to the implementor, and GnuCOBOL 3.2.0 (default,
    /// cobol2014) prints <c>-0</c> as <c>+0</c>, <c>-0.00</c> as <c>+0.00</c> and <c>-.0</c> as <c>+.0</c> — the
    /// precedence tiebreaker of DOC-A.1-56 — because a zero is neither negative nor positive. Only the image changes:
    /// <see cref="Text"/> keeps the sign the program wrote.</summary>
    public string Image
    {
        get
        {
            string text = IsNegativeZero(Text) ? "+" + Text[1..] : Text;
            return DecimalSeparator == '.' ? text : text.Replace('.', DecimalSeparator);
        }
    }

    /// <summary>True for a literal spelled with a leading <c>-</c> whose every digit is zero (<c>-0</c>, <c>-00</c>,
    /// <c>-0.0</c>, <c>-.0</c>; a floating-point literal cannot be one, §2023:8.3.3.3.3 SR4).</summary>
    private static bool IsNegativeZero(string text) =>
        text.Length > 1 && text[0] == '-' && text.AsSpan(1).IndexOfAnyExcept('0', '.') < 0;
}

/// <summary>A reference to a data item (its category decides string-vs-numeric rendering).</summary>
public sealed record BoundFieldOperand(Place Place) : BoundOperand;

/// <summary>
/// THE CURRENT RECORD — the sending operand of the implicit MOVE a <c>READ … INTO</c> / <c>RETURN … INTO</c>
/// performs. ISO §2023:14.9.30.4 GR4b and §2023:14.9.34.4 GR5b say it in one sentence each: "The current record is
/// moved from the record area to the area specified by identifier-1 according to the rules for the MOVE
/// statement without the CORRESPONDING phrase. The size of the current record is determined by rules specified
/// in [for] the RECORD clause. If the file description entry contains a RECORD IS VARYING clause, the implied
/// move is an alphanumeric group move."
/// <para>⛔ THE SENDER IS THE CURRENT RECORD, NOT THE RECORD AREA. For a FORMAT 2 RECORD clause those differ:
/// §2023:13.18.43.4 GR16 fixes the sending size at "the number of bytes in the current record that participate as the
/// sending operands in the implicit MOVE statement" — GR16 a) the content of data-name-1 when the DEPENDING ON
/// phrase is present, GR16 b) otherwise "the value that would have been moved into the data item referenced by
/// data-name-1 had data-name-1 been specified" (the just-read length, GR15). Sending the whole padded area
/// instead is invisible to a left-justified receiver (both space-fill on the right) and DESTROYS the data for a
/// JUSTIFIED one, whose §2023:13.18.32.4 GR1 truncation takes the LEFTMOST characters.</para>
/// <para>This node is STRUCTURAL (the G4 invariant): the record-area <paramref name="Area"/>, the file whose
/// connector or sort store holds the length, the resolved DEPENDING place when GR16 a) applies, and the GR4 b)
/// group-move designation. The backend renders the slice and the length expression
/// (<c>Lowering.Emit.OperandCharacters</c>); nothing here is C# text. A fixed-length (FORMAT 1) file needs no such node —
/// its current record IS the record area (§2023:13.18.43.4 GR6) — so those sites keep a plain
/// <see cref="BoundFieldOperand"/>.</para>
/// </summary>
/// <param name="Area">The FD/SD record area the record was made available in (<c>FileModel.AreaRecord</c>'s
/// resolved place — the LARGEST record's view, §2023:13.18.33.4 GR3 / §2023:13.18.43.4 GR5a).</param>
/// <param name="File">The file/sort-file whose current-record length is read at execution: a connector's
/// last-read length, or — when <c>FileModel.IsSortMerge</c> — the sort store's last-returned length.</param>
/// <param name="Depending">The resolved <c>RECORD VARYING … DEPENDING ON</c> item, or <see langword="null"/>
/// when the phrase is absent. Present ⇒ §2023:13.18.43.4 GR16a; absent ⇒ GR16 b).</param>
/// <param name="AlphanumericGroupMove">§2023:14.9.30.4 GR4b / §2023:14.9.34.4 GR5b's explicit designation — true iff
/// the file description entry contains a RECORD IS VARYING clause (FORMAT 2). It makes the implied move a
/// §2023:14.9.25.4 GR4 group move WHATEVER the record area's own level structure: no conversion, no editing, the
/// receiving area "filled without consideration for the individual elementary or group items".</param>
public sealed record BoundCurrentRecord(Place Area, FileModel File, Place? Depending, bool AlphanumericGroupMove)
    : BoundOperand;

/// <summary>A computed numeric expression used as an operand (e.g. a comparison operand <c>A + B</c>).</summary>
public sealed record BoundComputedOperand(BoundExpr Expr) : BoundOperand
{
    /// <summary>True when the operand is a FUNCTION-IDENTIFIER's value (§2023:15.4: "a temporary elementary data item"), whatever
    /// tree the binder lowered the call to - a <see cref="BoundIntrinsicCall"/>, or the <see cref="BoundBinary"/> sum
    /// <c>IntrinsicBinder.VariableLengthGroupSum</c> writes for FUNCTION LENGTH of a variable-length group. It is the ONE
    /// reader that tells a function value (a MOVE sender, §2023:14.9.25.4 GR1) from an arithmetic expression (no MOVE sender)
    /// when both are a <see cref="BoundBinary"/>. Set only through <c>IntrinsicBinder.OperandOf</c>.</summary>
    public bool FunctionValue { get; init; }

    /// <summary>True when the operand is a COUNTER REGISTER (LINAGE-/LINE-/PAGE-COUNTER) written as the sole, unparenthesized
    /// operand of its position - the binder's statement that the source named the register, "a temporary unsigned integer
    /// data item" (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1), as <see cref="FunctionValue"/> is its statement for a function-identifier.
    /// <c>(LINAGE-COUNTER)</c> is an arithmetic expression enclosed in parentheses (§2023:8.8.1.1), no data item,
    /// yet the expression binder drops the parentheses and gives the same <see cref="Expr"/>, so the data-item screens ask THIS, never
    /// the tree: <c>IntrinsicArgumentRules.IsDataItem</c>, the LENGTH and BYTE-LENGTH folds, the ALGEBRAIC folds and the
    /// description of an activation's argument (<c>ActivationDescriptions.OfValue</c>). Set by <c>IntrinsicBinder.BindArgOperandCore</c>
    /// for a function's argument and by <c>ExpressionBinder.FieldOperand</c> for every bare reference.</summary>
    public bool CounterRegisterValue { get; init; }

    /// <summary>True when the operand is the value of a NUMERIC function-identifier: <see cref="FunctionValue"/> (the binder's
    /// statement that the source wrote the function-identifier, however it lowered to a tree) whose value is numeric. The one
    /// question every channel that sends a value into a plain group asks (<c>StorageImage.GroupMoveSender</c>, the CALL
    /// and INVOKE arms, the activation description).
    /// <para>⛔ THE ANSWER IS THE BINDER'S STATEMENT, NEVER THE TREE'S SHAPE. A parenthesized function,
    /// <c>(FUNCTION MIN(N 3))</c>, is an arithmetic expression: §2023:14.9.4.4 GR8 regards as an identifier only "an argument that
    /// consists merely of a single identifier or literal", and an arithmetic expression is no MOVE sender (§2023:14.8.2.2 SR2). The
    /// expression binder drops the parentheses, so its tree is the same <see cref="BoundIntrinsicCall"/> the sole function
    /// binds to, and an answer read from the tree made <c>(FUNCTION MIN(N 3))</c> a MOVE sender while <c>(FUNCTION
    /// LENGTH(VG))</c>, whose tree is a <see cref="BoundBinary"/>, was refused. Only the category is read from the call: a
    /// function-identifier of another class is no numeric value.</para></summary>
    public bool IsNumericFunctionValue => FunctionValue && Expr is not BoundIntrinsicCall { ResultCategory: not PicCategory.Numeric };

    /// <summary>⛔ THE ITEM OR LITERAL A PARENTHESIZED SOLE ITEM OR LITERAL ENCLOSES, or null for every other expression.
    /// The intrinsic binder wraps <c>(I2)</c> / <c>(3)</c> as a computed operand because it is "an arithmetic expression" (§2023:8.8.1.1) and so
    /// no "data item or literal" (<c>FIND-STRING</c> argument-3, <c>BASECONVERT</c>'s bases); the expression binder dropped the
    /// parentheses, so <see cref="Expr"/> is the item's <see cref="BoundNumRef"/> or the literal's <see cref="BoundNumLiteral"/>, and this is
    /// the operand a bare spelling of it binds to. It is the ONE answer every reader that treats the parentheses as transparent asks:
    /// the description DISPLAY shows for a
    /// selecting function's returned value (<c>FunctionDeviceText.Field</c>: GnuCOBOL's parser makes <c>(N)</c> the identifier <c>N</c>,
    /// and DOC-A.1-92 gives the implementor-defined image to GnuCOBOL), and the <c>--permissive</c> coercion of such an argument at a
    /// character position (<c>IntrinsicRenderer</c>'s string-argument visitor).</summary>
    public BoundOperand? EnclosedOperand => Expr switch
    {
        BoundNumRef r => r.AsOperand(),
        BoundNumLiteral l => l.AsOperand(),
        _ => null,
    };
}

/// <summary>A figurative constant operand (ISO §2023:8.3.3.6). <paramref name="Kind"/> ∈ {Z=ZERO, S=SPACE, H=HIGH-VALUE,
/// L=LOW-VALUE, Q=QUOTE}; its value is materialized against the receiving / other operand's category and width (a
/// single occurrence in DISPLAY, the receiver width in MOVE, the other operand's width in a comparison). NULL is
/// NOT one — it is <see cref="BoundPredefinedNull"/>.</summary>
public sealed record BoundFigurative(char Kind) : BoundOperand
{
    /// <summary>The DIGIT this figurative's character is in the program's ALPHANUMERIC collating sequence, or null when
    /// it is no digit — a bind-time fact of the program, set by the binder's one producer of a written
    /// figurative (<c>ExpressionBinder.FigurativeOperand</c>). A PROGRAM COLLATING SEQUENCE can make HIGH-VALUE or
    /// LOW-VALUE a digit, and such a fill sends a NUMBER to a numeric or numeric-edited receiver of
    /// alphanumeric class (<see cref="MoveClassifier.SendsNumber"/>). SPACE and QUOTE are never one (their characters are
    /// fixed), nor ZERO, a category of its own.</summary>
    public char? AlphanumericDigit { get; init; }

    /// <summary>The same digit in the program's NATIONAL collating sequence (§2023:8.3.3.6.4 GR6/GR7: a receiver of national
    /// class reads its HIGH-VALUE and LOW-VALUE there), or null — what a USAGE NATIONAL numeric-edited receiver is sent
    /// (the 2002 case: <c>ALPHABET NAT7 FOR NATIONAL IS N"7"</c> makes LOW-VALUE 777 there).</summary>
    public char? NationalDigit { get; init; }

    /// <summary>The fill CHARACTER of this figurative in each receiving character context, a bind-time fact of the program's collating sequences
    /// (as <see cref="AlphanumericDigit"/> is), set by the binder's one producer of a written figurative
    /// (<c>ExpressionBinder.FigurativeOperand</c>) through the one fill rule; null on a figurative the compiler synthesizes (SPACE or ZERO, whose
    /// character no sequence changes). A consumer asks <see cref="MoveClassifier.FillFor(BoundFigurative, DataItem)"/> and never re-derives the rule.</summary>
    public FigurativeFills? Fills { get; init; }
}

/// <summary>A figurative's fill character per receiving character context (<see cref="BoundFigurative.Fills"/>).</summary>
public readonly record struct FigurativeFills(char Alphanumeric, char National, char Boolean);

/// <summary>The predefined NULL — an IDENTIFIER (ISO §2023:8.4.3.1.2 Format 8 predefined-address, and the NULL arm of
/// Format 6 predefined-object), never a figurative constant or a literal: "a predefined address of class pointer or
/// a predefined content of class message-tag" (§2023:8.4.3.10.1), and as the null object reference "class object and
/// category object reference" (§2023:8.4.3.7.3 SR2). Its class is the associated data item's (§2023:8.4.3.10.3 SR1), so the
/// node carries none; the consumers that admit it decide it against their other operand or formal.
/// <para>⛔ It is produced ONLY in a §2023:8.4.3.10.3 SR1 context — <see cref="ExpressionBinder.NullAdmittingOperand"/>
/// is the one producer, and every other operand slot is refused by
/// <see cref="ExpressionBinder.NonNumericLiteralOperand"/> before a consumer can see it: as
/// <c>BoundFigurative('N')</c> it would reach every generic figurative consumer and run as LOW-VALUE.</para></summary>
public sealed record BoundPredefinedNull : BoundOperand
{
    /// <summary>The one instance — NULL has no operand-specific state.</summary>
    public static BoundPredefinedNull Instance { get; } = new();

    private BoundPredefinedNull() { }
}

/// <summary>The figurative <c>ALL "literal"</c> (ISO §2023:8.3.3.6 Format 6): the multi-character <paramref name="Literal"/>
/// repeated to the associated width (the receiver in a MOVE, the other operand in a comparison — GR2) or used once in a
/// length-unspecified context such as DISPLAY (GR3c).</summary>
public sealed record BoundAllLiteral(string Literal) : BoundOperand
{
    /// <summary>True when the literal is one or more digit characters — the shape of ISO §2023:14.9.25.3 SR5's sole
    /// surviving figurative→numeric MOVE ("an ALL "literal" figurative constant (containing only digits) … to an
    /// integer numeric item"). The ONE definition both the binder's edition gates and the emitter's value/image
    /// split consult (feedback_one_mechanism_per_job).</summary>
    public bool IsDigitOnly => Literal.Length > 0 && Literal.All(c => c is >= '0' and <= '9');

    /// <summary>The literal's data category — literal-1's own (§2023:8.3.3.6.3 SR2 admits an alphanumeric, boolean or
    /// national literal-1; §2023:14.9.25.4 GR7 / Table 17 give the ALL figurative that category): Alphanumeric for
    /// <c>ALL "…"</c> / <c>ALL X"…"</c>, National for <c>ALL N"…"</c> / <c>ALL NX"…"</c>, Boolean for
    /// <c>ALL B"…"</c> / <c>ALL BX"…"</c>. Set by <c>ConcatFolder.AllLiteral</c>, the ONE constructor from source text, in the binder
    /// that owns the literal's fold (the bound tree names no binding type).</summary>
    public PicCategory Category { get; init; } = PicCategory.Alphanumeric;

    /// <summary>Literal-1 is one its edition gate refuses — <see cref="BoundStringLiteral.IsRefused"/>'s rule, set by
    /// <c>ConcatFolder.AllLiteral</c> (kb/Work PB7431).</summary>
    public bool IsRefused { get; init; }

    /// <summary>Literal-1 denotes no value: <see cref="BoundStringLiteral.NoValue"/>'s rule.</summary>
    public bool NoValue { get; init; }

    /// <summary>False for a BARE symbolic-character figurative (§2023:8.3.3.6.2 Format 7 without ALL):
    /// its VALUE semantics are the ALL-literal fill (§2023:8.3.3.6.4 GR2/GR10 — one node carries both), but the syntax
    /// screens that bar "a figurative constant that begins with the word ALL" (STRING/UNSTRING §2023:14.9.43.3 SR2 /
    /// §2023:14.9.48.3 SR5; INSPECT §2023:14.9.22.3 SR3) key on THIS — the word, not the semantics.</summary>
    public bool BeginsWithAll { get; init; } = true;
}

/// <summary>An operand the binder could not give a meaning to — the backend emits a loud runtime guard (§1.4).
/// ⛔ THE WRONG USE IS UNREPRESENTABLE: the constructor is private, and the node is obtainable
/// only as a <see cref="Refused"/> (the SOURCE is wrong and the site reported the rule — the one statement funnel
/// fails the compile with COBOL2362 if the statement drew no error) or as an <see cref="Unbuilt"/> shape
/// (WiseOwl COBOL's gap, announced by that funnel as COBOL1756). Either way it can never compile SILENTLY into a
/// run-time abort, which is what a STRING sending ALL literal (§2023:14.9.43.3 SR2) did before.</summary>
public sealed record BoundOperandError : BoundOperand, IBoundErrorNode<BoundOperandError>
{
    /// <summary>The failure this node carries (<see cref="BoundFailure"/>).</summary>
    public BoundFailure Failure { get; }

    /// <summary>What could not be bound — the text of the run-time guard.</summary>
    public string Feature => Failure.Feature;

    /// <summary>True for a shape WiseOwl COBOL has not built; false for a refusal of the source.</summary>
    public bool IsUnbuilt => Failure.IsUnbuilt;

    private BoundOperandError(BoundFailure failure) { Failure = failure; }

    static BoundOperandError IBoundErrorNode<BoundOperandError>.Of(BoundFailure failure) => new(failure);
}

// ── Boolean expressions (ISO §2023:8.8.2; Phase-4 track (a) increment 2) — a SEPARATE value channel from the numeric
//    BoundExpr and the DISPLAY/MOVE BoundOperand: a boolean value IS a '0'/'1' string (D-B1), combined by the
//    B-AND/B-OR/B-XOR/B-NOT operators. It never enters the numeric channel (NumericRenderer) or the string
//    channel (OperandCharacters) — the emitter routes it through BooleanRenderer over the runtime CobolBool. ─────────

/// <summary>A bound boolean expression (DESIGN §11 / ISO §2023:8.8.2).</summary>
[BoundNode]
public closed record BoundBoolExpr
{
    /// <summary>Where the source writes it (<see cref="WrittenPositions"/>); unset for a node the compiler made.</summary>
    public WrittenAt WrittenAt { get; init; }
}

/// <summary>A boolean literal <c>B"1010"</c>, decoded to its '0'/'1' bit string.</summary>
public sealed record BoundBoolLiteral(string Bits) : BoundBoolExpr;

/// <summary>A reference to a category-boolean data item (including a static ref-mod of one).</summary>
public sealed record BoundBoolRef(Place Place) : BoundBoolExpr;

/// <summary>A BOOLEAN-result function reference as a boolean-expression operand (ISO §2023:8.8.2 — "an identifier
/// referencing a boolean data item": §2023:8.4.3.1.2 makes a function-identifier an identifier and §2023:8.4.3.2.4 GR1 a
/// reference to a temporary data item, whose class/category is the function's type — §2023:15.13.1 BOOLEAN-OF-INTEGER).
/// Renders as the call's '0'/'1' string image through the ONE string channel.</summary>
public sealed record BoundBoolCall(BoundIntrinsicCall Call) : BoundBoolExpr;

/// <summary>A figurative constant as a boolean operand, <c>ZERO</c> (<c>[ALL] ZERO</c>, §2023:8.3.3.6.2 Format 1) or the Format 6 <c>ALL B"…"</c>, where another
/// operand gives it a length (ISO §2023:8.3.3.6.4 GR2): the sibling in a binary operation, the other side of a relation. The operand of a B-NOT or of a shift has the
/// length of its own rule and is a <see cref="BoundBoolLiteral"/> (<c>BooleanExpressionBinder.AtOwnLength</c>).
/// <para><paramref name="IsAllLiteral"/> is true for the Format 6 ALL literal, the operand §2023:8.8.2 rules 4 and 5 and §2023:14.9.8.3 SR3 restrict. ZERO is
/// a DISJOINT §2023:8.8.2 alternative (its ALL is Format 1's optional word, §2023:8.3.3.6.3 SR2 excludes figuratives from Format 6).</para></summary>
public sealed record BoundBoolAll(string Bits, bool IsAllLiteral = false) : BoundBoolExpr;

/// <summary>A binary boolean operation (<paramref name="Op"/> ∈ <c>'&amp;'</c> B-AND / <c>'|'</c> B-OR /
/// <c>'^'</c> B-XOR), positionwise with rule-9 right-zero-extension and rule-10 result length (§2023:8.8.2).</summary>
public sealed record BoundBoolBinary(BoundBoolExpr Left, char Op, BoundBoolExpr Right) : BoundBoolExpr;

/// <summary>Boolean negation (B-NOT) — length preserved (ISO §2023:8.8.2 GR10).</summary>
public sealed record BoundBoolNot(BoundBoolExpr Operand) : BoundBoolExpr;

/// <summary>The four boolean shift operators (ISO §2023:8.8.2, COBOL-2023): logical (fill boolean 0) or circular
/// (rotate), left or right.</summary>
public enum BoolShiftKind { Left, Right, LeftCircular, RightCircular }

/// <summary>A boolean shift/rotate (ISO §2023:8.8.2 GR8, COBOL-2023): shift <paramref name="Operand"/> by the
/// integer <paramref name="Count"/>. The result length equals the operand's length (rule 9 — the count contributes
/// no positions). NOTE the rule-7b context-sensitive precedence (a shift inheriting a preceding B-OR/B-XOR's
/// precedence) is a documented refinement — the grammar binds the shift tighter than B-AND (the unmixed default
/// case, which the Annex A Table A.2 oracle exercises).</summary>
public sealed record BoundBoolShift(BoundBoolExpr Operand, BoolShiftKind Kind, BoundExpr Count) : BoundBoolExpr;

/// <summary>A boolean expression the binder could not give a meaning to — the backend emits a loud runtime guard (§1.4).
/// ⛔ THE WRONG USE IS UNREPRESENTABLE: the constructor is private, and the node is obtainable
/// only as a <see cref="Refused"/> (the SOURCE is wrong and the site reported the rule — the one statement funnel
/// fails the compile with COBOL2362 if the statement drew no error) or as a <see cref="Carry"/> of a failure already
/// on the ledger from another value channel, which keeps its <see cref="IsUnbuilt"/> mark (an unbuilt shape is WiseOwl
/// COBOL's gap, announced by that funnel as COBOL1756). Either way it can never compile SILENTLY into a
/// run-time abort, which is what a STRING sending ALL literal (§2023:14.9.43.3 SR2) did before.</summary>
public sealed record BoundBoolError : BoundBoolExpr, IBoundErrorNode<BoundBoolError>
{
    /// <summary>The failure this node carries (<see cref="BoundFailure"/>).</summary>
    public BoundFailure Failure { get; }

    /// <summary>What could not be bound — the text of the run-time guard.</summary>
    public string Feature => Failure.Feature;

    /// <summary>True for a shape WiseOwl COBOL has not built; false for a refusal of the source.</summary>
    public bool IsUnbuilt => Failure.IsUnbuilt;

    private BoundBoolError(BoundFailure failure) { Failure = failure; }

    static BoundBoolError IBoundErrorNode<BoundBoolError>.Of(BoundFailure failure) => new(failure);
}

/// <summary>A boolean expression used as a RELATION operand (ISO §2023:8.8.4.2.2) — the ONE carrier that lets a
/// boolean expression sit in a <see cref="BoundRelational"/> beside another boolean operand (item↔item compares
/// ride the SAME BoundRelational + renderer branch, never a parallel node; feedback_one_mechanism_per_job).
/// <para>It is the SENDING form of a BY CONTENT boolean-expression-1 / boolean literal-2 argument of a CALL, an INVOKE or a function too:
/// §2023:14.8.2.3.3 2) d) makes the crossing "the same as for a MOVE statement with the argument as the sending operand", so the
/// argument rides the one MOVE receiving store (<c>ElementaryMoveConverter.Convert</c>) like every other sender. Its value has the length §2023:8.8.2
/// gives the expression, a literal's positions counted, as it has in COMPUTE (<see cref="BoundComputeBoolean"/>).</para></summary>
public sealed record BoundBoolOperand(BoundBoolExpr Expr) : BoundOperand;

// ── Conditions ─────────────────────────────────────────────────────────────────────────────────────────────────

/// <summary>A bound condition — a side-effect-free predicate tree (DESIGN §11).</summary>
[BoundNode]
public closed record BoundCondition;

/// <summary>A relational comparison <c>left op right</c>: <paramref name="Op"/> is the relation (ISO §2023:8.8.4.2.2), never a
/// backend's spelling of it; the emitter spells it.</summary>
public sealed record BoundRelational(BoundOperand Left, RelationalOperator Op, BoundOperand Right) : BoundCondition
{
    /// <summary>The left operand is a selection subject, which has its value before the selection object is evaluated: "at the beginning of the execution of the EVALUATE
    /// statement" (§2023:14.9.13.4 GR3). The operands of any other relation are evaluated before the operators of both.</summary>
    public bool LeftIsSubject { get; init; }
}

/// <summary>The combination a <see cref="BoundLogical"/> makes of its operands: the logical operators AND, OR and XOR of a
/// complex condition ("The logical operators are the words AND, NOT, OR, EXCLUSIVE-OR, and XOR", ISO §2023:8.7.6; NOT is
/// <see cref="BoundNot"/>), and the exclusive OR the EVALUATE desugar also uses. The bound tree carries the operation, never a
/// backend's operator text.</summary>
public enum LogicalOperator
{
    And,
    Or,
    Xor,
}

/// <summary>A logical combination (<see cref="LogicalOperator"/>) of sub-conditions; an <see cref="LogicalOperator.And"/> of no
/// operands is true.</summary>
public sealed record BoundLogical(LogicalOperator Op, IReadOnlyList<BoundCondition> Operands) : BoundCondition;

/// <summary>Logical negation.</summary>
public sealed record BoundNot(BoundCondition Operand) : BoundCondition;

/// <summary>A simple boolean condition (ISO §2023:8.8.4.3): a boolean expression of length 1 used as a condition —
/// true iff its value is boolean 1 (GR1). Negation composes via <see cref="BoundNot"/>.</summary>
public sealed record BoundBooleanCondition(BoundBoolExpr Expr) : BoundCondition;

/// <summary>A level-88 condition-name membership test over its (already-resolved) conditional variable place.</summary>
public sealed record BoundCondition88(Place Parent, Condition88 Condition, bool CheckRangeInvalid = false) : BoundCondition, IBoundImplicitOperands
{
    /// <summary>A condition-name reference names the condition-name, not its conditional variable, which the test reads on the statement's
    /// behalf (X3.23-1985 USE FOR DEBUGGING general rule 5: "explicitly references").</summary>
    public IEnumerable<object> ImplicitOperands => [Parent];
}

/// <summary>An alphanumeric/national THRU-range membership test (the EVALUATE WHEN <c>lo THRU hi</c> form, and the
/// carrier for EC-RANGE-INVALID checking): <c>Left</c> is within [<c>Lo</c>, <c>Hi</c>] in the effective collating
/// sequence. When <paramref name="CheckInvalid"/> and <c>lo</c> collates after <c>hi</c> (§2023:14.7.8 GR2) the nonfatal
/// EC-RANGE-INVALID is set and the range is treated as empty — realized by the runtime <c>CobolString.ThruMember</c>
/// (the empty behaviour is already emergent from the inclusive-bound test, so only the EC-set is added).
/// <para><paramref name="Collation"/> is the collating sequence alphabet-name-1 of the range's <c>IN</c> phrase names (its carrier's
/// identity, <see cref="RangeCollationId"/>), or null when the phrase is absent. §2023:14.7.8 GR2 makes it the ordering outright — "the collating sequence used for range
/// evaluation is the collating sequence defined by that alphabet" — so it OVERRIDES the implementor default, which
/// for this compiler is the PROGRAM COLLATING SEQUENCE: a range under <c>IN STANDARD-1</c> collates natively even
/// inside a program whose PCS reorders the alphabet. The identity of the carrier the one resolver made rides here
/// (<c>SpecialNamesBinder.TryResolveRangeAlphabet</c>), so the renderer looks no alphabet-name up.</para>
/// <para>⛔ A RANGE WITH AN <c>IN</c> PHRASE ALWAYS BINDS TO THIS NODE, checked or not, because the alternative
/// lowering — a pair of <c>BoundRelational</c>s — has nowhere to put a per-range collating sequence: a relation's
/// sequence is derived from its operands' categories, which is exactly the rule the IN phrase overrides. The
/// unchecked rendering of this node is the same inclusive <c>Compare</c> pair that lowering produced.</para>
/// <para><paramref name="HighSteps"/> are what evaluating <c>Hi</c> activates, run when the pair's second relation is reached
/// (§2023:14.9.13.4 GR4a.5's AND, §2023:8.8.4.13 GR1 and GR2); null when it activates nothing, and under
/// <paramref name="CheckInvalid"/>, whose question is asked of both ends.</para></summary>
public sealed record BoundRangeMembership(BoundOperand Left, BoundOperand Lo, BoundOperand Hi, bool CheckInvalid,
    RangeCollationId? Collation = null, IReadOnlyList<BoundStatement>? HighSteps = null) : BoundCondition;

/// <summary>A sign condition: <paramref name="Expr"/> IS [NOT] {POSITIVE | NEGATIVE | ZERO}. <paramref
/// name="Format2Float"/> marks the ISO §2023:8.8.4.7 Format 2 form — a bare (unparenthesized) standard
/// floating-point data-name — which tests the IEEE sign BIT (§2023:8.8.4.7.4 GR2: +0.0 IS POSITIVE, −0.0 IS
/// NEGATIVE) rather than the Format-1 algebraic value.</summary>
public sealed record BoundSignCondition(BoundExpr Expr, char Kind, bool Negated, bool Format2Float = false) : BoundCondition;   // Kind: P/N/Z

/// <summary>The §2023:8.8.4.8 omitted-argument condition (program, function and method forms):
/// <c>data-name-1 IS [NOT] OMITTED</c> over a formal parameter of THIS source element — rendered from the
/// formal's <see cref="OmittedProbe"/>, the ONE presence fact (a program/function formal's null carrier, a
/// method formal's presence parameter) that GR1c's transitive forwarding reads too.</summary>
public sealed record BoundOmittedCondition(OmittedProbe Probe, bool Negated) : BoundCondition;

/// <summary>A class condition: <paramref name="Operand"/> IS [NOT] {NUMERIC | ALPHABETIC | ALPHABETIC-UPPER |
/// ALPHABETIC-LOWER, BOOLEAN} (ISO §2023:8.8.4.4). <paramref name="ClassKind"/> is one of
/// <see cref="WiseOwl.Cobol.Compiler.Binding.ClassConditionModel"/>'s kind constants — N, A, U, L, B — which is also the tag
/// its §2023:8.8.4.4.3 operand rules are keyed on. The class-name and alphabet-name alternatives have their own
/// bound nodes (<see cref="BoundUserClassCondition"/>, <see cref="BoundCodedSetClassCondition"/>).</summary>
public sealed record BoundClassCondition(BoundOperand Operand, char ClassKind, bool Negated) : BoundCondition;

/// <summary>A USER-DEFINED class condition (ISO §2023:8.8.4.4 with a SPECIAL-NAMES class-name, §2023:12.3.7): true when
/// the operand consists entirely of <paramref name="Members"/> (the clause's literals expanded at bind time).</summary>
public sealed record BoundUserClassCondition(BoundOperand Operand, string Members, bool Negated) : BoundCondition;

/// <summary>A class condition whose class is an ALPHABET-NAME (ISO §2023:8.8.4.4.4 GR3a): true when
/// the operand's content consists entirely of characters in the CODED CHARACTER SET the alphabet identifies
/// (§2023:12.3.7.4 GR7 Table 6 — never a LOCALE alphabet, §2023:8.8.4.4.3 SR2). <paramref name="Kind"/> is the runtime
/// membership test (<c>CobolClass.CodedSetKind</c>): Ascii for STANDARD-1/2 (the 128 ISO/IEC 646 IRV characters);
/// ScalarValues for UCS-4 / UTF-8 (every character except an unpaired surrogate); AllNative for NATIVE / UTF-16 /
/// a literal-phrase alphabet (GR7 k4 puts every native character in the set, so the test is TRUE for any content —
/// deliberate, not vacuous: the SET is total even though the SEQUENCE is remapped).</summary>
public sealed record BoundCodedSetClassCondition(BoundOperand Operand, string Kind, bool Negated) : BoundCondition;

/// <summary>Stage one of a VALIDATE statement for an item whose PICTURE asks something of single character positions: an edited item, and an
/// alphanumeric one with an 'A' or a '9' among its symbols (<c>PIC A9XX</c>, §2023:13.18.40.4 GR14 NOTE 1) (ISO §2023:14.9.50.4 GR6 a: "checked for compatibility with the PICTURE, SIGN,
/// and USAGE clauses"): true when the content of <paramref name="Operand"/> is one its PICTURE admits. §2023:13.18.40.4 GR15 says what each symbol's character position "will be checked to contain" (an insertion symbol its
/// character, 'A' an alphabetic character, '9' a digit, a suppression or floating symbol what editing leaves there), which for a numeric-edited
/// picture is the content being a possible result of editing (the test §2023:14.6.13.2 GR4 makes of a de-editing sender); a format-2 picture is
/// checked under the locale current at the check (GR19). <paramref name="Positions"/> is the character-string whose symbols are asked one position
/// at a time, for the categories without zero suppression and floating insertion; null for a numeric-edited item. No COBOL condition spells it: the VALIDATE binder alone binds it.</summary>
public sealed record BoundPictureConformance(BoundFieldOperand Operand, string? Positions) : BoundCondition;

/// <summary>A condition the binder could not resolve — the backend emits a loud runtime guard (§1.4).</summary>
public sealed record BoundConditionError : BoundCondition, IBoundErrorNode<BoundConditionError>
{
    /// <summary>The failure this node carries (<see cref="BoundFailure"/>).</summary>
    public BoundFailure Failure { get; }

    /// <summary>What could not be bound — the text of the run-time guard.</summary>
    public string Feature => Failure.Feature;

    /// <summary>True for a shape WiseOwl COBOL has not built (a deferred reference); false for a refusal.</summary>
    public bool IsUnbuilt => Failure.IsUnbuilt;

    private BoundConditionError(BoundFailure failure) { Failure = failure; }

    static BoundConditionError IBoundErrorNode<BoundConditionError>.Of(BoundFailure failure) => new(failure);

    /// <summary>The condition channel's ledger names the condition form under its own descriptor (COBOL2319,
    /// <c>UnreportedConditionRefusal</c>): a program that compiles contains no condition error node.</summary>
    static Editions.Diagnostics.DiagnosticDescriptor IBoundErrorNode<BoundConditionError>.RefusalLedger =>
        Editions.Diagnostics.DiagnosticCatalog.UnreportedConditionRefusal;

    static string IBoundErrorNode<BoundConditionError>.RefusalNote(string feature) => $"the condition form {feature}";
}

/// <summary>A condition carrying the user-defined-function <paramref name="Activations"/> its
/// <paramref name="Inner"/> predicate consumes, for a CONDITIONALLY or REPEATEDLY evaluated window: each
/// activation runs ONCE PER EVALUATION of this condition — a function-identifier "references a temporary data
/// item whose value is determined when the function is referenced at runtime" (ISO §2023:8.4.3.2.4 GR1, spec :6963) and its
/// arguments are evaluated "at the beginning of the evaluation of the function-identifier" (§2023:8.4.3.2.4 GR6a, spec :6995), and
/// functions in conditions are evaluated "if and when the conditions containing them are evaluated"
/// (§2023:8.8.4.13 GR2). The binder attaches the statement-pending activations here instead of the once-per-statement
/// hoist at every such window: a PERFORM UNTIL / VARYING UNTIL condition (re-evaluated per iteration, §2023:14.9.28),
/// a SEARCH / SEARCH ALL WHEN condition (per pass, §2023:14.9.37), an EVALUATE selection-object term (per WHEN
/// consideration, §2023:14.9.13), and a non-first AND/OR combined-condition operand (§2023:8.8.4.13 GR1 short-circuit).
/// The renderer emits an immediately-invoked <c>Func&lt;bool&gt;</c> so the activations execute exactly when the
/// C# condition text evaluates — including inside loop headers and short-circuited <c>&amp;&amp;</c>/<c>||</c>
/// chains. This is the ONE deliberate exception to the "side-effect-free predicate tree" contract above; the
/// activations are the SAME lowering the hoist uses (one mechanism).
/// <para>⚠ <paramref name="Activations"/> is <see cref="BoundStatement"/>, not <see cref="BoundCallProgram"/>,
/// because the statement-pending list it drains from carries BOTH pre-op kinds (see
/// <c>ProcedureBindState.PendingPreOps</c>): a user-function activation AND a D18 function-bearing subscript's §2023:15.4
/// temporary store. The window rule is identical for both — §2023:8.8.4.13 GR2 governs "functions",
/// not one spelling of them — so widening the carrier is what makes the subscript case ride the machinery the
/// UDF case already proved, instead of a parallel one.</para></summary>
public sealed record BoundUdfEvaluated(IReadOnlyList<BoundStatement> Activations, BoundCondition Inner)
    : BoundCondition;

// ── Statements ─────────────────────────────────────────────────────────────────────────────────────────────────

/// <summary>A bound statement.</summary>
[BoundNode]
public closed record BoundStatement
{
    /// <summary>True when this node is not a statement the programmer wrote but a step of EVALUATING AN OPERAND of
    /// one — every pre-op drained from <c>ProcedureBindState.PendingPreOps</c> (a user-function activation, an inline method
    /// invocation, a D18 function-bearing subscript's §2023:15.4 temporary store, a sending-value temp) and every
    /// object-property accessor lowered around a statement. Wherever the step runs —
    /// hoisted before the statement, or inside a per-evaluation window's lambda — a condition it raises or
    /// propagates belongs to the statement it was written in: ISO §2023:14.9.33.4 GR2a.1) ("the one in which the
    /// exception condition was raised") and 2. ("for an inline invocation or a function invocation, … the statement
    /// in which the inline invocation or function invocation was specified"), and NOTE 1 ("If an exception condition
    /// was raised during the evaluation of 'a', transfer would be after the END-IF"). So its RESUME landing never
    /// falls back into that statement and never writes a <c>goto</c> (which a lambda cannot hold): the statement
    /// emitter opens <c>DispatchState.OperandEvaluation</c> around it, and the ONE landing
    /// (<c>DispatchState.ResumeLandingNode</c>) unwinds to the carrying statement's <see cref="BoundActivationSite"/>.
    /// Set at exactly two places — <c>OperandEvaluationWindow.DrainPending</c> and <c>OoBinder.OoWrapPropertyOps</c> — never by a
    /// construction site remembering to.</summary>
    public bool OperandEvaluation { get; init; }

    /// <summary>⛔ TRUE WHEN THIS OPERAND-EVALUATION STEP BELONGS TO AN ARGUMENT OF A FUNCTION-IDENTIFIER OR OF AN INLINE METHOD INVOCATION (or to the object the method is
    /// invoked on). A condition it raises means that the element is not activated: "If an exception condition exists, no function is activated"
    /// (ISO §2023:8.4.3.2.4 GR6a; §2014:8.4.2.2.3 GR6a; §2002:8.4.2.2.3 GR5a), "no method is invoked" (§2023:14.9.23.4 GR7a by §2023:8.4.3.4.4 GR1). The identifier then
    /// references no value, and the statement it is written in ends (determination D-FUNCTION-NOT-ACTIVATED). Set by
    /// <c>OperandEvaluationWindow.MarkArgumentSteps</c> alone, when the argument list is bound.</summary>
    public bool ArgumentEvaluation { get; init; }

    /// <summary>⛔ WHERE THE STATEMENT IS WRITTEN — ON EVERY STATEMENT NODE, STAMPED BY THE ONE FUNNEL. A rule asked AFTER binding, from the bound tree (every gate of
    /// <c>VersionConformancePass</c>'s bound-tree arm: the SORT/MERGE/COMMIT/ROLLBACK placement rules, the SET and MOVE
    /// edition gates), has no parse tree to read a position off, and a bound node carries no span, so the position is a
    /// property of the base node, set once by <c>StatementBinder.BindStatement</c> — the one place every statement the
    /// grammar accepted passes through, which already positions the diagnostic cursor — so a NEW
    /// statement node, and a NEW gate over one, inherits it by construction. Unset for a node the binder synthesised
    /// (an implicit-series member, a pre-op, a wrapper): the walker that reads it leaves the enclosing statement's
    /// position standing (<c>DiagnosticCursorExtensions.At</c>).</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor At { get; internal set; }

    /// <summary>⛔ WHERE THE STATEMENT IS WRITTEN IN THE FILE THE USER EDITS (DESIGN-listing.md section 6.9): the span every backend places
    /// the statement's sequence point at. Stamped by <c>StatementBinder.BindStatement</c> on the node it returns for a statement the
    /// programmer wrote (the outermost node: a checked wrapper, a debug trigger, an implicit series), so the backend maps the statement's
    /// code once, there. Null for a node the binder synthesised (its code is part of the statement that encloses it) and for a statement
    /// of a skeleton read from the repository, whose text is no file of this compilation.</summary>
    public StatementSpan? Span { get; internal set; }

    /// <summary>The user's source line of this statement - the X3.23-1985 DEBUG-LINE of a debugging section that "the statement
    /// ... causes" to run (§1985:XV.3.2.4 GR21 a, a USE procedure the statement executes), stamped by
    /// <c>StatementBinder.BindStatement</c> only in a program with a debug subject in the declaratives portion (a USE procedure);
    /// 0 otherwise, and for a node the binder synthesised.</summary>
    public int DebugLine { get; internal set; }

    /// <summary>⛔ WHETHER THE STATEMENT IS EVALUATED BY NATIVE ARITHMETIC UNDER ARITHMETIC IS STANDARD: true when
    /// it performs an operation of its own and every one has an operand of usage binary-char … float-extended (§2002:8.8.1.3,
    /// §2014:8.8.1.3; <c>NativeArithmeticOperations.StatementUsesNativeArithmetic</c>), false otherwise, each operation then
    /// carrying its own decision (<see cref="BoundExpr.NativeArithmeticOperation"/>); null when
    /// the source element's arithmetic is not STANDARD, and for a node the binder synthesised, which inherits the statement
    /// that encloses it. Stamped by <c>StatementBinder.BindStatement</c> on the outermost node, which bound the statement under
    /// the same decision; <c>StatementEmitter.EmitStatement</c> pushes it so the renderers read the arithmetic in force.</summary>
    public bool? NativeArithmeticOperation { get; internal set; }
}

/// <summary>⛔ A DEFERRAL, AND NOTHING ELSE: a statement whose construct WiseOwl COBOL HAS NOT BUILT. The backend
/// emits a loud runtime guard (§1.4) and <see cref="StatementBinder.BindStatement"/> reports COBOL1756 at
/// compile time, so the gap is visible before the program is run.
/// <para>⛔ IT IS NOT THE CARRIER FOR AN ILL-FORMED OPERAND OR AN ILLEGAL PLACEMENT. The emitter could not tell
/// those from a gap, so a violated syntax rule would reach the programmer as
/// a claim that THE COMPILER is incomplete when in fact THE SOURCE is wrong — at run time, and on an
/// unexecuted path not at all. A statement whose operand or position the standard forbids reports its own
/// diagnostic (<see cref="Editions.Diagnostics.DiagnosticCatalog.StatementOperandRule"/> or the rule's own
/// descriptor, per ISO §2023:4.2.2 ¶2's compile-time mechanism) and binds to <see cref="BoundRejected"/>; it does NOT
/// come here. If you are about to construct one of these while holding a §/SR citation for why the SOURCE is
/// wrong, that citation is telling you this is the wrong node — build a <see cref="BoundRejected"/> instead. A
/// deferral's message never carries the vocabulary of a violated rule (a syntax-rule number, "shall", "extension",
/// "general format").
/// <para>An operand the reference resolver could not bind is the one case a SITE cannot classify — the null means
/// "reported" (an undefined name, a subscript on a non-table) or "a shape the resolver has not built" — so the
/// funnel classifies it: a <c>BoundUnsupported</c> from a statement whose bind already drew an error is a
/// refused statement and announces nothing.</para></summary>
public sealed record BoundUnsupported(string Feature) : BoundStatement;

/// <summary>⛔ A STATEMENT WHOSE MEANING IS EACH EXPANSION'S (OO deep-dive D12 determination 6). A
/// parameterized class definition that nothing expands binds its method bodies as itself, so every rule of their text is
/// asked; but a statement that reaches a method or property THROUGH a parameter-name — an INVOKE whose receiver is a
/// formal-typed reference or a formal class-name, SELF or SUPER whose search runs into a formal superclass, an inline
/// invocation or an object property of a formal-typed object — selects a method (or a property's description) only once
/// the actual is substituted (ISO §2023:9.3.8.2.4), and every expansion re-binds it with that actual. Its operands were bound
/// for their own rules before the site deferred (<see cref="Binding.EditionContext.NoteExpansionDeferred"/>); this node
/// is what <c>StatementBinder.BindStatement</c> keeps in its place. Never emitted: no pass that produces code reads a
/// skeleton's bound tree (<c>OoDriver.SkeletonClasses</c>). <paramref name="Construct"/> names what waits.
/// <paramref name="Bound"/> is what the verb binder built for the statement, KEPT so the generated
/// <c>StatementChildren</c> walk reaches the statements nested in it: an IF whose condition reads through a
/// formal defers, but its branches are the same in every expansion, so the edition pass asks their gates in the
/// skeleton. Null when the site IS the deferral and built nothing else (an INVOKE or SET through a formal).</summary>
public sealed record BoundDeferredToExpansion(string Construct, BoundStatement? Bound = null) : BoundStatement;

/// <summary>⛔ A REFUSAL, AND NOTHING ELSE: a statement the SOURCE got wrong — written in a shape no
/// general format prints, or with an operand its syntax rules exclude. It is the other half of the split with
/// <see cref="BoundUnsupported"/>: an ungrammatical statement and an unbuilt feature must not
/// compile to the same COBOL1756 warning and the same run-time abort.
/// <para>The WRONG USE IS UNREPRESENTABLE: the constructor is private and <see cref="Report"/> is the only way to
/// obtain one, and it records the error (ISO §2023:4.2.2 ¶2's compile-time indication) before it returns — so a refusal
/// can never be silent, and since any error fails the compile before code generation, a refusal can never be
/// compiled into a program either (<c>StatementEmitter</c> throws if one ever arrives).</para></summary>
public sealed record BoundRejected : BoundStatement
{
    /// <summary>The COBOL#### code the refusal was reported under — always an error; null when a CALLEE reported it
    /// (<see cref="Reported"/>).</summary>
    public string? Code { get; }

    private BoundRejected(string? code) => Code = code;

    /// <summary>For a refused SORT or MERGE whose sort-merge file was resolved: the file and the INPUT/OUTPUT PROCEDURE ranges the refusal
    /// left. The refused statement is never a <see cref="BoundSort"/>/<see cref="BoundMerge"/>, so the placement of
    /// a RELEASE or RETURN written in those ranges cannot be judged against it; one written elsewhere still can.</summary>
    public RefusedSortMerge? RefusedSortMerge { get; private init; }

    /// <summary>This refusal, marked as the refusal of a SORT or MERGE statement.</summary>
    public BoundRejected RefusingSortMerge(RefusedSortMerge refused) => this with { RefusedSortMerge = refused };

    /// <summary>A refusal whose diagnostic a CALLEE already reported — a file-name or procedure-name resolution, an
    /// operand screen, a placement rule (a bare <c>return new BoundNop();</c> after such a
    /// call would leave nothing to check that the callee had in fact reported). The refusal is put on the ledger, and the
    /// one statement funnel fails the compile with COBOL2362 if the statement drew no error.
    /// <para>⛔ NOT for a null from the reference resolver: that null is either reported or a shape WiseOwl COBOL has not
    /// built, and only the funnel can tell which — bind a <see cref="BoundUnsupported"/> there.</para></summary>
    public static BoundRejected Reported(EditionContext edition)
    {
        edition.NoteRefusal(Editions.Diagnostics.DiagnosticCatalog.UnreportedRefusal, "a statement");
        return new BoundRejected((string?)null);
    }

    /// <summary>⛔ A STATEMENT WHOSE MEANING RESTS ON A CLAUSE ALREADY REFUSED WHERE IT IS WRITTEN: a START or READ
    /// whose KEY operand is judged against a file control entry key clause (<see cref="FileModel.RelativeKeyRefused"/>,
    /// <see cref="FileModel.RecordKeyClauseRefused"/>) that the entry's own resolution or syntax rules refused and reported, or a SORT
    /// or MERGE whose COLLATING SEQUENCE phrase names an alphabet whose ALPHABET clause was refused. The
    /// statement has no meaning and no rule of its own to report: a second verdict about the refused operand, at the statement,
    /// would be a cascade of the first. The refusal is reported at the clause, outside this statement, so it is not put on the
    /// per-statement ledger (the funnel would read COBOL2362 for a statement that rightly drew no error of its own); the
    /// compile-wide backstop stands: with no error recorded when the group is bound the compile is failed under COBOL2362
    /// (<see cref="EditionContext.NoteRestsOnRefusedClause"/>).</summary>
    public static BoundRejected OnRefusedClause(EditionContext edition)
    {
        edition.NoteRestsOnRefusedClause();
        return new BoundRejected((string?)null);
    }

    /// <summary>Report <paramref name="message"/> under <paramref name="rule"/> and return the refusal node. A
    /// warning-severity descriptor is a programming error: a refusal that does not fail the compile would reach
    /// code generation with no meaning to emit.</summary>
    public static BoundRejected Report(EditionContext edition, Editions.Diagnostics.DiagnosticDescriptor rule,
        string message)
    {
        if (rule.Severity != Editions.Diagnostics.DiagnosticSeverity.Error)
            throw new InvalidOperationException(
                $"BoundRejected needs an error-severity descriptor; {rule.Code} is {rule.Severity} (kb/Work PB909).");
        edition.Error(rule, message);
        return new BoundRejected(rule.Code);
    }
}

/// <summary>⛔ WHAT A REFUSED SORT OR MERGE KEEPS OF ITS PROCEDURE PHRASES: the sort-merge <paramref name="File"/>,
/// and for each of its INPUT and OUTPUT PROCEDURE phrases the pc range its names resolve to when they resolve
/// (<paramref name="Input"/>, <paramref name="Output"/>), else that the phrase was written and could not be resolved
/// (<paramref name="InputUnresolved"/>, <paramref name="OutputUnresolved"/>). A RELEASE or RETURN in a resolved range is judged as the
/// statement's own procedure would be (§1985:XI.4.2.3 SR2, §1985:XI.4.3.3 SR3); only a phrase that names no procedure leaves the
/// file's uses of that direction unjudgeable, since the range they would stand in is unknown.</summary>
public sealed record RefusedSortMerge(FileModel File, PcRange? Input, PcRange? Output, bool InputUnresolved, bool OutputUnresolved);

/// <summary>The STOP RUN / GOBACK termination status phrase (ISO §2023:14.9.42 / §2023:14.9.18.2 — COBOL-2002 on STOP,
/// COBOL-2023 on GOBACK): <c>WITH {ERROR | NORMAL} STATUS [value]</c>. <paramref name="Error"/> selects the OS
/// error-vs-normal termination indication (§2023:14.9.42.4 GR2/GR3 · §2023:14.9.18.4 GR7/GR8); <paramref name="Value"/> is
/// the status VALUE passed to the operating system (§2023:14.9.42.4 GR5 · §2023:14.9.18.4 GR10), null when no <c>STATUS</c>
/// operand is given. On .NET the single observable is the process exit code (<see cref="Runtime.RunUnit.ExitStatus"/>
/// → <c>Environment.ExitCode</c>): the value wins when present, else ERROR ⇒ 1 / NORMAL ⇒ 0 (the documented
/// implementor mapping — <c>docs/CONFORMANCE.md</c> §4.2.16).</summary>
/// <remarks>⛔ <paramref name="Value"/> IS A <see cref="BoundOperand"/>, NOT A <see cref="BoundExpr"/>. §2023:14.9.42.2 writes the operand as <c>{identifier-1 | literal-1}</c> — it is NOT an
/// arithmetic-expression position — and §2023:14.9.42.3 SR2 admits "an integer data item or a data item with usage
/// display or usage national", while SR3's conditional ("If literal-1 IS numeric, it shall be an integer")
/// presupposes the non-numeric form. A <c>BoundExpr</c> carrier could hold none of that: the numeric funnel
/// rejected <c>STOP RUN WITH ERROR STATUS "ABEND"</c> and <c>STATUS &lt;PIC X item&gt;</c> alike with
/// COBOL0844, quoting §2023:8.8.1.1 — a rule that does not govern this position — at a programmer who had broken
/// nothing. The operand carrier is the shape the general format actually has.
/// <para>⚠ The widening is EMIT-NEUTRAL for every program that compiled before: for an integer literal
/// <c>Visit(BoundNumericLiteral)</c> and <c>Visit(BoundNumLiteral)</c> both reduce to
/// <c>EmitText.UnscaledLit</c>, and <c>Visit(BoundFieldOperand)</c> and <c>Visit(BoundNumRef)</c> are both
/// <c>FieldNum(Place)</c> — the same text, by construction rather than by inspection.</para></remarks>
public sealed record TerminationStatus(bool Error, BoundOperand? Value);

/// <summary><c>STOP RUN [ WITH {NORMAL|ERROR} STATUS [value] ]</c> (ISO §2023:14.9.42): terminate the run unit,
/// passing <see cref="Status"/> to the operating system as the process exit code. The edition gate
/// (StopRunStatus2002) reads the PARSE tree in the post-bind <see cref="Validation.VersionConformancePass"/>,
/// not this node.</summary>
public sealed record BoundStop(TerminationStatus? Status = null) : BoundStatement, IBoundTransfersControl;

/// <summary>STOP literal (X3.23-1985 §14 Format 2, deleted 2002; edition-gated ≥2002 by the validator): "the
/// literal is communicated to the operator" and, on resume, "execution continues with the next executable
/// statement". The greenfield realization (implementor latitude on the operator interaction): write the
/// literal to the operator channel — stderr, never the program's output stream — and continue immediately.
/// Replaces the silent bind-as-STOP-RUN mis-bind (the DEVLOG-578 latent bug; P2.6).</summary>
public sealed record BoundStopLiteral(string Text) : BoundStatement;

/// <summary><c>DISPLAY</c> of a sequence of operands (each rendered as its display image). <paramref name="ToStdErr"/>
/// carries the UPON device routing (ISO §2023:14.9.11.3 SR2 / §2023:14.9.11.4 GR8): a mnemonic-name bound to the SYSERR
/// implementor device-name routes to the process standard-error stream; CONSOLE / SYSOUT and the no-UPON default use
/// the standard display device (standard output). Default false keeps the no-UPON emission byte-identical.</summary>
public sealed record BoundDisplay(IReadOnlyList<BoundOperand> Operands, bool NoAdvancing, bool ToStdErr = false) : BoundStatement;

/// <summary>The PHRASE whose own rules make a move — the <c>… FROM</c> of RELEASE / WRITE / REWRITE and the
/// <c>… INTO</c> of READ / RETURN — named so that every consumer of the resulting <see cref="BoundMove"/> (the
/// MOVE binder's syntax screens, <c>VersionConformancePass.GateMove</c>, and any rule written tomorrow) reports
/// the statement the programmer actually WROTE instead of a MOVE they never typed.
/// <para><paramref name="Cite"/> is the clause that imports the MOVE statement's rules into the phrase — ISO
/// §2023:14.9.32.4 GR4a for RELEASE, §2023:14.9.51.4 GR5a for WRITE, §2023:14.9.30.4 GR4b for READ INTO, and so on. It is
/// carried, not re-derived, because the diagnostic has to name the rule that made the phrase a MOVE.</para>
/// <para><see cref="Cite2002"/> and <see cref="Cite2014"/> are that clause in the 2002 and the 2014 text. One may be left
/// null only where the message record's automatic rewrite (<see cref="EditionInfo.CitingInForce"/>) gives the counterpart of
/// <paramref name="Cite"/>, which is always the 2023 clause.</para></summary>
public sealed record ImplicitMovePhrase(string Statement, string Cite)
{
    /// <summary>The COBOL-2002 clause; null where <see cref="Cite"/> serves (see the type's remarks).</summary>
    public string? Cite2002 { get; init; }

    /// <summary>The COBOL-2014 clause; null where <see cref="Cite"/> serves (see the type's remarks).</summary>
    public string? Cite2014 { get; init; }

    /// <summary>The clause that imports the MOVE rules, in the edition in force.</summary>
    public string CiteIn(EditionInfo edition) => edition.Cite(Cite, Cite, y2002: Cite2002, y2014: Cite2014);

    /// <summary>True when the owning statement's OWN rule asks the §2023:14.9.25.3 validity question for this move, in
    /// its own framing, so <c>MoveBinder.BindMoveOf</c> must not ask it again per receiver. Two statements:
    /// INITIALIZE — §2023:14.9.20.3 SR4 asks it once per REPLACING category (a hypothetical MOVE into "an item of the
    /// specified category"), and the §2023:14.9.20.4 GR6a/GR6c senders are valid by construction — and ACCEPT format 2,
    /// whose §2023:14.9.1.3 SR3 names the refused receiver classes itself. The move is still BOUND —
    /// frozen, classified and storage-marked — which is what building it in the emitter skipped.</summary>
    public bool ValidityAskedByStatement { get; init; }

    /// <summary>True when the owning statement identifies the RECEIVING operand before it evaluates the sending one,
    /// so the move's store keeps that order instead of the MOVE statement's sender-first order (§2023:14.9.25.4 GR1,
    /// <c>PlaceIdentification.SenderFirst</c>). INITIALIZE is the one such statement: its rules give
    /// no timing of their own, so §2023:14.6.4 GR7 applies — "the identifiers within a statement are evaluated in left to
    /// right order as the first operation of the execution of that statement" — and identifier-1, the receiver, is
    /// written before the REPLACING phrase's sending identifier.</summary>
    public bool ReceiverIdentifiedFirst { get; init; }

    /// <summary>INITIALIZE's implicit elementary MOVE — ISO §2023:14.9.20.4 GR4, "Otherwise, the implicit statement is:
    /// MOVE sending-operand TO receiving-operand."</summary>
    public static readonly ImplicitMovePhrase Initialize =
        new("INITIALIZE", "ISO §2023:14.9.20.4 GR4")
        {
            Cite2002 = "ISO §2002:14.8.19.3 GR4", Cite2014 = "ISO §2014:14.9.19.3 GR4",
            ValidityAskedByStatement = true, ReceiverIdentifiedFirst = true,
        };

    /// <summary>MOVE CORRESPONDING's per-pair move — ISO §2023:14.9.25.4 GR11, "The results are the same as if the user
    /// had referred to each pair of corresponding identifiers in separate MOVE statements." The pair was selected
    /// by §2023:14.7.6 GR2's own MOVE-validity filter, so the screens pass by construction and are asked anyway.</summary>
    public static readonly ImplicitMovePhrase MoveCorresponding =
        new("MOVE CORRESPONDING", "ISO §2023:14.9.25.4 GR11")
        { Cite2002 = "ISO §2002:14.8.24.3 GR6", Cite2014 = "ISO §2014:14.9.24.3 GR11" };

    /// <summary>GOBACK RETURNING's move into the procedure-division RETURNING item — an implementor extension to
    /// §2023:14.9.18 (the ISO general format has no RETURNING phrase); ISO §2023:14.9.18.4 GR2 makes that item's value "the
    /// result of the program activation", and the extension fills it by the MOVE rules.</summary>
    public static readonly ImplicitMovePhrase GobackReturning =
        new("GOBACK RETURNING", "ISO §2023:14.9.18.4 GR2 (implementor extension)")
        {
            Cite2002 = "ISO §2002:14.8.13.3 GR6, through §2002:14.8.17.3 GR1 (implementor extension)",
            Cite2014 = "ISO §2014:14.9.13.3 GR6, through §2014:14.9.17.3 GR1 (implementor extension)",
        };

    /// <summary>The DEFAULT clause's establishment of a default value at the VALIDATE statement's stage one: §2023:13.18.17.3 SR2,
    /// "Literal-1 or the data item referenced by identifier-1 shall be valid as a sending operand for a MOVE statement specifying the subject of
    /// the entry as the receiving operand". The validity is asked once per entry (<c>ValidateBinder.ScreenClauses</c>), so the move each VALIDATE
    /// binds takes <see cref="ValidityAskedByStatement"/>.</summary>
    public static readonly ImplicitMovePhrase ValidateDefault =
        new("a DEFAULT clause", "ISO §2023:13.18.17.3 SR2") { Cite2002 = "ISO §2002:13.16.16.2 SR2", Cite2014 = "ISO §2014:13.18.17.2 SR2" };

    /// <summary>The DESTINATION clause's implicit MOVE at the VALIDATE statement's stage two: §2023:13.18.18.3 SR1, "a
    /// syntactically correct MOVE statement results when that data item is the receiving operand and the subject of the entry … is the sending
    /// operand", and §2002:13.16.17.3 GR6, the move "according to the rules for the MOVE statement". Screened once per entry, as
    /// <see cref="ValidateDefault"/>.</summary>
    public static readonly ImplicitMovePhrase ValidateDestination =
        new("a DESTINATION clause", "ISO §2023:13.18.18.3 SR1") { Cite2002 = "ISO §2002:13.16.17.2 SR1", Cite2014 = "ISO §2014:13.18.18.2 SR1" };

    /// <summary>The VALIDATE statement's hold of an occurs-depending table's number of occurrences: §2023:14.9.50.4 GR7 c, the value of the data item
    /// the DEPENDING phrase references "is evaluated as soon as the clause is encountered during the format validation stage" and "establishes, for
    /// this and all subsequent stages of processing of the current VALIDATE statement, the number of occurrences". The receiver is a temporary of the
    /// DEPENDING item's own description, so the move copies the value exactly and asks no validity question.</summary>
    public static readonly ImplicitMovePhrase ValidateOccurrenceCount =
        new("the evaluation of an OCCURS clause's DEPENDING phrase", "§2023:14.9.50.4 GR7c")
        { Cite2002 = "§2002:14.8.46.3 GR7c", Cite2014 = "§2014:14.9.46.3 GR7c" };

    /// <summary>The VALIDATE-STATUS clause's implicit MOVE at the VALIDATE statement's stage five: §2023:13.18.62.3 SR1, "Literal-1 or the data item
    /// referenced by identifier-1 shall be valid as a sending operand for a MOVE statement specifying the subject of the entry as the receiving operand",
    /// and §2002:13.16.60.3 GR4, "an implicit MOVE statement in which literal-1 or the current content of the data item referenced by identifier-1 is the
    /// sending operand". Screened once per entry, as <see cref="ValidateDefault"/>.</summary>
    public static readonly ImplicitMovePhrase ValidateStatus =
        new("a VALIDATE-STATUS clause", "ISO §2023:13.18.62.3 SR1") { Cite2002 = "ISO §2002:13.16.60.2 SR1", Cite2014 = "ISO §2014:13.18.62.2 SR1" };

    /// <summary>ACCEPT format 2's transfer — ISO §2023:14.9.1.4 GR6, "The ACCEPT statement causes the information
    /// requested to be transferred to the data item specified by identifier-2 according to the rules for the MOVE
    /// statement", the sender being the GR7–GR12 conceptual unsigned integer item of usage display. The statement
    /// asks the validity question ITSELF (<c>AcceptDisplayBinder</c>, framed under §2023:14.9.1.3 SR3 as COBOL0818),
    /// because SR3 is ACCEPT's own rule over the same receiver classes Table 16 refuses.</summary>
    public static readonly ImplicitMovePhrase AcceptTemporal =
        new("ACCEPT FROM DATE/DAY/DAY-OF-WEEK/TIME", "ISO §2023:14.9.1.4 GR6") { ValidityAskedByStatement = true };
    /// <summary>UNSTRING's store of the examined characters into identifier-4 — ISO §2023:14.9.48.4 GR11c, "shall be
    /// moved into the current receiving area according to the rules for the MOVE statement". The
    /// validity question is the statement's own: §2023:14.9.48.3 SR4 names the admissible receivers (and SR10 the
    /// groups), and the sender is the conceptual elementary alphanumeric / national item GR11 c) defines, so the
    /// MOVE screens are not asked a second time.</summary>
    public static readonly ImplicitMovePhrase UnstringInto =
        new("UNSTRING INTO", "ISO §2023:14.9.48.4 GR11c") { ValidityAskedByStatement = true };

    /// <summary>UNSTRING's store of the delimiting characters into identifier-5 — ISO §2023:14.9.48.4 GR11d, the same
    /// sentence for the DELIMITER IN phrase; §2023:14.9.48.3 SR2 is the statement's own validity screen for it.</summary>
    public static readonly ImplicitMovePhrase UnstringDelimiterIn =
        new("UNSTRING DELIMITER IN", "ISO §2023:14.9.48.4 GR11d") { ValidityAskedByStatement = true };

    /// <summary>The element moves of a §2023:14.9.25.4 GR9 variable-length group MOVE — ISO §2023:14.6.9.2, "Correspondingly
    /// numbered elements are moved according to the rules of the MOVE statement specified in 14.9.25, MOVE
    /// statement". The element pair is screened like any other MOVE: §2023:14.6.9.2 names the MOVE
    /// statement's rules, and no statement rule asks the pair's validity on its behalf.</summary>
    public static readonly ImplicitMovePhrase TableElement =
        new("a corresponding table element of a variable-length group", "ISO §2023:14.6.9.2")
        { Cite2014 = "ISO §2014:8.5.1.6.3.5.1" };

    /// <summary>How ONE receiver of this move names itself in a diagnostic. The name is nullable because a
    /// receiver may be FILLER or an unnamed record area.</summary>
    public string Where(EditionInfo edition, string? receiver) =>
        $"the implicit MOVE of {Statement} to {receiver ?? "the receiving item"} ({CiteIn(edition)})";

    /// <summary>The where-string for a move that may or may not be implicit — the explicit MOVE statement's own
    /// shape when <paramref name="phrase"/> is null. ONE spelling for both, so a screen written for the explicit
    /// statement reports correctly from an implicit phrase without an arm of its own.</summary>
    public static string WhereOf(EditionInfo edition, ImplicitMovePhrase? phrase, string? receiver) =>
        phrase?.Where(edition, receiver) ?? $"MOVE TO {receiver}";

    /// <summary>The trailing clause a MOVE diagnostic ADDS when its message already names the receiver its own
    /// way — empty for the explicit MOVE statement. The second of this type's two renderings, and both live
    /// here so a screen cannot invent a third spelling of "the programmer did not write MOVE".</summary>
    public static string Via(EditionInfo edition, ImplicitMovePhrase? phrase) =>
        phrase is null ? "" : $" — the implicit MOVE of {phrase.Statement} ({phrase.CiteIn(edition)})";

}

/// <summary>
/// ⛔ <b>THE RULES OF ONE <c>… INTO</c> PHRASE</b> — READ (ISO §2023:14.9.30) and RETURN (§2023:14.9.34), one row each.
/// It is the INTO twin of <c>FromPhraseRules</c>, and it exists for the same reason: each verb states the
/// phrase's syntax rules FOR ITSELF, in wording that DIFFERS, so a scalar column would reject legal source on
/// one arm or wave an illegal program through on the other.
///
/// <para><b>What the two verbs say, verbatim.</b> §2023:14.9.30.3 SR1 admits the phrase <i>"a) If no record
/// description entry or only one record description is subordinate to the file description entry, or b) If the
/// data item referenced by identifier-1 and all record-names associated with file-name-1 describe an
/// alphanumeric group item or an elementary item of category alphanumeric or category national."</i>
/// §2023:14.9.34.3 SR2 is the same rule for RETURN with arm a) reading <i>"If only one record description is
/// subordinate to the sort-merge file description entry"</i>. §2023:14.9.30.3 SR2 adds, for a strongly-typed
/// identifier-1, <i>"there shall be at most one record area subordinate to the FD for file-name-1. This record
/// area, if specified, shall be a strongly-typed group item of the same type as identifier-1"</i>; §2023:14.9.34.3
/// SR3 is its twin with <i>"exactly one record area subordinate to the SD"</i> and no <i>"if specified"</i>.</para>
///
/// <para><b>The ONE difference, and why it is one field rather than two.</b> Both of READ's rules admit a
/// RECORD-LESS description entry and both of RETURN's require a record; that is not two coincidences but one
/// fact about the description entry each verb reads — §2023:13.4.5.3 SR3 permits an FD with no record description
/// entries (which is why <c>MaterializeImpliedRecord</c> exists, FILES design D18), while
/// §2023:13.4.6.3 SR2 requires at least one under an SD and the binder already rejects an SD without one. So
/// <see cref="AdmitsRecordLessEntry"/> is a property of the ENTRY KIND, carried once and read by both rules.</para>
///
/// <para><b>What is NOT on this row.</b> The second sentence of SR2 / SR3 — <i>"shall be a strongly-typed group
/// item of the same type as identifier-1"</i> — is the same predicate over the same pair that §2023:14.9.25.3 SR2
/// applies to this phrase's implicit-move SENDER, which IS the record area. It is checked once, by
/// <c>MoveTable16.Validity</c> (COBOL1533), which leaves out the implied record of an FD with no record description entry
/// (READ's "if specified"), and writing it here too would be one rule in two
/// places.</para>
/// </summary>
/// <param name="Statement">The phrase as the programmer wrote it, for every diagnostic.</param>
/// <param name="MoveRule">The general rule that makes the phrase a MOVE — §2023:14.9.30.4 GR4b / §2023:14.9.34.4
/// GR5 b), which are the same sentence twice; at COBOL-85 READ's GR8 b of its I-O module and RETURN's §1985:XI.4.3.4 GR6 b.</param>
/// <param name="AdmitsRecordLessEntry">True when the verb's description entry may legally have no record
/// description entry at all — an FD (§2023:13.4.5.3 SR3) but not an SD (§2023:13.4.6.3 SR2).</param>
/// <param name="Admissibility">The verb's own admissibility rule — §2023:14.9.30.3 SR1 / §2023:14.9.34.3 SR2; at COBOL-85 a
/// general rule, READ's GR7 of its I-O module and RETURN's §1985:XI.4.3.4 GR5.</param>
/// <param name="AdmissibilityArmA">That rule's arm a), quoted as the edition words it, because the two verbs word it differently
/// and a diagnostic that paraphrases it sends the reader to the wrong sentence.</param>
/// <param name="AdmissibilityArmB">Its arm b), what identifier-1 and every record-name shall describe, quoted as the edition
/// words it.</param>
/// <param name="StrongReceiverCite">The verb's strongly-typed-receiver rule — §2023:14.9.30.3 SR2 / §2023:14.9.34.3 SR3.</param>
/// <param name="StrongReceiverCount">That rule's record-area count requirement, quoted.</param>
/// <param name="EntryFace">How the description entry names itself in a message — "FD" / "SD".</param>
/// <param name="AreaVerb">The verb's place in <c>RecordAreaRule</c>: identifier-1 shall not be the file's record area
/// at the editions before COBOL-2014.</param>
public sealed record IntoPhraseRules(
    string Statement,
    EditionCite MoveRule,
    bool AdmitsRecordLessEntry,
    EditionCite Admissibility,
    EditionCite AdmissibilityArmA,
    EditionCite AdmissibilityArmB,
    string StrongReceiverCite,
    string StrongReceiverCount,
    string EntryFace,
    RecordAreaVerb AreaVerb)
{
    /// <summary>The <see cref="ImplicitMovePhrase"/> every move of THIS verb's INTO phrase carries at
    /// <paramref name="dialectLevel"/> for a file of <paramref name="organization"/>: the verb's phrase, citing the MOVE rule as the
    /// edition numbers it, as <c>FromPhraseRules.PhraseAt</c> does.</summary>
    public ImplicitMovePhrase PhraseAt(int dialectLevel, FileOrganization organization) =>
        new(Statement, MoveRule.At(dialectLevel, organization));

    /// <summary>Arm b) of the admissibility rule from COBOL-2002 (§2023:14.9.30.3 SR1 b, §2023:14.9.34.3 SR2b.</summary>
    private const string ArmB2023 =
        "\"describe an alphanumeric group item or an elementary item of category alphanumeric or category national\"";

    /// <summary>Arm b) in COBOL-85 (§1985:VII.4.4.4 GR7 b and its twins, §1985:XI.4.3.4 GR5b.</summary>
    private const string ArmB1985 = "\"describe a group item or an elementary alphanumeric item\"";

    /// <summary>The record-area COUNT this verb's admissibility arm a) and strong-receiver rule admit: 1, or
    /// 0 and 1 where the description entry may be record-less. Read by both rules, never re-derived.</summary>
    public bool AdmitsRecordCount(int count) => count == 1 || (count == 0 && AdmitsRecordLessEntry);

    /// <summary><c>READ … INTO</c> — both organizations. ISO §2023:14.9.30.4 GR4b: "The current record is moved
    /// from the record area to the area specified by identifier-1 according to the rules for the MOVE statement
    /// without the CORRESPONDING phrase."</summary>
    public static readonly IntoPhraseRules Read = new(
        "READ INTO",
        new("ISO §2023:14.9.30.4 GR4 b)", "§1985:VII.4.4.4 GR8b", "§1985:VIII.4.5.4 GR8b", "§1985:IX.4.5.4 GR8b",
            Iso2002: "ISO §2002:14.8.29.3 GR4b", Iso2014: "ISO §2014:14.9.29.3 GR4b"),
        AdmitsRecordLessEntry: true,
        new("ISO §2023:14.9.30.3 SR1", "§1985:VII.4.4.4 GR7", "§1985:VIII.4.5.4 GR7", "§1985:IX.4.5.4 GR7"),
        new("\"If no record description entry or only one record description is subordinate to the file description "
            + "entry\"", "\"If only one record description is subordinate to the file description entry\""),
        new(ArmB2023, ArmB1985),
        "ISO §2023:14.9.30.3 SR2",
        "\"there shall be at most one record area subordinate to the FD for file-name-1\"",
        "FD", RecordAreaVerb.Read);

    /// <summary><c>RETURN … INTO</c>. ISO §2023:14.9.34.4 GR5b — the identical sentence, which is why the two
    /// phrases share one binder and one sender builder rather than one each.</summary>
    public static readonly IntoPhraseRules Return = new(
        "RETURN INTO",
        new("ISO §2023:14.9.34.4 GR5 b)", "§1985:XI.4.3.4 GR6b",
            Iso2002: "ISO §2002:14.8.32.3 GR5b", Iso2014: "ISO §2014:14.9.32.3 GR5b"),
        AdmitsRecordLessEntry: false,
        new("ISO §2023:14.9.34.3 SR2", "§1985:XI.4.3.4 GR5"),
        new("\"If only one record description is subordinate to the sort-merge file description entry\""),
        new(ArmB2023, ArmB1985),
        "ISO §2023:14.9.34.3 SR3",
        "\"there shall be exactly one record area subordinate to the SD for file-name-1\"",
        "SD", RecordAreaVerb.Return);
}

/// <summary><c>MOVE source TO targets</c> (single sending operand) — the explicit MOVE statement, AND the
/// implicit move of every <c>… FROM</c> / <c>… INTO</c> phrase, which <see cref="ImplicitOf"/> identifies.
/// <para>⛔ EVERY BoundMove IS BUILT BY <c>MoveBinder</c>, AT BIND TIME. An implicit one is never
/// synthesized in the EMITTER, which is downstream of every bind-time MOVE screen AND of the storage facts codegen
/// itself consumes — there <c>RELEASE R FROM WS-NUM</c> would escape the §2023:14.9.25.3 Table-16 refusal its explicit twin
/// draws, and <c>RELEASE N FROM QUOTE</c> would abort the RUN because <c>DataBindState.ImageForcedItems</c> had never seen the
/// receiver. The I-O and sort emitters never write
/// <c>new BoundMove</c>.</para></summary>
public sealed record BoundMove(BoundOperand Source, IReadOnlyList<Place> Targets) : BoundStatement, IBoundImplicitOperands
{
    /// <summary>The element moves of a group move are the statement's meaning (§2023:14.6.9.2), their element places and the DEPENDING items their
    /// counts read are not operands the program wrote (X3.23-1985 USE FOR DEBUGGING general rules 5 and 9: a group reference does not
    /// reference its subordinates).</summary>
    public IEnumerable<object> ImplicitOperands => ElementMoves.Count == 0 ? [] : [ElementMoves];

    /// <summary>Per-target stores — the §2023:14.9.25.4 GR2/GR3 SENDING operand for that receiver and the dispatch
    /// kind it classifies to — computed ONCE at construction by the single authority
    /// (<see cref="MoveClassifier"/>, P7 Step 7) — a computed record
    /// property, so EVERY construction (the explicit MOVE statement and every implicit phrase move alike)
    /// carries them; the emitter renders by store and re-derives nothing.
    /// <para>⛔ <see cref="Source"/> stays the WRITTEN sending operand and is what every SYNTAX screen reads
    /// (§2023:14.9.25.3 SR5/SR6/SR7 in <c>MoveBinder</c> and <c>VersionConformancePass.GateMove</c>): GR2/GR3
    /// substitute a VALUE, not a written figurative constant, and gating on the substitution would reject
    /// <c>MOVE "" TO PIC 9(3)</c>, which the standard permits.</para></summary>
    public IReadOnlyList<MoveStore> Stores { get; } = MoveClassifier.Classify(Source, Targets);

    /// <summary>The phrase this move is the implicit move OF, or null for the explicit MOVE statement. It rides
    /// the node so a later consumer — a diagnostic, an edition gate — can name the statement without asking its
    /// parent, which a generic bound-tree walk cannot see.</summary>
    public ImplicitMovePhrase? ImplicitOf { get; init; }

    /// <summary>The element moves a §2023:14.9.25.4 GR9 group move owes after its character-position transfer — ISO
    /// §2023:14.6.9.2's last sentence, "Correspondingly numbered elements are moved according to the rules of the MOVE
    /// statement" — one per corresponding table pair whose ELEMENTARY elements are not identically
    /// described, in the receivers' order. Empty for every other move.
    /// <para>⛔ ON THE MOVE, NOT ON A WRAPPING STATEMENT: GR9 is reached by the explicit MOVE AND by every implicit
    /// move <c>MoveBinder.BindMoveOf</c> binds (READ / RETURN … INTO, WRITE / REWRITE / RELEASE … FROM, GOBACK …
    /// RETURNING), so a wrapper only the MOVE verb returned would leave those arms moving element images.</para></summary>
    public IReadOnlyList<TableElementMove> ElementMoves { get; init; } = [];

    /// <summary>This move over the SAME sender with its receivers replaced by <paramref name="targets"/>, which
    /// must be the receivers' own places with their run-time address fragments IDENTIFIED
    /// (<c>OperandIdentification</c>) — the same items, so every screen <c>MoveBinder.BindMoveOf</c> asked of this
    /// move still holds, and <see cref="Stores"/> is recomputed over the new places by construction (a
    /// <c>with</c> expression would copy the stale <see cref="Stores"/>). A verb whose binder identifies its operands once
    /// at the head of the statement (§2023:14.6.4 7; UNSTRING's INTO / DELIMITER IN stores) rebuilds its bound moves
    /// through this. A move that owes §2023:14.6.9.2 element moves cannot be retargeted — their places carry their own
    /// subscripts — and that is refused loudly rather than answered with the unfrozen ones.</summary>
    public BoundMove Retargeted(IReadOnlyList<Place> targets) =>
        ElementMoves.Count == 0
            ? new BoundMove(Source, targets) { ImplicitOf = ImplicitOf }
            : throw new InvalidOperationException("a MOVE that owes element moves (ISO §2023:14.6.9.2) cannot be retargeted to frozen places");
}

/// <summary>ONE corresponding table pair's element moves (ISO §2023:14.6.9.2): for <see cref="Var"/> =
/// 1‥min(<see cref="SendingCount"/>, <see cref="ReceivingCount"/>), the bound elementary <see cref="Move"/> of
/// sending element <c>Var</c> to receiving element <c>Var</c>, after the group transfer has recreated or
/// overwritten the receiving table (§2023:14.6.9.2 rules 1 and 2: superfluous sending elements are not moved; the
/// receiving elements past the sender's capacity stay space filled, as does a dynamic receiver's tail up to its
/// minimum capacity). Both counts are §2023:14.6.9.1's current capacities — a fixed table's occurrence count, an
/// occurs-depending table's DEPENDING value, a dynamic-capacity table's current capacity — read after the group
/// transfer, so the receiver's is the recreated one.
/// <para><see cref="Move"/> is null exactly when <see cref="Unsupported"/> names a shape whose element places this
/// implementation cannot build (a table reached through a storage form the bind-time cursor does not walk); the
/// backend renders that loud rather than leave the element images unconverted.</para></summary>
/// <param name="Target">The index of the receiving operand in <see cref="BoundMove.Targets"/>.</param>
/// <param name="Var">The element loop counter, by its identity (<see cref="MethodLocal"/>): the backend
/// names it.</param>
public sealed record TableElementMove(
    int Target, MethodLocal Var, AllCount? SendingCount, AllCount? ReceivingCount, BoundMove? Move, string? Unsupported);

// The arithmetic verbs, each a small explicit node: the source operands are bound numeric expressions, the
// receivers are resolved Places paired with a rounding mode (the ROUNDED phrase, ISO §2023:14.7.4). The in-place forms
// (TO/FROM/BY/INTO) read+write each target; the GIVING forms only write. The backend renders the value at the
// target's scale and stores via CobolNum, rounding per the receiver's mode.

/// <summary>An arithmetic resultant identifier: the receiving <see cref="Place"/> and the rounding mode its ROUNDED
/// phrase selects (ISO §2023:14.7.4 — no phrase → <see cref="CobolRounding.Truncation"/>; bare <c>ROUNDED</c> →
/// <see cref="CobolRounding.NearestAwayFromZero"/>; <c>ROUNDED MODE IS x</c> → the named mode). <paramref name="Rounded"/> says
/// whether the ROUNDED phrase is WRITTEN, which the mode alone cannot say: <c>ROUNDED MODE IS TRUNCATION</c> (and a bare ROUNDED
/// under <c>DEFAULT ROUNDED MODE IS TRUNCATION</c>) has the mode of no phrase, and under ARITHMETIC IS STANDARD only a resultant
/// "for which the ROUNDED phrase has not been specified" takes the 31-digit rounding first (§2014:8.8.1.3.1.3.1 situation 3).</summary>
public sealed record Receiver(Place Place, CobolRounding Rounding, bool Rounded);

/// <summary>An ON SIZE ERROR phrase on an arithmetic statement (ISO §2023:14.7.5): the imperative run when a size error
/// occurs (<paramref name="OnError"/>) and/or the imperative run when none does (<paramref name="NotOnError"/>);
/// either may be absent. A null <c>SizeError</c> on an arithmetic node means the statement has no phrase (the checked
/// path is not emitted — its behavior is unchanged).</summary>
public sealed record SizeErrorPhrase(IReadOnlyList<BoundStatement>? OnError, IReadOnlyList<BoundStatement>? NotOnError);

/// <summary>An ARITHMETIC statement (ISO §2023:14.7.5's ADD / COMPUTE / DIVIDE / MULTIPLY / SUBTRACT, incl. CORRESPONDING)
/// — the statements that OWN their size error condition: <c>SizeErrorScope.EmitArith</c> wraps their evaluation
/// and stores in the §2023:14.7.5 shape (the SIZE ERROR phrase, the EC-SIZE handling, the fatal default), so the generic
/// EC-SIZE statement guard skips them (otherwise a size error dispatched by the statement would be
/// dispatched again by the guard). A structural marker, not a name list: a new arithmetic statement declares it beside
/// its <see cref="SizeErrorPhrase"/> member and is excluded by construction. <c>EcSizeGuardDriftTests</c> holds
/// marker and phrase in step in both directions.</summary>
public interface IArithmeticStatement
{
    /// <summary>The statement's SIZE ERROR phrase, ON, NOT or both; null when it has none.</summary>
    SizeErrorPhrase? SizeError { get; }
}

/// <summary><c>ADD addends TO targets</c> — each target ← target + Σ addends.</summary>
public sealed record BoundAddTo(IReadOnlyList<BoundExpr> Addends, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>ADD addends GIVING targets</c> — each target ← Σ addends.</summary>
public sealed record BoundAddGiving(IReadOnlyList<BoundExpr> Addends, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>SUBTRACT minuends FROM targets</c> — each target ← target − Σ minuends.</summary>
public sealed record BoundSubtractFrom(IReadOnlyList<BoundExpr> Minuends, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>SUBTRACT minuends FROM from GIVING targets</c> — each target ← from − Σ minuends.</summary>
public sealed record BoundSubtractGiving(IReadOnlyList<BoundExpr> Minuends, BoundExpr From, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>MULTIPLY a BY targets</c> — each target ← target × a.</summary>
public sealed record BoundMultiplyBy(BoundExpr A, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>MULTIPLY a BY b GIVING targets</c> — each target ← a × b.</summary>
public sealed record BoundMultiplyGiving(BoundExpr A, BoundExpr B, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>DIVIDE divisor INTO targets</c> — each target ← target ÷ divisor.</summary>
public sealed record BoundDivideInto(BoundExpr Divisor, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;
/// <summary><c>DIVIDE divisor INTO dividend GIVING targets</c> / <c>DIVIDE dividend BY divisor GIVING targets</c>
/// — each target ← dividend ÷ divisor. The operands are evaluated in the order written (§2023:14.6.4), which <paramref name="DivisorFirst"/>, the INTO form's, states.</summary>
public sealed record BoundDivideGiving(BoundExpr Dividend, BoundExpr Divisor, bool DivisorFirst, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;

/// <summary><c>DIVIDE … GIVING quotient REMAINDER remainder</c> (ISO §2023:14.9.12 Formats 4–5): one quotient receiver;
/// the remainder = dividend − (intermediate quotient × divisor), where the intermediate quotient is TRUNCATED at
/// the quotient receiver's scale even when the stored quotient is ROUNDED (GR7). <paramref name="DivisorFirst"/> is <see cref="BoundDivideGiving"/>'s.</summary>
public sealed record BoundDivideRemainder(
    BoundExpr Dividend, BoundExpr Divisor, bool DivisorFirst, Receiver Quotient, Place Remainder, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;

/// <summary><c>COMPUTE targets = rhs</c>.</summary>
public sealed record BoundCompute(BoundExpr Rhs, IReadOnlyList<Receiver> Targets, SizeErrorPhrase? SizeError) : BoundStatement, IArithmeticStatement;

/// <summary>The statement pre-operation that evaluates a subscript or reference-modifier bound written as an
/// arithmetic EXPRESSION (or a floating-point item) and stores the ORDINAL POSITION it denotes in
/// <paramref name="Temp"/>, an integer compiler temporary the reference reads back. The
/// integrality rule — §2023:8.4.2.3.4 GR1b for a subscript (<paramref name="RefMod"/> false), §2023:8.4.3.3.4 GR5)c) for a
/// leftmost-position or length — is asked of <paramref name="Value"/> on the carrier it evaluates on, BEFORE the
/// store, so no fixed fraction width can turn a non-integer into an integer.</summary>
public sealed record BoundPositionValue(BoundExpr Value, Place Temp, bool RefMod) : BoundStatement;

/// <summary><c>COMPUTE boolean-targets = boolean-expression</c> (ISO §2023:14.9.8 Format 2). Each receiver is an
/// elementary boolean item; the stored value has the length of the expression, "the number of boolean positions in the
/// largest boolean item referenced in the expression" (§2023:14.9.8.4 GR3), which is that of §2023:8.8.2 GR9 and GR10: a literal
/// counts. It is left-aligned / right-zero-filled / right-truncated (§2023:14.6.8.6). No ROUNDED, no SIZE ERROR (F2). The length
/// is NOT a member: an operand's length can be a run-time quantity (a reference-modified slice, a boolean function's temporary item).</summary>
public sealed record BoundComputeBoolean(BoundBoolExpr Rhs, IReadOnlyList<Place> Targets) : BoundStatement;

/// <summary><c>IF cond THEN then-stmts [ELSE else-stmts]</c>.</summary>
public sealed record BoundIf(
    BoundCondition Condition,
    IReadOnlyList<BoundStatement> Then,
    IReadOnlyList<BoundStatement> Else) : BoundStatement;

/// <summary>How a PERFORM repeats its body.</summary>
[BoundNode]
public closed record BoundPerformControl;
/// <summary>Run the body once.</summary>
public sealed record PerformOnce : BoundPerformControl;
/// <summary>Run the body <paramref name="Count"/> times.</summary>
public sealed record PerformTimes(BoundOperand Count) : BoundPerformControl;
/// <summary>Run the body until <paramref name="Until"/> (TEST BEFORE → while; <paramref name="TestAfter"/> → do/while).</summary>
public sealed record PerformUntil(BoundCondition Until, bool TestAfter) : BoundPerformControl;
/// <summary>PERFORM … UNTIL EXIT (ISO §2023:14.9.28.4 GR11, COBOL-2023): an unconditional infinite loop (a condition
/// that never becomes true → <c>while(true)</c>). Escape is the programmer's responsibility — an inline loop by
/// EXIT PERFORM, an out-of-line loop by GOBACK/STOP RUN (NOTE 4).</summary>
public sealed record PerformForever : BoundPerformControl;

/// <summary>The COBOL KIND of a varying-phrase FROM/BY operand — the brace group §2023:14.9.28.2's varying-phrase
/// prints: <c>{identifier-3 | index-name-2 | literal-1}</c> for FROM, <c>{identifier-4 | literal-2}</c> for BY
/// (rendered from the printed page 683 / PDF 713).
/// <para>⛔ IT EXISTS SO NO LATER PASS RE-DERIVES THE KIND FROM A BOUND-NODE C# TYPE. The
/// §2023:14.9.28.4 GR3 EC-RANGE-PERFORM-VARYING guard must not ask <c>From is BoundNumRef</c> — one identifier SHAPE
/// where the rule says "an identifier" — or a FUNCTION-IDENTIFIER FROM operand would take the unchecked path and a
/// FATAL exception condition would never be set to exist. The kind is decided ONCE where the operand is bound, and
/// every consumer (the §2023:14.9.28.3 SR4/SR5/SR6 screens and the GR3 guard) asks the same question.</para></summary>
public enum VaryingOperandKind
{
    /// <summary>literal-1 / literal-2 (§2023:14.9.28.3 SR3 — numeric; a leading sign is part of the literal,
    /// §2023:8.3.3.3.2 SR2; the figurative ZERO is one, §2023:8.3.3.6.3 SR1).</summary>
    Literal,
    /// <summary>index-name-2 / index-name-4 — legal in the FROM slot only; §2023:14.9.28.4 GR12 takes its OCCURRENCE
    /// NUMBER as the initialization value, and §2023:14.9.28.4 GR3 is expressly NOT about it.</summary>
    IndexName,
    /// <summary>identifier-3 / identifier-4 — EVERY §2023:8.4.3.1.2 identifier format: a (qualified, subscripted,
    /// reference-modified) data reference, a function-identifier, and a user-function result.</summary>
    Identifier,
    /// <summary>A shape the brace group does not print (a compound arithmetic expression, a signed identifier) —
    /// COBOL2119, or already diagnosed upstream.</summary>
    Invalid,
}

/// <summary>One VARYING/AFTER level of a PERFORM Format 4 (ISO §2023:14.9.28): the induction variable (an index-name or
/// data item — SET-style target), its FROM initialization, BY augment (1 when the phrase is omitted, GR12), and
/// UNTIL condition. FROM/BY stay EXPRESSIONS — they are re-evaluated at every setting/augmenting operation and the
/// conditions at every test (GR12 item identification; changes inside the body have immediate effect).
/// <para><paramref name="FromKind"/> is the FROM operand's §2023:14.9.28.2 brace-group kind, decided by the binder so
/// the emitter's §2023:14.9.28.4 GR3 guard asks the rule's question instead of a node's C# type.</para></summary>
public sealed record VaryingLevel(BoundSetTarget Var, BoundExpr From, BoundExpr By, BoundCondition Until,
    VaryingOperandKind FromKind);

/// <summary><c>PERFORM … VARYING v FROM f BY b UNTIL c [AFTER …]…</c> (ISO §2023:14.9.28, the VARYING phrase of
/// Formats 1 and 2 — §2023:14.9.28.4 GR13): nested
/// induction loops, leftmost level outermost.
/// <para><paramref name="AugmentOuterFirst"/> is the EDITION's order of the two operations of a TEST BEFORE AFTER step
/// when the inner condition is true: <c>true</c> at 1985, whose §1985:VI.6.21.4 GR10d 1 augments the
/// outer variable and THEN sets the inner one to its from-value; <c>false</c> from 2002, whose §2023:14.9.28.4 GR13
/// e) 2 a–c resets the inner variable FIRST. Decided by the binder so the emitter asks the rule's question, not the edition.</para></summary>
public sealed record PerformVarying(IReadOnlyList<VaryingLevel> Levels, bool TestAfter,
    bool AugmentOuterFirst, bool CheckIndexRange = false) : BoundPerformControl;

/// <summary>An inline <c>PERFORM … END-PERFORM</c> (a real loop over a bound body).</summary>
public sealed record BoundInlinePerform(BoundPerformControl Control, IReadOnlyList<BoundStatement> Body) : BoundStatement;

/// <summary>An out-of-line <c>PERFORM p [THRU q] [control]</c> — the resolved procedure <paramref name="Range"/>
/// (ISO §2023:14.9.28.4 GR4's specified set of statements), run per the <paramref name="Control"/> phrase via the G4
/// dispatcher (a recursive bounded <c>Dispatch(Range.Start, Range.End)</c>). The control phrase is carried in
/// EVERY case, the EMPTY range included: an empty specified set (a zero-paragraph section, §2023:14.4.2) still runs
/// GR13 a)'s initialization, GR9's count and GR10's tests — it just has no body and no transfer of control
/// (GR5), so the emitter emits the scaffold and never calls the dispatcher.</summary>
// SourceLine (on the transfer nodes below): the source line of the transferring statement — the X3.23-1985
// DEBUG-LINE value when the transfer reaches a debug subject (VCR Table 7 row 7.17; the causing statement, DB101A —
// PERF-ITERATION-TEST pins the PERFORM line :611-617, GO-TO-TEST the GO TO line :482-489, on every iteration). 0
// when the debug facility is inactive (never read then).
/// <para><paramref name="EntersDeclarative"/> — this PERFORM is written in the NONDECLARATIVE portion and its
/// range is a declarative procedure (§2023:14.9.49.3 SR4 admits exactly this reference). It is then the landing of
/// §2023:14.9.33.4 GR2b: "If the declarative was not executed because of an exception condition but was executed
/// instead by a PERFORM statement in the nondeclarative portion of the source element that referenced the
/// declarative procedure, the implicit CONTINUE statement immediately follows the last statement of the terminating
/// procedure referenced in that PERFORM statement" — the other arm of the ONE resume signal, whose exception arm
/// lands in <c>__RunUse</c>.</para>
public sealed record BoundOutOfLinePerform(PcRange Range, BoundPerformControl Control, int SourceLine = 0,
    bool EntersDeclarative = false) : BoundStatement;

/// <summary><c>GO TO p</c> — set the program counter to <paramref name="TargetPc"/> (ISO §2023:14.9.17 Format 1;
/// §2023:14.9.17.4 GR1 "control is transferred to procedure-name-1"). (§2023:14.9.20 — carried here and on the DEPENDING
/// node — is the INITIALIZE statement.)</summary>
public sealed record BoundGoTo(int TargetPc, int SourceLine = 0) : BoundStatement, IBoundTransfersControl;

/// <summary><c>GO TO p1 p2 … DEPENDING ON sel</c> — transfer to <c>Targets[sel-1]</c>; out-of-range falls through
/// to the next statement (ISO §2023:14.9.17 Format 2; §2023:14.9.17.4 GR2).</summary>
public sealed record BoundGoToDepending(BoundOperand Selector, IReadOnlyList<int> Targets, int SourceLine = 0) : BoundStatement;

/// <summary><c>EXIT PARAGRAPH</c> — transfer to the end of the current paragraph (fall through to the next).</summary>
public sealed record BoundExitParagraph(int SourceLine = 0) : BoundStatement, IBoundTransfersControl;

/// <summary><c>EXIT SECTION</c> (ISO §2023:14.9.14 Format 4, GR7) — transfer control to the "unnamed empty paragraph immediately
/// following the last paragraph of the current section, preceding any return mechanisms for that section": the paragraph at
/// <paramref name="EndParagraphPc"/> (<c>SectionInfo.EndParagraphPc</c>). Its completion is what a PERFORM of the section, or a SORT, MERGE
/// or USE procedure that ends with the section, returns from; the return of a PERFORM of the last NAMED paragraph comes before it.</summary>
public sealed record BoundExitSection(int EndParagraphPc, int SourceLine = 0) : BoundStatement, IBoundTransfersControl;

/// <summary><c>EXIT PERFORM [CYCLE]</c> — break (or continue, when CYCLE) the nearest inline PERFORM loop.</summary>
public sealed record BoundExitPerform(bool Cycle) : BoundStatement, IBoundTransfersControl;

/// <summary>A no-op statement: bare <c>EXIT</c>, <c>CONTINUE</c>, or <c>EXIT PROGRAM</c> in the main program.</summary>
public sealed record BoundNop : BoundStatement;

/// <summary>CONTINUE AFTER arithmetic-expression-1 SECONDS (ISO §2023:14.9.9, COBOL-2023): a timed pause.
/// <paramref name="Seconds"/> is the interval; a value below zero is forced to 0 (GR1a) and, when
/// <paramref name="CheckLessThanZero"/> (EC-CONTINUE-LESS-THAN-ZERO checking was enabled at this statement),
/// sets the nonfatal EC-CONTINUE-LESS-THAN-ZERO (GR1b) before continuing; otherwise execution suspends for the
/// interval (GR1). Fractional seconds truncate (implicit COMPUTE without ROUNDED).</summary>
public sealed record BoundContinueAfter(BoundExpr Seconds, bool CheckLessThanZero) : BoundStatement;

/// <summary>A fixed pre/main/post statement group emitted in order — the carrier for bind-time desugars
/// that wrap ONE source statement in synthesized neighbors (first client: object-property references,
/// ISO §2023:8.4.3.9.4 GR1–GR3 — the pre-GET / statement / post-SET triple over a compiler temp; deep-dive
/// D-P2). NOT a control-flow construct: no pc identity of its own, both backends render the children
/// consecutively; a child that transfers control (GO TO/EXIT) behaves exactly as if written in line.
/// <para><paramref name="RepeatsPhraseOperands"/> marks a sequence whose steps are COPIES of the pre-ops a conditional phrase's own
/// per-evaluation window runs again when the phrase is evaluated (a dynamic SEARCH's scan-bound prelude): the program
/// wrote their operands in that phrase, so they are the phrase's references and never the statement's (X3.23-1985 USE FOR DEBUGGING
/// general rules 5 and 6: "If identifier-1 is specified in a phrase that is not executed or evaluated, the associated debugging section
/// is not executed").</para>
/// <para><paramref name="OwnScope"/> marks a sequence whose steps the element runs at another point too: the operand of a multi-operand statement that every
/// implicit statement evaluates for itself (<c>StatementBinder.ImplicitStatement</c>). The steps are one bound instance, so a local one of them
/// declares (<see cref="BoundIdentify"/>, a function activation's own identification) is declared at each point; the sequence is the scope of its declarations.</para></summary>
public sealed record BoundSequence(IReadOnlyList<BoundStatement> Steps, bool RepeatsPhraseOperands = false, bool OwnScope = false) : BoundStatement, IBoundStatementLayer
{
    /// <inheritdoc/>
    public IEnumerable<BoundStatement> Layered() => Steps;

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with { Steps = [.. Steps.Select(map)] };
}

/// <summary>⛔ ONE WRITTEN STATEMENT THAT *IS* N SEPARATE STATEMENTS — the multi-operand rule the standard states
/// SEVEN times, once per verb, in identical words: CLOSE (ISO §2023:14.9.6.4 GR10), FREE (§2023:14.9.15.4 GR2), INITIALIZE
/// (§2023:14.9.20.4 GR3), INITIATE (§2023:14.9.21.4 GR5), OPEN (§2023:14.9.27.4 GR20), TERMINATE (§2023:14.9.46.4 GR4) and VALIDATE
/// (§2023:14.9.50.4 GR3) each read "the result of executing this … statement is the same as if a separate … statement
/// had been written for each … in the same order as specified", and each then adds the sentence THIS NODE EXISTS
/// FOR: "If an implicit … statement results in the execution of a declarative procedure that executes a RESUME
/// statement with the NEXT STATEMENT phrase, processing resumes at the next implicit … statement, if any."
/// <para>That second sentence is what §2023:14.9.33.4 GR2a leaves room for — "the implicit CONTINUE statement
/// immediately follows the end of the statement that was executing when control was transferred to the exception
/// processing procedure UNLESS GENERAL RULES ASSOCIATED WITH THE APPLICABLE STATEMENT SPECIFY OTHERWISE" — so a
/// multi-operand verb's resumption point is a PER-OPERAND boundary, never the end of the written statement. The
/// compiler's resume protocol addresses STATEMENT SITES (a declarative's <c>-2</c> action falls out of the
/// statement's own EC guard, EcEmitter's dispatch-result protocol), so the boundary exists exactly when each
/// operand owns a site — and this node is that and nothing else. <c>EcNameSetBinder.EcWrap</c> DISTRIBUTES the
/// <see cref="BoundEcChecked"/> wrapper over <paramref name="Members"/>, which is what makes each member a site
/// the <c>-2</c> action lands AFTER rather than past the whole verb (a declarative that resumes
/// NEXT STATEMENT out of the FIRST identifier-1 of <c>INITIALIZE A B</c> must still run B).</para>
/// <para>⛔ A ONE-OPERAND STATEMENT NEVER BUILDS ONE — <see cref="Of"/> returns the lone member. Every one of the
/// seven rules is conditioned on "more than one", and the zero-scaffolding invariant (design SSOT §18.16) holds:
/// with EC checking OFF no wrapper is built at all, so the series emits its members consecutively and the text is
/// byte-identical to the former flat run (with no wrapper there is no <c>-2</c> to land).</para>
/// <para>NOT a <see cref="BoundSequence"/>, and the difference is the whole point: a sequence is ONE statement
/// made of steps — a desugar's hoisted pre-ops belong to the statement they decorate, and a RESUME out of one
/// abandons the whole thing — while a series is N statements. <see cref="Rewrap"/> is how a desugar wrap keeps
/// the series outermost.</para></summary>
public sealed record BoundImplicitSeries(IReadOnlyList<BoundStatement> Members) : BoundStatement, IBoundStatementLayer
{
    /// <inheritdoc/>
    public IEnumerable<BoundStatement> Layered() => Members;

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with { Members = [.. Members.Select(map)] };

    /// <summary>The ONE constructor a multi-operand verb binder calls: the series when the standard's "more than
    /// one" premise holds, the bare member otherwise (and an empty series for the operand-less recovery shapes a
    /// screen may leave behind, which emits nothing).</summary>
    public static BoundStatement Of(IReadOnlyList<BoundStatement> members) =>
        members.Count == 1 ? members[0] : new BoundImplicitSeries(members);

    /// <summary>Apply a bind-time desugar wrap (the UDF activation hoist, the OO property pre-op triple) of an operand no implicit statement owns
    /// (one that owns its operands is bound through <c>StatementBinder.ImplicitStatement</c>) to a statement that may be a series, keeping the SERIES OUTERMOST so <c>EcWrap</c> still sees it. The wrap lands
    /// on the FIRST implicit statement, which is where the hoisted operands are evaluated and therefore which
    /// implicit statement they belong to; wrapping the series itself would put the boundary back inside a single
    /// site and silently skip the later operands for exactly the statements that carry a function-identifier or
    /// a property reference. Returns <paramref name="node"/> untouched when the wrap was a no-op.</summary>
    public static BoundStatement Rewrap(BoundStatement node, Func<BoundStatement, BoundStatement> wrap)
    {
        if (node is not BoundImplicitSeries ser || ser.Members.Count == 0) return wrap(node);
        var first = wrap(ser.Members[0]);
        return ReferenceEquals(first, ser.Members[0]) ? ser : new BoundImplicitSeries([first, .. ser.Members.Skip(1)]);
    }
}

/// <summary>COMMIT / ROLLBACK (ISO §2023:14.9.7 / §2023:14.9.36). The statement acts on every active APPLY
/// COMMIT clause of the run unit (§2023:14.9.7.1), so its effect is the runtime's; the node carries its IDENTITY, so
/// §2023:14.9.7.3/§2023:14.9.36.3 SR2's SORT/MERGE procedure ban is enforceable in the cross-pass, and <paramref name="Files"/>:
/// the files of THIS element's clause, every one under commit control (<see cref="ApplyCommitModel.Files"/>).
/// A COMMIT or ROLLBACK the medium refuses raises EC-I-O-PERMANENT-ERROR for the refused file (docs/CONFORMANCE.md §5,
/// A.4.3 (a)), so these are the statement's I-O files: <c>StatementRaiseDeclarations.IoFilesOf</c> gives each its (EC-I-O, file) pairs,
/// and checking enabled for one of them reaches the statement's exception processing (with no entry there the mask would always be 0).
/// <para><paramref name="ForeignFiles"/>: the files of ANOTHER element's clause that this element can name — the
/// GLOBAL file-names of its containers (§2023:13.18.27.4 GR1, <c>FileNames.VisibleFiles</c>) under commit control there. Their refusal
/// is told by the describing element, but a TURN directive of THIS element that names one enables checking "only for
/// exception conditions associated with that file-name" (§2023:7.3.25.4 GR6, GR8), so each is an I-O file of the statement
/// for <c>StatementRaiseDeclarations.IoFilesOf</c> too.</para></summary>
public sealed record BoundCommitRollback(bool IsCommit, IReadOnlyList<FileModel> Files, IReadOnlyList<FileModel> ForeignFiles)
    : BoundStatement;

/// <summary><c>NEXT SENTENCE</c> (ISO §2023:14.9.19.4 GR4 in an IF's THEN phrase and GR6 in its ELSE phrase — ONE
/// node for both, since the two rules state the same transfer and nothing downstream may diverge on the arm; also
/// §2023:14.9.37 as a SEARCH AT END/WHEN phrase — archaic per Annex F.1, legal at every edition): transfer to the
/// implicit CONTINUE following the current sentence's separator period.</summary>
public sealed record BoundNextSentence(int SourceLine = 0) : BoundStatement, IBoundTransfersControl;

/// <summary><c>SET {{ condition-name-1 } … TO { TRUE | FALSE }} …</c> (ISO §2023:14.9.39 Format 4) — each names a
/// level-88 whose selected VALUE literal is stored into its (already-resolved) parent place.
/// <para><paramref name="ToTrue"/> selects WHICH literal §2023:14.9.39.4 places there, and nothing else: GR6 takes
/// "<i>the literal in the VALUE clause</i>" (the FIRST, when the clause writes several) and GR7 "<i>the literal
/// in the FALSE phrase of the VALUE clause</i>" (§2023:13.18.63.4 GR20's literal-4), both "<i>according to the rules
/// for the VALUE clause</i>" with the same group-length and zero-length provisos. One node, one store path,
/// which is also why the FALSE arm exists at all.</para>
/// <para>⛔ <c>ToTrue</c> IS PER STORE, NOT PER STATEMENT. §2023:14.9.39.2 Format 4 prints an OUTER
/// repetition around the whole <c>{ condition-name-1 } … TO { TRUE | FALSE }</c> unit, so one statement may
/// carry several groups and they need not agree; §2023:14.9.39.4 GR8 — "<i>If multiple condition-names are
/// specified, the results are the same as if a separate SET statement had been written for each
/// condition-name-1</i>" — is what lets the groups flatten into ONE ordered list here instead of a node per
/// group.</para></summary>
public sealed record BoundSetConditions(
    IReadOnlyList<(Place Parent, Condition88 Condition, bool ToTrue)> Sets) : BoundStatement, IBoundImplicitOperands
{
    /// <summary>The conditional variables: the statement names a condition-name, and its store into the variable is the statement's meaning, not an
    /// explicit reference to it (§1985:IV.4.4.1: an explicit reference is "the name of the referenced item … written in a Procedure Division statement";
    /// X3.23-1985 USE FOR DEBUGGING general rules 5 and 6).</summary>
    IEnumerable<object> IBoundImplicitOperands.ImplicitOperands => Sets.Select(set => set.Parent);
}

/// <summary>ONE receiving operand of SET Format 7, as §2023:14.9.39.2's printed brace writes it —
/// <c>{ ADDRESS OF data-name-1 | identifier-5 }</c> — carrying its OWN kind.
/// <para>Exactly one member is non-null. <paramref name="Pointer"/> is identifier-5, the data-pointer item
/// §2023:14.9.39.3 SR17 screens and §2023:14.9.39.4 GR12 stores the address INTO; <paramref name="Based"/> is
/// data-name-1, the based item SR18 screens and GR13 assigns the address TO (its implicit data-address
/// pointer, §2023:8.6.5). The two spellings are independent per operand and may be mixed in one statement, because
/// the printed `…` sits OUTSIDE the brace — so the KIND belongs to the operand and never to the
/// statement.</para></summary>
public sealed record BoundPointerReceiver(Place? Pointer, DataItem? Based)
{
    /// <summary>The based item data-name-1 as the statement wrote it, set exactly when <see cref="Based"/> is: the operand the statement
    /// explicitly references (X3.23-1985 USE FOR DEBUGGING general rule 5). Read only by the debug reference walk.</summary>
    public Place? BasedWritten { get; init; }
}

/// <summary>SET data-pointer assignment (ISO §2023:14.9.39 Format 7): the address identified by identifier-6 is
/// stored in / assigned to EACH receiving operand IN THE ORDER SPECIFIED (§2023:14.9.39.4 GR12 and GR13 — one loop
/// over <paramref name="Receivers"/>, which is why the receivers are one list and not two node shapes).
/// <para><paramref name="ToNull"/> ⇔ the sender is the predefined address NULL (SR19; renders
/// <c>ManagedPointer.Null</c>); <paramref name="Address"/> ⇔ the sender is a §2023:8.4.3.11 data-address-identifier
/// <c>ADDRESS OF identifier</c>; otherwise <paramref name="Source"/> is the data-pointer sender. The sender is
/// ONE operand outside the printed repetition and is therefore evaluated ONCE.</para>
/// <para>⛔ ONE NODE FOR ONE PRINTED FORMAT. A separate <c>BoundSetAddressOfBased</c> for the
/// data-name-1 half with arity one could not express a Format-7 statement that mixes the two spellings.</para></summary>
public sealed record BoundSetPointer(
    IReadOnlyList<BoundPointerReceiver> Receivers, Place? Source, bool ToNull,
    BoundAddressOf? Address = null) : BoundStatement;

/// <summary><c>ADDRESS OF identifier</c> as a pointer VALUE (ISO §2023:8.4.3.11.4 GR1; Phase-4b increment 2): for a
/// BASED item the value IS its implicit data-address pointer (§2023:8.6.5 :8791); for a cell-backed record the
/// emitter renders <c>ManagedPointer.At(cell, classOffset)</c> over the item's forced/EXTERNAL storage cell.
/// <paramref name="OccursDisplacement"/> carries a SUBSCRIPTED operand's occurrence displacement — the typed
/// <c>(idx − 1) × width</c> terms (<see cref="OffsetTerm"/>) added to the item's class offset, in bytes and for a bit item in bits,
/// as its class offset then is (<see cref="DataItem.ClassBitOffset"/>; §2023:8.5.1.6.3)
/// (the occurrences lie end-to-end in the ONE cell image, §2023:8.4.3.11.4 GR1 — the address OF THE OCCURRENCE); null for an
/// unsubscripted operand.
/// <paramref name="RefMod"/> carries a REFERENCE-MODIFIED operand's leftmost position (null when none
/// is written): the address is then the one of the unique data item reference modification creates, which §2023:8.4.3.3.4
/// GR5 makes a subset of identifier-1 starting at that position.</summary>
public sealed record BoundAddressOf(DataItem Item, IReadOnlyList<OffsetTerm>? OccursDisplacement = null, AddressRefMod? RefMod = null)
{
    /// <summary>identifier-1 as the operand wrote it, with its subscripts: the data item the statement explicitly references (X3.23-1985 USE
    /// FOR DEBUGGING general rule 5). The emitter forms the address from <see cref="Item"/> and the displacement; this place is read
    /// only by the debug reference walk. Null for a shape the place builder does not model.</summary>
    public Place? Written { get; init; }
}

/// <summary>The reference modifier of an <c>ADDRESS OF identifier-1(leftmost:length)</c> operand — everything the emitter
/// needs to turn the written leftmost position into a byte displacement and to range-check it exactly as a read of
/// the same reference does (§2023:8.4.3.3.4 GR5 b/c; EC-BOUND-REF-MOD). <paramref name="Spec"/> is the screened modifier;
/// <paramref name="Positions"/> the positions identifier-1 has (<see cref="RefModPlace.PositionCount"/>), or null
/// when its size is a run-time fact (an ANY LENGTH item) and only the lower bound is checked;
/// <paramref name="CurrentExtent"/> the occurs-depending group place whose CURRENT extent is the size when identifier-1
/// holds an OCCURS DEPENDING ON table (§2023:13.18.38.4 GR8) — it replaces <paramref name="Positions"/>, the
/// maximum, which a read of the same reference never measures against;
/// <paramref name="UnitBits"/> the storage width of one position (<see cref="RefModPlace.PositionBits"/>: 8 for a
/// character, 16 for a national character, 1 for a bit item, whose SR4 b) alignment proof guarantees that the
/// slice itself starts on a byte boundary).</summary>
public sealed record AddressRefMod(RefModSpec Spec, int? Positions, int UnitBits,
    OdoGroupPlace? CurrentExtent = null);

/// <summary>A bound §2023:8.4.3.13 PROGRAM-ADDRESS-IDENTIFIER (<c>ADDRESS OF PROGRAM …</c>) as a pointer VALUE: the
/// program named by a compile-time <paramref name="NameLiteral"/> (literal-1, or program-prototype-name-1's
/// EXTERNALIZED name — §2023:8.4.3.13.4 GR2) or by the run-time content of <paramref name="NamePlace"/>
/// (identifier-1, GR1a). <paramref name="Prototype"/> is set exactly for the program-prototype-name-1 arm, which
/// GR3 makes a program-pointer RESTRICTED to that prototype. Produced by the ONE operand binder
/// (<c>AddressIdentifierBinder.BindProgramAddress</c>) for both surfaces that take it — the SET Format-9 sender and the
/// CALL argument.</summary>
public sealed record BoundProgramAddress(string? NameLiteral, Place? NamePlace, string? Prototype);

/// <summary>A bound §2023:8.4.3.12 FUNCTION-ADDRESS-IDENTIFIER (<c>ADDRESS OF FUNCTION …</c>) as a pointer VALUE, the function twin of
/// <see cref="BoundProgramAddress"/>: the function named by a compile-time <paramref name="NameLiteral"/> (function-prototype-name-1's
/// EXTERNALIZED name, §2023:8.4.3.12.4 GR2, or a folded identifier-1) or by the run-time content of <paramref name="NamePlace"/>
/// (identifier-1, GR1a). <paramref name="Prototype"/> (the name as written) is set exactly for the function-prototype-name-1 arm, which
/// GR3 makes a function-pointer RESTRICTED to that prototype (<see cref="Restriction"/>). Produced by the ONE operand binder (<c>AddressIdentifierBinder.BindFunctionAddress</c>).</summary>
/// <param name="RenamedPrototypes">For the GR1 a form, the function-prototype-names in scope whose externalized name is another word, each
/// followed by that name: the content of identifier-1 is a function-prototype-name, and the function is located by the externalized
/// name the REPOSITORY gives it. Empty for a compile-time name, which is that name already.</param>
public sealed record BoundFunctionAddress(string? NameLiteral, Place? NamePlace, string? Prototype, IReadOnlyList<string> RenamedPrototypes)
{
    /// <summary>The prototype <see cref="Prototype"/> names; null for the identifier-1 arm and when its signature is not known.</summary>
    internal RestrictedPrototype? Restriction { get; init; }
}

/// <summary>A bound ADDRESS-IDENTIFIER used as an ordinary OPERAND — ISO §2023:8.4.3.1.2 identifier FORMAT 9, exactly
/// one of its three arms set: <paramref name="Data"/> (§2023:8.4.3.11, category data-pointer — §2023:8.4.3.11.4 GR1),
/// <paramref name="Program"/> (§2023:8.4.3.13, category program-pointer — §2023:8.4.3.13.4 GR1) or <paramref name="Function"/>
/// (§2023:8.4.3.12, category function-pointer — §2023:8.4.3.12.4 GR1). Each arm "creates a unique
/// data item of class pointer", which is why it is a <see cref="BoundOperand"/> of its own rather than a
/// <see cref="BoundFieldOperand"/>: the item has no storage of the program's, so there is no <see cref="Place"/>
/// to read or write, and §2023:8.4.3.11.3 SR5 / §2023:8.4.3.13.3 SR4 / §2023:8.4.3.12.3 SR3 forbid it as a receiving operand.
/// <para>Produced by the ONE binder of the rule (<c>AddressIdentifierBinder.BindAddressIdentifier</c>) for every surface that
/// takes the identifier as an operand — the relation condition (§2023:8.8.4.2.2 Format 3), the INVOKE argument
/// (§2023:14.9.23.3 SR9/SR19) and the CALL argument (§2023:14.9.4.3 SR3).</para></summary>
public sealed record BoundAddressOperand(BoundAddressOf? Data, BoundProgramAddress? Program, BoundFunctionAddress? Function = null) : BoundOperand
{
    /// <summary>The §2023:8.5.2.1 Table 2 category of the unique data item the identifier creates.</summary>
    public PicCategory Category => Data is not null ? PicCategory.Pointer
        : Program is not null ? PicCategory.ProgramPointer : PicCategory.FunctionPointer;

    /// <summary>The identifier as the source writes it, for a message about it; empty for an operand the compiler made.</summary>
    public string Written { get; init; } = "";

    /// <summary>The usage that describes an item of <see cref="Category"/>.</summary>
    public Usage Usage => Data is not null ? Usage.Pointer : Program is not null ? Usage.ProgramPointer : Usage.FunctionPointer;
}

/// <summary><c>SET program-pointer… TO {NULL | program-pointer}</c> (ISO §2023:14.9.39 Format 9; SR21 — both sides
/// category program-pointer; P10 Step 7): a straight carrier copy, the data-pointer Format-7 twin.</summary>
public sealed record BoundSetProgramPointer(IReadOnlyList<Place> Targets, Place? Source, bool ToNull) : BoundStatement;

/// <summary><c>SET program-pointer… TO ENTRY {literal | identifier}</c> (ISO §2023:14.9.39 Format 9 with the
/// §2023:8.4.3.13 program-address-identifier sender): resolve the named OUTERMOST program through the run-unit
/// ProgramTable at statement time. Exactly one of <paramref name="NameLiteral"/> (the decoded literal) /
/// <paramref name="NamePlace"/> (a runtime name read, GR1a) is set. Not locatable → GR4: the targets take
/// NULL and EC-PROGRAM-NOT-FOUND is set to exist (the emitter's checking-gated block).</summary>
public sealed record BoundSetEntry(IReadOnlyList<Place> Targets, string? NameLiteral, Place? NamePlace) : BoundStatement;

/// <summary><c>SET function-pointer… TO {NULL | function-pointer}</c> (ISO §2023:14.9.39.2 Format 8; §2023:14.9.39.3 SR20
/// — both sides category function-pointer and the associated function-prototypes of the same signature, checked
/// at BIND; §2023:14.9.39.4 GR14 — "The address identified by identifier-13 is stored in each data item referenced by
/// identifier-12 in the order specified"): the Format-9 twin with GR14's run-time screen, as <see cref="BoundSetFunctionAddress"/>
/// has it: SR20 compares the prototypes of the two definitions, and the sender's CONTENT is storage that a program can write
/// through a based item, a redefinition or a group, so it can be neither NULL nor the address of a function.</summary>
public sealed record BoundSetFunctionPointer(IReadOnlyList<Place> Targets, Place? Source, bool ToNull) : BoundStatement
{
    /// <summary>Whether this is the compiler's own copy of a value it reads twice (<c>SendingValueTemp</c>), not a SET statement: no
    /// general rule of SET speaks of it, and a comparison of the pointer raises nothing.</summary>
    public bool IsInternalCopy { get; init; }

    /// <summary>Whether §2023:14.9.39.4 GR14 screens the sender's address: a SET whose sender is a function-pointer.</summary>
    public bool IsScreened => !ToNull && !IsInternalCopy;
}

/// <summary><c>SET message-tag TO {NULL | message-tag}</c> (ISO §2023:14.9.39.2 Format 17; SR35 — "Data-name-4 and
/// data-name-5 shall be message-tag data items"): a straight carrier copy, the Format-9 twin over the
/// <c>MessageTag</c> struct. <paramref name="Target"/> is data-name-4, the receiver in BOTH rules (the owner-approved
/// reading of GR40's "moved to data-name-5" and GR41's "the content of data-name-5", docs/CONFORMANCE.md D-SET17);
/// <paramref name="Source"/> is data-name-5, null with <paramref name="ToNull"/> (the null content).</summary>
public sealed record BoundSetMessageTag(Place Target, Place? Source, bool ToNull) : BoundStatement;

/// <summary><c>SET function-pointer… TO ADDRESS OF FUNCTION {function-prototype-name-1 | identifier-1}</c>
/// (ISO §2023:14.9.39.2 Format 8 with the §2023:8.4.3.12 function-address-identifier sender): resolve the named function
/// through the run-unit ProgramTable at statement time (§2023:8.4.3.12.4 GR2 — the externalized function-name).
/// <paramref name="Address"/> names the function. Not locatable → GR4: the targets take NULL
/// and EC-FUNCTION-NOT-FOUND is set to exist. A located function whose signature does not match
/// <paramref name="ExpectedFormals"/> → §2023:14.9.39.4 GR14: EC-FUNCTION-PTR-INVALID, "no data items are changed,
/// and the execution of the SET statement is terminated".</summary>
/// <param name="ExpectedFormals">The receiving items' declared function-prototype's formal count — the run-time
/// signature the located function is screened against. Every receiver carries the SAME one: SR20 requires it.</param>
public sealed record BoundSetFunctionAddress(IReadOnlyList<Place> Targets, BoundFunctionAddress Address, int ExpectedFormals) : BoundStatement;

/// <summary><c>SET pointer… {UP|DOWN} BY integer</c> (ISO §2023:14.9.39 Format 10; 2002+): the address moves by
/// bytes (GR20 — character positions in this model); NULL → EC-DATA-PTR-NULL at runtime (GR18).</summary>
public sealed record BoundSetPointerUpDown(IReadOnlyList<Place> Targets, BoundExpr Amount, bool Down) : BoundStatement;

/// <summary><c>ALLOCATE</c> (ISO §2023:14.9.3): form 1 — <paramref name="Chars"/> characters (GR1 rounds a
/// fractional request UP; GR2 ≤0 ⇒ NULL, no EC) RETURNING <paramref name="Returning"/> (SR2 — required with
/// CHARACTERS); form 2 — storage sized for the BASED <paramref name="Based"/> (GR3), its implicit pointer set
/// (GR4a) and <paramref name="Returning"/> also set when present (GR4b). <paramref name="Initialized"/>: GR6
/// binary-zero fill (form 1) / the GR7 INITIALIZE lowering (form 2).</summary>
public sealed record BoundAllocate(
    DataItem? Based, BoundExpr? Chars, bool Initialized, Place? Returning) : BoundStatement
{
    /// <summary>The based item data-name-1 as the statement wrote it: the operand it explicitly references (X3.23-1985 USE FOR DEBUGGING general
    /// rule 5). The emitter allocates from <see cref="Based"/>; this place is read only by the debug reference walk.</summary>
    public Place? Written { get; init; }
}

/// <summary><c>FREE pointer…</c> (ISO §2023:14.9.15): per-operand left to right (GR2); each operand runs the GR1
/// three-way (release-and-null / NULL no-op / EC-STORAGE-NOT-ALLOC nonfatal, reported through the
/// TurnState-gated status block).</summary>
public sealed record BoundFree(IReadOnlyList<Place> Operands) : BoundStatement;

// ── SET index assignment / arithmetic (ISO §2023:14.9.39 Formats 1–2; DESIGN §3.5/§12.3) ──────────────────

/// <summary>A SET receiving operand, dispatched by kind (the design's §12.3 rule).</summary>
[BoundNode]
public closed record BoundSetTarget;
/// <summary>An INDEXED BY index-name receiver — its C# <c>long</c> occurrence-number field.</summary>
/// <param name="IndexField">The C# <c>long</c> cell holding the occurrence number.</param>
/// <param name="Highest">The highest permissible occurrence number of the table the index-name is declared for — the OCCURS
/// count, or the maximum of an OCCURS DEPENDING ON (§2002:8.4.1.2.3 GR2) — null for an inert reference whose
/// resolution already failed. The 2002 SET rules test an occurrence number against it
/// (<see cref="WiseOwl.Cobol.Runtime.DialectBehavior.SetIndexOutsideTableStored"/>).</param>
public sealed record SetIndexTarget(string IndexField, int? Highest = null) : BoundSetTarget;
/// <summary>A data-item receiver: an index data item (USAGE INDEX — receives the value unchanged, §2023:14.9.39.4 GR2b)
/// or an integer data item (receives the occurrence number via its own PICTURE store, GR2c).</summary>
public sealed record SetPlaceTarget(Place Place) : BoundSetTarget;

/// <summary><c>SET receivers… TO value</c> (ISO §2023:14.9.39 Format 1): the sender (an occurrence number — in the
/// §2023:3.5 model an index IS its 1-based occurrence number) is determined ONCE (GR2), then stored per receiver kind.</summary>
/// <param name="Targets">The receiving operands, in the order written.</param>
/// <param name="Value">The sending operand.</param>
/// <param name="ValueIsArithmeticExpression">Whether the sender is arithmetic-expression-1 (§2002:14.8.35.3 GR2a.1), as opposed to
/// index-name-2 or identifier-2 whose content §2002:14.8.35.3 GR2a.2/GR2a.3 places in the index unchanged: only the first is
/// "a subscript" tested against the table (<see cref="WiseOwl.Cobol.Runtime.DialectBehavior.SetIndexOutsideTableStored"/>).</param>
public sealed record BoundSetTo(IReadOnlyList<BoundSetTarget> Targets, BoundExpr Value, bool ValueIsArithmeticExpression) : BoundStatement;

/// <summary><c>SET index-name… {UP|DOWN} BY amount</c> (ISO §2023:14.9.39 Format 2): the amount is determined ONCE
/// (GR3), then each index is incremented/decremented by it (GR4).</summary>
public sealed record BoundSetUpDown(IReadOnlyList<BoundSetTarget> Targets, BoundExpr Amount, bool Down) : BoundStatement;

/// <summary>How SET Format 14 changes a dynamic table's current capacity (ISO §2023:13.18.38 Format 4 / §2023:14.9.39.4 GR29;
/// data-model D9).</summary>
public enum SetCapacityKind { To, UpBy, DownBy }

/// <summary>THE ONE spelling of a Format-14 capacity phrase (§2023:14.9.39.2 Format 14), shared by the binder's
/// receiver diagnostics and by the emitter's GR29 exception detail — the two had a private copy each.</summary>
public static class SetCapacityKinds
{
    /// <inheritdoc cref="SetCapacityKinds"/>
    public static string Text(SetCapacityKind kind) =>
        kind switch { SetCapacityKind.To => "TO", SetCapacityKind.UpBy => "UP BY", _ => "DOWN BY" };
}

/// <summary><c>SET dynamic-capacity-register {TO | UP BY | DOWN BY} amount</c> (ISO §2023:14.9.39 SET Format 14; the
/// COBOL-2014 OCCURS DYNAMIC feature, data-model D9). The register is a VIEW over its owning table, so the emitter
/// calls the table's <c>SetCapacity</c>/<c>CapacityUpBy</c>/<c>CapacityDownBy</c> (via <paramref name="Table"/>, the
/// whole-table access path) — raising or lowering the current capacity, seeding new occurrences (§2023:8.5.1.9.5), clamped
/// to the minimum, and raising EC-FLOW-SEARCH if a SEARCH of that same table is active (GR31).</summary>
public sealed record BoundSetCapacity(AccessPath Table, BoundExpr Amount, SetCapacityKind Kind) : BoundStatement;

/// <summary>SET [SIZE OF] data-name TO n (ISO §2023:14.9.39 Format 16, COBOL-2023): set the current length of the
/// dynamic-length elementary item at <paramref name="Target"/> to <paramref name="Amount"/> characters. Growing
/// space-fills the added positions (GR39); shrinking drops the trailing ones; a value above <paramref name="Limit"/>
/// (the LIMIT character count, −1 = unbounded) clamps, a negative value yields 0 (GR37/GR38). The clamp/negative
/// legs also raise the nonfatal EC-STORAGE-NOT-AVAIL — through the runtime's ambient
/// (EC-STORAGE-NOT-AVAIL → StorageNotAvailChecking) pair, which the statement's own EC wrapper arms, so the raise
/// runs the §2023:14.6.13.1.4 #3 declarative selection like every other ambient-gated condition. (The node carries no bind-time
/// <c>CheckStorage</c> bool: a second enablement mechanism would keep the raise outside the selection.) A
/// self-identifying node — the VersionConformancePass bound-tree arm gates it (SetDynLengthSize2023) for both the
/// explicit SIZE OF form and the bare re-routed form.</summary>
public sealed record BoundSetSize(Place Target, BoundExpr Amount, int MaxSize) : BoundStatement;

/// <summary>One receiving operand of a Format-15 SET, with the content computed FOR IT (ISO §2023:14.9.39.4 GR32–GR36
/// each say "the content of identifier-14 is set …", and every value they name is a property of that receiver's own
/// data description — so a statement with several receivers stores a DIFFERENT value into each).</summary>
/// <param name="Target">One occurrence of identifier-14.</param>
/// <param name="Store">The implicit elementary MOVE that deposits GR32/GR36's extreme of <paramref name="Target"/>'s
/// own description (already carrying its sign, GR32 c / GR36 c) into it — the ONE store path, so conversion,
/// truncation and an unsigned receiver's sign drop are the ordinary store rules and not a second copy of them.
/// ⛔ BUILT AT BIND TIME like every other <see cref="BoundMove"/>: a move constructed in the
/// emitter is downstream of the storage facts codegen itself consumes. Null exactly when <paramref name="IeeeBits"/>
/// is set.</param>
/// <param name="IeeeBits">The canonical encoding GR33/GR34/GR35 name, in the receiver's own ISO/IEC 60559:2020 basic interchange
/// format (binary32 or binary64, by the receiver's description): an infinity, a quiet NaN or a signaling NaN, with the SIGN phrase's
/// sign applied ("otherwise the sign is positive"). None of the three can be spelled by any COBOL numeric literal, so this arm writes
/// the receiver's carrier directly instead of routing through a numeric store; §2023:14.9.39.3 SR32 has already confined that carrier to a
/// standard floating-point usage. ⛔ The bound node states the FACT the standard requires, and the binder computes it from the
/// receiver's description (<c>IeeeSpecials.Bits</c>, DOC-A.1-176), so a code generator reads the bits and never the binding rule.
/// How to spell them is the code generator's question (<c>CobolFloat.FromBinary32Bits</c> / <c>FromBinary64Bits</c>). Null exactly when <paramref name="Store"/> is set.</param>
public sealed record SetContentStore(Place Target, BoundMove? Store, ulong? IeeeBits = null);

/// <summary><c>SET CONTENT OF identifier-14 … TO { FARTHEST-FROM-ZERO | NEAREST-TO-ZERO } [IN-ARITHMETIC-RANGE]
/// [SIGN …]</c> / <c>… TO { FLOAT-INFINITY | FLOAT-NOT-A-NUMBER | FLOAT-NOT-A-NUMBER-SIGNALING } [SIGN …]</c>
/// (ISO §2023:14.9.39.2 Format 15, numeric-content; COBOL-2014). Every value is a compile-time property
/// of the receiver's data description and the arithmetic mode, so the whole statement resolves at BIND time to one
/// store per receiver; a self-identifying node whose edition gate fires on RECOGNITION in the ParseArm
/// (set-numeric-content-2014), not here.</summary>
public sealed record BoundSetContent(IReadOnlyList<SetContentStore> Stores) : BoundStatement;

// ── SEARCH (ISO §2023:14.9.37 — Format 1 serial, Format 2 SEARCH ALL) ───────────────────────────────────────────────

/// <summary>One WHEN arm of a SEARCH: its condition and imperative statements (evaluated in source order; the
/// first true arm runs and ends the search — ISO §2023:14.9.37.4 GR1a, "the search operation is terminated
/// immediately").</summary>
public sealed record BoundSearchWhen(BoundCondition Condition, IReadOnlyList<BoundStatement> Statements);

/// <summary><c>SEARCH table [VARYING …] [AT END …] WHEN…</c> (ISO §2023:14.9.37): a scan of the table over
/// <paramref name="IndexField"/> — the table's first index, or the VARYING same-table index that GR3 c) 1. makes
/// the search index. Each probe tries the WHEN conditions in order; none true → the scan advances.
/// <para><paramref name="IsAll"/> marks <c>SEARCH ALL</c> (Format 2), and the two formats are LOWERED SEPARATELY
/// because GR4 and GR9 disagree about the index: Format 1 advances and then judges the new value, so an
/// unsuccessful serial search ends one past the table and carries <paramref name="AlsoVaried"/> (a different
/// table's index or a data item, GR3 b)/c)) with it; Format 2 ignores the initial setting and, per GR9, is "At no
/// time … set to a value that exceeds the value that corresponds to the last element of the table", so its index
/// never leaves the table. Format 2 has no VARYING phrase, so
/// <paramref name="AlsoVaried"/> is null there.</para>
/// <para><paramref name="IndexBelowTableIsUnsuccessful"/> is Format 1's start test (<c>DialectBehavior.SearchIndexBelowTableUnsuccessful</c>, VCR row 7.56): from
/// COBOL-2002 an index at or below zero is unsuccessful at once (§2023:14.9.37.4 GR4); at COBOL-85 only an index above the table is
/// (§1985:VI.6.22.4 GR2a), and an index below it starts the scan; at COBOL-85 the advance test then judges the
/// incremented index against both bounds (§1985:VI.6.22.4 GR2b).</para>
/// <para><paramref name="VaryingIndex"/> is the index-name the VARYING phrase wrote when it names an index of the SAME table (GR3 c) 1.), which is
/// then <paramref name="IndexField"/> itself and is stepped by the scan: the reference the program wrote, held only so the cross-reference finds
/// the store (<see cref="BoundStores.StorePositionsOf"/>); the emitter reads <paramref name="IndexField"/>.</para>
/// <para><paramref name="Table"/> is identifier-1 as the statement wrote it: the WHOLE table under the enclosing occurrence the
/// statement names (<c>PlaceBuilder.WholeTable</c>), the operand SEARCH explicitly references (X3.23-1985 USE FOR DEBUGGING general
/// rule 5). The scan reads <paramref name="IndexField"/>, never it.</para>
/// <para><paramref name="WhenSubscripts"/> are the enclosing-occurrence subscripts <paramref name="Table"/> and <paramref name="DynTable"/>
/// BORROW from the WHEN phrases when identifier-1 wrote none (§2023:14.9.37.4 GR1: "The subscript that is used to determine the occurrence
/// of each superordinate table to search is specified by the user in the WHEN phrases"); empty when identifier-1 wrote its own. They are
/// written in a WHEN phrase, so they are that phrase's references and never the statement's: a data item written only there is not
/// referenced by an execution that evaluates no WHEN phrase (X3.23-1985 USE FOR DEBUGGING general rules 5 and 6: "If identifier-1 is
/// specified in a phrase that is not executed or evaluated, the associated debugging section is not executed").</para>
/// <para><paramref name="Reference"/> is the reference the statement makes to the table: its first occurrence under the enclosing
/// subscripts identifier-1 wrote, located once before the scan (<c>SearchBinder.ReferenceOf</c>).</para></summary>
public sealed record BoundSearch(
    string IndexField, TableAllPlace Table, BoundSetTarget? AlsoVaried,
    IReadOnlyList<BoundStatement>? AtEnd, IReadOnlyList<BoundSearchWhen> Whens, IReadOnlyList<Position> WhenSubscripts,
    Place? Reference, bool IsAll = false, AccessPath? DynTable = null,
    bool CheckSearchIndex = false, bool CheckSearchNoMatch = false, bool IndexBelowTableIsUnsuccessful = true,
    SetIndexTarget? VaryingIndex = null) : BoundStatement, IBoundEvaluatedPhrases, IBoundImplicitOperands
{
    /// <summary>The OCCURS DEPENDING ON item the scan's bound reads is the table's, not an operand the program wrote (X3.23-1985 USE FOR
    /// DEBUGGING general rule 5: "explicitly references"); the subscripts borrowed from the WHEN phrases are the phrases' own operands.</summary>
    public IEnumerable<object> ImplicitOperands =>
        [.. new[] { DependItem, Reference }.OfType<Place>(), .. WhenSubscripts];

    /// <summary>The number of occurrences the scan is bounded by: the count of the table's own level (<see cref="Table"/>).</summary>
    public AllCount Occurrences => Table.Counts[^1];

    /// <summary>The OCCURS DEPENDING ON item whose value is <see cref="Occurrences"/>, or null for a table of another format.</summary>
    public Place? DependItem => (Occurrences as AllCount.Odo)?.Depending;

    /// <summary>Each WHEN condition is evaluated only when the scan reaches it and every earlier one was false.</summary>
    public IReadOnlyList<object> PhraseOperands => [.. Whens.Select(w => (object)w.Condition)];
}

// ── File I/O (ISO §2023:14.9; DESIGN §8) ───────────────────────────────────────────────────────────────────

/// <summary>How a file is opened (ISO §2023:14.9.27). Maps 1:1 to the runtime <c>FileOpenMode</c>.</summary>
public enum BoundOpenMode { Input, Output, Extend, IO }

/// <summary>The written form of a CLOSE statement (ISO §2023:14.9.6) — the four rows of Table 14 (§2023:14.9.6.4 GR3)
/// plus <c>WITH LOCK</c>, which is not a Table 14 row but the plain form with a reopen prohibition. The runtime
/// looks the effect up in <c>Table14</c> from the form and the file's §2023:14.9.6.4 GR2 category; nothing here
/// decides behaviour.</summary>
public enum BoundCloseKind
{
    Normal,
    WithLock,
    /// <summary>REEL/UNIT — Table 14's <c>CLOSE UNIT</c> row (§2023:14.9.6.3 SR2: "The words REEL and UNIT are
    /// equivalent"). On the Non-unit medium the cell is symbol e, the '07' that leaves the file open.</summary>
    ReelUnit,
    /// <summary>REEL/UNIT FOR REMOVAL — Table 14's own <c>CLOSE UNIT FOR REMOVAL</c> row. Its Non-unit cell
    /// equals ReelUnit's, but the (b)/(c) cells add symbol d (unit removal), so the two forms stay separate
    /// members: folding them would leave <c>opt.REMOVAL()</c> with no consumer.</summary>
    ReelUnitForRemoval,
    /// <summary>WITH NO REWIND — Table 14's Non-unit cell is c,g: the file IS closed AND the status is '07'
    /// (§2023:9.1.13.2 GR6). It is not folded into Normal, which would report '00'.</summary>
    NoRewind,
}

/// <summary>The LOCK-RETENTION phrase on a READ/WRITE/REWRITE — the printed `[ WITH LOCK | WITH NO LOCK ]`
/// bracket of ISO §2023:14.9.30.2 / §2023:14.9.51.2 / §2023:14.9.35.2: explicit WITH LOCK, WITH NO LOCK (never lock), or None
/// = the file's effective LOCK MODE governs (AUTOMATIC locks on READ, MANUAL does not — §2023:14.9.30.4 GR11c/d).
/// <para>⛔ IGNORING LOCK IS NOT A MEMBER, AND MUST NOT BECOME ONE. It is an alternative of the
/// OTHER, INDEPENDENT bracket — see <c>CobolIO.g4#readLockContentionPhrase</c> and
/// <c>BoundRead.IgnoringLock</c> — and §2023:5.2.6.1 lets a READ select from both brackets at once, so
/// `IGNORING LOCK WITH NO LOCK` is one legal statement that a single enum cannot represent. Folding contention
/// and retention back together is what made that spelling a syntax error.</para></summary>
public enum BoundRecordLock { None, WithLock, WithNoLock }

/// <summary>A RETRY phrase (ISO §2023:14.7.9): retry a locked operation N TIMES (§2023:14.7.9.3 GR1), FOR N SECONDS
/// (GR2), or FOREVER (GR3). ⛔ THE THREE FORMS ARE NOT INTERCHANGEABLE AND THIS ENUM MUST STAY THREE-VALUED —
/// GR1's count is a bounded loop over the connector registry, GR2's timeout period is clamped to this
/// implementation's maximum meaningful value of ZERO (Annex A.1 item 166) so it makes no further attempt, and
/// GR3's unbounded wait is the ONE form whose failure this implementation reports as the §2023:9.1.13.8 GR2
/// deadlock. Which of them is which is decided in exactly one place, <c>FileRegistry.RetryLoop</c>
/// (docs/FILES_DESIGN.md "D8"); nothing upstream may restate the outcome, because a comment that does
/// is what drifted when the SECONDS/FOREVER arms were split. GR4 a) — "the result of the
/// evaluation of arithmetic-expression-1 or arithmetic-expression-2 is negative or zero" — is screened there
/// too, which is why <see cref="RetrySpec.Amount"/> travels for SECONDS as well as for TIMES.</summary>
public enum RetryKind { Times, Seconds, Forever }
public sealed record RetrySpec(RetryKind Kind, BoundExpr? Amount);

/// <summary><c>UNLOCK file [RECORD[S]]</c> (ISO §2023:14.9.47): release all record locks this connector holds on the
/// file; always succeeds when the file is open (else I-O status 42).</summary>
public sealed record BoundUnlock(FileModel File, bool Records) : BoundStatement;

/// <summary>ONE file-name of an OPEN statement, carrying the mode and phrases of the repeated group it was
/// written in AND the phrase the general format writes per file-name (ISO §2023:14.9.27.2). The general format's
/// OUTER braces enclose <c>{open-mode} [sharing-phrase] [retry-phrase] {file-name-1 [WITH NO REWIND]} …</c> and
/// carry the trailing ellipsis — verified against the printed page — so the two phrases are scoped to their
/// group beside the mode, never to the statement, while the REWIND phrase is the FILE-NAME's own. This record
/// IS §2023:14.9.27.4 GR20's own normal form: "If more than one file-name is specified in an OPEN statement, the
/// result of executing this OPEN statement is the same as if a separate OPEN statement had been written for
/// each file-name in the same order as specified in the OPEN statement. These separate OPEN statements would
/// each have the same open mode specification, the sharing-phrase, retry-phrase, and REWIND phrase as specified
/// in the OPEN statement." — the binder flattens the groups into exactly the separate OPENs the rule names, so
/// no consumer can re-broaden a phrase's scope.
/// <para><see cref="Sharing"/> is this group's OPEN SHARING phrase or null; null means §2023:14.9.27.4 GR23's other
/// arm — "If there is no SHARING phrase on the OPEN statement, then file sharing is completely specified in the
/// file control entry" — so a null here shall reach the runtime as the file-control clause, NOT as a sibling
/// group's phrase. <see cref="Retry"/> is this group's RETRY phrase (§2023:14.7.9) or null.</para>
/// <para><see cref="Tape"/> = the ONE per-file-name TAPE PHRASE written for THIS file-name — §2023:14.9.27.2's
/// <c>{ file-name-1 [ WITH NO REWIND ] } …</c> group, which at COBOL-85 printed <c>[ REVERSED | WITH NO REWIND ]</c>
/// (VERSION_CHANGE_REFERENCE row 7.12 records REVERSED's deletion at 2002) and which the superset grammar still
/// parses as one alternation, <c>openFileSpec : dataReference (REVERSED | WITH? NO REWIND)?</c>. It is an ENUM and
/// not one bool per phrase because the grammar makes the two MUTUALLY EXCLUSIVE, and a second bool is a second
/// place for the next tape phrase to be forgotten: this record carries every tape phrase, so none can parse and then be dropped.
/// <see cref="BoundClose"/>'s per-file <see cref="BoundCloseKind"/> is the same shape for the CLOSE half.</para>
/// <para>An unsupported organization carries a loud <see cref="Unsupported"/> reason so the file opens to a
/// runtime not-implemented guard.</para>
/// <para>A <c>readonly record struct</c>, not a class: it is the per-file-name PAYLOAD of one statement node,
/// never a polymorphic bound node, and it replaced a <c>ValueTuple</c> in the same list — so the value shape
/// keeps the binder's allocation profile at one list rather than one object per opened file-name.</para></summary>
public readonly record struct BoundOpenFile(FileModel File, BoundOpenMode Mode, SharingMode? Sharing,
    RetrySpec? Retry, BoundOpenTapePhrase Tape, string? Unsupported);

/// <summary>The per-file-name TAPE PHRASE of one OPEN group — the alternation
/// <c>[ REVERSED | WITH NO REWIND ]</c> that COBOL-85's OPEN general format printed beside each file-name and
/// that the superset grammar still parses as <c>openFileSpec : dataReference (REVERSED | WITH? NO REWIND)?</c>.
/// ⛔ ONE enum, never one bool per phrase: the grammar makes the alternatives mutually exclusive, and the
/// per-phrase syntax screens and the per-phrase run-time effect are then a TABLE over these members rather than
/// a chain of independent tests each of which can be forgotten.
/// <para><see cref="NoRewind"/> survives into COBOL-2023 (§2023:14.9.27.2, §2023:14.9.27.4 GR11/GR12);
/// <see cref="Reversed"/> was deleted by ISO 2002 and is legal source only at <c>--std 85</c>, where
/// <c>VersionConformancePass</c>'s <c>open-reversed-removed-2002</c> gate admits it
/// (VERSION_CHANGE_REFERENCE row 7.12).</para></summary>
public enum BoundOpenTapePhrase { None, NoRewind, Reversed }

/// <summary><c>OPEN {INPUT|OUTPUT|I-O|EXTEND} [sharing] [retry] {file [WITH NO REWIND]} … …</c> (ISO §2023:14.9.27) —
/// the statement's repeated groups flattened to §2023:14.9.27.4 GR20's per-file-name normal form. The statement
/// itself carries NO phrase state: every phrase lives on the <see cref="BoundOpenFile"/> whose group wrote it,
/// and the REWIND phrase on the entry for the file-name that wrote it.</summary>
public sealed record BoundOpen(IReadOnlyList<BoundOpenFile> Files) : BoundStatement;

/// <summary><c>CLOSE file [WITH LOCK | REEL/UNIT] …</c> (ISO §2023:14.9.6).</summary>
public sealed record BoundClose(IReadOnlyList<(FileModel File, BoundCloseKind Kind)> Files) : BoundStatement;

/// <summary>The ONE <c>[BEFORE] [AFTER] ADVANCING {n LINES | PAGE}</c> phrase of a WRITE (ISO §2023:14.9.51.2
/// Format 1): print-control output. <paramref name="Page"/> = ADVANCING PAGE (a form feed); otherwise
/// <paramref name="Lines"/> is the line count (a literal or data-name, default 1) — ONE amount, because the
/// printed format carries ONE operand however many of the two words precede it.
/// <para><paramref name="Before"/> is the §2023:14.9.51.4 GR25 e)/f) PLACEMENT of that one advance: true = the record
/// is presented and the medium then advances (the BEFORE phrase, alone or together with AFTER — GR25 f) puts the
/// combined form's advance "after the line was presented as specified in General rule 25e"); false = the medium
/// advances and the record is then presented (a lone AFTER). The binder decides it once, from the source words,
/// so no backend re-derives it.</para></summary>
public sealed record BoundAdvancing(bool Before, bool Page, BoundOperand? Lines);

/// <summary><c>WRITE record [FROM x] [ADVANCING …]</c> (ISO §2023:14.9.51): <paramref name="Record"/> is the record area
/// place (its image is written); <paramref name="FromMove"/> is the BOUND implicit MOVE of the FROM phrase
/// (§2023:14.9.51.4 GR5a) — built by <c>MoveBinder.BindFromPhrase</c> under the MOVE statement's own syntax rules
/// (§2023:14.9.51.3 SR6), null when no FROM phrase is written. <paramref name="Advancing"/> null = a
/// plain (data) WRITE. <paramref name="Unsupported"/> set (loud) when the owning file's organization is unsupported.
/// <paramref name="AtEop"/>/<paramref name="NotAtEop"/> are the END-OF-PAGE / NOT END-OF-PAGE imperatives (ISO
/// §2023:14.9.51.4 GR27b/GR28 — run after the SUCCESSFUL write, branching on the end-of-page condition; SR19 requires
/// the file to have a LINAGE clause).</summary>
public sealed record BoundWrite(FileModel File, Place Record, BoundMove? FromMove, BoundAdvancing? Advancing,
    string? Unsupported, IReadOnlyList<BoundStatement>? AtEop = null, IReadOnlyList<BoundStatement>? NotAtEop = null) : BoundStatement
{
    /// <summary>The explicit record-lock phrase (ISO §2023:14.9.51 Format 1 — WITH LOCK / WITH NO LOCK), or None;
    /// on a sharing-active file WITH LOCK locks the record written (GR11), single locking releases the
    /// connector's prior lock (GR10).</summary>
    public BoundRecordLock Lock { get; init; } = BoundRecordLock.None;
    /// <summary>Whether the statement is the <c>FILE file-name-1</c> alternative (Annex A.4.13): its record is the FROM operand's, not a record
    /// description entry of the file, and a SELECT WHEN clause selects the entry it is formatted by (§2023:13.18.51.4 GR2).</summary>
    public bool FilePhrase { get; init; }
    /// <summary>For a file with a FORMAT clause and no record description entry, the index in <see cref="FileModel.StatementFormatEntries"/> of the data
    /// description entry of the FROM operand that the record is formatted by (§2002:13.16.22.3 GR2c), or, with a CODE-SET clause alone, converted by
    /// (§2023:13.18.13.4 GR4); null otherwise.</summary>
    public int? FormatEntry { get; init; }
    /// <summary>The RETRY phrase (§2023:14.7.9 / §2023:14.9.51.4 GR16), or null.</summary>
    public RetrySpec? Retry { get; init; }
    // ⛔ There is deliberately no `AfterAdvancing` field. It would hold the SECOND ADVANCING phrase of a
    // `WRITE … BEFORE ADVANCING n AFTER ADVANCING m`, a spelling §2023:14.9.51.2 Format 1 never prints: the printed
    // phrase's choice indicators enclose the two WORDS and there is ONE `ADVANCING` with ONE operand. The pair of
    // words is a placement, not a second amount (§2023:14.9.51.4 GR25 e)/f)), and `Advancing.Before` carries it.
    /// <summary>The <c>INVALID KEY</c> / <c>NOT INVALID KEY</c> pair, which ISO §2023:14.9.51.3 SR2 FORBIDS on a
    /// sequential-organization WRITE ("If the organization of the write file is sequential, format 1 shall be
    /// specified", and Format 1 of §2023:14.9.51.2 carries no INVALID KEY bracket) — so it is non-null ONLY under
    /// <c>--permissive</c>, where the COBOL1720 screen warns and the bind stands. It is
    /// carried rather than dropped because §2023:9.1.14's final rule item 2 gives the NOT INVALID KEY imperative a
    /// LIVE meaning here — it runs on a successful completion — while the INVALID arm is provably dead: every
    /// invalid-key status (§2023:9.1.13.5, '21'–'24') names a relative or indexed file. Null = the legal Format-1
    /// WRITE, which is every WRITE the strict compiler accepts on this organization.</summary>
    public KeyedInvalidKey? InvalidKey { get; init; }
}

/// <summary><c>READ file [NEXT|PREVIOUS] [INTO x] [AT END …][NOT AT END …]</c> on a SEQUENTIAL or LINE
/// SEQUENTIAL file (ISO §2023:14.9.30 Format 1): a sequential read that distributes the record image into the FD
/// record (and, with INTO, MOVEs it to the receiver through <paramref name="IntoMove"/> — the BOUND implicit
/// MOVE of §2023:14.9.30.4 GR4b, whose sender is the §2023:13.18.43.4 GR16 slice of the record area). The AT END /
/// NOT AT END imperatives branch on the at-end condition.
/// <para>⛔ EVERY PHRASE <c>readStatement</c> CAN PRODUCE HAS A MEMBER HERE. A phrase with no member is never
/// seen by the binder: with no direction member <c>READ … PREVIOUS</c> would be a forward read at every edition AND skip
/// its 2002 gate, with no KEY member §2023:14.9.30.3 SR10 would be enforced on the keyed arm only, and with no INVALID KEY
/// member a <c>NOT INVALID KEY</c> block would be compiled away. A drift test keeps this true for the next phrase.</para></summary>
public sealed record BoundRead(
    FileModel File, BoundMove? IntoMove, IReadOnlyList<BoundStatement>? AtEnd, IReadOnlyList<BoundStatement>? NotAtEnd, string? Unsupported) : BoundStatement, IBoundImplicitOperands, IBoundIntoPhrase
{
    /// <summary>The record area the implicit INTO move sends is the verb's own, not an operand the program wrote (X3.23-1985 USE FOR
    /// DEBUGGING general rule 5: "explicitly references"); the INTO identifier is written.</summary>
    public IEnumerable<object> ImplicitOperands => IntoMove is null ? [] : [IntoMove.Source];

    /// <summary>The §2023:14.9.30.4 GR19 read kind — <see cref="ReadKind.Next"/> (written or implied by §2023:14.9.30.3
    /// SR8) or <see cref="ReadKind.Previous"/>. <see cref="ReadKind.Random"/> cannot occur here: §2023:12.4.5.5.2 SR2
    /// bars ACCESS MODE RANDOM/DYNAMIC on a sequential file, so SR8 always implies NEXT when no direction is
    /// written, and GR19 therefore always yields a Format-1 read on this arm.</summary>
    public ReadKind Kind { get; init; } = ReadKind.Next;
    /// <summary>The INVALID KEY / NOT INVALID KEY phrase, or null. ⛔ Format 1 HAS NO SUCH PHRASE
    /// (§2023:14.9.30.2), so on this arm it is never conforming source and <c>SequentialIoBinder.BindRead</c>
    /// reports COBOL1720 for it; the carrier exists because that report routes through
    /// <c>EditionContext.Removed</c>, which under <c>--permissive</c> WARNS and leaves the bind in place. The
    /// phrase then has to MEAN something, and §2023:14.9.30.4 GR13c is what it means — a successful READ transfers
    /// control to the NOT INVALID KEY imperative. The INVALID arm stays unrendered: a sequential-organization
    /// READ raises no '2x' status (§2023:9.1.13.5), so the invalid key condition cannot exist for it.</summary>
    public KeyedInvalidKey? InvalidKey { get; init; }
    /// <summary>The two lock brackets of §2023:14.9.30.2, bound once for both READ arms (<c>ReadPhraseBinder</c>); the GR7–GR12
    /// lock rules are ALL-FORMATS rules, so they bind on the sequential organization too.</summary>
    public ReadLockBrackets Locks { get; init; } = ReadLockBrackets.None;
    /// <summary>For a file with a FORMAT clause and no record description entry, the index in <see cref="FileModel.StatementFormatEntries"/> of the data
    /// description entry of the INTO operand that the record is translated by (§2002:13.16.22.3 GR2 c1); null otherwise.</summary>
    public int? FormatEntry { get; init; }
}

/// <summary><c>REWRITE record [FROM x]</c> (ISO §2023:14.9.35): replace the last-read record with the record area's
/// image. <paramref name="FromMove"/> is the BOUND implicit MOVE of the FROM phrase, screened under the MOVE
/// statement's own syntax rules (§2023:14.9.35.3 SR6) by <c>MoveBinder.BindFromPhrase</c>; null with no FROM.</summary>
public sealed record BoundRewrite(FileModel File, Place Record, BoundMove? FromMove, string? Unsupported) : BoundStatement
{
    /// <summary>The explicit record-lock phrase (ISO §2023:14.9.35 — WITH LOCK / WITH NO LOCK; the GR11/GR12 lock
    /// rules are ALL-FORMATS rules), or None.</summary>
    public BoundRecordLock Lock { get; init; } = BoundRecordLock.None;
    /// <summary>Whether the statement is the <c>FILE file-name-1</c> alternative (Annex A.4.13), as <see cref="BoundWrite.FilePhrase"/>.</summary>
    public bool FilePhrase { get; init; }
    /// <summary>As <see cref="BoundWrite.FormatEntry"/>.</summary>
    public int? FormatEntry { get; init; }
    /// <summary>The RETRY phrase (§2023:14.7.9 / §2023:14.9.35.4 GR11), or null.</summary>
    public RetrySpec? Retry { get; init; }
    /// <summary>The <c>INVALID KEY</c> / <c>NOT INVALID KEY</c> pair, which ISO §2023:14.9.35.3 SR2's FIRST arm
    /// forbids on a sequential-organization REWRITE — so it is non-null ONLY under <c>--permissive</c>, where
    /// the COBOL1720 screen warns and the bind stands. The phrase is carried rather than dropped: a sequential REWRITE has no '2x' condition for the
    /// INVALID arm to carry, but the NOT INVALID arm runs on a SUCCESSFUL completion (§2023:9.1.14's final rule item 2).
    /// <see cref="BoundWrite"/> carries the pair the same way.</summary>
    public KeyedInvalidKey? InvalidKey { get; init; }
}

// ── Report Writer verbs (ISO §2023:14.9.21 / §2023:14.9.16 / §2023:14.9.46; REPORT_WRITER_DESIGN §5) ────────────────

/// <summary><c>INITIATE report-name…</c> (ISO §2023:14.9.21): each report's counters/sum counters reset and the
/// report becomes active (GR1/GR4); a multi-name statement unrolls in written order (GR5).</summary>
public sealed record BoundInitiate(IReadOnlyList<ReportModel> Reports) : BoundStatement;

/// <summary><c>GENERATE {detail | report-name}</c> (ISO §2023:14.9.16): detail reporting prints one instance of
/// <paramref name="Detail"/> after control-break/page-fit processing (GR1); a null detail is SUMMARY reporting
/// (GR2 — the report-name form, same processing with no detail printed). <paramref name="SummaryDetail"/> is the detail
/// group a SUMMARY statement still subtotals for and processes without printing (its USE BEFORE REPORTING procedure runs,
/// §1985:XIII.3.20.4 GR11b): §1985:XIII.3.20.4 GR11 processes "a GENERATE report-name statement" of a
/// report with exactly one detail group "as though a GENERATE data-name statement were being executed", its step a) being
/// "any subtotalling that has been designated for the detail report group" (a SUM ... UPON that group), and §2023:14.9.16.4
/// GR2 gives the report-name form "the same processing as for a GENERATE data-name statement for the same report, except
/// that no detail is printed". Null for the detail form and for a report that does not have exactly one
/// named detail.</summary>
public sealed record BoundGenerate(ReportModel Report, ReportGroupModel? Detail, ReportGroupModel? SummaryDetail) : BoundStatement;

/// <summary><c>SUPPRESS PRINTING</c> (ISO §2023:14.9.45): inhibit the PRINTING of the current instance of the report
/// group named by the lexically-enclosing USE BEFORE REPORTING procedure (GR1/SR1). <paramref name="Group"/> IS
/// that group and <paramref name="Report"/> its owning report, both resolved at bind time (the target group is a
/// static, lexical property — GR1: "only for the report group named in the USE procedure within which the
/// SUPPRESS statement appears"). The per-instance suppression itself is a RUNTIME effect (GR2): the emitted call
/// names the group, and the engine honours it only while THAT group's own hook is running,
/// inhibiting print lines, page advance, NEXT GROUP, and LINE-COUNTER changes (GR3 a–d) — but NOT sum-counter
/// accumulation (GR7) or the end-of-group sum reset (GR2; only PRESENT WHEN / OCCURS DEPENDING absence skips the
/// reset, §2023:13.18.54.4 GR10).</summary>
public sealed record BoundSuppress(ReportModel Report, ReportGroupModel Group) : BoundStatement;

/// <summary><c>TERMINATE report-name…</c> (ISO §2023:14.9.46): final control footings + report footing, report →
/// inactive (GR3); unrolls in written order (GR4); does NOT close the file (GR6).</summary>
public sealed record BoundTerminate(IReadOnlyList<ReportModel> Reports) : BoundStatement;

// ── The EC exception-condition model (ISO §2023:14.6.13 / §2023:14.9.29 / §2023:14.9.33 / §2023:14.9.49 F3;
//    CONDITIONS_EXCEPTIONS_DESIGN D9–D12) ─────────────────────────────────────────────────────────────

/// <summary>The per-statement EC checking decision, computed at BIND time from the compile-time TurnState
/// (deep-dive D10 — bound nodes carry no parse context, so the line-anchored TURN fold happens in the binder and
/// its RESULT travels on the bound tree; the emitter renders guards from this record only).</summary>
/// <param name="Enabled">The enabled (level-3 exception-name, file, with-location) triples RELEVANT to this
/// statement's kind — EC-SIZE-* for arithmetic, EC-I-O-* per referenced file connector, EC-OVERFLOW-* for
/// STRING/UNSTRING, EC-PROGRAM-* for CALL/CANCEL, EC-ARGUMENT-FUNCTION for intrinsic-bearing statements. An
/// empty decision binds NO wrapper (the zero-scaffolding rule), unless <see cref="IdentificationEndsStatement"/> holds of a statement whose operands activate a runtime element. ⛔ <b>WithLocation is PER
/// (name, file) PAIR, never per statement</b> — §2023:15.32.3 RV1 / §2023:15.30.3 RV1 key the 63-spaces/one-space answer on
/// "the TURN directive … that enabled checking for THE EXCEPTION CONDITION associated with the last exception
/// status": one condition enabled WITH LOCATION must not make a sibling condition's raise record location
/// information (kb/Work R06 — the former per-statement bool did exactly that).</param>
/// <param name="StatementName">The uppercase statement name (§2023:15.32.3 RV2, Table 12).</param>
/// <param name="Location">The pre-rendered §2023:15.30.3 RV2 location string ("element; para[ OF section]; line").</param>
public sealed record EcStatementInfo(
    IReadOnlyList<(string Ec, FileModel? File, bool WithLocation)> Enabled,
    string StatementName,
    string Location)
{
    /// <summary>What the statement's own rule says of a condition raised while it identifies its operands. Set by <c>EcNameSetBinder.EcWrap</c>.</summary>
    public IdentificationRule Identification { get; init; }

    /// <summary>The names whose checking is enabled here only for a file that is in one of the open modes a WHEN phrase names (<see cref="TurnState.EnabledInModes"/>). They
    /// are no names of <see cref="Enabled"/>: the statement's I-O hook asks the file's mode when the condition is detected (<c>EcEmitter.IoChecksFor</c>).</summary>
    public IReadOnlyList<(string Ec, FileModel? File, EnabledModes Modes)> EnabledInModes { get; init; } = [];

    /// <summary>⛔ A CONDITION RAISED WHILE THE STATEMENT IDENTIFIES ITS OPERANDS ENDS IT (<see cref="Identification"/>). A fatal condition ends every statement; this is what a
    /// NONFATAL one needs, whose raise otherwise returns to the statement (§2023:14.6.13.1.4 3) and 4)); an exception object is one, and no TURN enables it
    /// (§2023:14.6.13.1.5). The raise sites that read it are <c>ExceptionState.IdentificationEndsStatement</c>'s.</summary>
    public bool IdentificationEndsStatement => Identification is not IdentificationRule.StatementGoesOn;
}

/// <summary>The rule a statement has of its own for a condition raised while it identifies its operands.</summary>
public enum IdentificationRule
{
    /// <summary>None: the general rule of the condition decides (§2023:14.6.13.1.4).</summary>
    StatementGoesOn,

    /// <summary>An arithmetic statement with a SIZE ERROR phrase, from COBOL-2002: "Any exception condition, including EC-SIZE, that is raised during item identification for the
    /// operands … is processed as defined for that exception condition and execution of the arithmetic statement ceases" (§2023:14.7.5 p2; §2014:14.7.4 p2; §2002:14.6.4 p2).</summary>
    ArithmeticCeases,

    /// <summary>A CALL or an INVOKE statement: its operands are evaluated at its beginning, and "If an exception condition exists, no program is called" (§2023:14.9.4.4 GR3a;
    /// §2014:14.9.4.3 GR3a; §2002:14.8.4.3 GR3a) and "no method is invoked" (§2023:14.9.23.4 GR7a; §2014:14.9.22.3 GR7a; §2002:14.8.22.3 GR7a). What the element propagates
    /// is no condition of an operand, so the rule ends where the element returns (<c>EcRaiseSites.ElementReturned</c>).</summary>
    NothingActivated,
}

/// <summary>A statement bound under ENABLED exception-condition checking (>>TURN … CHECKING ON in scope at its
/// line, §2023:7.3.25.4 GR6): the emitter sets the statement EC context, emits <paramref name="Inner"/> with the
/// per-raise-point guards, and clears it. Absent wherever checking is off — checking-off emits NOTHING new — save round a statement that an exception object an operand's
/// activation propagates can end (<see cref="EcStatementInfo.IdentificationEndsStatement"/>), for which a group with no EC feature emits nothing either.</summary>
public sealed record BoundEcChecked(BoundStatement Inner, EcStatementInfo Info) : BoundStatement, IBoundStatementLayer
{
    /// <inheritdoc/>
    public IEnumerable<BoundStatement> Layered() => [Inner];

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with { Inner = map(Inner) };
}

/// <summary>A statement that carries its own §2023:7.3.25 checking state to run time because the exception-name it may raise is NOT known at compile time:
/// the activating statements CALL, INVOKE (typed or universal) and the lowered user-defined-function reference, and the messaging statements SEND and RECEIVE.
/// <para><b>Activation.</b> ISO §2023:14.9.18.4 GR1b: a condition a <c>GOBACK / EXIT … RAISING</c> stages in the activated element "is raised in the activating
/// runtime element if checking for that exception condition is enabled in the ACTIVATING runtime element". The activated element cannot answer that — under
/// separate compilation it cannot even see this element — and the propagated name is not known until run time (<c>RAISING LAST EXCEPTION</c>), so the answer
/// travels as the activating STATEMENT's own checking state and is consulted by the site's propagation pickup.</para>
/// <para><b>Messaging.</b> The message control system raises every EC-MCS condition, and a requestor's RECEIVE raises the name a server chose to send (§2023:14.9.38.4
/// GR8): the runtime asks the statement's profile whether checking for the name is enabled (DESIGN-message-control.md §4.5).</para>
/// Implementing this interface is the one thing that obliges a bound node to carry the profile; the test is taken from the statement's profile, not in the callee at bind
/// time, so the pickup is gated more finely than the compilation group's EC participation.</summary>
public interface IProfiledStatement
{
    /// <summary>The §2023:7.3.25 checking state governing THIS statement in THIS source element
    /// (<c>TurnState.ProfileAt</c>), queryable at run time for a name chosen at run time.</summary>
    WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile CheckingProfile { get; }

    /// <summary>Return this node carrying <paramref name="profile"/>. It exists so ONE site — the
    /// <c>BindStatement</c> exit every statement funnels through — stamps every activating node, including the
    /// hoisted ones inside a desugar sequence: a new activating node inherits the stamp by implementing the
    /// interface, never by remembering to set a property at its own construction site.</summary>
    BoundStatement WithCheckingProfile(WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile profile);
}

/// <summary>⛔ THE STATEMENT AN OPERAND ACTIVATION BELONGS TO — the lowest-level statement whose
/// operands carry a function reference, an inline method invocation or an object-property accessor, wherever in
/// that statement the activation sits: hoisted before it (a <see cref="BoundSequence"/> step), or evaluated
/// per-evaluation inside one of its conditions or operands (<see cref="BoundUdfEvaluated"/> /
/// <see cref="BoundUdfEvaluatedExpr"/>).
/// <para>It is the landing of the transfer ISO §2023:14.9.33.4 GR2 a) 2. and 3. prescribe for a condition that such an
/// activation propagates (§2023:14.9.18.4 GR1b): "for an inline invocation or a function invocation, it is the
/// statement in which the inline invocation or function invocation was specified", and "the lowest level
/// statement, not the containing statement". The activation's pickup cannot express that transfer itself — an
/// expression-position activation runs inside a C# expression, where no <c>goto</c> can leave, and a hoisted one
/// runs BEFORE the statement, where falling through re-enters it — so it throws
/// <c>RaiseResumeSignal</c> and this node catches it: RESUME AT procedure-name transfers (GR3); RESUME AT NEXT
/// STATEMENT continues after <paramref name="Inner"/>.</para>
/// <para>The same landing serves every OTHER operand-evaluation step (<see cref="BoundStatement.OperandEvaluation"/>): a D18 function-bearing subscript's §2023:15.4 temporary store raises EC-SIZE-ZERO-DIVIDE in the
/// statement it was written in (§2023:14.9.33.4 GR2a.1), inside a short-circuited operand's lambda as readily as
/// hoisted before the statement, and NOTE 1 places the RESUME AT NEXT STATEMENT "after the END-IF".</para>
/// <para>Created by <c>StatementBinder.BindStatement</c> exactly when the statement drained an operand-evaluation
/// step, so a statement without one binds byte-identically.</para></summary>
public sealed record BoundActivationSite(BoundStatement Inner) : BoundStatement, IBoundStatementLayer
{
    /// <inheritdoc/>
    public IEnumerable<BoundStatement> Layered() => [Inner];

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with { Inner = map(Inner) };

    /// <summary>True when executing the statement evaluates activations written in a clause (<c>EcCheckingProfile.OfEvaluatingStatement</c>): the statement then hands them
    /// <see cref="CheckingProfile"/> at run time.</summary>
    public bool EvaluatesClauses { get; init; }

    /// <summary>True when one of the steps evaluates an argument of a function or a method (<see cref="BoundStatement.ArgumentEvaluation"/>), so that a condition can end
    /// the statement although no procedure of the unit takes it.</summary>
    public bool EvaluatesArguments { get; init; }

    /// <summary>The checking state of the statement (<see cref="IProfiledStatement.CheckingProfile"/>).</summary>
    public WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile CheckingProfile { get; init; } = WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile.None;
}

/// <summary>The steps of ONE receiving operand that run when its statement reaches it, bound to that moment: <paramref name="Open"/> runs immediately before the receiver is accessed, <paramref name="Close"/> immediately after
/// it is stored — and not at all when that store raised a size error. Two kinds of receiver carry such steps
/// (<paramref name="Receiver"/>):
/// <list type="bullet">
///   <item>an OBJECT PROPERTY: Open is identifier-3's evaluation, <paramref name="Fetch"/> the §2023:8.4.3.9.4 GR1 GET (when the
///     statement also READS the property), Close is the GR2 SET (<c>OoBinder.OoWrapPropertyOps</c>). GR3 gives the GET to the "sending
///     operations" of a property used both ways, so Fetch runs after Open for an operation that reads the property and not for one that only
///     stores it: the setting operation of a PERFORM VARYING level, whose augmenting operation reads it (§2023:14.9.28.4 GR12, GR13);</item>
///   <item>a data item whose IDENTIFICATION evaluates something — a subscript or reference modifier lowered to a §2023:15.4
///     temporary, a function activation in one: Open is that evaluation, and there is no Close
///     (<c>ExpressionBinder.ResolveReceivingAtStore</c>). The statements that identify a receiver as it is stored —
///     §2023:14.9.25.4 GR1 (MOVE), §2023:14.7.7 GR4b (the arithmetic statements), §2023:14.9.39.4 GR2, GR8, GR12, GR14, GR16 and GR20 (SET), the INTO phrase of READ and RETURN
///     (§2023:14.9.30.4 GR4b, §2023:14.9.34.4 GR5b, §1985:XI.4.3.4 GR6b) — would otherwise identify it before the statement
///     ran, at the hoist every other operand's evaluation rides.</item>
/// </list></summary>
public sealed record ReceiverBracket(ReceiverBracketKey Receiver, IReadOnlyList<BoundStatement> Open, IReadOnlyList<BoundStatement> Fetch, IReadOnlyList<BoundStatement> Close);

/// <summary>Which receiving operand a <see cref="ReceiverBracket"/> belongs to — the question the emitter asks of each store
/// (<see cref="Names"/>).</summary>
public closed record ReceiverBracketKey
{
    /// <summary>Is <paramref name="receiver"/>, the place a store is about to write, the operand this key names?</summary>
    public abstract bool Names(Place receiver);

    /// <summary>How the receiver names itself in the emitter's internal-error message.</summary>
    public abstract string Face { get; }
}

/// <summary>An object property's receiver: <paramref name="Temp"/> is the property's compiler temporary, the item the
/// statement's receiver <see cref="Place"/> denotes (whatever reference modification is written on it).</summary>
public sealed record PropertyReceiverKey(DataItem Temp) : ReceiverBracketKey
{
    /// <inheritdoc/>
    public override bool Names(Place receiver) => ReferenceEquals(Temp, receiver.Item);

    /// <inheritdoc/>
    public override string Face => $"the object-property receiver '{Temp.DisplayName}'";
}

/// <summary>A written receiving data reference: <paramref name="Reference"/> is the place the receiving chokepoint resolved,
/// compared by identity, because two references to one item (<c>MOVE X TO T (I), T (FUNCTION F (I))</c>) are identified
/// apart.</summary>
public sealed record WrittenReceiverKey(Place Reference) : ReceiverBracketKey
{
    /// <inheritdoc/>
    public override bool Names(Place receiver) => ReferenceEquals(Reference, receiver);

    /// <inheritdoc/>
    public override string Face => $"the receiver '{Reference.Item.DisplayName}'";
}

/// <summary>⛔ A STATEMENT WHOSE RECEIVING OBJECT PROPERTIES ARE ACCESSED ONE RECEIVER AT A TIME.
/// ISO §2023:14.7.7 GR4b stores the intermediate result "in or combined with and then stored in each single resulting
/// data item in the left-to-right order" and says "Item identification for the receiving data items is done as each
/// data item is accessed"; §2023:14.9.25.4 GR1 identifies each MOVE receiver "immediately before the data is moved to the
/// respective data item". A property receiver is that data item's stand-in (§2023:8.4.3.9.4 GR1–GR3), so its GET belongs
/// just before ITS access and its SET just after ITS store — not around the whole statement, where
/// <c>ADD 1 TO I, BAL OF AR(I)</c> fetched AR(1) and stored AR(2), and <c>ADD 1 TO BAL OF D, BAL OF D</c> fetched
/// the second receiver before the first had stored.
/// <para>The per-receiver steps ride <paramref name="Brackets"/>, not the arithmetic or MOVE node, because they are
/// ACTIVATIONS: <c>EcBinder</c> stamps and queries them through this node exactly as through a
/// <see cref="BoundSequence"/> step, and the emitters that loop over a statement's receivers
/// (<c>ReceiverBracketEmitter.Receive</c>) place them. Created by <c>OoBinder.OoWrapPropertyOps</c> for the
/// properties a binder CLAIMED as receivers of such a statement (<c>ProcedureBindState.ClaimInterleavedReceiver</c>), and by
/// <c>StatementBinder.BindStatement</c> for the data-item receivers whose identification the statement performs at their
/// store (<c>ExpressionBinder.ResolveReceivingAtStore</c>); the
/// emitter fails loudly when a claimed bracket is never placed, so a receiver loop that forgets <c>Receive</c> cannot
/// silently drop a GET or a SET.</para></summary>
public sealed record BoundReceiverBrackets(BoundStatement Inner, IReadOnlyList<ReceiverBracket> Brackets) : BoundStatement, IBoundStatementLayer
{
    /// <summary>The steps of the brackets, in source order of the receivers, then the statement: a step evaluates an operand of the statement, as a hoisted step does before it.</summary>
    public IEnumerable<BoundStatement> Layered() => Brackets.SelectMany(b => b.Open.Concat(b.Fetch).Concat(b.Close)).Append(Inner);

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with
    {
        Inner = map(Inner),
        Brackets = [.. Brackets.Select(b => b with { Open = [.. b.Open.Select(map)], Fetch = [.. b.Fetch.Select(map)], Close = [.. b.Close.Select(map)] })],
    };
}

/// <summary><c>RAISE EXCEPTION exception-name-1</c> (ISO §2023:14.9.29; SR1 — level-3 only, validated at bind).
/// The TURN decision is baked in at bind time (§2023:14.6.13.1.1: an exception condition is raised only when checking
/// is enabled): <paramref name="Enabled"/> false + nonfatal ⇒ the statement is a no-op (§2023:14.6.13.1.4 first
/// sentence — "execution continues as if the exception did not occur"); false + fatal ⇒ the implementor-defined
/// §2023:14.6.13.1.3 GR8 case — this implementation terminates loudly (§1.4) through the runtime's one unchecked abort, which
/// names no condition (<c>ExceptionState.RaiseNotEnabled</c>). The RAISE identifier-1 (exception object)
/// form binds loud until the OO wave.</summary>
public sealed record BoundRaise(
    string EcName, bool Fatal, bool Enabled, bool WithLocation, string Location) : BoundStatement;

/// <summary><c>RESUME AT {NEXT STATEMENT | procedure-name}</c> (ISO §2023:14.9.33): unwinds the active declarative
/// via the runtime ResumeSignal; <paramref name="TargetPc"/> is the resolved NONdeclarative pc (SR3), or the
/// <see cref="WiseOwl.Cobol.Runtime.Exceptions.DispatchResult.ResumeNext"/> sentinel — the raise site then falls through past the raising statement (GR2).</summary>
public sealed record BoundResume(int TargetPc) : BoundStatement;

/// <summary><c>SET LAST EXCEPTION TO OFF</c> (ISO §2023:14.9.39 Format 13): clears the run-unit last exception
/// status (§2023:14.6.13.1.1).</summary>
public sealed record BoundSetLastException : BoundStatement;

/// <summary>What a <c>SET LOCALE … TO</c> operand names (ISO §2023:14.9.39.2 format 11's TO brace).</summary>
public enum LocaleSetSource
{
    /// <summary><c>locale-name-1</c> — a SPECIAL-NAMES LOCALE clause's name (§2023:14.9.39.3 SR26; GR23a / GR22).</summary>
    LocaleName,
    /// <summary><c>identifier-10</c> — a data-pointer holding a saved locale (SR27; GR21 / GR23a / GR22).</summary>
    SavedPointer,
    /// <summary><c>USER-DEFAULT</c> (GR23b).</summary>
    UserDefault,
    /// <summary><c>SYSTEM-DEFAULT</c> (GR23c).</summary>
    SystemDefault,
}

/// <summary><c>SET LOCALE {category… | USER-DEFAULT} TO {identifier-10 | locale-name-1 | USER-DEFAULT | SYSTEM-DEFAULT}</c>
/// (ISO §2023:14.9.39 Format 11, set-locale): <paramref name="SetsUserDefault"/> for the USER-DEFAULT-first
/// form (§2023:14.9.39.4 GR22 — the user default is set; SR25 — then the source is a locale-name or a pointer), else the
/// categories to switch (<paramref name="Categories"/> — a SET, per the format's choice indicators; GR23 — taken from the
/// source, GR25 — until another SET names them). Exactly one of <paramref name="Locale"/> (LocaleName) /
/// <paramref name="SavedPointer"/> (SavedPointer) is set; the defaults carry neither. GR24 (EC-LOCALE-MISSING) and GR21
/// (EC-LOCALE-INVALID-PTR) are runtime outcomes of <c>LocaleState</c>.</summary>
public sealed record BoundSetLocale(LocaleCategorySet Categories, bool SetsUserDefault, LocaleSetSource Source,
    LocaleSymbol? Locale, Place? SavedPointer) : BoundStatement;

/// <summary><c>SET identifier-11 TO LOCALE {LC_ALL | USER-DEFAULT}</c> (ISO §2023:14.9.39 Format 12, save-locale): the current locale (GR26) or the user default (GR27, <paramref name="UserDefault"/>) is saved and a reference to
/// it — a <c>SavedLocalePointer</c> handle (DETERMINATION L4) — is placed into the data-pointer (SR28).</summary>
public sealed record BoundSaveLocale(Place Target, bool UserDefault) : BoundStatement;

/// <summary>The bound RAISING phrase of GOBACK / EXIT PROGRAM (ISO §2023:14.9.18.2 / §2023:14.9.14.2 Format 2): either a
/// level-3 <paramref name="EcName"/> (with its catalog <paramref name="Fatal"/>ity and the bind-time TURN
/// <paramref name="Enabled"/> decision at the statement's line) or <paramref name="IsLast"/> (RAISING LAST
/// EXCEPTION — re-stages the current last exception status). The identifier (exception-object) form binds loud
/// until the OO wave.</summary>
public sealed record BoundRaising(string? EcName, bool IsLast, bool Fatal,
    Place? ObjectSource = null,
    // kb/Work R07 — the RAISING statement's §2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands, per-condition like BoundRaise's
    // (§2023:7.3.25.4 GR7 keys them on the TURN governing THIS name at THIS line). StatementName is the Table 12
    // name: GOBACK, or EXIT (EXIT PROGRAM / FUNCTION / METHOD are formats of the EXIT statement).
    bool WithLocation = false, string? StatementName = null, string? Location = null,
    // The LAST leg's §2023:14.9.18.4 GR1b.3.a input: the containing source element's PROCEDURE DIVISION header RAISING
    // list. A level-3 EC-USER condition NOT in it propagates as EC-RAISING-NOT-SPECIFIED instead — decidable only
    // at run time, because the LAST arm's name is.
    IReadOnlyList<string>? PdRaising = null);
// ObjectSource: the GOBACK/EXIT … RAISING identifier-1 leg (§2023:14.9.18.3 SR4; the EC-OO wave) — exactly one
// of EcName / IsLast / ObjectSource is set. Objects are NOT TURN-gated (§2023:7.3.25 takes names only), so the
// Fatal field is meaningless on this leg (the §2023:14.6.13.1.5 activator rules decide fatality).
//
// ⛔ THERE IS DELIBERATELY NO `Enabled` FIELD (and ExceptionCheckingProfileDriftTests keeps it
// that way). §2023:14.9.18.4 GR1b asks whether checking is enabled in the ACTIVATING runtime element, and the
// activator is not known when this node is bound — it is not even in the compilation group under separate
// compilation. The enablement test lives at the activating statement, which carries its own
// <see cref="WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile"/>; staging here is unconditional.

/// <summary>RAISE identifier-1 (ISO §2023:14.9.29; §2023:14.6.13.1.5 — the EC-OO wave): raise an exception OBJECT.
/// <paramref name="Source"/> is the object reference raised: a data item, or the temporary a computed identifier or SELF
/// fills (SELF through the one OO identifier door). NEVER fatal by itself (GR2): the F4 declarative runs if
/// one matches, else execution continues with the next statement.</summary>
public sealed record BoundRaiseObject(Place Source) : BoundStatement;
