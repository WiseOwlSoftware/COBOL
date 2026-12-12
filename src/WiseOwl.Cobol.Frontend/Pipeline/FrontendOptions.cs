// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// ⛔ THE ONE IMMUTABLE OPTIONS RECORD OF THE FRONT END (docs/rearchitecture/DESIGN-architecture-review.md §8.3): what a compilation
/// asks of every stage of <see cref="FrontendDriver"/>, set once at construction and read by each stage it hands them to — the text stages,
/// the group parse — so no stage holds a setting of its own and none can see another value of it.
/// </summary>
public sealed record FrontendOptions
{
    /// <summary>Directories searched for COPY copybooks, in order.</summary>
    public IReadOnlyList<string> CopySearchPaths { get; init; } = [];

    /// <summary>
    /// When non-null, enables NIST CCVS preprocessing for the named test (e.g. <c>"NC101A"</c>): the
    /// <c>XXXXX###</c>/<c>XXXXP###</c>/<c>XXXXD###</c> placeholders are substituted with WiseOwl COBOL-appropriate
    /// values so the CCVS conformance programs compile.
    /// </summary>
    public string? NistTestName { get; init; }

    /// <summary>
    /// The dialect level (ISO year) the parser admits: <c>85</c>, <c>2002</c>, <c>2014</c>, or <c>2023</c>.
    /// Higher levels enable the post-85 grammar (OO, JSON/XML, generics, …). Defaults to COBOL-85, the level
    /// the NIST CCVS corpus targets.
    /// </summary>
    public int DialectLevel { get; init; } = 85;

    /// <summary>The strict/permissive severity axis (the P2.7 flip) as it applies to PREPROCESSOR-level
    /// removal gates (the W3 VCR 2/4/94 threading, DEVLOG 598): removed = error strict / warning permissive.
    /// Defaults strict, matching <c>EditionContext</c>.</summary>
    public bool Permissive { get; init; }

    /// <summary>The reference format the compilation group starts in (the CLI's <c>--source-format</c>) — fixed form unless selected otherwise, ISO §2023:7.3.24.3 GR2 "The default reference format of a compilation
    /// group is fixed form". See <see cref="Preprocessor.InitialReferenceFormat"/>.</summary>
    public Preprocessor.InitialReferenceFormat InitialFormat { get; init; } = Preprocessor.InitialReferenceFormat.Fixed;

    /// <summary>The compilation's AMBIENT-INPUT record: the source read, every copybook probe and
    /// read, every environment variable a directive consulted. A driver that must record reads it makes BEFORE the
    /// front end (the source-existence probe, the NIST copy library) passes its own instance here.</summary>
    public CompilationInputs Inputs { get; init; } = new();

    /// <summary>Whether the compilation asks for a source listing (DESIGN-listing.md sections 4.4 and 9): only then does each run
    /// of the text stages record a <see cref="Preprocessor.TextStageTrace"/> and does the parse collect its
    /// <see cref="SourceUnitFacts"/>. False (the default) does no listing work at all.</summary>
    public bool RecordsListing { get; init; }
}
