// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using ILVerify;
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>One verifier finding: its text (<c>Type::Method: Code: message [arguments]</c>) and the known class that explains
/// it, or null when none does.</summary>
internal sealed record IlFinding(string Text, string? Class)
{
    public override string ToString() => Class is null ? Text : $"{Text} ({Class})";
}

/// <summary>
/// THE IL VERIFIER (kb/Work PB6846, plan r2 section 4.1 W1-4): ECMA-335 III.1.8 verification of an image, by
/// <c>Microsoft.ILVerification</c>, an authority that is neither writer. The images are otherwise decoded by
/// System.Reflection.Metadata and run by CoreCLR, which type-checks only the methods that run; the verifier checks every
/// method body and every metadata row it reads, executed or not.
/// <para>The resolver is the COMPILE'S OWN reference set (<see cref="AssemblyPackager.ReferenceAssemblyPaths"/>, the
/// framework reference assemblies the compiler builds a program against, and <see cref="AssemblyPackager.RuntimePath"/>, the
/// runtime it is deployed with), plus the image under test, so an assembly the program references resolves exactly as it did
/// when it was compiled. The system module is <c>System.Runtime</c>, the reference identity every compile names.</para>
/// <para>Nothing is filtered: every finding is returned, and a finding of one of the classes the C# compiler's own
/// output carries is TAGGED (<see cref="IlFinding.Class"/>), so a test asserts the rest empty and still counts the tagged.</para>
/// <para>ILVerify stops at a basic block that reported a finding: it verifies the rest of that block but never the blocks reached
/// only through it (<c>ILImporter.PropagateControlFlow</c> returns while the block's error count is non-zero). A tagged site
/// would therefore hide whatever follows it, so an image with a tagged site is verified twice: as written, and as the copy
/// <see cref="IlIdioms.Neutralize"/> makes, in which no tagged site is a finding; the second run's findings join the first's.
/// What neutralizing removes from the copy (a non-idiom access of a field whose idiom site was neutralized) the first run must
/// have reported, or the access is reported here as unreached.</para>
/// </summary>
internal static class IlVerifier
{
    /// <summary>The system module of the reference set: the facade that defines <c>System.Object</c> in a reference pack.</summary>
    private const string SystemModule = "System.Runtime";

    /// <summary>The classes of finding that are the C# compiler's own idiom, so the Roslyn image of the same program
    /// carries them too (<c>CilIlVerifyTests.TheCSharpImage_CarriesOnlyTheTaggedClasses</c> proves it). A finding is tagged only
    /// when it falls on a site <see cref="IlIdioms"/> located by its exact shape:
    /// <list type="bullet">
    /// <item><see cref="AddressOfInitOnly"/>: <c>ldsflda</c> of a <c>readonly</c> static field outside its static constructor,
    /// how an <c>in</c> argument (a readonly address of a static profile) is passed. ECMA-335 III.4.12 leaves it unverifiable;
    /// the address is consumed only by a read (an <c>in</c> parameter, the <c>this</c> of a readonly member other than a
    /// constructor or an <c>init</c> accessor, <c>ldobj</c>,
    /// <c>ldfld</c>), never written through.</item>
    /// <item><see cref="UnpinIdiom"/>: <c>ldc.i4 0; conv.u; stloc</c> into a pinned by-ref local, how a <c>fixed</c> ends.</item>
    /// <item><see cref="InlineArrayHelper"/>: a finding inside the C# compiler's own <c>&lt;PrivateImplementationDetails&gt;::InlineArray*</c> helpers, which it synthesizes for a
    /// span collection expression of computed elements (an <c>InlineArrayN&lt;T&gt;</c> on the stack read through <c>Unsafe.As</c> and <c>MemoryMarshal.CreateReadOnlySpan</c>, which
    /// ECMA-335 III.1.8 cannot verify). The CIL back ends build such a span from an array (<c>IlBodyEmitter.Visit(SpanInit)</c>) and synthesize no helper.</item>
    /// </list></summary>
    public const string AddressOfInitOnly = "address-of-initonly", UnpinIdiom = "unpin-idiom", InlineArrayHelper = "inline-array-helper";

    private static readonly Lazy<ImmutableDictionary<string, string>> s_referenceSet = new(BuildReferenceSet);

    private static ImmutableDictionary<string, string> BuildReferenceSet()
    {
        var set = ImmutableDictionary.CreateBuilder<string, string>(StringComparer.OrdinalIgnoreCase);
        foreach (string path in AssemblyPackager.ReferenceAssemblyPaths) set[Path.GetFileNameWithoutExtension(path)] = path;
        set[Path.GetFileNameWithoutExtension(AssemblyPackager.RuntimePath)] = AssemblyPackager.RuntimePath;
        return set.ToImmutable();
    }

    /// <summary>Every finding the verifier reports for the assembly <paramref name="image"/>, whose references to another COBOL module resolve in
    /// <paramref name="references"/> (the external repository's assemblies it was compiled against). Empty when the image verifies clean. A reference the set does not
    /// hold is itself a finding (the verifier cannot check what it cannot resolve), never skipped.</summary>
    public static IReadOnlyList<IlFinding> Verify(byte[] image, IReadOnlyList<string>? references = null)
    {
        using var self = new PEReader(ImmutableArray.Create(image));
        MetadataReader reader = self.GetMetadataReader();
        string selfName = reader.GetString(reader.GetAssemblyDefinition().Name);
        ImmutableDictionary<string, string> set = s_referenceSet.Value.SetItems((references ?? []).Select(p => KeyValuePair.Create(Path.GetFileNameWithoutExtension(p), p)));
        using var resolver = new Resolver(selfName, self, set);
        IlIdioms.Sites sites = IlIdioms.Locate(self, name => resolver.ResolveAssembly(new AssemblyNameInfo(name)));
        var findings = new List<Located>(Run(self, resolver, sites));
        if (!sites.Any) return [.. findings.Select(f => f.Finding)];

        using var neutral = new PEReader(ImmutableArray.Create(IlIdioms.Neutralize(image, self, sites)));
        using var neutralResolver = new Resolver(selfName, neutral, set);
        var seen = findings.Select(f => f.Finding.Text).ToHashSet(StringComparer.Ordinal);
        findings.AddRange(Run(neutral, neutralResolver, sites).Where(f => seen.Add(f.Finding.Text)));
        foreach (IlInitOnlyAccess access in sites.NeutralizedFieldAccesses)
            if (!findings.Any(f => f.Method == access.Method && f.Offset == access.Offset && f.Code == VerifierError.InitOnly))
                findings.Add(new Located(new IlFinding($"{Where(reader, access.Method)}: InitOnly: {access.OpCode} of a readonly static field "
                    + $"outside its static constructor, unreached by the verifier [Offset={access.Offset}]", null), access.Method, access.Offset, VerifierError.InitOnly));
        return [.. findings.Select(f => f.Finding)];
    }

    /// <summary>The findings no known class explains: what a test asserts empty.</summary>
    public static IReadOnlyList<IlFinding> Unexpected(IEnumerable<IlFinding> findings) => [.. findings.Where(f => f.Class is null)];

    /// <summary>A finding with the method and the IL offset it names.</summary>
    private sealed record Located(IlFinding Finding, MethodDefinitionHandle Method, int? Offset, VerifierError Code);

    /// <summary>One verifier run over <paramref name="pe"/>, each finding tagged when it falls on a located idiom site of its class.</summary>
    private static List<Located> Run(PEReader pe, Resolver resolver, IlIdioms.Sites sites)
    {
        MetadataReader reader = pe.GetMetadataReader();
        var verifier = new Verifier(resolver);
        verifier.SetSystemModuleName(new AssemblyNameInfo(SystemModule));
        var findings = new List<Located>();
        foreach (VerificationResult r in verifier.Verify(pe))
        {
            int? offset = r.ErrorArguments?.FirstOrDefault(a => a.Name == "Offset")?.Value as int?;
            string? cls = r.Method.IsNil || offset is not int at ? null
                : r.Code == VerifierError.InitOnly && sites.Idioms.Contains(new IlIdiomSite(r.Method, at, AddressOfInitOnly)) ? AddressOfInitOnly
                : r.Code == VerifierError.StackUnexpected && sites.Idioms.Contains(new IlIdiomSite(r.Method, at, UnpinIdiom)) ? UnpinIdiom
                : IsInlineArrayHelper(reader, r.Method) ? InlineArrayHelper
                : null;
            findings.Add(new Located(new IlFinding($"{Where(reader, r)}: {r.Code}: {r.Message}{Arguments(r)}", cls), r.Method, offset, r.Code));
        }
        return findings;
    }

    /// <summary>Whether <paramref name="handle"/> is one of the C# compiler's inline-array helpers (<see cref="InlineArrayHelper"/>): a method named <c>InlineArray…</c> of the
    /// module's <c>&lt;PrivateImplementationDetails&gt;</c> type, which only the compiler can declare (its name is no C# identifier).</summary>
    private static bool IsInlineArrayHelper(MetadataReader reader, MethodDefinitionHandle handle)
    {
        MethodDefinition method = reader.GetMethodDefinition(handle);
        TypeDefinition type = reader.GetTypeDefinition(method.GetDeclaringType());
        return reader.StringComparer.Equals(type.Name, "<PrivateImplementationDetails>") && reader.GetString(method.Name).StartsWith("InlineArray", StringComparison.Ordinal);
    }

    /// <summary>The verifier's named arguments (the offending IL offset, the expected and found types), which its message
    /// text alone does not carry.</summary>
    private static string Arguments(VerificationResult r) =>
        r.ErrorArguments is { Length: > 0 } args ? " [" + string.Join(", ", args.Select(a => $"{a.Name}={a.Value}")) + "]" : "";

    private static string Where(MetadataReader reader, VerificationResult r)
    {
        if (r.Method.IsNil && r.Type.IsNil) return "(module)";
        return r.Method.IsNil ? reader.GetString(reader.GetTypeDefinition(r.Type).Name) : Where(reader, r.Method);
    }

    private static string Where(MetadataReader reader, MethodDefinitionHandle handle)
    {
        MethodDefinition method = reader.GetMethodDefinition(handle);
        return $"{reader.GetString(reader.GetTypeDefinition(method.GetDeclaringType()).Name)}::{reader.GetString(method.Name)}";
    }

    /// <summary>The reference set plus the image under test, by simple assembly name.</summary>
    private sealed class Resolver(string selfName, PEReader self, ImmutableDictionary<string, string> set) : IResolver, IDisposable
    {
        private readonly Dictionary<string, PEReader?> _opened = new(StringComparer.OrdinalIgnoreCase);

        /// <summary>One reader per assembly for the verifier's lifetime: the verifier builds one type-system module per reader it
        /// is handed, and two readers of one assembly are two sets of types that never compare equal.</summary>
        public PEReader? ResolveAssembly(AssemblyNameInfo assemblyName)
        {
            string name = assemblyName.Name ?? "";
            if (string.Equals(name, selfName, StringComparison.OrdinalIgnoreCase)) return self;
            if (!_opened.TryGetValue(name, out PEReader? reader))
                _opened[name] = reader = set.TryGetValue(name, out string? path) ? new PEReader(File.OpenRead(path)) : null;   // the verifier reports an unresolved reference as a finding
            return reader;
        }

        public PEReader? ResolveModule(AssemblyNameInfo referencingAssembly, string fileName) => null;

        public void Dispose()
        {
            foreach (PEReader? reader in _opened.Values) reader?.Dispose();
        }
    }
}
