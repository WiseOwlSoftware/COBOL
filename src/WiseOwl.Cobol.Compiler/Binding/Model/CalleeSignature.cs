// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.


namespace WiseOwl.Cobol.Compiler.Binding.Model;


/// <summary>ONE Format-2 callee's activation signature: its positional USING formals and its PROCEDURE DIVISION
/// RETURNING item. §2023:14.9.4.3 SR25 makes BOTH §2023:14.8.2, Parameters and §2023:14.8.3, Returning items apply to a Format-2
/// CALL, so wherever the callee is statically known the whole conformance regime is a BIND-time check — and the
/// signature carries both halves, exactly as <see cref="UserFunctionSignature"/> does.
/// <para>TWO producers reach the same shape, which is why this type is not named for either of them:
/// <c>AS NESTED</c> resolves its callee through the containment tree (§2023:14.9.4.3 SR15), and
/// <c>program-prototype-name-1</c> resolves it through the REPOSITORY program-specifier and §2023:12.3.8.4 GR10's
/// search of the compilation group. Every §2023:14.8.2/§2023:14.8.3 check in <c>CallBinder.BindCall</c> reads THIS record,
/// so the prototype arm inherited the whole set the day it was wired in.</para>
/// <paramref name="Returning"/> is null when the callee's header declares no returning item, which §2023:14.8.3.1
/// makes a conformance fact in its own right ("if and only if").</summary>
public sealed record CalleeSignature(IReadOnlyList<LinkageFormal> Formals, DataItem? Returning)
{
    /// <summary>The items the signature describes: each formal parameter's, then the RETURNING item's when there is one
    /// (the same roster <see cref="UserFunctionSignature.SignatureItems"/> gives a function).</summary>
    public IEnumerable<DataItem> SignatureItems =>
        Returning is { } returning ? Formals.Select(formal => formal.Item).Append(returning) : Formals.Select(formal => formal.Item);
}
