// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Backend.Cil.Cecil;

/// <summary>The CIL back end that writes with Mono.Cecil (<see cref="BackendId.CilCecil"/>; kb/Work PB6834;
/// DESIGN-backend-abstraction section 3): the shared lowering (<see cref="CilBackend"/>) over <see cref="CecilWriter"/>.
/// A host composes it: <c>CompilerDriver.Compile(options, new CecilBackend())</c>.</summary>
public sealed class CecilBackend() : CilBackend(new CecilWriter())
{
    /// <inheritdoc/>
    public override BackendId Id => BackendId.CilCecil;
}
