// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The data-binding state of one bound unit: the facts the data pipeline of its <see cref="DataBinder"/> produces, in the two shapes the code has.
/// <list type="bullet">
/// <item>A value slice is a record of the facts one producer writes, frozen when its producer is done and read only after
/// it. Two slices have a second, late door that the PROCEDURE binders use for the compiler temporaries they mint
/// (<see cref="ForestSlice.AddTemporaryRoot"/>, <see cref="StorageTierSlice.ClaimTemporaryCell"/>); they are frozen when the
/// procedure binders are done, which is the group tail. The slices are the unit's checking flags (<see cref="UnitChecking"/>,
/// written by <see cref="CheckingFold"/>), what it inherits from its
/// containers (<see cref="InheritedGlobals"/>, <see cref="InheritStep"/>) and its configuration
/// (<see cref="ConfigurationSlice"/>, <see cref="ConfigurationStep"/>), and the facts the data binder's own phases declare:
/// the type forest and its name tables (<see cref="Forest"/>), the files (<see cref="Files"/>), the clause facts the entry
/// walk records for the screening passes (<see cref="Clauses"/>), the storage tier (<see cref="StorageTier"/>), the implicit
/// registers (<see cref="Implicit"/>) and the report scope (<see cref="Reports"/>), each with the one writer its summary names
/// and read-only views for everyone else.</item>
/// <item>A fact set (<see cref="FactSet{T}"/>) accumulates across phases and is append-only, with an ordered read: the
/// <see cref="FactSet{T}"/> properties below, each with its declared appending phases.</item>
/// </list>
/// The procedure-bind state is not here: it is <see cref="ProcedureBindState"/>, which no data phase reads and which never
/// joins the bound unit's result.
/// </summary>
public sealed class DataBindState
{
    /// <summary>The unit's configuration slice (<see cref="Binding.ConfigurationSlice"/>): SPECIAL-NAMES, the collating
    /// sequences, DEBUGGING MODE, the REPOSITORY specifiers and the OPTIONS model. Seeded before the unit's first data phase
    /// by <see cref="ConfigurationStep"/>, its one producer per unit, then overlaid by the unit's own CONFIGURATION SECTION
    /// and OPTIONS paragraph in <c>DataBinder.BindDeclarations</c>.</summary>
    public ConfigurationSlice Configuration { get; }

    /// <summary>What the unit inherits from the programs that contain it (<see cref="InheritedGlobals"/>), written by
    /// <see cref="InheritStep"/> before the unit's first data phase; empty for an outermost program and an OO element.</summary>
    public InheritedGlobals Inherited { get; }

    /// <summary>How far out a GLOBAL declaration this element can name stands (<see cref="Model.Containment"/>), the one answer of the slices that hold declarations.</summary>
    internal Containment Containment { get; } = new();

    /// <summary>The type forest and its name tables (<see cref="ForestSlice"/>): roots, data-names, condition-names,
    /// index-names, CAPACITY registers, type declarations, screen-names and the inheritance tier of a container's GLOBAL names.</summary>
    public ForestSlice Forest { get; }

    /// <summary>The files the unit declares (<see cref="FileSlice"/>); a container's GLOBAL files are <see cref="Inherited"/>'s.</summary>
    public FileSlice Files { get; } = new();

    /// <summary>The communication description entries this source element declares (ISO/IEC 1989:2002 Annex A.1).</summary>
    public CommunicationSlice Communication { get; } = new();

    /// <summary>What the entry walk recorded about the clauses each entry wrote (<see cref="ClauseFacts"/>).</summary>
    public ClauseFacts Clauses { get; } = new();

    /// <summary>This element's GLOBAL entries' DEFAULT and DESTINATION operands as bound in its own scope, for the programs it contains
    /// (<see cref="ValidationClauseBindings"/>; written by the procedure phase's clause screen).</summary>
    internal ValidationClauseBindings ValidationBindings => field ??= new(Clauses);

    /// <summary>The static channels and the cell backings and bridges of the pointer pass (<see cref="StorageTierSlice"/>).</summary>
    public StorageTierSlice StorageTier { get; } = new();

    /// <summary>The DEBUG-ITEM family and EXCEPTION-OBJECT, which no entry declares (<see cref="ImplicitRegisters"/>).</summary>
    public ImplicitRegisters Implicit { get; } = new();

    /// <summary>The report description entries this unit declares and the GLOBAL ones it inherits (<see cref="ReportScope"/>):
    /// written by <see cref="ReportSectionBinder"/> alone, read by every later phase. Their names (the report-names,
    /// the sum counters, the report entries) are the symbol table's (<see cref="NameTables.SymbolTable"/>).</summary>
    public ReportScope Reports { get; }

    /// <summary>The screen records this unit declares (<see cref="WiseOwl.Cobol.Compiler.Binding.Bound.Screens.ScreenScope"/>): written by
    /// <see cref="ScreenSection.ScreenSectionBinder"/> alone.</summary>
    public WiseOwl.Cobol.Compiler.Binding.Bound.Screens.ScreenScope Screens { get; }

    /// <summary>What the entry walk kept of each screen description entry for the procedure phase.</summary>
    internal ScreenSection.ScreenEntries ScreenEntries { get; } = new();

    /// <summary>The highest <see cref="PassPhase"/> whose producing pass has completed on this unit's forest (the
    /// completion gate). Advanced by <c>DataBinder.BindResolve</c> (the per-unit prefix) and by <c>CompilationGroupBinder.Bind</c> (the
    /// group tail, which marks every binder of the group after each group pass); never regresses.</summary>
    internal PassPhase Watermark { get; private set; }

    /// <summary>Advance the watermark to <paramref name="produced"/> (never regresses).</summary>
    internal void MarkProduced(PassPhase produced)
    {
        if (produced > Watermark) Watermark = produced;
    }

    /// <summary>The always-on completion gate: assert <paramref name="required"/> has been produced on this unit before
    /// <paramref name="fact"/> is read/run, since a mis-ordered pass in a production compiler is a silent miscompile, exactly when
    /// the loud throw matters most. Cost is a per-pass-entry integer compare (immaterial). It runs in every build configuration,
    /// not only DEBUG, so a Release build cannot diverge.</summary>
    internal void Require(PassPhase required, string fact)
    {
        if (Watermark < required)
            throw new InvalidOperationException(
                $"BindPipeline watermark violation: '{fact}' requires phase {required}, but this binder has only "
                + $"reached {Watermark} — a consumer ran before the producing pass.");
    }

    /// <summary>The check that a per-unit resolve pass appends only to the fact sets it declared
    /// (<see cref="Passes.PassViews"/>); opened by <c>DataBinder.BindResolve</c> around each pass.</summary>
    internal AppendGate Gate { get; } = new();

    /// <summary>The unit's checking slice (<see cref="Model.UnitChecking"/>): <see cref="UnitChecking.None"/> until
    /// <see cref="CheckingFold"/> writes it, once, after the unit's data phases; read by the reference resolver while the
    /// procedure division binds and by code generation.</summary>
    public UnitChecking UnitChecking
    {
        get => field ?? UnitChecking.None;
        internal set => field = field is null ? value
            : throw new InvalidOperationException("DataBindState.UnitChecking is written once, by CheckingFold");
    }

    /// <summary>Group items used as a whole character-image operand (MOVE / DISPLAY / compare / ACCEPT / record I-O /
    /// whole-group CORRESPONDING pair / boundary formal). Appended at FileRecordImageLeavesMarked by
    /// <c>MarkFileRecordImageLeavesPass</c> (the FILE record areas) and at UsageCollected by
    /// <see cref="Passes.UsageCollectionPass"/> (the boundary formals and the whole-group operands of the bound tree);
    /// read whole by <c>StorageFormPass</c>, which promotes the leaves of each group to their character image (ISO
    /// §2023:14.9.25.4 GR4: a whole-group move fills without conversion; see <see cref="DataItem.StoreAsImage"/>).</summary>
    public FactSet<DataItem> WholeGroupReferenced { get; }

    /// <summary>Every elementary item some bind-time rule forces to store its character image: Tier-B REDEFINES leaves
    /// (appended at RedefinesClassified, <c>ClassifyRedefinesClassesPass</c>), CALL-cell REDEFINES leaves, FILE record leaves
    /// and report print faces (appended by the per-unit resolve passes after FilesResolved; <see cref="FactSetContract"/> holds
    /// the phases), figurative-fill and
    /// ref-mod-store receivers (appended at ProcedureBound, <c>MoveBinder</c>). Read early by
    /// <see cref="ReferenceResolver"/>'s <c>NumericImagePlace</c> wrap decision (<see cref="IReadsEarly{T}"/>: a fact an
    /// earlier statement's bind recorded is visible to a later statement's), and read whole by <c>StorageFormPass</c>,
    /// which unions it with the compiler-temp re-sync and the whole-group promotion to compute
    /// <see cref="DataItem.Storage"/>.</summary>
    public FactSet<DataItem> ImageForcedItems { get; }

    /// <summary>Elementary items a character channel can write, appended at UsageCollected by
    /// <see cref="Passes.UsageCollectionPass"/> beside <see cref="WholeGroupReferenced"/> and promoted by
    /// <c>StorageFormPass</c> exactly as a whole-referenced group's leaves are. A channel that delivers CHARACTERS rather
    /// than a value, §2023:14.9.25.4 GR4's group move into an elementary receiver, and §2023:14.2.3 GR8's shared storage between a
    /// BY REFERENCE argument and its formal parameter, where §2023:14.8.2.3.2 rule 1 admits a formal of any description "of
    /// the same length", and the CALL RETURNING receiver, can deposit content that is not a numeric value, and a native
    /// carrier holds only a value.</summary>
    public FactSet<DataItem> CharacterChannelItems { get; }

    /// <summary>The numeric stores through the rules of the MOVE statement whose receiver is a sign holder and whose sender may
    /// be negative (<see cref="Bound.SendersSignStore"/>), appended at UsageCollected by
    /// <see cref="Passes.UsageCollectionPass"/> from every <see cref="Bound.BoundMove"/> and INITIALIZE store, and read whole by
    /// <c>StorageFormPass</c>, which promotes to its image each receiver such a store can hand a negative zero
    /// (the store keeps the sender's sign, §2023:14.9.25.4 GR6d.2.a, and a native carrier holds only a value).</summary>
    public FactSet<Bound.NumericStore> NumericStores { get; }

    /// <summary>The parse nodes (and subscript tokens) the binder resolved to a function activation or an object-property
    /// accessor invocation although the text carries no syntactic marker of one: a function-identifier written without
    /// the word FUNCTION (§2023:8.4.3.2.3 SR2, <c>UPPER-CASE (X)</c> under <c>REPOSITORY. FUNCTION ALL INTRINSIC</c>) and a
    /// property reference (§2023:8.4.3.9, <c>prop OF obj</c>, whose get/set accessor is a METHOD invocation). Appended at
    /// ProcedureBound, where the binder makes the decision (<c>IntrinsicBinder.KeywordOmittedFunction</c>,
    /// <c>PositionBinder.IsFunctionBearing</c>, <c>ObjectPropertyResolver.ResolveObjectProperty</c>), and read whole by
    /// <see cref="Validation.FlagConformancePass"/> for ISO §2023:7.3.14.4 GR4 b ("the source element calls any function, or
    /// invokes any method") instead of re-deriving the rule from syntax. Identity-keyed: a node is a call site or it is
    /// not.</summary>
    public FactSet<object> ActivationSites { get; }

    /// <summary>The per-TYPE runtime carriers of the THROUGH ranges' <c>IN alphabet-name-1</c> phrase (ISO §2023:14.7.8 GR2,
    /// "the collating sequence used for range evaluation is the collating sequence defined by that alphabet"), one per
    /// ALPHABET the phrase resolves to. Appended by <c>SpecialNamesBinder.TryResolveRangeAlphabet</c> in the
    /// entry walk (a level-88 VALUE THROUGH range) and while the procedure division binds (an EVALUATE WHEN range), and read
    /// whole by code generation through <see cref="DataBindResult.RangeCollations"/>, in the order the carriers were made
    /// (<see cref="RangeCollationId.Ordinal"/>). Identity-keyed: the binder makes one carrier per alphabet definition.</summary>
    public FactSet<RangeCollationCarrier> RangeCollations { get; }

    /// <summary>What each written operand of this forest's procedure division resolved to, keyed by its parse node, and the
    /// procedure state of each source element this forest's binder bound (<see cref="Binding.ResolvedOperands"/>). Appended at ProcedureBound by the binder's identification steps (<c>ReferenceResolver.Identify</c>, the
    /// subscript renderer, <c>ConditionBinder.ConditionOf</c>, <c>NameResolution.ResolveIndexName</c>, the file, record and
    /// report operand resolutions) and by the procedure drivers; read whole by <see cref="Validation.FlagConformancePass"/>.</summary>
    internal ResolvedOperands ResolvedOperands { get; }

    /// <summary>An empty state: every fact set empty, each checking its appends through <see cref="Gate"/>.</summary>
    public DataBindState()
    {
        Configuration = new();
        Forest = new(Containment);
        Reports = new(Containment);
        Screens = new(Containment);
        Inherited = new(Containment);
        WholeGroupReferenced = new(FactSetKind.WholeGroupReferenced, Gate);
        ImageForcedItems = new(FactSetKind.ImageForcedItems, Gate);
        CharacterChannelItems = new(FactSetKind.CharacterChannelItems, Gate);
        NumericStores = new(FactSetKind.NumericStores, Gate, Bound.NumericStore.Identity);
        ActivationSites = new(FactSetKind.ActivationSites, Gate, ReferenceEqualityComparer.Instance);
        RangeCollations = new(FactSetKind.RangeCollations, Gate, ReferenceEqualityComparer.Instance);
        ResolvedOperands = new(Gate);
    }
}
