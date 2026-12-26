// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The words that the general formats of the intrinsic functions print among their arguments and that no lexer token spells, by
/// function and argument position. Each arrives as a bare name in the argument list, so the format is what tells a use of the word from
/// an operand: <c>TEST-NUMVAL-C(X ANYCASE)</c> writes the phrase of §2023:15.94.2, and <c>TEST-NUMVAL-C(ANYCASE)</c> writes the word as
/// argument-1. The words that are tokens (LEADING, LAST, NATIONAL) have a grammar rule of their own, <c>fnArgPhraseWord</c>.</summary>
public static class FunctionPhraseWords
{
    /// <summary>Whether the general format of <paramref name="function"/> prints <paramref name="word"/> (upper case) at the one-based
    /// argument <paramref name="position"/>, counted as the arguments are written.</summary>
    public static bool PrintsAt(IntrinsicFunction function, int position, string word) => function switch
    {
        // §2023:15.14.2 and §2023:15.50.2: ( argument-1 [ PHYSICAL ] )
        IntrinsicFunction.ByteLength or IntrinsicFunction.Length => position == 2 && word is "PHYSICAL",
        // §2023:15.19.2: ( argument-1 source-format destination-format )
        IntrinsicFunction.Convert => position >= 2 && word is ("HEX" or "NAT" or "ANUM" or "BYTE"),
        // §2023:15.37.2: ( argument-1 argument-2 [ LAST ] [ [ START AFTER ] argument-3 ] [ ANYCASE ] )
        IntrinsicFunction.FindString => position >= 3 && word is "ANYCASE",
        // §2023:15.57.2 and §2023:15.97.2: ( argument-1 [ LOCALE locale-name-1 ] )
        IntrinsicFunction.LowerCase or IntrinsicFunction.UpperCase => position == 2 && word is "LOCALE",
        // §2023:15.65.2: one of the five words, and no operand
        IntrinsicFunction.ModuleName => position == 1 && word is ("ACTIVATING" or "CURRENT" or "NESTED" or "STACK" or "TOP-LEVEL"),
        // §2023:15.68.2 and §2023:15.94.2: ( argument-1 [ LOCALE [ locale-name-1 ] | argument-2 ] [ ANYCASE ] )
        IntrinsicFunction.NumvalC or IntrinsicFunction.TestNumvalC => position >= 2 && word is ("LOCALE" or "ANYCASE"),
        // §2023:15.87.2: ( argument-1 { [ ANYCASE ] [ FIRST | LAST ] argument-2 argument-3 } … )
        IntrinsicFunction.Substitute => position >= 2 && word is "ANYCASE",
        _ => false,
    };
}
