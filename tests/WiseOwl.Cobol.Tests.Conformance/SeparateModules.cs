// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>Several compilations of one run unit: a conformance case is one compilation group, so what one compilation does not know of another is tested here.</summary>
internal static class SeparateModules
{
    /// <summary>Compile each module alone, in order, into one directory, run the last and return what it displays.</summary>
    public static string Run(int edition, BackendId? backend, params (string Name, string Source)[] modules)
    {
        string dir = ScratchDirectory.Create("separate-modules");
        try
        {
            var (exit, stdout, stderr) = RunIn(dir, edition, backend, null, modules);
            Assert.True(exit == 0, stderr);
            return CutRunner.Normalize(stdout);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Compile each module alone, in order, into <paramref name="dir"/>, let <paramref name="beforeRun"/> change what is deployed there, and run the last.</summary>
    public static (int Exit, string Stdout, string Stderr) RunIn(string dir, int edition, BackendId? backend, Action<string>? beforeRun, params (string Name, string Source)[] modules)
    {
        foreach (var (name, source) in modules)
        {
            string src = CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source);
            var r = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), Path.Combine(dir, name + ".dll"),
                SourceFormat: InitialReferenceFormat.Free), backend);
            Assert.True(r.Success, name + ": " + string.Join("\n", r.Diagnostics.Errors()));
        }
        beforeRun?.Invoke(dir);
        return CutRunner.RunExit(Path.Combine(dir, modules[^1].Name + ".dll"), dir);
    }
}
