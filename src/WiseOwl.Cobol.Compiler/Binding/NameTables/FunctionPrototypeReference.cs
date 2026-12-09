// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>What a function-prototype-name identifies (<see cref="NameClass.FunctionPrototype"/>): the word as the reference names it
/// (<see cref="FunctionWord.Name"/>), the user-defined function it resolved to (null when no definition, prototype or external
/// repository entry answers its specifier, §2023:12.3.8.4 GR11, which the activation reports as COBOL1505), and whether its specifier's
/// <c>AS literal-5</c> was refused (§2023:12.3.8.3 SR2), whose cascade the activation stays silent on (kb/Work PB4822).</summary>
internal sealed record FunctionPrototypeReference(string Word, UserFunctionSignature? Signature, bool LiteralRefused)
{
    /// <summary>The signature as a callee's (§2023:14.8.2, §2023:14.8.3), the shape every name-to-name signature screen compares.</summary>
    public CalleeSignature? CalleeSignature => Signature is { } s ? new CalleeSignature(s.Formals, s.Returning) : null;
}
