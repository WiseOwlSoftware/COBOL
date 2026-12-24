// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using System.Runtime.Loader;

namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ THE MODULES THIS PROCESS NAMES AND DOES NOT HAVE (DESIGN-external-repository §15.4): one <see cref="ModuleStandIn"/> for each,
/// loaded in the load context of the module that names it before any code that names a type of it is compiled. The registration of a
/// module asks every module it names a type of for its versions (<see cref="ProgramCatalog.RegisterModule"/>), so an absent one is met
/// there, once, and a statement pays nothing. The table is the process's and not a run unit's, because an assembly the CLR
/// has bound stays bound.</summary>
internal static class ModuleStandIns
{
    private static readonly Lock Gate = new();
    private static readonly List<ModuleStandIn> Loaded = [];
    private static readonly HashSet<Assembly> Assemblies = [];

    /// <summary>A member of the stand-in <paramref name="id"/> reached while a registration asks the modules for their versions: its module was found absent before.</summary>
    internal sealed class ReachedException(int id) : Exception
    {
        public int Id { get; } = id;
    }

    /// <summary>Whether <paramref name="assembly"/> stands in for a module that is not deployed.</summary>
    public static bool IsStandIn(Assembly assembly)
    {
        lock (Gate) return Assemblies.Contains(assembly);
    }

    /// <summary>What is wrong with the module of the stand-in <paramref name="id"/>.</summary>
    public static string NotAvailable(int id)
    {
        lock (Gate) return $"the module '{Loaded[id].Name.Name}' is not deployed";
    }

    /// <summary>Null when the stand-in <paramref name="id"/> has everything the module <paramref name="requirer"/> needs of the absent one, else why that module cannot run. The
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
        DeployedModules.Of(requirer) is not { } module || Loaded[id].Read(module, modules.Find);

    private static string Unserved(int id) => $"{NotAvailable(id)}, and this module was deployed after the process had begun without it";

    /// <summary>Why no module of the assembly <paramref name="name"/> can be loaded any more in the context a CALL loads one in, or null: the process has a stand-in for it there.</summary>
    public static string? LateReason(string name)
    {
        lock (Gate)
            return Assemblies.Any(a => AssemblyLoadContext.GetLoadContext(a) == AssemblyLoadContext.Default && string.Equals(a.GetName().Name, name, StringComparison.OrdinalIgnoreCase))   // not a COBOL word: an assembly simple name
                ? "it was deployed after the process had begun without it, and a module that names one of its classes had been registered by then" : null;
    }

    /// <summary>Load a stand-in for each module of <paramref name="missing"/>: the module that names it, and the CLR's report that no such
    /// assembly is found. Returns null, or why one cannot be stood in for: the report names something other than a module whose types the code
    /// names, or an assembly of the name is there and the CLR cannot load it, which it then answers every reference to it with.</summary>
    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "Behind RuntimeFeatures.DynamicProbe; the image loaded names only members that untrimmed modules deployed beside the application name (DESIGN-external-repository §15.5).")]
    public static string? Supply(IReadOnlyList<(Assembly Requirer, FileNotFoundException Report)> missing)
    {
        lock (Gate)
        {
            using var modules = new DeployedModules();
            foreach (var (requirer, report) in missing)
            {
                var name = Array.Find(requirer.GetReferencedAssemblies(), a => a.FullName == report.FileName);
                if (name is null) return CodeLoadFaults.FaultText(report);
                var context = AssemblyLoadContext.GetLoadContext(requirer) ?? AssemblyLoadContext.Default;
                if (context.Assemblies.Any(a => AssemblyName.ReferenceMatchesDefinition(a.GetName(), name)))   // another module of the walk names it too, or another run unit met it at the same time
                {
                    int known = Loaded.FindIndex(s => s.Name.FullName == name.FullName);
                    if (known >= 0 && !Serves(known, requirer, modules)) return Unserved(known);
                    continue;
                }
                // An application whose CLR does not look at the file (SiblingAssemblies) is answered as one whose CLR does.
                if (WhyNotLoaded(name) is { } damaged) return Damaged(name, damaged);
                var standIn = new ModuleStandIn(Loaded.Count, name);
                try
                {
                    // Every module's needs, not this one's alone: an assembly is bound once, and a module loaded later must find in it what it names.
                    foreach (var module in modules.All) standIn.Read(module, modules.Find);
                    Assemblies.Add(context.LoadFromStream(standIn.Image()));
                }
                // The CLR's own search precedes the image given to it, so a file of the name it cannot load is reported here.
                catch (Exception e) when (e is BadImageFormatException or FileLoadException)
                {
                    return Damaged(name, CodeLoadFaults.FaultText(e));
                }
                Loaded.Add(standIn);
            }
            return null;
        }
    }

    private static string Damaged(AssemblyName name, string why) => $"the module '{name.Name}', whose types it names, is deployed and cannot be loaded ({why})";

    /// <summary>What is wrong with the file of the assembly <paramref name="name"/> beside the application, or null when there is none or nothing is found wrong with it.</summary>
    private static string? WhyNotLoaded(AssemblyName name)
    {
        string file = Path.Combine(AppContext.BaseDirectory, name.Name + ".dll");
        try
        {
            if (File.Exists(file)) AssemblyName.GetAssemblyName(file);
            return null;
        }
        catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e) || e is IOException or UnauthorizedAccessException)
        {
            return $"'{file}': {CodeLoadFaults.FaultText(e)}";
        }
    }
}
