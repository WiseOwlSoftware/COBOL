// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

/// <summary>An entry of the external repository: the assembly at <paramref name="Path"/> (module version id
/// <paramref name="Mvid"/>) that publishes the unit <paramref name="Kind"/> <paramref name="ExternalizedName"/>
/// (DESIGN-external-repository §8.0), whose assembly simple name is <paramref name="AssemblyName"/>. Its program or function is compiled elsewhere, so a CALL through it describes its
/// operands for the run-time check (§2023:4.2). <paramref name="SignEncoding"/> is the over-punch convention its module states, or null when it holds
/// no item with an over-punched sign (<c>ModuleRepresentation</c>).</summary>
internal sealed record RepositoryEntryOrigin(string Path, Guid Mvid, RepositoryUnitKind Kind, string ExternalizedName, string AssemblyName,
    SignEncoding? SignEncoding) : RepositoryOrigin
{
    public override bool IsDefinitionCompiledHere => false;

    public override string Describe(string kind) =>
        $"the {(Kind is RepositoryUnitKind.ParameterizedClass or RepositoryUnitKind.ParameterizedInterface ? "parameterized " : "")}{kind}{(Kind is RepositoryUnitKind.ProgramPrototype or RepositoryUnitKind.FunctionPrototype ? " prototype" : "")} "
        + $"\"{ExternalizedName}\" of the repository entry '{Path}'";
}
