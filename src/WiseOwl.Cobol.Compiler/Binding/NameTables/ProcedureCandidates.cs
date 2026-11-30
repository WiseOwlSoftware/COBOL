// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Procedure;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>What a procedure-name identified when it identified MORE THAN ONE procedure (kb/Work PB466): the rule the reference
/// broke, the spelling it broke it with (the head, or the qualifier when the qualifier is what is duplicated), every candidate in
/// declaration order (paragraphs by pc, then sections), and, for §2023:8.4.2.2.3 SR7, the section that declares the paragraph twice.
/// It names candidates, not one symbol, so it is no identification: the procedure table describes the candidates for the message
/// (<c>ProcedureTableBuilder</c>) and listing step 7b records no occurrence for it. <see cref="Ids"/> are the candidates' entries,
/// the paragraphs' then the sections'.</summary>
internal sealed record ProcedureCandidates(
    ProcedureAmbiguityRule Rule, string Name, IReadOnlyList<int> Paragraphs, IReadOnlyList<SectionInfo> Sections, SectionInfo? Section,
    IReadOnlyList<SymbolId> Ids) : ICandidateEntries;
