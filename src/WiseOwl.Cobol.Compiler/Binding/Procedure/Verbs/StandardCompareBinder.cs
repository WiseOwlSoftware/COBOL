// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Collation;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>STANDARD-COMPARE (§2023:15.85.2): two operands, an ordering-name and a level.</summary>
internal sealed class StandardCompareBinder(BinderContext ctx, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    /// <summary>
    /// STANDARD-COMPARE (§2023:15.85.2) — <c>FUNCTION STANDARD-COMPARE ( argument-1 argument-2 [ ordering-name-1 ]
    /// [ argument-4 ] )</c>: two string operands, then a NAME and an integer, bound apart from the generic
    /// argument path because ordering-name-1 is a §2023:15.3 argument type 12 — "An ordering-name defined in the
    /// SPECIAL-NAMES paragraph shall be specified" — not an operand at all. The resolved literal-9 rides
    /// <see cref="BoundIntrinsicCall.OrderingTable"/>; a call with no ordering-name carries the name of
    /// the default table of the edition in force (§2002:15.69.2 AR4, §2014:15.79.2 AR5, §2023:15.85.3 AR5;
    /// <see cref="DefaultOrderingTable"/>).
    /// </summary>
    /// <remarks>
    /// ⛔ THE WALK IS POSITIONAL, AND THE THREE-ARGUMENT FORM IS THE ONLY AMBIGUOUS ONE. §2023:15.85.2 prints two
    /// bracketed optionals in a fixed order with no choice indicators, so §2023:5.2.6 makes them positional: with FOUR
    /// arguments written, position 3 IS ordering-name-1 and position 4 IS argument-4, and a position-3 operand
    /// that is not a declared ordering-name is a form violation (COBOL1663). With THREE, position 3 is either
    /// one, and only §2023:15.85.3 can decide — r5's "shall be associated with a cultural ordering table in the ORDER
    /// TABLE clause" versus r6's "positive nonzero integer" — so a bare word that names a declared ordering-name
    /// is that name and anything else is argument-4.
    /// <para>⚠ A BARE WORD IS NOT AUTOMATICALLY A NAME. §2023:15.3 type 6 admits "an integer data item", so
    /// <c>FUNCTION STANDARD-COMPARE(A B WS-LEVEL)</c> is legal COBOL with WS-LEVEL a data-name; keying the
    /// ordering-name arm on "is a bare word" rather than on "is a DECLARED ordering-name" would reject it.</para>
    /// <para>⛔ AND A DECLARED ORDERING-NAME MAY BE ANOTHER ELEMENT'S. A contained program or a
    /// method sees the ORDER TABLE names its container declares, and "a source element's reference to such a name,
    /// even when it is a different type of user-defined word, is to the item which that source element describes"
    /// (§2023:8.4.6.1). So in the two positions that admit argument-4 (position 3 of the three-argument form, position 4
    /// of the four-argument form), the referring element's own item of that spelling is asked FIRST, and only the
    /// ordering-name reading records the §2023:8.3.2.2 use. In one element the two cannot coexist (COBOL2692 at the
    /// second declaration), so the probe changes no answer there.</para>
    /// </remarks>
    internal BoundExpr BindStandardCompare(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        BoundExpr Malformed(string why)
        {
            ctx.Edition.Error(DiagnosticCatalog.StandardCompareArgument, $"FUNCTION STANDARD-COMPARE {why}");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION STANDARD-COMPARE");
        }

        if (tail.RowArityRefused(sig, argCtxs.Count, IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.85.2")))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION STANDARD-COMPARE arity");

        string? orderingTable = null;
        var operands = new List<BoundOperand>();
        for (int at = 0; at < argCtxs.Count; at++)
        {
            var a = argCtxs[at];
            using var _ = ctx.Edition.At(a);
            if (at < 2) { operands.Add(arguments.BindArgOperand(a, sig)); continue; }   // argument-1 / argument-2 (r1/r2)
            // The ordering-name slot: position 3 always when four arguments are written, position 3 in the
            // three-argument form only when the word actually names an ORDER TABLE clause's ordering-name.
            bool mustBeName = at == 2 && argCtxs.Count == 4;
            // An argument-4 position: the element's own item of the word's spelling is the referent (§2023:8.4.6.1).
            bool ownItem = !mustBeName && SoleOperand.DataRef(a.arithmeticExpression()) is { } own && ctx.Refs.DescribesOwnItem(own);
            if (at == 2 && !ownItem && arguments.KeywordWordOf(a) is not null && IntrinsicArgumentBinder.KeywordWordContext(a) is { } written
                && ctx.Symbols.Identify(written, NameClasses.OrderingName, report: true)?.Symbol is { } literal9)
            {
                orderingTable = literal9;
                continue;
            }
            if (mustBeName)
                return Malformed($"argument-3 '{WrittenSource.Of(argCtxs[2]).Trim()}' is not an ordering-name declared in an "
                    + "ORDER TABLE clause of the SPECIAL-NAMES paragraph — with four arguments written, the "
                    + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.85.2") + " general format's third position IS ordering-name-1 (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.85.3 AR5") + "; " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.3") + " "
                    + "argument type 12)"
                    + (ctx.Symbols.Configuration.OrderingNames is not { Count: > 0 } declared
                        ? "; this compilation unit declares no ORDER TABLE clause"
                        : $"; declared: {string.Join(", ", declared.Names)}"));
            // A SECOND ordering-name where argument-4 belongs. Reachable, and worth its own message: the operand
            // path would otherwise report it as an unresolved data-name, which is true and useless.
            if (!ownItem && arguments.KeywordWordOf(a) is { } second && ctx.Symbols.DeclaresConfigurationName(NameClasses.OrderingName, second))
                return Malformed($"is given the ordering-name '{second}' in the argument-4 position — the "
                    + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.85.2") + " general format admits ONE [ ordering-name-1 ], and the fourth position is "
                    + "argument-4, the ordering level (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.85.3 AR6") + ")");
            var level = arguments.BindArgOperand(a, sig);
            // §2023:15.85.3 AR6 — "Argument-4, if specified, shall be a positive nonzero integer." Decidable here only
            // for a LITERAL; a data item's value is a run-time fact, and §2023:15.85.4 RV2 owns the outcome of a level
            // the ordering table does not define (EC-ORDER-NOT-SUPPORTED).
            // Read through THE ONE integer-literal reader: a long.TryParse refused a 20-to-31-digit
            // POSITIVE level as "not a positive nonzero integer" — a false sentence; the level beyond the table's
            // highest is §2023:15.85.4 RV2's run-time outcome.
            if (level is BoundNumericLiteral { Text: { } text }
                && (!HostIntegers.TryHostValue(text, out int n) || n <= 0))
                return Malformed($"argument-4 is {text}, which is not a positive nonzero integer "
                    + "(" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.85.3 AR6") + ") — the ordering level is 1 (primary) through the highest level the "
                    + "ordering table defines");
            operands.Add(level);
        }
        // §2023:15.85.1: "The function type is alphanumeric", a FIXED result rule the tail answers from the row.
        // §2023:15.85.3 AR5: with no ordering-name-1 "the default ordering table … shall be used", the one the edition names.
        return tail.PhraseCall(sig, operands) with { OrderingTable = orderingTable ?? DefaultOrderingTable.For(ctx.Edition.Edition.Year).Name };
    }
}
