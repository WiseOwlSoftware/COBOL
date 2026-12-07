// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.Diagnostics;
using Microsoft.CodeAnalysis.Operations;
using Microsoft.CodeAnalysis.Text;

namespace WiseOwl.Cobol.Analyzers;

/// <summary>⛔ A FIX IN A CONVERTED FAMILY IS WRITTEN WITH <c>EmitBuilder</c>, NEVER AS TEXT (WOCA0006, WOCA0007; kb/Work PB6857, PB6838 plan
/// section 2.5, docs/rearchitecture/DESIGN-emit-tree.md section 9). A construct family whose emit-tree status is Converted or Lowered builds
/// nodes only; both printers print every node kind it uses. A call of a text-recording method (<c>CodeWriter</c>, which W1-1 splits so its
/// writing half is <c>CSharpRecorder</c>) in a source file that family owns would put raw C# back into the tree the Cecil back end reads, so it
/// is a build error. A file of an Unconverted family may call the recorder as before: the ratchet (<c>UnconvertedCSharpRatchetDriftTests</c>)
/// holds that set, and this rule holds the converted side of the same line.
/// <para><b>THE TABLE.</b> The files of Converted and Lowered families are read from the additional file
/// <see cref="TableFileName"/>: one repository-relative path (forward slashes) per line, <c>#</c> comments and blank lines ignored. A
/// compilation without that file is refused (WOCA0007) instead of read as "no family converted", so a project that lost the file cannot
/// silently stop being checked. The table is written from the family-source table (<c>EmitFamilies.Sources</c>, PB6838 W1-3) by that
/// table's own drift test; an analyzer cannot reference the product it judges.</para></summary>
[DiagnosticAnalyzer(LanguageNames.CSharp)]
public sealed class ConvertedFamilyRawTextAnalyzer : DiagnosticAnalyzer
{
    /// <summary>A text-recording call in a file of a Converted family.</summary>
    public const string RawTextId = "WOCA0006";

    /// <summary>The table of converted files is absent from the compilation.</summary>
    public const string MissingTableId = "WOCA0007";

    /// <summary>The additional file that lists the converted families' files.</summary>
    public const string TableFileName = "ConvertedFamilySources.txt";

    /// <summary>The namespace of the recorder types.</summary>
    public const string LoweringNamespace = "WiseOwl.Cobol.Lowering";

    /// <summary>The types whose methods record text: the writer today, its writing half after the split (W1-1).</summary>
    private static readonly ImmutableHashSet<string> Recorders = ImmutableHashSet.Create(StringComparer.Ordinal, "CodeWriter", "CSharpRecorder");

    private static readonly DiagnosticDescriptor RawText = new(RawTextId,
        "A text-recording call in a file of a Converted emit family",
        "'{0}.{1}' records raw C# in a file of a Converted emit family; build the nodes with EmitBuilder instead (kb/Work PB6857, docs/rearchitecture/DESIGN-emit-tree.md section 9)",
        "WiseOwl.Emit", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    private static readonly DiagnosticDescriptor MissingTable = new(MissingTableId,
        "The table of Converted emit families' files is missing",
        "The compilation has no additional file '" + TableFileName + "', so WOCA0006 cannot tell which files are Converted; add it to the project (kb/Work PB6857)",
        "WiseOwl.Emit", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    public override ImmutableArray<DiagnosticDescriptor> SupportedDiagnostics { get; } = [RawText, MissingTable];

    public override void Initialize(AnalysisContext context)
    {
        context.ConfigureGeneratedCodeAnalysis(GeneratedCodeAnalysisFlags.None);
        context.EnableConcurrentExecution();
        context.RegisterCompilationStartAction(start =>
        {
            var table = start.Options.AdditionalFiles.FirstOrDefault(f => string.Equals(Path.GetFileName(f.Path), TableFileName, StringComparison.Ordinal));
            if (table is null)
            {
                start.RegisterCompilationEndAction(end => end.ReportDiagnostic(Diagnostic.Create(MissingTable, Location.None)));
                return;
            }
            var converted = Read(table.GetText(start.CancellationToken));
            if (converted.Length == 0) return;
            start.RegisterOperationAction(c => Analyze(c, converted), OperationKind.Invocation);
        });
    }

    /// <summary>The paths of the table, normalised to forward slashes.</summary>
    private static ImmutableArray<string> Read(SourceText? text)
    {
        var paths = ImmutableArray.CreateBuilder<string>();
        if (text is null) return paths.ToImmutable();
        foreach (var line in text.Lines)
        {
            string entry = line.ToString().Trim();
            if (entry.Length == 0 || entry[0] == '#') continue;
            paths.Add(entry.Replace('\\', '/'));
        }
        return paths.ToImmutable();
    }

    private static void Analyze(OperationAnalysisContext context, ImmutableArray<string> converted)
    {
        var call = (IInvocationOperation)context.Operation;
        var type = call.TargetMethod.ContainingType;
        if (type is null || !Recorders.Contains(type.Name) || type.ContainingNamespace?.ToDisplayString() != LoweringNamespace) return;
        string file = (call.Syntax.SyntaxTree.FilePath ?? string.Empty).Replace('\\', '/');
        foreach (string entry in converted)
            if (file == entry || file.EndsWith("/" + entry, StringComparison.Ordinal))
            {
                context.ReportDiagnostic(Diagnostic.Create(RawText, call.Syntax.GetLocation(), type.Name, call.TargetMethod.Name));
                return;
            }
    }
}
