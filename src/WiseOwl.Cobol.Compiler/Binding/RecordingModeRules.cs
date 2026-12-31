// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The RECORDING MODE clause of IBM Enterprise COBOL (<see cref="ExtensionIds.RecordingMode"/>), the one thing a file description entry can say of a file's
/// record format beside its RECORD clause. It chooses between the two formats a record sequential file has here:
/// <list type="bullet">
/// <item>F: every record has one length, the format of a file with no variable-length RECORD clause.</item>
/// <item>V and S: each record has its own length, which the file keeps before it, the format of a file with a RECORD IS VARYING clause
/// (<see cref="FileModel.ImpliesVariableFormat"/>). S differs from V only in how a record is laid over blocks, and no file here has blocks.</item>
/// <item>U: a record is a block, and the device keeps its length. With one length for every record that is the fixed format; with several there is
/// nothing here that keeps the length, so the entry is refused.</item>
/// </list>
/// A mode that contradicts the records the entry describes is refused (COBOL9840), and one written for a file that has only one format, a line sequential, relative,
/// indexed or report file, is said to have no effect (COBOL9841). No word of the clause is reserved.
/// </summary>
internal static class RecordingModeRules
{
    private static readonly Dictionary<string, RecordingMode> Modes = new(CobolKeywords.Comparer)
    {
        ["F"] = RecordingMode.Fixed, ["FIXED"] = RecordingMode.Fixed,
        ["V"] = RecordingMode.Variable, ["VARIABLE"] = RecordingMode.Variable,
        ["U"] = RecordingMode.Undefined, ["S"] = RecordingMode.Spanned,
    };

    /// <summary>Read <paramref name="clause"/> into <see cref="FileModel.RecordingMode"/> of <paramref name="file"/>.</summary>
    internal static void Bind(Core.RecordingModeClauseContext clause, FileModel file, EditionContext edition)
    {
        using var _ = edition.At(clause);
        if (clause.cobolWord() is not { } word) return;
        string written = word.GetText();
        edition.Extension(ExtensionIds.RecordingMode, $"file '{file.DisplayName}': {WrittenSource.Of(clause)}");
        if (!Modes.TryGetValue(written, out var mode))
        {
            edition.Error(DiagnosticArms.RecordingModeConflict.UnknownMode, file.DisplayName, written);
            return;
        }
        string? ownFormat = file.Organization switch
        {
            FileOrganization.LineSequential => "a line sequential file, whose records end at their line delimiter",
            FileOrganization.Relative => "a relative file",
            FileOrganization.Indexed => "an indexed file",
            _ => null,
        };
        if (ownFormat is not null)
        {
            edition.Warning(DiagnosticArms.RecordingModeWithoutEffect.FileHasItsOwnFormat, file.DisplayName, written, ownFormat);
            return;
        }
        if (file.RecordingMode is not null)
        {
            edition.Error(DiagnosticArms.RecordingModeConflict.RepeatedClause, file.DisplayName);
            return;
        }
        file.RecordingMode = new RecordingModeClause(mode, written, edition.Cursor);
    }

    /// <summary>Does the mode of <paramref name="file"/> agree with the records its entry describes? Asked when every record has its size.</summary>
    internal static void Screen(FileModel file, EditionContext edition)
    {
        if (file.RecordingMode is not { } mode) return;
        using var _ = edition.At(mode.At);
        if (file.IsReportFile)
        {
            edition.Warning(DiagnosticArms.RecordingModeWithoutEffect.FileHasItsOwnFormat, file.DisplayName, mode.Written, "a report file");
            return;
        }
        if (mode.IsVariable || file.Records.Count == 0 || file.RecordClauseRefused || file.Records.Any(RecordTree.HasRefusedDescription)) return;
        if (mode.Mode is RecordingMode.Fixed)
        {
            if (file.RecordSizeVaries)
                edition.Error(DiagnosticArms.RecordingModeConflict.FixedModeOfVariableRecords, file.DisplayName, mode.Written, file.RecordSizeRange.Min, file.RecordSizeRange.Max);
            return;
        }
        // U: every record description, and every size one of them can have, is the one length.
        var (least, greatest) = file.RecordSizeVaries ? file.RecordSizeRange
            : (file.Records.Min(RecordLayout.MinRecordSize), file.Records.Max(RecordLayout.MaxRecordSize));
        if (file.RecordSizeVaries || least != greatest)
            edition.Error(DiagnosticArms.RecordingModeConflict.UndefinedModeOfSeveralLengths, file.DisplayName, least, greatest);
    }
}
