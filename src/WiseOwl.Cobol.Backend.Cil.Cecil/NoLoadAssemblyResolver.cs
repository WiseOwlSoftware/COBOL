// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Mono.Cecil;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Cecil;

/// <summary>
/// The assembly resolver the Cecil writer gives every module it makes or reads (kb/Work PB6834). It loads NOTHING: the
/// seam states every fact a writer needs (a reference's value-type-ness, an enumeration's underlying type, every
/// signature), so a request from Cecil to resolve an assembly means some Cecil path is about to read a file the
/// compilation never named. Without this resolver Cecil falls back to its <c>DefaultAssemblyResolver</c>, which probes
/// the disk (D1 re-run section 2.4: an enum-typed attribute argument does, on write). It throws instead.
/// </summary>
internal sealed class NoLoadAssemblyResolver : IAssemblyResolver
{
    /// <summary>The one instance: it holds no state.</summary>
    public static NoLoadAssemblyResolver Instance { get; } = new();

    private NoLoadAssemblyResolver() { }

    /// <inheritdoc/>
    public AssemblyDefinition Resolve(AssemblyNameReference name) =>
        throw new IlModelException($"Mono.Cecil asked to load the assembly {name.FullName}; the Cecil writer loads no assembly");

    /// <inheritdoc/>
    public AssemblyDefinition Resolve(AssemblyNameReference name, ReaderParameters parameters) => Resolve(name);

    /// <inheritdoc/>
    public void Dispose() { }
}
