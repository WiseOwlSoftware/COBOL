// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.IO;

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

/// <summary>One USE declarative section (ISO §2023:14.9.49): the pc <paramref name="Range"/> its use procedure spans
/// and its trigger scope. Format 1 (AFTER STANDARD ERROR/EXCEPTION): file-scoped (GR3a/GR5,
/// <paramref name="Files"/> non-empty) or open-mode-scoped (GR3b/GR6b–e, <paramref name="Mode"/>, null
/// for every other scope). Format 2 (BEFORE REPORTING): <paramref name="ReportGroup"/> names the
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
    FileOpenMode? Mode,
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
// Format-3 PERFORM WHEN operand shares), consumed by the generated __EcDispatch selector's GR3c–g tiers. Null for Format 1/2 declaratives; an F3 declarative has empty Files / null Mode,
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
/// two cases); the pass structure and the per-pass census are the emitter's, in <c>DeclarativeDispatchEmitter</c>.</para></summary>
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
