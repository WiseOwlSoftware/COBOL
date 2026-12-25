// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using static WiseOwl.Cobol.Compiler.Binding.FileControlKeyRules;
using static WiseOwl.Cobol.Compiler.Binding.FileEntryFormats;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ THE ONE SCREEN OF A FILE CONTROL ENTRY: the driver that runs the rows <see cref="FileControlKeyRules.RulesFor"/> holds at the edition compiled, and the general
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
    /// rule here may speak about again: a §2023:8.4.2.2.3 SR1 ambiguity (two items ARE described), and an operand the
    /// capture refused for its written SHAPE (a subscript or reference-modifier, COBOL2024), recorded as written and
    /// so naming no item. Either has no item, and SR2's "references nothing described" would be a false second verdict about it. The
    /// mark is the operand's own, so of two operands that share a spelling only the refused one is skipped.</remarks>
    public static void Screen(FileModel file, EditionContext edition)
    {
        // ⛔ A SORT-MERGE FILE IS SCREENED, and the rules that speak about it say so in their own ScreenedOn set.
        // This method does not open with `if (file.IsSortMerge) return;`: an SD whose
        // SELECT writes ORGANIZATION INDEXED breaks §2023:12.4.5.2 SR8, a rule the table carries,
        // so a global veto here would silence exactly the two rows written for the case.
        // The kind is computed ONCE per entry; every row's set is tested against it.
        var kind = KindOf(file);
        var rules = RulesFor(edition.Edition);
        ScreenAccessMode(file, edition);
        // The clauses an entry may not write after ASSIGN at all come first (the 1985 sort-merge entry, §1985:XI.2.3.3 SR2): the
        // program hears which clauses its entry may not have before anything about the one it may.
        ScreenRole(file, edition, rules, kind, FileKeyRole.ClauseBeyondAssign);
        // ⛔ THE ASSIGN CLAUSE'S FORMAT-LEVEL REFUSALS: a figurative constant or a numeric literal as
        // literal-1 (the two arms of §2023:12.4.5.2 SR4, COBOL2645) and a list the SR5 determination does not allow
        // (COBOL2256) are 2023 rules. An entry that may write nothing after ASSIGN — the 1985 sort-merge entry, whose row is in
        // force exactly there — has none of them (§1985:XI.2.3.2 prints `ASSIGN TO {implementor-name-1 | literal-1} …`,
        // §1985:XI.2.3.3 restricts only what may follow the ASSIGN clause), so the entry's kind decides, here, where it is known.
        if (!HasApplicableRule(rules, file, kind, FileKeyRole.ClauseBeyondAssign))
            foreach (var (code, cursor, before, rule, after) in file.EntryShapeFindings)
            {
                using var at = edition.At(cursor);
                edition.Error(code, before + AssignTargetRule.SyntaxRule(edition.Edition, AssignTargetRule.Rule1985Of(file), rule) + after);
            }
        // The entry's REQUIRED members first (§2023:12.4.5.1: a clause printed with no bracket): an entry that lacks its
        // ASSIGN clause is told so before any rule over the clauses it did write.
        foreach (var required in RequiredClauses)
        {
            if ((required.ScreenedOn & kind) == 0 || !required.Applies(file) || required.Written(file)) continue;
            if (required.Role is { } key) NoteRefusal(file, new FileKeyOperand(key, required.Face, null, null, file.EntryAt, edition.Edition));
            using var at = edition.At(file.EntryAt);   // the ABSENCE of a clause has nothing but the entry to point at
            edition.Error(DiagnosticCatalog.FileControlClauseRequired,
                $"{required.KindFace}file '{file.DisplayName}' has no {required.Face} clause ("
                + edition.Edition.CiteRule($"{FileControlFormat1985(kind)}", $"§2023:12.4.5.1 {required.FormatsFace}",
                    y2002: $"§2002:12.3.4.1 {required.FormatsFace}", y2014: $"§2014:12.4.4.1 {required.FormatsFace}")
                + $": the {required.Face} clause is printed with no bracket around it, so the "
                + "entry shall specify it)");
        }
        foreach (var role in Roles) ScreenRole(file, edition, rules, kind, role);
    }

    /// <summary>⛔ ISO §2023:12.4.5.5.2 SR2 — "The DYNAMIC and RANDOM phrases shall not be specified for a sequential file." The rule
    /// constrains the ENTRY, whether or not the file is ever read, written or started, and the general format says the same: the
    /// entry of a sequential file prints ACCESS MODE IS SEQUENTIAL alone.
    /// <para>The organization may be unwritten: "When the ORGANIZATION clause is not specified, sequential organization with the
    /// RECORD SEQUENTIAL phrase is implied" (§2023:12.4.5.10.3 GR6; §1985:VII.2.6.3 GR3), and LINE SEQUENTIAL is a sequential
    /// file (§2023:12.4.5.10.3 GR2, GR3; §2023:12.4.5.2 SR11), so <see cref="FileModel.IsSequential"/> covers the three. The predicate names
    /// the two phrases the rule names and does not negate SEQUENTIAL.</para>
    /// <para>A SORT-MERGE FILE IS NOT ASKED: its entry has no ACCESS MODE clause at all (§1985:XI.2.3.3 SR2, §2023:12.4.5.2 SR13), and the row
    /// for that rule is the one report of the clause. That the file is one is known from its file description entry, which is why this
    /// is asked here and not where the entry's clauses are captured.</para>
    /// <para>Without the rule a sequential file could have the RANDOM access mode, and a READ of it would be bound as a random read of a
    /// file that has no keys (§2023:14.9.30.3 SR8, SR9; §2023:14.9.30.4 GR19).</para></summary>
    private static void ScreenAccessMode(FileModel file, EditionContext edition)
    {
        if (file.IsSortMerge || !file.IsSequential || file.AccessMode is not (FileAccessMode.Random or FileAccessMode.Dynamic)) return;
        file.KindUndecided = true;   // the clause belongs to another organization's entry
        using var _ = edition.At(file.ClauseOrEntryAt(file.AccessModeAt));
        edition.Error(DiagnosticCatalog.AccessModeNotSequentialOnSequentialFile,
            $"file '{file.DisplayName}': ACCESS MODE IS {file.AccessMode.ToString().ToUpperInvariant()} may not be "
            + $"specified for a sequential file — this entry's organization is "
            + file.OrganizationFace(edition.Edition)
            + " (" + edition.Edition.CiteRule(
                "§1985:VII.2.4.2, whose ACCESS MODE clause for a sequential file prints SEQUENTIAL alone",
                "§2023:12.4.5.5.2 SR2",
                y2002: "§2002:12.3.4.4.2 SR2",
                y2014: "§2014:12.4.4.4.2 SR2") + ")");
    }

    /// <summary>Every row of <paramref name="role"/> in <paramref name="rules"/> over every operand the role contributes. Role-outer:
    /// each role's operands are enumerated ONCE for all of its rules, so a file control entry costs one iterator per role rather
    /// than one per rule.</summary>
    private static void ScreenRole(
        FileModel file, EditionContext edition, ImmutableArray<FileControlKeyRule> rules, FileKinds kind, FileKeyRole role)
    {
        if (!HasApplicableRule(rules, file, kind, role)) return;   // a relative entry never enumerates a RECORD KEY
        // The entry's clauses belong to entries of different organizations, and a report said so: which key clauses it should have is not known.
        bool contradicted = file.KindUndecided;
        foreach (var op in FileKeyOperands.Operands(file, role, edition.Edition))
        {
            if (op is { Item: null, Refused: true }) continue;
            foreach (var rule in rules)
            {
                if (rule.Role != role || (rule.ScreenedOn & kind) == 0 || !rule.Applies(file) || !rule.Violated(file, op)) continue;
                NoteRefusal(file, op);
                if (contradicted && role is not (FileKeyRole.Entry or FileKeyRole.ClauseBeyondAssign)) break;
                using var _ = edition.At(file.ClauseOrEntryAt(op.At));
                edition.Error(rule.Diagnostic, rule.Message(file, op));
                if (role is not FileKeyRole.Entry) break;   // a refused operand is judged by no further rule; each entry row is about another clause
            }
        }
    }

    /// <summary>What a refusal of <paramref name="op"/> leaves undecided for the rules that ask about the file elsewhere. A refused or missing key is no
    /// key a statement may be judged against (START's SR5 identity and READ's SR11 would tell the program to name the very item
    /// refused); a key clause the entry's organization does not have, or a sort-merge file's entry in the format of another file, leaves the
    /// kind of file undecided (<see cref="FileModel.KindUndecided"/>).</summary>
    private static void NoteRefusal(FileModel file, FileKeyOperand op)
    {
        switch (op.Role)
        {
            case FileKeyRole.PrimeRecordKey: file.RecordKeyRefused = true; break;
            case FileKeyRole.AlternateRecordKey: file.AlternateKeyNames[op.Ordinal].Refused = true; break;
            case FileKeyRole.RelativeKey: file.RelativeKeyRefused = true; break;
        }
        file.KindUndecided |= op.Role switch
        {
            FileKeyRole.PrimeRecordKey or FileKeyRole.AlternateRecordKey => file.Organization != FileOrganization.Indexed,
            FileKeyRole.RelativeKey => file.Organization != FileOrganization.Relative,
            _ => file.IsSortMerge && SpecifiesFormatOfAnotherFile(file),
        };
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
