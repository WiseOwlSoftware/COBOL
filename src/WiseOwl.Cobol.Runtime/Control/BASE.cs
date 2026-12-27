// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Control;

// The type names are a WIRE contract. The compiler emits a COBOL class-name as its sanitized, uppercased
// spelling (ObjectRefDescriptor.Class) and a factory object's type as that name behind the prefix "__FACTORY_"
// (NamingConvention.FactoryClassName). Naming the standard class's implementation BASE / __FACTORY_BASE is what lets
// `CLASS-ID. C INHERITS FROM BASE`, `USAGE OBJECT REFERENCE BASE` and `FACTORY OF BASE` name these types with no
// special case in the emitter. Emitted code lives in the global namespace and imports WiseOwl.Cobol.Runtime, so a
// compilation group that defines its own class BASE shadows these (a global-namespace type wins over a using-
// imported one): the same precedence the symbol table's class names (ObjectClassNames) give a group definition over the standard class.
//
// BASE AND __FACTORY_BASE are concrete, AND __FACTORY_BASE has the SAME __Instance singleton every generated
// FACTORY has. §2023:16.2.1.2 GR1 makes New on BASE's own factory create "an object" (an instance of
// BASE itself) so `INVOKE BASE "NEW"` and `SET f TO FACTORY OF BASE` are legal source, and the emitter reaches them
// as `__FACTORY_BASE.__Instance`, exactly as it reaches `__FACTORY_CLS.__Instance` for any class: one shape for every
// factory, so no emit site has a BASE arm. A generated factory that inherits this one hides the accessor with `new`.
#pragma warning disable CA1707 // the underscore is the emitted factory-type convention, not a style choice

/// <summary>§2023:16.2's BaseInterface, the object interface of the standard class BASE: <see cref="BASE"/> implements it, and so
/// may a class of the compilation, whose FactoryObject method then takes the member's name.</summary>
[GeneratedCodeCallable]
public interface IBaseInterface
{
    /// <summary>The method prototype FactoryObject. Its returning item, an object reference FACTORY OF ACTIVE-CLASS, crosses as the
    /// universal object type.</summary>
    [GeneratedCodeCallable]
    CobolObject? __FactoryObject();
}

/// <summary>§2023:16.2's BaseFactoryInterface, the factory interface of the standard class BASE: <see cref="__FACTORY_BASE"/>
/// implements it, and so may the factory object of a class of the compilation.</summary>
[GeneratedCodeCallable]
public interface IBaseFactoryInterface
{
    /// <summary>The method prototype New. Its returning item, an object reference ACTIVE-CLASS, crosses as the universal object
    /// type.</summary>
    [GeneratedCodeCallable]
    CobolObject? __New();
}

/// <summary>
/// The OBJECT half of the standard class BASE, ISO/IEC 1989:2023 §2023:16.1: "A standard class BASE shall be provided
/// by the implementation. It may be used as the root of a class hierarchy to provide standard object life-cycle
/// function." Its §2023:16.2 object interface, BaseInterface, is the one instance method FactoryObject. Every class that
/// INHERITS FROM BASE (directly or through a superclass) derives from this type; a class that does not derives from
/// <see cref="CobolObject"/> directly, and has neither New nor FactoryObject (§2023:16.1: "This use is not required").
/// §2023:16.2's NOTE ("The standard class BASE need not be implemented in COBOL") is what this class is.
/// </summary>
[GeneratedCodeCallable]
public class BASE : CobolObject, IBaseInterface
{
    /// <summary>The parameterless constructor generated code calls.</summary>
    [GeneratedCodeCallable]
    public BASE() { }

    /// <summary>The factory object of this object's runtime class (§2023:16.2.2.2 GR1: FactoryObject "determines the
    /// class of the object"). Every emitted BASE-derived class overrides it with its own factory singleton, so the
    /// most-derived override is the runtime class's factory; a plain BASE object (created by New on BASE's own
    /// factory) is of class BASE.</summary>
    [GeneratedCodeCallable]
    protected virtual __FACTORY_BASE __FactoryOfClass => __FACTORY_BASE.__Instance;

    /// <summary>§2023:9.3.6 match rule 3 d) 5.: the FACTORY type of a plain BASE object's class.</summary>
    [GeneratedCodeCallable]
    protected internal override Type? __FactoryClassType => typeof(__FACTORY_BASE);

    /// <summary>FactoryObject (§2023:16.2.2.2 GR1): "When invoked on an instance object, the FactoryObject method
    /// determines the class of the object and returns a reference to the factory object associated with that
    /// class." Virtual, because BaseInterface's method is not FINAL, a COBOL subclass may override it
    /// (<c>METHOD-ID. FactoryObject OVERRIDE.</c>), and its emitted C# member then overrides this one by name. The name
    /// is one no class-name spells, so a class named FactoryObject can declare that override.</summary>
    [GeneratedCodeCallable]
    public virtual CobolObject? __FactoryObject() => __SUPER_44_WISEOWL_u002E_COBOL_u002E_RUNTIME_u002E_BASE___FactoryObject();

    /// <summary>FactoryObject's body under its SUPER target name (the compiler's <c>NamingConvention.SuperTargetName</c> of BASE and
    /// <see cref="__FactoryObject"/>), NON-virtual: a SUPER that selects BASE's FactoryObject where a class's derivation reaches an
    /// override of it first (multiple inheritance, §2023:8.4.3.8.4 GR3/GR4) runs this, as it runs any published class's target
    /// (the SUPER contract).</summary>
    [GeneratedCodeCallable]
    public CobolObject? __SUPER_44_WISEOWL_u002E_COBOL_u002E_RUNTIME_u002E_BASE___FactoryObject() => __FactoryOfClass;

    /// <summary>The universal-receiver dispatch (§2023:14.9.23.3 SR6/SR7) for BaseInterface: an emitted class's
    /// switch falls through <c>default:</c> to here for a method no COBOL class of the hierarchy declares.</summary>
    /// <param name="name">The method-name folded to its one spelling, which the dispatch compares.</param>
    /// <param name="written">The method-name as the statement gives it, for the messages.</param>
    /// <param name="args">The arguments in the order of the USING phrase; empty when there is none.</param>
    /// <param name="returning">The RETURNING item, or null when the phrase is absent.</param>
    [GeneratedCodeCallable]
    public override void __CobolInvoke(string name, string written, CobolInvokeArg[] args, CobolInvokeArg? returning)
    {
        if (CobolNames.Same(name, "FACTORYOBJECT")   // the normalized key is the Annex C fold
            && UniversalInvocation.Binds(this, "INVOKE 'FactoryObject'", enabledInMethod: true, args, returning, [],
                StandardMethodCrossing.FactoryObjectReturning))
        {
            returning!.Value = __FactoryObject();
            return;
        }
        base.__CobolInvoke(name, written, args, returning);
    }
}

/// <summary>
/// The FACTORY half of the standard class BASE: the factory object of every BASE-derived class derives from this
/// type, and its §2023:16.2 factory interface, BaseFactoryInterface, is the one factory method New, "a factory method
/// that provides a standard mechanism for creating instance objects of a class" (§2023:16.2.1.1). §2023:9.3.14.3: "An
/// instance object is created as the result of the NEW method being invoked on a factory object."
/// </summary>
[GeneratedCodeCallable]
public class __FACTORY_BASE : CobolObject, IBaseFactoryInterface
{
    /// <summary>The parameterless constructor generated code calls.</summary>
    [GeneratedCodeCallable]
    public __FACTORY_BASE() { }

    /// <summary>The factory object of the standard class BASE in the CURRENT run unit, created on first reference
    /// (§2023:9.3.14.2: "A factory object is created before it is first referenced by a run unit"), the same accessor,
    /// by the same name and through the same <see cref="RunUnit.FactoryObject{T}"/>, every generated factory
    /// emits for its own class.</summary>
    [GeneratedCodeCallable]
    public static __FACTORY_BASE __Instance => RunUnit.Current.FactoryObject<__FACTORY_BASE>();

    /// <summary>§2023:9.3.6 match rule 3 d) 4.: the instance type of the class this factory belongs to, BASE itself.</summary>
    [GeneratedCodeCallable]
    protected internal override Type? __InstanceClassType => typeof(BASE);

    /// <summary>Allocate and initialize one instance of this factory's class: §2023:16.2.1.2 GR1's "allocates storage
    /// for an object, initializes its instance data in accordance with 14.6.2.4". Every emitted BASE-derived factory
    /// overrides it covariantly with <c>new C()</c> (the generated constructor is the initialization),
    /// so New invoked on a subclass's factory (or through SELF in an inherited factory method) creates the
    /// runtime factory's class. BASE's own factory creates a plain BASE.</summary>
    [GeneratedCodeCallable]
    protected virtual BASE __Create() => new BASE();

    /// <summary>New (§2023:16.2.1.2): create an object through <see cref="__Create"/>, or, GR2, "If resources needed to
    /// create a new object are not available, the returned object reference is set to NULL, and the EC-OO-RESOURCE
    /// exception condition is set to exist and is propagated back to the runtime element that invoked the New
    /// method". An allocation failure is the one resource a managed object's creation can lack; the condition
    /// raises through the ordinary fatal path when checking for it is enabled (<see
    /// cref="CheckedCondition.OoResource"/>), and otherwise NULL is returned. Every New form reaches it (the
    /// class-name, FACTORY OF, SELF/SUPER and universal forms), and the emitted delivery narrows the result to the
    /// receiving item's type: a cast the binder's §2023:14.8.3.3 conformance check has already proved safe.
    /// <para>Virtual, because §2023:16.2 does not declare New FINAL: a BASE subclass may write <c>METHOD-ID. NEW
    /// OVERRIDE.</c> (§2023:11.7.3 SR3), whose emitted member overrides this one, and <c>INVOKE SUPER
    /// "NEW"</c> inside it reaches this body (a base call through its class's SUPER entry). Its result type is the universal object type
    /// because that is how §2023:16.2's returning item (<c>object reference active-class</c>) crosses the method ABI
    /// (an ACTIVE-CLASS item crosses as the universal type, OoSignatureNodes.FormalCrossingType), so a COBOL override's
    /// emitted signature is this one.</para></summary>
    [GeneratedCodeCallable]
    public virtual CobolObject? __New() => __SUPER_44_WISEOWL_u002E_COBOL_u002E_RUNTIME_u002E_BASE___New();

    /// <summary>New's body under its SUPER target name (the compiler's <c>NamingConvention.SuperTargetName</c> of BASE and
    /// <see cref="__New"/>), NON-virtual: a SUPER that selects BASE's New where a class's derivation reaches a NEW OVERRIDE first
    /// (multiple inheritance, §2023:8.4.3.8.4 GR3/GR4) runs this (the SUPER
    /// contract).</summary>
    [GeneratedCodeCallable]
    public CobolObject? __SUPER_44_WISEOWL_u002E_COBOL_u002E_RUNTIME_u002E_BASE___New()
    {
        try
        {
            return __Create();
        }
        catch (OutOfMemoryException)
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.OoResource,
                $"New: the resources needed to create an object by {ClassOf(this)} are not "
                + "available (ISO §2023:16.2.1.2 GR2)");
            return null;
        }
    }

    /// <summary>The universal-receiver dispatch for BaseFactoryInterface: a factory object held in a
    /// universal reference, <c>INVOKE u "New" RETURNING r</c>.</summary>
    /// <param name="name">The method-name folded to its one spelling, which the dispatch compares.</param>
    /// <param name="written">The method-name as the statement gives it, for the messages.</param>
    /// <param name="args">The arguments in the order of the USING phrase; empty when there is none.</param>
    /// <param name="returning">The RETURNING item, or null when the phrase is absent.</param>
    [GeneratedCodeCallable]
    public override void __CobolInvoke(string name, string written, CobolInvokeArg[] args, CobolInvokeArg? returning)
    {
        if (CobolNames.Same(name, "NEW")   // the normalized key is the Annex C fold
            && UniversalInvocation.Binds(this, "INVOKE 'New'", enabledInMethod: true, args, returning, [], StandardMethodCrossing.NewReturning))
        {
            returning!.Value = __New();
            return;
        }
        base.__CobolInvoke(name, written, args, returning);
    }
}

/// <summary>The returning items of BASE's two methods (ISO §2023:16.2), as a universal invocation is asked about them
/// (<see cref="UniversalInvocation.Binds"/>): both take no parameter and return an object reference described ACTIVE-CLASS, whose class is "the class containing the data item"
/// (§2023:14.9.39.3 SR12 b) 2.), here the standard class BASE. So from COBOL-2014 New and FactoryObject match an invocation with no argument and a universal
/// receiving item, one described with BASE (FACTORY OF BASE for FactoryObject) or an ACTIVE-CLASS one of the same FACTORY presence (SR14 a)), and only the
/// universal one conforms (§2023:14.8.3.3 rule 2 b) 4.), as the NOTE of §2023:16.2.2 states of FactoryObject. A COBOL-2002 invocation binds
/// either by its name (§2002:9.3.5). The standard class has no source that disables checking for EC-OO-UNIVERSAL, so the activator's half decides.</summary>
internal static class StandardMethodCrossing
{
    /// <summary>What the identity of the standard class and of its interfaces begins with and no program's does
    /// (<c>OoStandardClasses.ReservedIdentityPrefix</c>).</summary>
    private const string Identity = "WiseOwl.Cobol.Runtime.";

    /// <summary>The standard class BASE as an ACTIVE-CLASS description's class facts: §2023:16.1 gives it no superclass, and its
    /// objects implement BaseInterface, its factory object BaseFactoryInterface (§2023:16.2), as the compiler's own symbol for BASE
    /// (<c>OoStandardClasses.BuildBase</c>) says.</summary>
    private static readonly string[] BaseClass = [CobolNames.Fold(Identity + "BASE")];

    /// <summary>§2023:16.2 BaseFactoryInterface's New: <c>01 outObject usage object reference active-class.</c></summary>
    public static readonly ActivationDescription NewReturning = ActiveClass(factory: false);

    /// <summary>§2023:16.2 BaseInterface's FactoryObject: <c>01 outFactory usage object reference factory of
    /// active-class.</c>, FACTORY, so SR12 b) 3. and SR14 a) ask a FACTORY receiving item.</summary>
    public static readonly ActivationDescription FactoryObjectReturning = ActiveClass(factory: true);

    private static ActivationDescription ActiveClass(bool factory) => new()
    {
        Shape = ActivationShape.ObjectReference, Category = ActivationCategory.Object,
        ObjectKind = ObjectReferenceKind.ActiveClass, Factory = factory, ObjectClasses = BaseClass,
        ObjectInterfaces = [CobolNames.Fold(Identity + (factory ? "BaseFactoryInterface" : "BaseInterface"))],
    };
}
