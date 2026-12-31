// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One syntax rule of the file control entry stated about a key clause.</summary>
/// <param name="RuleId">The traceability-inventory row this rule closes (<c>SR-12.4.5.12.3-1</c>). The drift test
/// keys on this. A requirement a general format states rather than a numbered rule (an unbracketed clause) has
/// no id and is a <see cref="RequiredClause"/>, not a row.</param>
/// <param name="Clause">The clause number, exactly as <c>scripts/spec/cite.py --check</c> takes it.</param>
/// <param name="Citation">The citation as it appears in the shipped diagnostic: clause plus printed ordinal.</param>
/// <param name="RuleText">A verbatim span of the printed rule, long enough to identify it. The drift test asserts
/// this span is inside <paramref name="Clause"/>'s own region of the 2023 standard's text, so an inherited or
/// drifted clause number turns a test red instead of shipping.</param>
/// <param name="ScreenedOn">The SET of file kinds this rule is in force over. For a rule stated inside a format
/// it is exactly that format's own kind (a RECORD KEY rule screens indexed files); for §2023:12.4.5.2 SR8/SR9 it is
/// disjoint from the format's kind, because those rules are about a clause written where its format does not
/// apply. See <see cref="FileKinds"/> for why it may not be a scalar.</param>
/// <param name="Role">Which clause of the entry the rule is stated about (<see cref="FileKeyRole.Entry"/> for a
/// rule stated about the entry itself).</param>
/// <param name="Applies">The entry-level precondition beyond the kind (an access mode, a present FD).</param>
/// <param name="Violated">Whether this operand breaks the rule.</param>
/// <param name="Message">The diagnostic body: what the operand IS, then the rule, then the citation.</param>
/// <param name="Code">The diagnostic this row reports under. Almost every row is COBOL0863's own subject
/// ("a file control entry's key clause breaks one of its syntax rules") which is why the code is a column with a
/// default rather than a parameter every row restates. §2023:12.4.5.2 SR8/SR9/SR11's second sentence and SR13 are the
/// exception: their subject is the file description entry, not a key clause, and their remedy is a different edit,
/// so they carry their own code (COBOL1900); SR11's FIRST sentence is about the file's organization and has
/// COBOL2912.</param>
internal sealed record FileControlKeyRule(
    string RuleId,
    string Clause,
    string Citation,
    string RuleText,
    FileKinds ScreenedOn,
    FileKeyRole Role,
    Func<FileModel, bool> Applies,
    Func<FileModel, FileKeyOperand, bool> Violated,
    Func<FileModel, FileKeyOperand, DiagnosticMessage> Message,
    DiagnosticDescriptor? Code = null)
{
    /// <summary>The editions whose text prints this row's rule (the one window type): a row is in force
    /// at an edition its window holds, so <c>FileControlKeyRules.RulesFor</c> is a filter by window and no site compares an edition year.
    /// A 2023 row holds every edition by default; a row whose 2023 words a lower edition does not print is windowed from the edition
    /// that does (the OCCURS bans of the three key clauses, 2023; the sort-merge sentences of §2023:12.4.5.2 SR8, SR9, SR11 and SR13, 2002,
    /// whose Format 4 the 1985 sort-merge entry is not). Each lower edition's own rows
    /// carry that edition's window alone (<c>Rules1985</c>, <c>Rules2002</c>, <c>Rules2014</c>).</summary>
    public EditionWindow Window { get; init; } = new(85);

    /// <summary>The <see cref="RuleId"/> of the 2023 rows a lower edition's row restates: the same obligation
    /// under that edition's numbering and wording, so the program is told the rule its edition prints and is not told twice.
    /// <c>FileControlKeyRules.RulesFor</c> drops, at an edition where this row is in force, the rows of that id reported under the
    /// same <see cref="Diagnostic"/> (<see cref="Replaces"/>): one 2023 rule id can hold two arms under two codes
    /// (§2023:12.4.5.2 SR11's sort-merge sentence, COBOL1900, and its organization sentence, COBOL2912), and a row replaces only the
    /// arm it restates.</summary>
    public string? Supersedes { get; init; }

    /// <summary>The relaxed rule that accepts what this row refuses, null for a row every mode enforces.</summary>
    public RelaxedRule? Relaxed { get; init; }

    /// <summary>The descriptor <see cref="FileControlKeyScreen.Screen"/> reports this row under.</summary>
    public DiagnosticDescriptor Diagnostic => Code ?? DiagnosticCatalog.FileKeyClauseRule;

    /// <summary>Whether this row replaces the 2023 row <paramref name="row"/> where this row is in force: <see cref="Supersedes"/> names
    /// its id and both report under one diagnostic.</summary>
    public bool Replaces(FileControlKeyRule row) => Supersedes == row.RuleId && Diagnostic.Code == row.Diagnostic.Code;
}
