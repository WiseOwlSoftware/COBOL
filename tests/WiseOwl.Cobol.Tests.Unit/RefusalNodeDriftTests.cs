using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A refusal must carry its diagnostic IN THE TYPE. A binder site that reports an error and then returns an ordinary <c>BoundNop</c>, one that returns it after a callee
/// merely TRUSTED to have reported, or a public constructor on the operand-level error nodes (<c>BoundExprError</c>,
/// <c>BoundOperandError</c>, <c>BoundBoolError</c>) lets a refusal be built with no
/// report at all: <c>STRING ALL "AB" … INTO X</c> (§2023:14.9.43.3 SR2), <c>INSPECT … FOR ALL 1</c> (§2023:14.9.22.3 SR3),
/// <c>B-AND SPACE</c> (§2023:8.8.2) and <c>SUM(T(ALL, ALL))</c> over a one-dimensional table (§2023:8.4.2.3.3 SR3) all
/// compile clean and abort the run unit.
/// <para>The shape: every refusal node is obtainable only through a factory that puts it on the
/// <see cref="EditionContext"/> refusal ledger, and <c>StatementBinder.BindStatement</c> fails the compile with
/// COBOL2362 when a statement bound a refusal and drew no error. This test pins that a refusal with
/// no error recorded fails the compile.</para></summary>
public sealed class RefusalNodeDriftTests
{
    /// <summary>The ledger's backstop, measured: a refusal bound with no error anywhere fails the compile, and an
    /// unbuilt shape does not (the funnel announces it as COBOL1756 instead).</summary>
    [Fact]
    public void Refused_WithNoErrorRecorded_FailsTheCompile_Unbuilt_DoesNot()
    {
        var refused = new EditionContext(EditionInfo.Of(2023));
        BoundFailure.Refused<BoundOperandError>(refused, "probe operand");
        Assert.Contains(refused.Diagnostics, d => d.Contains("COBOL2362", StringComparison.Ordinal));

        var condition = new EditionContext(EditionInfo.Of(2023));
        BoundFailure.Refused<BoundConditionError>(condition, "probe condition");
        Assert.Contains(condition.Diagnostics, d => d.Contains("COBOL2319", StringComparison.Ordinal));

        var unbuilt = new EditionContext(EditionInfo.Of(2023));
        BoundFailure.Unbuilt<BoundExprError>(unbuilt, "probe shape");
        Assert.Empty(unbuilt.Diagnostics);

        var reported = new EditionContext(EditionInfo.Of(2023));
        reported.Error("COBOL1757", "the rule the source broke");
        BoundFailure.Refused<BoundBoolError>(reported, "probe boolean");
        BoundRejected.Reported(reported);
        Assert.Single(reported.Diagnostics);
    }
}
