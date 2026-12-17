// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>⛔ THE ENCLOSING METHOD'S PARAMETER AT <paramref name="Index"/> (counted from 0, <c>this</c> not counted), declared <paramref name="Name"/>, read or written by the body of
/// one of its local functions: a captured outer variable, which the local function reads and writes itself, not a copy (ECMA-334 §12.21.6.2; a value parameter is a variable of
/// the method's activation, §9.2.5). A <see cref="ParamPlace"/> inside a local function names the function's own parameter, so the enclosing method's is a place of its own
/// kind. The C# printer writes its name, which C# binds to the enclosing parameter; the IL printer holds the parameter in the body's frame (<see cref="LocalFunctionFrames"/>),
/// copied there at the method's entry, and reads and writes it through the frame from the method and its local functions alike, as the C# compiler does. The checker holds the
/// index, the name and the type to the enclosing method's <see cref="ParameterDecl"/>, refuses it outside a local function's body and refuses a by-reference parameter, which no
/// local function may capture (rule B19).</summary>
public sealed record EnclosingParamPlace(int Index, string Name, EmitType ParameterType) : EmitPlace
{
    /// <inheritdoc/>
    public override EmitType Type => ParameterType;
}
