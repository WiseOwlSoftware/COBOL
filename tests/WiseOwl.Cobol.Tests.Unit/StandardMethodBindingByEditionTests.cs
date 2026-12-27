// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Repository;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE STANDARD CLASS BASE'S NEW AND FACTORYOBJECT, INVOKED THROUGH A UNIVERSAL OBJECT REFERENCE, ARE RESOLVED BY THE EDITION OF
/// THE ELEMENT THAT CONTAINS THE INVOKE. COBOL-2002 binds a method by its name alone: "if a method with the
/// method-name specified in the invocation is defined in the class of the object, that method is bound" (§2002:9.3.5 GRL2.1), and
/// §2002:14.8.22.3 GR7b sets EC-OO-METHOD only when "the method is not found"; a pairing that breaks the §2002:14.7 conformance is
/// GR7c's EC-OO-UNIVERSAL "if checking for it is enabled". From COBOL-2014 a method is bound only when the invocation matches it
/// (§2014:9.3.6 item L2.1; §2023:9.3.6 GRL2.1), and no match is EC-OO-METHOD (§2023:9.3.6 GRL2.6). A run time that applied the
/// match at 2002 ended <c>INVOKE aFactoryObject "New" RETURNING typed</c> — the pattern of the NOTE under §2002:16.1.2.1 GR1 — in
/// EC-OO-METHOD. Each invocation here is made by a method of the edition (docs/manual/separately-compiled-units.md).
/// </summary>
public sealed class StandardMethodBindingByEditionTests
{
    private sealed class Thing(__FACTORY_BASE factory) : BASE
    {
        protected override __FACTORY_BASE __FactoryOfClass => factory;
    }

    private sealed class ThingFactory : __FACTORY_BASE
    {
        protected override BASE __Create() => new Thing(this);
    }

    private static ActivationDescription ObjectReference(ObjectReferenceKind kind, string? name = null, bool factory = false) => new()
    {
        Shape = ActivationShape.ObjectReference, Category = ActivationCategory.Object, ObjectKind = kind,
        ObjectName = name, Factory = factory, ObjectClasses = name is null ? null : [name], ObjectInterfaces = [],
    };

    /// <summary>A receiving item described with a user class P, which New's ACTIVE-CLASS item (its class: BASE, §2023:14.9.39.3 SR12 b) 2.)
    /// never matches by §2023:9.3.6 GRL3.6.</summary>
    private static readonly ActivationDescription TypedP = ObjectReference(ObjectReferenceKind.ObjectClass, "p");

    private static readonly ActivationDescription Universal = ObjectReference(ObjectReferenceKind.Universal);

    private static readonly ActivationDescription Numeric = new() { Shape = ActivationShape.Elementary, Category = ActivationCategory.Numeric };

    /// <summary>The identity of the standard class BASE, as a description folds it.</summary>
    private const string StandardBase = "wiseowl.cobol.runtime.base";

    private static void Checked(int edition, bool universal, bool method, Action body) => RunUnit.Run(_ =>
    {
        RunUnit.Current.Modules.PushMethod("TEST", "TESTER", edition);   // the element that contains the INVOKE
        RunUnit.Current.Exceptions.Clear();
        RunUnit.Current.Exceptions.SetChecking(CheckedCondition.OoUniversal, universal);
        RunUnit.Current.Exceptions.SetChecking(CheckedCondition.OoMethod, method);
        try { body(); }
        finally { RunUnit.Current.Modules.Pop(); RunUnit.Current.Exceptions.SetChecking(CheckedCondition.OoUniversal, false); RunUnit.Current.Exceptions.SetChecking(CheckedCondition.OoMethod, false); }
    });

    [Fact]
    public void In2002_NewThroughAUniversalReference_RunsIntoATypedReceivingItem_WhenCheckingIsOff()
    {
        Checked(2002, universal: false, method: true, () =>
        {
            var factory = new ThingFactory();
            var returning = new CobolInvokeArg(TypedP);
            factory.__CobolInvoke("NEW", "New", [], returning);
            var made = Assert.IsType<Thing>(returning.Value);   // §2002:16.1.1.1 GR1: "returns a reference to the created object"
            Assert.Same(factory, made.__FactoryObject());

            var factoryObject = new CobolInvokeArg(ObjectReference(ObjectReferenceKind.ObjectClass, "p", factory: true));
            made.__CobolInvoke("FACTORYOBJECT", "FactoryObject", [], factoryObject);
            Assert.Same(factory, factoryObject.Value);   // §2002:16.1.2.1 GR1
        });
    }

    [Theory]
    [InlineData(2014)]
    [InlineData(2023)]
    public void From2014_NewIntoATypedReceivingItemItDoesNotMatch_IsEcOoMethod(int edition)
    {
        Checked(edition, universal: false, method: true, () =>
        {
            var returning = new CobolInvokeArg(TypedP);
            var raised = Assert.Throws<CobolFatalException>(() => new ThingFactory().__CobolInvoke("NEW", "New", [], returning));
            Assert.Equal("EC-OO-METHOD", raised.EcName);
            Assert.Null(returning.Value);
        });
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AtEveryEdition_AUniversalReceivingItem_TakesTheNewObject(int edition)
    {
        Checked(edition, universal: true, method: true, () =>
        {
            var returning = new CobolInvokeArg(Universal);
            new ThingFactory().__CobolInvoke("NEW", "New", [], returning);
            Assert.IsType<Thing>(returning.Value);
        });
    }

    /// <summary>Both standard methods ask the ACTIVE-CLASS conformance before they run, at every edition: a receiving item described
    /// with BASE matches New (§2023:9.3.6 GRL3.6), and a universal invoking reference is a sending operand no typed item takes
    /// (§2023:14.8.3.3 rule 2 b) 4.; §2002:14.7.2.2 SR2d), so with checking on EC-OO-UNIVERSAL is set and nothing is delivered.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AtEveryEdition_BothStandardMethods_AskTheActiveClassConformanceBeforeTheyRun(int edition)
    {
        Checked(edition, universal: true, method: true, () =>
        {
            var factory = new ThingFactory();
            var newInto = new CobolInvokeArg(ObjectReference(ObjectReferenceKind.ObjectClass, StandardBase));
            Assert.Equal("EC-OO-UNIVERSAL", Assert.Throws<CobolFatalException>(() => factory.__CobolInvoke("NEW", "New", [], newInto)).EcName);
            Assert.Null(newInto.Value);

            var factoryInto = new CobolInvokeArg(ObjectReference(ObjectReferenceKind.ObjectClass, StandardBase, factory: true));
            Assert.Equal("EC-OO-UNIVERSAL",
                Assert.Throws<CobolFatalException>(() => factory.__New()!.__CobolInvoke("FACTORYOBJECT", "FactoryObject", [], factoryInto)).EcName);
            Assert.Null(factoryInto.Value);
        });
    }

    public static TheoryData<string, int, bool> NameBoundViolations => new()
    {
        { "§2002:14.7.1", 1, true },     // an argument opposite New's no formal parameter
        { "§2002:14.7.2", 0, false },    // no returning item opposite New's one
        { "§2002:14.7.2.2", 0, true },   // a numeric returning item opposite an object reference
    };

    [Theory]
    [MemberData(nameof(NameBoundViolations))]
    public void In2002_AConformanceViolation_IsEcOoUniversal_WhenChecked_AndStopsTheInvocationUnchecked(string rule, int arguments, bool returns)
    {
        CobolInvokeArg[] Args() => [.. Enumerable.Range(0, arguments).Select(_ => new CobolInvokeArg(Universal))];
        CobolInvokeArg? Returning() => returns ? new CobolInvokeArg(rule == "§2002:14.7.2.2" ? Numeric : Universal) : null;
        Checked(2002, universal: true, method: true, () =>
        {
            var raised = Assert.Throws<CobolFatalException>(() => new ThingFactory().__CobolInvoke("NEW", "New", Args(), Returning()));
            Assert.Equal("EC-OO-UNIVERSAL", raised.EcName);   // §2002:14.8.22.3 GR7c, not GR7b's EC-OO-METHOD
            Assert.Contains(rule, raised.Message);
        });
        Checked(2002, universal: false, method: true, () =>
        {
            var stopped = Assert.Throws<CobolImplementorFatalException>(() => new ThingFactory().__CobolInvoke("NEW", "New", Args(), Returning()));
            Assert.Contains(rule, stopped.Message);
        });
        // From 2014 the same invocation matches no method: EC-OO-METHOD (§2023:9.3.6 GRL2.6).
        Checked(2023, universal: true, method: true, () =>
            Assert.Equal("EC-OO-METHOD",
                Assert.Throws<CobolFatalException>(() => new ThingFactory().__CobolInvoke("NEW", "New", Args(), Returning())).EcName));
    }

    [Fact]
    public void In2002_ANameNoClassDefines_IsEcOoMethod_CitingTheByNameRule()
    {
        Checked(2002, universal: true, method: true, () =>
        {
            var raised = Assert.Throws<CobolFatalException>(() => new ThingFactory().__CobolInvoke("NOSUCH", "NoSuch", [], null));
            Assert.Equal("EC-OO-METHOD", raised.EcName);
            Assert.Contains("§2002:9.3.5 GRL2.2", raised.Message);
        });
    }

    /// <summary>A class as the compiler emits it: a generated type name, and the word its CLASS-ID paragraph declares (<see cref="CobolUnitAttribute"/>).</summary>
    [CobolUnit(RepositoryUnitKind.Class, "Cb-Thing", "Cb-Thing")]
    private sealed class CbThing : BASE;

    private sealed class __FACTORY_CbThing : __FACTORY_BASE
    {
        protected internal override Type? __InstanceClassType => typeof(CbThing);
    }

    /// <summary>The message names what the source holds: the declared class-name, and the method-name as the INVOKE writes it or as identifier-2 holds it
    /// (§2023:14.9.23.4 GR2a) without its padding; never the generated type or the folded dispatch key.</summary>
    [Fact]
    public void TheMessageOfAMissingMethod_NamesTheClassAndTheMethodAsWritten() => Checked(2023, universal: true, method: true, () =>
    {
        string written = "Do-Something   ", key = CobolObject.NormalizeMethodName(written);
        string ofObject = Assert.Throws<CobolFatalException>(() => new CbThing().__CobolInvoke(key, written, [], null)).Message;
        Assert.Contains("class 'Cb-Thing' implements no method named 'Do-Something'", ofObject);
        string ofFactory = Assert.Throws<CobolFatalException>(() => new __FACTORY_CbThing().__CobolInvoke(key, written, [], null)).Message;
        Assert.Contains("the factory object of class 'Cb-Thing' implements no method named 'Do-Something'", ofFactory);
    });
}
