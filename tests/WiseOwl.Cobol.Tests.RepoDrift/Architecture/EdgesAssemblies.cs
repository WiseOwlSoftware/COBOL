// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;

namespace WiseOwl.Cobol.Tests.RepoDrift.Architecture;

/// <summary>
/// THE ASSEMBLY EDGES (kb/Work PB6832, PB6834; docs/rearchitecture/DESIGN-backend-abstraction.md): the <c>assemblies</c> object
/// of <c>docs/rearchitecture/architecture-edges.json</c>, the rules the namespace layers cannot state because they hold
/// between BUILT ASSEMBLIES. The compiler (<see cref="Compiler"/>) holds the back-end contract and no back end; each code
/// generator is its own assembly (<see cref="Backends"/>) and references no other; a back-end library
/// (<see cref="BackendLibraries"/>: the CIL lowering and writer seam two back ends share) is referenced only by a back end
/// or a host and references no back end; only a host (<see cref="Hosts"/>, the CLI) composes the compiler with a back end;
/// a toolchain (<see cref="Toolchains"/>: Roslyn, Mono.Cecil) is referenced by its owners and by nothing else; an assembly
/// of <see cref="Forbidden"/> references none of the names listed for it (the CIL seam names no writer library); and the
/// compiler's friend grant (<c>InternalsVisibleTo</c>) is exactly <see cref="CompilerFriends"/>, so a new friend is a
/// reviewed edit of this file. A name ending <c>.*</c> admits every assembly below the prefix.
/// </summary>
internal sealed record EdgesAssemblies(
    string Rule,
    string Compiler,
    IReadOnlyList<string> Backends,
    IReadOnlyList<string> BackendLibraries,
    IReadOnlyList<EdgesToolchain> Toolchains,
    IReadOnlyList<EdgesForbidden> Forbidden,
    IReadOnlyList<string> Hosts,
    IReadOnlyList<string> CompilerFriends)
{
    /// <summary>Every assembly a back end's name has: a product assembly so named that neither <see cref="Backends"/> nor
    /// <see cref="BackendLibraries"/> lists is a back end this file has not placed.</summary>
    internal const string BackendFamily = "WiseOwl.Cobol.Backend.*";

    /// <summary>The checks over every product assembly's facts (<paramref name="product"/>, keyed by assembly name).</summary>
    public IReadOnlyList<string> Check(IReadOnlyDictionary<string, AssemblyFacts> product)
    {
        var failures = new List<string>();
        foreach (string backend in Backends.Where(b => !product.ContainsKey(b)))
        {
            failures.Add($"back end {backend} is no product assembly of WiseOwl.Cobol.sln: delete it from the assemblies' backends");
        }

        foreach (string library in BackendLibraries.Where(b => !product.ContainsKey(b)))
        {
            failures.Add($"back-end library {library} is no product assembly of WiseOwl.Cobol.sln: delete it from the assemblies' "
                         + "backendLibraries");
        }

        foreach (string host in Hosts.Where(h => !product.ContainsKey(h)))
        {
            failures.Add($"host {host} is no product assembly of WiseOwl.Cobol.sln: delete it from the assemblies' hosts");
        }

        foreach (EdgesForbidden rule in Forbidden.Where(f => !product.ContainsKey(f.Assembly)))
        {
            failures.Add($"the forbidden references of {rule.Assembly}, which is no product assembly of WiseOwl.Cobol.sln: delete them");
        }

        if (!product.ContainsKey(Compiler))
        {
            failures.Add($"the compiler {Compiler} is no product assembly of WiseOwl.Cobol.sln");
        }

        foreach (string name in product.Keys.Order(StringComparer.Ordinal)
                     .Where(n => ArchitectureEdges.Matches(BackendFamily, n) && !Backends.Contains(n) && !BackendLibraries.Contains(n)))
        {
            failures.Add($"{name} is named as a back end but the assemblies' backends and backendLibraries do not list it: place it");
        }

        foreach ((string name, AssemblyFacts facts) in product.OrderBy(p => p.Key, StringComparer.Ordinal))
        {
            bool isBackend = Backends.Contains(name);
            bool isLibrary = BackendLibraries.Contains(name);
            bool isHost = Hosts.Contains(name);
            foreach (string reference in facts.References.Order(StringComparer.Ordinal))
            {
                if (Backends.Contains(reference))
                {
                    if (isBackend)
                    {
                        failures.Add($"back end {name} references back end {reference}: no back end references another");
                    }
                    else if (isLibrary)
                    {
                        failures.Add($"back-end library {name} references back end {reference}: a library the back ends share "
                                     + "references none of them");
                    }
                    else if (!isHost)
                    {
                        failures.Add($"{name} references back end {reference}: only a host ({string.Join(", ", Hosts)}) composes "
                                     + "the compiler with a back end");
                    }
                }

                if (BackendLibraries.Contains(reference) && !isBackend && !isLibrary && !isHost)
                {
                    failures.Add($"{name} references back-end library {reference}: only a back end or a host references it");
                }

                foreach (EdgesToolchain toolchain in Toolchains.Where(t => !t.Owners.Contains(name)
                                                                          && t.Assemblies.Any(p => ArchitectureEdges.Matches(p, reference))))
                {
                    failures.Add($"{name} references {reference}, a back end's toolchain: only {string.Join(", ", toolchain.Owners)} "
                                 + "references it");
                }

                foreach (EdgesForbidden rule in Forbidden.Where(f => f.Assembly == name
                                                                    && f.References.Any(p => ArchitectureEdges.Matches(p, reference))))
                {
                    failures.Add($"{name} references {reference}, which the assemblies' forbidden list denies it: {rule.Reason}");
                }
            }
        }

        if (product.TryGetValue(Compiler, out AssemblyFacts? compiler))
        {
            var granted = compiler.InternalsVisibleTo.Order(StringComparer.Ordinal).ToList();
            var pinned = CompilerFriends.Order(StringComparer.Ordinal).ToList();
            if (!granted.SequenceEqual(pinned))
            {
                failures.Add($"the compiler grants InternalsVisibleTo [{string.Join(", ", granted)}] but the assemblies' compilerFriends "
                             + $"pin [{string.Join(", ", pinned)}]: a friend is a reviewed edit of the edges file");
            }

            foreach (string friend in granted.Where(f => product.ContainsKey(f) && !Backends.Contains(f) && !BackendLibraries.Contains(f)))
            {
                failures.Add($"the compiler grants its internals to product assembly {friend}, which is no back end and no back-end library");
            }
        }

        return failures;
    }
}

/// <summary>A back end's toolchain (<see cref="EdgesAssemblies.Toolchains"/>): the assembly names (<see cref="Assemblies"/>,
/// patterns) that only <see cref="Owners"/> reference.</summary>
internal sealed record EdgesToolchain(IReadOnlyList<string> Owners, IReadOnlyList<string> Assemblies);

/// <summary>The references one product assembly (<see cref="Assembly"/>) must not make (<see cref="References"/>, patterns), even
/// where another assembly may, with the <see cref="Reason"/> a failure names (<see cref="EdgesAssemblies.Forbidden"/>).</summary>
internal sealed record EdgesForbidden(string Assembly, IReadOnlyList<string> References, string Reason);

/// <summary>One built assembly's facts as its metadata states them: the names of its AssemblyRef table (ECMA-335
/// II.22.5) and the assembly names its <c>InternalsVisibleToAttribute</c>s grant.</summary>
internal sealed record AssemblyFacts(IReadOnlySet<string> References, IReadOnlyList<string> InternalsVisibleTo)
{
    /// <summary>Read from the image at <paramref name="path"/>.</summary>
    public static AssemblyFacts Read(string path)
    {
        using var pe = new PEReader(File.OpenRead(path));
        MetadataReader md = pe.GetMetadataReader();
        var references = md.AssemblyReferences
            .Select(h => md.GetString(md.GetAssemblyReference(h).Name))
            .ToHashSet(StringComparer.Ordinal);
        var friends = new List<string>();
        foreach (CustomAttributeHandle handle in md.GetAssemblyDefinition().GetCustomAttributes())
        {
            CustomAttribute attribute = md.GetCustomAttribute(handle);
            if (AttributeTypeName(md, attribute) != "System.Runtime.CompilerServices.InternalsVisibleToAttribute")
            {
                continue;
            }

            // ECMA-335 II.23.3: the prolog 0x0001, then the one fixed argument as a SerString.
            BlobReader blob = md.GetBlobReader(attribute.Value);
            if (blob.ReadUInt16() != 1 || blob.ReadSerializedString() is not { } granted)
            {
                throw new InvalidDataException($"{path}: an InternalsVisibleToAttribute blob this reader cannot decode");
            }

            // a strong-named grant carries ", PublicKey=…" after the assembly name
            friends.Add(granted.Split(',')[0].Trim());
        }

        return new AssemblyFacts(references, friends);
    }

    private static string AttributeTypeName(MetadataReader md, CustomAttribute attribute)
    {
        EntityHandle type = attribute.Constructor.Kind switch
        {
            HandleKind.MemberReference => md.GetMemberReference((MemberReferenceHandle)attribute.Constructor).Parent,
            HandleKind.MethodDefinition => md.GetMethodDefinition((MethodDefinitionHandle)attribute.Constructor).GetDeclaringType(),
            _ => default,
        };
        return type.Kind switch
        {
            HandleKind.TypeReference => md.GetTypeReference((TypeReferenceHandle)type) is var r
                ? md.GetString(r.Namespace) + "." + md.GetString(r.Name) : "",
            HandleKind.TypeDefinition => md.GetTypeDefinition((TypeDefinitionHandle)type) is var d
                ? md.GetString(d.Namespace) + "." + md.GetString(d.Name) : "",
            _ => "",
        };
    }
}
