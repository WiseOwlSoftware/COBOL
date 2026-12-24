// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Runtime.Loader;

namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ THE MODULES THIS PROCESS NAMES AND CANNOT USE (DESIGN-external-repository §15.4): one <see cref="ModuleStandIn"/> for each that is not deployed, or is
/// deployed and cannot be loaded, before any code that names a type of it is compiled. The registration of a
/// module asks every module it names a type of for its versions (<see cref="ProgramCatalog.RegisterModule"/>), so such a module is met
/// there, once, and a statement pays nothing. The table is the process's and not a run unit's, because an assembly the CLR
/// has bound stays bound.</summary>
internal static class ModuleStandIns
{
    private static readonly Lock Gate = new();
    private static readonly List<(ModuleStandIn StandIn, Assembly Assembly, string Problem)> Loaded = [];

    /// <summary>The load context of the modules that name one that cannot be loaded, or null while there is none.</summary>
    private static ApartContext? s_apart;

    /// <summary>A member of the stand-in <paramref name="id"/> reached while a registration asks the modules for their versions: its module was found unusable before.</summary>
    internal sealed class ReachedException(int id) : Exception
    {
        public int Id { get; } = id;
    }

    /// <summary>The deployed class or interface <paramref name="type"/> does not conform to <paramref name="to"/>, to which a module compiled with another version of it converts it
    /// (<see cref="ProgramRegistry.Conforms"/>).</summary>
    internal sealed class NotConformingException(Type type, Type to)
        : TypeLoadException($"'{ClassOf(type.Name)}' of the module deployed does not inherit from or implement '{ClassOf(to.Name)}'")
    {
        public Type Type { get; } = type;
    }

    /// <summary>What begins the names of the types a class has beside its own: its factory half, and its class and factory interfaces.</summary>
    internal static readonly ImmutableArray<string> ClassTypePrefixes = ["__FACTORY_", "__CLASSIF_", "__FACTORYIF_"];

    /// <summary>The class or interface that the generated type <paramref name="typeName"/> belongs to.</summary>
    private static string ClassOf(string typeName) =>
        ClassTypePrefixes.FirstOrDefault(p => typeName.StartsWith(p, StringComparison.Ordinal)) is { } prefix ? typeName[prefix.Length..] : typeName;

    /// <summary>What is wrong with the module <paramref name="assembly"/> stands in for, or null for an assembly that stands in for none.</summary>
    public static string? ProblemOf(Assembly assembly)
    {
        lock (Gate) return Loaded.FirstOrDefault(s => s.Assembly == assembly).Problem;
    }

    /// <summary>What is wrong with the module of the stand-in <paramref name="id"/>.</summary>
    public static string NotAvailable(int id)
    {
        lock (Gate) return Loaded[id].Problem;
    }

    /// <summary>Null when the stand-in <paramref name="id"/> has everything the module <paramref name="requirer"/> needs of the module it stands in for, else why that module cannot run. The
    /// stand-in lacks something only when <paramref name="requirer"/> was in no place the runtime looks when it was made.</summary>
    public static string? Refusal(int id, Assembly requirer)
    {
        lock (Gate)
        {
            using var modules = new DeployedModules();
            return Serves(id, requirer, modules) ? null : Unserved(id);
        }
    }

    private static bool Serves(int id, Assembly requirer, DeployedModules modules) =>
        DeployedModules.Of(requirer) is not { } module || Loaded[id].StandIn.Read(module, modules.Find);

    private static string Unserved(int id) => $"{Loaded[id].Problem}, and this module was deployed after the process had begun without it";

    /// <summary>Why no module of the assembly <paramref name="name"/> can be loaded any more in the context a CALL loads one in, or null: the process has a stand-in for it there.</summary>
    public static string? LateReason(string name)
    {
        lock (Gate)
            return Loaded.Any(s => AssemblyLoadContext.GetLoadContext(s.Assembly) == AssemblyLoadContext.Default && string.Equals(s.Assembly.GetName().Name, name, StringComparison.OrdinalIgnoreCase))   // not a COBOL word: an assembly simple name
                ? "it was deployed after the process had begun without it, and a module that names one of its classes had been registered by then" : null;
    }

    /// <summary>Load a stand-in for each module of <paramref name="missing"/>: the module that names it, and the CLR's report that it finds or can load no such
    /// assembly. Returns null, or why one cannot be stood in for: the report names something other than a module whose types the code names.</summary>
    /// <param name="missing">What the walk of a registration met.</param>
    /// <param name="apart">Whether an assembly of one of the names is there and cannot be loaded. The CLR's own search precedes an assembly given to the context the
    /// application runs in, and answers each reference with its failure, so that module's stand-in is in a load context apart, and only a module of
    /// that context finds it: the module being registered has to run there (<see cref="RegisterApart"/>).</param>
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; the image loaded names only members that untrimmed modules deployed beside the application name (DESIGN-external-repository §15.5).")]
    public static string? Supply(IReadOnlyList<(Assembly Requirer, Exception Report)> missing, out bool apart)
    {
        apart = false;
        lock (Gate)
        {
            using var modules = new DeployedModules();
            foreach (var (requirer, report) in missing)
            {
                var name = Array.Find(requirer.GetReferencedAssemblies(), a => a.FullName == FileNameOf(report));
                var context = AssemblyLoadContext.GetLoadContext(requirer) ?? AssemblyLoadContext.Default;
                if (name is null || context is ApartContext && FileOf(name) is not null) return CodeLoadFaults.FaultText(report);
                // A module of the context apart finds an absent module where the application's own modules do, so both name one type.
                if (context is ApartContext) context = AssemblyLoadContext.Default;
                if (context.Assemblies.Any(a => AssemblyName.ReferenceMatchesDefinition(a.GetName(), name)))   // another module of the walk names it too, or another run unit met it at the same time
                {
                    int known = Loaded.FindIndex(s => s.StandIn.Name.FullName == name.FullName);
                    if (known >= 0 && !Serves(known, requirer, modules)) return Unserved(known);
                    continue;
                }
                try { Load(context, name, AbsentReason(name), modules); }
                catch (Exception e) when (e is BadImageFormatException or FileLoadException)
                {
                    apart = true;
                    s_apart ??= new ApartContext();
                    if (s_apart.StandInOf(name) is null)
                        s_apart.Add(Load(s_apart, name, $"the module '{name.Name}' is deployed and cannot be loaded ({WhyNotLoaded(name) ?? CodeLoadFaults.FaultText(e)})", modules));
                }
            }
            return null;
        }
    }

    /// <summary>Whether <paramref name="module"/> is a module of the context apart.</summary>
    public static bool IsApart(Assembly module) => AssemblyLoadContext.GetLoadContext(module) is ApartContext;

    /// <summary>Load a stand-in in the context apart for each deployed module that lacks a type one of <paramref name="users"/> names: a class that is gone, an assembly of the name
    /// that is no COBOL module, or a class that is there and is not what its users were compiled with. What the deployed module does have is reached through the stand-in. Returns null, or why it cannot be done.</summary>
    /// <param name="users">The modules whose types the CLR could not load, each with its report.</param>
    /// <param name="root">The module being registered, which has to run whatever it inherits from.</param>
    /// <param name="made">Whether a stand-in is there for one of them.</param>
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; the types resolved are the ones an untrimmed module deployed beside the application names (DESIGN-external-repository §15.5).")]
    public static string? Replace(IReadOnlyList<(Assembly Module, TypeLoadException Report)> users, Assembly root, out bool made)
    {
        made = false;
        lock (Gate)
        {
            using var modules = new DeployedModules();
            s_apart ??= new ApartContext();
            var others = users.Select(u => (u.Report as NotConformingException)?.Type).OfType<Type>().Select(t => (t.Assembly.GetName().Name!, t.Namespace ?? "", t.Name)).ToHashSet();
            // A type the module declares and the CLR cannot load may fail for a type that is gone from a third module. With the stand-in for that one it loads, in the
            // context apart, so the types that are gone come first.
            foreach (bool gone in (ReadOnlySpan<bool>)[true, false])
                foreach (var (user, report) in users)
                    // A module with a class of a FINAL superclass cannot be used itself, so what else it lacks matters to none of its users.
                    if (!(gone && user != root && DeployedModules.Of(user) is { } module && FinalSuperclassOf(module, modules) is not null))
                        foreach (var name in Lacking(user, report, gone, modules))
                        {
                            made = true;
                            if (StandBefore(name, user, report, others, root, modules) is { } problem) return problem;
                        }
            if (made) return null;
            // Everything the module names is there, and one of its own classes does not load: a superclass or interface of it is no longer what the class was compiled with, a method
            // it overrides being FINAL, say, or an interface having a method more.
            foreach (var (user, report) in users.Where(u => u.Module == root))
                foreach (var super in SuperclassesOfUnloaded(root))
                    if (Array.Find(root.GetReferencedAssemblies(), a => a.Name == super.Assembly) is { } name)
                    {
                        made = true;
                        others.Add(super);
                        if (StandBefore(name, user, report, others, root, modules) is { } problem) return problem;
                    }
            return null;
        }
    }

    [RequiresUnreferencedCode("Loads an assembly.")]
    private static string? StandBefore(AssemblyName name, Assembly user, TypeLoadException report, HashSet<(string Assembly, string Namespace, string Name)> others, Assembly root, DeployedModules modules)
    {
        if (s_apart!.StandInOf(name) is { } made)
        {
            int known = Loaded.FindIndex(s => s.Assembly == made);
            return Serves(known, user, modules) && !others.Any(t => t.Assembly == name.Name && Loaded[known].StandIn.Forwards(t.Namespace, t.Name)) ? null : Unserved(known);
        }
        string why = modules.Find(name.Name!) is { } home && FinalSuperclassOf(home, modules) is { } final ? $"a class of it inherits from '{final}', which is FINAL"
            : report is NotConformingException ? report.Message : CodeLoadFaults.FaultText(report);
        var types = TypesOf(name, others, root, modules, ref why);
        s_apart.Add(Load(s_apart, name, $"the module '{name.Name}' that is deployed is not the one its users were compiled with ({why})", modules, types));
        return null;
    }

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

    [RequiresUnreferencedCode("Loads an assembly.")]
    private static Assembly Load(AssemblyLoadContext context, AssemblyName name, string problem, DeployedModules modules, IReadOnlySet<(string, string)>? deployed = null)
    {
        var standIn = new ModuleStandIn(Loaded.Count, name, deployed ?? new HashSet<(string, string)>());
        // Every module's needs, not those of the module that met it alone: an assembly is bound once, and a module loaded later must find in it what it names.
        foreach (var module in modules.All) standIn.Read(module, modules.Find);
        var assembly = context.LoadFromStream(standIn.Image());
        Loaded.Add((standIn, assembly, problem));
        return assembly;
    }

    /// <summary>Register the module <paramref name="module"/>, whose registration member is that of <paramref name="registrar"/>, as it is loaded in the context where the module that cannot be loaded has its
    /// stand-in (<see cref="Supply"/>). Its programs and classes run there, on the one runtime; a module that names nothing of the unusable one is shared with
    /// the application. Returns null, or why it cannot be done.</summary>
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; the module is an untrimmed assembly deployed beside the application (DESIGN-external-repository §15.5).")]
    [UnconditionalSuppressMessage("Trimming", "IL2075", Justification = "The type is the registrar that is running, found again by its name in the same file.")]
    [UnconditionalSuppressMessage("SingleFile", "IL3000", Justification = "A module of a single-file application has no file, and the answer says so.")]
    public static string? RegisterApart(Assembly module, string registrar)
    {
        ApartContext context;
        lock (Gate) context = s_apart!;
        if (module.Location is not { Length: > 0 } file) return $"{context.Problem}, and '{module.GetName().Name}' has no file of its own to run it without that module";
        context.LoadFromAssemblyPath(file).GetType(registrar, throwOnError: true)!.GetMethod("EnsureRegistered", Type.EmptyTypes)!.CreateDelegate<Action>()();
        return null;
    }

    private static string? FileNameOf(Exception report) => report switch
    {
        FileNotFoundException e => e.FileName,
        FileLoadException e => e.FileName,
        BadImageFormatException e => e.FileName,
        _ => null,
    };

    /// <summary>The file of the assembly <paramref name="name"/> beside the application, or null when there is none.</summary>
    private static string? FileOf(AssemblyName name) =>
        Path.Combine(AppContext.BaseDirectory, name.Name + ".dll") is var file && File.Exists(file) ? file : null;

    /// <summary>What is wrong with the module <paramref name="name"/>, which neither the CLR nor <see cref="SiblingAssemblies"/> finds: it is not deployed, or, where the CLR does not look at the
    /// application's directory, the file of its name there is no COBOL module of that name.</summary>
    private static string AbsentReason(AssemblyName name) =>
        WhyNotLoaded(name) is { } damaged ? $"the module '{name.Name}' is deployed and cannot be loaded ({damaged})"
        : FileOf(name) is { } file ? $"the module '{name.Name}' is not deployed: '{file}' is no COBOL module of that name"
        : $"the module '{name.Name}' is not deployed";

    /// <summary>What is wrong with the file of the assembly <paramref name="name"/> beside the application, or null when there is none or nothing is found wrong with it.</summary>
    private static string? WhyNotLoaded(AssemblyName name)
    {
        if (FileOf(name) is not { } file) return null;
        try
        {
            AssemblyName.GetAssemblyName(file);
            return null;
        }
        catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e) || e is IOException or UnauthorizedAccessException)
        {
            return $"'{file}': {CodeLoadFaults.FaultText(e)}";
        }
    }

    /// <summary>⛔ THE CONTEXT APART: the stand-ins for the modules that are deployed and cannot be loaded, and the modules that name one of them, directly or through
    /// another module. Every other assembly, the runtime first of all, is the application's own, so a type the two share is one type.</summary>
    private sealed class ApartContext() : AssemblyLoadContext("COBOL modules that name a module that cannot be loaded")
    {
        private readonly Dictionary<string, Assembly> _standIns = new(StringComparer.OrdinalIgnoreCase);

        /// <summary>What is wrong with the modules stood in for here.</summary>
        public string Problem => string.Join("; ", _standIns.Values.Select(ProblemOf));

        public Assembly? StandInOf(AssemblyName name) => _standIns.GetValueOrDefault(name.Name!);

        public void Add(Assembly standIn) => _standIns.Add(standIn.GetName().Name!, standIn);

        [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; the module is an untrimmed assembly deployed beside the application (DESIGN-external-repository §15.5).")]
        protected override Assembly? Load(AssemblyName assemblyName)
        {
            lock (Gate)
            {
                if (assemblyName.Version == ModuleStandIn.DeployedVersion) return Default.LoadFromAssemblyName(new AssemblyName(assemblyName.Name!));   // a type a stand-in forwards
                if (StandInOf(assemblyName) is { } standIn) return standIn;
                using var modules = new DeployedModules();
                return modules.Find(assemblyName.Name!) is { } module && Needs(module, modules) && FileOf(assemblyName) is { } file ? LoadFromAssemblyPath(file) : null;
            }
        }

        /// <summary>Whether <paramref name="module"/> names a module stood in for here, directly or through another, so that it has to run here.</summary>
        public bool Needs(MetadataReader module, DeployedModules modules) => NamesStandIn(module, modules, []);

        private bool NamesStandIn(MetadataReader module, DeployedModules modules, HashSet<string> asked) =>
            module.AssemblyReferences.Select(h => module.GetString(module.GetAssemblyReference(h).Name)).Any(name =>
                _standIns.ContainsKey(name) || asked.Add(name) && modules.Find(name) is { } named && NamesStandIn(named, modules, asked));
    }
}
