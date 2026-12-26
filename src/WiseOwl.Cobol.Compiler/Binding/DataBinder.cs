// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using PhaseTimings = WiseOwl.Cobol.Frontend.Diagnostics.PhaseTimings;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Compiler.Binding.ReportSection;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

using WiseOwl.Cobol.Compiler.Oo;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// Builds the bound DATA DIVISION model (a forest of <see cref="DataItem"/> trees, one per 01/77 item) from the
/// parse tree, and indexes every named item for reference resolution. Pure syntactic/semantic analysis — no byte
/// layout; the .NET type IS the storage. (Slice scope: WORKING-STORAGE groups + elementary items with fixed
/// OCCURS recorded; FILE/LINKAGE/LOCAL-STORAGE, level-66/88, and REDEFINES follow in later slices.)
/// </summary>
public sealed partial class DataBinder(EditionContext? edition = null) : IPlaceFacts
{
    private int _fillerCounter;
    private int _uidCounter;

    /// <summary>Seed the unique-id counter so every unit of a multi-program compilation gets a disjoint
    /// <c>_T_n</c> / <c>_P_n</c> band — a nested program class would otherwise SHADOW its container's struct and
    /// profile names, silently re-typing inherited GLOBAL references (the emitter seeds one band per unit).</summary>
    internal void CallSeedUids(int start) => _uidCounter = start;

    /// <summary>The LINKAGE / EXTERNAL / GLOBAL binder of this source element (<see cref="LinkageBinder"/>):
    /// the linkage facts — roots, USING formals, RETURNING item, EXTERNAL backings, GLOBAL roots — and the
    /// writers of them. Created on first use, because it binds over this binder's forest.</summary>
    internal LinkageBinder Linkage => _linkage ??= new LinkageBinder(this);
    private LinkageBinder? _linkage;

    /// <summary>The VALUE-clause literal screen of this source element (<see cref="ValueLiteralScreen"/>, ISO
    /// §2023:13.18.63.3): the entry walk, the condition-name binder, the report section binder and the
    /// VALUE passes screen every VALUE literal through this one instance. Created on first use over <see cref="Edition"/>.</summary>
    internal ValueLiteralScreen ValueLiterals => _valueLiterals ??= new ValueLiteralScreen(Edition);
    private ValueLiteralScreen? _valueLiterals;

    /// <summary>The TYPE and SAME AS composition of this binder's forest (<see cref="TypeExpansion"/>, ISO §2023:13.18.57.1 and
    /// §2023:13.18.49.1): the type declarations completed as declarations and every subject composed from its
    /// source. Created on first use, because it composes over this binder's forest.</summary>
    internal TypeExpansion Expansion => _expansion ??= new TypeExpansion(this);
    private TypeExpansion? _expansion;

    /// <summary>The USAGE and SIGN inheritance of this binder's forest (<see cref="DescriptionInheritance"/>, ISO §2023:13.18.60.4
    /// GR1 and §2023:13.18.52.4 GR1): the usage and sign passes and the description completion drive it.</summary>
    internal DescriptionInheritance Inheritance => _inheritance ??= new DescriptionInheritance(this);
    private DescriptionInheritance? _inheritance;

    /// <summary>The user-defined word declaration funnel of this binder's source element (<see cref="UserWordDeclarations"/>,
    /// ISO §2023:8.3.2.2): every declaration of every type of user-defined word announces its word through it.
    /// Created on first use, because it declares into this binder's census and configuration.</summary>
    internal UserWordDeclarations Words => _words ??= new UserWordDeclarations(this);
    private UserWordDeclarations? _words;

    /// <summary>True when this binder binds a CONTAINED program unit (ISO §2023:13.18.2.3 SR2/SR3 — the ANY LENGTH
    /// placement rules differ per unit kind). Set by <c>UnitDataBinder.Bind</c> from the unit's Parent.</summary>
    public bool UnitIsContained { get; init; }

    /// <summary>The unit is a program definition that contains program definitions (ISO §2023:12.3.7.3 SR4).</summary>
    public bool UnitContainsPrograms { get; init; }

    /// <summary>True when this binder binds a FUNCTION-ID unit (ISO §2023:13.18.2.3 SR2/SR4). Set by
    /// <c>UnitDataBinder.Bind</c> from <c>BoundUnit.IsFunction</c>.</summary>
    public bool UnitIsFunction { get; init; }

    /// <summary>The targeted-edition context (digit caps, bind-time rejection diagnostics). Defaults to the
    /// latest edition for direct test construction; <c>CompilerDriver</c> always supplies the CLI's
    /// <c>--std</c>.</summary>
    public EditionContext Edition { get; } = edition ?? new EditionContext(2023);

    /// <summary>The group's compile-time <c>&gt;&gt;REF-MOD-ZERO-LENGTH</c> resolution (ISO §2023:7.3.23) — queried by
    /// <see cref="ReferenceResolver"/> when it builds a reference-modification Place, to set
    /// <c>RefModPlace.AllowZeroLength</c> from the directive fold at the ref-mod's source line (§2023:8.4.3.3.4 GR5c).
    /// Defaults to <see cref="OnOffDirectiveState.Empty"/> (the OFF default) for direct test construction.</summary>
    public OnOffDirectiveState RefModZeroLength { get; init; } = OnOffDirectiveState.Empty;

    /// <summary>The group's <c>&gt;&gt;COBOL-WORDS</c> override (ISO §2023:7.3.10) — the intrinsic binder resolves a
    /// function-name synonym / removal (EQUATE/UNDEFINE/SUBSTITUTE of an intrinsic-function-name) through it.
    /// Defaults to <see cref="Editions.CobolWordsMap.Empty"/> (no directive) for direct test construction.</summary>
    public Editions.CobolWordsMap CobolWords { get; init; } = Editions.CobolWordsMap.Empty;

    /// <summary>The post-lex token decisions the tree was parsed under (<see cref="BindSession.Retypes"/>)
    /// — every fragment re-parse applies them. <c>None</c> for direct test construction.</summary>
    public Frontend.Parsing.TokenRetypes Retypes { get; init; } = Frontend.Parsing.TokenRetypes.None;

    /// <summary>The group's <c>&gt;&gt;LEAP-SECOND</c> state (ISO §2023:7.3.17) — the intrinsic renderer
    /// passes it to every §2023:15.3 date/time runtime function that reads a seconds subfield or a standard numeric
    /// time form (SECONDS-FROM-FORMATTED-TIME, TEST-FORMATTED-DATETIME, INTEGER-OF-FORMATTED-DATE, FORMATTED-TIME,
    /// FORMATTED-DATETIME, COMBINED-DATETIME).</summary>
    public bool LeapSecond { get; init; }

    /// <summary>The <c>&gt;&gt;DEFINE</c> compilation-variable table the element's text reads (ISO §2023:7.3.11.4 GR1) — a
    /// constant entry's FROM phrase reads it where the entry stands (<c>BindConstantFrom</c>). None for direct test
    /// construction and for a group with no DEFINE.</summary>
    internal CompilationVariableScope CompilationVariables { get; init; } = CompilationVariableScope.None;

    /// <summary>True when this binder binds a RECURSIVE-and-not-INITIAL PROGRAM unit or a FUNCTION unit
    /// (functions "are always recursive", ISO §2023:8.6.6 :8821 / §2023:9.4 :12529), contained programs or not — the
    /// unit whose WORKING-STORAGE and FILE SECTION emit STATIC (set once by <c>UnitDataBinder.Bind</c>,
    /// init-only). The same flag scopes the unit's internal FILE CONNECTORS to the run unit: ONE registration,
    /// LAST-USED across activations (§2023:14.6.2.3.2 action 3 returns them to no open mode only on the initial-state
    /// cases 1–3; §2023:14.6.2.3.3 keeps them last-used otherwise) — a per-INSTANCE flag would re-run registration on every
    /// fresh RECURSIVE activation and <c>FileRegistry.Register</c> would silently REPLACE the live connector (the
    /// depth-2 WRITE would answer '42'). A containee reaches this unit's static members through the
    /// class name, never an instance (<c>BoundUnit.AnchorOf</c>).
    /// <para><b>The §-derivation this flag realizes</b> (storage class × unit kind → copy semantics):
    /// §2023:13.5.4 GR1 — WS of "a program that does not have the initial attribute, a function, a factory, or an
    /// object" is STATIC data; §2023:14.6.2.3.3 — "Static and external data are the only data that are in the
    /// last-used state", so a recursive unit's WS is ONE copy shared across ALL concurrent and successive
    /// activations, placed in initial state only per the §2023:14.6.2.3.2 triggers (first activation in the run
    /// unit; first activation after an activation of an INITIAL container; first activation after CANCEL).
    /// §2023:13.6.4 GR1 — LOCAL-STORAGE is AUTOMATIC data → §2023:14.6.2.3.2 "Automatic data and initial data is placed
    /// in the initial state every time the … program … is activated" (a separate copy per activation).
    /// LINKAGE formals are the activator's storage (§2023:13.7.1), per-activation by construction; EXTERNAL data is
    /// run-unit storage on the ExternalStore (§2023:8.6.7, last-used per §2023:14.6.2.3.3), never per-class static.
    /// An INITIAL program's WS is INITIAL data (§2023:13.5.4 GR2) → per-activation initial state, so the flag keys
    /// on Recursive AND NOT Initial (the two attributes are mutually exclusive anyway, §2023:11.10.3 SR5–6).
    /// A NON-recursive NON-initial program's WS is equally static data, but such a program can never be
    /// concurrently active (§2023:8.6.6 :8823) — the registry's cached singleton instance realizes its last-used
    /// state without statics, byte-identically to the pre-slice emission.</para></summary>
    public bool UnitStaticWs { get; init; }

    /// <summary>Whether the source element carries the RECURSIVE attribute (§2023:11.10) — §2023:12.4.6.3.3 SR5's antecedent (a
    /// function is always recursive, §2023:8.6.6, and is asked through <see cref="UnitIsFunction"/>).</summary>
    public bool UnitIsRecursive { get; init; }

    /// <summary>⛔ THE ONE PRODUCER OF WHAT THIS ELEMENT'S DATA BINDING HANDS A BACKEND (<see cref="DataBindResult"/>;
    /// docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1), step 11): called by <c>CompilationGroupBinder.Bind</c>
    /// once the group tail has run, when every slice is frozen — the two late doors of the procedure binders
    /// (<see cref="ForestSlice.AddTemporaryRoot"/>, <see cref="StorageTierSlice.ClaimTemporaryCell"/>) included — and every
    /// fact set complete. A fact a backend needs is copied or answered here, never read back from the binder.
    /// <para>The static-reset condition, the ONE condition for both EMITTING <c>__ResetStatics</c> and REGISTERING it as the
    /// unit's initial-state hook: static storage exists, or the unit-scoped file-registration flag does — the
    /// flag must return to false on the §2023:14.6.2.3.2 initial-state cases so a run-unit re-run and a post-CANCEL activation
    /// re-register their connectors — or a <see cref="UnitStaticWs"/> unit declares a screen record, whose attribute settings are
    /// static items (§2023:8.6.4), which the same cases set as their screen description entry specifies. The static channel is populated for one kind of storage — a <see cref="UnitStaticWs"/>
    /// unit's WORKING-STORAGE (<see cref="RouteStaticUnitStoragePass.Run"/>) — so a non-empty channel IS the condition, with no
    /// unit-kind conjunct (a METHOD owns no WORKING-STORAGE at any edition, §2023:13.5.3 SR1).</para>
    /// <para>The declared CAPACITY registers: the element's own (an inherited register's profile is its container's, whose
    /// class the contained class is nested in) and its methods' (the method's own scope holds the NAME,
    /// the method's own register table, <c>MethodTier</c>; the class still emits the profile, as it does for the
    /// method's other numeric items).</para></summary>
    internal DataBindResult Result() =>
        new()
        {
            Configuration = State.Configuration.Facts(Symbols.Prototypes.ProgramSpecifierExternalizedNames()),
            Forest = State.Forest,
            Files = State.Files,
            Communication = State.Communication,
            StorageTier = State.StorageTier,
            Reports = State.Reports,
            Screens = State.Screens,
            UnitChecking = State.UnitChecking,
            Linkage = new LinkageFacts(Linkage.Roots, Linkage.Formals, Linkage.Returning, Linkage.SuppressedRootFields,
                Linkage.ExternalBackings),
            RangeCollations = [.. State.RangeCollations.OrderBy(c => c.Id.Ordinal)],
            ApplyCommit = ApplyCommit.Clause,
            DialectLevel = Edition.DialectLevel,
            SignEncoding = Edition.SignEncoding,
            NumericDisplay = Edition.NumericDisplay,
            LeapSecond = LeapSecond,
            UnitStaticWs = UnitStaticWs,
            EmitsStaticReset = State.StorageTier.HasStaticMembers || (UnitStaticWs && (State.Files.Declared.Count > 0 || State.Screens.Declared.Count > 0)),
            DeclaredCapacityRegisterTables = [.. Symbols.CapacityRegisters.DeclaredCapacityRegisterTables],
            CellLifetimes = CellLifetimes(),
        };

    /// <summary>Declare the index-names of <paramref name="item"/>'s INDEXED BY phrase in the scope that owns its record —
    /// the method overlay for a METHOD's item (<see cref="NameScopeOf"/>; §2023:11.7.4 GR5 privacy, a post-build TYPE copy
    /// included), else this unit — each with its OWN
    /// cell, named off the table's session-unique <see cref="DataItem.Uid"/> so it can never collide with a
    /// container's bridged cell or with a sibling declaration of the same spelling. Called from
    /// <see cref="RegisterName"/>, the one funnel every referenceable item (a TYPE clone included) passes through,
    /// so a copied table can never share its original's cell.</summary>
    private void RegisterIndexes(DataItem item)
    {
        for (int k = 0; k < item.IndexNames.Count; k++)
        {
            var decl = new IndexDeclaration(item.IndexNames[k], item, $"_IX_{item.Uid}" + (k == 0 ? "" : $"_{k}"))
            {
                WrittenName = k < item.IndexNamesWritten.Count ? item.IndexNamesWritten[k] : null,
            };
            item.Indexes.Add(decl);
            Symbols.Indexes.DeclareIndex(decl, NameScopeOf(item));
        }
    }

    /// <summary>⛔ THE ONE POINT A CONTAINER'S GLOBAL DATA NAMES BECOME VISIBLE to this unit (ISO §2023:13.18.27.4 GR1/GR2),
    /// beside <see cref="ReportSectionBinder.InheritContainerReports"/>: the end of <see cref="BindDeclarations"/> — after this unit's own
    /// names are declared, so a name it declares hides the container's (§2023:8.4.6.2.1 GR3), and BEFORE
    /// <see cref="BindResolve"/>, so every clause of this unit's own data division that names a data item (FILE
    /// STATUS, RECORD / RELATIVE KEY, OCCURS … DEPENDING ON, ASSIGN … USING) finds the container's GLOBAL item.
    /// Inheriting after the whole <c>Bind</c> would tell a programmer that a name the container declares GLOBAL "is not
    /// defined" (the data-item twin of the report case). ⛔ ONE EARLIER CALLER: a constant entry, which binds DURING the section
    /// walk because a PICTURE or OCCURS clause reads its value, may measure a container's GLOBAL item (§2023:8.4.6.2.1 p2: "A global
    /// name may be referenced ... in any source elements that are directly or indirectly contained within that source element";
    /// §2023:13.10.4 GR6), and asks for the inheritance AHEAD (<see cref="InheritContainerGlobalDataAhead"/>) once its operand names
    /// no entry this element declares, written or still to come (kb/Work PB7498). The containers' items are then in the table
    /// before this unit's later entries; the §2023:8.4.6.2.1 GR3 hide is by declaring depth at reference time
    /// (<see cref="DataNames.NearestDeclaring{T}"/>), so the order changes no reference's verdict. Inherited once.</summary>
    private void InheritContainerGlobalData()
    {
        if (_containerGlobalDataInherited) return;
        _containerGlobalDataInherited = true;
        foreach (var (root, depth) in State.Inherited.DataRoots)
            InheritGlobalSubtree(root, depth);
    }

    private bool _containerGlobalDataInherited;

    /// <summary>The containers' GLOBAL data made visible now, ahead of the end of the declaration half
    /// (<see cref="InheritContainerGlobalData"/>), for a constant entry's operand that names no entry of this element. True when
    /// this call made new names visible, so the caller's lookup is worth asking again.</summary>
    internal bool InheritContainerGlobalDataAhead()
    {
        if (_containerGlobalDataInherited || State.Inherited.DataRoots.Count == 0) return false;
        InheritContainerGlobalData();
        return true;
    }

    /// <summary>Make one container GLOBAL root's whole subtree visible here, <paramref name="depth"/> containment
    /// levels out (ISO §2023:13.18.27.4 GR2 — "may reference that name without describing it again"): every data-name
    /// (§2023:8.4.6.2.2: "All data-names and screen-names subordinate to a global name are global names"), every
    /// condition-name associated with one ("All condition-names associated with a global name are global names"),
    /// every level-66 RENAMES of the record, and — by §2023:8.4.6.2.3, "the scope of an index-name is identical to that
    /// of the data-name that names the table" — every index-name, and every named OCCURS DYNAMIC
    /// CAPACITY register, which §2023:13.18.38.3 SR30 treats "as though implicitly defined at the same level as the entry
    /// containing the OCCURS clause" — subordinate to the global record, so a global name. ⛔ THESE
    /// ARE EVERY NAME CLASS A DATA DESCRIPTION ENTRY DECLARES, and the list is
    /// total: a name index this binder gains is inherited here or excluded there with its reason. Each item carries its depth, so
    /// a nearer declaration of the same spelling wins by §2023:8.4.6.2.1 GR3 at REFERENCE time
    /// (<see cref="DataNames.NearestDeclaring{T}"/>), not by being left out here. Called nearest container
    /// first, after this unit's own names are declared (the end of <see cref="BindDeclarations"/>), so each
    /// ByName list stays in nearest-first order. The cells stay the container's: this unit reaches them through the GLOBAL bridge
    /// (<see cref="LinkageBinder.GlobalBridgesOf"/>) and never emits them.</summary>
    private void InheritGlobalSubtree(DataItem item, int depth)
    {
        Symbols.InheritGlobalItem(item, depth);
        foreach (var child in item.Children) InheritGlobalSubtree(child, depth);
        foreach (var ren in item.Renames66) InheritGlobalSubtree(ren, depth);
    }

    /// <summary>The REPORT SECTION's binder (<see cref="ReportSectionBinder"/>): binds the RD entries into
    /// <see cref="DataBindState.Reports"/>.</summary>
    internal ReportSectionBinder ReportSection => field ??= new(this, State.Reports);

    /// <summary>The report-item refusal (ISO §2023:13.8.6.2.3, §2023:13.15.3 SR7) every other section's name lookup and the
    /// procedure division ask (<see cref="ReportItemReferences"/>).</summary>
    internal ReportItemReferences ReportReferences => field ??= new(this, State.Reports);

    /// <summary>The REPORT SECTION's resolve phase (<see cref="ReportResolver"/>), which <c>ResolveReportsPass</c> runs once the
    /// data division is built.</summary>
    internal ReportResolver ReportResolution => field ??= new(this, State.Reports);

    /// <summary>The binder of data description entries (<see cref="DataEntryBinder"/>), and the parts it is made of: one rule set or reader per
    /// clause group, which the report and screen sections and the FILE-CONTROL entries ask of the clauses they share.</summary>
    internal DataEntryBinder DataEntries => field ??= new(this);
    internal EntryLevelRules EntryLevels => field ??= new(this);
    internal EntryClausePlacement EntryPlacement => field ??= new(this);
    internal UsageClauseRules UsageClauses => field ??= new(this);
    internal LengthClauseRules LengthClauses => field ??= new(this);
    internal PictureClauseReader PictureClauses => field ??= new(this);
    internal ValueClauseReader ValueClauses => field ??= new(this);
    internal ValueOperandReader ValueOperands => field ??= new(this);
    internal ConditionNameEntryBinder ConditionNameEntries => field ??= new(this);
    internal ConditionValueRules ConditionValues => field ??= new(this);
    internal RenamesEntryBinder RenamesEntries => field ??= new(this);

    /// <summary>The data-name-n operands of the DATA and ENVIRONMENT DIVISION clauses, and the table occurrences they name.</summary>
    internal DataNameOperands DataNameOperands => field ??= new(this);
    internal DataNameOccurrences DataNameOccurrences => field ??= new(this);

    /// <summary>The walks over this element's bound items, and the verdict on a reference that names more than one.</summary>
    internal DataForests Forests => field ??= new(this);
    internal ReferenceUniqueness Uniqueness => field ??= new(this);

    /// <summary>The specifiers of the REPOSITORY paragraph.</summary>
    internal RepositorySpecifierBinder RepositorySpecifiers => field ??= new(this);

    /// <summary>The communication section (ISO/IEC 1989:2002 Annex A.1).</summary>
    internal CommunicationSectionBinder Communication => field ??= new(this);

    /// <summary>The unit's data-binding state (<see cref="DataBindState"/>;
    /// docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1)): its value slices and its four
    /// append-only fact sets. Every reader of those facts reads through it.</summary>
    public DataBindState State => field ??= new DataBindState();

    /// <summary>The state procedure binding keeps on this unit's binder (<see cref="ProcedureBindState"/>;
    /// DESIGN-architecture-review §8.3 (1)): the
    /// scoped OPTIONS override, the two statement-scoped drain queues and the two scope cursors. Never part of
    /// <see cref="State"/>.</summary>
    internal ProcedureBindState Procedure { get; } = new();

    /// <summary>The unit's CONSTANT-entry binder (<see cref="ConstantEntryBinder"/>; ISO §2023:13.10): its
    /// constant tables and the readers of a constant-name — the substitution lookup, the integer positions, the PICTURE
    /// repetition and the VALUE operand.</summary>
    internal ConstantEntryBinder Constants => field ??= new ConstantEntryBinder(this);

    /// <summary>The readers of an INTEGER constant-name where a format specifies an integer (<see cref="IntegerOperandConstants"/>;
    /// ISO §2023:13.10.3 SR2): every <c>integer-n</c> position, the LINAGE operand and the PICTURE repetition.</summary>
    internal IntegerOperandConstants IntegerOperands => field ??= new IntegerOperandConstants(Edition, Symbols);

    /// <summary>What a constant's length phrase, or a TYPE-typed formal, demands ahead of the walk and the pipeline
    /// (<see cref="DescriptionDemand"/>): the records bound out of source order, the open
    /// descriptions, the pending table bounds and the subtrees completed ahead.</summary>
    internal DescriptionDemand Demand => field ??= new DescriptionDemand(this);

    /// <summary><see cref="IPlaceFacts"/>: the BIND-TIME image-storage query: true when
    /// <paramref name="item"/> is already known - at THIS point of binding - to store its character image. It reads the
    /// ONE fact set, <see cref="DataBindState.ImageForcedItems"/>, through its mid-bind view (<see cref="IReadsEarly{T}"/>),
    /// so a fact an earlier statement's bind recorded is visible to a later statement's and one recorded later is not.
    /// Post-bind consumers read <see cref="DataItem.StoreAsImage"/> (the Storage projection) instead.</summary>
    public bool IsImageBackedEarly(DataItem item) => State.ImageForcedItems.RecordedSoFar(item);

    /// <summary><see cref="IPlaceFacts"/>: whether the compilation group can enable EC-BOUND-ODO at all - the unit's checking
    /// slice (<see cref="CheckingReach.OdoReference"/>, written once by <see cref="CheckingFold"/>).</summary>
    public bool OdoReferenceChecking => State.UnitChecking.Reach.OdoReference;

    /// <summary>Whether checking can be enabled here for a condition an operand's bounds set (<see cref="CheckingReach.OperandBounds"/>).</summary>
    public bool OperandBoundsChecking => Reach.OperandBounds;

    /// <summary>Whether checking can be enabled here for a condition of a function's evaluation (<see cref="CheckingReach.Function"/>).</summary>
    public bool FunctionChecking => Reach.Function;

    /// <summary>Whether checking can be enabled here for a condition of an operand's evaluation (<see cref="CheckingReach.Operand"/>).</summary>
    public bool OperandChecking => Reach.Operand;

    /// <summary>Whether checking can be enabled here for the condition of a content with no one-byte image (<see cref="CheckingReach.DataConversion"/>).</summary>
    public bool DataConversionChecking => Reach.DataConversion;

    /// <summary>What checking can be enabled for where the binder stands: at the statement being bound (<see cref="ProcedureBindState.StatementReach"/>), and anywhere in
    /// the group for a clause, whose evaluating statement is not known here.</summary>
    private CheckingReach Reach => Procedure.StatementReach.Over(State.UnitChecking.Reach);

    /// <summary><see cref="IPlaceFacts"/>: the place of the non-repeating sum counter whose register <paramref name="item"/>
    /// is. A register is a level-49 item with no parent (<c>ReportOperandBinder.SumFamilyOf</c>), which no
    /// written entry is, so every other item is answered by that test alone.</summary>
    public ReportSumCounterPlace? SumCounterPlaceOf(DataItem item) =>
        SumCounterReportOf(item) is ({ } report, { } family)
            ? new ReportSumCounterPlace(report.CsIndex, family.BaseId, item, State.Reports.Depth(report))
            : null;

    /// <summary>The report and sum family whose register <paramref name="item"/> is, or null: the one lookup
    /// <see cref="SumCounterPlaceOf"/> and the OCCURS DEPENDING ON attribute rules (a counter of a GLOBAL report is a global
    /// name, §2023:13.18.27.4 GR1) read.</summary>
    internal (ReportModel Report, ReportSumFamily Family)? SumCounterReportOf(DataItem item)
    {
        if (item is not { Level: 49, Parent: null }) return null;
        // Every report this unit can name (ReportScope.Visible): a nested program's COBOL-85 clause may name its container's
        // GLOBAL counter, whose place renders through the __outer chain Depth measures.
        foreach (var report in State.Reports.Visible)
            foreach (var family in report.SumFamilies)
                if (ReferenceEquals(family.Register, item)) return (report, family);
        return null;
    }

    /// <summary>The compilation group's pass-1 class symbol table (OO deep-dive D1) — set by the run-unit
    /// emitter BEFORE <see cref="Bind"/> so a typed <c>USAGE OBJECT REFERENCE class-name</c> validates its
    /// declared class (§2023:13.18.60.4) against classes defined anywhere in the group. Null only in unit-test
    /// direct construction, which then behaves as an empty group (every typed reference is unknown-class).</summary>
    public OoClassTable? OoClasses { get; set; }

    /// <summary>The compilation group's per-source-element tier (<see cref="SourceElementScopes"/>: the entry store, the §2023:8.3.2.2
    /// censuses), seeded by <c>BindSession.NewDataBinder</c>. Null only for a binder outside every compilation group (a unit test's,
    /// a TYPE expansion's, the parameter-name screen of <c>OoExpansion</c>), which is a group of its own.</summary>
    internal SourceElementScopes? Elements { get; set; }

    /// <summary>The group's parse trees behind the report descriptions and VARYING counters (<see cref="SourceElementScopes.ClauseSyntax"/>).</summary>
    internal ClauseSyntax ClauseSyntax => field ??= Elements?.ClauseSyntax ?? new ClauseSyntax();

    /// <summary>The group's §2023:12.3.8.3 SR6 / SR9 / SR16 REPOSITORY specifier answers (<see cref="RepositorySpecifierAnswers"/>),
    /// seeded by <c>BindSession.NewDataBinder</c>; null for a binder outside every compilation group, which asks none.</summary>
    internal RepositorySpecifierAnswers? RepositoryAnswers { get; set; }

    /// <summary>The unit's OO role, set ONCE by <c>Oo/OoDriver</c> when it makes the binder of a class's OBJECT or FACTORY half or
    /// of an interface (init-only, so a mid-bind mutation cannot compile); null for a program or a function unit.
    /// Read through <see cref="Oo"/>.</summary>
    internal OoUnitRole? OoRole { get; init; }

    /// <summary>THE OO half of this binder (<see cref="OoDataBinder"/>): the class unit's method data, PROPERTY
    /// accessors, object-reference descriptions and per-method name scopes, with the OO state of this binder's forest.</summary>
    internal OoDataBinder Oo => field ??= new OoDataBinder(this, OoRole);

    /// <summary>The compiler-synthesized temporaries of this binder's forest (<see cref="CompilerTemps"/>).</summary>
    internal CompilerTemps Temps => field ??= new CompilerTemps(this);

    /// <summary>The uid the next item takes (<see cref="TakeUid"/> advances it): the compiler temporaries spell it into their names.</summary>
    internal int NextUid => _uidCounter;

    /// <summary>Take the next uid of this binder's band (StructName / ProfileName ride on it): the ONE advancing counter for every item this binder creates, a report's page counter and a sum counter's register included.</summary>
    internal int TakeUid() => _uidCounter++;

    /// <summary>Take the next ordinal of this binder's FILLER names (<c>_filler{n}</c>): the ONE advancing counter for every unnamed item the entry walk and the FILE SECTION's implied record create.</summary>
    internal int TakeFillerOrdinal() => _fillerCounter++;

    /// <summary>The class-level C# member names of this binder's roots (<see cref="DataEntryBinder.BindEntries"/> allocates a root's name in it).</summary>
    internal CsNameScope RootNames => _rootNames;

    /// <summary>THE scope-aware name resolver of this binder's forest (P6 Step 7 — <see cref="SymbolTable"/>
    /// collapses the former LookupData/LookupDataInScopeOf/TryGetVisibleIndexField/IndexFieldFor quadruple). One
    /// table per binder: COBOL name scopes are per-unit. A 7a wrapper over the live maps; builder-owned storage
    /// is P7.</summary>
    public SymbolTable Symbols => _symbols ??= new SymbolTable(this);
    private SymbolTable? _symbols;

    /// <summary>The ACTIVE lookup scope — the method a reference is made in (<see cref="OoDataBinder.CurrentMethodScope"/>: its
    /// statements or its data division), else program scope.</summary>
    internal Model.Scope ActiveScope => new(Oo.CurrentMethodScope);

    /// <summary>The lookup scope that OWNS <paramref name="anchorRoot"/> (M2-OO-1h): the owning METHOD's scope
    /// when the root — a record or a type declaration — is the method's (§2023:11.7.4 GR5), else program scope. The
    /// post-build passes (OdoResolve, ResolveRedefines, the TYPE and SAME AS expansion) resolve through this —
    /// <see cref="ProcedureBindState.ActiveMethodScope"/> is null there, which is exactly why <c>LookupDataInScopeOf</c> existed — and so
    /// does every NAME REGISTRATION of an item (<see cref="NameScopeOf"/>), at its bind or at a post-build copy.</summary>
    internal Model.Scope ScopeOf(DataItem anchorRoot) =>
        Oo.RootOwner.TryGetValue(anchorRoot, out var m) ? new Model.Scope(m.DataScope) : Model.Scope.Program;

    /// <summary>Resolve as the source element that declares <paramref name="item"/> does, until the returned scope is disposed: the
    /// active method scope (<see cref="ProcedureBindState.ActiveMethodScope"/>) becomes the method that owns the item's root
    /// (<see cref="ScopeOf"/>'s owner), or none for a program's, object's or factory's item. For a reference a data description entry wrote
    /// and the procedure phase resolves (the DEFAULT and DESTINATION operands): it names what its own
    /// element sees (§2023:11.7.4 GR5), whichever method's statement asks.</summary>
    internal Cursor<OoMethodDataScope?>.RestoreScope EnterScopeOf(DataItem item) =>
        Procedure.ActiveMethodScope.Enter(Oo.RootOwner.GetValueOrDefault(item.Root)?.DataScope);

    /// <summary>Resolve as a clause of <paramref name="subject"/>'s data description entry does, until the returned scope is disposed: in the
    /// element that declares the entry (<see cref="EnterScopeOf"/>), and with the groups above the subject as implicit qualifiers
    /// (§2023:8.4.2.2.1 SR5; <see cref="ProcedureBindState.ActiveClauseSubject"/>). For the operands, conditions and expressions of a clause the
    /// procedure phase binds (the validation-clauses). An entry a TYPE or SAME AS clause copied is entered as itself, its clauses being "coded in
    /// place" (§2023:13.18.57.4 GR1), so a name its clause writes finds the member of the same copy.</summary>
    internal EntryClauseScope EnterEntryClauseOf(DataItem subject) => new(EnterScopeOf(subject), Procedure.ActiveClauseSubject.Enter(subject));

    /// <summary>The scope of one <see cref="EnterEntryClauseOf"/>: disposing it restores both cursors.</summary>
    internal readonly struct EntryClauseScope(Cursor<OoMethodDataScope?>.RestoreScope element, Cursor<DataItem?>.RestoreScope subject) : IDisposable
    {
        /// <inheritdoc/>
        public void Dispose()
        {
            subject.Dispose();
            element.Dispose();
        }
    }

    /// <summary>⛔ THE ONE ANSWER TO "WHOSE NAME INDEX DOES <paramref name="item"/>'S NAME JOIN?": the
    /// owning METHOD's scope when its record is the method's (<see cref="ScopeOf"/> of its root), else null — this
    /// binder's own maps. Asked by every registration — a data-name (<see cref="RegisterName"/>), its index-names
    /// (<see cref="RegisterIndexes"/>), a condition-name, a type-name — at the entry's bind and at a post-build TYPE /
    /// SAME AS copy alike. The names join the method's maps at bind, so while the method binds its own data-names resolve
    /// against its own scope rather than the object's, and a copy made later (a TYPE clone composed by <c>ExpandTypes</c>) joins the
    /// method's maps too: were it left in the class's, a sibling method would resolve the clone's members silently and the backend would fail CS0103.</summary>
    private OoMethodDataScope? NameScopeOf(DataItem item) => ScopeOf(item.Root).Method;

    // The former LookupData / LookupDataInScopeOf / TryGetVisibleIndexField / IndexFieldFor quadruple is DELETED
    // (P6 Step 7b) — every consumer resolves through Symbols.TryResolve/IndexCandidates with an
    // EXPLICIT Scope (ActiveScope at statement-bind sites; ScopeOf(anchorRoot) at post-build-pass sites).

    /// <summary>Bind a program unit's DATA DIVISION + the FILE-CONTROL paragraph: the OPTIONS paragraph, the SELECT
    /// clauses, the FILE SECTION records (which share storage with the WORKING-STORAGE roots — they emit as Program
    /// fields), and WORKING-STORAGE; then classify the shared-storage (REDEFINES) classes over the whole forest and
    /// resolve each file's FILE STATUS item.</summary>
    public void Bind(Core.ProgramUnitContext program)
    {
        BindDeclarations(program);
        BindResolve(program);
    }

    /// <summary>The declaration half of <see cref="Bind"/>: OPTIONS/SPECIAL-NAMES/FILE-CONTROL, the FILE /
    /// WORKING-STORAGE / LINKAGE sections, and the PD header formals — everything that ADDS items to the
    /// forest. Split from <see cref="BindResolve"/> so a CLASS unit can bind its METHODS' data sections
    /// (OO deep-dive D3/D6 — <c>OoDataBinder.cs</c>) into the same forest BEFORE the post-build passes run
    /// over it (a method item participates in USAGE/SIGN inheritance and object-reference resolution exactly
    /// like program data).</summary>
    internal void BindDeclarations(Core.ProgramUnitContext program)
    {
        Words.DeclareCopyWords();
        Symbols.Procedures.Headers.Read(program.procedureDivision());

        // Every constant entry and every data description entry's place is DECLARED before anything binds, so a
        // reference may name a constant entry that follows it — in SPECIAL-NAMES, in an earlier section, or earlier in
        // the same one (§2023:13.10.3 SR4/SR5 forbid only a circular dependence). SymbolTable.Identify binds an
        // entry on demand; BindRemainingConstants, after the last section, binds the rest.
        Constants.DeclareDataEntries(program.dataDivision());

        // §2023:11.9.4 GR1: a contained program's OPTIONS start from its container's model and override clause by
        // clause (ConfigurationStep set the baseline); an outermost unit starts from the all-defaults model.
        // Bound AFTER DeclareDataEntries: the INITIALIZE clause's literal-1 may be a constant-name of this element
        // (§2023:13.10.3 SR2), and SymbolTable.Identify binds one on demand.
        var configuration = State.Configuration;
        configuration.Options = OptionsBinder.BindParagraph(configuration.OptionsParagraph ?? OptionsBinder.ParagraphOf(program), Edition,
            configuration.InheritedOptions, Symbols);   // captured even when there is no WORKING-STORAGE

        // §2023:12.3.3 SR1: "The configuration section shall not be specified in a program that is contained within
        // another program" — the container's applies (§2023:12.3.4 GR1, ConfigurationStep). Diagnosed, then the
        // section is still walked below so a second diagnostic never masks this one.
        if (UnitIsContained && program.environmentDivision()?.configurationSection() is { } containedConfiguration)
        {
            using var configurationAt = Edition.At(containedConfiguration);   // the section as written
            Edition.Error(DiagnosticCatalog.ConfigurationSectionInContainedProgram,
                "a CONFIGURATION SECTION is specified in a program contained within another program; the "
                + "containing program's configuration section applies to it " + Edition.Edition.Cite(
                    "(§1985:VI.4.2: \"The entries explicitly or implicitly stated in the Configuration Section of a program which "
                    + "contains other programs apply to each contained program\")",
                    "(ISO §2023:12.3.3 SR1 / §2023:12.3.4 GR1)",
                    y2002: "(ISO §2002:12.2.2 SR1 / §2002:12.2.3 GR1)",
                    y2014: "(ISO §2014:12.3.2 SR1 / §2014:12.3.3 GR1)"));
        }

        // ARITHMETIC mode validity (§2023:11.9.5 / §2023:8.8.1): NATIVE, STANDARD-DECIMAL, and plain STANDARD are
        // implemented. STANDARD arithmetic (the 2002 mode; obsolete 2014, removed 2023 — Annex E.2 item 21)
        // performs operations in the standard intermediate data item, which for its reachable operands IS the
        // standard DECIMAL form, so STANDARD routes to the same CobolDec engine as STANDARD-DECIMAL
        // (NumericRenderer.StandardDecimal). Floating-point operands participate under BOTH modes through the
        // §2023:8.8.1.5.1 implementor-defined float→SDIDI conversion (CobolDec.FromBinary64 — the binary64's exact value
        // rounded once to 34 digits under INTERMEDIATE ROUNDING, §2023:8.8.1.5.2 GR1); the operations themselves are SDIDI
        // (P10 Step 12).
        // STANDARD was DROPPED by ISO/IEC 1989:2023 (§2023:8.8.1 names only NATIVE/STANDARD-BINARY/STANDARD-DECIMAL)
        // → the pass's arithmetic-standard-2002 dual-window row rejects it at --std 2023 (0807).
        // STANDARD-BINARY is DECLINED — the screen is NOT here: it is in OptionsBinder's
        // ArithmeticOf, the single point every unit kind's OPTIONS clause is read through. This binder does not
        // see a METHOD's or an INTERFACE's options paragraph, so a twin here would leave both of those
        // arms silent. Its 2014 introduction edge is the pass's
        // arithmetic-standard-binary-2014 row.
        // arithmetic-standard-2002 (dual-window; dropped 2023): the pass owns the edition gate (Exec Step E).

        RepositorySpecifiers.Bind(program);
        Words.DeclareUnitName(program);

        SpecialNames.BindSpecialNames(program);           // SPECIAL-NAMES switch clauses → the external-switch registry (ISO §2023:12.3.7)
        FileControl.BindFileControl(program);                  // SELECT clauses → FileModels (before the FD records bind)
        FileSection.BindFileSection(program, _rootNames);      // FD records → Roots + FileModel.Records + the shared-area REDEFINES
        FileControl.ScreenFileNamesSelectedOnce();             // §2023:12.4.5.2 SR2 — the file's kind, which the 1985 rule is of, is known here
        FileSection.ScreenSelectsHaveDescriptions();           // §2023:12.4.5.2 SR3 — after every FD and SD has attached
        ReportSection.BindReportSection(program);               // RD entries → ReportModels (ISO §2023:13.14; ReportSectionBinder.cs)
        IoControl.BindIoControl(program);                  // I-O-CONTROL: SAME RECORD AREA → cross-file shared record area (§2023:12.4.6.4.4 GR2)

        if (program.dataDivision()?.screenSection() is { } screens) BindScreenSection(screens);   // SCREEN SECTION (ISO §2023:13.9)

        if (program.dataDivision()?.workingStorageSection() is { } ws)
            State.Forest.AddWorkingStorageRoots(DataEntries.BindEntries(ws.dataDescriptionEntry(), _rootNames));

        // LOCAL-STORAGE SECTION (ISO §2023:13.6 — automatic data, legal in a program or function definition per
        // §2023:13.6.3 SR1; the method leg binds in Oo.BindMethodData): the SAME BindEntries path as WS, so VALUE
        // clauses, CONSTANT entries (§2023:13.10 — WS/LS-legal), REDEFINES classes, and INDEXED BY cells all bind
        // identically; only the ACTIVATION-STATE model differs (§2023:13.6.4 GR1 automatic → §2023:14.6.2.3.2 initial
        // state on every activation — realized at emit, see LocalStorageRoots).
        if (program.dataDivision()?.localStorageSection() is { } ls)
            State.Forest.AddLocalStorageRoots(DataEntries.BindEntries(ls.dataDescriptionEntry(), _rootNames, EntrySection.LocalStorage));

        // COMMUNICATION SECTION (ISO/IEC 1989:2002 Annex A.1): after LINKAGE in the printed order, though nothing depends on it.
        Communication.BindSection(program, _rootNames);

        // LINKAGE SECTION roots + the PROCEDURE DIVISION header's USING/RETURNING formals (ISO §2023:13.7 / §2023:14.2.2;
        // INTERPROGRAM_DESIGN D1/D3 — bound into the same forest so every verb works unchanged).
        Linkage.CallBindLinkage(program, _rootNames);

        // The constant entries nothing has needed yet — a length phrase waiting for an operand described after it
        // binds here, with its operand bound.
        Constants.BindRemainingConstants();

        // The index-name declaration-uniqueness rule (the GLOBAL data-name one is CheckGlobalNameUniquenessPass, on the composed forest), once this unit's own names are all declared.
        ScreenIndexNameUniqueness();

        // The containers' GLOBAL data and reports (§2023:13.18.27.4 GR1/GR2), now that this unit's own names are all
        // declared and before any clause of this data division resolves the names it uses (BindResolve).
        ReportSection.InheritContainerReports();
        InheritContainerGlobalData();
    }

    /// <summary>The C#-field-name scope at the class level, shared by FILE SECTION records, WORKING-STORAGE
    /// roots, LINKAGE roots — and, in a CLASS unit, every METHOD's data roots (an emitted field/local name is
    /// unique across the whole class, so sibling methods' same-named items can never cross-wire — the legacy
    /// trap-#6 guard at the NAME level). Seeded with the program class's own members (<c>Call</c>, <c>CloseFiles</c>,
    /// …), so a record spelled like one is allocated a free name.</summary>
    private readonly CsNameScope _rootNames = CsNameScope.ProgramClass();

    /// <summary>Reserve the C# member names a container's GLOBAL roots occupy in this unit's class
    /// (<see cref="InheritedMemberNamesOf"/>), BEFORE this unit's data division binds, so a local root spelled like
    /// a container's global root takes a distinct field name (<c>G_2</c>) — and every member derived from it a
    /// distinct name — instead of colliding with a bridge (every global root is bridged,
    /// including one a local declaration hides by §2023:8.4.6.2.1 GR3a, because its subordinate names remain
    /// visible).</summary>
    internal void ReserveInheritedMemberNames(IEnumerable<string> names) => _rootNames.Reserve(names);

    /// <summary>The resolution half of <see cref="Bind"/> — the post-build passes over the COMPLETE forest, driven by
    /// the DECLARED <see cref="BindPipeline"/> (rearchitecture PHASE 05 Step 3 / PHASE 06 Step 3; DESIGN-data-model
    /// §2.5). The order is IDENTICAL to the former comment-ordered call sequence — now EXPLICIT and asserted at
    /// startup by <see cref="BindPipeline.ValidateFullChainOnce"/> (each pass declares Requires/Produces phases),
    /// which structurally kills the implicit-pass-ordering smell with ZERO reorder / ZERO behavior change.
    /// <see cref="BindPipeline.Build"/> IS the per-unit resolve prefix; the whole-group middle-end tail (procedure
    /// binding → UsageCollection → StorageForm) is <see cref="BindPipeline.GroupTail"/>, run by
    /// <see cref="CompilationGroupBinder.Bind"/> once per compilation, and the two are validated as ONE chain.
    /// <para>Post-build the forest is complete: fix up USAGE INDEX entries (children weren't known at entry bind);
    /// apply group-level SIGN clauses (must precede the REDEFINES classification — a SEPARATE sign adds a character
    /// position to the item's image width, which feeds the class-max width); then resolve REDEFINES/RENAMES targets,
    /// group overlaid items into shared-storage classes and assign each a tier (ISO §2023:13.18.44/§2023:13.18.45;
    /// DESIGN §4). This now covers the FILE SECTION records too (their multi-01 area sharing is a synthesized
    /// REDEFINES). Finally resolve each file's FILE STATUS data item.</para></summary>
    internal void BindResolve(Core.ProgramUnitContext program)
    {
        BindPipeline.ValidateFullChainOnce();
        var presence = new FacilityPresence();
        foreach (var pass in BindPipeline.Build(program))
        {
            State.Require(pass.Requires, pass.Name);   // watermark gate: the declared prerequisite actually RAN (P6 Step 6)
            // The one span of a resolve pass, its facility check included, so every declared pass has a row and
            // one the unit's facilities skip shows what deciding that cost.
            using (PhaseTimings.BeginPass(pass.Name))
            {
                // A pass whose facility the unit lacks would visit nothing, and entering it JIT-compiles its whole body.
                // Under the drift witness (PassFacilityDriftTests) the skipped pass is entered anyway and what it did is recorded.
                if (presence.Serves(this, pass.Serves))
                    using (State.Gate.Running(pass)) pass.Run(this);   // the pass appends only to the fact sets its Views declare
                else if (FacilityWitness.Current is { } witness)
                {
                    int records = Edition.Records.Count, appends = State.Gate.Appends;
                    using (State.Gate.Running(pass)) pass.Run(this);
                    witness.Add(pass.Name, [.. Edition.Records.Skip(records).Select(d => d.ToString())], State.Gate.Appends - appends);
                }
            }
            State.MarkProduced(pass.Produces);
        }
    }

    // ── FILE-CONTROL clause operands + FILE SECTION (the SELECT entry is FileControlBinder; ISO §2023:12.4.5 / §2023:13.18; DESIGN §8) ─────────────────────────────────

    /// <summary>The statement funnel's MARK in the symbol table's occurrences and place links (docs/rearchitecture/DESIGN-listing.md
    /// section 6.7.1, "Store kind"): <c>StatementBinder.BindStatement</c> holds it on entry and classifies what was recorded since.</summary>
    internal (int Occurrences, int Links) OccurrenceMark => (Symbols.Entries.Group.OccurrenceMark, Symbols.Entries.Group.LinkMark);

    /// <summary>Classify the occurrences recorded since <paramref name="mark"/> as the statement <paramref name="bound"/>'s, written at
    /// <paramref name="at"/> with the verb its first token <paramref name="verb"/> writes: each at the store position its linked place
    /// stands at (<see cref="Bound.BoundStores.StorePositionsAmong"/>), the rest read. Nothing when no listing records references.</summary>
    internal void ClassifyOccurrences((int Occurrences, int Links) mark, DiagnosticCursor at, Antlr4.Runtime.IToken verb,
        Bound.BoundStatement bound)
    {
        var store = Symbols.Entries.Group;
        if (!store.RecordsReferences) return;
        string verbText = verb.Text.ToUpperInvariant();
        if (store.VerifiesPairing)
            store.VerifyPairing(mark.Occurrences, mark.Links, at, verbText, bound);
        // Nothing to classify when every occurrence since the mark is a nested statement's: its own funnel classified them.
        if (!store.AnyToClassify(mark.Occurrences)) return;
        store.Classify(mark.Occurrences, at, verbText,
            Bound.BoundStores.StorePositionsAmong(bound, site => store.Awaits(site, mark.Occurrences)));
    }

    /// <summary>Index a named item in the by-name multimap of the source element that owns its record
    /// (<see cref="NameScopeOf"/>: a METHOD's own, else the element's; the symbol table keys it) — COBOL allows duplicate
    /// names disambiguated only by qualification.</summary>
    internal void RegisterImpliedName(DataItem item)
    {
        Symbols.DataNames.EnterDataItem(item);
        RegisterName(item);
    }

    internal void RegisterName(DataItem item)
    {
        RegisterIndexes(item);   // before the name test: a FILLER table's index-names are referenceable
        if (item.CobolName is not { } name) return;
        Symbols.DataNames.DeclareDataName(item, name, NameScopeOf(item));
    }

    /// <summary>Index a level-88 condition-name in the condition multimap of the source element that owns its
    /// conditional variable's record (<see cref="NameScopeOf"/>) — the one insert of a bound entry and of
    /// a TYPE copy alike.</summary>
    internal void RegisterCondition(Condition88 cond)
    {
        Symbols.ConditionNames.DeclareConditionName(cond, NameScopeOf(cond.Parent));
    }

    /// <summary>The §2023:8.3.2.2 census of THIS binder's own source element: the program, a class
    /// definition, its object or factory definition, or an interface definition. A name a containing element's
    /// configuration section passes down (a container's SPECIAL-NAMES, a class definition's REPOSITORY)
    /// is inherited, not declared here, and a contained source element may re-declare it as another type
    /// (§2023:8.4.6.1: each element "may use identical user-defined words") — until it also USES it, which
    /// <see cref="UserWordDeclarations.RecordConfigurationNameUse"/> records here. The constructing driver passes the
    /// element's census from
    /// <see cref="SourceElementScopes.CensusOf"/>, the object the element's class-name references record into too;
    /// the default serves a binder no driver made (a TYPE expansion's, a unit test's).</summary>
    internal UserWordCensus OwnWords { get; init; } = new();

    /// <summary>The census a declaration lands in: the METHOD whose words are being declared
    /// (<see cref="OoDataBinder.EnterMethodDeclarations"/> — its data entries, its METHOD-ID and its procedure-names), which is a
    /// source element of its own, else this binder's own.</summary>
    internal UserWordCensus WordCensus => Oo.BindingMethodWords ?? OwnWords;

    /// <summary>The text-names and library-names of the COPY statements this program unit stands around, which are its
    /// user-defined words below COBOL-2002 (<see cref="CopyNameCensus"/>). Empty from 2002, and for a binder no driver
    /// made.</summary>
    internal IReadOnlyList<CopyWord> CopyWords { get; init; } = [];

    /// <summary>⛔ Attach to every restricted PROGRAM- or FUNCTION-pointer this forest declares the prototype its
    /// <c>TO prototype-name-1</c> names (<see cref="DataItem.RestrictedPrototype"/>): its USAGE clause's TO
    /// phrase is that prototype's externalized name, and ISO §2023:13.18.60.4 GR25 / GR26 bound what it may contain by that
    /// prototype's SIGNATURE. The prototype tables exist only once the
    /// group's REPOSITORY has resolved (<see cref="RepositoryPrototypeBinder.ResolvePrograms"/> / <see cref="RepositoryPrototypeBinder.ResolveFunctions"/>, after
    /// every unit's DATA has bound), so this is the prototype twin of <see cref="ExpandTypesPass.ResolveRestrictedTypes"/> run at the point
    /// those tables are built — <c>PointerRestrictionResolver.Resolve</c>, over every forest that declares pointers
    /// (a method's LINKAGE roots are on its class's). A name the table does not hold resolves to nothing, and the pointer
    /// keeps its own name as its identity (<see cref="PointerRestrictions.SignatureRestriction"/>). The first of two
    /// passes: <see cref="PrototypeSignatures.StampContentRestrictions"/> runs only once EVERY forest has been through this
    /// one, because a prototype's signature identity describes its formals, whose own restrictions may be declared in other
    /// forests. Both passes walk <see cref="DataForests.ClauseResolutionForest"/>, the TYPEDEF templates too: a data-pointer restricted
    /// to a type is compared through that type's TEMPLATE, whose own program-pointer members must name their prototype
    /// exactly as the TYPE subjects cloned from it do.</summary>
    internal void ResolveRestrictedPrototypes()
    {
        foreach (var item in Forests.ClauseResolutionForest())
            if (item.Pic is { RestrictedPrototypeName: not null } pic)
                item.RestrictedPrototype = pic.Category switch
                {
                    PicCategory.ProgramPointer => Symbols.Prototypes.RestrictedProgramPrototypeOf(item),
                    PicCategory.FunctionPointer => Symbols.Prototypes.RestrictedFunctionPrototypeOf(item),
                    _ => null,
                };
    }

    /// <summary>⛔ Every restricted PROGRAM- or FUNCTION-pointer this forest declares whose prototype resolved, for the
    /// second pass of <c>PointerRestrictionResolver.Resolve</c> after <see cref="ResolveRestrictedPrototypes"/> has
    /// run over every forest: <see cref="PrototypeSignatures.StampContentRestrictions"/> gives each pointer what it may
    /// contain, the identity of its prototype's signature (<see cref="DataItem.PointerRestrictionIdentity"/>).</summary>
    internal IEnumerable<DataItem> RestrictedPrototypePointers()
    {
        foreach (var item in Forests.ClauseResolutionForest())
            if (item.RestrictedPrototype is not null)
                yield return item;
    }

    /// <summary>Copy an <see cref="OccursSpec"/>'s DECLARED fields for a TYPEDEF clone (D17), leaving the post-build
    /// RESOLVED fields (<c>Depending</c>/<c>CapacityRegister</c>) null so OdoResolve/DynamicResolve re-bind them in
    /// the clone's OWN scope — a shared spec would let sibling clones of the same type collide on those.</summary>
    internal static OccursSpec CloneOccursSpec(OccursSpec s)
    {
        var c = new OccursSpec
        {
            Min = s.Min, Max = s.Max, DependingOperand = s.DependingOperand, DependingAt = s.DependingAt,
            DependingOccurrence = s.DependingOccurrence,
            DependingWritten = s.DependingWritten,
            IsDynamic = s.IsDynamic,
            CapacityName = s.CapacityName, CapacityNameWritten = s.CapacityNameWritten, CapacityNameAt = s.CapacityNameAt, InitialCap = s.InitialCap, ExpectedMax = s.ExpectedMax,
            Initialized = s.Initialized,
        };
        c.Keys.AddRange(s.Keys);
        return c;
    }

    /// <summary>A clause's source spelling with its words SEPARATED. <c>ctx.GetText()</c> concatenates the
    /// tokens ("FORMATCHARACTERDATA"), which is unreadable in a diagnostic whose whole job is to quote back
    /// what the user wrote — one join, at the three declined-clause sites that quote a multi-word clause
    /// (FORMAT, SELECT WHEN, RECORD DELIMITER).</summary>
    internal static string Spelled(Antlr4.Runtime.Tree.IParseTree node) =>
        string.Join(' ', Enumerable.Range(0, node.ChildCount).Select(i => node.GetChild(i) is Antlr4.Runtime.ParserRuleContext child ? WiseOwl.Cobol.Frontend.Common.CobolWordRule.WrittenText(child) : node.GetChild(i).GetText()));
}
