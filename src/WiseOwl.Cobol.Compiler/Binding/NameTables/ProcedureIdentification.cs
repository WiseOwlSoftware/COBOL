// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// What <see cref="SymbolTable.IdentifyProcedure"/> found for a written procedure-name, the one identification whose answer IS a
/// sum (docs/rearchitecture/DESIGN-architecture-review.md sections 8.3 (10) and 8.5; kb/Work PB6274): a paragraph
/// (<see cref="IdentifiedParagraph"/>), a section (<see cref="IdentifiedSection"/>), or the candidates of a name several
/// procedures carry (<see cref="AmbiguousProcedure"/>), which the reference reports (kb/Work PB466). Closed, so its one reader
/// switches over the three cases with no default arm. Only the table makes one (<c>NameTableOwnershipDriftTests</c>).
/// </summary>
internal closed record ProcedureIdentification
{
    /// <summary>The entry the occurrence of the reference joins: the procedure's, or none for candidates (several, or none,
    /// identify nothing and record no occurrence: DESIGN-listing.md section 6.7.1).</summary>
    internal abstract SymbolId Entry { get; }
}

/// <summary>A procedure-name that identifies one paragraph, with the entry its definition made.</summary>
internal sealed record IdentifiedParagraph : ProcedureIdentification
{
    internal IdentifiedParagraph(ParagraphDefinition paragraph, SymbolId id)
    {
        IdentifiedEntry.Require(NameClass.Procedure, paragraph, id);
        Paragraph = paragraph;
        Id = id;
    }

    public ParagraphDefinition Paragraph { get; }

    public SymbolId Id { get; }

    internal override SymbolId Entry => Id;
}

/// <summary>A procedure-name that identifies one section, with the entry its header made.</summary>
internal sealed record IdentifiedSection : ProcedureIdentification
{
    internal IdentifiedSection(SectionInfo section, SymbolId id)
    {
        IdentifiedEntry.Require(NameClass.Procedure, section, id);
        Section = section;
        Id = id;
    }

    public SectionInfo Section { get; }

    public SymbolId Id { get; }

    internal override SymbolId Entry => Id;
}

/// <summary>A procedure-name that several procedures carry: its candidates, each with its entry.</summary>
internal sealed record AmbiguousProcedure : ProcedureIdentification
{
    internal AmbiguousProcedure(ProcedureCandidates candidates)
    {
        IdentifiedEntry.Require(NameClass.Procedure, candidates, default);
        Candidates = candidates;
    }

    public ProcedureCandidates Candidates { get; }

    /// <summary>A set of exactly one candidate joins that candidate's entry; any other set joins none.</summary>
    internal override SymbolId Entry => Candidates.Ids is [var only] ? only : default;
}
