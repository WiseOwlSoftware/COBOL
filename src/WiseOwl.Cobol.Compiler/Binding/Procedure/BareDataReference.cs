// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>
/// What a bare data reference denotes, classified once: the special forms a <c>dataReference</c> may
/// spell, in the one precedence the binder asks them (<see cref="OperandBinder.ClassifyBareReference"/>), and the
/// resolved place when it is none of them. The operand path (<see cref="OperandBinder.FieldOperand"/>) and the
/// expression path (<c>ArithmeticExpressionBinder.RefExpr</c>) are two projections of this one answer: they differ only in the node
/// each arm becomes and the context screens the expression path applies. Because both use this one classification, a special form
/// recognized in a MOVE operand is also recognized in a COMPUTE.
/// </summary>
internal closed record BareDataReference
{
    private BareDataReference() { }

    /// <summary>A repository intrinsic or function name written with its arguments and without FUNCTION
    /// (§2023:8.4.3.2.3 SR2): a function-identifier, bound.</summary>
    internal sealed record KeywordOmittedFunction(BoundExpr Function) : BareDataReference;

    /// <summary>The LINAGE-COUNTER register (§2023:8.4.3.14); <see cref="File"/> null when the reference names no file with
    /// a LINAGE clause, which both projections refuse in the words of <see cref="Refusal"/>.</summary>
    internal sealed record LinageCounter(FileModel? File, string Written) : BareDataReference
    {
        /// <summary>The words of the refusal of a LINAGE-COUNTER reference that names no LINAGE file.</summary>
        internal string Refusal => $"LINAGE-COUNTER reference '{Written}' (ISO §2023:8.4.3.14)";
    }

    /// <summary>A report writer register read from the report's engine instance, never storage: LINE-COUNTER or
    /// PAGE-COUNTER (§2023:8.4.3.15) or a report VARYING counter in scope (§2023:13.18.64.3 SR2).</summary>
    internal sealed record ReportRegister(BoundExpr Value) : BareDataReference;

    /// <summary>An INDEXED BY index-name (§2023:13.18.38), by its declaration; null when the reference identifies none, which is reported.</summary>
    internal sealed record IndexName(IndexDeclaration? Index) : BareDataReference;

    /// <summary>A constant-name or a symbolic-character, which stands for a literal.</summary>
    internal sealed record LiteralAlias(LiteralOperandBinder.LiteralAlias Alias) : BareDataReference;

    /// <summary>None of the special forms: the reference resolver's answer, a place or a reported refusal.</summary>
    internal sealed record Resolved(RefResolution Resolution) : BareDataReference;
}
