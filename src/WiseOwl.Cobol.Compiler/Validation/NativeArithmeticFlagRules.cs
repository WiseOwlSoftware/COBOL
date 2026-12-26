// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Preprocessor;
using static WiseOwl.Cobol.Compiler.Binding.NativeArithmeticOperations;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>The <c>&gt;&gt;FLAG-NATIVE-ARITHMETIC</c> rules (§2002:7.2.12), asked by <see cref="FlagConformancePass"/> at each arithmetic
/// operation. Which operation uses native arithmetic is <see cref="NativeArithmeticOperations"/>' one rule (§2002:8.8.1.3).</summary>
internal sealed class NativeArithmeticFlagRules(FlagContext flags)
{
    // ── FLAG-NATIVE-ARITHMETIC (§2002:7.2.12.3 GR1–GR4). "If standard arithmetic has been specified or implied for the
    //    source unit and ON is explicitly or implicitly specified, flagging is enabled for any operation that uses or has the
    //    potential to use native arithmetic" (GR2); "If native arithmetic is in effect, no flagging … occurs" (GR4). Under
    //    standard arithmetic an operation uses native arithmetic when an operand is described with usage binary-char,
    //    binary-short, binary-long, binary-double, float-short, float-long or float-extended (§2002:8.8.1.3). The
    //    operations are the arithmetic statements (§2002:14.6.6), an arithmetic expression anywhere else, and the report
    //    SUM clause (§2002:8.8.1.1 lists the same three). ──
    public void CheckOperation(ParserRuleContext operation, int line)
    {
        if (!flags.IsOnAt(line, FlagOption.FlagNativeArithmeticOperation) || !StandardArithmeticInEffect()) return;
        // The items an ADD or SUBTRACT CORRESPONDING adds are operands of it without being written in it (§2002:14.6.5).
        if (UsesNativeArithmetic(operation, flags.Resolved)
            || flags.Resolved.PairsOf(operation).Any(pair => pair.Sending is BoundFieldOperand { Place.Item: var sending } && PairUsesNativeArithmetic(sending, pair.Receiving.Item)))
            flags.Flag(FlagOption.FlagNativeArithmeticOperation, line, "the arithmetic operation with an operand that uses native arithmetic");
    }

    /// <summary>Whether the unit — or the method — has standard arithmetic specified: its effective OPTIONS paragraph names
    /// ARITHMETIC IS STANDARD; absent or NATIVE is native arithmetic in effect (§2002:8.8.1.2), and the 2014 modes
    /// STANDARD-BINARY / STANDARD-DECIMAL use no native arithmetic (§2014:7.3.13.3 GR2).</summary>
    private bool StandardArithmeticInEffect() => flags.Procedure?.Options.Arithmetic == ArithmeticMode.Standard;

    /// <summary>An arithmetic expression that is not part of one of the flagged operations (a condition's, a subscript's, a
    /// function argument's …) is an arithmetic operation of its own when it is an <see cref="IsOperation"/>; only the
    /// OUTERMOST is asked, its operands including every nested one.
    /// <para>A numeric or integer intrinsic function (§2002:15.3.1) is an arithmetic operation whose operands are its
    /// arithmetic arguments; asked when it is not inside another flagged operation.</para></summary>
    public void CheckOwnOperation(ParserRuleContext operation)
    {
        if (flags.IsOnAt(operation.Start.Line, FlagOption.FlagNativeArithmeticOperation) && IsOwnOperation(operation, flags.Resolved))
            CheckOperation(operation, operation.Start.Line);
    }
}
