// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The *-ARG-OMITTED rule is ONE rule written three times, keyed to the kind of the activated
/// element that owns the formal (ISO §2023:14.9.4.4 GR12 program, §2023:8.4.3.2.4 GR8 function, §2023:14.9.23.4 GR10 method).
/// Three tables have to agree for a reference to raise the RIGHT name under the RIGHT flag: the binder
/// queries EC-PROGRAM-ARG-OMITTED for every referencing statement (not only a CALL), a function's carrier raises the
/// FUNCTION name, and a method has a raise site. These facts pin them:
/// <list type="bullet">
/// <item>every <see cref="SourceElementKind"/> maps to an <see cref="ActivatedElementKind"/> (a sixth source-element
/// kind is a failure here, not a silently unchecked element);</item>
/// <item>the guard raises exactly <see cref="OmittedFormal.ConditionName"/> for its kind, armed by exactly the flag
/// <see cref="EcCheckingEmitter"/> sets for that name — the name the binder's per-statement query enables;</item>
/// <item>a PRESENT argument never raises, and checking off never raises (§2023:14.6.13.1.1).</item>
/// </list>
/// </summary>
public sealed class OmittedFormalGuardDriftTests
{
    [Fact]
    public void EverySourceElementKind_HasAnActivatedElementKind()
    {
        foreach (SourceElementKind k in Enum.GetValues<SourceElementKind>())
            _ = OmittedArgumentBinder.ElementKindOf(k);   // throws for an unmapped kind
        Assert.Equal(ActivatedElementKind.Method, OmittedArgumentBinder.ElementKindOf(SourceElementKind.MethodDefinition));
        Assert.Equal(ActivatedElementKind.Function, OmittedArgumentBinder.ElementKindOf(SourceElementKind.FunctionDefinition));
        Assert.Equal(ActivatedElementKind.Program, OmittedArgumentBinder.ElementKindOf(SourceElementKind.Program));
    }

    [Theory]
    [InlineData(ActivatedElementKind.Program, "EC-PROGRAM-ARG-OMITTED")]
    [InlineData(ActivatedElementKind.Function, "EC-FUNCTION-ARG-OMITTED")]
    [InlineData(ActivatedElementKind.Method, "EC-OO-ARG-OMITTED")]
    public void Guard_RaisesItsKindsName_UnderTheEmittersFlag(ActivatedElementKind kind, string expected)
    {
        string name = OmittedFormal.ConditionName(kind);
        Assert.Equal(expected, name);
        Assert.True(ExceptionCatalog.TryGet(name, out var info) && info.Fatality is not EcFatality.Nonfatal,
            $"{name} is Table 13 Fatal");
        Assert.True(info.Gate is not null && EcCheckingEmitter.Gates.Contains(info), $"no statement guard sets {name}: a TURN could never arm the raise");

        var exc = RunUnit.Current.Exceptions;
        var saved = exc.PushAllCheckingOff();
        try
        {
            string storage = "ABCD";
            // Checking off: the guard hands the storage back untouched and records nothing.
            Assert.Equal("ABCD", OmittedFormal.Ref(ref storage, omitted: true, kind, "X"));

            exc.SetChecking(info.Gate!.Value, true);
            // A PRESENT argument never raises, checking on or off.
            Assert.Equal("ABCD", OmittedFormal.Ref(ref storage, omitted: false, kind, "X"));
            Assert.Same(exc, OmittedFormal.Carrier(exc, omitted: false, kind, "X"));

            var fatal = Assert.Throws<CobolFatalException>(() => OmittedFormal.Ref(ref storage, omitted: true, kind, "X"));
            Assert.Equal(name, fatal.EcName);
            fatal = Assert.Throws<CobolFatalException>(() => OmittedFormal.Carrier(exc, omitted: true, kind, "X"));
            Assert.Equal(name, fatal.EcName);
        }
        finally
        {
            exc.RestoreChecking(saved);
        }
    }
}
