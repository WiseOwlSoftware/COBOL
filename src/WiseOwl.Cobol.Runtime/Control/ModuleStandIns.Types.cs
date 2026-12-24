// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Runtime.Loader;

namespace WiseOwl.Cobol.Runtime;

/// <summary>What the types of the deployed modules are, read from their metadata: which a module lacks, and which can serve the modules that name them.</summary>
internal static partial class ModuleStandIns
{
    /// <summary>What begins the names of the types a class has beside its own: its factory half, and its class and factory interfaces.</summary>
    internal static readonly ImmutableArray<string> ClassTypePrefixes = ["__FACTORY_", "__CLASSIF_", "__FACTORYIF_"];

    /// <summary>The class or interface that the generated type <paramref name="typeName"/> belongs to.</summary>
    private static string ClassOf(string typeName) =>
        ClassTypePrefixes.FirstOrDefault(p => typeName.StartsWith(p, StringComparison.Ordinal)) is { } prefix ? typeName[prefix.Length..] : typeName;

    /// <summary>The modules of which <paramref name="user"/> names a type that the module does not declare (<paramref name="gone"/>), or one that it declares and that
    /// cannot serve, for a reason of its own: the CLR does not load it, or it does not conform to what the module converts it to.</summary>
    [RequiresUnreferencedCode("Resolves the types an assembly names.")]
    private static List<AssemblyName> Lacking(Assembly user, TypeLoadException report, bool gone, DeployedModules modules)
    {
        if (report is NotConformingException other)
            return gone ? [] : [Array.Find(user.GetReferencedAssemblies(), a => a.Name == other.Type.Assembly.GetName().Name)!];
        var lacking = new Dictionary<AssemblyReferenceHandle, AssemblyName>();
        if (DeployedModules.Of(user) is not { } module) return [];
        foreach (var h in module.TypeReferences)
        {
            var type = module.GetTypeReference(h);
            if (type.ResolutionScope is not { Kind: HandleKind.AssemblyReference } scope || lacking.ContainsKey((AssemblyReferenceHandle)scope)) continue;
            try { user.ManifestModule.ResolveType(MetadataTokens.GetToken(h)); }
            catch (TypeLoadException)
            {
                var name = module.GetAssemblyReference((AssemblyReferenceHandle)scope).GetAssemblyName();
                string clrNamespace = module.GetString(type.Namespace), typeName = module.GetString(type.Name);
                bool declared = modules.Find(name.Name!) is { } home && home.TypeDefinitions.Any(d => home.GetTypeDefinition(d) is var t
                    && home.StringComparer.Equals(t.Name, typeName) && home.StringComparer.Equals(t.Namespace, clrNamespace));
                if (declared != gone && (gone || modules.Find(name.Name!) is { } there && (!s_apart!.Needs(there, modules) || FinalSuperclassOf(there, modules) is not null))) lacking.Add((AssemblyReferenceHandle)scope, name);
            }
            catch (Exception e) when (e is FileNotFoundException or FileLoadException or BadImageFormatException) { }   // a module that cannot be loaded has its stand-in already
        }
        return [.. lacking.Values];
    }

    /// <summary>The public types of the deployed assembly <paramref name="name"/> that can serve its users: the types of each class of which it has every one that its users name, and the CLR loads them, that
    /// is none of <paramref name="others"/>, and that is not FINAL where a class of <paramref name="root"/> inherits from it (§2023:11.3.4 GR3), which is then <paramref name="why"/>.</summary>
    [RequiresUnreferencedCode("Resolves the types of an assembly.")]
    private static HashSet<(string, string)> TypesOf(AssemblyName name, HashSet<(string Assembly, string Namespace, string Name)> others, Assembly root, DeployedModules modules, ref string why)
    {
        var types = new HashSet<(string Namespace, string Name)>();
        var unfit = new HashSet<(string, string)>();
        var deployed = AssemblyLoadContext.Default.LoadFromAssemblyName(name);
        if (DeployedModules.Of(deployed) is not { } module) return types;
        foreach (var h in module.TypeDefinitions)
        {
            var type = module.GetTypeDefinition(h);
            if ((type.Attributes & TypeAttributes.VisibilityMask) != TypeAttributes.Public) continue;
            var (clrNamespace, typeName) = (module.GetString(type.Namespace), module.GetString(type.Name));
            types.Add((clrNamespace, typeName));
            bool fit = false;
            try
            {
                var loaded = deployed.ManifestModule.ResolveType(MetadataTokens.GetToken(h));
                bool inherited = loaded.IsSealed && DeployedModules.Of(root) is { } heir && SuperclassesOf(heir).Any(s => s == (name.Name, clrNamespace, typeName));
                if (inherited) why = $"its class '{ClassOf(typeName)}' is FINAL, and a class of the module '{root.GetName().Name}' inherits from it";
                fit = !inherited && !others.Contains((name.Name!, clrNamespace, typeName));
            }
            catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e)) { }
            if (!fit) unfit.Add((clrNamespace, ClassOf(typeName)));
        }
        string? running = root.GetName().Name;
        foreach (var user in modules.All)
            if (FinalSuperclassOf(user, modules) is null || user.GetString(user.GetAssemblyDefinition().Name) == running)
                foreach (var h in user.TypeReferences)
                    if (NameOf(user, h) is { } named && named.Assembly == name.Name && !types.Contains((named.Namespace, named.Name))) unfit.Add((named.Namespace, ClassOf(named.Name)));
        types.RemoveWhere(t => unfit.Contains((t.Namespace, ClassOf(t.Name))));
        return types;
    }

    /// <summary>The class of another module that a class of <paramref name="module"/> inherits from and that is FINAL as deployed, or null. A class of a stand-in is not.</summary>
    private static string? FinalSuperclassOf(MetadataReader module, DeployedModules modules)
    {
        foreach (var (assembly, clrNamespace, name) in SuperclassesOf(module))
            if (modules.Find(assembly) is { } home && (s_apart?.StandInOf(new AssemblyName(assembly)) is not { } standIn || Loaded.Find(s => s.Assembly == standIn).StandIn.Forwards(clrNamespace, name))
                && home.TypeDefinitions.Any(d => home.GetTypeDefinition(d) is var t && (t.Attributes & TypeAttributes.Sealed) != 0
                    && home.StringComparer.Equals(t.Name, name) && home.StringComparer.Equals(t.Namespace, clrNamespace)))
                return ClassOf(name);
        return null;
    }

    /// <summary>The classes and interfaces of other modules that a type of <paramref name="module"/> inherits from or implements and the CLR does not load it.</summary>
    [RequiresUnreferencedCode("Resolves the types of an assembly.")]
    private static List<(string Assembly, string Namespace, string Name)> SuperclassesOfUnloaded(Assembly module)
    {
        var supers = new List<(string, string, string)>();
        if (DeployedModules.Of(module) is not { } metadata) return supers;
        foreach (var h in metadata.TypeDefinitions.Skip(1))   // the first is <Module>
            try { module.ManifestModule.ResolveType(MetadataTokens.GetToken(h)); }
            catch (TypeLoadException)
            {
                var type = metadata.GetTypeDefinition(h);
                foreach (var super in type.GetInterfaceImplementations().Select(i => metadata.GetInterfaceImplementation(i).Interface).Append(type.BaseType))
                    if (super is { IsNil: false, Kind: HandleKind.TypeReference } && NameOf(metadata, (TypeReferenceHandle)super) is { } named && named.Assembly != Runtime && !supers.Contains(named)) supers.Add(named);
            }
        return supers;
    }

    private static readonly string Runtime = typeof(ModuleStandIns).Assembly.GetName().Name!;

    /// <summary>The types of other modules that the types of <paramref name="module"/> derive from.</summary>
    private static IEnumerable<(string Assembly, string Namespace, string Name)> SuperclassesOf(MetadataReader module) =>
        module.TypeDefinitions.Select(h => module.GetTypeDefinition(h).BaseType).Where(s => s is { IsNil: false, Kind: HandleKind.TypeReference })
            .Select(s => NameOf(module, (TypeReferenceHandle)s)).OfType<(string, string, string)>().Distinct();

    /// <summary>The type of another module that <paramref name="h"/> names in <paramref name="module"/>, or null for a nested one.</summary>
    private static (string Assembly, string Namespace, string Name)? NameOf(MetadataReader module, TypeReferenceHandle h) =>
        module.GetTypeReference(h) is { ResolutionScope: { Kind: HandleKind.AssemblyReference } scope } type
            ? (module.GetString(module.GetAssemblyReference((AssemblyReferenceHandle)scope).Name), module.GetString(type.Namespace), module.GetString(type.Name)) : null;
}
