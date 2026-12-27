// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A RUN-TIME MESSAGE OF A COBOL-85 RUN CITES THE 1985 TEXT.
///
/// <para><b>The rule.</b> A breach the run time reports at COBOL-85 (an intrinsic argument outside its rule, a reference
/// modification out of range) names the rule of ANSI X3.23-1985 or of its 1989 intrinsic-function amendment that was broken
/// (§1989:A.2.14.3 AR1 for FACTORIAL, §1985:IV.4.3.8.4.4 GR4 for a reference modification), never a COBOL-2023 clause the
/// program's edition does not have. <c>ExceptionEngine.EditionRule</c> is the one place a run-time message chooses between the two
/// by the executing element's edition.</para>
///
/// <para><b>The failure guarded against.</b> Every breach has one answer at 85 (termination); a message that says
/// <c>FACTORIAL argument -4 violates §2023:15.36.3 AR1</c> or a zero-length reference modification that prints
/// <c>EC-BOUND-REF-MOD (fatal): ... (ISO §2023:8.4.3.3.4 GR5c)</c> cites an exception-name and a clause COBOL-85 lacks.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RuntimeMessageEditionDriftTests
{
    [Fact]
    public void AtCobol85_ARunTimeMessageCitesThe1985Rule()
    {
        var e = new ExceptionEngine(new ModuleStack { Running = new ActivationContext(null, Edition: 85, 0, false) });
        Assert.Equal("§1989:A.2.14.3 AR1", e.EditionRule("§1989:A.2.14.3 AR1", "§2023:15.36.3 AR1"));
        var x = Assert.Throws<CobolImplementorFatalException>(() => e.RefModViolation("reference modification (1:0) out of range"));
        Assert.DoesNotContain("EC-BOUND-REF-MOD", x.Message);
        var later = new ExceptionEngine(new ModuleStack());
        Assert.Equal("ISO §2023:15.84.3 AR2", later.EditionRule("§1989:A.2.40.3 AR2", "ISO §2023:15.84.3 AR2"));
        // Checking off: the stop names the condition in its text only, and raises none.
        Assert.Contains("EC-BOUND-REF-MOD", Assert.Throws<CobolImplementorFatalException>(() => later.RefModViolation("x")).Message);
        later.SetChecking(CheckedCondition.BoundRefMod, true);
        Assert.Equal("EC-BOUND-REF-MOD", Assert.Throws<CobolFatalException>(() => later.RefModViolation("x")).EcName);
    }
}
