// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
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
                try { Load(context, name, $"the module '{name.Name}' is not deployed", modules); }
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

    /// <summary>Load a stand-in in the context apart for each deployed module that lacks a type one of <paramref name="users"/> names: a class that is gone, or an assembly of the name
    /// that is no COBOL module. What the deployed module does have is reached through the stand-in. Returns null, or why it cannot be done.</summary>
    /// <param name="users">The modules whose types the CLR could not load, each with its report.</param>
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; the types resolved are the ones an untrimmed module deployed beside the application names (DESIGN-external-repository §15.5).")]
    public static string? Replace(IReadOnlyList<(Assembly Module, TypeLoadException Report)> users)
    {
        lock (Gate)
        {
            using var modules = new DeployedModules();
            s_apart ??= new ApartContext();
            // A type the module declares and the CLR cannot load may fail for a type that is gone from a third module. With the stand-in for that one it loads, in the
            // context apart, so the types that are gone come first.
            foreach (bool gone in (ReadOnlySpan<bool>)[true, false])
                foreach (var (user, report) in users)
                    foreach (var name in Lacking(user, gone, modules))
                        if (StandBefore(name, user, report, modules) is { } problem) return problem;
            return null;
        }
    }

    [RequiresUnreferencedCode("Loads an assembly.")]
    private static string? StandBefore(AssemblyName name, Assembly user, TypeLoadException report, DeployedModules modules)
    {
        if (s_apart!.StandInOf(name) is { } made)
        {
            int known = Loaded.FindIndex(s => s.Assembly == made);
            return Serves(known, user, modules) ? null : Unserved(known);
        }
        s_apart.Add(Load(s_apart, name, $"the module '{name.Name}' that is deployed is not the one its users were compiled with ({CodeLoadFaults.FaultText(report)})", modules, TypesOf(name)));
        return null;
    }

    /// <summary>The modules of which <paramref name="user"/> names a type that the module does not declare (<paramref name="gone"/>), or one that it declares and the CLR
    /// cannot load, for a reason of its own.</summary>
    [RequiresUnreferencedCode("Resolves the types an assembly names.")]
    private static List<AssemblyName> Lacking(Assembly user, bool gone, DeployedModules modules)
    {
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
                if (declared != gone && (gone || !s_apart!.Needs(modules.Find(name.Name!)!, modules))) lacking.Add((AssemblyReferenceHandle)scope, name);
            }
            catch (Exception e) when (e is FileNotFoundException or FileLoadException or BadImageFormatException) { }   // a module that cannot be loaded has its stand-in already
        }
        return [.. lacking.Values];
    }

    /// <summary>The public types of the deployed assembly <paramref name="name"/> that the CLR can load.</summary>
    [RequiresUnreferencedCode("Resolves the types of an assembly.")]
    private static HashSet<(string, string)> TypesOf(AssemblyName name)
    {
        var types = new HashSet<(string, string)>();
        var deployed = AssemblyLoadContext.Default.LoadFromAssemblyName(name);
        if (DeployedModules.Of(deployed) is not { } module) return types;
        foreach (var h in module.TypeDefinitions)
        {
            var type = module.GetTypeDefinition(h);
            if ((type.Attributes & TypeAttributes.VisibilityMask) != TypeAttributes.Public) continue;
            try { deployed.ManifestModule.ResolveType(MetadataTokens.GetToken(h)); types.Add((module.GetString(type.Namespace), module.GetString(type.Name))); }
            catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e)) { }
        }
        return types;
    }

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
