// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// A type initializer (C# <c>static C() { … }</c>; ECMA-335 II.10.5.3, the <c>.cctor</c>). A copy of an imported class's factory uses one to verify, before any of its
/// methods runs, that the deployed class still carries the definition the copy was made from. Its body is a static method's of no
/// parameters and no return. A type declares at most one, and an interface none. A printer runs the static field initializers first, then this body (ECMA-334 clause
/// 15.12), and a type that declares one is not <c>beforefieldinit</c>: the runtime runs it at the type's first use, never earlier (ECMA-335 II.10.5.3.2).
/// </summary>
public sealed record StaticConstructorDecl(Block Body) : EmitMember
{
    /// <summary>The type initializer's metadata name.</summary>
    public const string MetadataName = ".cctor";
}
