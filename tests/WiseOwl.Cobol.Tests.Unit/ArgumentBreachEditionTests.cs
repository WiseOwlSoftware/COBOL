// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONE ANSWER TO AN INTRINSIC ARGUMENT THAT BREAKS ITS FUNCTION'S ARGUMENT RULES, DECIDED BY THE ACTIVATION'S EDITION.
///
///
/// <para><b>The rule.</b> At COBOL-85 a function reference whose arguments "do not have values that comply with the specified
/// constraints" has an undefined returned value (§1989:A.2.2 p3), and the Correction Amendment's clarification "allows an
/// implementation of amended third Standard COBOL to terminate processing" (§1993:p.B-46); from COBOL-2002 the breach is
/// EC-ARGUMENT-FUNCTION (§2002:15.2 AR13, §2014:15.3 AR13, §2023:15.3 AR14). <c>ArgumentExceptions.ArgumentError</c> and its two
/// text twins are the one place that answer lives: at 85 every breach terminates the run unit, after it the condition is
/// raised when checking is enabled and the documented default returned when it is not.</para>
///
/// <para><b>What went wrong.</b> kb/Work PB5889 made an undecided integer argument that is not an integer terminate at 85, through
/// a flag the emitter compiled into each check, while every other value check (a negative FACTORIAL argument, a zero MOD divisor,
/// a date out of range) still returned 0 at 85 and the run went on: one rule, two answers. The edition is now the activation's
/// (<c>ICobolProgram.Edition</c>, installed by <c>ProgramTable</c>), read only by the raise site, so no check
/// can carry an answer of its own.</para>
/// </summary>
public sealed class ArgumentBreachEditionTests
{
    [Fact]
    public void AtCobol85_EveryBreachTerminatesTheRunUnit_WithItsMessage()
    {
        var e = new ExceptionEngine(new ModuleStack { Running = new ActivationContext(null, Edition: 85, 0, false) });
        Action[] breaches =
        [
            () => e.Arguments.ArgumentError("FACTORIAL argument -4"),
            () => e.Arguments.ArgumentErrorZeroLength("REVERSE argument"),
            () => e.Arguments.ArgumentErrorSpaces("CHAR argument 0", 1),
        ];
        foreach (var breach in breaches)
        {
            var x = Assert.Throws<CobolImplementorFatalException>(breach);
            Assert.Contains("§1989:A.2.2 p3", x.Message);
            Assert.Contains("§1993:p.B-46", x.Message);
        }
        // Checking state is not the 1985 answer: a TURN cannot exist at 85, and the answer is the same with the flag set.
        e.SetChecking(CheckedCondition.ArgumentFunction, true);
        Assert.Throws<CobolImplementorFatalException>(() => e.Arguments.ArgumentError("FACTORIAL argument -4"));
    }

    [Fact]
    public void From2002_AnUncheckedBreachReturnsTheDocumentedDefault()
    {
        var e = new ExceptionEngine(new ModuleStack());
        Assert.False(e.IsCobol85);
        Assert.Equal(0, e.Arguments.ArgumentError("FACTORIAL argument -4"));
        Assert.Equal(ArgumentSubstitute.ZeroLength, e.Arguments.ArgumentErrorZeroLength("REVERSE argument"));
        Assert.Equal(ArgumentSubstitute.Spaces(1), e.Arguments.ArgumentErrorSpaces("CHAR argument 0", 1));
    }

    [Fact]
    public void From2002_ACheckedBreachRaisesEcArgumentFunction()
    {
        var e = new ExceptionEngine(new ModuleStack());
        e.SetChecking(CheckedCondition.ArgumentFunction, true);
        var x = Assert.Throws<CobolFatalException>(() => e.Arguments.ArgumentError("FACTORIAL argument -4"));
        Assert.Equal("EC-ARGUMENT-FUNCTION", x.EcName);
    }
}
