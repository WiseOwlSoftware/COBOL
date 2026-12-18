// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Text;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Backend;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ AN IL IMAGE DEBUGS AS THE C# BACK END'S DOES (kb/Work PB7250). The C# back end's image is the comparison: what a debugger reads of it, Roslyn wrote, and a program
/// compiled by default (<c>auto</c>) must debug the same whichever back end it was handed to. For each admitted witness, the srm and the cecil image against the C# one:
/// <list type="bullet">
/// <item>the assembly's <c>DebuggableAttribute</c> is the C# image's: the same constructor and the same value (the JIT's optimization and sequence-point modes);</item>
/// <item>the portable PDB's ImportScope table is the C# PDB's: the same chain of scopes, each with the same imports (a namespace by its name, an alias by its name and the
/// full name of the type it names), and every LocalScope names the same scope of it;</item>
/// <item>each method's local scopes hold the C# PDB's: the same nesting, each scope listing the named locals of its C# counterpart. Roslyn compiles the C# under
/// <c>OptimizationLevel.Release</c>, whose optimizer keeps some locals on the evaluation stack and names them nowhere, and writes no scope of a block whose every local it
/// so dropped; the IL image keeps every local the tree declares. So the C# tree is to EMBED in the IL tree: the roots correspond; a C# scope's names are among its IL
/// counterpart's; and its nested scopes correspond, in order, to scopes nested in the counterpart, an IL scope with no counterpart (a block whose locals Roslyn dropped)
/// passing through to the scopes it encloses. A local misplaced in an outer or an inner scope, or missing, fails; a local Roslyn dropped is an IL local more. A method
/// whose C# scopes list no name holds nothing to compare.</item>
/// </list>
/// A local function or a lambda is a method the C# compiler names <c>&lt;Outer&gt;g__Name|m_n</c> or <c>&lt;Outer&gt;b__m_n</c> by ordinals of its own counting, and may place in a
/// display class where the IL emitter places it in the declaring type: such a method is matched by its outermost declaring type, its name without the ordinals and its
/// place among the methods so named. A display class's instance is the local <c>CS$&lt;&gt;8__locals</c> and an ordinal, the name a C# expression evaluator recognizes by its
/// prefix: it is compared without the ordinal.
/// </summary>
public sealed partial class CilDebugInfoTests
{
    /// <summary>A name the C# compiler generates for a local function (<c>&lt;Outer&gt;g__Name|m_n</c>) or a lambda (<c>&lt;Outer&gt;b__m_n</c>): its stem, without the ordinals.</summary>
    [GeneratedRegex(@"^(?<stem><[^>]*>(?:g__[^|]*\||b__))\d+(?:_\d+)?$")]
    private static partial Regex Synthesized();

    /// <summary>A display class's instance local, <c>CS$&lt;&gt;8__locals</c> and an ordinal.</summary>
    [GeneratedRegex(@"^CS\$<>8__locals\d+$")]
    private static partial Regex DisplayLocal();

    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.Admitted.Select(w => w.Name)];

    [Theory]
    [MemberData(nameof(Witnesses))]
    public void IlImages_DebugAsTheCSharpImageDoes(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            CilCompilation csharp = compilations[0];
            string expectedAttribute = Debuggable(csharp.Dll);
            DebugInfo expected = DebugInfo.Read(csharp.Dll, csharp.Pdb);
            Assert.NotEmpty(expected.ImportScopes);
            Assert.NotEmpty(expected.Methods);
            foreach (CilCompilation c in compilations.Skip(1))
            {
                string who = $"{BackendNames.Of(c.Backend)} on {witness}";
                Assert.Equal(expectedAttribute, Debuggable(c.Dll));
                DebugInfo actual = DebugInfo.Read(c.Dll, c.Pdb);
                Assert.True(expected.ImportScopes.SequenceEqual(actual.ImportScopes),
                    $"{who}: the import scopes differ\nC#:\n  {string.Join("\n  ", expected.ImportScopes)}\nIL:\n  {string.Join("\n  ", actual.ImportScopes)}");
                Assert.True(expected.ScopeImports.SetEquals(actual.ScopeImports),
                    $"{who}: the local scopes name the import scopes [{string.Join(", ", actual.ScopeImports)}], the C# PDB's [{string.Join(", ", expected.ScopeImports)}]");
                var differences = new List<string>();
                foreach (string method in expected.Methods.Keys.Union(actual.Methods.Keys).Order(StringComparer.Ordinal))
                {
                    Scope? roslyn = expected.Methods.GetValueOrDefault(method);
                    Scope? il = actual.Methods.GetValueOrDefault(method);
                    if (roslyn is null || roslyn.AllNames().Count == 0) continue;
                    if (il is null || !Embeds(roslyn, il))
                        differences.Add($"{method}\n    C#: {roslyn}\n    IL: {(il is null ? "(none)" : il.ToString())}");
                }
                Assert.True(differences.Count == 0, $"{who}: the local scopes of {differences.Count} methods differ in shape:\n  {string.Join("\n  ", differences)}");
            }
        });
    }

    /// <summary>Whether the C# scope <paramref name="roslyn"/> embeds in the IL scope <paramref name="il"/>: its names are among <paramref name="il"/>'s, and its nested scopes
    /// embed, in order, in scopes nested in <paramref name="il"/>, one that none embeds in passing through to the scopes it encloses (the class remarks).</summary>
    private static bool Embeds(Scope roslyn, Scope il)
    {
        if (!roslyn.Names.IsSubsetOf(il.Names)) return false;
        var candidates = new LinkedList<Scope>(il.Children);
        foreach (Scope child in roslyn.Children)
        {
            bool found = false;
            while (candidates.First is { } next)
            {
                candidates.RemoveFirst();
                if (Embeds(child, next.Value))
                {
                    found = true;
                    break;
                }
                for (int i = next.Value.Children.Count - 1; i >= 0; i--) candidates.AddFirst(next.Value.Children[i]);
            }
            if (!found) return false;
        }
        return true;
    }

    /// <summary>The assembly's <c>DebuggableAttribute</c>: its constructor's signature and its value blob, as text; "(none)" when it has none.</summary>
    private static string Debuggable(string dll)
    {
        using var metadata = new CilMetadata(dll);
        MetadataReader md = metadata.Reader;
        foreach (CustomAttributeHandle handle in md.GetAssemblyDefinition().GetCustomAttributes())
        {
            CustomAttribute attribute = md.GetCustomAttribute(handle);
            if (attribute.Constructor.Kind != HandleKind.MemberReference) continue;
            MemberReference constructor = md.GetMemberReference((MemberReferenceHandle)attribute.Constructor);
            if (constructor.Parent.Kind != HandleKind.TypeReference || CilMetadata.FullName(md, (TypeReferenceHandle)constructor.Parent) != "System.Diagnostics.DebuggableAttribute")
                continue;
            return $"{CilMetadata.MemberSignature(md, constructor.Signature)} = {Convert.ToHexString(md.GetBlobBytes(attribute.Value))}";
        }
        return "(none)";
    }

    /// <summary>A local scope's shape: the names it lists (locals, and constants as <c>const name</c>) and the scopes nested in it.</summary>
    private sealed class Scope(int start, int end)
    {
        public int Start { get; } = start;
        public int End { get; } = end;
        public SortedSet<string> Names { get; } = new(StringComparer.Ordinal);
        public List<Scope> Children { get; } = [];

        /// <summary>Every name the scope and those nested in it list.</summary>
        public HashSet<string> AllNames()
        {
            var all = new HashSet<string>(Names, StringComparer.Ordinal);
            foreach (Scope child in Children) all.UnionWith(child.AllNames());
            return all;
        }

        public override string ToString() => "{" + string.Join(" ", Names) + string.Concat(Children.Select(c => " " + c)) + "}";
    }

    /// <summary>The debugger's reading of one image and its PDB: the import scopes (each as its parent's row and its imports), the import scopes the local scopes name,
    /// and each method's local scopes as a tree, the method named by its type's full name, its name and its signature.</summary>
    private sealed record DebugInfo(List<string> ImportScopes, HashSet<int> ScopeImports, Dictionary<string, Scope> Methods)
    {
        public static DebugInfo Read(string dll, string pdb)
        {
            using var metadata = new CilMetadata(dll);
            MetadataReader md = metadata.Reader;
            using var provider = MetadataReaderProvider.FromPortablePdbStream(new MemoryStream(File.ReadAllBytes(pdb)));
            MetadataReader debug = provider.GetMetadataReader();

            var importScopes = new List<string>();
            foreach (ImportScopeHandle handle in debug.ImportScopes)
            {
                ImportScope scope = debug.GetImportScope(handle);
                var text = new StringBuilder($"{MetadataTokens.GetRowNumber(handle)} in {(scope.Parent.IsNil ? 0 : MetadataTokens.GetRowNumber(scope.Parent))}:");
                foreach (ImportDefinition import in scope.GetImports())
                    text.Append(' ').Append(import.Kind switch
                    {
                        ImportDefinitionKind.ImportNamespace => "using " + Utf8(debug, import.TargetNamespace),
                        ImportDefinitionKind.AliasType => $"using {Utf8(debug, import.Alias)} = {TypeName(md, import.TargetType)}",
                        _ => import.Kind.ToString(),
                    });
                importScopes.Add(text.ToString());
            }

            var scopeImports = new HashSet<int>();
            var methods = new Dictionary<string, Scope>(StringComparer.Ordinal);
            Dictionary<MethodDefinitionHandle, string> names = MethodNames(md);
            var open = new Dictionary<MethodDefinitionHandle, Stack<Scope>>();
            // LocalScope rows are sorted by method, then start ascending and length descending (Portable PDB v1.0): each row's parent is the nearest open one that encloses it
            foreach (LocalScopeHandle handle in debug.LocalScopes)
            {
                LocalScope row = debug.GetLocalScope(handle);
                scopeImports.Add(MetadataTokens.GetRowNumber(row.ImportScope));
                var scope = new Scope(row.StartOffset, row.EndOffset);
                foreach (LocalVariableHandle v in row.GetLocalVariables()) scope.Names.Add(DisplayLocal().Replace(debug.GetString(debug.GetLocalVariable(v).Name), "CS$<>8__locals"));
                foreach (LocalConstantHandle k in row.GetLocalConstants()) scope.Names.Add("const " + debug.GetString(debug.GetLocalConstant(k).Name));
                if (!open.TryGetValue(row.Method, out Stack<Scope>? stack))
                {
                    open.Add(row.Method, stack = new Stack<Scope>());
                    methods.Add(names[row.Method], scope);
                    stack.Push(scope);
                    continue;
                }
                while (stack.Count > 0 && !(stack.Peek().Start <= scope.Start && scope.End <= stack.Peek().End)) stack.Pop();
                Assert.True(stack.Count > 0, $"{dll}: a local scope [{scope.Start},{scope.End}) of {names[row.Method]} lies outside its method's root scope");
                stack.Peek().Children.Add(scope);
                stack.Push(scope);
            }
            return new DebugInfo(importScopes, scopeImports, methods);
        }

        private static string Utf8(MetadataReader debug, BlobHandle blob) => Encoding.UTF8.GetString(debug.GetBlobBytes(blob));

        private static string TypeName(MetadataReader md, EntityHandle type) => type.Kind switch
        {
            HandleKind.TypeReference => CilMetadata.FullName(md, (TypeReferenceHandle)type),
            HandleKind.TypeDefinition => CilMetadata.FullName(md, (TypeDefinitionHandle)type),
            _ => type.Kind.ToString(),
        };

        /// <summary>Each method's name for the comparison: its declaring type's full name, its name and its signature; for a local function or a lambda (a name the C#
        /// compiler generates, <c>&lt;Outer&gt;g__Name|m_n</c>, <c>&lt;Outer&gt;b__m_n</c>), its outermost declaring type, its name without the ordinals and its place, in row
        /// order, among the methods of that type so named.</summary>
        private static Dictionary<MethodDefinitionHandle, string> MethodNames(MetadataReader md)
        {
            var names = new Dictionary<MethodDefinitionHandle, string>();
            var seen = new Dictionary<string, int>(StringComparer.Ordinal);
            foreach (MethodDefinitionHandle handle in md.MethodDefinitions)
            {
                MethodDefinition method = md.GetMethodDefinition(handle);
                string name = md.GetString(method.Name);
                if (Synthesized().Match(name) is { Success: true } synthesized)
                {
                    TypeDefinitionHandle outermost = method.GetDeclaringType();
                    while (md.GetTypeDefinition(outermost).GetDeclaringType() is { IsNil: false } outer && md.GetString(md.GetTypeDefinition(outermost).Name).StartsWith('<'))
                        outermost = outer;
                    string key = $"{CilMetadata.FullName(md, outermost)}::{synthesized.Groups["stem"].Value}";
                    int place = seen.GetValueOrDefault(key);
                    seen[key] = place + 1;
                    names.Add(handle, $"{key} #{place}");
                }
                else names.Add(handle, $"{CilMetadata.FullName(md, method.GetDeclaringType())}::{name} {CilMetadata.MethodSignature(md, method.Signature)}");
            }
            return names;
        }
    }
}
