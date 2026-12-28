// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Repository;
using System.Reflection;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The runtime base class of every emitted COBOL class (<c>class Foo : CobolObject</c>, or
/// <c>: Base</c> whose own root is CobolObject; ISO/IEC 1989:2023 §2023:11.2/§2023:11.3). One reflection-free home for:
/// <list type="bullet">
/// <item>universal/dynamic INVOKE (<see cref="__CobolInvoke"/>: a method-name held in a data item, or a
/// universal <c>OBJECT REFERENCE</c> receiver, cannot bind statically; each emitted class overrides with a
/// switch over its own method roster and chains to <c>base.__CobolInvoke</c>, so the search follows the class
/// hierarchy exactly like §2023:9.3.6 method resolution, AOT/WASM-safe, no reflection);</item>
/// <item>the null-receiver guard (<see cref="RequireNonNull"/>, §2023:14.9.23.4 GR5: INVOKE on a null object
/// reference raises EC-OO-NULL through the §2023:14.6.13 EC engine, never a raw
/// <see cref="NullReferenceException"/>);</item>
/// <item>object identity/NULL/<c>IS class</c> semantics ride C# directly (<c>is null</c> /
/// <c>ReferenceEquals</c> / <c>is Class</c>), no members needed here.</item>
/// </list>
/// Rejected alternative: deriving straight from System.Object, universal dispatch would then need
/// reflection or a marker interface, defeating AOT safety.
/// </summary>
[GeneratedCodeCallable]
public abstract class CobolObject
{
    /// <summary>Dynamic/universal method dispatch (§2023:14.9.23.3 SR6/SR7): each emitted class
    /// overrides with a switch over the methods it declares that are not overrides (an override wins through
    /// C# virtual dispatch from the BASE class's case; inherited methods resolve through the <c>default:</c>
    /// base chain, the chain IS §2023:9.3.6 resolution order). A generated case first decides whether its method
    /// matches the invocation (§2023:9.3.6 match rules: argument count, RETURNING presence both directions, each
    /// <see cref="CobolInvokeArg"/>'s descriptor); a method that does not match hands the search to its base, and
    /// only a bound method's residual violation is §2023:14.9.23.4 GR7c's EC-OO-UNIVERSAL. Reaching this root means no
    /// class in the hierarchy declares a matching method of that name → EC-OO-METHOD (§2023:9.3.6 6); GR7b).
    /// <paramref name="returning"/> is null exactly when the INVOKE had no RETURNING. <paramref name="name"/> is the key the search goes by
    /// (<see cref="NormalizeMethodName"/>), <paramref name="written"/> the method-name as the INVOKE wrote it or identifier-2 holds it, which only a message shows.
    /// <para>EC-OO-METHOD is raised when checking for it is enabled at the INVOKE; unchecked, the run unit terminates with no
    /// condition raised (<see cref="ExceptionEngine.Violation"/>).</para>
    /// <para>COBOL-2002 resolves by the method-name alone (<see cref="DialectBehavior.MethodResolutionBySignatureMatch"/>), so
    /// there reaching this root means no class of the hierarchy defines a method of that name at all (§2002:9.3.5 GRL2.2;
    /// §2002:14.8.22.3 GR7b). The edition of the element that contains the INVOKE says which (<see cref="UniversalInvocation"/>).</para></summary>
    /// <param name="name">The method-name folded to its one spelling (<see cref="NormalizeMethodName"/>).</param>
    /// <param name="written">The method-name as the statement gives it, for the messages.</param>
    /// <param name="args">The arguments in the order of the USING phrase; empty when there is none.</param>
    /// <param name="returning">The RETURNING item, or null when the phrase is absent.</param>
    [GeneratedCodeCallable]
    public virtual void __CobolInvoke(string name, string written, CobolInvokeArg[] args, CobolInvokeArg? returning) => throw NoMethod(written);

    /// <summary>§2023:9.3.6's step 6: no method of the name <paramref name="written"/> matches.</summary>
    internal Exception NoMethod(string written) =>
        RunUnit.Current.Exceptions.Violation(CheckedCondition.OoMethod,
            !UniversalInvocation.ByName
                ? $"INVOKE: {ClassOf(this)} implements no method named '{written.Trim()}' that matches "
                  + "the invocation (ISO §2023:9.3.6 GRL2.6; §2023:14.9.23.4 GR7b)"
                : $"INVOKE: {ClassOf(this)} implements no method named '{written.Trim()}' "
                  + "(ISO §2002:9.3.5 GRL2.2; §2002:14.8.22.3 GR7b)");

    /// <summary>Whether the class of this object resolves the methods of <paramref name="name"/> by a search of its own. A typed invocation calls the CLR member of the method that the
    /// described class has, and CLR dispatch runs the object's override of it. That is §2023:9.3.6's answer for every class whose methods of the name share the member. A class that
    /// inherits methods of the name whose signatures do not conform to each other has a member for each, and "it is the class of the actual object referenced at runtime that is used
    /// in resolving a method invocation to a particular method implementation": such a class answers true here, and the invocation goes by the name, to <see cref="__CobolInvoke"/>.
    /// The class can be compiled after the invocation, which knows nothing of it. <paramref name="name"/> is the key <see cref="__CobolInvoke"/> goes by, or that of an unqualified
    /// SUPER's search.</summary>
    /// <param name="name">The method-name folded to its one spelling.</param>
    [GeneratedCodeCallable]
    public virtual bool __ResolvesApart(string name) => false;

    /// <summary><see cref="__ResolvesApart"/> of the object <paramref name="receiver"/> references; false for the null reference, whose invocation raises EC-OO-NULL
    /// where it is made (§2023:14.9.23.4 GR5).</summary>
    /// <param name="receiver">The object the reference holds, or null.</param>
    /// <param name="name">The method-name folded to its one spelling.</param>
    [GeneratedCodeCallable]
    public static bool ResolvesApart(object? receiver, string name) => receiver is CobolObject o && o.__ResolvesApart(name);

    /// <summary>The class of <paramref name="value"/> as a message names it: the class-name its source declares (<see cref="CobolUnitAttribute.Name"/>), and for a factory
    /// object the class it is the factory object of. No message shows a generated type's name.</summary>
    internal static string ClassOf(object value) =>
        value is CobolObject { __InstanceClassType: { } instance } ? $"the factory object of class '{DeclaredName(instance)}'"
        : value is __FACTORY_BASE ? $"the factory object of class '{nameof(BASE)}'"
        : $"class '{DeclaredName(value.GetType())}'";

    /// <summary>The class or interface a type stands for as a description names it: its declared word, after FACTORY OF for a factory type.</summary>
    internal static string DeclaredName(Type type) =>
        (type.Name.StartsWith(FactoryPrefix, StringComparison.Ordinal) || type.Name.StartsWith(FactoryInterfacePrefix, StringComparison.Ordinal) ? "FACTORY OF " : "")
        + ClassNameOf(type);

    /// <summary>The class or interface that <paramref name="type"/> belongs to as a message names it: the word its source declares, else the name it was generated under.</summary>
    internal static string ClassNameOf(Type type) => ClassWordOf(type) ?? ClassPartOf(type.Name);

    /// <summary>The generated name of the class that the type of the simple name <paramref name="name"/> belongs to: the factory class, the class interface and the
    /// factory interface of a class have its name after a tag, and every other type is the class or the interface itself.</summary>
    private static string ClassPartOf(string name)
    {
        foreach (string prefix in (ReadOnlySpan<string>)[FactoryInterfacePrefix, ClassInterfacePrefix, FactoryPrefix])
            if (name.StartsWith(prefix, StringComparison.Ordinal)) return name[prefix.Length..];
        return name;
    }

    /// <summary>The class-name that the class whose object type, factory type or interface is <paramref name="type"/> declares, or null for a type that records none
    /// (a copy of a superclass's definitions).</summary>
    [System.Diagnostics.CodeAnalysis.UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "A class the trimmer removed is not found, and the caller names it by the word it has.")]
    internal static string? ClassWordOf(Type type) =>
        type.GetCustomAttribute<CobolUnitAttribute>()?.Name
        ?? (ClassPartOf(type.Name) is var of && of != type.Name
            ? type.Assembly.GetType($"{type.Namespace}.{of}")?.GetCustomAttribute<CobolUnitAttribute>()?.Name
            : null);

    /// <summary>The object type or factory type of the class whose class interface or factory interface is <paramref name="type"/>, which derives from and implements what
    /// the class inherits and implements (its interface extends nothing), and any other type as it is. A class the trimmer removed is not found: its interface is the answer.</summary>
    [System.Diagnostics.CodeAnalysis.UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "A class the trimmer removed is not found, and the caller asks the object instead.")]
    internal static Type DescribedClassOf(Type type) =>
        type.Name.StartsWith(FactoryInterfacePrefix, StringComparison.Ordinal) ? type.Assembly.GetType($"{type.Namespace}.{FactoryPrefix}{ClassPartOf(type.Name)}") ?? type
        : type.Name.StartsWith(ClassInterfacePrefix, StringComparison.Ordinal) ? type.Assembly.GetType($"{type.Namespace}.{ClassPartOf(type.Name)}") ?? type
        : type;

    /// <summary>Whether <paramref name="type"/> is the class interface or the factory interface of a class.</summary>
    internal static bool IsClassInterface(Type type) =>
        type.Name.StartsWith(ClassInterfacePrefix, StringComparison.Ordinal) || type.Name.StartsWith(FactoryInterfacePrefix, StringComparison.Ordinal);

    private const string FactoryPrefix = "__FACTORY_";
    private const string ClassInterfacePrefix = "__CLASSIF_";
    private const string FactoryInterfacePrefix = "__FACTORYIF_";

    /// <summary>The FACTORY type of the class this instance object belongs to: overridden by every emitted instance class,
    /// so the most-derived override is the object's run-time class's. Null for a factory object (whose own type is
    /// its factory type). ISO §2023:9.3.6 match rule 3 d) 5. asks it of the object a method is invoked on: an ACTIVE-CLASS
    /// FACTORY formal "shall evaluate to an object reference to the factory of the class specified in the invocation"
    /// (<see cref="ActivationMatch.Matches"/>).</summary>
    [GeneratedCodeCallable]
    protected internal virtual Type? __FactoryClassType => null;

    /// <summary>The instance type of the class this FACTORY object belongs to: overridden by every emitted factory
    /// class. Null for an instance object (whose own type is its class). §2023:9.3.6 match rule 3 d) 4.: an ACTIVE-CLASS
    /// formal "shall evaluate to an object reference of the same class specified in the invocation".</summary>
    [GeneratedCodeCallable]
    protected internal virtual Type? __InstanceClassType => null;

    /// <summary>Normalize an identifier-2 method-name value (§2023:14.9.23.4 GR2a): the content is a
    /// user-defined word, formed by the one externalized-name rule (<see cref="ExternalizedNames.Form"/>: leading
    /// and trailing spaces, which include the PIC X padding, are not part of the name) and case-insensitive
    /// (§2023:8.3.2.2) by the one Annex C fold, <see cref="CobolNames.Fold(string)"/> (not the host's
    /// case mapping, which disagrees with Annex C on the extended letters). The one word mapping: the
    /// INVOKE literal is normalized through it at bind time, and every generated case label is the method's
    /// externalized name through it (<c>OoMethodSymbol.DispatchKey</c>). The fold is 2023's at every edition, so an
    /// identifier-2 value reaches it already written in the compiled program's edition spelling
    /// (<see cref="ExternalizedNames.FormInEdition"/>), as the
    /// literal does through <c>InvokeOperandRules.OoMethodNameOf</c>.</summary>
    /// <param name="raw">The content of the data item, its padding included.</param>
    [GeneratedCodeCallable]
    public static string NormalizeMethodName(string raw) => CobolNames.Fold(ExternalizedNames.Form(raw));

    /// <summary>The INVOKE null-receiver guard (§2023:14.9.23.4 GR5): emitted before every instance dispatch
    /// (<c>CobolObject.RequireNonNull(recv).M(args)</c>) so a null object reference raises EC-OO-NULL (fatal,
    /// Table 13) through the EC engine when checking for it is enabled at the INVOKE, and otherwise terminates the run unit
    /// with no condition raised (<see cref="ExceptionEngine.Violation"/>).</summary>
    /// <param name="receiver">The object reference the method is invoked on.</param>
    [GeneratedCodeCallable]
    public static T RequireNonNull<T>(T? receiver) where T : class =>
        receiver ?? throw RunUnit.Current.Exceptions.Violation(CheckedCondition.OoNull,
            "INVOKE: the object reference used as the receiver is null (ISO §2023:14.9.23.4 GR5)");

    /// <summary>The object <paramref name="reference"/> of another module's class as the class or interface <typeparamref name="T"/> that its class conformed to when the module executing this was compiled
    /// (ISO §2023:9.3.10, §2023:9.3.11). The class deployed may have been compiled again without it. No statement that converts a reference has an exception condition for that, so the run unit ends
    /// with the reason, before the object is used as what it is not.</summary>
    /// <param name="reference">The object reference; null stays null.</param>
    [GeneratedCodeCallable]
    public static T Conforming<T>(object? reference) where T : class =>
        reference is null ? null! : reference as T ?? throw NotConforming(reference.GetType(), typeof(T));

    private static CobolImplementorFatalException NotConforming(Type type, Type to) => new(
        $"the class '{DeclaredName(type)}' of the deployed module '{type.Assembly.GetName().Name}' does not inherit from or implement '{DeclaredName(to)}' of the module '{to.Assembly.GetName().Name}', "
        + "as it did when this program was compiled: one of the modules was compiled again");

    /// <summary>Deliver an object reference that crossed a UNIVERSAL invocation into a receiving item of type
    /// <typeparamref name="T"/>. The delivery follows the SET rules (§2023:14.8.3.3), and through a universal receiver the
    /// class of the object is a runtime fact: the §2023:9.3.6 rule 6 match (<see cref="ActivationMatch.ReturningMatches"/>)
    /// already refused a method whose returning item's description a SET could not send into the receiving item (an
    /// unrelated class, an interface the class does not implement), but a returning item described
    /// ACTIVE-CLASS, the standard class BASE's New and FactoryObject among them (§2023:16.2), references an object of the
    /// class the method was invoked on (§2023:13.18.60.4 GR22e), which only the object can answer. This is the floor under
    /// the conformance rules, never the rule: §2023:14.8.3.3 rule 2 conformance of an ACTIVE-CLASS item is decided by how the
    /// method was invoked, before the method runs (<see cref="UniversalInvocation.Binds"/>), and this
    /// delivery runs for the invocation that proceeds because no checking was enabled. A non-conforming object
    /// is §2023:14.9.23.4 GR7c's EC-OO-UNIVERSAL when the activator checks for it,
    /// and otherwise still cannot proceed into typed code (<see cref="CobolImplementorFatalException"/>), never an
    /// unchecked cast's InvalidCastException.
    /// <para>The SET of a typed object reference from EXCEPTION-OBJECT, which is a universal object reference (§2023:8.4.3.6.3
    /// SR2), narrows through here too: its run-time type check is Table 13's EC-OO-UNIVERSAL ("A
    /// runtime type check failed"), raised only when the SET enables it, as every condition is (§2023:14.6.13.1.1).
    /// <paramref name="rule"/> names the rule the delivery is checked under, for the message.</para></summary>
    /// <param name="value">The object the method returned, or null.</param>
    /// <param name="what">The statement and item, as the message begins.</param>
    /// <param name="rule">The citation the message gives.</param>
    [GeneratedCodeCallable]
    public static T? NarrowUniversal<T>(object? value, string what, string rule) where T : class
    {
        if (value is null or T) return (T?)value;
        string detail = $"{what}: the object delivered is {ClassOf(value)}, which does not conform "
            + $"to the receiving item's class '{DeclaredName(typeof(T))}' ({rule})";
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.OoUniversal)) throw new CobolFatalException("EC-OO-UNIVERSAL", detail);
        throw new CobolImplementorFatalException(detail);
    }

    /// <summary>The object-view's run-time CONFORMANCE check (ISO §2023:8.4.3.5.4 GR2-GR6): the object
    /// <paramref name="value"/> references, seen through an AS phrase whose description emits as
    /// <typeparamref name="T"/>, an instance class (GR2), a factory class (GR3, the factory object's own singleton type), an
    /// interface (GR6), and, with <paramref name="exactClass"/> (the ONLY phrase, GR4/GR5), of exactly that class.
    /// A null reference references no object, so there is nothing for GR2-GR6 to find non-conforming.
    /// <para>A non-conforming object sets EC-OO-CONFORMANCE (Table 13 fatal) when the condition is enabled
    /// (§2023:14.8.1 NOTE 3). With checking off the standard sets nothing and the view proceeds: an object that is
    /// still a <typeparamref name="T"/> (it failed only ONLY's exact-class test) is viewed as one; an object of an
    /// unrelated class cannot be held by typed code at all, so the run unit stops with an implementor-defined fatal
    /// error, the <see cref="NarrowUniversal{T}"/> posture, never an unchecked cast's InvalidCastException.</para>
    /// </summary>
    /// <param name="value">The object the reference holds, or null.</param>
    /// <param name="exactClass">Whether the AS phrase has ONLY.</param>
    /// <param name="what">The statement and item, as the message begins.</param>
    [GeneratedCodeCallable]
    public static T? ObjectView<T>(object? value, bool exactClass, string what) where T : class
    {
        if (value is null) return null;
        if (value is T conforming && (!exactClass || value.GetType() == typeof(T))) return conforming;
        string detail = $"{what}: the object referenced is {ClassOf(value)}, which does not conform to "
            + $"the object-view's description ('{DeclaredName(typeof(T))}'{(exactClass ? " ONLY" : "")}) (ISO §2023:8.4.3.5.4)";
        RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.OoConformance, detail);
        if (value is T lenient) return lenient;
        throw new CobolImplementorFatalException(detail);
    }

    // ── Per-object instance-file connectors (ISO §2023:9.3.1) ──────────────────────────────────────────
    // An OBJECT- or FACTORY-paragraph (non-EXTERNAL) file connector belongs to its object (an instance, or a factory object, §2023:9.3.9): it is minted per object
    // (CobolFile.MintInstanceKey), registered in the emitted ctor, tracked here, and implicitly closed when the
    // object is deleted (§2023:9.1.4, the runtime executes an implicit CLOSE "for file connectors in an object when
    // the object is deleted"; the §2023:9.1.4 NOTE licenses this happening during garbage collection). The run-unit
    // FileRegistry.CloseAll() at run-unit termination remains the backstop for objects not yet finalized.

    /// <summary>The minted connector keys of this object's instance files (null until the emitted ctor tracks the
    /// first one). Each class's ctor tracks its own files, so an inherited-plus-own object accumulates the whole
    /// chain here (the finalizer closes them all).</summary>
    private System.Collections.Generic.List<string>? __instFiles;

    /// <summary>The file registry of the run unit that created this object: the registry its instance files were
    /// registered in, captured on the constructing thread when the first one is tracked. The finalizer enqueues
    /// its closes here: it runs on the GC finalizer thread, where the ambient
    /// <see cref="RunUnit.Current"/> (an <see cref="System.Threading.AsyncLocal{T}"/>) is empty, so resolving the
    /// registry there would reach a fresh orphan run unit whose queue nothing drains, and the file would stay open until
    /// run-unit termination (a later OPEN OUTPUT of the same physical file: status 61).</summary>
    private FileRegistry? __instFilesOwner;

    /// <summary>Every COBOL object suppresses finalization by default: the overwhelming common case owns no files,
    /// and a finalizer on the universal object root would put every object on the GC finalization queue. Only an
    /// object that actually tracks an instance file re-registers (<see cref="__TrackInstanceFile"/>), so the §2023:9.1.4
    /// deletion-time CLOSE burdens the GC for exactly the objects that need it.</summary>
    [GeneratedCodeCallable]
    protected CobolObject() => System.GC.SuppressFinalize(this);

    /// <summary>Record a per-object instance-file connector key for the deletion-time implicit CLOSE (§2023:9.1.4).
    /// Called from the emitted object constructor after the file registers; the FIRST tracked file re-arms the
    /// finalizer this object suppressed at construction.</summary>
    /// <param name="key">The connector's name in the run unit's file registry.</param>
    [GeneratedCodeCallable]
    protected void __TrackInstanceFile(string key)
    {
        if (__instFiles is null)
        {
            __instFiles = new();
            __instFilesOwner = RunUnit.Current.Files;
            System.GC.ReRegisterForFinalize(this);
        }
        __instFiles.Add(key);
    }

    /// <summary>The §2023:9.1.4 implicit CLOSE at object deletion: request close of every instance-file connector this
    /// object owns. This runs on the GC finalizer thread, so it must not touch the single-thread file registries
    /// directly: it only ENQUEUES each key on the owning run unit's registry (<see cref="__instFilesOwner"/>;
    /// <see cref="FileRegistry.EnqueueInstanceClose"/>, lock-free), never on whatever run unit the finalizer thread
    /// happens to resolve. The mutator thread performs the actual close when it next drains, at
    /// its next OPEN or at run-unit termination (§2023:9.1.4's NOTE licenses this GC-deferred timing). Reached only for
    /// file-owning objects (see the ctor's SuppressFinalize).</summary>
    ~CobolObject()
    {
        if (__instFiles is { } fs && __instFilesOwner is { } owner)
            foreach (var k in fs) owner.EnqueueInstanceClose(k);
    }
}
