// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;                // EditionContext
using WiseOwl.Cobol.Editions;               // IDiagnosticSink / EditionDiagnostic / DiagnosticSeverity
using WiseOwl.Cobol.Editions.Diagnostics;   // DiagnosticCatalog
using WiseOwl.Cobol.Frontend.Parsing;     // CobolParserCore; WrittenSource — the operand as written, for a message

namespace WiseOwl.Cobol.Compiler.Validation;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE ONE SCREEN for ISO §2023:5.5 SR1 — "When the term 'integer-n' (n = 1, 2, …) is used in a general format and
/// associated rules, it refers to a fixed-point integer literal that shall be unsigned and nonzero unless otherwise
/// specified in the associated rules."
///
/// <para>The rule is GENERAL, so it is enforced generally: every <c>integerLiteral</c> in the parse tree is an
/// <c>integer-n</c> and is NONZERO by default, with no code per clause. What IS per clause is only the exception —
/// the handful of associated rules that expressly permit zero — and those live in ONE table,
/// <see cref="IntegerOperandRules.Slots"/>, keyed by the grammar rule that spells the operand, each entry citing
/// its rule. A new grammar rule that writes <c>integerLiteral</c> is screened automatically, and
/// <c>IntegerOperandSlotDriftTests</c> fails until it is classified, so the exception question is asked of every
/// new site rather than remembered.</para>
///
/// <para>Without this pass nothing screens the site: <c>05 E PIC X OCCURS 0 TIMES.</c> would be accepted, lowered, and
/// reach the user as two Roslyn CS0029 errors naming generated C#. It runs pre-bind beside
/// <see cref="LevelNumberPass"/> for the same reason: a pure syntax rule over the raw tree, and a zero that later
/// phases would otherwise turn into a cascade or a backend failure.</para>
/// </summary>
internal sealed class IntegerOperandPass(EditionContext edition) : IRuleWalkParticipant
{
    private EditionContext Sink => edition;

    /// <summary>The screen of every <c>integer-n</c> operand in the group's raw parse tree, for the fused pre-bind walk.</summary>
    internal static IntegerOperandPass For(EditionContext edition) => new(edition);

    public void Register(FusedRuleWalk.RuleSetBuilder rules) => rules.On<Core.IntegerLiteralContext>(OnIntegerLiteral);

    private bool OnIntegerLiteral(Core.IntegerLiteralContext ctx)
    {
        string text = WrittenSource.Of(ctx);   // the operand as written, '+3' (a signed one is one character-string)
        // The sign half: no rule of any format permits a sign on an integer-n, so a signed one is refused
        // here wherever it stands, ONCE: the zero question is not asked of it (a written '-0' or '+0' breaks the rule by its
        // sign already), and every reader of its value reads its digits (IntegerLiteralParts.Digits).
        if (ctx.Sign() is not null)
        {
            string where = IntegerOperandRules.ConstructName(ctx);
            Sink.Report(new EditionDiagnostic(DiagnosticCatalog.IntegerOperandSigned.Code, DiagnosticSeverity.Error,
                DiagnosticCatalog.IntegerOperandSigned.Id,
                IntegerOperandRules.SignMessage(where, $"the integer operand {text}", edition.DialectLevel), where,
                DiagnosticCatalog.IntegerOperandSigned.IsoSection));
        }
        else if (!IntegerOperandRules.BeyondHostLimit(ctx) && IntegerOperandRules.ValueRefused(ctx, edition.DialectLevel))
        {
            string where = IntegerOperandRules.ConstructName(ctx);
            Sink.Report(new EditionDiagnostic(DiagnosticCatalog.IntegerOperandZero.Code, DiagnosticSeverity.Error,
                DiagnosticCatalog.IntegerOperandZero.Id,
                IntegerOperandRules.ZeroMessage(where, $"the integer operand {text}", edition.DialectLevel), where,
                DiagnosticCatalog.IntegerOperandZero.IsoSection));
        }
        if (IntegerOperandRules.BeyondHostLimit(ctx))
        {
            string where = IntegerOperandRules.ConstructName(ctx);
            Sink.Report(new EditionDiagnostic(DiagnosticCatalog.IntegerOperandBeyondLimit.Code, DiagnosticSeverity.Error,
                DiagnosticCatalog.IntegerOperandBeyondLimit.Id,
                IntegerOperandRules.BeyondLimit(where, $"the integer operand {text}", edition.Edition).In(edition.Edition), where,
                DiagnosticCatalog.IntegerOperandBeyondLimit.IsoSection));
        }
        return true;
    }
}
