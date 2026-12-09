// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using static WiseOwl.Cobol.Compiler.Binding.FileControlKeyRules;
using static WiseOwl.Cobol.Compiler.Binding.FileEntryFormats;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ THE ONE SCREEN OF A FILE CONTROL ENTRY (kb/Work PB699, PB742; moved out of <see cref="FileControlKeyRules"/> by kb/Work
/// PB6502): the driver that runs the rows <see cref="FileControlKeyRules.RulesFor"/> holds at the edition compiled, and the general
/// format's required clauses (<see cref="FileEntryFormats.RequiredClauses"/>), over one entry. Called once per file from
/// <c>FileControlBinder.ResolveFiles</c>; why the rules are the entry's and not a statement's is <see cref="FileControlKeyRules"/>'
/// opening paragraph.</summary>
internal static class FileControlKeyScreen
{
    /// <summary>Screen one file control entry against every rule of its organization. Called once per file from
    /// <c>FileControlBinder.ResolveFiles</c>, so a file is reported once however many statements name it — the
    /// one-report-per-file property the old per-verb memo (<c>_keyedCheckedFiles</c>) existed to provide, now a
    /// consequence of WHERE the screen runs rather than a set the screen has to carry.</summary>
    /// <remarks>A key operand already REFUSED and reported while it was resolved (<see cref="FileKeyOperand.Refused"/>) is one no
    /// rule here may speak about again: a §2023:8.4.2.2.3 SR1 ambiguity (kb/Work PB978 — two items ARE described), and an operand the
    /// capture refused for its written SHAPE (a subscript or reference-modifier, COBOL2024 — kb/Work PB481), recorded as written and
    /// so naming no item. Either has no item, and SR2's "references nothing described" would be a false second verdict about it. The
    /// mark is the operand's own, so of two operands that share a spelling only the refused one is skipped.</remarks>
    public static void Screen(FileModel file, EditionContext edition)
    {
        // ⛔ A SORT-MERGE FILE IS SCREENED, and the rules that speak about it say so in their own ScreenedOn set.
        // This method used to open with `if (file.IsSortMerge) return;` and a comment observing that an SD whose
        // SELECT writes ORGANIZATION INDEXED breaks §2023:12.4.5.2 SR8 — a rule the table did not then carry. It does
        // now, so a global veto here would silence exactly the two rows written for the case (kb/Work PB742).
        // The kind is computed ONCE per entry; every row's set is tested against it.
        var kind = KindOf(file);
        var rules = RulesFor(edition.Edition);
        // The clauses an entry may not write after ASSIGN at all come first (the 1985 sort-merge entry, §1985:XI.2.3.3 SR2): the
        // program hears which clauses its entry may not have before anything about the one it may.
        ScreenRole(file, edition, rules, kind, FileKeyRole.ClauseBeyondAssign);
        // ⛔ THE ASSIGN CLAUSE'S FORMAT-LEVEL REFUSALS (kb/Work PB5587, PB5565): a figurative constant or a numeric literal as
        // literal-1 (the two arms of §2023:12.4.5.2 SR4, COBOL2645) and a list the SR5 determination does not allow
        // (COBOL2256) are 2023 rules. An entry that may write nothing after ASSIGN — the 1985 sort-merge entry, whose row is in
        // force exactly there — has none of them (§1985:XI.2.3.2 prints `ASSIGN TO {implementor-name-1 | literal-1} …`,
        // §1985:XI.2.3.3 restricts only what may follow the ASSIGN clause), so the entry's kind decides, here, where it is known.
        if (!HasApplicableRule(rules, file, kind, FileKeyRole.ClauseBeyondAssign))
            foreach (var (code, cursor, before, rule2023, after) in file.EntryShapeFindings)
            {
                using var at = edition.At(cursor);
                edition.Error(code, before + edition.Edition.CiteRule(AssignTargetRule.Rule1985Of(file.Organization), rule2023) + after);
            }
        // The entry's REQUIRED members first (§2023:12.4.5.1: a clause printed with no bracket): an entry that lacks its
        // ASSIGN clause is told so before any rule over the clauses it did write.
        foreach (var required in RequiredClauses)
        {
            if ((required.ScreenedOn & kind) == 0 || !required.Applies(file) || required.Written(file)) continue;
            using var at = edition.At(file.EntryAt);   // the ABSENCE of a clause has nothing but the entry to point at
            edition.Error(DiagnosticCatalog.FileControlClauseRequired,
                $"{required.KindFace}file '{file.CobolName}' has no {required.Face} clause ("
                + edition.Edition.CiteRule($"{FileControlFormat1985(kind)}", $"§2023:12.4.5.1 {required.FormatsFace}")
                + $": the {required.Face} clause is printed with no bracket around it, so the "
                + "entry shall specify it)");
        }
        foreach (var role in Roles) ScreenRole(file, edition, rules, kind, role);
    }

    /// <summary>Every row of <paramref name="role"/> in <paramref name="rules"/> over every operand the role contributes. Role-outer:
    /// each role's operands are enumerated ONCE for all of its rules, so a file control entry costs one iterator per role rather
    /// than one per rule.</summary>
    private static void ScreenRole(
        FileModel file, EditionContext edition, ImmutableArray<FileControlKeyRule> rules, FileKinds kind, FileKeyRole role)
    {
        if (!HasApplicableRule(rules, file, kind, role)) return;   // a relative entry never enumerates a RECORD KEY
        foreach (var op in FileKeyOperands.Operands(file, role, edition.Edition))
        {
            if (op is { Item: null, Refused: true }) continue;
            foreach (var rule in rules)
            {
                if (rule.Role != role || (rule.ScreenedOn & kind) == 0 || !rule.Applies(file) || !rule.Violated(file, op)) continue;
                using var _ = edition.At(file.ClauseOrEntryAt(op.At));
                edition.Error(rule.Diagnostic, rule.Message(file, op));
                // A refused RELATIVE KEY item is no key the file's statements may be judged against (kb/Work PB6041):
                // START's SR4/SR5 identity would otherwise tell the program to name the very item this rule refuses.
                if (role == FileKeyRole.RelativeKey && op.Name is not null) file.RelativeKeyRefused = true;
            }
        }
    }

    /// <summary>The one <see cref="FileKinds"/> member this entry IS. A file described by a sort-merge file
    /// description entry is <see cref="FileKinds.SortMerge"/> whatever its ORGANIZATION clause said: §2023:12.4.5.1
    /// Format 4 gives it no organization to be, and every rule that cares about the clause it nonetheless wrote
    /// reads it from the <see cref="FileModel"/> directly.</summary>
    private static FileKinds KindOf(FileModel file) =>
        file.IsSortMerge ? FileKinds.SortMerge : (FileKinds)(1 << (int)file.Organization);

    /// <summary>Whether any rule of <paramref name="role"/> is in force for this entry — the file's kind and the
    /// entry-level precondition, both cheap, tested before an operand is materialized.</summary>
    private static bool HasApplicableRule(
        ImmutableArray<FileControlKeyRule> rules, FileModel file, FileKinds kind, FileKeyRole role)
    {
        foreach (var rule in rules)
            if (rule.Role == role && (rule.ScreenedOn & kind) != 0 && rule.Applies(file)) return true;
        return false;
    }

    /// <summary>The roles, in the order a program hears about them — the §2023:12.4.5.1 format order (prime key,
    /// alternate keys, relative key), with the ENTRY last because its rule is about what the others add up to. The clauses written
    /// past ASSIGN (<see cref="FileKeyRole.ClauseBeyondAssign"/>) are screened before all of them, in <see cref="Screen"/>.</summary>
    private static readonly FileKeyRole[] Roles =
        [FileKeyRole.PrimeRecordKey, FileKeyRole.AlternateRecordKey, FileKeyRole.RelativeKey, FileKeyRole.Entry];
}
