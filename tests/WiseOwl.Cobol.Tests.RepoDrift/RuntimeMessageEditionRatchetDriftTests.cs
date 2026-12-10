// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>⛔ EVERY RUN-TIME MESSAGE THAT CITES ONLY THE 2023 STANDARD IS READ, AND ITS READING SAYS WHY A COBOL-85 RUN NEVER PRINTS
/// IT (kb/Work PB6712, PB4950's decision: "a diagnostic cite the rule of the edition the program was compiled under"). The conformance
/// suite's <c>EditionCitationNet</c> reads the rendered text of compile-time diagnostics, so it never sees a message the run time
/// builds, and a run-time message cited §2023 at <c>--std 85</c> (the CALL of a program not found) without any test noticing. A
/// message that can be printed at COBOL-85 takes its rule one of two ways: from the executing element's edition
/// (<c>ExceptionState.EditionRule</c>, a COBOL-85 activation against every later one), or from its call site, chosen by
/// <c>EditionInfo.CiteRule</c> in the emitter (the CALL's failed activation: <c>CallSiteRules</c>).
/// <para>The sweep parses each runtime source file and finds every string literal (plain, verbatim, raw or the text of an
/// interpolated string) naming a §2023 clause. Four shapes are never a COBOL-85 message, and the sweep proves each from the syntax:
/// <list type="bullet">
/// <item>an argument of an <c>EditionRule</c> call, or a literal beside which, on its line and in its statement, another literal
/// names an earlier edition's rule, or a literal in one arm of a conditional expression whose other arm names an earlier edition's
/// rule (<c>unbounded ? "… (§1989:A.2.16.3 AR1)" : "… (§2023:15.46.3)"</c>): the site already chooses by edition (one literal
/// naming both editions is the same text at every edition and is not this shape);</item>
/// <item>an argument of a CHECKING-GATED RAISE, an <c>ExceptionEngine</c> or <c>ExceptionState</c> member whose body is one call of <c>FatalIfEnabled</c> or
/// <c>NonfatalIfEnabled</c> or of another such member: the message exists only when checking for its exception condition is
/// enabled, and COBOL-85 has no exception conditions, so no COBOL-85 element enables one (DESIGN.md §11.1, "EC checking is OFF by
/// default", and the TURN directive is not COBOL-85 source);</item>
/// <item>an argument of a <c>throw new</c> of a .NET invariant exception (<c>InvalidOperationException</c> and its kin): the
/// message of a compiler or runtime defect, not of a COBOL program's run;</item>
/// <item>an attribute argument (a suppression's justification).</item>
/// </list>
/// Every other such literal is a line of the register <c>runtime-message-2023-ratchet.json</c>, keyed by its file and member
/// (<c>path#Type.Member</c>), with its count of lines and <c>at85</c>, the reading that says why a COBOL-85 run never prints it (a
/// construct COBOL-85 lacks, a checking gate the syntax cannot see, a message the statement consumes). A member whose count rises,
/// or a member the register does not name, is a NEW message citing the 2023 rule alone: give it the edition by one of the two ways,
/// or, when a COBOL-85 run cannot reach it, read it and record the reason. A count that falls fails until the entry is lowered,
/// so the register only shrinks. Setting <c>WISEOWL_COBOL_RECORD_RUNTIME_RATCHET</c> to a file path writes the measured counts
/// there (keeping the recorded readings) and asserts nothing.</para></summary>
[Trait("Sweep", "tree")]
public sealed class RuntimeMessageEditionRatchetDriftTests
{
    private static readonly TreeScope RuntimeSources = new(Under: ["src/WiseOwl.Cobol.Runtime/"], Kinds: [".cs"]);

    public const string RecordVariable = "WISEOWL_COBOL_RECORD_RUNTIME_RATCHET";

    private static string RegisterFile => TestRepo.At("tests", "WiseOwl.Cobol.Tests.RepoDrift", "runtime-message-2023-ratchet.json");

    private static string ExceptionStateFile => TestRepo.At("src", "WiseOwl.Cobol.Runtime", "Exceptions", "ExceptionState.cs");

    private static readonly string[] EarlierEditions = ["§1985", "§1989", "§2002", "§2014"];

    /// <summary>The .NET exceptions a runtime member throws for a state no COBOL program can cause (a broken invariant, a caller
    /// defect): their messages are a defect's, not a COBOL run's.</summary>
    private static readonly HashSet<string> InvariantExceptions = new(StringComparer.Ordinal)
    {
        "InvalidOperationException", "ArgumentException", "ArgumentOutOfRangeException", "ArgumentNullException",
        "UnreachableException", "NotSupportedException", "NotImplementedException",
    };

    /// <summary>One register entry: the member's lines that cite §2023 alone, and why a COBOL-85 run never prints them.</summary>
    public sealed record Entry(int Lines, string At85);

    private static readonly JsonSerializerOptions Json = new() { WriteIndented = true, PropertyNamingPolicy = JsonNamingPolicy.CamelCase };

    /// <summary>The names of the CHECKING-GATED RAISES of <paramref name="exceptionState"/>'s <c>ExceptionEngine</c> and its static
    /// facade <c>ExceptionState</c>: a member whose body is one call of
    /// <c>FatalIfEnabled</c> or <c>NonfatalIfEnabled</c>, or of another gated raise (the static facade's forwarders), found to the
    /// fixed point. A member with any other statement (<c>ArgumentError</c>, which terminates a COBOL-85 run with its detail) is not.</summary>
    public static IReadOnlySet<string> GatedRaises(SyntaxNode exceptionState)
    {
        var bodies = exceptionState.DescendantNodes().OfType<ClassDeclarationSyntax>()
            .Where(c => c.Identifier.ValueText is "ExceptionEngine" or "ExceptionState")
            .SelectMany(c => c.Members.OfType<MethodDeclarationSyntax>())
            .Select(m => (m.Identifier.ValueText, Call: SoleCall(m)))
            .Where(m => m.Call is not null)
            .ToList();
        var gated = new HashSet<string>(StringComparer.Ordinal) { "FatalIfEnabled", "NonfatalIfEnabled" };
        bool grew = true;
        while (grew)
        {
            grew = false;
            foreach (var (name, call) in bodies)
                if (!gated.Contains(name) && gated.Contains(CalledName(call!)!)) grew = gated.Add(name) || grew;
        }
        gated.Remove("FatalIfEnabled");
        gated.Remove("NonfatalIfEnabled");
        return gated;
    }

    private static InvocationExpressionSyntax? SoleCall(MethodDeclarationSyntax m)
    {
        ExpressionSyntax? e = m.ExpressionBody?.Expression
            ?? (m.Body?.Statements is [ExpressionStatementSyntax only] ? only.Expression : null);
        return e is InvocationExpressionSyntax call && CalledName(call) is not null ? call : null;
    }

    private static string? CalledName(InvocationExpressionSyntax call) => call.Expression switch
    {
        IdentifierNameSyntax id => id.Identifier.ValueText,
        MemberAccessExpressionSyntax ma => ma.Name.Identifier.ValueText,
        _ => null,
    };

    /// <summary>The lines of <paramref name="root"/> that hold a literal naming a §2023 clause that is none of the four proven shapes,
    /// grouped by their member's key (<c>Type.Member</c>; a literal outside any member is the type's).</summary>
    public static SortedDictionary<string, int> Unproven(SyntaxNode root, IReadOnlySet<string> gatedRaises)
    {
        var lines = new SortedDictionary<string, SortedSet<int>>(StringComparer.Ordinal);
        foreach (var token in root.DescendantTokens())
        {
            if (!IsText(token) || !token.Text.Contains("§2023", StringComparison.Ordinal) || Proven(token, gatedRaises)) continue;
            string key = MemberKey(token.Parent!);
            if (!lines.TryGetValue(key, out var set)) lines[key] = set = [];
            set.Add(LineOf(token));
        }
        return new SortedDictionary<string, int>(lines.ToDictionary(p => p.Key, p => p.Value.Count), StringComparer.Ordinal);
    }

    private static bool IsText(SyntaxToken t) => t.Kind() is SyntaxKind.StringLiteralToken or SyntaxKind.InterpolatedStringTextToken
        or SyntaxKind.SingleLineRawStringLiteralToken or SyntaxKind.MultiLineRawStringLiteralToken or SyntaxKind.Utf8StringLiteralToken;

    private static bool Proven(SyntaxToken token, IReadOnlySet<string> gatedRaises)
    {
        foreach (var node in token.Parent!.AncestorsAndSelf())
        {
            switch (node)
            {
                case AttributeArgumentSyntax:
                    return true;
                case ConditionalExpressionSyntax arms when (arms.WhenTrue.Span.Contains(token.Span) ? arms.WhenFalse : arms.WhenTrue) is var other
                    && !arms.Condition.Span.Contains(token.Span) && NamesEarlierEdition(other):
                    return true;
                case InvocationExpressionSyntax call when CalledName(call) is { } name
                    && (name == "EditionRule" || gatedRaises.Contains(name)) && call.ArgumentList.Span.Contains(token.Span):
                    return true;
                case ObjectCreationExpressionSyntax { Type: var type } creation when node.Parent is ThrowStatementSyntax or ThrowExpressionSyntax
                    && InvariantExceptions.Contains(SimpleName(type)) && creation.ArgumentList is { } args && args.Span.Contains(token.Span):
                    return true;
                case StatementSyntax or MemberDeclarationSyntax:
                    int line = LineOf(token);
                    return node.DescendantTokens().Any(t => LineOf(t) == line && IsEarlierEditionText(t));
            }
        }
        return false;
    }

    private static bool NamesEarlierEdition(SyntaxNode arm) => arm.DescendantTokens().Any(IsEarlierEditionText);

    private static bool IsEarlierEditionText(SyntaxToken t) => IsText(t) && t.Text is var s && !s.Contains("§2023", StringComparison.Ordinal)
        && EarlierEditions.Any(e => s.Contains(e, StringComparison.Ordinal));

    private static int LineOf(SyntaxToken t) => t.GetLocation().GetLineSpan().StartLinePosition.Line;

    private static string SimpleName(TypeSyntax type) => type switch
    {
        QualifiedNameSyntax q => q.Right.Identifier.ValueText,
        AliasQualifiedNameSyntax a => a.Name.Identifier.ValueText,
        SimpleNameSyntax s => s.Identifier.ValueText,
        _ => type.ToString(),
    };

    private static string MemberKey(SyntaxNode node)
    {
        var member = node.AncestorsAndSelf().OfType<MemberDeclarationSyntax>().FirstOrDefault(m => m is not BaseTypeDeclarationSyntax);
        var type = node.AncestorsAndSelf().OfType<BaseTypeDeclarationSyntax>().FirstOrDefault();
        string typeName = type?.Identifier.ValueText ?? "<file>";
        string memberName = member switch
        {
            MethodDeclarationSyntax m => m.Identifier.ValueText,
            ConstructorDeclarationSyntax => ".ctor",
            PropertyDeclarationSyntax p => p.Identifier.ValueText,
            IndexerDeclarationSyntax => "this[]",
            OperatorDeclarationSyntax o => "op_" + o.OperatorToken.ValueText,
            ConversionOperatorDeclarationSyntax => "op_Implicit",
            FieldDeclarationSyntax f => string.Join(",", f.Declaration.Variables.Select(v => v.Identifier.ValueText)),
            EventFieldDeclarationSyntax ev => string.Join(",", ev.Declaration.Variables.Select(v => v.Identifier.ValueText)),
            DelegateDeclarationSyntax d => d.Identifier.ValueText,
            EnumMemberDeclarationSyntax em => em.Identifier.ValueText,
            _ => "<type>",
        };
        return typeName + "." + memberName;
    }

    private static SortedDictionary<string, int> Measure()
    {
        var gated = GatedRaises(CSharpSyntaxTree.ParseText(File.ReadAllText(ExceptionStateFile)).GetRoot());
        var counts = new SortedDictionary<string, int>(StringComparer.Ordinal);
        foreach (string path in TrackedTree.Files(RuntimeSources))
        {
            var root = CSharpSyntaxTree.ParseText(File.ReadAllText(Path.Combine(TestRepo.Root, path))).GetRoot();
            foreach (var (member, n) in Unproven(root, gated)) counts[path + "#" + member] = n;
        }
        return counts;
    }

    [Fact]
    public void ARuntimeMessageCitingOnly2023_IsRecordedWithItsReading_AndNoMember_GainsOrKeepsAStaleCount()
    {
        var measured = Measure();
        var recorded = JsonSerializer.Deserialize<SortedDictionary<string, Entry>>(File.ReadAllText(RegisterFile), Json)!;
        if (Environment.GetEnvironmentVariable(RecordVariable) is { Length: > 0 } target)
        {
            var written = new SortedDictionary<string, Entry>(StringComparer.Ordinal);
            foreach (var (key, n) in measured)
                written[key] = new Entry(n, recorded.TryGetValue(key, out var was) ? was.At85 : "");
            File.WriteAllText(target, JsonSerializer.Serialize(written, Json).ReplaceLineEndings("\n") + "\n");
            return;
        }
        var problems = new List<string>();
        foreach (var (key, n) in measured)
            if (!recorded.TryGetValue(key, out var was)) problems.Add($"{key}: {n} line(s) cite a §2023 clause alone and the register records none — a NEW run-time message citing only the 2023 rule");
            else if (n > was.Lines) problems.Add($"{key}: {n} line(s) where the register records {was.Lines} — a NEW run-time message citing only the 2023 rule");
            else if (n < was.Lines) problems.Add($"{key}: {n} line(s) where the register records {was.Lines} — lower the entry");
        foreach (var (key, entry) in recorded)
        {
            if (!measured.ContainsKey(key)) problems.Add($"{key}: no line cites a §2023 clause alone any more — remove the entry");
            if (string.IsNullOrWhiteSpace(entry.At85)) problems.Add($"{key}: the entry carries no reading (at85) of why a COBOL-85 run never prints it");
        }
        Assert.True(problems.Count == 0,
            "a message the run time builds that cites §2023 alone at --std 85 contradicts kb/Work PB4950's decision; cite through ExceptionState.EditionRule or take the "
            + $"citation from the call site (CallSiteRules), or record why a COBOL-85 run cannot print it — {RegisterFile}:\n  " + string.Join("\n  ", problems));
    }

    private const string Planted = """
        class ExceptionEngine
        {
            private void FatalIfEnabled(bool on, string ec, string detail) { }
            public void SubscriptError(string detail) => FatalIfEnabled(true, "EC-BOUND-SUBSCRIPT", detail);
            public long ArgumentError(string detail) { if (IsCobol85) throw new X(detail); FatalIfEnabled(true, "EC-ARGUMENT-FUNCTION", detail); return 0; }
        }
        static class ExceptionState
        {
            public static void SubscriptErrorStatic(string detail) => E.SubscriptError(detail);
        }
        class C
        {
            void Counted() => throw new X("a (ISO §2023:14.9.4.4 GR3b)");
            string Interpolated(int x) => $"a {x} (ISO §2023:14.9.4.4 GR3b)";
            void TwoLines() => throw new X("a (ISO §2023:14.9.4.4 GR3b) "
                + "and §2023:14.9.4.4 GR3c");
            void Earlier() => throw new X("a (§1985:X.5.2.4 GR3)");
            void Comment() { } // §2023:14.9.4.4 GR3b in a comment
            void Edition() => x(EditionRule("§1989:A.2.14.3 AR1", "§2023:15.36.3 AR1"));
            void EditionComputed() => x(EditionRule(Rule1985(org), "§2023:9.1.13.1"));
            void Beside() => x("§2023:9.1.13.1", "§1985:VII.1.3.5 p3");
            string Arms(bool at85) => at85
                ? "bad (§1989:A.2.16.3 AR1)"
                : $"bad {1} (§2023:15.46.3)";
            string ArmsBoth2023(bool at85) => at85
                ? "bad (§2023:15.46.3)"
                : "bad (§2023:15.46.4)";
            void NotBeside() => x(cobol85 ? "§1985:VII.1.3.5 p3" : "x",
                "§2023:9.1.13.1");
            void OneLiteralBoth() => x("(ISO §2023:8.4.3.2.4 GR6b, §2002:8.4.2.2.3 GR5)");
            void Gated() => ExceptionState.SubscriptErrorStatic("out of range (ISO §2023:14.7.4)");
            void GatedInstance(ExceptionState e) => e.SubscriptError($"out of range {1} (ISO §2023:14.7.4)");
            void NotGated(ExceptionState e) => e.ArgumentError("bad (ISO §2023:15.3 AR14)");
            void Invariant() => throw new InvalidOperationException("unreachable (§2023:14.7.4)");
            void InvariantQualified() => throw new System.InvalidOperationException("unreachable (§2023:14.7.4)");
            void CobolThrow() => throw new CobolFatalException("EC-X", "reached (§2023:14.7.4)");
            [Suppress("IL2075", Justification = "§2023:8.3 names it")] void Attributed() { }
        }
        """;

    [Fact]
    public void TheSweep_CountsEachUnprovenShape_AndProvesEachProvenOne()
    {
        var root = CSharpSyntaxTree.ParseText(Planted).GetRoot();
        var gated = GatedRaises(root);
        Assert.Equal(["SubscriptError", "SubscriptErrorStatic"], gated.Order(StringComparer.Ordinal));
        var counted = Unproven(root, gated);
        Assert.Equal(new Dictionary<string, int>
        {
            ["C.Counted"] = 1, ["C.Interpolated"] = 1, ["C.TwoLines"] = 2, ["C.OneLiteralBoth"] = 1, ["C.NotGated"] = 1, ["C.CobolThrow"] = 1, ["C.NotBeside"] = 1, ["C.ArmsBoth2023"] = 2,
        }, counted);
    }
}
