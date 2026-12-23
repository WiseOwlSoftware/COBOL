// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>The procedure-names of ONE source element (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10) step 9):
/// the paragraph-names and section-names of the program (or function) and of each of its methods, and each section's own
/// paragraph-names, with THE ONE §2023:8.4.2.2 procedure-name resolution. The element's table composes it
/// (<see cref="SymbolTable.Procedures"/>) and its typed funnel <see cref="SymbolTable.IdentifyProcedure"/> asks
/// <see cref="ProcedureNamed"/>; it enters each declaration through the element's <see cref="ElementEntries"/>.</summary>
internal sealed class ProcedureNames(ElementEntries entries)
{
    /// <summary>One source element's procedure-names: the program's (or function's), or one method's.</summary>
    private sealed class ProcedureScope
    {
        public ProcedureDefinitions<ParagraphDefinition> Paragraphs { get; } = new();
        public ProcedureDefinitions<SectionInfo> Sections { get; } = new();
    }

    /// <summary>The headers the program's (or function's) procedure division writes, read before its data division binds: the name
    /// set's row (<see cref="NameSet"/>). A method's are its <see cref="MethodTier.ProcedureHeaders"/>.</summary>
    internal WrittenProcedureNames Headers { get; } = new();

    /// <summary>The procedure-names of the program (or function) outside every method.</summary>
    private readonly ProcedureScope _procedures = new();

    /// <summary>Each method's own procedure-names: a method definition is its own source element (§2023:11.7.1, §2023:3.164),
    /// and §2023:8.4.6.1 confines paragraph-names and section-names to the element that declares them, so sibling methods may reuse
    /// a name and a cross-method reference identifies nothing.</summary>
    private readonly Dictionary<OoMethodScope, ProcedureScope> _methodProcedures = new(ReferenceEqualityComparer.Instance);

    /// <summary>Each section's own paragraph-names, for a reference qualified by the section (§2023:8.4.2.2.2 format 4) and for
    /// rule 6's in-section answer.</summary>
    private readonly Dictionary<SectionInfo, ProcedureDefinitions<ParagraphDefinition>> _sectionParagraphs = new(ReferenceEqualityComparer.Instance);

    private ProcedureScope ProceduresOf(OoMethodScope? method)
    {
        if (method is null) return _procedures;
        if (!_methodProcedures.TryGetValue(method, out var scope)) _methodProcedures[method] = scope = new();
        return scope;
    }

    private ProcedureDefinitions<ParagraphDefinition>? ParagraphsIn(SectionInfo section) => _sectionParagraphs.GetValueOrDefault(section);

    /// <summary>Declares the paragraph-name <paramref name="name"/> at <paramref name="pc"/>: in its method's scope when it is in a
    /// method body (else the program's), and in its section's own map when it is in one. A repeated spelling is kept.
    /// Each declaration is an entry of its own, at the header's word (<paramref name="header"/>).</summary>
    internal void DeclareParagraph(string name, Core.ProcedureNameContext header, int pc, SectionInfo? section, OoMethodScope? method)
    {
        CobolName key = NameKeys.Key(name);
        var paragraph = new ParagraphDefinition(pc);
        entries.Enter(NameClass.Procedure, name, NameKeys.PositionOf(header.Start), paragraph, CobolWordRule.WrittenSpelling(header.Start, name));
        ProceduresOf(method).Paragraphs.Declare(key, paragraph);
        if (section is null) return;
        if (!_sectionParagraphs.TryGetValue(section, out var paragraphs)) _sectionParagraphs[section] = paragraphs = new();
        paragraphs.Declare(key, paragraph);
    }

    /// <summary>Declares the section-name of <paramref name="section"/>, written at <paramref name="header"/>, in its method's scope when
    /// it is in a method body.</summary>
    internal void DeclareSection(SectionInfo section, Core.ProcedureNameContext header, OoMethodScope? method)
    {
        entries.Enter(NameClass.Procedure, section.Name, NameKeys.PositionOf(header.Start), section, CobolWordRule.WrittenSpelling(header.Start, section.Name));
        ProceduresOf(method).Sections.Declare(NameKeys.Key(section.Name), section);
    }

    /// <summary>The candidates several procedures carry, with each one's entry (the paragraphs', then the sections').</summary>
    private ProcedureCandidates Candidates(ProcedureAmbiguityRule rule, string name, IReadOnlyList<ParagraphDefinition> paragraphs,
        IReadOnlyList<SectionInfo> sections, SectionInfo? section) =>
        new(rule, name, [.. paragraphs.Select(static p => p.Pc)], sections, section,
            [.. paragraphs.Select(p => entries.EntryOf(p)), .. sections.Select(s => entries.EntryOf(s))]);

    /// <summary>The procedure-name <paramref name="written"/> denotes from <paramref name="site"/>: a <see cref="ParagraphDefinition"/>
    /// or a <see cref="SectionInfo"/>, the <see cref="ProcedureCandidates"/> when it denotes several, or null when it denotes none.
    /// ⛔ THE ONE §2023:8.4.2.2 procedure-name resolution, one body for every scope: an explicit
    /// <c>IN/OF section-name</c> qualifier resolves against the paragraphs of EVERY section carrying that name (§2023:8.4.2.2.2 format 4;
    /// §1985:IV.4.3.8.1 SRL2.1 tests the whole reference, "a sequence of qualifiers which precludes any ambiguity of reference", so a
    /// duplicated section-name qualifies a paragraph that lies in one of them). Unqualified: first a
    /// paragraph of the CONTAINING section (§2023:8.4.2.2.1 SR6, valid while that section declares it once: §2023:8.4.2.2.3 SR7,
    /// "If explicitly referenced, a paragraph-name shall not be duplicated within a section", tested here at the reference because
    /// an unreferenced duplicate is legal), then the whole source element, where rule 1 decides over paragraphs and sections
    /// together, because §2023:14.4.1 makes a procedure-name "a word used to refer to a paragraph or section" — save that a
    /// nonunique name whose every candidate is a paragraph of ONE section is SR7's duplicate wherever the reference stands
    /// (<see cref="SoleSectionDeclaring"/>).</summary>
    internal ProcedureIdentification? ProcedureNamed(ParserRuleContext written, ProcedureSite site)
    {
        if (ProcedureWords(written) is not var (head, qualifier)) return null;
        var scope = ProceduresOf(site.Method);
        CobolName name = NameKeys.Key(head);
        if (qualifier is not null)
        {
            CobolName q = NameKeys.Key(qualifier);
            if (!scope.Sections.TryResolve(q, out _)) return null;
            return QualifiedParagraph(scope, q, name, head);
        }

        if (site.Section is { } containing && ParagraphsIn(containing) is { } local && local.TryResolve(name, out var inContaining))
            return local.IsDuplicated(name)
                ? new AmbiguousProcedure(Candidates(ProcedureAmbiguityRule.InSectionDuplicate, head, local.Definitions(name), [], containing))
                : Paragraph(inContaining);

        int candidates = scope.Paragraphs.CountOf(name) + scope.Sections.CountOf(name);
        if (candidates == 0) return null;
        if (candidates > 1)
            return SoleSectionDeclaring(scope, name) is { } only
                ? new AmbiguousProcedure(Candidates(ProcedureAmbiguityRule.InSectionDuplicate, head, scope.Paragraphs.Definitions(name), [], only))
                : new AmbiguousProcedure(Candidates(ProcedureAmbiguityRule.Qualification, head,
                    scope.Paragraphs.Definitions(name), scope.Sections.Definitions(name), null));
        if (scope.Paragraphs.TryResolve(name, out var paragraph)) return Paragraph(paragraph);
        return scope.Sections.TryResolve(name, out var named) ? new IdentifiedSection(named, entries.EntryOf(named)) : null;
    }

    /// <summary>The one section that declares EVERY candidate of an unqualified, nonunique <paramref name="name"/>, or null. When
    /// no section-name carries the spelling and all its paragraphs lie in one section, the reference — from wherever it is
    /// written — breaks §2023:8.4.2.2.3 SR7 (§1985:IV.4.3.8.1 SRL2.6), "If explicitly referenced, a paragraph-name shall not be
    /// duplicated within a section": the rule is conditioned on the reference, not on where it stands, and no qualifier
    /// repairs it, since the only one a paragraph-name takes is the section-name every candidate shares (kb/Work PB7372).
    /// Paragraphs spread over several sections, or a section of the same name, are the rule-1 case a qualifier can resolve.</summary>
    private SectionInfo? SoleSectionDeclaring(ProcedureScope scope, CobolName name)
    {
        if (scope.Sections.CountOf(name) != 0) return null;
        var paragraphs = scope.Paragraphs.Definitions(name);
        foreach (var (section, inSection) in _sectionParagraphs)
            if (inSection.CountOf(name) == paragraphs.Count
                && paragraphs.All(p => inSection.Definitions(name).Contains(p)))
                return section;
        return null;
    }

    /// <summary>The paragraph <c>name IN q</c> denotes (§2023:8.4.2.2.2 format 4): the paragraphs named <paramref name="name"/> in every
    /// section named <paramref name="q"/>. Exactly one is that paragraph; none is null; several are ambiguous, which no qualifier
    /// separates, since a paragraph-name takes only its section-name and every candidate carries it. Several in ONE section is
    /// §2023:8.4.2.2.3 SR7's duplicate; several across sections is a nonunique paragraph reference.</summary>
    private ProcedureIdentification? QualifiedParagraph(ProcedureScope scope, CobolName q, CobolName name, string head)
    {
        var sections = scope.Sections.Definitions(q);
        var paragraphs = new List<ParagraphDefinition>();
        SectionInfo? only = null;
        bool oneSection = true;
        foreach (var section in sections)
        {
            if (ParagraphsIn(section) is not { } inSection) continue;
            var here = inSection.Definitions(name);
            if (here.Count == 0) continue;
            if (only is not null) oneSection = false;
            only = section;
            paragraphs.AddRange(here);
        }
        if (paragraphs.Count == 0) return null;
        if (paragraphs.Count == 1) return Paragraph(paragraphs[0]);
        return oneSection
            ? new AmbiguousProcedure(Candidates(ProcedureAmbiguityRule.InSectionDuplicate, head, paragraphs, [], only))
            : new AmbiguousProcedure(Candidates(ProcedureAmbiguityRule.QualifiedParagraph, head, paragraphs, [], sections[0]));
    }

    /// <summary>Whether <paramref name="name"/> is declared as a paragraph-name or a section-name in the scope of the method whose DATA scope is
    /// <paramref name="active"/> (the program's when null), whatever its qualifiers reach: a declaration question that chooses between two
    /// MESSAGES (a name of the wrong kind, a name no scope shows), never which declaration a reference names. A method's procedure-names are
    /// its own (§2023:8.4.6.1), so a name only a sibling method declares is not declared here.</summary>
    internal bool Declares(string name, OoMethodDataScope? active)
    {
        ProcedureScope? scope = active is null ? _procedures
            : _methodProcedures.FirstOrDefault(m => ReferenceEquals(m.Key.Data, active)).Value;
        if (scope is null) return false;
        CobolName key = NameKeys.Key(name);
        return scope.Paragraphs.CountOf(key) + scope.Sections.CountOf(key) > 0;
    }

    /// <summary>The one paragraph a procedure-name identifies, with the entry its definition made.</summary>
    private IdentifiedParagraph Paragraph(ParagraphDefinition paragraph) => new(paragraph, entries.EntryOf(paragraph));

    /// <summary>The head and the qualifier of a written procedure-name, read from the context's CHILDREN, never its glued text
    /// (<c>PAR-1A OF SEC-1</c> would read as one unmatchable word). A <c>procedureName</c> is <c>word</c> or <c>word OF section</c>; a
    /// USE FOR DEBUGGING operand is spelled as a <c>dataReference</c> because the phrase also admits file-, cd- and data-names, so its
    /// procedure-name shapes are its word alone or its word with one qualification and nothing else (a subscript, a reference
    /// modifier or a property is no procedure-name); any other context names a procedure when it is one word.</summary>
    private static (string Head, string? Qualifier)? ProcedureWords(ParserRuleContext written) => written switch
    {
        Core.ProcedureNameContext pn => (ProcedureNameShape.Head(pn), ProcedureNameShape.Qualifier(pn)),
        Core.DataReferenceContext operand => operand.cobolWord() is not { } head ? null
            : operand.dataReferenceSuffix() switch
            {
                [] => (head.GetText(), null),
                [{ } only] when only.qualification() is { } q && q.subscriptPart().Length == 0 && q.refModPart().Length == 0
                    => (head.GetText(), q.cobolWord().GetText()),
                _ => null,
            },
        _ => NameKeys.WordOf(written) is { } word ? (word.Word, null) : null,
    };
}
