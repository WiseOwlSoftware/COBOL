// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The metadata of the COBOL modules a process has or can still come to have, for the making of a <see cref="ModuleStandIn"/>: the assemblies loaded, and the
/// files of the directory a CALL locates a module in (<see cref="SiblingModuleProbe"/>), each by its assembly name. A module is an assembly that references this
/// runtime. Reading one loads nothing.</summary>
internal sealed class DeployedModules : IDisposable
{
    private readonly Dictionary<string, MetadataReader> _byName = new(StringComparer.OrdinalIgnoreCase);
    private readonly List<PEReader> _files = [];

    public DeployedModules()
    {
        foreach (var assembly in AppDomain.CurrentDomain.GetAssemblies())
            if (Of(assembly) is { } loaded) Add(loaded);
        foreach (string file in Directory.EnumerateFiles(AppContext.BaseDirectory, "*.dll"))
        {
            // A file that is no readable assembly holds no module that can run.
            try
            {
                var image = new PEReader(new FileStream(file, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete));
                _files.Add(image);
                if (image.HasMetadata) Add(image.GetMetadataReader());
            }
            catch (Exception e) when (e is BadImageFormatException or IOException or UnauthorizedAccessException) { }
        }
    }

    public IEnumerable<MetadataReader> All => _byName.Values;

    /// <summary>The module of the assembly <paramref name="name"/>, or null.</summary>
    public MetadataReader? Find(string name) => _byName.GetValueOrDefault(name);

    /// <summary>The metadata of a loaded assembly, or null for one that has none to read. It is the assembly's own memory, which stays while the assembly is loaded.</summary>
    public static unsafe MetadataReader? Of(Assembly assembly) =>
        !assembly.IsDynamic && assembly.TryGetRawMetadata(out byte* blob, out int length) ? new MetadataReader(blob, length) : null;

    public void Dispose()
    {
        foreach (var file in _files) file.Dispose();
    }

    private static readonly string Runtime = typeof(DeployedModules).Assembly.GetName().Name!;

    private void Add(MetadataReader module)
    {
        if (module.IsAssembly && module.AssemblyReferences.Any(h => module.StringComparer.Equals(module.GetAssemblyReference(h).Name, Runtime)))
            _byName.TryAdd(module.GetString(module.GetAssemblyDefinition().Name), module);
    }
}
