// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using System.Reflection.Metadata;
using System.Runtime.Loader;

namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ THE MODULES THIS PROCESS NAMES AND CANNOT LOAD (DESIGN-external-repository §15.4): one <see cref="ModuleStandIn"/> for each,
/// loaded before any code that names a type of it is compiled. The registration of a module asks every module it names a type of for its versions (<see cref="ProgramCatalog.RegisterModule"/>), so one
/// that is absent or damaged is met there, once, and a statement pays nothing. The table is the process's and not a run unit's, because an assembly the CLR
/// has bound stays bound.
/// <para>The stand-in of an ABSENT module is in the load context of the module that names it. A DAMAGED file cannot be stood in for there: the CLR's own search finds the file first, for every reference
/// and for an image given to the context, and answers with its failure. Its stand-in is in a load context of its own, and a module that names it, directly or through another module, runs there
/// (<see cref="RegisterApart"/>). ⛔ NO MODULE RUNS IN BOTH, or a class would have two factory objects (§2023:8.6.4): where a module runs depends on what its metadata names and
/// on which files are damaged, and on nothing else. What a module names does not change; a module that has been admitted in the application's context has every module it names bound
/// there, which the CLR never undoes; and a file once found damaged is taken for damaged from then on (<see cref="RunsApart"/>). <see cref="Admit"/> refuses a module that would break this.</para></summary>
internal static class ModuleStandIns
{
    private static readonly Lock Gate = new();
    private static readonly List<(ModuleStandIn StandIn, Assembly Assembly, string Problem)> Loaded = [];

    /// <summary>The load context of the modules that name a damaged one, or null while there is none.</summary>
    private static ApartContext? s_apart;

    /// <summary>The modules admitted to a run unit of this process, by assembly name, and whether each runs in the context apart.</summary>
    private static readonly Dictionary<string, bool> Admitted = new(StringComparer.OrdinalIgnoreCase);

    /// <summary>A member of the stand-in <paramref name="id"/> reached while a registration asks the modules for their versions: its module was found absent before.</summary>
    internal sealed class ReachedException(int id) : Exception
    {
        public int Id { get; } = id;
    }

    /// <summary>What is wrong with the module that <paramref name="assembly"/> stands in for, or null for an assembly that stands in for none.</summary>
    public static string? ProblemOf(Assembly assembly)
    {
        lock (Gate) return Loaded.FirstOrDefault(s => s.Assembly == assembly).Problem;
    }

    /// <summary>The number of the stand-in that <paramref name="assembly"/> is, or null for an assembly that stands in for none.</summary>
    public static int? IdOf(Assembly assembly)
    {
        lock (Gate) return Loaded.FindIndex(s => s.Assembly == assembly) is >= 0 and var id ? id : null;
    }

    /// <summary>What is wrong with the module of the stand-in <paramref name="id"/>.</summary>
    public static string NotAvailable(int id)
    {
        lock (Gate) return Loaded[id].Problem;
    }

    /// <summary>Null when the stand-in <paramref name="id"/> has everything the module <paramref name="requirer"/> needs of the absent one, else why that module cannot run. The
    /// stand-in lacks something only when <paramref name="requirer"/> was in no place the runtime looks when it was made.</summary>
    public static string? Refusal(int id, Assembly requirer)
    {
        lock (Gate) return Serves(id, requirer) ? null : Unserved(id);
    }

    private static bool Serves(int id, Assembly requirer) =>
        DeployedModules.Of(requirer) is not { } module || Loaded[id].StandIn.Read(module);

    private static string Unserved(int id) => $"{Loaded[id].Problem}, and this module was deployed after the process had begun without it";

    /// <summary>Why no module of the assembly <paramref name="name"/> can be loaded any more in the context a CALL loads one in, or null: the process has a stand-in for it there.</summary>
    public static string? LateReason(string name)
    {
        lock (Gate)
            return Loaded.Any(s => AssemblyLoadContext.GetLoadContext(s.Assembly) == AssemblyLoadContext.Default && string.Equals(s.Assembly.GetName().Name, name, StringComparison.OrdinalIgnoreCase))   // not a COBOL word: an assembly simple name
                ? "it was deployed after the process had begun without it, and a module that names one of its classes had been registered by then" : null;
    }

    /// <summary>Load a stand-in for each module of <paramref name="missing"/>: the module that names it, and the CLR's report that it finds or can load no such
    /// assembly. Returns null, or why one cannot be stood in for: the report names something other than a module whose types the code
    /// names, or the file is damaged and the module that names it is in a load context that a host made, which has its own ways to find a module.</summary>
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; the image loaded names only members that untrimmed modules deployed beside the application name (DESIGN-external-repository §15.5).")]
    public static string? Supply(IReadOnlyList<(Assembly Requirer, Exception Report)> missing)
    {
        lock (Gate)
        {
            using var modules = new DeployedModules();
            foreach (var (requirer, report) in missing)
            {
                var name = Array.Find(requirer.GetReferencedAssemblies(), a => a.FullName == FileNameOf(report));
                if (name is null) return CodeLoadFaults.FaultText(report);
                if (s_apart?.StandInOf(name) is not null) continue;
                var context = AssemblyLoadContext.GetLoadContext(requirer) ?? AssemblyLoadContext.Default;
                // A module of the context apart finds an absent module where the application's own modules do, so both name one type.
                if (context is ApartContext) context = AssemblyLoadContext.Default;
                if (context.Assemblies.Any(a => AssemblyName.ReferenceMatchesDefinition(a.GetName(), name)))   // another module of the walk names it too, or another run unit met it at the same time
                {
                    int known = Loaded.FindIndex(s => s.StandIn.Name.FullName == name.FullName);
                    if (known >= 0 && !Serves(known, requirer)) return Unserved(known);
                    continue;
                }
                // An application whose CLR does not look at the file (SiblingAssemblies) is answered as one whose CLR does.
                string? damage = WhyNotLoaded(name);
                if (damage is null)
                    try
                    {
                        // A context that a host made finds a damaged file by its own means and still takes the stand-in.
                        Load(context, name, report is FileNotFoundException ? $"the module '{name.Name}' is not deployed" : Damaged(name, CodeLoadFaults.FaultText(report)), modules);
                        continue;
                    }
                    // The CLR's own search precedes the image given to it, so a file of the name it cannot load is reported here.
                    catch (Exception e) when (e is BadImageFormatException or FileLoadException) { damage = CodeLoadFaults.FaultText(e); }
                string problem = Damaged(name, damage);
                if (context != AssemblyLoadContext.Default) return problem;
                s_apart ??= new ApartContext();
                s_apart.Add(Load(s_apart, name, problem, modules));
            }
            return null;
        }
    }

    private static string Damaged(AssemblyName name, string damage) => $"the module '{name.Name}' is deployed and cannot be loaded ({damage})";

    [RequiresUnreferencedCode("Loads an assembly.")]
    private static Assembly Load(AssemblyLoadContext context, AssemblyName name, string problem, DeployedModules modules)
    {
        var standIn = new ModuleStandIn(Loaded.Count, name);
        // Every module's needs, not those of the module that met it alone: an assembly is bound once, and a module loaded later must find in it what it names.
        foreach (var module in modules.All) standIn.Read(module);
        var assembly = context.LoadFromStream(standIn.Image());
        Loaded.Add((standIn, assembly, problem));
        return assembly;
    }

    /// <summary>Whether the module <paramref name="module"/>, loaded in the application's context, names a damaged one, directly or through another, and so has to run in the context apart.</summary>
    public static bool RunsApart(Assembly module)
    {
        if (Volatile.Read(ref s_apart) is null) return false;   // the ordinary case: no file is damaged
        lock (Gate)
        {
            if (s_apart is not { } apart || AssemblyLoadContext.GetLoadContext(module) != AssemblyLoadContext.Default || DeployedModules.Of(module) is not { } metadata) return false;
            using var modules = new DeployedModules();
            return apart.Needs(metadata, modules);
        }
    }

    /// <summary>Note that the modules <paramref name="admitted"/> run where they are loaded. Returns null, or why one of them cannot: it runs in the other context already.</summary>
    public static string? Admit(IReadOnlyList<Assembly> admitted)
    {
        lock (Gate)
        {
            foreach (var module in admitted)
            {
                string name = module.GetName().Name!;
                bool apart = AssemblyLoadContext.GetLoadContext(module) is ApartContext;
                if (Admitted.TryGetValue(name, out bool before) && before != apart)
                    return $"the module '{name}' runs in this process already, and what it names has since become impossible to load";
            }
            foreach (var module in admitted) Admitted[module.GetName().Name!] = AssemblyLoadContext.GetLoadContext(module) is ApartContext;
            return null;
        }
    }

    /// <summary>Register the module <paramref name="module"/>, whose registration member is that of <paramref name="registrar"/>, as it is loaded in the context where the damaged module has its
    /// stand-in. Returns null, or why it cannot be done.</summary>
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

    /// <summary>The load context of the modules that name a damaged one, directly or through another module, and of the damaged one's stand-in. Every other assembly, the runtime first of all, is the
    /// application's own, so a type the two contexts share is one type.</summary>
    private sealed class ApartContext() : AssemblyLoadContext("COBOL modules that name a damaged module")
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
                if (StandInOf(assemblyName) is { } standIn) return standIn;
                using var modules = new DeployedModules();
                return modules.Find(assemblyName.Name!) is { } module && Needs(module, modules) && FileOf(assemblyName) is { } file ? LoadFromAssemblyPath(file) : null;
            }
        }

        /// <summary>Whether <paramref name="module"/> names a module stood in for here, directly or through another.</summary>
        public bool Needs(MetadataReader module, DeployedModules modules) => NamesStandIn(module, modules, []);

        private bool NamesStandIn(MetadataReader module, DeployedModules modules, HashSet<string> asked) =>
            module.AssemblyReferences.Select(h => module.GetString(module.GetAssemblyReference(h).Name)).Any(name =>
                _standIns.ContainsKey(name) || asked.Add(name) && modules.Find(name) is { } named && NamesStandIn(named, modules, asked));
    }
}
