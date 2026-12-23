// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

// ⛔ THE TYPE NAMES ARE A WIRE CONTRACT. The compiler emits a COBOL class-name as its sanitized, uppercased
// spelling (ObjectRefDescriptor.ClrTypeName) and a factory object's type as that name behind the prefix "__FACTORY_"
// (NamingConvention.FactoryClassName). Naming the standard class's implementation BASE / __FACTORY_BASE is what lets
// `CLASS-ID. C INHERITS FROM BASE`, `USAGE OBJECT REFERENCE BASE` and `FACTORY OF BASE` name these types with no
// special case in the emitter. Emitted code lives in the global namespace and imports WiseOwl.Cobol.Runtime, so a
// compilation group that DEFINES its own class BASE shadows these (a global-namespace type wins over a using-
// imported one) — the same precedence the symbol table's class names (ObjectClassNames) give a group definition over the standard class.
//
// ⛔ BASE AND __FACTORY_BASE ARE CONCRETE, AND __FACTORY_BASE HAS THE SAME __Instance SINGLETON EVERY GENERATED
// FACTORY HAS. §2023:16.2.1.2 GR1 makes New on BASE's own factory create "an object" — an instance of
// BASE itself — so `INVOKE BASE "NEW"` and `SET f TO FACTORY OF BASE` are legal source, and the emitter reaches them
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
/// The OBJECT half of the standard class BASE — ISO/IEC 1989:2023 §2023:16.1: "A standard class BASE shall be provided
/// by the implementation. It may be used as the root of a class hierarchy to provide standard object life-cycle
/// function." Its §2023:16.2 object interface, BaseInterface, is the one instance method FactoryObject. Every class that
/// INHERITS FROM BASE (directly or through a superclass) derives from this type; a class that does not derives from
/// <see cref="CobolObject"/> directly, and has neither New nor FactoryObject (§2023:16.1: "This use is not required").
/// §2023:16.2's NOTE — "The standard class BASE need not be implemented in COBOL" — is what this class is.
/// </summary>
[GeneratedCodeCallable]
public class BASE : CobolObject, IBaseInterface
{
    /// <summary>The parameterless constructor generated code calls (kb/Work PB6850).</summary>
    [GeneratedCodeCallable]
    public BASE() { }

    /// <summary>The factory object of THIS object's runtime class (§2023:16.2.2.2 GR1: FactoryObject "determines the
    /// class of the object"). Every emitted BASE-derived class overrides it with its own factory singleton, so the
    /// most-derived override IS the runtime class's factory; a plain BASE object (created by New on BASE's own
    /// factory) is of class BASE.</summary>
    [GeneratedCodeCallable]
    protected virtual __FACTORY_BASE __FactoryOfClass => __FACTORY_BASE.__Instance;

    /// <summary>§2023:9.3.6 match rule 3 d) 5.: the FACTORY type of a plain BASE object's class.</summary>
    protected internal override Type? __FactoryClassType => typeof(__FACTORY_BASE);

    /// <summary>FactoryObject (§2023:16.2.2.2 GR1): "When invoked on an instance object, the FactoryObject method
    /// determines the class of the object and returns a reference to the factory object associated with that
    /// class." Virtual, because BaseInterface's method is not FINAL — a COBOL subclass may override it
    /// (<c>METHOD-ID. FactoryObject OVERRIDE.</c>), and its emitted C# member then overrides this one by name. The name
    /// is one no class-name spells, so a class named FactoryObject can declare that override.</summary>
    [GeneratedCodeCallable]
    public virtual CobolObject? __FactoryObject() => __SUPER_4_BASE___FactoryObject();

    /// <summary>FactoryObject's body under its SUPER target name (the compiler's <c>NamingConvention.SuperTargetName</c> of BASE and
    /// <see cref="__FactoryObject"/>), NON-virtual: a SUPER that selects BASE's FactoryObject where a class's derivation reaches an
    /// override of it first (multiple inheritance, §2023:8.4.3.8.4 GR3/GR4) runs this, as it runs any published class's target
    /// (DESIGN-external-repository §6.2, the SUPER contract).</summary>
    [GeneratedCodeCallable]
    public CobolObject? __SUPER_4_BASE___FactoryObject() => __FactoryOfClass;

    /// <summary>The universal-receiver dispatch (D10; §2023:14.9.23.3 SR6/SR7) for BaseInterface: an emitted class's
    /// switch falls through <c>default:</c> to here for a method no COBOL class of the hierarchy declares.</summary>
    [GeneratedCodeCallable]
    public override void __CobolInvoke(string name, string written, CobolInvokeArg[] args, CobolInvokeArg? returning)
    {
        if (CobolNames.Same(name, "FACTORYOBJECT")   // the normalized key is the Annex C fold
            && StandardMethodCrossing.Binds(__Edition, "INVOKE 'FactoryObject'", args, returning,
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
/// type, and its §2023:16.2 factory interface, BaseFactoryInterface, is the one factory method New — "a factory method
/// that provides a standard mechanism for creating instance objects of a class" (§2023:16.2.1.1). §2023:9.3.14.3: "An
/// instance object is created as the result of the NEW method being invoked on a factory object."
/// </summary>
[GeneratedCodeCallable]
public class __FACTORY_BASE : CobolObject, IBaseFactoryInterface
{
    /// <summary>The parameterless constructor generated code calls (kb/Work PB6850).</summary>
    [GeneratedCodeCallable]
    public __FACTORY_BASE() { }

    /// <summary>The factory object of the standard class BASE in the CURRENT run unit, created on first reference
    /// (§2023:9.3.14.2: "A factory object is created before it is first referenced by a run unit") — the same accessor,
    /// by the same name and through the same <see cref="RunUnit.FactoryObject{T}"/>, every generated factory
    /// emits for its own class.</summary>
    [GeneratedCodeCallable]
    public static __FACTORY_BASE __Instance => RunUnit.Current.FactoryObject<__FACTORY_BASE>();

    /// <summary>§2023:9.3.6 match rule 3 d) 4.: the INSTANCE type of the class this factory belongs to — BASE itself.</summary>
    protected internal override Type? __InstanceClassType => typeof(BASE);

    /// <summary>Allocate and initialize one instance of this factory's class — §2023:16.2.1.2 GR1's "allocates storage
    /// for an object, initializes its instance data in accordance with 14.6.2.4". Every emitted BASE-derived factory
    /// overrides it covariantly with <c>new C()</c> (the generated constructor IS the initialization, OO deep-dive
    /// D4), so New invoked on a subclass's factory — or through SELF in an inherited factory method — creates the
    /// runtime factory's class. BASE's own factory creates a plain BASE.</summary>
    [GeneratedCodeCallable]
    protected virtual BASE __Create() => new BASE();

    /// <summary>New (§2023:16.2.1.2): create an object through <see cref="__Create"/>, or — GR2 — "If resources needed to
    /// create a new object are not available, the returned object reference is set to NULL, and the EC-OO-RESOURCE
    /// exception condition is set to exist and is propagated back to the runtime element that invoked the New
    /// method". An allocation failure is the one resource a managed object's creation can lack; the condition
    /// raises through the ordinary fatal path when checking for it is enabled (<see
    /// cref="ExceptionState.OoResourceError"/>), and otherwise NULL is returned. Every New form reaches it (the
    /// class-name, FACTORY OF, SELF/SUPER and universal forms), and the emitted delivery narrows the result to the
    /// receiving item's type — a cast the binder's §2023:14.8.3.3 conformance check has already proved safe.
    /// <para>VIRTUAL, because §2023:16.2 does not declare New FINAL: a BASE subclass may write <c>METHOD-ID. NEW
    /// OVERRIDE.</c> (§2023:11.7.3 SR3), whose emitted member overrides this one, and <c>INVOKE SUPER
    /// "NEW"</c> inside it reaches this body (a base call through its class's SUPER entry). Its result type is the universal object type
    /// because that is how §2023:16.2's returning item — <c>object reference active-class</c> — crosses the method ABI
    /// (an ACTIVE-CLASS item crosses as the universal type, OoSignatureNodes.FormalCrossingType), so a COBOL override's
    /// emitted signature is this one.</para></summary>
    [GeneratedCodeCallable]
    public virtual CobolObject? __New() => __SUPER_4_BASE___New();

    /// <summary>New's body under its SUPER target name (the compiler's <c>NamingConvention.SuperTargetName</c> of BASE and
    /// <see cref="__New"/>), NON-virtual: a SUPER that selects BASE's New where a class's derivation reaches a NEW OVERRIDE first
    /// (multiple inheritance, §2023:8.4.3.8.4 GR3/GR4) runs this (DESIGN-external-repository §6.2, the SUPER
    /// contract).</summary>
    [GeneratedCodeCallable]
    public CobolObject? __SUPER_4_BASE___New()
    {
        try
        {
            return __Create();
        }
        catch (OutOfMemoryException)
        {
            ExceptionState.OoResourceError(
                $"New: the resources needed to create an object by {ClassOf(this)} are not "
                + "available (ISO §2023:16.2.1.2 GR2)");
            return null;
        }
    }

    /// <summary>The universal-receiver dispatch (D10) for BaseFactoryInterface — a factory object held in a
    /// universal reference, <c>INVOKE u "New" RETURNING r</c>.</summary>
    [GeneratedCodeCallable]
    public override void __CobolInvoke(string name, string written, CobolInvokeArg[] args, CobolInvokeArg? returning)
    {
        if (CobolNames.Same(name, "NEW")   // the normalized key is the Annex C fold
            && StandardMethodCrossing.Binds(__Edition, "INVOKE 'New'", args, returning, StandardMethodCrossing.NewReturning))
        {
            returning!.Value = __New();
            return;
        }
        base.__CobolInvoke(name, written, args, returning);
    }
}

/// <summary>ISO §2023:9.3.6's MATCH for a universal invocation of a BASE method. Both §2023:16.2 methods take no
/// parameters and return an object reference described ACTIVE-CLASS, so an invocation with an argument (match rule 1:
/// "The number of invocation parameters shall be equal"), without a RETURNING item (rule 1: "if there is a returning item
/// in the invoked method …"), or whose RETURNING item a SET cannot receive the method's returning item into (rule 6) does
/// not match: the search goes on up the chain and ends in EC-OO-METHOD (§2023:9.3.6 resolution step 6), exactly as for a
/// method written in COBOL; EC-OO-UNIVERSAL is not raised, because §2023:14.9.23.4 GR7c reserves it for a BOUND method.
/// Rule 6 is the §2023:14.9.39.3 table over the two descriptions: an ACTIVE-CLASS sender's class is "the
/// class containing the data item" (SR12 b) 2.), here the standard class BASE, so New and FactoryObject match a
/// universal receiving item, one described with BASE (FACTORY OF BASE for FactoryObject) and an ACTIVE-CLASS one of the
/// same FACTORY presence (SR14 a)). The bound method's conformance is §2023:14.8.3.3 rule 2 b) 4.: invoked through a universal
/// reference, the ACTIVE-CLASS item is sent as a universal reference, so a typed receiving item raises EC-OO-UNIVERSAL
/// (<see cref="CobolObject.CheckActiveClassReturning"/>, asked by both methods) and the caller's delivery
/// narrowing (<see cref="CobolObject.NarrowUniversal{T}"/>) is the floor when checking is off.
/// <para>⛔ COBOL-2002 BINDS BY THE METHOD-NAME ALONE (<see cref="DialectBehavior.MethodResolutionBySignatureMatch"/>):
/// §2002:9.3.5 GRL2.1 binds "a method with the method-name specified in the invocation" defined in the class of the object,
/// with no match to ask, and §2002:14.8.22.3 GR7b sets EC-OO-METHOD only when "the method is not found". The pairings the
/// match refuses are then violations of the §2002:14.7 conformance the bound method owes (GR7c): an argument (§2002:14.7.1,
/// "The number of arguments ... shall be equal"), a missing returning item (§2002:14.7.2, "if and only if") and a returning
/// item that is no object reference (§2002:14.7.2.2) stop the invocation, as EC-OO-UNIVERSAL when checking for it is enabled
/// and otherwise with no condition raised, as a generated class's by-name arm stops (<c>OoUniversalDispatch.UniversalThrow</c>);
/// a receiving item described with a class does not conform to the universal invoking reference §2002:14.7.2.2 SR2d
/// makes the sending operand (§2002:14.8.35.2 SR12 lists no universal sender), which is
/// <see cref="CobolObject.CheckActiveClassReturning"/>'s question at every edition. So <c>INVOKE aFactoryObject "New"
/// RETURNING typed</c>, the NOTE's pattern under §2002:16.1.2.1, runs New at 2002 when checking is off. Which rule applies
/// is the edition of the class the method is invoked through (<see cref="CobolObject.__Edition"/>), the edition its
/// generated dispatch decides the same question by (kb/Work PB7676).</para></summary>
internal static class StandardMethodCrossing
{
    /// <summary>The standard class BASE as an ACTIVE-CLASS description's class facts: §2023:16.1 gives it no superclass, and its
    /// objects implement BaseInterface, its factory object BaseFactoryInterface (§2023:16.2), as the compiler's own symbol for BASE
    /// (<c>OoStandardClasses.BuildBase</c>) says.</summary>
    private static readonly string[] BaseClass = [CobolNames.Fold("BASE")];

    /// <summary>§2023:16.2 BaseFactoryInterface's New: <c>01 outObject usage object reference active-class.</c></summary>
    public static readonly ActivationDescription NewReturning = ActiveClass(factory: false);

    /// <summary>§2023:16.2 BaseInterface's FactoryObject: <c>01 outFactory usage object reference factory of
    /// active-class.</c> — FACTORY, so SR12 b) 3. and SR14 a) ask a FACTORY receiving item.</summary>
    public static readonly ActivationDescription FactoryObjectReturning = ActiveClass(factory: true);

    private static ActivationDescription ActiveClass(bool factory) => new()
    {
        Shape = ActivationShape.ObjectReference, Category = ActivationCategory.Object,
        ObjectKind = ObjectReferenceKind.ActiveClass, Factory = factory, ObjectClasses = BaseClass,
        ObjectInterfaces = [CobolNames.Fold(factory ? "BaseFactoryInterface" : "BaseInterface")],
    };

    /// <summary>Is the standard method whose returning item is <paramref name="methodReturning"/> BOUND to this invocation of
    /// an object of a class compiled for <paramref name="edition"/>? From COBOL-2014 only when it matches (§2023:9.3.6; false
    /// hands the search upward); in COBOL-2002 always, after the §2002:14.7 conformance it owes, whose violation stops the
    /// invocation here. A bound method's ACTIVE-CLASS returning item is then asked its conformance to the universal invoking
    /// reference (§2023:14.8.3.3 rule 2 b) 4.; §2002:14.7.2.2 SR2d).</summary>
    public static bool Binds(int edition, string what, CobolInvokeArg[] args, CobolInvokeArg? returning,
        ActivationDescription methodReturning)
    {
        if (DialectBehaviors.IsActive(DialectBehavior.MethodResolutionBySignatureMatch, edition))
        {
            if (!Matches(args, returning, methodReturning)) return false;
        }
        else if (NameBoundViolation(args, returning, methodReturning) is { } why)
        {
            // §2002:14.8.22.3 GR7c: EC-OO-UNIVERSAL "if checking for it is enabled in both the invoked method and the activating
            // runtime element" — the standard class has no source to disable it, so the activator's half decides. Unchecked, no
            // condition exists, and a crossing that does not conform still cannot proceed into typed code.
            string detail = $"{what}: {why} (ISO §2002:14.8.22.3 GR7c)";
            if (ExceptionState.OoUniversalChecking) throw new CobolFatalException("EC-OO-UNIVERSAL", detail);
            throw new CobolImplementorFatalException(detail);
        }
        CobolObject.CheckActiveClassReturning(true, what, returning!.Description, methodReturning);
        return true;
    }

    private static bool Matches(CobolInvokeArg[] args, CobolInvokeArg? returning, ActivationDescription methodReturning) =>
        args.Length == 0 && returning is not null
        && ActivationMatch.ReturningMatches(returning.Description, methodReturning);

    /// <summary>§2002:14.7 for a standard method bound by name: it has no formal parameter and one returning item. Null when the
    /// invocation conforms but for the ACTIVE-CLASS question <see cref="Binds"/> asks next, else the reason.</summary>
    private static string? NameBoundViolation(CobolInvokeArg[] args, CobolInvokeArg? returning,
        ActivationDescription methodReturning) =>
        args.Length != 0
            ? "the invocation's number of arguments differs from the method's number of formal parameters (0) (ISO §2002:14.7.1)"
            : returning is null
                ? "a returning item is specified for the invocation if and only if the method has one (ISO §2002:14.7.2)"
                : ReturningConformance.ReturningViolation(returning.Description, methodReturning, ConformanceClauses.Iso2002);
}
