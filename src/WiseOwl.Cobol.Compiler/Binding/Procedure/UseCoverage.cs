// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>The files the USE AFTER EXCEPTION declaratives a statement can select apply to: those they name (<paramref name="Files"/>) and those open in a mode they name (<paramref name="Modes"/>). A program's
/// GLOBAL declaratives, with those of the programs round it, are one coverage that every program it contains reads.</summary>
internal sealed record UseCoverage(ImmutableHashSet<FileModel> Files, ImmutableHashSet<FileOpenMode> Modes)
{
    /// <summary>The coverage of no declarative.</summary>
    internal static UseCoverage None { get; } = new(ImmutableHashSet.Create<FileModel>(ReferenceEqualityComparer.Instance), []);

    /// <summary>This coverage and that of <paramref name="declaratives"/>.</summary>
    internal UseCoverage With(IEnumerable<BoundDeclarative> declaratives)
    {
        var (files, modes) = (Files, Modes);
        foreach (var declarative in declaratives)
        {
            files = files.Union(declarative.Files);
            if (declarative.Mode is { } mode) modes = modes.Add(mode);
        }
        return ReferenceEquals(files, Files) && ReferenceEquals(modes, Modes) ? this : new(files, modes);
    }

    /// <summary>Whether a declarative applies to <paramref name="file"/>: it names the file, or a mode the file can be open in. INPUT, OUTPUT and I-O
    /// cover every file, but EXTEND only a file that can be opened EXTEND (<see cref="FileModel.CanOpenExtend"/>; §1985:VIII.4.8.4 GR5: the procedure
    /// runs "for any file open in the extend mode"), so a keyed file's USE ... ON EXTEND procedure never excuses its phrase.</summary>
    internal bool Covers(FileModel file) => Files.Contains(file) || Modes.Any(mode => mode != FileOpenMode.Extend || file.CanOpenExtend);

    /// <summary>Whether a declarative names an open mode (USE … ON INPUT, OUTPUT, I-O or EXTEND).</summary>
    internal bool NamesMode => !Modes.IsEmpty;

    /// <summary>Whether a declarative names the INPUT or the I-O mode.</summary>
    internal bool NamesReadMode => Modes.Contains(FileOpenMode.Input) || Modes.Contains(FileOpenMode.IO);
}
