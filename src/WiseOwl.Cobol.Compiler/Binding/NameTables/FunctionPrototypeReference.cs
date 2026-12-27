// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>What a function-prototype-name identifies (<see cref="Symbols.NameClass.FunctionPrototype"/>): the word as the reference names it
/// (<see cref="FunctionWord.Name"/>), the user-defined function it resolved to (null when no definition, prototype or external
/// repository entry answers its specifier, §2023:12.3.8.4 GR11, which the activation reports as COBOL1505), and the REPOSITORY entry of
/// the specifier that declares it (null for the containing definition's own name): a specifier refused where it is written (its
/// <c>AS literal-5</c>, §2023:12.3.8.3 SR2, or COBOL5962) is on the refusal ledger, and the activation is its silent cascade.</summary>
internal sealed record FunctionPrototypeReference(string Word, UserFunctionSignature? Signature, Antlr4.Runtime.ParserRuleContext? Specifier)
{
    /// <summary>The signature as a callee's (§2023:14.8.2, §2023:14.8.3), the shape every name-to-name signature screen compares.</summary>
    public CalleeSignature? CalleeSignature => Signature is { } s ? new CalleeSignature(s.Formals, s.Returning) : null;
}

/// <summary>A function-prototype-name and the externalized name of the function it names (ISO §2023:12.3.8.4 GR2 and GR11, literal-5 when
/// the specifier has an AS phrase).</summary>
internal sealed record FunctionPrototypeExternalName(string Word, string Externalized);
