// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// ⛔ THE C# PRINTER'S TABLE OF CALL PRESENTATION, KEYED BY MEMBER IDENTITY (kb/Work PB6838, PB6863; DESIGN-emit-tree.md section 2.3). The tree states a call by its exact
/// <see cref="MethodTarget"/> and positional arguments; whether the C# prints its method type arguments, names an argument or leaves a defaulted one out is the printer's, and it
/// comes from here, never from a flag on the node. Today every call prints its type arguments when the target is a <see cref="MethodInstance"/> and every argument positionally; a
/// family whose text infers the arguments (<c>Array.ConvertAll</c>, <c>Enumerable.Select</c>) or names one adds its member here with the package that builds the call.
/// </summary>
internal static class CallStyle
{
    /// <summary>Whether the call's method type arguments are written (<c>Method&lt;T&gt;(…)</c>) rather than left to inference.</summary>
    public static bool PrintsTypeArguments(MethodTarget target) => target is MethodInstance;
}
