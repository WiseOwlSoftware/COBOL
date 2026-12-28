// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>What a bound error node needs of the compilation that binds it: the edition its message is written for, the report of the rule the
/// source breaks, and the record that a refusal or an unbuilt shape was bound, which the statement funnel checks. The binders'
/// <c>EditionContext</c> is the one implementation.</summary>
public interface IRefusalLedger
{
    /// <summary>The edition in force.</summary>
    EditionInfo Edition { get; }

    /// <summary>Report the message <paramref name="arm"/> states, with the site's <paramref name="values"/>.</summary>
    void Error(DiagnosticArm arm, params ReadOnlySpan<object?> values);

    /// <summary>Report <paramref name="message"/>, an arm with its values.</summary>
    void Error(DiagnosticMessage message);

    /// <summary>Record that a refusal node was bound: with no error recorded at all, the compile is failed under <paramref name="unreported"/>.</summary>
    void NoteRefusal(DiagnosticDescriptor unreported, string feature);

    /// <summary>Record that a statement was refused because a clause it depends on was.</summary>
    void NoteRestsOnRefusedClause();

    /// <summary>Record an operand shape Wise Owl COBOL has not built.</summary>
    void NoteUnbuilt(string feature);
}
