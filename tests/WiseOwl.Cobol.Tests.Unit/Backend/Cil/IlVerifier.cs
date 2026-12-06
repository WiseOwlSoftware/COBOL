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
/// <para>Nothing is filtered: every finding is returned, and a finding of one of the two classes the C# compiler's own
/// output carries is TAGGED (<see cref="IlFinding.Class"/>), so a test asserts the rest empty and still counts the tagged.</para>
/// </summary>
internal static class IlVerifier
{
    /// <summary>The system module of the reference set: the facade that defines <c>System.Object</c> in a reference pack.</summary>
    private const string SystemModule = "System.Runtime";

    /// <summary>The two classes of finding that are the C# compiler's own idiom, so the Roslyn image of the same program
    /// carries them too (<c>CilIlVerifyTests.TheCSharpImage_CarriesOnlyTheTaggedClasses</c> proves it), each recognized by the
    /// instruction the verifier names, never by its code alone:
    /// <list type="bullet">
    /// <item><see cref="AddressOfInitOnly"/>: <c>ldflda</c>/<c>ldsflda</c> of a <c>readonly</c> field outside its constructor,
    /// how an <c>in</c> argument (a readonly address of a static profile) is passed. ECMA-335 III.4.12 leaves it unverifiable;
    /// nothing is written through the address (a <c>stfld</c>/<c>stsfld</c> is not this class).</item>
    /// <item><see cref="UnpinIdiom"/>: <c>stloc</c> of a native-int zero into a pinned by-ref local, how a <c>fixed</c> ends.</item>
    /// </list></summary>
    public const string AddressOfInitOnly = "address-of-initonly", UnpinIdiom = "unpin-idiom";

    private static readonly Lazy<ImmutableDictionary<string, string>> s_referenceSet = new(BuildReferenceSet);

    private static ImmutableDictionary<string, string> BuildReferenceSet()
    {
        var set = ImmutableDictionary.CreateBuilder<string, string>(StringComparer.OrdinalIgnoreCase);
        foreach (string path in AssemblyPackager.ReferenceAssemblyPaths) set[Path.GetFileNameWithoutExtension(path)] = path;
        if (File.Exists(AssemblyPackager.RuntimePath)) set[Path.GetFileNameWithoutExtension(AssemblyPackager.RuntimePath)] = AssemblyPackager.RuntimePath;
        return set.ToImmutable();
    }

    /// <summary>Every finding the verifier reports for the assembly <paramref name="image"/>. Empty when the image verifies
    /// clean. A reference the set does not hold is itself a finding (the verifier cannot check what it cannot resolve), never
    /// skipped.</summary>
    public static IReadOnlyList<IlFinding> Verify(byte[] image)
    {
        using var self = new PEReader(ImmutableArray.Create(image));
        MetadataReader reader = self.GetMetadataReader();
        string selfName = reader.GetString(reader.GetAssemblyDefinition().Name);
        using var resolver = new Resolver(selfName, self);
        var verifier = new Verifier(resolver);
        verifier.SetSystemModuleName(new AssemblyNameInfo(SystemModule));
        var findings = new List<IlFinding>();
        foreach (VerificationResult r in verifier.Verify(self))
            findings.Add(new IlFinding($"{Where(reader, r)}: {r.Code}: {r.Message}{Arguments(r)}", ClassOf(self, reader, r)));
        return findings;
    }

    /// <summary>The findings no known class explains: what a test asserts empty.</summary>
    public static IReadOnlyList<IlFinding> Unexpected(IEnumerable<IlFinding> findings) => [.. findings.Where(f => f.Class is null)];

    private static string? ClassOf(PEReader pe, MetadataReader reader, VerificationResult r)
    {
        if (r.Method.IsNil || r.ErrorArguments is not { } args) return null;
        if (args.FirstOrDefault(a => a.Name == "Offset")?.Value is not int offset) return null;
        MethodDefinition method = reader.GetMethodDefinition(r.Method);
        if (method.RelativeVirtualAddress == 0) return null;
        byte[] il = pe.GetMethodBody(method.RelativeVirtualAddress).GetILBytes()!;
        if (offset >= il.Length) return null;
        byte op = il[offset];
        bool ldflda = op is 0x7C or 0x7F;   // ldflda, ldsflda
        bool stloc = op is 0x0A or 0x0B or 0x0C or 0x0D or 0x13   // stloc.0-3, stloc.s
            || (op == 0xFE && offset + 1 < il.Length && il[offset + 1] == 0x0E);   // stloc
        if (r.Code == VerifierError.InitOnly && ldflda) return AddressOfInitOnly;
        if (r.Code == VerifierError.StackUnexpected && stloc
            && args.FirstOrDefault(a => a.Name == "Found")?.Value?.ToString() == "Native Int") return UnpinIdiom;
        return null;
    }

    /// <summary>The verifier's named arguments (the offending IL offset, the expected and found types), which its message
    /// text alone does not carry.</summary>
    private static string Arguments(VerificationResult r) =>
        r.ErrorArguments is { Length: > 0 } args ? " [" + string.Join(", ", args.Select(a => $"{a.Name}={a.Value}")) + "]" : "";

    private static string Where(MetadataReader reader, VerificationResult r)
    {
        if (r.Method.IsNil && r.Type.IsNil) return "(module)";
        if (r.Method.IsNil) return reader.GetString(reader.GetTypeDefinition(r.Type).Name);
        MethodDefinition method = reader.GetMethodDefinition(r.Method);
        return $"{reader.GetString(reader.GetTypeDefinition(method.GetDeclaringType()).Name)}::{reader.GetString(method.Name)}";
    }

    /// <summary>The reference set plus the image under test, by simple assembly name.</summary>
    private sealed class Resolver(string selfName, PEReader self) : IResolver, IDisposable
    {
        private readonly Dictionary<string, PEReader?> _opened = new(StringComparer.OrdinalIgnoreCase);

        /// <summary>One reader per assembly for the verifier's lifetime: the verifier builds one type-system module per reader it
        /// is handed, and two readers of one assembly are two sets of types that never compare equal.</summary>
        public PEReader? ResolveAssembly(AssemblyNameInfo assemblyName)
        {
            string name = assemblyName.Name ?? "";
            if (string.Equals(name, selfName, StringComparison.OrdinalIgnoreCase)) return self;
            if (!_opened.TryGetValue(name, out PEReader? reader))
                _opened[name] = reader = s_referenceSet.Value.TryGetValue(name, out string? path) ? new PEReader(File.OpenRead(path)) : null;   // the verifier reports an unresolved reference as a finding
            return reader;
        }

        public PEReader? ResolveModule(AssemblyNameInfo referencingAssembly, string fileName) => null;

        public void Dispose()
        {
            foreach (PEReader? reader in _opened.Values) reader?.Dispose();
        }
    }
}
