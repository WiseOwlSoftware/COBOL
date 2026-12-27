// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ AN ACTIVE-CLASS RETURNING ITEM DELIVERED THROUGH A UNIVERSAL INVOCATION IS CHECKED AGAINST THE INVOCATION'S DESCRIPTION,
/// NOT AGAINST THE OBJECT RETURNED. ISO §2023:14.8.3.3 rule 2 b) 4. describes the sending operand of an
/// ACTIVE-CLASS item's SET by how the method was invoked — "any other object reference": "the sending operand has the same
/// description as that object reference" — and a universal INVOKE is invoked with a universal reference, so the sender is
/// universal and §2023:14.9.39.3 SR10 / SR12 / SR14 (closed lists of senders) admit it only into a universal receiving item. A run time that
/// admitted every ACTIVE-CLASS item and relied on the delivery's class narrowing as the only check would let a typed
/// receiving item take the object without the EC-OO-UNIVERSAL §2023:14.9.23.4 GR7c sets. The relation is one
/// (<see cref="ReturningConformance.ActiveClassReturningViolation"/>), asked by two kinds of activated method: every emitted
/// <c>__CobolInvoke</c> case whose returning item is ACTIVE-CLASS, and the standard class BASE's New and FactoryObject.
/// </summary>
public sealed class ActiveClassReturningUniversalSenderTests
{
    private static ActivationDescription Described(ObjectReferenceKind kind, string? name = null, bool factory = false,
        bool only = false, string[]? classes = null, string[]? interfaces = null) =>
        new()
        {
            Shape = ActivationShape.ObjectReference, Category = ActivationCategory.Object, ObjectKind = kind,
            ObjectName = kind is ObjectReferenceKind.ActiveClass ? null : name, Factory = factory, Only = only,
            ObjectClasses = classes ?? (name is null ? null : [name]), ObjectInterfaces = interfaces ?? [],
        };

    private static readonly ActivationDescription ActiveInP = Described(ObjectReferenceKind.ActiveClass, "P");

    [Fact]
    public void AUniversalReceivingItem_Conforms()
    {
        Assert.Null(ReturningConformance.ActiveClassReturningViolation(Described(ObjectReferenceKind.Universal), ActiveInP));
    }

    [Theory]
    [InlineData(ObjectReferenceKind.ObjectClass, "P", "SR12")]       // the receiving item's class is the sender's own class
    [InlineData(ObjectReferenceKind.Interface, "I", "SR10")]
    [InlineData(ObjectReferenceKind.ActiveClass, "P", "SR14")]
    public void ATypedReceivingItem_DoesNotConform_WhateverTheClasses(ObjectReferenceKind kind, string name, string rule)
    {
        var receiving = kind is ObjectReferenceKind.Interface
            ? Described(kind, name, classes: null, interfaces: ["I"])
            : Described(kind, name);
        string? why = ReturningConformance.ActiveClassReturningViolation(receiving, ActiveInP);
        Assert.NotNull(why);
        Assert.Contains("§2023:14.8.3.3 GR2b.4", why);
        Assert.Contains(rule, why);
    }

    [Fact]
    public void TheFactoryPhrases_AreNotWhatDecides()
    {
        // The sender is universal, so FACTORY presence (rule 2's last paragraph asks it of a class-name or ACTIVE-CLASS
        // sender only) changes neither verdict.
        var factoryActive = Described(ObjectReferenceKind.ActiveClass, "P", factory: true);
        Assert.Null(ReturningConformance.ActiveClassReturningViolation(
            Described(ObjectReferenceKind.Universal), factoryActive));
        Assert.NotNull(ReturningConformance.ActiveClassReturningViolation(
            Described(ObjectReferenceKind.ObjectClass, "P", factory: true), factoryActive));
    }

    [Fact]
    public void ARelationOfOtherPairs_IsSilent()
    {
        // Not ACTIVE-CLASS: rule 1 (the pair's own SET), ReturningViolation's.
        Assert.Null(ReturningConformance.ActiveClassReturningViolation(
            Described(ObjectReferenceKind.ObjectClass, "P"), Described(ObjectReferenceKind.ObjectClass, "P")));
        // Not an object reference on the receiving side: ReturningViolation reports the pair.
        Assert.Null(ReturningConformance.ActiveClassReturningViolation(
            new ActivationDescription { Shape = ActivationShape.Elementary, Category = ActivationCategory.Alphanumeric }, ActiveInP));
    }

    [Fact]
    public void TheCheck_IsRaisedOnlyWhenCheckingIsEnabledInBothTheMethodAndTheActivator()
    {
        var typed = Described(ObjectReferenceKind.ObjectClass, "P");
        RunUnit.Run(_ =>
        {
            RunUnit.Current.Exceptions.Clear();
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.OoUniversal, true);
            // The activated method's half is off: no exception condition exists (§2023:14.9.23.4 GR7c "both"), the
            // invocation proceeds, and the delivery's class narrowing is the floor.
            Assert.True(UniversalInvocation.Binds(null!, "INVOKE 'M'", false, [], new CobolInvokeArg(typed), [], ActiveInP));

            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.OoUniversal, false);
            Assert.True(UniversalInvocation.Binds(null!, "INVOKE 'M'", true, [], new CobolInvokeArg(typed), [], ActiveInP));

            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.OoUniversal, true);
            var raised = Assert.Throws<CobolFatalException>(
                () => UniversalInvocation.Binds(null!, "INVOKE 'M'", true, [], new CobolInvokeArg(typed), [], ActiveInP));
            Assert.Equal("EC-OO-UNIVERSAL", raised.EcName);
            Assert.True(UniversalInvocation.Binds(null!, "INVOKE 'M'", true, [], new CobolInvokeArg(Described(ObjectReferenceKind.Universal)), [], ActiveInP));
        });
    }

    // That the standard class's New and FactoryObject ask the check before they run, at every edition, is
    // StandardMethodBindingByEditionTests.AtEveryEdition_BothStandardMethods_AskTheActiveClassConformanceBeforeTheyRun.
}
