// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Expressions;

/// <summary>The KIND of a compile-time expression diagnostic. The shared <see cref="CompileTimeExpressionEvaluator"/>
/// builds the message text; each consumer maps the kind to its own diagnostic code (a bare message delegate would
/// lose the kind, and so the code), e.g. the CONSTANT-entry binder routes
/// <see cref="ArithmeticRule"/> to its <c>ConstantEntryRule</c> descriptor and <see cref="NumericSeparator"/> to
/// COBOL0895, while the frontend conditional-compilation stage routes both to COBOL1619.</summary>
public enum CtDiagCode
{
    /// <summary>A §2023:7.3.6 compile-time arithmetic formation/evaluation rule (SR1a exponentiation, SR1c division by
    /// zero, SR1b operand-not-a-literal, SR2 overflow, or an unsupported expression shape).</summary>
    ArithmeticRule,

    /// <summary>A §2023:12.3.7.4 GR14a numeric-literal decimal-separator violation (the DECIMAL-POINT IS COMMA rule).</summary>
    NumericSeparator,

    /// <summary>A compiler-directive expression formation rule OTHER than the shared §2023:7.3.6 arithmetic core: the
    /// §2023:7.3.3 SR10 master constraint (no floating-point literal / figurative constant / concatenation in a
    /// directive), a §2023:7.3.7 boolean-operand rule, or a §2023:7.3.8 constant-conditional-expression rule. Raised only on
    /// the directive side (<c>EvaluateOperand</c> / <c>EvaluateCce</c> and the EVALUATE directive's checks in <c>LineSelection</c>), so a
    /// consumer that evaluates only arithmetic operands (the CONSTANT-entry binder) never sees it; the frontend
    /// routes it to COBOL1619.</summary>
    DirectiveRule,

    /// <summary>A compilation-variable-name that is a compiler-directive word (§2023:8.12; §2023:7.3.8.4.3 SR1, §2023:7.3.11.3 SR1):
    /// raised by the defined-condition evaluation, which only a directive's constant-conditional-expression reaches;
    /// the frontend routes it to COBOL2650.</summary>
    DirectiveWordAsName,
}

/// <summary>A code-preserving diagnostic sink for the shared compile-time expression evaluator. The evaluator
/// reports a <see cref="CtDiagCode"/> plus the fully-formed message; the caller maps the kind to its own
/// diagnostic channel (so the CONSTANT binder uses its own codes and descriptors and the frontend routes to its
/// own frontend code).</summary>
public interface ICtDiagnostics
{
    /// <summary>Report one compile-time expression diagnostic (already fully formed by the evaluator).</summary>
    /// <param name="code">The rule broken.</param>
    /// <param name="message">The message.</param>
    /// <param name="about">The word of the expression the report is about, as written, which a consumer that holds the expression as text
    /// stands on; empty for a report about the expression.</param>
    void Report(CtDiagCode code, string message, string about = "");
}

/// <summary>Per-consumer operand wording + citation so a shared diagnostic cites the section that actually governs
/// that consumer (spec-fidelity, the cited § must match the operation). The §2023:7.3.6 rules are genuinely shared;
/// the operand-source clause and any consumer-specific citation are injected: the CONSTANT-entry binder names a
/// "constant-name" and cites §2023:13.10.3; the frontend names a "compilation variable" and cites §2023:7.3.6/§2023:7.3.11.</summary>
/// <param name="OperandSource">The permitted non-literal operand source, e.g. "previously defined numeric
/// constant-names substituting them" (binder) or "previously defined numeric compilation variables"
/// (frontend).</param>
/// <param name="GoverningCitation">The section citation for the operand-source rule, e.g.
/// "ISO §2023:13.10.3 SR6, SR7 / §2023:7.3.6.2 SR1b" (binder) or "ISO §2023:7.3.6.2 SR1b" (frontend).</param>
public sealed record CtOperandVocabulary(string OperandSource, string GoverningCitation);
