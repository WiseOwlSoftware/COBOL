// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The ResolveRecordFormat pass (FilesResolved to FileRecordsScreened): the syntax rules of the FORMAT clause (ISO §2023:13.18.24.3; ISO/IEC
/// 1989:2002 §13.16.22.2) and of the SELECT WHEN clause (§2023:13.18.51.3; §2002:13.16.49.2), and the resolution of each SELECT WHEN
/// clause's condition-name to its level-88 entry.
/// <para><b>Placement.</b> The rules ask about a file's WHOLE record list (SR1 of both clauses, SR2 - SR6 of SELECT WHEN), the level-88 entries
/// beneath it (every condition-name exists only after the forest is built), the position, usage and size of the conditional variables
/// (the layout) and the file's RECORD clause (<see cref="FileModel.RecordSizeVaries"/>), so none can be asked while one entry binds. The
/// pass sits after <c>ResolveFilesPass</c>, which settles the file's RECORD clause and its records' association with the file.</para>
/// <para><b>What it settles for the emitter.</b> <see cref="SelectWhenSpec.Condition"/> of each clause, so the emitter compiles the
/// selector from the bound level-88 entries and never reads a name; and the refusals (<c>COBOL7342</c>, <c>COBOL7343</c>, <c>COBOL7344</c>)
/// of a file whose record plan cannot be built (<see cref="RecordPlans.UnplannableReason"/>).</para>
/// <para><b>Edition axis.</b> The rules are the same text at 2002, 2014 and 2023, cited by the edition's own numbers
/// (<see cref="RecordFormatCitations"/>); the clauses' introduction gate is <c>VersionConformancePass</c>'s.</para>
/// </summary>
internal sealed class ResolveRecordFormatPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "ResolveRecordFormat";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.FilesResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.FileRecordsScreened;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.RecordFormat;

    /// <summary>Screen every file description entry's records, then every other 01 entry that carries a SELECT WHEN clause.</summary>
    public void Run(DataBinder binder)
    {
        var inFiles = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        foreach (var file in binder.State.Files.Declared)
        {
            if (!file.HasFd || file.IsSortMerge) continue;
            foreach (var record in file.WrittenRecords) inFiles.Add(record);
            Screen(binder, file);
        }
        // §2023:13.18.51.4 GR2: a SELECT WHEN clause in the working-storage, local-storage or linkage section has no effect — but its
        // condition-name is a name, and a name that names nothing is refused wherever it is written.
        foreach (var root in binder.State.Forest.Roots)
            if (root.SelectWhen is { IsOther: false } sw && !inFiles.Contains(root))
            {
                using var _ = binder.Edition.At(sw.At);
                Identify(binder, root, sw);
            }
    }

    /// <summary>The level-88 entry the condition-name of <paramref name="record"/>'s SELECT WHEN clause identifies, or null, reported:
    /// the reference identifies exactly one, its qualifiers applied (§2023:8.4.2.2.3 SR1; COBOL1639, as every other reference), a name no
    /// level-88 entry answers is no condition-name (COBOL7343), and its subscripts are the ones a reference to the conditional variable
    /// takes (<see cref="DataNameOccurrences.ScreenOperandOccurrence"/>). An operand refused when it was captured is silent here.</summary>
    private static Condition88? Identify(DataBinder binder, DataItem record, SelectWhenSpec sw)
    {
        if (sw.Operand is not { } operand || binder.State.Clauses.RefusedClauseOperands.Contains(operand.Name)) return null;
        var edition = binder.Edition;
        var candidates = binder.Symbols.IdentifySelectWhenCondition(record, operand);
        if (candidates.Count == 0)
        {
            bool misqualified = operand.Qualifiers.Count > 0 && binder.Symbols.IdentifySelectWhenCondition(record, new WrittenDataName(operand.Name)).Count > 0;
            edition.Error(DiagnosticCatalog.SelectWhenClauseViolation,
                misqualified
                    ? $"SELECT WHEN {sw.Written}: {NameResolution.MisqualifiedConditionText(operand.Written, operand.SpelledName, operand.QualifiersAsWritten ?? operand.Qualifiers, edition.Edition)}"
                    : $"SELECT WHEN {sw.Written}: '{operand.Written}' is not the name of a level-88 entry (a SELECT WHEN clause names a condition-name, "
                      + $"{RecordFormatCitations.SelectWhen(edition.DialectLevel, "SR3")})");
            return null;
        }
        if (candidates.Count > 1)
        {
            edition.Error(DiagnosticCatalog.UndefinedReference,
                $"SELECT WHEN {sw.Written}: the condition-name '{operand.Written}' does not uniquely identify a level-88 — {candidates.Count} declarations match "
                + $"({edition.Edition.CiteRuleFrom2002("§2002:8.4.1.1 Format 2", "§2023:8.4.2.2 Format 2", y2014: "§2014:8.4.1.1 Format 2")} — qualification shall establish "
                + "uniqueness). Qualify by the conditional variable or its containing groups");
            return null;
        }
        var condition = candidates[0];
        return DataNameOccurrences.ScreenOperandOccurrence(condition.Parent, sw.Subscripts, "SELECT WHEN", sw.Written, edition) ? condition : null;
    }

    private static void Screen(DataBinder binder, FileModel file)
    {
        var edition = binder.Edition;
        int level = edition.DialectLevel;
        var records = file.WrittenRecords.ToList();
        bool translates = file.Format is not null || file.CodeSetRecordClass is not null;

        // ── SELECT WHEN: SR2 (all or none), then the name of each clause ──────────────────────────────────────────────
        bool anySelectWhen = records.Any(r => r.SelectWhen is not null);
        if (anySelectWhen)
            foreach (var record in records.Where(r => r.SelectWhen is null))
            {
                using var _ = edition.At(record);
                edition.Error(DiagnosticCatalog.SelectWhenClauseViolation,
                    $"record description entry '{record.DisplayName}' of file '{file.DisplayName}' has no SELECT WHEN clause, and a SELECT WHEN clause is specified for "
                    + $"another record description entry associated with the file: one shall be specified for all of them ({RecordFormatCitations.SelectWhen(level, "SR2")})");
            }
        var named = new Dictionary<Condition88, DataItem>(ReferenceEqualityComparer.Instance);
        for (int i = 0; i < records.Count; i++)
        {
            var record = records[i];
            if (record.SelectWhen is not { } sw) continue;
            using var _ = edition.At(sw.At);
            if (sw.IsOther)
            {
                // SR6: "The OTHER phrase may be specified only in the last record description entry associated with a given file."
                if (i != records.Count - 1)
                    edition.Error(DiagnosticCatalog.SelectWhenClauseViolation,
                        $"SELECT WHEN OTHER is in record description entry '{record.DisplayName}', which is not the last one associated with file '{file.DisplayName}' "
                        + $"({RecordFormatCitations.SelectWhen(level, "SR6")})");
                continue;
            }
            if (Identify(binder, record, sw) is not { } condition) continue;
            if (!FileKeyMatching.IsInRecordOfFile(file, condition.Parent))
            {
                edition.Error(DiagnosticCatalog.SelectWhenClauseViolation,
                    $"SELECT WHEN {sw.Written}: '{sw.Written}' is not a condition-name of a record description entry of file '{file.DisplayName}' "
                    + $"(the conditional variables of the condition-names of one file lie in its records, {RecordFormatCitations.SelectWhen(level, "SR4")})");
                continue;
            }
            sw.Condition = condition;
            // SR3: "A given condition-name-1 shall be specified in the SELECT WHEN clause of only one record description entry
            // associated with a given file-name."
            if (named.TryGetValue(sw.Condition, out var first))
                edition.Error(DiagnosticCatalog.SelectWhenClauseViolation,
                    $"SELECT WHEN {sw.Written} is specified in record description entry '{record.DisplayName}' and in '{first.DisplayName}' of file "
                    + $"'{file.DisplayName}' ({RecordFormatCitations.SelectWhen(level, "SR3")})");
            else named[sw.Condition] = record;
        }

        // SR4: every condition-name's conditional variable is at one position, with one usage and one size.
        VariableShape? reference = null;
        foreach (var record in records)
        {
            if (record.SelectWhen is not { Condition: { } cond } sw) continue;
            var shape = ShapeOf(cond.Parent, sw.Subscripts);
            using var _ = edition.At(sw.At);
            if (shape is null)
            {
                edition.Error(DiagnosticCatalog.SelectWhenClauseViolation,
                    $"SELECT WHEN {sw.Written}: its conditional variable '{cond.Parent.DisplayName}' has no one position in the record, so it cannot be "
                    + $"at the same position in every record description entry ({RecordFormatCitations.SelectWhen(level, "SR4")})");
                continue;
            }
            if (reference is not { } r) { reference = shape; continue; }
            if (shape.Value != r)
                edition.Error(DiagnosticCatalog.SelectWhenClauseViolation,
                    $"SELECT WHEN {sw.Written}: its conditional variable '{cond.Parent.DisplayName}' is {shape.Value.Describe()}, but "
                    + $"another condition-name of file '{file.DisplayName}' has a variable that is {r.Describe()}: all shall be at the same position, with the same "
                    + $"usage and the same size ({RecordFormatCitations.SelectWhen(level, "SR4")})");
        }

        if (file.Format is null)
        {
            if (translates && anySelectWhen) CheckLayouts(binder, file, records);
            return;
        }

        // ── FORMAT ───────────────────────────────────────────────────────────────────────────────────────────────────
        using var at = edition.At(file.FormatAt);
        // The file description entry's rule: "If the FORMAT clause is specified, variable-length records shall be specified for the file."
        if (!file.HasVariableLengthRecords)
            edition.Error(DiagnosticCatalog.FormatClauseViolation,
                $"file '{file.DisplayName}' has a FORMAT clause and its records are not variable-length: the RECORD clause shall say they vary, as RECORD IS VARYING or RECORD "
                + $"CONTAINS … TO … ({RecordFormatCitations.VariableLength(level)})");
        // SR1: "If more than one record description entry is associated with a file description entry in which the FORMAT clause is
        // specified, each of these record description entries shall contain a SELECT WHEN clause."
        if (records.Count > 1)
            foreach (var record in records.Where(r => r.SelectWhen is null))
            {
                using var _ = edition.At(record);
                edition.Error(DiagnosticCatalog.FormatClauseViolation,
                    $"record description entry '{record.DisplayName}' of file '{file.DisplayName}' has no SELECT WHEN clause, and the file has a FORMAT clause and more than one "
                    + $"record description entry ({RecordFormatCitations.Format(level, "SR1")})");
            }
        foreach (var record in records)
        {
            CheckFormatRecord(binder, record, file);
            // SR5: "If a FORMAT clause is specified for the file description entry, the conditional variable associated with
            // condition-name-1 shall be the first elementary data item in the record description entry."
            if (record.SelectWhen is { Condition: { } cond } sw
                && (!ReferenceEquals(FirstElementary(record), cond.Parent) || sw.Subscripts.Any(static s => s != 1)))
            {
                using var _ = edition.At(sw.At);
                edition.Error(DiagnosticCatalog.SelectWhenClauseViolation,
                    $"SELECT WHEN {sw.Written}: its conditional variable '{cond.Parent.DisplayName}' is not the first elementary data item of record description entry "
                    + $"'{record.DisplayName}', and file '{file.DisplayName}' has a FORMAT clause ({RecordFormatCitations.SelectWhen(level, "SR5")})");
            }
        }
        CheckLayouts(binder, file, records);
    }

    /// <summary>FORMAT SR2 and SR3 over one record description entry: no REDEFINES or RENAMES clause, and no data item of class index,
    /// message-tag, object or pointer. Also the REDEFINES clause's own rule for the entries beneath a FORMAT file description entry.</summary>
    private static void CheckFormatRecord(DataBinder binder, DataItem record, FileModel file)
    {
        var edition = binder.Edition;
        int level = edition.DialectLevel;
        foreach (var alias in record.Renames66)
        {
            using var _ = edition.At(alias);
            edition.Error(DiagnosticCatalog.FormatClauseViolation,
                $"RENAMES entry '{alias.DisplayName}' is in record description entry '{record.DisplayName}' of file '{file.DisplayName}', which has a FORMAT clause "
                + $"({RecordFormatCitations.Format(level, "SR2")})");
        }
        Walk(record);

        void Walk(DataItem item)
        {
            using var _ = edition.At(item);
            if (item.RedefinesTargetName is not null)
                edition.Error(DiagnosticCatalog.FormatClauseViolation,
                    $"'{item.DisplayName}' has a REDEFINES clause and is in record description entry '{record.DisplayName}' of file '{file.DisplayName}', which has a FORMAT "
                    + $"clause ({RecordFormatCitations.Format(level, "SR2")}; {RecordFormatCitations.Redefines(level)})");
            if (ClassOfItem(item) is { } excluded)
                edition.Error(DiagnosticCatalog.FormatClauseViolation,
                    $"'{item.DisplayName}' is a data item of class {excluded} and is in record description entry '{record.DisplayName}' of file '{file.DisplayName}', which has a "
                    + $"FORMAT clause ({RecordFormatCitations.Format(level, "SR3")})");
            foreach (var child in item.Children) Walk(child);
        }
    }

    /// <summary>The class SR3 excludes that an item has, or null: index, message-tag, object and pointer (the pointer usages
    /// included).</summary>
    internal static string? ClassOfItem(DataItem item) => item.Pic switch
    {
        null => null,
        { Usage: Usage.Index } => "index",
        { Usage: Usage.MessageTag } => "message-tag",
        { Usage: Usage.ObjectReference } => "object",
        { Usage: Usage.Pointer or Usage.ProgramPointer or Usage.FunctionPointer } => "pointer",
        _ => null,
    };

    /// <summary>COBOL7344: a file the runtime translates by record plan whose entries have a layout no plan describes.</summary>
    private static void CheckLayouts(DataBinder binder, FileModel file, List<DataItem> records)
    {
        var edition = binder.Edition;
        // A file with no record description entry formats the entry of each statement's INTO or FROM operand (FileModel.StatementFormatEntries),
        // whose plan the statement's own binding judges (SequentialIoBinder.NameFormatEntry).
        if (file.Format is not null && records.Count == 0) return;
        foreach (var record in records)
        {
            if (RecordPlans.UnplannableReason(record, file) is not { } why) continue;
            using var _ = edition.At(record);
            edition.Error(DiagnosticCatalog.RecordFormatLayoutUnsupported,
                $"record description entry '{record.DisplayName}' of file '{file.DisplayName}' {why}, which the translation by item "
                + $"({RecordFormatCitations.FormatGeneral(edition.DialectLevel, "GR3")}) needs");
        }
    }

    /// <summary>The first elementary data item of a record description entry, in the order written.</summary>
    private static DataItem? FirstElementary(DataItem item) =>
        item.IsElementary ? item : item.Children.Select(FirstElementary).FirstOrDefault(x => x is not null);

    /// <summary>⛔ THE THREE THINGS SR4 COMPARES, AND NOTHING ELSE: "a conditional variable defined at the same position in the record, with the
    /// same usage, and with the same size" (§2023:13.18.51.3 SR4). Class, category, sign, scale and group-or-elementary are not in the sentence, so
    /// a <c>PIC X</c> and a <c>PIC 9</c> of usage display at one byte agree.
    /// <para>All three are held in BITS: a usage bit item can begin inside a byte and end inside one (§2023:8.5.1.6.3), so two of them in one byte
    /// can be at different positions or of different sizes. Every other usage takes whole bytes.</para></summary>
    private readonly record struct VariableShape(long StartBit, Usage Usage, long Bits)
    {
        public string Describe() => Usage is Usage.Bit
            ? $"at byte {StartBit / BitLayout.BitsPerCharacter + 1}, bit {StartBit % BitLayout.BitsPerCharacter + 1}, usage BIT, {Count(Bits, "bit")}"
            : $"at byte {StartBit / BitLayout.BitsPerCharacter + 1}, usage {UsageFamilies.UsageWord(Usage)}, {Count(Bits / BitLayout.BitsPerCharacter, "byte")}";

        private static string Count(long n, string unit) => n == 1 ? $"1 {unit}" : $"{n} {unit}s";
    }

    /// <summary>The position, usage and size of a conditional variable in its record, at the occurrence the clause's subscripts name (SELECT
    /// WHEN SR4), or null when it has no one position. A usage bit item is placed by <see cref="BitLayout.StartBitInRecord"/>; any other begins
    /// a byte of the record's image.</summary>
    private static VariableShape? ShapeOf(DataItem variable, IReadOnlyList<int> subscripts)
    {
        if (RecordLayout.OffsetOf(variable, subscripts) is not { } offset) return null;
        if (BitLayout.IsBitItem(variable))
            return BitLayout.StartBitInRecord(variable, subscripts) is { } bit ? new(bit, Usage.Bit, BitLayout.WidthBits(variable)) : null;
        return new(offset * (long)BitLayout.BitsPerCharacter, UsageOf(variable), RecordLayout.PhysicalWidth(variable) * (long)BitLayout.BitsPerCharacter);
    }

    /// <summary>The usage an item has. A group has one: "An alphanumeric group item is treated as though it had a usage of display"
    /// (§2023:8.5.2.1; §2002:8.5.2; §2014:8.5.2), a national group is an item of usage national and a bit group one of usage bit
    /// (§2023:13.18.29.4 GR1b, GR2b). Two USAGE phrases of one representation (COMPUTATIONAL and BINARY) are two usages here
    /// (docs/conformance/3/D-SELECT-WHEN-USAGE.md).</summary>
    private static Usage UsageOf(DataItem item) => item.IsElementary && item.Pic is { } pic ? pic.Usage
        : item.GroupUsage switch { GroupUsage.Bit => Usage.Bit, GroupUsage.National => Usage.National, _ => Usage.Display };
}
