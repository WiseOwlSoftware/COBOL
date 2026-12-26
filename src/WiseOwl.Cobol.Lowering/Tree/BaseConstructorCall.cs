// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// A constructor's call of its base class's constructor (C# <c>public C() : base(…)</c>; ECMA-335 II.10.5.1): <see cref="Ctor"/> is a constructor of the
/// declaring class's <see cref="TypeDecl.BaseType"/>, and <see cref="Args"/> its arguments, positional against it, which may read the constructor's parameters and no <c>this</c>
/// (C# CS0027: the object does not exist before its base is constructed). A printer runs the instance field initializers, then this call, then the body (ECMA-334 clause 15.11.3).
/// Rule D23 of <see cref="EmitDeclarationChecker"/> holds it.
/// </summary>
public sealed record BaseConstructorCall(CtorRef Ctor, ImmutableArray<EmitExpr> Args) : EmitDecl;
