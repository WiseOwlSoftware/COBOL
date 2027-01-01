// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>SUBSTITUTE (§2023:15.87.2): argument-1 and the replacement pairs, each with its ANYCASE, FIRST or LAST phrase.</summary>
internal sealed class SubstituteBinder(BinderContext ctx, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    /// <summary>SUBSTITUTE (§2023:15.87), <c>argument-1 { [ANYCASE] [FIRST|LAST] argument-2 argument-3 } …</c>
    /// (§2023:15.87.2). argument-1 is the source; each following group is a replacement pair (argument-2 matched,
    /// argument-3 substituted) preceded by its own optional phrase keywords: ANYCASE (case fold, rule 5),
    /// FIRST (first occurrence only, rule 3.a) or LAST (last only, rule 3.b); the default replaces all occurrences.
    /// The keyword words arrive as bare-word arguments (<see cref="IntrinsicArgumentBinder.KeywordWordOf"/>); each pair's mode (bits
    /// 0=FIRST/1=LAST/2=ANYCASE) rides on <see cref="BoundIntrinsicCall.SubstituteModes"/>, and
    /// <see cref="BoundIntrinsicCall.Args"/> carries [source, from₁, to₁, from₂, to₂, …]. A table(ALL) argument, in any
    /// position, gives the flat form of <see cref="BoundIntrinsicCall.SubstituteFlat"/>.</summary>
    internal BoundExpr BindSubstitute(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        var operands = new List<BoundOperand>();   // [source, from₁, to₁, from₂, to₂, …], or [part₀, part₁, …] when flat
        var modes = new List<int>();               // one mode per completed pair
        int everyPair = sig.Vendor is { Function: VendorFunction.SubstituteCase } ? 4 : 0;   // SUBSTITUTE-CASE is SUBSTITUTE with ANYCASE before each pair
        int pending = 0;                           // phrase flags accumulating for the next pair
        // The place in the format of the next argument, a table(ALL) of a fixed number of elements counted as the arguments it writes
        // out: 0 is argument-1, an odd number an argument-2, an even one an argument-3. Null once a run-time number of elements stands before it.
        long? next = 0;
        // A table(ALL) argument (§2023:15.3, admissible, SUBSTITUTE's `{ argument-2 argument-3 } …` repeats, and
        // admissible in every position, argument-1's included: the rule asks whether the function's definition repeats an
        // argument, never which argument the table stands at; docs/conformance/3/D-ALL-SUBSCRIPT-ARGUMENTS.md): its elements are
        // argument-1 and the pairs at run time, a from/to interleave over a runtime count, so the call
        // switches to the flat form: every operand is a part (a written operand, or an enumeration),
        // and the flag list carries the keywords preceding each part, which attach to the pair the part's first
        // element starts (§2023:15.3: "as if each table element … were specified", in order, the keywords precede
        // argument-2 of the pair an element opens). TextFunctions.SubstituteFlat takes the first element as argument-1,
        // pairs the rest, and takes each pair's mode from its argument-2 element. The §2023:15.87.2 shapes (an argument-2 without its
        // argument-3, a keyword before an argument-3) are asked here of every element whose place is known, as of a list written
        // out; past an element count that is a run-time value SubstituteFlat asks them and raises EC-ARGUMENT-FUNCTION.
        bool flat = false;
        var partFlags = new List<int>();           // the keywords preceding each operand; argument-1 has none
        BoundExpr Malformed() { ctx.Edition.Error(DiagnosticArms.IntrinsicFunctionFormInvalid.FunctionSubstituteTakesArgument1One,
            IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.87.2")); return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION SUBSTITUTE"); }

        BoundExpr MalformedOrder(string why)
        {
            ctx.Edition.Error(DiagnosticArms.IntrinsicFunctionFormInvalid.FunctionSubstitutePhraseKeywordsPrecedeTheir,
                IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.87.2"), why);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION SUBSTITUTE");
        }
        foreach (var a in argCtxs)
        {
            using var _ = ctx.Edition.At(a);
            string? word = arguments.KeywordWordOf(a);
            if (word is "ANYCASE" or "FIRST" or "LAST" && next is { } place && (place & 1) == 0)
                return MalformedOrder(place == 0 ? $"{word} precedes argument-1" : $"{word} sits between argument-2 and argument-3");
            switch (word)
            {
                // Positional per pair: §2023:15.87.2 prints `[ANYCASE] [FIRST|LAST]`
                // before each argument-2/argument-3 pair, in that written order; a keyword between argument-2 and
                // argument-3 (the place asked above), a repeated one, or one in another order is refused.
                case "ANYCASE":
                    if ((pending & 4) != 0) return MalformedOrder("ANYCASE is repeated");
                    if ((pending & 3) != 0) return MalformedOrder("ANYCASE follows FIRST/LAST");
                    pending |= 4; continue;
                case "FIRST":
                    if ((pending & 3) != 0) return MalformedOrder((pending & 1) != 0
                        ? "FIRST is repeated" : "FIRST and LAST are mutually exclusive");
                    pending |= 1; continue;
                case "LAST":
                    if ((pending & 3) != 0) return MalformedOrder((pending & 2) != 0
                        ? "LAST is repeated" : "FIRST and LAST are mutually exclusive");
                    pending |= 2; continue;
            }
            bool all = arguments.TryBindAllArgument(sig, a, operands);
            if (!all) operands.Add(arguments.BindArgOperand(a, sig));
            flat |= all;
            partFlags.Add(pending | everyPair);   // the keywords this operand carries as a part (the flat form's per-part list)
            if (!flat && (next & 1) == 1) modes.Add(pending | everyPair);   // a pair's mode is the keywords before its argument-2
            pending = 0;
            // A table(ALL) that was refused has its own report and no number of elements.
            next += all && operands[^1] is BoundOperandError ? null : ArgSchema.ElementsOf(operands[^1]);
        }
        // The list is argument-1 and one or more complete pairs, an odd number of arguments of three or more, and no keyword
        // follows the last (§2023:15.87.2). With a run-time number of elements the keyword alone can be asked here.
        if (pending != 0 || next is { } given && (given < 3 || (given & 1) == 0)) return Malformed();
        if (flat)
            return tail.PhraseCall(sig, operands, () => CheckSubstituteZeroLengthArgument2(sig.Schema!, operands))
                with { SubstituteModes = partFlags, SubstituteFlat = true };
        // §2023:15.87.1's result-type table follows argument-1, and the tail resolves it.
        return tail.PhraseCall(sig, operands, () => CheckSubstituteZeroLengthArgument2(sig.Schema!, operands)) with { SubstituteModes = modes };
    }

    /// <summary>§2023:15.87.3 AR3 ("Neither argument-1 nor argument-2 shall be of zero length") for every pair's
    /// argument-2. Argument-1's half is the schema's <c>MinWidth(1)</c> predicate; the pairs' first members are
    /// the odd argument positions (argument-1 is position 0), which one variadic tail kind cannot single out, so they are
    /// walked here. Static widths only: a genuinely run-time width is the documented fail-open, and the runtime
    /// twin (<c>TextFunctions.Substitute</c>, §2023:15.87.4 RV1) answers it.</summary>
    /// <remarks>One walk serves both exits: <c>BindSubstitute</c> runs it from the flat (table(ALL)) return as well as the
    /// ordinary one, so <c>FUNCTION SUBSTITUTE(X3 "" "Q" T(ALL))</c> is still refused on its statically known zero-length
    /// argument-2. The pair role of an operand is decidable exactly as far as the
    /// element counts are static, so the walk advances a slot counter by each operand's static element count and
    /// stops at the first operand whose count is a run-time fact (an OCCURS DEPENDING or DYNAMIC ALL level);
    /// everything before it keeps its compile-time answer, which is strictly more than "all or nothing".</remarks>
    private void CheckSubstituteZeroLengthArgument2(ArgSchema schema, IReadOnlyList<BoundOperand> operands)
    {
        long slot = 0;                                  // 0 = argument-1, 1 = pair 1's argument-2, 2 = pair 1's argument-3, …
        foreach (var operand in operands)
        {
            using var _ = ctx.Edition.On(operand);
            if (ArgSchema.ElementsOf(operand) is not { } c || c <= 0) return;   // the pairing past here is a run-time fact
            // The first odd slot this operand occupies, in arithmetic rather than by walking its elements:
            // a fixed OCCURS may be thousands wide and this runs at bind time for every SUBSTITUTE call.
            long firstArg2Slot = (slot & 1) == 1 ? slot : (c >= 2 ? slot + 1 : 0);
            slot += c;
            if (firstArg2Slot != 0 && OperandWidth.KnownWidth(operand) is 0)
                ctx.Edition.Error(DiagnosticArms.IntrinsicArgumentClass.FunctionSubstituteArgument2Zero, schema.NumberOf((int)firstArg2Slot),
                    IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.87.3 AR3"));
        }
    }
}
