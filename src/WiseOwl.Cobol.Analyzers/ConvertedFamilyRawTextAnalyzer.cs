// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.Diagnostics;
using Microsoft.CodeAnalysis.Operations;
using Microsoft.CodeAnalysis.Text;

namespace WiseOwl.Cobol.Analyzers;

/// <summary>⛔ A FIX IN A CONVERTED FAMILY IS WRITTEN WITH <c>EmitBuilder</c>, NEVER AS TEXT (WOCA0006, WOCA0007, WOCA0008; kb/Work PB6857,
/// PB6954, PB6838 plan section 2.5, docs/rearchitecture/DESIGN-emit-tree.md section 9). A construct family whose emit-tree status is Converted or
/// Lowered builds nodes only; both printers print every node kind it uses. Raw C# in a MEMBER that family owns would put text back into the tree
/// the Cecil back end reads, so it is a build error: a call of a text-recording method (any method of <c>CodeWriter</c> but the ones that write a node, <see cref="IsRawText"/>, of its writing half
/// <c>CSharpRecorder</c>, or the <c>Close</c> of a run of text nested in either, such as <c>MemberRun.Close</c>), or a method group of one
/// (<c>lines.ForEach(w.Line)</c>, <c>Action&lt;string&gt; e = w.Line</c>), one of the builder's hatch doors (<c>EmitBuilder.Text</c>,
/// <c>Unconverted</c>, <c>UnconvertedExpr</c>), or a hatch node made by <c>new</c> (<c>UnconvertedStatements</c>, <c>UnconvertedExpr</c>,
/// <c>UnconvertedMembers</c>). A member of an Unconverted family may write text as before: the ratchet (<c>UnconvertedCSharpRatchetDriftTests</c>)
/// holds that set, and this rule holds the converted side of the same line.
/// <para><b>THE UNIT IS THE MEMBER (PB6954).</b> A family owns a whole file or, in a file several families share, members of it
/// (<c>FamilySource.Member</c>). The rule judges each raw-text site by the member that holds it, keyed <c>Type.Member(ParameterTypes)</c>
/// (<see cref="MemberKey"/>: a lambda or a local function belongs to the member that holds it, an accessor to its property or event), so one
/// file can hold a Converted family's members beside an Unconverted family's. There is no second enforcement at test time: this analyzer is the
/// one mechanism.</para>
/// <para><b>WHERE IT APPLIES.</b> The emit families are the code of the lowering project (<c>EmitFamilies.Sources</c> names files under
/// <c>src/WiseOwl.Cobol.Lowering/</c>), so the table is an additional file of that project alone and the compilation whose assembly is
/// <see cref="LoweringAssembly"/> must carry it: without it that compilation is refused (WOCA0007) instead of read as "no family converted", so
/// the project cannot silently stop being checked. Any other compilation holds no family and needs no table.</para>
/// <para><b>THE TABLE.</b> The sources of Converted and Lowered families are read from the additional file <see cref="TableFileName"/>: one
/// entry per line, <c>#</c> comments and blank lines ignored. An entry is a repository-relative path (forward slashes), which owns every member
/// of the file, or <c>path#Type.Member</c>, which owns the members whose key is <c>Type.Member</c>, begins with <c>Type.Member(</c> (every
/// overload) or with <c>Type.Member.</c> (a nested type's members) (<see cref="Owns"/>). An entry that names no source file of the compilation
/// (a file renamed or moved, a letter-case difference), or a member entry that owns no member of its file (a member renamed), is refused
/// (WOCA0008): a stale entry would otherwise switch WOCA0006 off for its family without a word. The table is written from the family-source
/// table (<c>EmitFamilies.Sources</c>, PB6838 W1-3) and held equal to it by that table's own drift test (kb/Work PB6855); an analyzer cannot
/// reference the product it judges.</para></summary>
[DiagnosticAnalyzer(LanguageNames.CSharp)]
public sealed class ConvertedFamilyRawTextAnalyzer : DiagnosticAnalyzer
{
    /// <summary>A text-recording call, method group or hatch node in a member of a Converted family.</summary>
    public const string RawTextId = "WOCA0006";

    /// <summary>The table of converted sources is absent from the lowering compilation.</summary>
    public const string MissingTableId = "WOCA0007";

    /// <summary>A table entry names no source file, or no member, of the compilation.</summary>
    public const string StaleEntryId = "WOCA0008";

    /// <summary>The additional file that lists the converted families' sources.</summary>
    public const string TableFileName = "ConvertedFamilySources.txt";

    /// <summary>The namespace of the recorder types.</summary>
    public const string LoweringNamespace = "WiseOwl.Cobol.Lowering";

    /// <summary>The assembly that holds the emit families: the one compilation that must carry the table.</summary>
    public const string LoweringAssembly = "WiseOwl.Cobol.Lowering";

    /// <summary>The types whose methods record text: the writer today, its writing half after the split (W1-1).</summary>
    private static readonly ImmutableHashSet<string> Recorders = ImmutableHashSet.Create(StringComparer.Ordinal, "CodeWriter", "CSharpRecorder");

    /// <summary>The recorder's members that write no text: a converted node (<c>Node</c>, <c>Member</c>, <c>Declare</c>, <c>DeclareModule</c>) or the recording read back (<c>ToString</c>).</summary>
    private static readonly ImmutableHashSet<string> NodeWriters = ImmutableHashSet.Create(StringComparer.Ordinal, "Node", "Member", "Declare", "DeclareModule", "ToString");

    /// <summary>The builder's members that make a hatch node from text.</summary>
    private static readonly ImmutableHashSet<string> HatchDoors = ImmutableHashSet.Create(StringComparer.Ordinal, "Text", "Unconverted", "UnconvertedExpr");

    /// <summary>The hatch nodes: a node that carries recorded text.</summary>
    private static readonly ImmutableHashSet<string> HatchNodes = ImmutableHashSet.Create(StringComparer.Ordinal, "UnconvertedStatements", "UnconvertedExpr", "UnconvertedMembers");

    /// <summary>How a member is keyed: the containing types and the member with its parameter types (<c>EcEmitter.EmitChecked(CodeWriter, BoundStatement)</c>),
    /// the shape of the keys in <c>UnconvertedCSharpSites.json</c>, which the ratchet writes by <see cref="MemberKey"/> itself (kb/Work PB6957).</summary>
    private static readonly SymbolDisplayFormat MemberFormat = new(
        typeQualificationStyle: SymbolDisplayTypeQualificationStyle.NameAndContainingTypes,
        genericsOptions: SymbolDisplayGenericsOptions.IncludeTypeParameters,
        memberOptions: SymbolDisplayMemberOptions.IncludeContainingType | SymbolDisplayMemberOptions.IncludeParameters,
        parameterOptions: SymbolDisplayParameterOptions.IncludeType | SymbolDisplayParameterOptions.IncludeParamsRefOut,
        miscellaneousOptions: SymbolDisplayMiscellaneousOptions.UseSpecialTypes);

    private static readonly DiagnosticDescriptor RawText = new(RawTextId,
        "A text-recording call in a member of a Converted emit family",
        "'{0}.{1}' records raw C# in '{2}', a member of a Converted emit family; build the nodes with EmitBuilder instead (kb/Work PB6857, docs/rearchitecture/DESIGN-emit-tree.md section 9)",
        "WiseOwl.Emit", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    private static readonly DiagnosticDescriptor MissingTable = new(MissingTableId,
        "The table of Converted emit families' sources is missing",
        "The compilation has no additional file '" + TableFileName + "', so WOCA0006 cannot tell which members are Converted; add it to the project (kb/Work PB6857)",
        "WiseOwl.Emit", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    private static readonly DiagnosticDescriptor StaleEntry = new(StaleEntryId,
        "A table entry of the Converted emit families names no source file or member",
        "'{0}' in " + TableFileName + " names {1} (renamed, moved, or a letter-case difference), so WOCA0006 checks nothing for it; correct the entry (kb/Work PB6857, PB6855, PB6954)",
        "WiseOwl.Emit", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    public override ImmutableArray<DiagnosticDescriptor> SupportedDiagnostics { get; } = [RawText, MissingTable, StaleEntry];

    /// <summary>One table entry: the file it names, the member prefix it owns of that file (null: the whole file), and its line in the table.</summary>
    private sealed class Entry(string text, string file, string? member, int line)
    {
        public string Text { get; } = text;
        public string File { get; } = file;
        public string? Member { get; } = member;
        public int Line { get; } = line;
    }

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
            var entries = Read(text);
            if (entries.Length == 0) return;
            var files = start.Compilation.SyntaxTrees.Select(t => Normalize(t.FilePath)).ToImmutableArray();
            var owning = new ConcurrentDictionary<int, bool>();     // the member entries that own a declared member of their file
            start.RegisterSymbolAction(c =>
            {
                if (c.Symbol.IsImplicitlyDeclared) return;
                string key = MemberKey(c.Symbol);
                foreach (var reference in c.Symbol.DeclaringSyntaxReferences)
                {
                    string file = Normalize(reference.SyntaxTree.FilePath);
                    for (int i = 0; i < entries.Length; i++)
                        if (entries[i].Member is { } member && Names(file, entries[i].File) && Owns(member, key)) owning[i] = true;
                }
            }, SymbolKind.Method, SymbolKind.Property, SymbolKind.Field, SymbolKind.Event);
            start.RegisterCompilationEndAction(end =>
            {
                for (int i = 0; i < entries.Length; i++)
                {
                    var entry = entries[i];
                    string? missing = !files.Any(f => Names(f, entry.File)) ? "no source file of this compilation"
                        : entry.Member is not null && !owning.ContainsKey(i) ? "no member of its file"
                        : null;
                    if (missing is null) continue;
                    var span = text.Lines[entry.Line].Span;
                    end.ReportDiagnostic(Diagnostic.Create(StaleEntry, Location.Create(table.Path, span, text.Lines.GetLinePositionSpan(span)), entry.Text, missing));
                }
            });
            start.RegisterOperationAction(c =>
            {
                if (TryRawText(c.Operation, out string type, out string method)) Report(c, entries, type, method);
            }, OperationKind.Invocation, OperationKind.MethodReference, OperationKind.ObjectCreation);
        });
    }

    /// <summary>The entries of the table, each with its line number in the table.</summary>
    private static ImmutableArray<Entry> Read(SourceText text)
    {
        var entries = ImmutableArray.CreateBuilder<Entry>();
        foreach (var line in text.Lines)
        {
            string entry = line.ToString().Trim();
            if (entry.Length == 0 || entry[0] == '#') continue;
            int hash = entry.IndexOf('#');
            entries.Add(hash < 0
                ? new Entry(entry, Normalize(entry), null, line.LineNumber)
                : new Entry(entry, Normalize(entry.Substring(0, hash)), entry.Substring(hash + 1), line.LineNumber));
        }
        return entries.ToImmutable();
    }

    private static string Normalize(string? path) => (path ?? string.Empty).Replace('\\', '/');

    private static string Namespace(ISymbol symbol) => symbol.ContainingNamespace?.ToDisplayString() ?? "";

    /// <summary>Whether the source file <paramref name="file"/> is the one the table entry's path <paramref name="entry"/> names: the same path, or one
    /// whose repository-relative tail it is, at a whole path component (so <c>OldMoveEmitter.cs</c> is not <c>MoveEmitter.cs</c>).</summary>
    private static bool Names(string file, string entry) => file == entry || file.EndsWith("/" + entry, StringComparison.Ordinal);

    /// <summary>Whether the member keyed <paramref name="key"/> is one the member entry <paramref name="member"/> owns: the member itself, every overload of it,
    /// and every member of a nested type it names (so <c>PlaceRenderer.Index</c> owns <c>PlaceRenderer.Index(Place, int)</c> and not <c>PlaceRenderer.IndexOf(Place)</c>).</summary>
    public static bool Owns(string member, string key) =>
        string.Equals(key, member, StringComparison.Ordinal)
        || key.StartsWith(member + "(", StringComparison.Ordinal) || key.StartsWith(member + ".", StringComparison.Ordinal);

    /// <summary>The key of the member <paramref name="symbol"/> is, or lies in: a lambda or a local function belongs to the member that holds it, an accessor to its
    /// property or event, and code a type holds outside every member (an attribute's argument) is <c>Type.&lt;unnamed&gt;</c>.</summary>
    public static string MemberKey(ISymbol symbol)
    {
        while (symbol is IMethodSymbol { MethodKind: MethodKind.LocalFunction or MethodKind.AnonymousFunction } inner && inner.ContainingSymbol is { } outer)
            symbol = outer;
        if (symbol is IMethodSymbol { AssociatedSymbol: { } associated }) symbol = associated;
        return symbol is INamedTypeSymbol type ? type.ToDisplayString(MemberFormat) + ".<unnamed>" : symbol.ToDisplayString(MemberFormat);
    }

    /// <summary>⛔ THE ONE DEFINITION OF RAW TEXT (kb/Work PB6957): whether <paramref name="operation"/> writes raw C# as text, and the type and member that name it. It is a
    /// call (<see cref="IsRawText"/>) or a method group (<c>lines.ForEach(w.Line)</c>) of a text-recording method, or a hatch node made by <c>new</c>. The analyzer judges every
    /// operation of a Converted member by it, and the ratchet (<c>UnconvertedCSharpRatchetDriftTests</c>) censuses every member of the lowering by the same call, so the two
    /// cannot disagree on what a site is.</summary>
    public static bool TryRawText(IOperation operation, out string type, out string method)
    {
        switch (operation)
        {
            case IInvocationOperation call when IsRawText(call.TargetMethod):
                (type, method) = (call.TargetMethod.ContainingType.Name, call.TargetMethod.Name);
                return true;
            case IMethodReferenceOperation reference when IsRawText(reference.Method):
                (type, method) = (reference.Method.ContainingType.Name, reference.Method.Name);
                return true;
            case IObjectCreationOperation { Type: INamedTypeSymbol created } when HatchNodes.Contains(created.Name) && Namespace(created) == LoweringNamespace + ".Tree":
                (type, method) = (created.Name, "new");
                return true;
            default:
                (type, method) = ("", "");
                return false;
        }
    }

    /// <summary>Whether <paramref name="method"/> records raw C#: a method of a recorder that writes text (every one but those in <see cref="NodeWriters"/>, which write a converted
    /// node or read the recording, so a method added to the recorder is text until it is listed there), <c>Close</c> of a run of text nested in a recorder (the door the run
    /// recorded), or one of the builder's hatch doors, which make a node of text the family did not convert (<c>EmitBuilder.Text</c>, <c>Unconverted</c> and <c>UnconvertedExpr</c>; kb/Work PB6863).
    /// <c>CodeWriter.Node</c>, <c>Member</c>, <c>Declare</c> and <c>DeclareModule</c> are not raw text: the node they take was built by the builder (kb/Work PB6957, DESIGN-emit-tree.md section 9).</summary>
    public static bool IsRawText(IMethodSymbol method)
    {
        var type = method.ContainingType;
        if (type is null) return false;
        if (type.Name == "EmitBuilder" && Namespace(type) == LoweringNamespace + ".Tree") return HatchDoors.Contains(method.Name);
        if (Recorders.Contains(type.Name) && Namespace(type) == LoweringNamespace) return !NodeWriters.Contains(method.Name);
        for (var t = type.ContainingType; t is not null; t = t.ContainingType)
            if (Recorders.Contains(t.Name) && Namespace(t) == LoweringNamespace) return method.Name == "Close";
        return false;
    }

    /// <summary>Refuses the raw-text site at <paramref name="context"/>'s operation when the member that holds it is a Converted family's: its file is listed whole,
    /// or a member entry of its file owns the member.</summary>
    private static void Report(OperationAnalysisContext context, ImmutableArray<Entry> entries, string type, string method)
    {
        var syntax = context.Operation.Syntax;
        string file = Normalize(syntax.SyntaxTree.FilePath);
        string? key = null;
        foreach (var entry in entries)
        {
            if (!Names(file, entry.File)) continue;
            key ??= MemberKey(context.ContainingSymbol);
            if (entry.Member is null || Owns(entry.Member, key))
            {
                context.ReportDiagnostic(Diagnostic.Create(RawText, syntax.GetLocation(), type, method, key));
                return;
            }
        }
    }
}
