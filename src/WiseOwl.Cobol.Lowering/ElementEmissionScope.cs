// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering;

/// <summary>The kind of source element an <see cref="ElementEmissionScope"/> describes.</summary>
internal enum EmittedElementKind
{
    /// <summary>No source element: an interface unit, the host entry surface, or nothing begun yet.</summary>
    None,
    /// <summary>A program or function definition (its program class).</summary>
    Program,
    /// <summary>The factory or instance half of a class definition (its C# type, outside every method).</summary>
    ClassHalf,
    /// <summary>A method definition's body.</summary>
    Method,
}

/// <summary>
/// ⛔ THE FACTS OF THE SOURCE ELEMENT BEING EMITTED, BUILT ONCE PER ELEMENT (DESIGN-architecture-review §8.3,
/// the OoEmitter and EcEmitter rows). A program, a class half and a method are each a source element with its own declaratives
/// (§2023:14.9.49.4 GR3 selects over "the USE statements in the source element"), its own exception-checking facts (§2023:7.3.21.4
/// GR1, §2023:14.6.13.1.5) and its own activation (§2023:14.2.3), so what the emitters ask of "the element" is one immutable value
/// made by one factory with three entries (<see cref="OfProgram"/>, <see cref="OfClassHalf"/>, <see cref="OfMethod"/>). A unit's
/// value is its <see cref="Emit.EmitContext"/>'s root; a method's is pushed over its class half's through the context's
/// <c>Scoped</c> override and ends with the method, so the end of an element restores every fact by construction and no fact
/// can be left over from the element emitted before it.
/// <para>What stays in <see cref="DispatchState"/> and <see cref="EcState"/> is what is truly run-unit lifetime
/// (<see cref="EcState.Active"/>) or written while the element's code is emitted (the pc, the transfer scope, the statement's
/// checking state). Neither holds a settable element fact.</para>
/// </summary>
/// <param name="Kind">What kind of element this is.</param>
/// <param name="UseDecls">The element declares USE procedures, or a containing program has USE … GLOBAL ones (drives the
/// <c>__IoCheck</c> hooks; §2023:14.9.49.4 GR4).</param>
/// <param name="OuterGlobalUse">A CONTAINING program has USE … GLOBAL declaratives (§2023:14.9.49.4 GR4b: the element's
/// <c>__IoCheck</c> walks outward on a no-local-match).</param>
/// <param name="OuterClass">The qualified name of the containing program's class, whose <c>__RunGlobalUse</c> the outward walk calls
/// through <c>__outer</c>; null outside a contained program.</param>
/// <param name="DeclCount">The element's declarative count; a Format-3 handler's <c>__useActive</c> id is
/// <c>DeclCount + (pc − F3HandlerBasePc)</c> (the handler pc-ranges reuse <c>__RunUse</c>'s re-entrancy array above the
/// declarative slots).</param>
/// <param name="F3HandlerBasePc">The first appended Format-3 handler pc, null for an element with no exception-checking
/// PERFORM.</param>
/// <param name="UnitHasResume">The element contains a RESUME statement, so a PERFORM that enters a declarative needs its
/// §2023:14.9.33.4 GR2b landing; an element without RESUME emits byte-identical PERFORMs.</param>
/// <param name="GlobalDeclIds">The <c>__useActive</c> ids of the element's <c>USE … GLOBAL</c> declaratives; empty for a
/// method, which is contained in no source element with a procedure division (§2023:14.2.2 SR12/SR13).</param>
/// <param name="DispatchName">The dispatch-method name the statement emitters call for a bounded range: <c>__Dispatch</c> for a
/// program's instance method, <c>__MDispatch</c> in a method body, whose dispatcher is a local function of the method (OO
/// deep-dive D3/D6).</param>
/// <param name="DebugActive">The element has an active X3.23-1985 USE FOR DEBUGGING facility (VCR Table 7 row 7.17); gates all
/// debug scaffolding, so a non-debug element is byte-identical.</param>
/// <param name="DebugByPc">The debug trigger subjects grouped by their pc (a section subject and its first paragraph sharing one).</param>
/// <param name="DebugUseProcedure">A debug subject is a USE procedure (§1985:XV.3.2.4 GR21), so each statement records its line.</param>
/// <param name="DebugSectionRanges">The pc ranges of the element's debugging sections, whose own statements cause no debugging
/// section (§1985:XV.3.2.4 GR1).</param>
/// <param name="UnitHasF3">The element has Format-3 (exception-name) declaratives, so <c>__EcDispatch</c> exists.</param>
/// <param name="UnitHasF3Perform">The element has an exception-checking (Format-3) PERFORM (§2023:14.9.28), so the funnel emits
/// <c>__EcPerform</c> and the pc-range handler machinery is installed even with no Format-3 declarative.</param>
/// <param name="UnitHasF4">The element has Format-4 (EXCEPTION OBJECT) declaratives, so <c>__EcObjDispatch</c> exists.</param>
/// <param name="Propagation">The element runs under AUTOMATIC PROPAGATION (§2023:7.3.21.4 GR1), else null.</param>
/// <param name="PdRaisingObjectCsTypes">⛔ THE ONE CENSUS of "an applicable class or interface … specified in the RAISING phrase of
/// the procedure division header" (§2023:14.6.13.1.5 EXIT/GOBACK items 1 and 3): the C# types an exception
/// object must be an instance of for this element, built by <see cref="EcState.RaisingObjectCsTypes"/>.</param>
/// <param name="SelfPath">The element's qualified program path, the CALL/CANCEL calling-path argument (§2023:8.4.6.3);
/// <see cref="NoProgramPath"/> outside a program.</param>
/// <param name="ReturningPlace">The program's LINKAGE RETURNING item's place, the EXIT PROGRAM / GOBACK result store; null in a
/// class or method, which deliver results through the method RETURNING.</param>
/// <param name="Formals">The program's PROCEDURE DIVISION USING formals and the container formals it sees as GLOBAL names, so a
/// CALL site recognizes an argument that IS a whole formal (§2023:8.8.4.8.4 GR1c).</param>
/// <param name="FormalCrossings">The crossing of each of <paramref name="Formals"/> (<see cref="ActivatedFormalEmitter.CrossingOf"/>), which types its carrier field.</param>
/// <param name="MethodFormals">The method's formals, the method arm of the same recognition.</param>
internal sealed record ElementEmissionScope(
    EmittedElementKind Kind,
    bool UseDecls,
    bool OuterGlobalUse,
    string? OuterClass,
    int DeclCount,
    int? F3HandlerBasePc,
    bool UnitHasResume,
    IReadOnlyList<int> GlobalDeclIds,
    string DispatchName,
    bool DebugActive,
    ILookup<int, BoundDebugSubject> DebugByPc,
    bool DebugUseProcedure,
    IReadOnlyList<(int Start, int End)> DebugSectionRanges,
    bool UnitHasF3,
    bool UnitHasF3Perform,
    bool UnitHasF4,
    AutomaticPropagation? Propagation,
    IReadOnlyList<string> PdRaisingObjectCsTypes,
    string SelfPath,
    Place? ReturningPlace,
    IReadOnlyList<LinkageFormal> Formals,
    IReadOnlyDictionary<LinkageFormal, CallCrossing> FormalCrossings,
    IReadOnlyList<OoFormal> MethodFormals)
{
    /// <summary>The calling path of a CALL or CANCEL written outside a program: a method is contained in no program, so
    /// §2023:8.4.6.3 SR3)'s outermost programs are the only ones it can name. No unit's path is empty (an outermost path is
    /// rooted at a non-empty externalized name), so this path names no program. It is not the class name, which would
    /// name any program whose path is spelled like it and expose that program's containees to the method. It is not null: a null calling path is an activator outside every program, the host
    /// boundary (DESIGN-external-repository §4.1).</summary>
    public const string NoProgramPath = "";

    /// <summary>The dispatch-method name of a program's instance dispatcher.</summary>
    private const string ProgramDispatch = "__Dispatch";

    /// <summary>The dispatch-method name of a method body's local-function dispatcher.</summary>
    private const string MethodDispatch = "__MDispatch";

    /// <summary>No source element: the facts of an element that declares nothing.</summary>
    public static ElementEmissionScope None { get; } = new(
        EmittedElementKind.None, UseDecls: false, OuterGlobalUse: false, OuterClass: null, DeclCount: 0, F3HandlerBasePc: null, UnitHasResume: false,
        GlobalDeclIds: [], DispatchName: ProgramDispatch, DebugActive: false,
        DebugByPc: Enumerable.Empty<BoundDebugSubject>().ToLookup(s => s.SubjectPc), DebugUseProcedure: false, DebugSectionRanges: [],
        UnitHasF3: false, UnitHasF3Perform: false, UnitHasF4: false, Propagation: null, PdRaisingObjectCsTypes: [],
        SelfPath: NoProgramPath, ReturningPlace: null, Formals: [], FormalCrossings: new Dictionary<LinkageFormal, CallCrossing>(), MethodFormals: []);

    /// <summary>The facts of the program or function <paramref name="unit"/>. <paramref name="outerGlobalUse"/> is whether a
    /// containing program declares USE … GLOBAL procedures (§2023:14.9.49.4 GR4b), and <paramref name="outerClass"/> the qualified
    /// name of the containing program's class (null for an outermost program).</summary>
    public static ElementEmissionScope OfProgram(BoundUnit unit, PlaceTable places, bool outerGlobalUse, string? outerClass)
    {
        var bound = unit.Bound;
        var data = unit.Data;
        // §2023:8.8.4.8.4 GR1c forwarding of this unit's own formals AND of every container formal it sees
        // as a GLOBAL name, whose forward passes on the same carrier, presence and argument area.
        LinkageFormal[] formals = [.. data.Linkage.Formals, .. unit.InheritedFormals];
        return None with
        {
            Kind = EmittedElementKind.Program,
            // Hooks are needed for the program's OWN declaratives (GR4a) — or, with none, for the outward GR4b walk to a
            // containing program's GLOBAL declaratives (IC233A: the contained unit has no declaratives, yet its failing OPEN
            // must fire the outer's USE GLOBAL).
            UseDecls = bound.Declaratives is { Count: > 0 } || outerGlobalUse,
            OuterGlobalUse = outerGlobalUse,
            OuterClass = outerClass,
            DeclCount = bound.Declaratives?.Count ?? 0,
            F3HandlerBasePc = bound.F3HandlerBasePc,
            UnitHasResume = bound.Ec?.HasResume ?? false,
            // §2023:14.9.18.4 GR6: the GLOBAL declaratives' __useActive slots, so a GOBACK can ask at run time
            // whether it is executing within one's RANGE.
            GlobalDeclIds = bound.Declaratives is { } gds ? [.. Enumerable.Range(0, gds.Count).Where(i => gds[i].Global)] : [],
            // A debugging section compiled under WITH DEBUGGING MODE activates the DEBUG-ITEM registers (DebugSubRegisters) even
            // when none of its operands is a trigger (USE FOR DEBUGGING ON DEBUG-ITEM, kb/Work PB7367), and its body reads them.
            DebugActive = bound.DebugSubjects is { Count: > 0 } || bound.DebugTargets is { Count: > 0 } || bound.DebugSubRegisters is { Count: > 0 },
            DebugByPc = (bound.DebugSubjects ?? []).ToLookup(s => s.SubjectPc),
            DebugUseProcedure = (bound.DebugSubjects ?? []).Any(s => s.SubjectPc < bound.EntryPc),
            DebugSectionRanges =
            [
                .. (bound.DebugSubjects ?? []).Select(s => (s.SectionStartPc, s.SectionEndPc)),
                .. (bound.DebugTargets ?? []).Select(t => (t.SectionStartPc, t.SectionEndPc)),
            ],
            UnitHasF3 = bound.Declaratives?.Any(d => d.EcEntries is not null) ?? false,
            UnitHasF3Perform = bound.Ec?.HasF3Perform ?? false,
            UnitHasF4 = bound.Declaratives?.Any(d => d.Eo is not null) ?? false,
            // §2023:7.3.21.4 GR1: this program or function's automatic propagation, read at its fatal default.
            Propagation = AutomaticPropagation.Of(data.UnitChecking.AutomaticPropagation, inMethod: false),
            PdRaisingObjectCsTypes = EcState.RaisingObjectCsTypes(unit.RaisingObjects),
            SelfPath = unit.RegistryKey,
            ReturningPlace = data.Linkage.Returning is { } ret ? places.Of(ret) : null,
            Formals = formals,
            FormalCrossings = formals.ToDictionary(f => f, f => DeclaredCrossing(unit, f)),
        };
    }

    /// <summary>The crossing of <paramref name="formal"/> as the program that declares it classifies it (<see cref="ActivatedFormalEmitter.CrossingOf"/> over that program's place
    /// table): <paramref name="unit"/> itself for its own formal, the containing program for a formal it sees as a GLOBAL name (§2023:13.18.27.4 GR2), whose carrier field the
    /// container declares.</summary>
    private static CallCrossing DeclaredCrossing(BoundUnit unit, LinkageFormal formal)
    {
        for (var declaring = unit; declaring is not null; declaring = declaring.Parent)
            if (declaring.Data.Linkage.Formals.Contains(formal)) return ActivatedFormalEmitter.CrossingOf(formal, declaring.Places, out _);
        throw new InvalidOperationException($"the formal '{formal.Item.CobolName}' is declared by no program containing the unit");
    }

    /// <summary>The facts of a class half (<paramref name="bound"/> is the class's one pc space): it owns no USE declaratives,
    /// no USE FOR DEBUGGING facility and no program-ABI formals, and a method declarative's RESUME needs the PERFORM landing.</summary>
    public static ElementEmissionScope OfClassHalf(BoundProgram bound) =>
        None with { Kind = EmittedElementKind.ClassHalf, UnitHasResume = bound.Ec?.HasResume ?? false };

    /// <summary>The facts the members a class half declares for all its methods are emitted under (design SSOT §9.10.1-C1): the
    /// class-member <c>__IoCheckEc</c>, which serves every method's I-O statements, and the <c>__EcPerform</c> raise-site funnel.
    /// They carry the Format-3 frame-first branch when ANY method of <paramref name="bound"/> has an exception-checking PERFORM,
    /// and the fatal default takes the METHODS' automatic propagation: §2023:7.3.21.3 SR1 keeps the directive
    /// out of a class, so every method of one class folds the same state. The header RAISING census is not read there (it
    /// serves GOBACK … RAISING LAST and the INVOKE pickup, emitted inside each method with that method's own header).</summary>
    public ElementEmissionScope OfClassMembers(BoundProgram bound, IReadOnlyList<OoMethodSymbol> roster) => this with
    {
        UnitHasF3Perform = bound.Ec is { HasF3Perform: true },
        Propagation = AutomaticPropagation.Of(roster.Any(m => m.Checking.AutomaticPropagation), inMethod: true),
    };

    /// <summary>⛔ THE METHOD IS ITS OWN SOURCE ELEMENT (design SSOT §9.10): the facts of method
    /// <paramref name="m"/>'s body over its class half's <paramref name="half"/>. §2023:14.9.49.4 GR3 selects over "the USE
    /// statements in the source element" and GR4 a) makes that the element containing the raising statement, this method: its
    /// USE declaratives (§2023:14.2.2 SR10 admits them in a method definition) and its Format-3 PERFORM handlers, whose
    /// pc-ranges are appended to the class pc space (<paramref name="bound"/>'s handler base). A method with neither keeps the
    /// half's selection facts and emits no selection machinery. Its automatic propagation and its header's RAISING classes are
    /// its own (§2023:7.3.21.4 GR1, §2023:14.6.13.1.5).</summary>
    public static ElementEmissionScope OfMethod(ElementEmissionScope half, OoMethodSymbol m, BoundMethod boundMethod, BoundProgram bound)
    {
        var decls = boundMethod.Declaratives;
        bool f3 = m.Binding!.HandlerCount > 0;
        var method = half with
        {
            Kind = EmittedElementKind.Method,
            GlobalDeclIds = [],
            DispatchName = MethodDispatch,
            Propagation = AutomaticPropagation.Of(m.Checking.AutomaticPropagation, inMethod: true),
            PdRaisingObjectCsTypes = EcState.RaisingObjectCsTypes(m.Binding!.RaisingObjects),
            MethodFormals = m.Binding!.Formals,
        };
        return !f3 && decls.Count == 0 ? method : method with
        {
            UnitHasF3Perform = f3,
            UnitHasF3 = decls.Any(d => d.EcEntries is not null),
            UnitHasF4 = decls.Any(d => d.Eo is not null),
            UseDecls = decls.Count > 0,
            DeclCount = decls.Count,
            F3HandlerBasePc = f3 ? bound.F3HandlerBasePc : null,
        };
    }

    /// <summary>ISO §2023:14.9.18.4 GR6's run-time question, rendered — "is one of THIS program's GLOBAL declarative
    /// procedures currently activated and not yet returned", i.e. is the executing statement within its RANGE —
    /// or null when the element declares no GLOBAL declarative and the test can never be true.
    /// <para>⛔ IT IS THE SAME ARRAY §2023:14.9.49.4 GR2's re-entrancy guard uses, and that is the point:
    /// "within the range of a declarative procedure" is a DYNAMIC relation — a declarative may PERFORM
    /// arbitrary procedures — so no bind-time "is this paragraph inside a declarative" test can answer it, and
    /// <c>__RunUse</c> already maintains exactly the activated-and-not-yet-returned flag the rule asks for.
    /// "Specified in the same program as the GOBACK statement" comes free: the array is per program instance,
    /// and a container's GLOBAL declarative selected on behalf of a contained program (GR4 b)) runs in the
    /// CONTAINER's instance.</para>
    /// <para>It is the ONE test of "within a global declarative's range" for BOTH rules that ask it: §2023:14.9.18.4 GR6's
    /// EC-FLOW-GLOBAL-GOBACK (<c>CallEmitter.EmitGoback</c>) and §2023:14.9.33.4 GR1's RESUME-is-CONTINUE
    /// (<c>EcEmitter.EmitResume</c>).</para></summary>
    public string? InGlobalDeclarativeRangeTest =>
        GlobalDeclIds.Count == 0 ? null : string.Join(" || ", GlobalDeclIds.Select(i => $"{DispatchState.UseActiveField}[{i}]"));

    /// <summary>⛔ THE AREA A WHOLE FORMAL OF THIS SOURCE ELEMENT OCCUPIES, when <paramref name="p"/> is one (ISO §2023:14.2.3
    /// GR8): where a forward of it BY REFERENCE finds its argument's area, so an area formal of the next activation is laid over the same
    /// positions (<see cref="FormalArea"/>). A program formal: a resident one's kept <c>ArgumentAreaField</c>, an area one's own pointer. A method
    /// formal: a resident BY REFERENCE one's area PARAMETER, an area one's own pointer. <see cref="FormalArea.None"/> when the formal has no area
    /// (a BY VALUE formal, a formal no cell carries); null when <paramref name="p"/> is not a whole formal (a REFERENCE-MODIFIED view never is).</summary>
    public FormalArea? WholeFormalArea(Place p)
    {
        if (p is RefModPlace) return null;
        foreach (var f in Formals)
            if (ReferenceEquals(f.Item, p.Item))
                return f.KeepsArgumentArea ? new FormalArea.KeptArea(f.ArgumentAreaField) : f.IsArea ? new FormalArea.AreaPointer(f.CarrierField) : FormalArea.None.Instance;
        foreach (var f in MethodFormals)
            if (ReferenceEquals(f.Item, p.Item))
                return f is { CarrierResident: true, ByValue: false } ? new FormalArea.AreaParameter(f) : f.IsArea ? new FormalArea.AreaPointer(f.AreaPointerClrName) : FormalArea.None.Instance;
        return null;
    }

    /// <summary>⛔ THE ONE "IS THIS ARGUMENT A WHOLE FORMAL PARAMETER?" RECOGNITION, over BOTH activation ABIs
    /// (§2023:8.8.4.8.4 GR1c; a program arm and a method arm): the presence fact to carry on, or null
    /// when the place is not a whole formal. A REFERENCE-MODIFIED view is never the formal itself (GR1c speaks
    /// of an argument that "is itself a formal parameter"); identity against the level-01/77 item is the
    /// whole-item test, since a subitem resolves to its own item and a level-01 entry carries no OCCURS.</summary>
    public OmittedProbe? WholeFormalProbe(Place p)
    {
        if (p is RefModPlace) return null;
        foreach (var f in Formals)
            if (ReferenceEquals(f.Item, p.Item)) return f.Probe;
        foreach (var f in MethodFormals)
            if (ReferenceEquals(f.Item, p.Item)) return f.Probe;
        return null;
    }
}

/// <summary>Where the storage area a whole formal occupies is found (<see cref="ElementEmissionScope.WholeFormalArea"/>, ISO §2023:14.2.3 GR8).</summary>
public abstract record FormalArea
{
    private FormalArea() { }

    /// <summary>A carrier-resident program formal's kept argument area, the unit's instance field <paramref name="Field"/> (a <c>CellPointer</c>, null when the argument had none).</summary>
    public sealed record KeptArea(string Field) : FormalArea;

    /// <summary>An area formal's own data-address pointer, the unit's field <paramref name="Field"/> (a <c>ManagedPointer</c>), which is the area when it is a <c>CellPointer</c>.</summary>
    public sealed record AreaPointer(string Field) : FormalArea;

    /// <summary>A carrier-resident BY REFERENCE method formal's area parameter (<see cref="OoFormal.AreaParam"/>).</summary>
    public sealed record AreaParameter(OoFormal Formal) : FormalArea;

    /// <summary>A formal with no area: a BY VALUE formal, a formal no cell carries.</summary>
    public sealed record None : FormalArea
    {
        /// <summary>The one value.</summary>
        public static readonly None Instance = new();

        private None() { }
    }
}
