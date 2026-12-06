// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Characterization;

/// <summary>
/// The P7 Step 4b guard, now FORBID-ALL (DESIGN-codegen-backend §3): every C# fragment naming a runtime member routes
/// through the <c>nameof</c>-anchored <c>RuntimeApi</c> façade, so a runtime rename breaks ONE file at compile
/// time. The Step-9-final sweep (DEVLOG 810) drove every Step-9 emitter to ZERO; Step 12 routed
/// <c>IntrinsicRenderer</c> (the static-channel deletion); kb/Work PB2302 (step 1 of the RuntimeApi extract) routed the
/// last three, <c>NumericRenderer</c>, <c>ConditionRenderer</c> and <c>OperandText</c>, and emptied the ratchet's table, so
/// no file of the C# back end (src/WiseOwl.Cobol.Backend.CSharp) outside the façade and the anchored writers holds a bare runtime access. kb/Work PB6373 widened the
/// guard past the <c>Cobol</c> prefix: the second test reads the runtime's public type names from its assembly and counts
/// them in every back-end file's string literals.
/// <para><b>Counting rule (the Step-9-final recorded refinement):</b> comment lines (<c>//</c>-led) are
/// stripped before matching — a comment can never mis-emit text, and doc-comment <c>cref</c>s are already
/// compile-validated. <c>CobolRounding.</c> and <c>CobolPassMode.</c> member accesses are excluded — in
/// the back end those are always TYPED enum arguments (compile-checked); their EMITTED-text forms render
/// exclusively through the façade's <c>RoundingText</c>/<c>PassModeText</c> anchors, so a rename still breaks
/// <c>RuntimeApi.cs</c> at compile time. Reads files with <c>File.ReadAllText</c>, NOT a grep subprocess —
/// <c>ConditionRenderer.cs</c> historically carried a literal NUL that made it invisible to ripgrep
/// (DEVLOG 788/790).</para>
/// </summary>
public sealed class RuntimeApiGuardTests
{
    /// <summary>Matches a bare runtime member-access fragment. Excluded by construction: the <c>WiseOwl.Cobol.</c>
    /// namespace (a dot follows its <c>Cobol</c>, where the pattern needs a letter), the compiler-internal <c>CobolLiteral.</c> codec (not a runtime type), the two typed-enum
    /// runtime types (<c>CobolRounding.</c>/<c>CobolPassMode.</c> — see the counting rule above), and
    /// <c>CobolNames.</c>, the ONE Annex C word fold the emitters CALL at compile time to compare COBOL words (kb/Work
    /// PB1402) — never a fragment of emitted text.</summary>
    private static readonly Regex Bare = new(@"\bCobol(?!Literal\.|Rounding\.|PassMode\.|Names\.)[A-Za-z0-9]+\.", RegexOptions.Compiled);

    /// <summary>The files, besides <c>Roslyn/RuntimeApi.cs</c>, that write a runtime NAME into emitted text, each through
    /// <c>typeof</c>, <c>nameof</c> or a typed constant, so that a runtime rename still breaks that file at compile time —
    /// which is the ratchet's whole purpose. <c>RepositoryAttributeRenderer.cs</c> is the one place the repository
    /// attributes' syntax is written (DESIGN-external-repository §3.9, §12: it took <c>RuntimeApi.ModuleRecordAttribute</c>
    /// over), and the attribute types are not callable members the façade wraps. Adding a file here needs the same reason.</summary>
    private static readonly HashSet<string> AnchoredWriters = new(StringComparer.OrdinalIgnoreCase)
    {
        "RepositoryAttributeRenderer.cs",
    };

    [Fact]
    public void No_codegen_file_holds_a_bare_runtime_access()
    {
        string codeGen = TestRepo.Src("WiseOwl.Cobol.Backend.CSharp");
        Assert.True(Directory.Exists(codeGen), codeGen);
        var over = new List<string>();
        foreach (string file in Directory.EnumerateFiles(codeGen, "*.cs", SearchOption.AllDirectories))
        {
            string name = Path.GetRelativePath(codeGen, file).Replace('\\', '/');
            if (name is "Roslyn/RuntimeApi.cs" || AnchoredWriters.Contains(name)) continue;   // the façade itself, and the anchored writers
            string code = string.Join("\n",
                File.ReadAllLines(file).Where(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal)));
            int count = Bare.Matches(code).Count;
            if (count > 0)
                over.Add($"{name}: {count} bare Cobol*. accesses — route the emission through RuntimeApi");
        }
        Assert.True(over.Count == 0, string.Join("\n", over));
    }

    /// <summary>The runtime's public type names, read from the runtime assembly itself (kb/Work PB6373): the set a bare
    /// runtime name in emitted text can spell, whatever its prefix. <see cref="Bare"/> sees only the <c>Cobol</c>-prefixed
    /// ones; <c>AcceptSource</c>, <c>ExceptionState</c>, <c>DispatchResult</c> and the rest are runtime types too, and an
    /// emitted fragment that spells one breaks every compiled program, not the compiler, when the type is renamed.</summary>
    private static readonly HashSet<string> RuntimeTypeNames =
        [.. typeof(WiseOwl.Cobol.Runtime.CobolBool).Assembly.GetExportedTypes().Where(t => !t.IsNested)
            .Select(t => t.Name.Split('`')[0])];

    /// <summary>A runtime type name written as the head of a member access in emitted text: <c>Name.</c>.</summary>
    private static readonly Regex RuntimeAccess = new(@"\b([A-Z][A-Za-z0-9]*)\.(?=[A-Z_])", RegexOptions.Compiled);

    /// <summary>Count the runtime type names one back-end file spells into EMITTED TEXT: the text of its string literals and
    /// the literal parts of its interpolated strings, read through Roslyn's own tokens (so a comment, a <c>typeof</c>, a
    /// <c>nameof</c> or a typed call, each a compile error on a rename, never counts).</summary>
    private static int BareRuntimeNamesInEmittedText(string file)
    {
        var root = CSharpSyntaxTree.ParseText(File.ReadAllText(file)).GetRoot();
        int count = 0;
        foreach (var token in root.DescendantTokens())
        {
            if (!token.IsKind(SyntaxKind.StringLiteralToken)
                && !token.IsKind(SyntaxKind.InterpolatedStringTextToken)) continue;
            foreach (Match m in RuntimeAccess.Matches(token.ValueText))
                if (RuntimeTypeNames.Contains(m.Groups[1].Value)) count++;
        }
        return count;
    }

    /// <summary>⛔ EVERY RUNTIME TYPE NAME, NOT ONLY THE <c>Cobol</c>-PREFIXED ONES, REACHES EMITTED TEXT THROUGH THE FAÇADE
    /// (kb/Work PB6373; DESIGN-architecture-review §8.3 (9)). Measured when this test was added: 236 spellings of 132 members
    /// in 24 files of the code generator (then the compiler's CodeGen folder), <c>ExceptionState</c>, <c>DispatchResult</c>, <c>HostLanding</c>, <c>AcceptSource</c>,
    /// <c>ProgramRegistry</c> and others, which <see cref="Bare"/> could not see; each now writes its
    /// <c>RuntimeApi.Access</c> anchor, so a runtime rename breaks <c>RuntimeApi.cs</c> at compile time.</summary>
    [Fact]
    public void No_codegen_file_spells_a_runtime_type_into_emitted_text()
    {
        string codeGen = TestRepo.Src("WiseOwl.Cobol.Backend.CSharp");
        Assert.True(RuntimeTypeNames.Contains("ExceptionState") && RuntimeTypeNames.Contains("CobolBool"),
            "the runtime type set did not load from the runtime assembly");
        var over = new List<string>();
        foreach (string file in Directory.EnumerateFiles(codeGen, "*.cs", SearchOption.AllDirectories).Order(StringComparer.Ordinal))
        {
            string name = Path.GetRelativePath(codeGen, file).Replace('\\', '/');
            if (name is "Roslyn/RuntimeApi.cs" || AnchoredWriters.Contains(name)) continue;   // the façade itself, and the anchored writers
            if (BareRuntimeNamesInEmittedText(file) is var count and > 0)
                over.Add($"{name}: {count} runtime type names spelled in emitted text — write the RuntimeApi.Access anchor");
        }
        Assert.True(over.Count == 0, string.Join("\n", over));
    }
}
