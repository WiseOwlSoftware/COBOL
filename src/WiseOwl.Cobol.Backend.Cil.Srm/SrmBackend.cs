// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>The CIL back end that writes with System.Reflection.Metadata (<see cref="BackendId.CilSrm"/>; kb/Work PB6834;
/// DESIGN-backend-abstraction section 3): the shared lowering (<see cref="CilBackend"/>) over <see cref="SrmWriter"/>.
/// A host composes it: <c>CompilerDriver.Compile(options, new SrmBackend())</c>.</summary>
public sealed class SrmBackend() : CilBackend(new SrmWriter())
{
    /// <inheritdoc/>
    public override BackendId Id => BackendId.CilSrm;
}
