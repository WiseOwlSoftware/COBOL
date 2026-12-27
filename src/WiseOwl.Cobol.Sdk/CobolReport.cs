// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.IO;
using System.Linq;
using Microsoft.Build.Framework;
using Microsoft.Build.Utilities;

namespace WiseOwl.Cobol.Sdk;

/// <summary>What the last compilation read and wrote, by its report; nothing when there was none.</summary>
public sealed class CobolReport : Task
{
    /// <summary>The runtime library, which the compiler writes beside the assembly for <c>dotnet app.dll</c>. A project takes it from its package.</summary>
    private const string Runtime = "WiseOwl.Cobol.Runtime.dll";

    /// <summary>The report.</summary>
    [Required] public string File { get; set; } = "";

    /// <summary>The project's sources, which are no copybooks.</summary>
    public ITaskItem[] Sources { get; set; } = [];

    /// <summary>The file name of the project's assembly.</summary>
    public string Assembly { get; set; } = "";

    /// <summary>The files read that are no source and no assembly.</summary>
    [Output] public ITaskItem[] Copybooks { get; set; } = [];

    /// <summary>The assemblies of the external repository that were candidates.</summary>
    [Output] public ITaskItem[] Assemblies { get; set; } = [];

    /// <summary>Every file written.</summary>
    [Output] public ITaskItem[] Outputs { get; set; } = [];

    /// <summary>The assemblies written besides the project's own.</summary>
    [Output] public ITaskItem[] FurtherAssemblies { get; set; } = [];

    /// <summary>Whether a compilation now could differ though no file it read is newer (<see cref="LastCompilation.IsStale"/>).</summary>
    [Output] public bool Stale { get; set; }

    /// <inheritdoc/>
    public override bool Execute()
    {
        if (LastCompilation.Read(File) is not { } last) return true;
        var sources = Sources.Select(s => s.GetMetadata("FullPath")).ToList();
        Copybooks = Items(last.FilesRead.Where(f => !IsAssembly(f) && !sources.Contains(f, PathComparer.Instance)));
        Assemblies = Items(last.FilesRead.Where(IsAssembly));
        Outputs = Items(last.Outputs);
        FurtherAssemblies = Items(last.Outputs.Where(f => IsAssembly(f) && Path.GetFileName(f) is var name && name != Runtime && name != Assembly));
        Stale = last.IsStale();
        return true;
    }

    private static bool IsAssembly(string path) => path.EndsWith(".dll", StringComparison.OrdinalIgnoreCase);

    private static ITaskItem[] Items(System.Collections.Generic.IEnumerable<string> paths) => [.. paths.Select(p => new TaskItem(MSBuildText.Escape(p)))];
}
