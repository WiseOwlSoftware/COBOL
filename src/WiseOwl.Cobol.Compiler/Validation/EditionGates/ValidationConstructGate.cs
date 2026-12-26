// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolValidation.g4</c>: the data description clauses of the VALIDATE facility.</summary>
internal sealed class ValidationConstructGate(ConformanceWalk walk) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.ValidationClauseContext>(CheckValidationClause);
        map.On<CobolParserCore.ValidateValidPhraseContext>(CheckValidateValidPhrase);
    }

    /// <summary>A clause of the §2023:13.16.2 validation-clauses group — the VALIDATE facility's data description
    /// syntax, a COBOL-2002 introduction, gated on RECOGNITION. The arm is the union grammar, so at
    /// --std 85 <c>05 A PIC X(4) DEFAULT IS "AB".</c> reaches here and names the edition where the {is2002()}?
    /// construct gate made it a generic COBOL5506 or COBOL1941. From 2002 the clause is the VALIDATE facility's and binds
    /// (<c>ValidateBinder</c>). Ungated by entry kind: the clause exists only from 2002 wherever it is written. Nothing below it is
    /// diagnosed by the version pass (one diagnostic per clause): below 2002 the clause is refused whole, and from 2002 the binder screens it.
    /// A COBOL-85 name spelled DEFAULT, PRESENT, VALIDATE-STATUS or VAL-STATUS never reaches here: the
    /// reservation gate retypes a declared free word to a user-defined word.</summary>
    private Descent CheckValidationClause(CobolParserCore.ValidationClauseContext ctx)
    {
        Check(Constructs.ValidationClauses2002, $"the {ClauseName(ctx)} clause");
        return Descent.None;
    }

    /// <summary>Words that lead a clause but carry no identity: §2023:5.2.3 optional words, not underlined in the printed general formats,
    /// dropped when the clause is named from its leading keywords (<c>DEFAULT IS "AB"</c> is the DEFAULT clause).</summary>
    private static readonly HashSet<string> Connectives = new(CobolNames.Comparer) { "IS", "ARE" };

    /// <summary>The clause named from its OWN leading keywords: the terminals before the first sub-rule, minus the §2023:5.2.3 optional
    /// connectives. Yields CLASS · DEFAULT · DESTINATION · INVALID WHEN · PRESENT WHEN · VARYING · VALIDATE-STATUS · VAL-STATUS, with no
    /// code per alternative. The grammar contract it rests on: an alternative of <c>validationClause</c> puts its operands in a sub-rule,
    /// never inline as terminals (<c>validateClassOperand</c> exists for that reason), so the CLASS clause is never named after its operand.</summary>
    private static string ClauseName(CobolParserCore.ValidationClauseContext ctx)
    {
        var words = new List<string>();
        var alt = ctx.GetChild(0);   // the matched alternative's own context; its leading terminals are the keywords
        for (int i = 0; i < alt.ChildCount; i++)
        {
            if (alt.GetChild(i) is not Antlr4.Runtime.Tree.ITerminalNode t) break;
            string w = t.GetText().ToUpperInvariant();
            if (!Connectives.Contains(w)) words.Add(w);
        }
        return words.Count > 0 ? string.Join(' ', words) : alt.GetText().ToUpperInvariant();
    }

    /// <summary>The §2023:13.18.63 format-5 content-validation tail of a level-88 VALUE clause — the same COBOL-2002
    /// facility and the same recognition gate as <see cref="CheckValidationClause"/>.</summary>
    private Descent CheckValidateValidPhrase(CobolParserCore.ValidateValidPhraseContext ctx)
    {
        Check(Constructs.ValidationClauses2002,
            $"the VALUE clause's '{(ctx.VALID() is not null ? "VALID" : "INVALID")}' phrase");
        return Descent.None;
    }
}
