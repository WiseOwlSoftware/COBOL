// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Binding.Model;

using WiseOwl.Cobol.Compiler.Oo;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The shared state of ONE group bind (rearch PHASE-06 Step 2): built by <see cref="CompilationGroupBinder.Bind"/>
/// and handed to the <see cref="Compiler.Oo.OoDriver"/> + the per-unit binds so both sides of the driver's per-unit binds draw
/// from the SAME uid-band sequence and fold the SAME compile-time TurnState — exactly as the fused
/// <c>CallBindRunUnit</c> did with instance fields.</summary>
internal sealed class BindSession
{
    /// <summary>What the group's exception checking is and can be (<see cref="GroupChecking"/>).</summary>
    public required GroupChecking Checking { get; init; }

    /// <summary>The group's POSITION-RULED directive sites (ISO §2023:7.3.20.3 SR4, §2023:7.3.22.3 SR4, §2023:7.3.25.3 SR5):
    /// where each &gt;&gt;TURN / &gt;&gt;PUSH / &gt;&gt;POP was written, in the final line frame. Every unit's
    /// EC bind state receives it, so the ONE lexical-containment predicate
    /// can decide all three bans. Empty when the source carries none of the three.</summary>
    public IReadOnlyList<Frontend.Preprocessor.DirectiveSite> DirectiveSites { get; init; } = [];
    public required OoClassTable OoClasses { get; init; }

    /// <summary>The group's per-source-element working state, programs included (<see cref="SourceElementScopes"/>: the entry store,
    /// the REPOSITORY scopes, the §2023:8.3.2.2 censuses), made before the class table and seeded into every binder.</summary>
    public required SourceElementScopes Elements { get; init; }

    /// <summary>The group's §2023:12.3.8.3 SR6 / SR9 / SR16 REPOSITORY specifier answers, over <see cref="OoClasses"/> and
    /// <see cref="Elements"/>, seeded into every binder; <c>CompilationGroupBinder.Bind</c> asks SR16 once every roster is complete.</summary>
    public required RepositorySpecifierAnswers RepositoryAnswers { get; init; }

    /// <summary>The COPY statements' text-names and library-names, assigned to the program unit each stands in (<see cref="CopyNameCensus"/>): every unit's binder declares its own through <c>UserWordDeclarations.DeclareUserWord</c>.</summary>
    public CopyNameCensus CopyNames { get; init; } = CopyNameCensus.None;
    public required EditionContext Edition { get; init; }

    /// <summary>The group's compile-time <c>&gt;&gt;REF-MOD-ZERO-LENGTH</c> resolution (ISO §2023:7.3.23) — the per-line
    /// zero-length allowance fold every unit's <see cref="ReferenceResolver"/> queries when building a ref-mod
    /// Place. Defaults to <see cref="OnOffDirectiveState.Empty"/> (the OFF default, no directive).</summary>
    public OnOffDirectiveState RefModZeroLength { get; init; } = OnOffDirectiveState.Empty;

    /// <summary>The group's compile-time <c>&gt;&gt;PROPAGATE</c> resolution (ISO §2023:7.3.21) — folded
    /// once per source element (<c>CompilationGroupBinder</c>: a program unit's <see cref="UnitChecking.AutomaticPropagation"/>,
    /// a method's <c>OoMethodSymbol.Checking</c>; both written by <c>CheckingFold</c>). Defaults to the §2023:7.3.21.4 GR4 OFF.</summary>
    public OnOffDirectiveState Propagate { get; init; } = OnOffDirectiveState.Empty;

    /// <summary>The group's <c>&gt;&gt;COBOL-WORDS</c> override (ISO §2023:7.3.10) — the per-compilation-group
    /// reserved/context/intrinsic word-table modification. <see cref="VersionConformancePass"/> composes the
    /// effective <c>ReservedWordSet</c> from it (RESERVE/UNDEFINE/SUBSTITUTE), and the intrinsic binder resolves
    /// function-name synonyms through it. Defaults to <see cref="CobolWordsMap.Empty"/> (no directive).</summary>
    public Editions.CobolWordsMap CobolWords { get; init; } = Editions.CobolWordsMap.Empty;

    /// <summary>The post-lex token decisions the tree was parsed under (the §2023:8.9 words the token-level
    /// gate freed, plus the <c>&gt;&gt;COBOL-WORDS</c> map), handed to every fragment re-parse so it reads each word as
    /// the tree does. From <c>CompilationUnitContext.TokenRetypes</c>.</summary>
    public Frontend.Parsing.TokenRetypes Retypes { get; init; } = Frontend.Parsing.TokenRetypes.None;

    /// <summary>The units in WITH DEBUGGING MODE, the one decision <c>DebuggingLineRewriter</c> took on the token stream
    /// (§2023:12.3.5.4 GR1, containment included): every unit's configuration slice is seeded from it
    /// (<see cref="ConfigurationStep.Produce"/>). From <c>CompilationUnitContext.DebuggingModeUnits</c>.</summary>
    public Frontend.Parsing.DebuggingModeUnits DebuggingMode { get; init; } = Frontend.Parsing.DebuggingModeUnits.None;

    /// <summary>The group's <c>&gt;&gt;LEAP-SECOND</c> resolution (ISO §2023:7.3.17): folded per
    /// compilation unit at its first line — ON means a formatted-time argument's seconds subfield may be 60
    /// (§2023:15.3.3.3) and standard numeric time form is bounded at 86,401 (GR4). Every unit's
    /// <see cref="DataBinder.LeapSecond"/> carries the answer to the intrinsic renderer. Defaults to the §2023:7.3.17.4
    /// GR1 OFF.</summary>
    public OnOffDirectiveState LeapSecond { get; init; } = OnOffDirectiveState.Empty;

    /// <summary>The group's <c>&gt;&gt;DEFINE</c> compilation-variable timeline (ISO §2023:7.3.11.4 GR1) — what
    /// a constant entry's FROM phrase reads, as of the entry's own line. Every unit's
    /// <see cref="DataBinder.CompilationVariables"/> carries it. Empty when the group defines no variable.</summary>
    public Frontend.Preprocessor.DirectiveTimeline<Frontend.Preprocessor.CompilationVariableEvent> CompilationVariables { get; init; } =
        Frontend.Preprocessor.DirectiveTimeline<Frontend.Preprocessor.CompilationVariableEvent>.Empty;

    /// <summary>The compilation group's REPOSITORY specifier resolver (<see cref="RepositoryResolver"/>), built ONCE by
    /// <c>CompilationGroupBinder.Bind</c> after every DATA division has bound and before the FIRST procedure body binds —
    /// a CLASS's method bodies as well as a program unit's. Reading it earlier is a driver-order
    /// defect, so the getter throws rather than answering from an empty table.</summary>
    public RepositoryResolver Repository
    {
        get => _repository ?? throw new InvalidOperationException(
            "BindSession.Repository was read before CompilationGroupBinder.Bind built it (the tables need every unit's DATA "
            + "division bound, and every procedure body — class and program — reads them)");
        set => _repository = value;
    }
    private RepositoryResolver? _repository;

    /// <summary>The external repository this compilation reads (DESIGN-external-repository §8.6, §9.3): what
    /// <see cref="RepositoryResolver"/>'s metadata provider searches and what <c>RepositoryCheck</c> compares against.</summary>
    public RepositorySearchSpace SearchSpace { get; init; } = RepositorySearchSpace.None;

    /// <summary>The parse context each unit, class, interface and method was built from: neither the bound
    /// compilation nor a symbol of the class table carries one, so the binders and the bind-time validation passes read a definition
    /// here.</summary>
    public required SourceMap Sources { get; init; }

    /// <summary>The provider that reads <see cref="SearchSpace"/> (DESIGN-external-repository §8.0): the resolver's second
    /// provider and the class table's importer (<see cref="Compiler.Oo.IOoImporter"/>). Built by <c>CompilationGroupBinder.Bind</c>
    /// BEFORE the class table, which asks it for a class a specifier names that the group does not define (§2023:8.4 step 3).</summary>
    internal required RepositoryIndexCache External { get; init; }

    /// <summary>The group's walk of the parse tree for storage-claim operands (<c>ADDRESS OF</c> heads, BY REFERENCE operands),
    /// done once and sliced per source element, because every unit's binder asks it about its own procedure division AND about each
    /// program it contains. Every unit's <see cref="DataBinder.ClaimScans"/> is this one.</summary>
    public StorageClaimScan ClaimScans { get; } = new();

    /// <summary>⛔ THE ONE SEEDING OF A SOURCE ELEMENT'S <see cref="DataBinder"/> WITH THE SESSION'S FACTS: the class
    /// table, the element's own §2023:8.3.2.2 census (<paramref name="censusElement"/>, the node its class-name references record
    /// into; a null node gets a census of its own), &gt;&gt;REF-MOD-ZERO-LENGTH, &gt;&gt;COBOL-WORDS, the token retypes, the storage-claim
    /// walk, &gt;&gt;LEAP-SECOND at the element's first line (<paramref name="firstLine"/>) and the &gt;&gt;DEFINE timeline. A program unit
    /// (<c>UnitDataBinder.Bind</c>) and each OO element (<c>OoDriver</c>) both build their binder here and pass only what is
    /// theirs as <paramref name="element"/>. The four initializers this replaced were kept in step by hand, and one missed
    /// &gt;&gt;LEAP-SECOND: a method under it computed SECONDS-FROM-FORMATTED-TIME("hhmmss", "235960") as 0.
    /// A new session fact is added here once; nothing else constructs a data binder.</summary>
    internal DataBinder NewDataBinder(Antlr4.Runtime.RuleContext? censusElement, int firstLine, SourceElementFacts element) => new(Edition)
    {
        OoClasses = OoClasses,
        Elements = Elements,
        RepositoryAnswers = RepositoryAnswers,
        OwnWords = Elements.CensusOf(censusElement) ?? new(),
        RefModZeroLength = RefModZeroLength,
        CobolWords = CobolWords,   // >>COBOL-WORDS intrinsic-function-name synonym/removal (§2023:7.3.10)
        Retypes = Retypes,         // the fragment re-parses read words as the tree does
        ClaimScans = ClaimScans,   // the group's one storage-claim walk, sliced per element
        LeapSecond = LeapSecond.IsOnAt(firstLine),   // >>LEAP-SECOND ON at THIS element (§2023:7.3.17, §2023:7.3.4 GR5)
        // CONSTANT … FROM reads the >>DEFINE table at its own line (§2023:7.3.11.4 GR1): the group's, except for the text of a skeleton read
        // from the repository, which reads the table recorded at its definition
        CompilationVariables = element.Expansion?.Variables ?? CompilationVariableScope.OfGroup(CompilationVariables),
        OoRole = element.OoRole,
        CopyWords = element.CopyWords,
        UnitIsContained = element.IsContained,
        UnitContainsPrograms = element.ContainsPrograms,
        UnitIsFunction = element.IsFunction,
        UnitIsRecursive = element.IsRecursive,
        UnitStaticWs = element.StaticWs,
    };

    /// <summary>The data binder and reference resolver of each source element of the group (<see cref="ElementBinders"/>): the binder-side half the bound model does not carry.</summary>
    public ElementBinders Binders { get; } = new();

    private int _uidBand;

    /// <summary>Take the next disjoint 100k uid band (one per DataBinder, so nested-class struct/profile names
    /// never shadow a container's — the band discipline of the fused pipeline's <c>_callUidBand</c>).</summary>
    public int TakeUidBand()
    {
        int band = _uidBand;
        _uidBand += 100_000;
        return band;
    }
}
