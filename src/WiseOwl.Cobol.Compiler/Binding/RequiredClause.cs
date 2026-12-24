// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>ONE clause that a §2023:12.4.5.1 general format prints with NO bracket around it, so every entry of that
/// format shall specify it. The figure notes state the reading: "No choice indicators appear
/// anywhere in this figure — every stacked group is a plain brace (exactly one) or a plain bracket (zero or
/// one)". ASSIGN is such a clause in all four formats; the prime RECORD KEY is one in Format 1.</summary>
/// <param name="Face">The clause as a diagnostic names it, and as the diagram opens its line — the ONLY spelling
/// of it. <c>FileControlKeyRuleDriftTests</c> finds every line of the four diagrams that opens with no bracket and
/// requires exactly one row whose face the line begins with, so a clause a later edition prints unbracketed fails
/// there until it is a row.</param>
/// <param name="Printed">The formats whose diagram prints the clause unbracketed; the kinds of file the clause is
/// required of follow from it (<see cref="RequiredClause.ScreenedOn"/>) and are not restated.</param>
/// <param name="Applies">The entry-level precondition beyond the kind: a file control entry exists
/// (<see cref="FileModel.HasSelect"/>), or the indexed file has the FD the key names a record of.</param>
/// <param name="Written">Whether this entry wrote the clause, in either of its general-format forms.</param>
/// <param name="Role">The key role of a required key clause, whose absence leaves the file with no such key; null for another clause.</param>
internal readonly record struct RequiredClause(
    string Face, FileFormats Printed, Func<FileModel, bool> Applies, Func<FileModel, bool> Written, FileKeyRole? Role = null)
{
    /// <summary>The kinds of file whose entry is in one of the <see cref="Printed"/> formats: Format 1 is the indexed
    /// file's, Format 2 the relative file's, Format 3 the sequential (record or line) file's, Format 4 the
    /// sort-merge file's (§2023:12.4.5.2 SR8, SR9, SR11, SR13).</summary>
    public FileKinds ScreenedOn =>
        (Printed.HasFlag(FileFormats.Format1) ? FileKinds.Indexed : 0)
        | (Printed.HasFlag(FileFormats.Format2) ? FileKinds.Relative : 0)
        | (Printed.HasFlag(FileFormats.Format3) ? FileKinds.Sequential | FileKinds.LineSequential : 0)
        | (Printed.HasFlag(FileFormats.Format4) ? FileKinds.SortMerge : 0);

    /// <summary>The formats a message names: the one format, or all four.</summary>
    public string FormatsFace => Printed switch
    {
        FileFormats.Format1 => "Format 1",
        FileFormats.Format2 => "Format 2",
        FileFormats.Format3 => "Format 3",
        FileFormats.Format4 => "Format 4",
        _ => "Formats 1 to 4",
    };

    /// <summary>The kind of file a one-format message addresses ("indexed ", with its space), or nothing when the
    /// clause is required of every kind.</summary>
    public string KindFace => Printed switch
    {
        FileFormats.Format1 => "indexed ",
        FileFormats.Format2 => "relative ",
        FileFormats.Format3 => "sequential ",
        FileFormats.Format4 => "sort-merge ",
        _ => "",
    };
}
