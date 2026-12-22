// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The ordered MILESTONE phases of the bind pipeline (rearchitecture PHASE 05; DESIGN-data-model §2.5). A pass
/// declares the phase it <see cref="IPassInfo.Requires"/> (the high-water mark that must already be reached) and the
/// phase it <see cref="IPassInfo.Produces"/>; <c>BindPipeline.ValidateDag</c> asserts, at startup, that the declared
/// order is a monotone chain — no pass reads a fact before its producing pass. This structurally kills the "implicit
/// pass-ordering" smell (passes were ordered only by call sequence + comments).
/// <para>The enum's ORDINAL order is the phase order — <c>Requires &lt;= produced-so-far</c> and
/// <c>Produces</c> non-regressing are ordinal comparisons. Several passes may share a <c>Produces</c> phase (an
/// intermediate pass that advances no new milestone declares <c>Produces</c> equal to the running high-water mark). A pass
/// that reads what another pass writes <c>Requires</c> the phase that pass <c>Produces</c>, so the order between them is a
/// declared edge <c>ValidateDag</c> checks, never a list position (the storage-cell claims and the static
/// routing that reads them are separate phases).
/// The phases up to <see cref="FileRecordImageLeavesMarked"/> are per-UNIT resolve passes (<c>DataBinder.BindResolve</c> over
/// <c>BindPipeline.Build</c>); <see cref="ProcedureBound"/> and later are GROUP passes over the whole compilation,
/// driven by <c>BinderDriver.Bind</c> through <c>BindPipeline.GroupTail</c> (P6 Step 3 — they need every unit's
/// BOUND tree). ONE <c>ValidateFullChainOnce</c> covers both sections as a single declared chain.</para>
/// </summary>
public enum PassPhase
{
    /// <summary>Nothing produced yet — the pipeline entry point (the first pass requires this).</summary>
    None,
    /// <summary>TYPEDEF/<c>TYPE IS</c> clones expanded into the forest (<c>ExpandTypes</c>).</summary>
    TypesExpanded,
    /// <summary>USAGE markers + INDEX items resolved/inherited (<c>UsageInheritancePass</c> — the merged
    /// former <c>ResolveIndexItems</c> + <c>InheritUsageClauses</c> pair, P5.11e).</summary>
    UsageResolved,
    /// <summary>Group-level SIGN clauses inherited (<c>InheritSignClauses</c>).</summary>
    SignResolved,
    /// <summary>REDEFINES/RENAMES targets resolved + overlaid items grouped into shared-storage classes with a tier
    /// (<c>ClassifyRedefinesClasses</c>).</summary>
    RedefinesClassified,
    /// <summary>Strong-type declaration rules checked (<c>CheckStrongTypeDeclarations</c>).</summary>
    StrongTypeChecked,
    /// <summary>Every OCCURS DYNAMIC table's CAPACITY register minted and named (<c>DynamicResolve</c>), so a clause resolved from here
    /// on may name one (§2023:13.18.38.3 SR30).</summary>
    CapacityRegistersMinted,
    /// <summary>OCCURS DEPENDING ON resolved (<c>OdoResolve</c>).</summary>
    OccursResolved,
    /// <summary>The FILE-CONTROL and I-O-CONTROL paragraphs resolved: FILE STATUS items, ASSIGN, collating sequences, keys,
    /// LINAGE, each file's RECORD clause and its records' association with the file (<c>ResolveFilesPass</c>).</summary>
    FilesResolved,
    /// <summary>Every file description entry's records screened: the FORMAT and SELECT WHEN rules, with each SELECT WHEN
    /// condition-name resolved to its level-88 entry (<c>ResolveRecordFormatPass</c>), and the byte surface of a FILE record
    /// (<c>GateFileRecordByteSurfacePass</c>).</summary>
    FileRecordsScreened,
    /// <summary>The REPORT SECTION resolved: report groups, SUM and rolled addends, CONTROL and PAGE limits, and the print
    /// faces forced to their character image (<c>ResolveReportsPass</c>).</summary>
    ReportsResolved,
    /// <summary>The EXTERNAL and GLOBAL records bound and the unit's CALL cells made: <c>LinkageBinder.ExternalBackings</c>
    /// and <c>LinkageBinder.GlobalRoots</c>, which the storage claims ask (<c>CallBindExternalAndGlobalPass</c>).</summary>
    ExternalAndGlobalBound,
    /// <summary>Every storage cell claimed: each BASED root's and area formal's pointer bridge
    /// (<c>RedefinesClass.BasedPointerField</c>, <c>StorageTierSlice.BasedBridges</c>) and each ADDRESS OF target's and BY
    /// REFERENCE operand's addressable cell (<c>StorageTierSlice.AddressableCellOf</c>) (<c>PtrBindBasedAndAddressablesPass</c>,
    /// the last pass that re-bases a class's storage).</summary>
    StorageCellsClaimed,
    /// <summary>A RECURSIVE unit's WORKING-STORAGE and FILE SECTION roots routed onto the static channels
    /// (<c>StorageTierSlice.StaticRootFields</c> and its siblings; <c>RouteStaticUnitStoragePass</c>), which read the
    /// claimed cells and bridges.</summary>
    StaticStorageRouted,
    /// <summary>Every FILE record area's numeric DISPLAY leaves marked as stored by their character image
    /// (<c>MarkFileRecordImageLeavesPass</c>): the per-unit resolve prefix is complete.</summary>
    FileRecordImageLeavesMarked,
    /// <summary>Every unit's PROCEDURE DIVISION is bound to a <c>BoundProgram</c> (the <c>ProcedureBinding</c> group
    /// pass: the user-function signature table, then <c>StatementBinder.Bind</c> per unit).</summary>
    ProcedureBound,
    /// <summary>Whole-group operand references collected from the bound tree (<c>UsageCollectionPass</c>; PHASE-05
    /// Step 5). A group pass.</summary>
    UsageCollected,
    /// <summary>The canonical <c>StorageForm</c> computed once for every elementary item (<c>StorageFormPass.Run</c>: the
    /// promoted-leaf union from the collected image facts → classify → the negative-zero receiver promotion → the OO
    /// override/implements crossing harmonize at the Storage level; PHASE-06 Step 3). <c>StoreAsImage</c> is a projection
    /// of the form, never a flag settled before it. A group pass.</summary>
    StorageComputed,
    /// <summary>Every <see cref="Place"/> the code generator asks of an item rather than of a written reference is built
    /// (<c>PlaceTablePass</c>: the per-source-element <c>PlaceTable</c> and the report CONTROL operands' places).
    /// A group pass.</summary>
    PlacesBuilt,
    /// <summary>Every version-gated construct checked against the targeted edition (the
    /// <c>VersionConformancePass</c> — the manifest's NAMED TERMINAL pass and the SOLE
    /// <c>ConstructRegistry.Check</c> caller; PHASE-06 Step 4 / the P3 pipeline design). The driver's
    /// <c>CheckOnly</c> verdict is settled once this phase is reached — emit never runs on an errored tree.</summary>
    EditionConformanceChecked,
}

/// <summary>The declared metadata of one pipeline pass — the name + <see cref="Requires"/>/<see cref="Produces"/>
/// phase contract <c>BindPipeline.ValidateDag</c> checks, shared by the per-unit resolve passes
/// (<see cref="IBindPass"/>) and the whole-group middle-end passes (<see cref="GroupBindPass"/>) so ONE validation
/// covers the FULL chain (P6 Step 3).</summary>
public interface IPassInfo
{
    /// <summary>The pass's stable identifier (used in the DAG-violation diagnostic).</summary>
    string Name { get; }

    /// <summary>The phase that must already be reached before this pass may run.</summary>
    PassPhase Requires { get; }

    /// <summary>The phase reached after this pass completes (&gt;= the running high-water mark).</summary>
    PassPhase Produces { get; }

    /// <summary>The views of <see cref="DataBindState"/> the pass declares: the fact sets it appends to, reads early and
    /// reads whole. <c>BindPipeline.ValidateDag</c> checks them against <see cref="FactSetContract"/> and
    /// the phase order.</summary>
    PassViews Views { get; }

    /// <summary>The source facility whose presence in a unit makes the pass worth entering, or <see cref="PassFacility.Always"/>.</summary>
    PassFacility Serves { get; }
}

/// <summary>
/// One declared PER-UNIT resolve pass in the bind pipeline: the <see cref="IPassInfo"/> contract plus the work it
/// runs over a single <see cref="DataBinder"/>'s forest (PHASE-05 Step 3; the manifest is <c>BindPipeline.Build</c>,
/// which lists one class per pass).
/// </summary>
public interface IBindPass : IPassInfo
{
    /// <summary>Run the pass over the binder's forest.</summary>
    void Run(DataBinder binder);
}
