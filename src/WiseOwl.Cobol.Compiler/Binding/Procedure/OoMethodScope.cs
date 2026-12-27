// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>The scope of one method body (ISO §2023:11.7). Its paragraph-names and
/// section-names declare method-locally in the one store of names, keyed by this scope (<c>ProcedureNames.DeclareParagraph</c>,
/// <c>DeclareSection</c>), and PERFORM/GO TO inside the method resolve against them only
/// (<c>SymbolTable.Identify</c> with the method as its <c>ProcedureSite</c>), so sibling methods may reuse names and a transfer
/// into another method finds no such name and is diagnosed.</summary>
internal sealed class OoMethodScope
{
    /// <summary>The method's DATA name scope (§2023:11.7.4 GR5): activated on <c>ProcedureBindState.ActiveMethodScope</c>
    /// while this method's statements bind.</summary>
    public OoMethodDataScope? Data;
    /// <summary>The METHOD-ID name: the §2023:15.30.3 RV2b.1 element name of a statement inside this method ("the name of
    /// the runtime element as specified in the FUNCTION-ID, METHOD-ID, or PROGRAM-ID paragraph of the function,
    /// method, or program containing the statement"; EcLocation reads this, not the CLASS-ID).</summary>
    public string? MethodName;
    /// <summary>The method's PROCEDURE DIVISION USING formals: what §2023:8.8.4.8.3 SR1 ("a formal parameter defined
    /// in the source element in which this condition is specified") resolves against inside a method body.
    /// Empty for a method with no USING phrase.</summary>
    public IReadOnlyList<OoFormal> Formals = [];
    /// <summary>The item of the method's PROCEDURE DIVISION RETURNING phrase, or null: the method's result (§2023:14.9.18.4 GR4), which a
    /// GOBACK's RETURNING phrase stores into.</summary>
    public DataItem? Returning;
    /// <summary>Where the compiler temporaries of the method's statements go (<see cref="OoMethodBinding.Temporaries"/>), the
    /// <see cref="ProcedureBindState.TemporaryOwner"/> while its statements bind.</summary>
    public List<DataItem>? Temporaries;
}
