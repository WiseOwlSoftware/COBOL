// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;                // DiagnosticCursorAt (the ParserRuleContext At overload)
using WiseOwl.Cobol.Editions;               // IDiagnosticSink / EditionDiagnostic / DiagnosticSeverity
using WiseOwl.Cobol.Editions.Diagnostics;   // DiagnosticCatalog
using WiseOwl.Cobol.Frontend.Expressions;   // ArithmeticFormationRules — the SHARED rule
using WiseOwl.Cobol.Frontend.Parsing;     // CobolParserCore
using WiseOwl.Cobol.Compiler.Binding.Passes;          // GroupBindContext — the texts the pass screens

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// The EXPRESSION FORMATION pass — ISO §2023:8.8.1.2 Table 3 and §2023:8.8.2 Table 4, the two tables that state which
/// ordered pairs of adjacent symbols an expression may contain — and the formation ORDER of an expression's
/// operand, the identifier (§2023:8.4.2.3.2: qualifiers, then subscripts; §2023:8.4.3.1.2 Format 3: then the reference
/// modifier). A SIBLING to <see cref="VersionConformancePass"/> and <c>FlagConformancePass</c>, run
/// right after them in <c>CompilationGroupBinder</c>.
///
/// <para><b>Why a separate pass.</b> This is an orthogonal axis to both existing passes, on the
/// <c>FlagConformancePass</c> precedent ("a SEPARATE pass, not a bolt-on, because flagging is an orthogonal axis
/// to edition gating"). It is not EDITION gating: Tables 3 and 4 are formation rules with no <c>introducedIn</c>
/// — the (unary, unary) pair is invalid in 1985, 2002, 2014 and 2023 alike — so folding it into
/// <see cref="VersionConformancePass"/> would silently widen that pass's stated charter, under which "the two arms
/// are disjoint: a Check for any one construct fires from EXACTLY one arm" describes construct EDITION checks. Nor
/// is it directive-state flagging, and unlike a flag it is an ERROR. Giving non-edition syntax-rule conformance
/// its own home is also what makes the NEXT such rule automatic instead of adding a fourth place to remember.</para>
///
/// <para><b>Why it is not dialect-gated.</b> The two-axes model gates LENIENCIES, and <c>--permissive</c> softens
/// exactly one verdict — <c>ConstructAvailability.Removed</c> → Warning (<c>EditionSeverityPolicy</c>), the
/// migration mode for constructs an edition REMOVED. An invalid symbol pair was never legal at any edition, so it
/// is not a removed construct and there is no permissive arm to write. Measured against
/// <c>EditionSeverityPolicy.For</c> before choosing this shape; the contrary assumption would have
/// produced a dialect flag nothing could ever set.</para>
///
/// <para>The RULE itself lives in the frontend (<see cref="ArithmeticFormationRules"/>) because the compile-time
/// expression evaluator needs it during compiler-directive processing, before any compiler pass exists. This pass
/// is only the compiler's INVOCATION of it — ONCE per parse tree, never once per binding site.
/// <c>ArithmeticExpressionBinder</c> has some eight public entry points and a call at each would be a hand-maintained list
/// where a single traversal belongs. Riding <see cref="CursorFollowingVisitor"/> means the diagnostic cursor
/// follows the walk, so the position comes from the same mechanism every other pass uses.</para>
/// </summary>
internal sealed class ExpressionFormationPass(IDiagnosticSink sink, EditionInfo edition) : IRuleWalkParticipant
{
    private IDiagnosticSink Sink { get; } = sink;

    /// <summary>The screen of §2023:8.8.1.2 Table 3 / §2023:8.8.2 Table 4 invalid symbol pairs, for the fused post-bind walk of every text of the
    /// group (<see cref="GroupBindContext.Texts"/>: the written tree and the text of each expansion of a skeleton read from the repository).
    /// </summary>
    internal static ExpressionFormationPass For(EditionContext edition) => new(edition, edition.Edition);

    public void Register(FusedRuleWalk.RuleSetBuilder rules)
    {
        rules.On<CobolParserCore.UnaryExpressionContext>(OnUnaryExpression);
        rules.On<CobolParserCore.BooleanFactorContext>(OnBooleanFactor);
        rules.On<CobolParserCore.BooleanShiftSuffixContext>(OnBooleanShiftSuffix);
        rules.On<CobolParserCore.DataReferenceContext>(OnDataReference);
    }

    /// <summary>§2023:8.8.1.2 Table 3, row "Unary + or −" × column "Unary + or −" = '—'.</summary>
    private bool OnUnaryExpression(CobolParserCore.UnaryExpressionContext ctx)
    {
        if (ArithmeticFormationRules.StackedUnarySign(ctx) is { } sign)
        {
            using var _ = Sink.At(sign);
            Report(ArithmeticFormationRules.StackedUnaryMessage(edition));
        }
        return true;
    }

    /// <summary>§2023:8.8.2 Table 4, row "B-NOT" × column "B-NOT" = '—'. The tiers of
    /// <c>booleanExpression</c> enforce the formation rules 1–3 + Table 4 adjacency
    /// STRUCTURALLY in every cell but this one, which this pass asks.</summary>
    private bool OnBooleanFactor(CobolParserCore.BooleanFactorContext ctx)
    {
        if (ArithmeticFormationRules.StackedNot(ctx) is { } not)
        {
            using var _ = Sink.At(not);
            Report(ArithmeticFormationRules.StackedNotMessage(edition));
        }
        return true;
    }

    /// <summary>§2023:8.8.2 Table 4, row "B-SHIFT-L … B-SHIFT-RC": only "Identifier or literal" is permissible next —
    /// rule 5's integer operand.</summary>
    private bool OnBooleanShiftSuffix(CobolParserCore.BooleanShiftSuffixContext ctx)
    {
        if (ArithmeticFormationRules.ShiftCountNotSoleOperand(ctx) is { } count)
        {
            using var _ = Sink.At(count);
            Report(ArithmeticFormationRules.ShiftCountMessage(ctx));
        }
        return true;
    }

    /// <summary>The IDENTIFIER's formation order: every qualifier precedes the subscripts —
    /// §2023:8.4.2.3.2 Format 1 `qualified-data-name-1 [ ( subscript … ) ]` (Format 2 the condition-name twin) — and a
    /// reference modifier follows the whole identifier (§2023:8.4.3.1.2 Format 3 `identifier-1 reference-modifier-1`). The
    /// grammar's <c>dataReferenceSuffix*</c> loop and <c>qualification</c>'s own <c>(subscriptPart | refModPart)*</c>
    /// tail admit them in any order, and every binder that reads a reference flattens the suffixes, so
    /// `E (1) OF T` would resolve as if written `E OF T (1)` — silently, at every edition. So it is refused HERE, once per
    /// parse tree, for the reason this pass exists: a check at each consumer of <c>dataReference</c> would be a
    /// hand-maintained list of some thirty sites. No edition prints the interleaving, so there is no permissive arm.
    /// Nested references (a subscript's own identifier, a reference modifier's expression) are reached by the walk.</summary>
    private bool OnDataReference(CobolParserCore.DataReferenceContext ctx)
    {
        if (QualifierAfterSuffix(ctx) is { } q)
        {
            using var _ = Sink.At(q);
            ReportSuffixBeforeQualifier($"{WrittenSource.Of(q.GetChild(0))} {WrittenSource.Of(q.GetChild(1))}",
                ctx.cobolWord()?.GetText());
        }
        return true;
    }

    private void ReportSuffixBeforeQualifier(string qualifier, string? head) => Sink.Report(new EditionDiagnostic(
        DiagnosticCatalog.SuffixBeforeQualifier.Code, DiagnosticSeverity.Error,
        DiagnosticCatalog.SuffixBeforeQualifier.Id,
        $"'{qualifier}' follows a subscript or reference modifier{(head is null ? "" : $" of '{head}'")}; the "
        + "subscripts follow the WHOLE qualified name ("
        + edition.CiteRule("§1985:IV.4.3.8.2.2", "§2023:8.4.2.3.2",
            y2002: "§2002:8.4.1.2.1",
            y2014: "§2014:8.4.1.2.1") + ") and a reference modifier the whole "
        + "identifier (" + edition.Cite("§1985:IV.4.3.8.4.2", "§2023:8.4.3.1.2 Format 3", y2002: "§2002:8.4.2.1.1 Format 3", y2014: "§2014:8.4.2.1.1 Format 3")
        + ") — write the qualifiers first",
        "an identifier", DiagnosticCatalog.SuffixBeforeQualifier.IsoSection));

    /// <summary>The first qualifier written after a subscript or reference modifier of the same reference, or null.
    /// A qualification's OWN suffix tail counts: in `E OF T (1) OF G` the `(1)` hangs off `OF T`. A non-word property
    /// object (`P (2) OF SELF`, §2023:8.4.3.1.2 Format 7) is an `OF` too: what precedes it is the property-name, which takes
    /// neither a subscript nor a reference modifier there. A last word that is a range's phrase IN alphabet-name-1
    /// (<see cref="EndsInAlphabetPhrase"/>) is no qualifier.</summary>
    private static Antlr4.Runtime.ParserRuleContext? QualifierAfterSuffix(CobolParserCore.DataReferenceContext ctx)
    {
        bool suffixSeen = false;
        foreach (var s in ctx.dataReferenceSuffix())
        {
            if (s.propertyObject() is { } po) { if (suffixSeen) return po; continue; }
            if (s.qualification() is not { } q) { suffixSeen = true; continue; }
            if (suffixSeen) return EndsInAlphabetPhrase(ctx, q) ? null : q;
            suffixSeen = q.subscriptPart().Length > 0 || q.refModPart().Length > 0;
        }
        return null;
    }

    /// <summary>Whether <paramref name="written"/>, a qualification that follows a subscript or a reference modifier of
    /// <paramref name="ctx"/>, is the phrase IN alphabet-name-1 of the range that the reference ends (§2023:14.9.13.2: range-expression is
    /// <c>identifier-3 THROUGH identifier-4 [ IN alphabet-name-1 ]</c>): the word IN and a bare word, last, after a complete identifier-4.
    /// The parser reads it as one more qualifier; the binder takes it as the phrase (<c>WhenPhraseBinder.BindRangeHigh</c>).</summary>
    private static bool EndsInAlphabetPhrase(CobolParserCore.DataReferenceContext ctx, CobolParserCore.QualificationContext written)
    {
        if (written.IN() is null || written.Stop != ctx.Stop || written.subscriptPart().Length > 0 || written.refModPart().Length > 0) return false;
        var enclosing = ctx.Parent;
        while (enclosing is not (null or CobolParserCore.ValueRangeContext or CobolParserCore.DataReferenceContext)) enclosing = enclosing.Parent;
        return enclosing is CobolParserCore.ValueRangeContext range && range.cobolWord() is null
            && SoleOperand.DataRef(range.valueOperand(1).arithmeticExpression()) == ctx;
    }

    private void Report(string message) => Sink.Report(new EditionDiagnostic(
        DiagnosticCatalog.ExpressionFormationPair.Code, DiagnosticSeverity.Error,
        "expression-formation-pair", message, "an expression",
        DiagnosticCatalog.ExpressionFormationPair.IsoSection));
}
