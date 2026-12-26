// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>One interface member that C# does not take the implementing method for by itself: a covariant return
/// (§2023:9.3.8.2.3 rules 5a/5c2 — conforming COBOL, where a C# interface implementation demands the EXACT return type), or two
/// methods of built assemblies whose member names differ. The emitter renders an EXPLICIT interface implementation
/// <c>PROTO_RET I_CS.M(…) =&gt; this.M(…);</c> per pair, in the type of <paramref name="Class"/>, whose IMPLEMENTS clause
/// brings <paramref name="Iface"/> in and which may inherit <paramref name="Impl"/>; <paramref name="Iface"/> is the interface
/// that declares the member. <paramref name="Factory"/> marks the FACTORY side. Model data: it names only the OO symbols,
/// so the binder's <c>OoConformance.ValidateImplements</c> makes it and the backend reads it off
/// <see cref="BoundCompilation.OoAdapters"/>.</summary>
public readonly record struct AdapterPair(
    OoClassSymbol Class, OoInterfaceSymbol Iface, OoMethodSymbol Proto, OoMethodSymbol Impl, bool Factory);
