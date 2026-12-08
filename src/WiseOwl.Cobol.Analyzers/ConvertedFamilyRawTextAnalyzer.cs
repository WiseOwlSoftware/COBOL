// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.Diagnostics;
using Microsoft.CodeAnalysis.Operations;
using Microsoft.CodeAnalysis.Text;

namespace WiseOwl.Cobol.Analyzers;

/// <summary>⛔ A FIX IN A CONVERTED FAMILY IS WRITTEN WITH <c>EmitBuilder</c>, NEVER AS TEXT (WOCA0006, WOCA0007, WOCA0008; kb/Work PB6857,
/// PB6838 plan section 2.5, docs/rearchitecture/DESIGN-emit-tree.md section 9). A construct family whose emit-tree status is Converted or Lowered
/// builds nodes only; both printers print every node kind it uses. A call of a text-recording method (<c>CodeWriter</c>, which W1-1 splits so
/// its writing half is <c>CSharpRecorder</c>), or a method group of one (<c>lines.ForEach(w.Line)</c>, <c>Action&lt;string&gt; e = w.Line</c>),
/// in a source file that family owns would put raw C# back into the tree the Cecil back end reads, so it is a build error. A file of an
/// Unconverted family may call the recorder as before: the ratchet (<c>UnconvertedCSharpRatchetDriftTests</c>) holds that set, and this rule
/// holds the converted side of the same line.
/// <para><b>WHERE IT APPLIES.</b> The emit families are the code of the lowering project (<c>EmitFamilies.Sources</c> names files under
/// <c>src/WiseOwl.Cobol.Lowering/</c>), so the table is an additional file of that project alone and the compilation whose assembly is
/// <see cref="LoweringAssembly"/> must carry it: without it that compilation is refused (WOCA0007) instead of read as "no family converted", so
/// the project cannot silently stop being checked. Any other compilation holds no family and needs no table.</para>
/// <para><b>THE TABLE.</b> The files of Converted and Lowered families are read from the additional file <see cref="TableFileName"/>: one
/// repository-relative path (forward slashes) per line, <c>#</c> comments and blank lines ignored. An entry that names no source file of the
/// compilation (a file renamed or moved, a letter-case difference) is refused (WOCA0008): a stale entry would otherwise switch WOCA0006 off for
/// its family without a word. The table is written from the family-source table (<c>EmitFamilies.Sources</c>, PB6838 W1-3) and held equal to
/// it by that table's own drift test (kb/Work PB6855); an analyzer cannot reference the product it judges.</para></summary>
[DiagnosticAnalyzer(LanguageNames.CSharp)]
public sealed class ConvertedFamilyRawTextAnalyzer : DiagnosticAnalyzer
{
    /// <summary>A text-recording call or method group in a file of a Converted family.</summary>
    public const string RawTextId = "WOCA0006";

    /// <summary>The table of converted files is absent from the lowering compilation.</summary>
    public const string MissingTableId = "WOCA0007";

    /// <summary>A table entry names no source file of the compilation.</summary>
    public const string StaleEntryId = "WOCA0008";

    /// <summary>The additional file that lists the converted families' files.</summary>
    public const string TableFileName = "ConvertedFamilySources.txt";

    /// <summary>The namespace of the recorder types.</summary>
    public const string LoweringNamespace = "WiseOwl.Cobol.Lowering";

    /// <summary>The assembly that holds the emit families: the one compilation that must carry the table.</summary>
    public const string LoweringAssembly = "WiseOwl.Cobol.Lowering";

    /// <summary>The types whose methods record text: the writer today, its writing half after the split (W1-1).</summary>
    private static readonly ImmutableHashSet<string> Recorders = ImmutableHashSet.Create(StringComparer.Ordinal, "CodeWriter", "CSharpRecorder");

    /// <summary>The builder's members that make a hatch node from text.</summary>
    private static readonly ImmutableHashSet<string> HatchDoors = ImmutableHashSet.Create(StringComparer.Ordinal, "Text", "Unconverted", "UnconvertedExpr");

    private static readonly DiagnosticDescriptor RawText = new(RawTextId,
        "A text-recording call in a file of a Converted emit family",
        "'{0}.{1}' records raw C# in a file of a Converted emit family; build the nodes with EmitBuilder instead (kb/Work PB6857, docs/rearchitecture/DESIGN-emit-tree.md section 9)",
        "WiseOwl.Emit", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    private static readonly DiagnosticDescriptor MissingTable = new(MissingTableId,
        "The table of Converted emit families' files is missing",
        "The compilation has no additional file '" + TableFileName + "', so WOCA0006 cannot tell which files are Converted; add it to the project (kb/Work PB6857)",
        "WiseOwl.Emit", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    private static readonly DiagnosticDescriptor StaleEntry = new(StaleEntryId,
        "A table entry of the Converted emit families names no source file",
        "'{0}' in " + TableFileName + " names no source file of this compilation (renamed, moved, or a letter-case difference), so WOCA0006 checks nothing for it; correct the entry (kb/Work PB6857, PB6855)",
        "WiseOwl.Emit", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    public override ImmutableArray<DiagnosticDescriptor> SupportedDiagnostics { get; } = [RawText, MissingTable, StaleEntry];

    public override void Initialize(AnalysisContext context)
    {
        context.ConfigureGeneratedCodeAnalysis(GeneratedCodeAnalysisFlags.None);
        context.EnableConcurrentExecution();
        context.RegisterCompilationStartAction(start =>
        {
            var table = start.Options.AdditionalFiles.FirstOrDefault(f => string.Equals(Path.GetFileName(f.Path), TableFileName, StringComparison.Ordinal));
            if (table is null)
            {
                if (start.Compilation.AssemblyName == LoweringAssembly)
                    start.RegisterCompilationEndAction(end => end.ReportDiagnostic(Diagnostic.Create(MissingTable, Location.None)));
                return;
            }
            var text = table.GetText(start.CancellationToken);
            if (text is null) return;
            var converted = Read(text);
            if (converted.Length == 0) return;
            var files = start.Compilation.SyntaxTrees.Select(t => Normalize(t.FilePath)).ToImmutableArray();
            start.RegisterCompilationEndAction(end =>
            {
                foreach (var (entry, line) in converted)
                {
                    if (files.Any(f => Names(f, entry))) continue;
                    var span = text.Lines[line].Span;
                    end.ReportDiagnostic(Diagnostic.Create(StaleEntry, Location.Create(table.Path, span, text.Lines.GetLinePositionSpan(span)), entry));
                }
            });
            start.RegisterOperationAction(c =>
            {
                var call = (IInvocationOperation)c.Operation;
                Analyze(c, converted, call.TargetMethod, call.Syntax);
            }, OperationKind.Invocation);
            start.RegisterOperationAction(c =>
            {
                var reference = (IMethodReferenceOperation)c.Operation;
                Analyze(c, converted, reference.Method, reference.Syntax);
            }, OperationKind.MethodReference);
        });
    }

    /// <summary>The paths of the table, normalised to forward slashes, each with its line number in the table.</summary>
    private static ImmutableArray<(string Entry, int Line)> Read(SourceText text)
    {
        var paths = ImmutableArray.CreateBuilder<(string, int)>();
        foreach (var line in text.Lines)
        {
            string entry = line.ToString().Trim();
            if (entry.Length == 0 || entry[0] == '#') continue;
            paths.Add((Normalize(entry), line.LineNumber));
        }
        return paths.ToImmutable();
    }

    private static string Normalize(string? path) => (path ?? string.Empty).Replace('\\', '/');

    /// <summary>Whether the source file <paramref name="file"/> is the one the table entry <paramref name="entry"/> names: the same path, or one
    /// whose repository-relative tail it is, at a whole path component (so <c>OldMoveEmitter.cs</c> is not <c>MoveEmitter.cs</c>).</summary>
    private static bool Names(string file, string entry) => file == entry || file.EndsWith("/" + entry, StringComparison.Ordinal);

    /// <summary>Whether <paramref name="method"/> records raw C#: a method of a recorder, or one of the builder's hatch doors, which make a node of text the family did not convert
    /// (<c>EmitBuilder.Text</c>, <c>Unconverted</c> and <c>UnconvertedExpr</c>; kb/Work PB6863).</summary>
    private static bool IsRawText(INamedTypeSymbol type, IMethodSymbol method)
    {
        string ns = type.ContainingNamespace?.ToDisplayString() ?? "";
        if (Recorders.Contains(type.Name) && ns == LoweringNamespace) return true;
        return type.Name == "EmitBuilder" && ns == LoweringNamespace + ".Tree" && HatchDoors.Contains(method.Name);
    }

    /// <summary>Refuses <paramref name="method"/>, called or taken as a method group at <paramref name="syntax"/>, when a recorder declares it
    /// and the file is a Converted family's.</summary>
    private static void Analyze(OperationAnalysisContext context, ImmutableArray<(string Entry, int Line)> converted, IMethodSymbol method, SyntaxNode syntax)
    {
        var type = method.ContainingType;
        if (type is null || !IsRawText(type, method)) return;
        string file = Normalize(syntax.SyntaxTree.FilePath);
        foreach (var (entry, _) in converted)
            if (Names(file, entry))
            {
                context.ReportDiagnostic(Diagnostic.Create(RawText, syntax.GetLocation(), type.Name, method.Name));
                return;
            }
    }
}
