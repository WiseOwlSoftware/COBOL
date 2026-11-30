// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;                // EditionContext; IntegerOperandRules / IntegerSlotKind (kb/Work PB2404)
using WiseOwl.Cobol.Editions;               // IDiagnosticSink / EditionDiagnostic / EditionSeverity
using WiseOwl.Cobol.Editions.Diagnostics;   // DiagnosticCatalog
using WiseOwl.Cobol.Frontend.Parsing;     // CobolParserCore; WrittenSource — the operand as written, for a message

namespace WiseOwl.Cobol.Compiler.Validation;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE ONE SCREEN for ISO §2023:5.5 SR1 — "When the term 'integer-n' (n = 1, 2, …) is used in a general format and
/// associated rules, it refers to a fixed-point integer literal that shall be unsigned and nonzero unless otherwise
/// specified in the associated rules." (kb/Work PB859.)
///
/// <para>The rule is GENERAL, so it is enforced generally: every <c>integerLiteral</c> in the parse tree is an
/// <c>integer-n</c> and is NONZERO by default, with no code per clause. What IS per clause is only the exception —
/// the handful of associated rules that expressly permit zero — and those live in ONE table,
/// <see cref="IntegerOperandRules.Slots"/>, keyed by the grammar rule that spells the operand, each entry citing
/// its rule. A new grammar rule that writes <c>integerLiteral</c> is screened automatically, and
/// <c>IntegerOperandSlotDriftTests</c> fails until it is classified, so the exception question is asked of every
/// new site rather than remembered.</para>
///
/// <para>Before this pass there was no site at all: <c>05 E PIC X OCCURS 0 TIMES.</c> was accepted, lowered, and
/// reached the user as two Roslyn CS0029 errors naming generated C#. It runs pre-bind beside
/// <see cref="LevelNumberPass"/> for the same reason: a pure syntax rule over the raw tree, and a zero that later
/// phases would otherwise turn into a cascade or a backend failure.</para>
/// </summary>
internal sealed class IntegerOperandPass(EditionContext edition) : CursorFollowingVisitor(edition)
{
    /// <summary>Screen every <c>integer-n</c> operand in the group's raw parse tree.</summary>
    internal static void Run(Core.CompilationUnitContext tree, EditionContext edition) =>
        new IntegerOperandPass(edition).VisitPositioned(tree);

    public override object? VisitIntegerLiteral(Core.IntegerLiteralContext ctx)
    {
        string text = WrittenSource.Of(ctx);   // the operand as written, '+3' (a signed one is one character-string)
        // The sign half (kb/Work PB6021): no rule of any format permits a sign on an integer-n, so a signed one is refused
        // here wherever it stands, ONCE: the zero question is not asked of it (a written '-0' or '+0' breaks the rule by its
        // sign already), and every reader of its value reads its digits (IntegerLiteralParts.Digits).
        if (ctx.Sign() is not null)
        {
            string where = IntegerOperandRules.ConstructName(ctx);
            Sink.Report(new EditionDiagnostic(DiagnosticCatalog.IntegerOperandSigned.Code, EditionSeverity.Error,
                DiagnosticCatalog.IntegerOperandSigned.Id,
                IntegerOperandRules.SignMessage(where, $"the integer operand {text}", edition.DialectLevel), where,
                DiagnosticCatalog.IntegerOperandSigned.IsoSection));
        }
        else if (ctx.Digits().AsSpan().Trim('0').IsEmpty
            && IntegerOperandRules.Classify(ctx, edition.DialectLevel).Kind == IntegerSlotKind.NonZero)
        {
            string where = IntegerOperandRules.ConstructName(ctx);
            Sink.Report(new EditionDiagnostic(DiagnosticCatalog.IntegerOperandZero.Code, EditionSeverity.Error,
                DiagnosticCatalog.IntegerOperandZero.Id,
                IntegerOperandRules.ZeroMessage(where, $"the integer operand {text}", edition.DialectLevel), where,
                DiagnosticCatalog.IntegerOperandZero.IsoSection));
        }
        if (IntegerOperandRules.BeyondHostLimit(ctx))
        {
            string where = IntegerOperandRules.ConstructName(ctx);
            Sink.Report(new EditionDiagnostic(DiagnosticCatalog.IntegerOperandBeyondLimit.Code, EditionSeverity.Error,
                DiagnosticCatalog.IntegerOperandBeyondLimit.Id,
                IntegerOperandRules.BeyondLimitMessage(where, $"the integer operand {text}", edition.DialectLevel), where,
                DiagnosticCatalog.IntegerOperandBeyondLimit.IsoSection));
        }
        return base.VisitChildren(ctx);
    }
}
