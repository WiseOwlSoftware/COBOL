// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>CONVERT (§2023:15.19.2): argument-1 and the source and destination formats, which select the type of the value.</summary>
internal sealed class ConvertBinder(BinderContext ctx, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    /// <summary>CONVERT (§2023:15.19) — data-representation conversion (2023). Argument-1 is followed BY POSITION by
    /// two keyword groups: source-format (ANY | ANUM | HEX | NAT) and destination-format (ANUM | NAT [HEX] |
    /// BYTE), each a bare-word argument (§2023:15.19.2; <see cref="IntrinsicArgumentBinder.KeywordWordOf"/> — ANY/ALPHANUMERIC/NATIONAL are
    /// reserved words, the rest §2023:8.10 context-sensitive words that arrive as bare names and stay legal as
    /// argument-1's own data-name). The operand binds ordinarily; the format words ride the node's
    /// <c>Convert*</c> init-properties. The argument/SR rules (§2023:15.19.3) are enforced here (COBOL1514); the
    /// result category (§2023:15.19.1) is National for a NAT destination, Alphanumeric otherwise.</summary>
    internal BoundExpr BindConvert(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        // §2023:15.19.2: ( argument-1 source-format destination-format ) — a POSITIONAL walk, not an order-free
        // harvest (FMT-15.19.2). Slot 0 is ALWAYS argument-1 and binds as an OPERAND: NAT /
        // ANUM / HEX / BYTE are §2023:8.10 CONTEXT-SENSITIVE words, reserved only inside CONVERT's own format
        // ("otherwise it is treated as a user-defined word"), so a data item NAMED one of them is legal as
        // argument-1 — a harvest would swallow it as a keyword (1504 "0 operand + 3 format
        // keyword(s) given") and, symmetrically, accept CONVERT(ANUM WS-A ANUM HEX) with the operand
        // mid-list. ANY/ALPHANUMERIC/NATIONAL stay §2023:8.9 reserved and can never be data-names, so only the
        // four context-sensitive words are affected.
        var operands = new List<BoundOperand>();
        var kws = new List<string>();
        foreach (var (a, at) in argCtxs.Select((a, at) => (a, at)))
        {
            using var _ = ctx.Edition.At(a);
            if (at == 0)
            {
                // Table 21 marks Type1 for CONVERT, but §2023:15.19.3/§2023:15.19.4 define NO argument rule and NO
                // returned value for a type-name (a type declaration has neither storage nor a value for any
                // source-format to read) — a standard-text inconsistency, recorded in CONFORMANCE.md.
                // Rejected with the reason named rather than "undefined data-name".
                if (arguments.TypeNameArgument(a) is { } td)
                {
                    ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, $"FUNCTION CONVERT: argument-1 names the type "
                        + $"declaration '{td.DisplayName}' — Table 21 lists a type-name here, but " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.19") + " "
                        + "defines no semantics for one (recorded as a standard-text inconsistency, "
                        + "CONFORMANCE.md); write a data item described with the type instead");
                    return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION CONVERT type argument");
                }
                operands.Add(arguments.BindArgOperand(a, sig));
                continue;
            }
            if (arguments.KeywordWordOf(a) is { } w && IsConvertFormatWord(w)) { kws.Add(w); continue; }
            ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: the arguments after argument-1 shall be the "
                + "source-format and destination-format keywords, in that order (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.2") + ")");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION CONVERT format");
        }
        if (operands.Count != 1 || kws.Count is < 2 or > 3)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, "FUNCTION CONVERT takes ( argument-1 source-format "
                + "destination-format ) (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.2") + $"); {operands.Count} operand + {kws.Count} format keyword(s) given");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION CONVERT arity");
        }

        using var formats = ctx.Edition.At(argCtxs[1]);   // the source-format, where the pair of keywords begins
        int src = kws[0] switch { "ANY" => 0, "ALPHANUMERIC" or "ANUM" => 1, "HEX" => 2, "NATIONAL" or "NAT" => 3, _ => -1 };
        int i = 1, dst; bool hex = false;
        dst = kws[i] switch { "BYTE" => 4, "ALPHANUMERIC" or "ANUM" => 1, "NATIONAL" or "NAT" => 3, _ => -1 };
        if (dst >= 0) i++;
        if (dst is 1 or 3 && i < kws.Count && kws[i] == "HEX") { hex = true; i++; }

        if (src < 0 || dst < 0 || i != kws.Count)
        {
            ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, $"FUNCTION CONVERT: '{string.Join(' ', kws)}' is not a valid "
                + "source-format destination-format pair (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.2") + " — ANY|ANUM|HEX|NAT then ANUM|NAT [HEX] | BYTE)");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION CONVERT");
        }
        // §2023:15.19.1's table: the destination-format keyword, which no argument writes, selects the result type.
        return tail.PhraseCall(sig, operands, ConvertFormatRules, dst == 3 ? PicCategory.National : PicCategory.Alphanumeric)
            with { ConvertSource = src, ConvertDest = dst, ConvertDestHex = hex };

        // The §2023:15.19.3 rules that read the screened operands and the format keywords.
        void ConvertFormatRules()
        {
            // SR3 — source shall differ from destination (only ANUM→ANUM / NAT→NAT with no HEX collide, §2023:15.19.3).
            if ((src == 1 && dst == 1 && !hex) || (src == 3 && dst == 3 && !hex))
                ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: the source-format and destination-format are the "
                    + "same (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR3") + ")");
            // SR8 — an ANY source requires an ANUM HEX or NAT HEX destination.
            if (src == 0 && !(hex && dst is 1 or 3))
                ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: a source-format of ANY requires a destination of "
                    + "ANUM HEX or NAT HEX (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR8") + ")");
            // SR9 — a BYTE destination requires a HEX source.
            if (dst == 4 && src != 2)
                ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: a destination-format of BYTE requires a "
                    + "source-format of HEX (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR9") + ")");
            // SR1 — argument-1 shall not be zero length. This arm is the COMPILE-TIME catch for the one shape
            // knowable here (an empty literal — ISO 8.5.4's shape 8); the RUNTIME twin at the top of
            // CobolIntrinsics.Convert screens the other 8.5.4 zero-length shapes (a DYNAMIC LENGTH item at
            // length 0, a zero-occurrence ODO group, …) with EC-ARGUMENT-FUNCTION (AR-15.19.3-1).
            using var argument = ctx.Edition.On(operands[0]);
            if (operands[0] is BoundStringLiteral { IsZeroLength: true })
                ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: argument-1 is of zero length (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR1") + ")");

            // §2023:15.19.3 AR4/r5/r6/r7 — the source-format keys what argument-1's STORAGE must hold, and the static
            // half of each rule is its REPRESENTATION (OperandUsage.StaticUsageOf — the keyword-dependent
            // axis the ordinal ArgSchema cannot express; the catalog row's ArgumentRule.Unscreened records the disposition).
            // r4 names the axis outright ("a valid string of hexadecimal digits of display or national usage");
            // r5 wants "a valid string of characters from the program's alphanumeric coded character set", and its
            // NOTE ("distinct from simply requiring the string to be of class alphanumeric") cuts by representation,
            // not class — a numeric or edited DISPLAY item qualifies, a COMP or national item does not; r6 wants
            // national characters. The VALUE halves (r4's digit validity, r5/r6 membership of the coded set) are
            // the runtime screens' territory (the hex-digit screen, the Annex A.1 item-33 total correspondence), except
            // r4 over a LITERAL, whose characters are known here (below); shapes with no static representation pass to runtime.
            if (OperandUsage.StaticUsageOf(operands[0]) is { } u)
            {
                if (src == 1 && u is not Usage.Display)
                    ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: an ANUM source-format reads argument-1 as "
                        + $"a string of characters from the alphanumeric coded character set, which usage {UsageFamilies.UsageWord(u)} does "
                        + "not hold (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR5") + ")");
                if (src == 3 && u is not Usage.National)
                    ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: a NAT source-format reads argument-1 as a "
                        + $"string of national characters, which usage {UsageFamilies.UsageWord(u)} does not hold (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR6") + ")");
                if (src == 2 && u is not (Usage.Display or Usage.National))
                    ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: a HEX source-format takes argument-1 of "
                        + $"display or national usage, not {UsageFamilies.UsageWord(u)} (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR4") + ")");
                // r7 — ANY takes any usage EXCEPT the address-holding ones; "it is not necessary for the contents
                // to be valid according to the usage", so this exclusion is the ONLY screen on an ANY source.
                // ClassOfCategory cannot express it (the pointer/program-pointer collapse), which is why the
                // predicate reads Usage. MESSAGE-TAG is the sixth member the rule names (omitting it would let
                // `CONVERT(T ANY ANUM HEX)` over a tag compile and abort at run time).
                if (src == 0 && u is Usage.Index or Usage.ObjectReference or Usage.Pointer or Usage.ProgramPointer
                        or Usage.FunctionPointer or Usage.MessageTag)
                    ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: an ANY source-format argument-1 shall not "
                        + "be of usage index, message-tag, object reference, pointer, function-pointer or "
                        + "program-pointer (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR7") + ")");
            }

            // §2023:15.19.3 AR4's value half over a literal HEX source (§2023:4.2.2: the violation is visible at compile time),
            // by the one rule the run time applies. A zero-length literal is AR1's, reported above.
            string? hexCharacters = operands[0] switch
            {
                BoundStringLiteral { Value.Length: > 0 } text => text.Value,
                BoundNumericLiteral { FunctionValue: false } number => number.Image,
                _ => null,
            };
            if (src == 2 && hexCharacters is not null && CobolIntrinsics.ConvertHexSourceViolation(hexCharacters) is { } badHex)
                ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, $"FUNCTION CONVERT: the HEX source {badHex} ("
                    + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR4") + "; §2023:4.2.2 — a literal violation is flagged at compile time)");

            // §2023:15.19.3 AR7 — a source-format of ANY takes the operand's RAW storage bits regardless of usage. The
            // node carries the WRITTEN source; the RENDERER's storage channel (IntrinsicRenderer.StorageArg)
            // delivers the bytes per the operand's own representation (no bind-time ANY→NAT remap exists).
        }
    }

    /// <summary>The §2023:15.19.2 CONVERT format words (reserved within the argument list, like TRIM's LEADING/TRAILING).</summary>
    private static bool IsConvertFormatWord(string w) =>
        WiseOwl.Cobol.Runtime.CobolNames.UpperFold(w) is "ANY" or "ALPHANUMERIC" or "ANUM" or "HEX" or "NATIONAL" or "NAT" or "BYTE";
}
