// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Compiler;

/// <summary>
/// ⛔ THE BINDER'S HALF OF §1985:VI.7.3 (docs/rearchitecture/DESIGN-frontend-grammar.md, "The other reading of the debugging lines goes to the binder too"): "The content of a
/// debugging line must be such that a syntactically correct program is formed with or without the debugging lines being considered
/// as comment lines." The front end parses the other reading of a program's debugging lines and reports COBOL7061 when the parse
/// fails (<c>DebuggingLineSyntax</c>). The grammar is a superset parse, and the syntax rules it leaves to the binder (a statement's
/// format completed after the parse: <c>ADD 1</c> with no TO or GIVING, COBOL1689) would let such a reading through. So each other
/// reading that parsed clean (<see cref="FrontendResult.OtherDebuggingReadings"/>) is bound here, check-only, into an edition sink of
/// its own, and an error that reading draws and the program as written does not is COBOL7061: once per reading, at the last of
/// its debugging lines at or before the first such error (the line whose change left what the error found), or at the first line
/// when none precedes it, naming the error the other reading draws.
/// <para>The front end stays free of the binder: it hands the tree on, and the compiler driver, which already holds both, runs the
/// check after the program's own bind.</para>
/// </summary>
internal static class OtherDebuggingReadingCheck
{
    /// <summary>Bind each of <paramref name="parsed"/>'s other debugging-line readings with a sink <paramref name="newSink"/> makes,
    /// over <paramref name="repository"/>, and report COBOL7061 on <paramref name="edition"/> (the program's own sink, whose errors
    /// are those of the program as written) for each reading that draws an error the program does not.</summary>
    internal static void Run(FrontendResult parsed, EditionContext edition, Func<EditionContext> newSink,
        Binding.Repository.RepositorySearchSpace repository, string sourcePath)
    {
        if (parsed.OtherDebuggingReadings.Count == 0) return;
        var written = edition.Records.Where(d => d.IsError).Select(d => (d.Code, d.Location)).ToHashSet();
        foreach (var reading in parsed.OtherDebuggingReadings)
        {
            var sink = newSink();
            try
            {
                new CompilationGroupBinder().Bind(reading.Tree, sink, parsed.Directives, repository, publishAs: null);
            }
            catch (Binding.Passes.DataDivisionRefused)
            {
                // The data division the reading leaves ended the bind with the error it reported, which is new below if the
                // program as written does not draw it.
            }
            var drawn = sink.Records.Where(d => d.IsError && !written.Contains((d.Code, d.Location))).ToList();
            if (drawn.Count == 0) continue;
            var lines = reading.Lines.Select(t => (Token: t, At: parsed.LineMap.Locate(t.Line, t.Column, sourcePath)))
                .OrderBy(l => l.Token.Line).ToList();
            // The first error the reading draws in the file of its debugging lines (a library text's own lines do not order against
            // them), else the first it draws at all.
            string file = lines[0].At.FileName;
            var first = drawn.Where(d => d.Location?.FileName == file).MinBy(d => (d.Location!.Value.Line, d.Location.Value.Column))
                ?? drawn[0];
            var at = lines[0].Token;
            if (first.Location is { } firstAt && firstAt.FileName == file)
                foreach (var line in lines)
                    if (line.At.Line <= firstAt.Line) at = line.Token;
            using (edition.At(at))
                edition.Error(DiagnosticCatalog.DebuggingLineSyntaxBothWays, DiagnosticCatalog.DebuggingLineSyntaxBothWays.Title
                    + $" With the other reading of its debugging lines the program draws {first.Code}"
                    + (first.Location is { } shown ? $" at line {shown.Line + 1}" : "") + $": {first.Message}");
        }
    }
}
