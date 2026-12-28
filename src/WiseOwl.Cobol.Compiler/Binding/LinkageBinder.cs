// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>The kind of thing an EXTERNAL entry externalizes (ISO §2023:8.3.2.2 list item 2: "data-names, file-names, and
/// record-names of items described with the EXTERNAL attribute"). A record is a data item, so a data-name and a
/// record-name are one kind; a file connector is the other. §2023:8.3.2.2 requires "all instances of a given name that
/// is externalized to the operating environment" to "identify the same kind of entity or item", so these two kinds
/// and the definition kinds (program, function, class, interface) are all distinct kinds of one namespace
/// (<c>CompilationGroupRules.CheckDefinitionNameUniqueness</c>).</summary>
internal enum ExternalizedSubjectKind { DataItem, File }

/// <summary>One EXTERNAL file connector or record of a source element, as the externalized-name namespace sees it
/// (<see cref="LinkageBinder.ExternalizedSubjects"/>). <paramref name="Name"/> is the externalized name (§2023:13.18.22.4
/// GR5); <paramref name="Spelling"/> how a diagnostic names the entry back to the user.</summary>
internal readonly record struct ExternalizedSubject(
    ExternalizedSubjectKind Kind, string Name, string Spelling, DiagnosticCursor At);

/// <summary>One FUNCTION-ID unit's activation signature (ISO §2023:9.4 user-defined functions): the
/// registered function name, its PROCEDURE DIVISION RETURNING item (whose description the caller-side result
/// temporary clones, §2023:8.4.3.2.4 GR1), and its positional USING formals (§2023:14.8.2). Built from the unit's bound
/// linkage, or from an external repository entry, so that a <c>FUNCTION user-name(args)</c> reference binds against it.
/// <see cref="Returning"/> is null only for the ill-formed no-RETURNING function (COBOL1507, already
/// diagnosed; call sites fail loud without re-reporting).</summary>
/// <param name="Name">user-function-name-1 as written, the key every <c>FUNCTION word(…)</c> reference
/// resolves against (ISO §2023:8.4.6.6 / §2023:8.4.6.7 scope the word, never the AS literal).</param>
/// <param name="Externalized">The name the function is externalized under (§2023:11.5.4 GR1: "literal-1, if
/// specified, is the name of the function that is externalized to the operating environment"; else the word).
/// The activation the emitter writes names the callee this way, because that is the key the run-unit registry
/// holds it under: the two must not drift.</param>
/// <param name="Callee">The formal parameters and the item the function returns.</param>
/// <param name="DefinitionCompiledHere">True when the signature is a definition this compilation group compiles
/// (§2023:12.3.8.4 GR11a, or §2023:8.4.6.6's containing definition), so a reference to it activates the function whose formals
/// were checked at bind time (<c>RepositoryOrigin.IsDefinitionCompiledHere</c>).</param>
public sealed record UserFunctionSignature(
    string Name, string Externalized, CalleeSignature Callee, bool DefinitionCompiledHere)
{
    /// <summary>The item the function returns.</summary>
    public DataItem? Returning => Callee.Returning;

    /// <summary>The formal parameters, in USING order.</summary>
    public IReadOnlyList<LinkageFormal> Formals => Callee.Formals;

    /// <summary>What a function-pointer restricted to this function's prototype holds of it.</summary>
    internal RestrictedPrototype Restriction => new(Function: true, Externalized, Callee);

    /// <summary>The items the signature describes: each formal parameter's, then the RETURNING item's when there is one.</summary>
    public IEnumerable<DataItem> SignatureItems => Callee.SignatureItems;

    /// <summary>The function unit of this compilation group the signature is read from, or null for a signature the external
    /// repository supplies: the declaration an activation answers through on the refusal ledger when the definition was refused
    /// where it is written (<c>EditionContext.NoteCauseReportedAtEntry</c>; a definition without RETURNING, §2023:14.2.2 SR3, or one
    /// whose header names an operand that was refused).</summary>
    internal BoundUnit? Definition { get; init; }
}

/// <summary>One §2023:12.3.8.2 program-specifier as written: <c>PROGRAM program-prototype-name-1 [AS literal-3]</c>.
/// <paramref name="ExternalizedName"/> is literal-3 when the AS phrase is present and the
/// prototype name itself otherwise; §2023:12.3.8.4 GR10 NOTE 1 states that identity outright ("Literal-3, if specified,
/// is the externalized name of the program prototype; otherwise, the externalized name is
/// program-prototype-name-1"); <paramref name="ByLiteral"/> says which, because beside a literal the name answers none of
/// §2023:12.3.8.3 SR14's alternatives. Collected by <c>RepositorySpecifierBinder.BindProgramSpecifier</c>; resolved by
/// <c>RepositoryPrototypeBinder.ResolvePrograms</c>. <paramref name="At"/> is the REPOSITORY entry, where a diagnostic about its
/// resolution (COBOL5962 and the external repository's) is reported.</summary>
public sealed record ProgramSpecifier(string Name, string ExternalizedName, bool ByLiteral, Antlr4.Runtime.ParserRuleContext At);

/// <summary>Why a written program-specifier registers no program prototype although it declares its word:
/// the one fact <c>PrototypeNames.WhyNoPrototype</c> reads to name the right refusal. The third route, no provider answers it
/// (COBOL5962 at the specifier, §2023:12.3.8.3 SR14), has no member: it is the specifier having a row and no entry here.</summary>
internal enum ProgramSpecifierRefusal
{
    /// <summary>Its <c>AS literal-3</c> was refused (§2023:12.3.8.3 SR2), so it has no row of the symbol table's program-specifiers.</summary>
    Literal3,

    /// <summary>No provider answers it and the external repository's own finding refuses it, which suppresses COBOL5962
    /// (<c>RepositoryResolver.ReportUnanswered</c>).</summary>
    RepositoryFinding,

    /// <summary>Several programs of different externalized names declare its word (determination D-R3, COBOL1508 at the specifier).</summary>
    SeveralUnits,
}

/// <summary>One §2023:12.3.8.2 user-defined-function-specifier as written: <c>FUNCTION function-prototype-name-1 [AS
/// literal-5]</c>. <paramref name="ExternalizedName"/> is literal-5 when the AS phrase is present and the name itself
/// otherwise (§2023:12.3.8.4 GR11 NOTE 2); <paramref name="ByLiteral"/> tells the two apart, because beside a literal the name
/// answers none of §2023:12.3.8.3 SR10's alternatives. <paramref name="At"/> is the REPOSITORY entry, where a diagnostic about its
/// resolution (<c>RepositoryPrototypeBinder.ResolveFunctions</c>, COBOL2969) is reported. Declared by
/// <c>DataBinder</c>'s REPOSITORY loop into the symbol table; resolved by <c>RepositoryResolver.ResolveFunction</c>.</summary>
internal sealed record FunctionSpecifier(string Name, string ExternalizedName, bool ByLiteral, Antlr4.Runtime.ParserRuleContext At);

/// <summary>One resolved program prototype, as §2023:12.3.8.4 GR10 defines it: the declared program-prototype-name, the
/// externalized name that identifies the program to be called (the one the specifier states, or that of the program its
/// word alone names, determination D-R3), and the <paramref name="Details"/> GR10 took, the
/// program's <see cref="CalleeSignature"/> and where it came from: a) / b) this compilation group, c) the external
/// repository entry that publishes it (<see cref="RepositoryResolver.ResolveProgram"/>).
/// A specifier no provider answers is refused (COBOL5962) and registers no prototype, so
/// every prototype carries its signature.</summary>
internal sealed record ProgramPrototype(string Name, string ExternalizedName, ProgramAnswer Details)
{
    /// <summary>The program's signature.</summary>
    public CalleeSignature Signature => Details.Signature;

    /// <summary>What a program-pointer restricted to this prototype holds of it.</summary>
    public RestrictedPrototype Restriction => new(Function: false, ExternalizedName, Signature);

    /// <summary>True when the program GR10 names is a definition this compilation group compiles (GR10 a), or §2023:8.4.6.8's
    /// containing program), so the program a CALL through the prototype activates by its externalized name is the one
    /// whose formals the bind checked.</summary>
    public bool DefinitionCompiledHere => Details.Origin.IsDefinitionCompiledHere;

    /// <summary>The path of the program that directly contains the program this prototype names, empty when that one is outermost: the scope a
    /// CALL or CANCEL through the prototype locates it in, whatever program executes the statement. A prototype names one program, and the
    /// scope of the statement's own element (§2023:8.4.6.3) can hold another of the same name. GR10 a) takes the details from a program
    /// definition of that externalized name, "which is the program that will be called", and b) and c) name the program by its
    /// externalized name too; only outermost programs have one (§2023:8.3.2.2), so a program contained in the caller is not it.
    /// A containing program definition named by its program-name (§2023:8.4.6.8) can be contained itself, and is then found where it is
    /// contained: §2023:8.4.6.3 SR1 gives that name to its container's statements, not to those of the programs within it.</summary>
    public string ScopePath => Container?.RegistryKey ?? "";

    /// <summary>The program that directly contains the program this prototype names, or null when that one is outermost. A prototype
    /// names a contained program only by §2023:8.4.6.8, as the program-name of a containing program definition. Such a program has no
    /// address (§2023:8.4.3.13.4 GR2: "the address is that of the outermost program identified by the externalized program-name").</summary>
    public BoundUnit? Container => Details.Origin is GroupUnitOrigin { Unit.Parent: { } container } ? container : null;

    /// <summary>Whether <paramref name="unit"/> is the program definition of this compilation group that this prototype names.</summary>
    public bool Names(BoundUnit? unit) => Details.Origin is GroupUnitOrigin { Unit: var named } && ReferenceEquals(named, unit);
}

/// <summary>
/// The LINKAGE SECTION / EXTERNAL / GLOBAL binder of one source element.
/// It owns the LINKAGE facts (the roots,
/// the PROCEDURE DIVISION USING formals and RETURNING item, the §2023:13.7.3 SR4/SR5 referenceability sets), the EXTERNAL
/// records' backings, the GLOBAL roots and the fields the emitter must not declare, and every writer of them; the rest
/// of the data binder reaches it through <see cref="DataBinder.Linkage"/>, and the emitter reads the facts from there.
/// LINKAGE 01/77 items bind into the ordinary storage forest (so every verb, REDEFINES tier, level-88, and
/// OCCURS path works unchanged, ISO §2023:13.7: linkage entries are ordinary record descriptions whose storage
/// belongs to the caller); the PROCEDURE DIVISION header's USING/RETURNING operands then designate which roots
/// are formal parameters (§2023:14.2.2 SR1) and how each is carried. EXTERNAL level-01/77 records become Tier-B
/// string windows over a run-unit <c>ExternalTable</c> cell (§2023:8.6.7, one storage copy per name per run unit);
/// GLOBAL level-01/77 roots are collected for the emitter's containment inheritance (§2023:13.18.27.4 GR1-2).
/// <para>It binds inside the data binder's passes, over the forest <paramref name="data"/> owns: the name tables, the
/// entry binder and the cell-backing forcer are the binder's, the linkage facts are this type's.</para>
/// </summary>
internal sealed class LinkageBinder(DataBinder data)
{
    /// <summary>The LINKAGE SECTION's top-level (01/77) items, in source order (ISO §2023:13.7).</summary>
    public IReadOnlyList<DataItem> Roots => _roots;
    private readonly List<DataItem> _roots = [];

    /// <summary>The PROCEDURE DIVISION USING formals, positional (ISO §2023:14.2.3 GR2).</summary>
    public IReadOnlyList<LinkageFormal> Formals => _formals;
    private readonly List<LinkageFormal> _formals = [];

    /// <summary>The PROCEDURE DIVISION RETURNING item (a LINKAGE 01/77; ISO §2023:14.2.3 GR6, its storage is
    /// allocated in the activated element), or null. COBOL-2002+ (the grammar gates the clause).</summary>
    public DataItem? Returning { get; private set; }

    /// <summary>The unit's signature, as every element that activates it or compares it reads it.</summary>
    public CalleeSignature Signature => new(_formals, Returning) { FormalsRefused = _formalsRefused, ReturningRefused = _returningRefused };
    private bool _formalsRefused, _returningRefused;

    /// <summary>The C# names of class-level fields the emitter must not declare because another
    /// mechanism provides the member: a carrier-resident LINKAGE formal has no field, because its storage is reached
    /// through its carrier (<see cref="DataItem.ResidentCarrier"/>, the caller owns the storage, ISO §2023:13.7.1 /
    /// §2023:14.2.3 GR8), and an inherited
    /// GLOBAL table's index field is a <c>ref</c>-bridge to the containing instance (ISO §2023:13.18.27.4 GR2,
    /// global index-names are shared, never duplicated). Written by this binder and by the OO binder
    /// (<see cref="SuppressRootField"/>). Per-table index declarations carry an inherited GLOBAL index-name.</summary>
    public IReadOnlySet<string> SuppressedRootFields => _suppressedRootFields;
    private readonly HashSet<string> _suppressedRootFields = new(StringComparer.Ordinal);

    /// <summary>Declare that the member <paramref name="clrName"/> is provided by another mechanism, so the
    /// emitter must not declare it (<see cref="SuppressedRootFields"/>).</summary>
    internal void SuppressRootField(string clrName) => _suppressedRootFields.Add(clrName);

    /// <summary>Level-1 roots carrying an admitted GLOBAL clause (ISO §2023:13.18.27.3 SR1b), file, working-storage,
    /// local-storage or linkage section), plus the records of a GLOBAL FD (§2023:13.18.27.4 GR1), visible to every
    /// directly/indirectly contained program (GR1-2); the emitter injects them into contained units' binders and
    /// bridges their fields into the nested classes.</summary>
    public IReadOnlyList<DataItem> GlobalRoots => _globalRoots;
    private readonly List<DataItem> _globalRoots = [];

    /// <summary>The one list of this unit's members that a REFERENCE to GLOBAL root <paramref name="g"/> can
    /// render, each becomes a bridge in a contained program, re-anchored by
    /// <paramref name="anchorOf"/> (<c>StorageTierSlice.AnchorOf</c>: the <c>__outer</c> chain for an instance member, the
    /// container's class name for a static one) (ISO §2023:13.18.27.4 GR2: "A statement in a program
    /// contained directly or indirectly within a program that describes a global name may reference that name
    /// without describing it again", the storage stays the container's). A reference renders the root's storage member and, for the residences that
    /// have them, the members around it, so every residence §2023:13.18.27.3 SR1b) admits (file, working-storage,
    /// local-storage, linkage) is answered here:
    /// <list type="bullet">
    /// <item>a Tier-B class (REDEFINES / EXTERNAL / BASED / ADDRESS-OF-taken) → its character area, plus the
    /// <c>StorageCell</c> behind it when the class is cell-backed (a pointer-class member's slot and an
    /// <c>ADDRESS OF</c> both name the cell), plus a BASED class's implicit data-address pointer (every
    /// reference displaces by it, and SET ADDRESS OF / ALLOCATE / FREE write it);</item>
    /// <item>a carrier-resident formal → its <c>ManagedPointer</c> carrier (its "field" IS
    /// <c>carrier.Value</c>, so the bridge is the carrier, never the accessor text), and, BY REFERENCE, the argument
    /// area it occupies;</item>
    /// <item>any other root → its field;</item>
    /// <item>a guarded formal → its omitted-presence member; a table → its index fields.</item>
    /// </list>
    /// A new residence adds its member here, and <c>GlobalBridgeResidenceDriftTests</c> is red until it does.
    /// <para>Each bridge carries its member's NAME and its <see cref="ContainerAnchor"/> as two facts, and the backend
    /// spells the access (a bridge never holds the joined text <c>anchor + member</c>).</para></summary>
    internal IEnumerable<CallBridge> GlobalBridgesOf(DataItem g, Func<string, ContainerAnchor> anchorOf)
    {
        foreach (var m in GlobalBridgeMembersOf(g))
            yield return new CallBridge(m.MemberClrName, anchorOf(m.MemberClrName), m.Kind, m.Item, m.Formal);
    }

    /// <summary>One member <see cref="GlobalBridgesOf"/> bridges, before it is anchored in a contained program.</summary>
    private readonly record struct GlobalBridgeMember(string MemberClrName, CallBridgeKind Kind, DataItem? Item,
        LinkageFormal? Formal = null);

    /// <summary>The members of <see cref="GlobalBridgesOf"/>, unanchored, also the names
    /// <see cref="InheritedMemberNamesOf"/> reserves, so the two cannot list different members.</summary>
    private IEnumerable<GlobalBridgeMember> GlobalBridgeMembersOf(DataItem g)
    {
        if (g.Class is { Tier: RedefinesTier.StringCanonical } cls)
        {
            // the class's one storage member: its cell (a field or computed, which the emitter reads off the model through the root), or the character area of a class with none
            yield return cls.IsCellBacked ? new(cls.BackingCellClrName, CallBridgeKind.Cell, g) : new(cls.BackingClrName, CallBridgeKind.Backing, g);
            // An AREA formal's carrier is this pointer (LinkageFormal.IsArea), so the bridge names the formal too: the one the class
            // is laid over (RedefinesClass.AreaFormal).
            if (cls.BasedPointerField is { } addr)
                yield return new(addr, CallBridgeKind.Address, null,
                    _formals.FirstOrDefault(f => f.IsArea && ReferenceEquals(f.Item, cls.AreaFormal)));
        }
        else
        {
            // A Tier-A (Alias) redefiner owns no member: every reference to it renders its canonical's storage
            // (PlaceBuilder.PlaceForItem's accessItem), so that is the member a bridge must name, the
            // redefiner's own name is one the container never declares (CS1061). §2023:13.18.27.4 GR3:
            // only the subject of the REDEFINES carries the global attribute, so the canonical need not be global
            // itself; the storage it names is the one both entries share (§2023:13.18.44.4 GR1).
            var anchor = AnchorOf(g);
            if (_formals.FirstOrDefault(f => f.CarrierResident && ReferenceEquals(f.Item, anchor)) is { } rf)
            {
                yield return new(rf.CarrierField, CallBridgeKind.Carrier, anchor, rf);
                // Its argument area: a contained program's BY REFERENCE forward of this formal passes
                // the area on, as the container's own forward does (ISO §2023:14.2.3 GR8).
                if (rf.KeepsArgumentArea)
                    yield return new(rf.ArgumentAreaField, CallBridgeKind.ArgumentArea, anchor, rf);
            }
            else
                yield return new(anchor.ClrName, CallBridgeKind.Field, anchor);
            if (!ReferenceEquals(anchor, g))
                foreach (var idx in IndexDeclaration.Under(anchor))
                    yield return new(idx.Cell, CallBridgeKind.Index, null);
            if (anchor.OmittedGuard is { } ag && !ReferenceEquals(anchor, g))
                yield return new(ag.PresenceName, CallBridgeKind.Presence, anchor);
        }
        // A GLOBAL formal parameter of the container: its guarded references in the contained program read the
        // container's presence member under the same Uid-keyed name.
        if (g.OmittedGuard is { } og)
            yield return new(og.PresenceName, CallBridgeKind.Presence, g);
        foreach (var idx in IndexDeclaration.Under(g))
            yield return new(idx.Cell, CallBridgeKind.Index, null);
    }

    /// <summary>The item whose emitted member a reference to <paramref name="item"/> renders: itself, except a Tier-A
    /// (Alias) REDEFINES view, which owns no member and reads its canonical's (ISO §2023:13.18.44.4 GR1, one storage
    /// area; the one rule <c>PlaceBuilder.PlaceForItem</c> applies to every reference).</summary>
    private static DataItem AnchorOf(DataItem item) => item.AliasCanonical ?? item;


    /// <summary>Every C# member name this unit's GLOBAL root <paramref name="g"/> occupies in a contained unit's
    /// class: the bridge members <see cref="GlobalBridgesOf"/> emits and the root's own C# name (with its REDEFINES
    /// canonical's), because that name is the stem every derived member is spelled from: a REDEFINES class's
    /// <c>_redef_</c> backing, its <c>_scell_</c> cell, a BASED class's <c>__addr_</c> pointer
    /// (<see cref="Model.RedefinesClass.BackingClrName"/>). A contained unit uniques its local roots against these, so
    /// a local stem never equals an inherited one and no derived member can re-spell a bridge (those prefixes cannot
    /// begin a COBOL word). Reserving only the bridge members would not be enough: a local <c>01 G</c> +
    /// <c>01 K REDEFINES G</c> would take the stem <c>G</c>, and its class backing would re-spell the container's
    /// <c>_redef_G</c> bridge (CS0102).</summary>
    internal IEnumerable<string> InheritedMemberNamesOf(DataItem g)
    {
        foreach (var member in GlobalBridgeMembersOf(g)) yield return member.MemberClrName;
        // A carrier-resident formal declares no member of its own name and derives none from it: its one member is
        // the carrier, a bridge member above.
        if (g.ResidentCarrier is null) yield return g.ClrName;
        if (g.Class is { } cls) yield return cls.Canonical.ClrName;
    }


    /// <summary>The EXTERNAL records' synthesized run-unit backings (ISO §2023:13.18.22; emitted as
    /// <c>ref</c>-properties over <c>ExternalTable</c>). (Read-only view)</summary>
    public IReadOnlyList<CallExternalBacking> ExternalBackings => _externalBackings;
    private readonly List<CallExternalBacking> _externalBackings = [];

    /// <summary>
    /// Bind the LINKAGE SECTION and the PROCEDURE DIVISION header's USING/RETURNING operands. Runs inside
    /// <c>Bind</c> after WORKING-STORAGE, LOCAL-STORAGE and COMMUNICATION (so linkage items join the same forest, name index, and
    /// post-build passes, REDEFINES classification, SIGN inheritance, index resolution all apply, ISO §2023:13.7.3).
    /// </summary>
    internal void CallBindLinkage(Core.ProgramUnitContext program, CsNameScope rootNames)
    {
        if (program.dataDivision()?.linkageSection() is { } ls)
            _roots.AddRange(data.DataEntries.BindEntries(ls.dataDescriptionEntry(), rootNames, EntrySection.Linkage));

        // The header's USING and RETURNING phrases: the one header binding every arm calls (ProcedureHeaderBinder). The names any ADDRESS OF or BY REFERENCE operand in this unit or a contained one takes are the same scan the pointer pass forces
        // cells from (a GLOBAL formal can be addressed from a contained program).
        var header = program.procedureDivision() is { } pd
            ? ProcedureHeaderBinder.Bind(data, pd, _roots,
                () => LinkageNames.SharedBy(data.ClaimScans, data.Symbols.Prototypes,
                    [.. StorageClaimScan.DivisionsOf(program.environmentDivision(), program.dataDivision(), pd)], program.nestedProgram()),
                new ProcedureHeaderScreen(data.Edition, "PROCEDURE DIVISION"), method: false)
            : ProcedureHeader.None;
        foreach (var f in header.Formals)
        {
            // The carrier name is Uid-keyed, not positional: a GLOBAL formal (§2023:13.18.27.3 SR1b) is
            // referenced from every contained program by its carrier's text through a ref-bridge, so a positional name
            // would collide with the contained program's own first formal (FormalCarrier.AreaPointerName).
            string carrier = FormalCarrier.AreaPointerName(f.Item);
            // Carrier-resident = per-access aliasing of the caller's storage. A group formal and a redefined or
            // addressed one are AREA formals instead, laid over the argument's own storage cell (LinkageFormal.IsArea;
            // PtrBindBasedAndAddressables claims the class). A BY VALUE formal is carrier-resident over its
            // detached value-copy cell (§2023:14.2.3 GR10).
            if (f.CarrierResident)
            {
                // Every place built over the item starts at the carrier and steps to the caller's storage
                // (PlaceBuilder.AddRoot, a CarrierValueSegment): the item keeps its own name, which no member
                // declares.
                f.Item.ResidentCarrier = new FormalCarrier.Member(carrier);
                _suppressedRootFields.Add(f.Item.ClrName);
            }
            _formals.Add(new LinkageFormal(f.Item, f.Position, carrier, f.CarrierResident, f.ByValue, f.Optional));
        }
        Returning = header.Returning;
        (_formalsRefused, _returningRefused) = (header.FormalsRefused, header.ReturningRefused);

        SealLinkageRules(_roots, _formals.ConvertAll(f => f.Item), Returning, data.UnitIsFunction, header.OperandRefused);
        // The ANY LENGTH placement sweep of this unit's forest, once its sections AND its header are bound but no method data
        // has (methods sweep in OoDataBinder.BindMethodData). This binder's own LINKAGE is a class's OBJECT/FACTORY
        // paragraph's, never a method's.
        SweepAnyLength(data.State.Forest.Roots);
    }

    /// <summary>The ANY LENGTH placement sweep (<see cref="ProcedureHeaderBinder.SweepAnyLength"/>) of entries of this unit that are not
    /// a method's.</summary>
    internal void SweepAnyLength(IEnumerable<DataItem> candidates) =>
        ProcedureHeaderBinder.SweepAnyLength(data.Edition, candidates, _roots,
            data.Oo.IsClassUnit ? ProcedureHeaderOwner.ClassData
                : data.UnitIsFunction ? ProcedureHeaderOwner.Function
                : data.UnitIsContained ? ProcedureHeaderOwner.ContainedProgram
                : ProcedureHeaderOwner.OutermostProgram,
            _formals.Where(static f => !f.ByValue).Select(static f => f.Item), Returning, prefix: "");

    /// <summary>The LINKAGE records the procedure division may not reference (ISO §2023:13.7.3 SR4), keyed by identity: the
    /// roots left over once every a)-e) leg has been asked. Empty for a unit whose linkage is all referenceable, so
    /// the per-reference question is one count test. Sealed by <see cref="SealLinkageRules"/> for a program or
    /// function (<see cref="CallBindLinkage"/>) and for each method (<c>OoDataBinder.BindMethodData</c>).</summary>
    private readonly HashSet<DataItem> _unreferenceableLinkageRoots = new(ReferenceEqualityComparer.Instance);

    /// <summary>A FUNCTION's formal parameters (ISO §2023:13.7.3 SR5), keyed by identity.</summary>
    private readonly HashSet<DataItem> _functionFormals = new(ReferenceEqualityComparer.Instance);

    /// <summary>The one place §2023:13.7.3 SR4 and SR5 are decided, from the facts every header
    /// arm knows once its USING and RETURNING phrases are bound: the unit's linkage roots, its formal operands and its
    /// RETURNING item. Called by the program/function arm (<see cref="CallBindLinkage"/>) and the method arm
    /// (<c>OoDataBinder.BindMethodData</c>), so the two cannot disagree.
    /// <para>SR4 is per RECORD, because a), b) and d) are all "is, or is under, X": a root is referenceable when it is a
    /// header operand (a)), BASED ("a based data item may be referenced as described in 13.18.5"), or defined with a
    /// REDEFINES whose object is referenceable (c)); everything beneath it (b), d)), its RENAMES entries (c)) and its
    /// condition-names and index-names (e)) follow its record.</para>
    /// <para>A header with a refused operand (<paramref name="headerRefused"/>) admits a record nobody can name, and a record whose level-number is
    /// refused is not the one the header or the program names: SR4 finds neither wrong.</para>
    /// <para>SR5 bars a function's formal parameters as receivers; its RETURNING item is not a formal parameter.</para></summary>
    internal void SealLinkageRules(IReadOnlyList<DataItem> roots, IReadOnlyList<DataItem> formalItems,
        DataItem? returning, bool function, bool headerRefused)
    {
        bool Satisfied(DataItem root) =>
            root.IsBased || ReferenceEquals(root, returning) || formalItems.Any(f => ReferenceEquals(f, root));
        foreach (var root in roots)
        {
            // c): a REDEFINES whose object is a)-satisfying. The object is the original entry (§2023:13.18.44.3 SR11 refuses
            // a redefinition of a redefinition), so one step reaches it.
            bool viaObject = LinkageNames.RedefinedAmong(root, roots) is { } original && Satisfied(original);
            if (!Satisfied(root) && !viaObject && !headerRefused && !root.LevelRefused) _unreferenceableLinkageRoots.Add(root);
        }
        if (function)
            foreach (var formal in formalItems) _functionFormals.Add(formal);
    }

    /// <summary>Whether this source element has a LINKAGE record the procedure division may not reference: the one count
    /// test a screen asks before it walks an operand.</summary>
    internal bool HasUnreferenceableLinkage => _unreferenceableLinkageRoots.Count != 0;

    /// <summary>The record of a LINKAGE item the procedure division may not reference (ISO §2023:13.7.3 SR4), or null when
    /// the reference is permitted, or the item is no linkage item of this source element (a GLOBAL linkage item a
    /// contained program inherits is reached through §2023:13.18.27.4 GR2, not through this rule).</summary>
    internal DataItem? UnreferenceableLinkageRecord(DataItem item) =>
        _unreferenceableLinkageRoots.Count != 0 && _unreferenceableLinkageRoots.Contains(item.Root) ? item.Root : null;

    /// <summary>True when <paramref name="item"/> is a FUNCTION formal parameter, the operand SR5 forbids as a receiver
    /// (whatever its reference form: whole, or a reference-modified part). An item subordinate to a group parameter is
    /// not "a formal parameter of a function": the same clause's SR4 b) says "subordinate to an operand of the USING
    /// phrase" when it means one, and SR5 does not.</summary>
    internal bool IsFunctionFormal(DataItem item) =>
        _functionFormals.Count != 0 && _functionFormals.Contains(item);

    /// <summary>
    /// Collect the roots whose EXTERNAL / GLOBAL clause the clause-placement screen admitted
    /// (<see cref="DataItem.Written"/>, ISO §2023:13.18.22.3 SR1,
    /// §2023:13.18.27.3 SR1b, §2023:13.16.3 SR5-SR7) and re-base each EXTERNAL record onto a run-unit <c>ExternalTable</c>
    /// cell. Runs as a bind pass (<c>CallBindExternalAndGlobalPass</c>),
    /// after REDEFINES classification, so an EXTERNAL record that is also a redefines anchor folds its whole
    /// class onto the shared backing. The mechanism is the existing Tier-B string-canonical machinery: the
    /// backing becomes a <c>ref</c>-property over the external cell, every member an (offset,width) window,
    /// one storage copy per name per run unit (§2023:8.6.7), not reset by CANCEL (§2023:14.9.5.4 GR8). FD-level EXTERNAL
    /// joins here too: the FD's record area is EXTERNAL record data (ISO §2023:13.18.22.4 GR4b, one record area per
    /// run unit, shared by every program describing the file), re-based through the same mechanism with the cell
    /// keyed by the file's externalized name (GR5, so two programs' differently-named records over one EXTERNAL
    /// FD still share the one area; IC227A). The records of a GLOBAL FD are collected into
    /// <see cref="GlobalRoots"/> here, and <c>InheritStep</c> gives contained units the file-names and records
    /// (§2023:13.18.27.4 GR1 makes the file-name and record-names global names).
    /// </summary>
    internal void CallBindExternalAndGlobal(Core.ProgramUnitContext program)
    {
        // READ from the bound items, never from the parse tree. The clause-placement
        // screen (EntryClausePlacement) has already admitted or refused every EXTERNAL / GLOBAL clause at
        // its entry, level 1 (§2023:13.16.3 SR6, §2023:13.18.22.3 SR1, §2023:13.18.27.3 SR1b), the data-name format (SR7), the
        // section (EXTERNAL: working-storage only), and EXTERNAL×REDEFINES/BASED (SR5), and only an admitted
        // clause is in the written entry, so the rule is not re-derived here from the parse tree.
        // The population is every residence SR1 b) admits: working-storage, local-storage, linkage and file.
        foreach (var item in data.State.Forest.WorkingStorageRoots.Concat(data.State.Forest.LocalStorageRoots).Concat(_roots)
                     .Concat(data.State.Files.Declared.SelectMany(f => f.Records)))
        {
            // A global name (§2023:8.4.6.2.2): the record's own GLOBAL clause, or its GLOBAL FD's, the record-names of a GLOBAL FD
            // are global names (§2023:13.18.27.4 GR1), so contained programs reach the owner's record area through the standard
            // containment bridges (GR2: container storage, contained visibility). The file-NAME half of the rule is the contained
            // unit's file lookup (FileNames.InheritFiles).
            if (item.IsGlobalName && !_globalRoots.Contains(item)) _globalRoots.Add(item);
            if (!item.Writes(DataClauseKind.External)) continue;
            // §2023:13.16.3 SR5 makes this unreachable (the screen refuses EXTERNAL beside REDEFINES), and it must stay
            // unreachable: re-basing a redefinER re-homes its whole class (the anchor included) onto the cell.
            if (item.RedefinesTargetName is not null)
                throw new InvalidOperationException(
                    $"EXTERNAL record '{item.DisplayName}' also redefines '{item.RedefinesTargetDisplayName}' — the §2023:13.16.3 SR5 "
                    + "clause-placement screen should have refused its EXTERNAL clause (EntryClausePlacement)");
            CallMakeExternal(item);
        }

        // Records EXTERNAL BY TYPE (ISO §2023:13.18.22.4 GR3): a record whose TYPE clause names an
        // EXTERNAL type declaration is itself external "subject to the same rules", ExpandType marked it
        // (the record's own entry carries no EXTERNAL clause, so the loop above cannot see it).
        // Re-based through the same cell mechanism, keyed by the record's own name (GR5). An entry that also
        // carries its own EXTERNAL clause was already re-based by the loop above: skip the double registration.
        // One claimant per record: a record of an EXTERNAL FD is claimed by the FD arm below, its area is
        // keyed by the FILE's externalized name (GR4b/GR5), so a record that is also external by its type
        // (`FD F IS EXTERNAL. 01 R TYPE TG.` with `TG IS TYPEDEF STRONG EXTERNAL`) must not take a second cell and backing
        // under its own name: both declared `_scell_R` / `_redef_R` (CS0102).
        foreach (var item in data.State.Forest.Roots)
            if (item is { ExternalFromType: true, CobolName: not null } && !item.Writes(DataClauseKind.External) && item.RecordOfFile is not { IsExternal: true })
                CallMakeExternal(item);

        // EXTERNAL FDs: the record area is run-unit storage keyed by the externalized FILE name (§2023:13.18.22.4
        // GR4 b) / GR5, the records of every describer alias it). The records' own agreement across describers is asked record by
        // record, by each record's name (ExternalRecordDescription.DescribedBy).
        // The whole AREA, both halves (determination D-FRA). The CHARACTER half, every record
        // with a window, already one implicit-redefinition class (LinkImplicitRecordArea), is one cell keyed
        // "FD::<name>", re-based through its anchor. Each out-of-line record (RecordLayout.IsOutOfLineRecord, a
        // dynamic-length record, a variable-length group, a pointer-class record) is not part of that class, so it
        // gets a cell of its own, keyed "FD::<name>#<k>" by its ordinal k among the file's out-of-line records in
        // declaration order: the key a describer can compute from its own FD (GR5 externalizes the FILE name, never
        // a record name, two describers name their records as they like, IC227A), and the cell carries the
        // record's content and its dynamic-length items (StorageCell.DynAt) or its pointer value (SlotAt), so GR4 b)'s
        // "the data contained in all record description entries" is one copy per run unit. The character half alone would
        // split the area in two.
        foreach (var file in data.State.Files.Declared)
            if (file is { IsExternal: true, ExternalName: not null } && file.Records.Count > 0)
            {
                // The area is as large as the largest record the RECORD clause states, which every describer's clause states alike
                // (§2023:13.4.5.4 GR2d), and not as this element's own records: an element that describes R1 of 10 bytes under
                // RECORD VARYING FROM 1 TO 100 may create the cell another element's R2 of 100 bytes lies in.
                if (file.CharacterAnchor is { } anchor) CallMakeExternal(anchor, file.ExternalAreaName(anchor), file.RecordClause?.Upper ?? 0);
                foreach (var record in file.Records.Where(RecordLayout.IsOutOfLineRecord))
                    CallMakeExternal(record, file.ExternalAreaName(record));
            }

        CheckExternalizedNameUniqueness();
    }

    /// <summary>ISO §2023:13.18.22.3 syntax rule 2: <i>"In the same source element, the externalized name of the
    /// subject of the entry that includes the EXTERNAL clause shall not be the same as the externalized name of
    /// any other entry that includes the EXTERNAL clause."</i>
    /// <para>The rule can only be broken through the <c>AS literal-1</c> phrase:
    /// without it every externalized name is §2023:13.18.22.4 GR5's default (the subject's own data-name or
    /// file-name) and two entries in one source element cannot share one of those (§2023:8.4.2.2 already rejects
    /// the duplicate declaration). With the phrase, two entries can name one cell, and the consequence is
    /// not a diagnostic-quality one: the run-unit <c>ExternalTable</c> keys by exactly this name, so two
    /// differently-shaped records would silently alias one another's storage, a wrong answer, not a
    /// rejection. That is why this is screened rather than assumed.</para>
    /// <para>The population is the entries GR5 gives an externalized name to: file connectors and records.
    /// A level-1 TYPE declaration may also carry the EXTERNAL clause (SR1), but GR5 names only "the file
    /// connector or record", and GR3 externalizes the records that REFERENCE such a type under their own
    /// names, so a type declaration's literal-1 has no externalized name to collide with.</para>
    /// <para>The comparison is the run-unit store's: case-insensitive. The default externalized name
    /// is the subject's data-name (§2023:13.18.22.4 GR5), and a data-name's case never matters (§2023:8.3.2), so
    /// <c>ExternalTable</c> keys its cells and describers with <see cref="CobolNames.Comparer"/>, that
    /// is what makes <c>01 XV EXTERNAL</c> in one program and <c>01 Xv EXTERNAL</c> in another one record. The
    /// uniqueness screen this method is protects exactly that store, so it must ask the same question: an
    /// ordinal comparison would let <c>EXTERNAL</c> and <c>EXTERNAL AS "a"</c> pass the screen and then
    /// silently alias one cell of the first-created width. §2023:8.3.2.2 2) leaves the formation of an externalized name
    /// to the implementor, which makes one comparison a choice, and the store's is the one that decides what aliases.</para>
    /// </summary>
    private void CheckExternalizedNameUniqueness()
    {
        // Almost every source element declares no EXTERNAL subject at all; this pass runs once per unit,
        // so it costs nothing when there is nothing to compare.
        if (_externalBackings.Count == 0 && !data.State.Files.Declared.Any(f => f.IsExternal)) return;
        var seen = new Dictionary<string, string>(CobolNames.Comparer);   // the ExternalTable's own comparer
        void Claim(string externalized, string where, DiagnosticCursor at)
        {
            if (seen.TryGetValue(externalized, out var prior))
            {
                using var _ = data.Edition.At(at);   // an unset cursor leaves the current position standing
                data.Edition.Error(DiagnosticArms.ExternalizedNameNotUnique.ExternalizedNameAlreadyExternalizedNameSource, where,
                    externalized, prior);
                return;
            }
            seen[externalized] = where;
        }

        foreach (var subject in ExternalizedSubjects())
            Claim(subject.Name, subject.Spelling, subject.At);
    }

    /// <summary>The one list of this source element's externalized DATA-SIDE names: ISO §2023:8.3.2.2's list item 2,
    /// "data-names, file-names, and record-names of items described with the EXTERNAL attribute".
    /// Each subject is a file connector or a record that §2023:13.18.22.4 GR5 gives an externalized name: the AS literal
    /// when the entry writes one, else the entry's own name, in the one case-insensitive spelling the run-unit
    /// <c>ExternalTable</c> keys by. The FD-record cells (<see cref="FileRegistryKey.ExternalRecordAreaPrefix"/> keys) are the FILE's name, never a name of their
    /// own, so they are not subjects. Two consumers read it and no one else builds the population: the
    /// in-element uniqueness screen above (§2023:13.18.22.3 SR2) and the group-wide externalized-name namespace
    /// (<c>CompilationGroupRules.CheckDefinitionNameUniqueness</c>, §2023:8.3.2.2, "all instances of a given name that is
    /// externalized … shall identify the same kind of entity or item"), whose list item 1 already feeds it.</summary>
    internal IEnumerable<ExternalizedSubject> ExternalizedSubjects()
    {
        foreach (var file in data.State.Files.Declared)
            if (file is { IsExternal: true, ExternalName: { } extName })
                yield return new ExternalizedSubject(ExternalizedSubjectKind.File, extName, $"file '{file.DisplayName}'", file.DescriptionAt);
        foreach (var backing in _externalBackings)
            if (!backing.ExternalName.StartsWith(FileRegistryKey.ExternalRecordAreaPrefix, StringComparison.Ordinal))
                yield return new ExternalizedSubject(ExternalizedSubjectKind.DataItem, backing.ExternalName,
                    $"data item '{backing.Record.DisplayName}'", backing.Record.DeclaredAt);
    }

    /// <summary>Re-base one EXTERNAL record onto the run-unit external cell (see
    /// <see cref="CallBindExternalAndGlobal"/>). <paramref name="externalName"/> overrides the cell key (the
    /// FD-record case keys by the FILE's externalized name, §2023:13.18.22.4 GR5; a WS record keys by its own name).
    /// A record with a leaf the shared cell cannot carry is rejected loud, conformant-but-unimplemented.
    /// The cell carries every numeric leaf with a pinned byte form, national leaves, pointer-class leaves (in the
    /// cell's managed slots) and boolean leaves, USAGE BIT included, on the §2023:8.5.1.6.3 packing. The population
    /// is <see cref="RedefinesClassLayout.ByteWindowResidueOf"/>'s, never a second list.</summary>
    /// <param name="item">The record.</param>
    /// <param name="externalName">The cell's key when it is not the record's own externalized name.</param>
    /// <param name="areaWidth">The fewest bytes the cell holds, for an external file's area; the record's own width otherwise.</param>
    private void CallMakeExternal(DataItem item, string? externalName = null, int areaWidth = 0)
    {
        if (data.ForceStringCanonical(item, "EXTERNAL record") is not { } cls)
        {
            // Skipping silently would leave the record as ordinary storage, running the program without its
            // EXTERNAL sharing semantics. So it is loud at bind: the interpolated reason names the actual leaf.
            // A refused description in the record was reported at its entry.
            if (RecordTree.AreaHasRefusedDescription(item.Class?.Members ?? [item])) return;
            data.Edition.Error(DiagnosticArms.ExternalRecordNotCellBacked.ExternalRecordCannotCellBackedRecognized, item.DisplayName,
                item.Class?.RejectReason ?? "unsupported leaf");
            return;
        }
        // ISO §2023:13.18.22.4 GR5: the cell key is literal-1 when the entry's EXTERNAL clause writes
        // `AS literal-1`, and the record's own data-name otherwise, DataItem.ExternalizedRecordName, which asks the one
        // reading of GR5 (ExternalClauseName.Of). `externalName` overrides both, it is the
        // FD-record case, whose key is the FILE connector's externalized name (GR4b/GR5's first alternative), already
        // resolved at the FD entry by the same reading.
        _externalBackings.Add(new CallExternalBacking(
            cls.BackingClrName, cls.BackingCellClrName,
            externalName ?? item.ExternalizedRecordName(),
            Math.Max(cls.Width, areaWidth), item));
    }


    /// <summary>The one carrier-residency test of a USING formal, for a program, a function and a method:
    /// carrier-resident = per-access aliasing of the caller's storage through the formal's carrier.
    /// Available for an elementary
    /// fixed-point or character formal NOT overlaid by another linkage entry; a group formal (a different C# struct type
    /// than the caller's, every cross-program group is a category reinterpretation) and a redefined formal are AREA
    /// formals instead, laid over the argument's own storage cell (PtrBindBasedAndAddressables claims the class).
    /// <para>The elementary/group test is structural (no subordinate entries), not <c>IsElementary</c> alone: the
    /// program arm runs inside BindDeclarations, before UsageInheritancePass, and a level-01 that wrote a PICTURE-less
    /// usage (<c>01 L USAGE BINARY-SHORT. 05 LA.</c>) still carries the elementary profile bind synthesized for it
    /// until §2023:13.18.60.4 GR1 sheds it, so at this point an <c>IsElementary</c> verdict alone would be wrong for
    /// such a group.</para>
    /// <para>An addressed formal is not resident, one of varying length apart. ISO §2023:8.4.3.11.3 SR1 admits a linkage-section item
    /// as identifier-1 of ADDRESS OF, and §2023:8.4.3.11.4 GR1 makes the result "the address of identifier-1": an address
    /// the BASED machinery dereferences to a StorageCell, which a carrier accessor does not have; so an addressed formal
    /// is an AREA formal and its address is the argument's (§2023:14.2.3 GR8).</para>
    /// <para>Nor, with the same exception, is a formal the element passes on BY REFERENCE, whole or in part. What it is passed to may lay any description over it, and only a cell can hold them all: an
    /// argument that came BY CONTENT or BY VALUE has none, so the formal takes a cell of its own (§2023:14.2.3 GR9, GR10: the allocated record), and the formals of the next
    /// activation are laid over that.</para>
    /// <para>A formal of varying length has as many positions as its argument (§2023:13.18.2.4 GR1), so no cell can be made for it when it is declared: it stays with its
    /// carrier, whatever is done with it, and an address or a forward takes the area of its argument or of its record at run time (<c>TextViews.RecordArea</c>).</para></summary>
    internal static bool FormalIsCarrierResident(DataItem item, IEnumerable<DataItem> linkageRoots, SharedNames shared) =>
        item.Children.Count == 0 && item.IsElementary && item.Pic is { IsFloat: false }
        && (item.IsAnyLength || item.IsDynamicLength || !shared.Addresses(item) && !(shared.Passes(item) && DataBinder.CellCanCarry(item)))
        && !LinkageNames.IsRedefinedAmong(item, linkageRoots);

}
