// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;
using System.Reflection;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The runtime base class of every emitted COBOL class (OO deep-dive D2 — <c>class Foo : CobolObject</c>, or
/// <c>: Base</c> whose own root is CobolObject; ISO/IEC 1989:2023 §2023:11.2/§2023:11.3). One reflection-free home for:
/// <list type="bullet">
/// <item>universal/dynamic INVOKE (<see cref="__CobolInvoke"/> — D10: a method-name held in a data item, or a
/// universal <c>OBJECT REFERENCE</c> receiver, cannot bind statically; each emitted class overrides with a
/// switch over its own method roster and chains to <c>base.__CobolInvoke</c>, so the search follows the class
/// hierarchy exactly like §2023:9.3.6 method resolution — AOT/WASM-safe, no reflection);</item>
/// <item>the null-receiver guard (<see cref="RequireNonNull"/> — §2023:14.9.23.4 GR5: INVOKE on a null object
/// reference raises EC-OO-NULL through the landed §2023:14.6.13 EC engine, never a raw
/// <see cref="NullReferenceException"/>);</item>
/// <item>object identity/NULL/<c>IS class</c> semantics ride C# directly (<c>is null</c> /
/// <c>ReferenceEquals</c> / <c>is Class</c>) — no members needed here.</item>
/// </list>
/// Rejected alternative (D2): deriving straight from System.Object — universal dispatch would then need
/// reflection or a marker interface, defeating AOT safety.
/// </summary>
[GeneratedCodeCallable]
public abstract class CobolObject
{
    /// <summary>Dynamic/universal method dispatch (D10/D-U2; §2023:14.9.23.3 SR6/SR7): each emitted class
    /// overrides with a switch over the methods it DECLARES that are not overrides (an override wins through
    /// C# virtual dispatch from the BASE class's case; inherited methods resolve through the <c>default:</c>
    /// base chain — the chain IS §2023:9.3.6 resolution order). A generated case first decides whether its method
    /// MATCHES the invocation (§2023:9.3.6 match rules: argument count, RETURNING presence both directions, each
    /// <see cref="CobolInvokeArg"/>'s descriptor); a method that does not match hands the search to its base, and
    /// only a BOUND method's residual violation is §2023:14.9.23.4 GR7c's EC-OO-UNIVERSAL. Reaching THIS root means no
    /// class in the hierarchy declares a MATCHING method of that name → EC-OO-METHOD (§2023:9.3.6 6); GR7b).
    /// <paramref name="returning"/> is null exactly when the INVOKE had no RETURNING. <paramref name="name"/> is the key the search goes by
    /// (<see cref="NormalizeMethodName"/>), <paramref name="written"/> the method-name as the INVOKE wrote it or identifier-2 holds it, which only a message shows.</summary>
    /// <para>EC-OO-METHOD is raised when checking for it is enabled at the INVOKE; unchecked, the run unit terminates with no
    /// condition raised (<see cref="ExceptionEngine.OoMethodViolation"/>).</para>
    /// <para>COBOL-2002 resolves by the method-name alone (<see cref="DialectBehavior.MethodResolutionBySignatureMatch"/>), so
    /// there reaching this root means no class of the hierarchy defines a method of that name at all (§2002:9.3.5 GRL2.2;
    /// §2002:14.8.22.3 GR7b); the run-time class's <see cref="__Edition"/> says which rule the message names.</para>
    [GeneratedCodeCallable]
    public virtual void __CobolInvoke(string name, string written, CobolInvokeArg[] args, CobolInvokeArg? returning) =>
        throw ExceptionState.OoMethodViolation(
            DialectBehaviors.IsActive(DialectBehavior.MethodResolutionBySignatureMatch, __Edition)
                ? $"INVOKE: {ClassOf(this)} implements no method named '{written.Trim()}' that matches "
                  + "the invocation (ISO §2023:9.3.6 GRL2.6; §2023:14.9.23.4 GR7b)"
                : $"INVOKE: {ClassOf(this)} implements no method named '{written.Trim()}' "
                  + "(ISO §2002:9.3.5 GRL2.2; §2002:14.8.22.3 GR7b)");

    /// <summary>The class of <paramref name="value"/> as a message names it: the class-name its source declares (<see cref="CobolUnitAttribute.Name"/>), and for a factory
    /// object the class it is the factory object of. No message shows a generated type's name.</summary>
    internal static string ClassOf(object value) =>
        value is CobolObject { __InstanceClassType: { } instance } ? $"the factory object of class '{DeclaredName(instance)}'"
        : value is __FACTORY_BASE ? $"the factory object of class '{nameof(BASE)}'"
        : $"class '{DeclaredName(value.GetType())}'";

    /// <summary>The class or interface a type stands for, by its declared word; a factory type states its class in its own name.</summary>
    private static string DeclaredName(Type type) =>
        type.GetCustomAttribute<CobolUnitAttribute>()?.Name
        ?? (type.Name.StartsWith(FactoryPrefix, StringComparison.Ordinal) ? $"{type.Name[FactoryPrefix.Length..]} FACTORY" : type.Name);

    private const string FactoryPrefix = "__FACTORY_";

    /// <summary>The ISO edition (85, 2002, 2014 or 2023: the year <see cref="DialectBehaviors.IsActive"/> takes) the object's
    /// RUN-TIME class was compiled for — overridden by both halves of every emitted class, so the most-derived override is
    /// the run-time class's. A generated class's universal dispatch decides by its own compile's edition whether a method is
    /// bound by its name alone (§2002:9.3.5) or only when the invocation matches it (§2023:9.3.6); the standard class BASE's
    /// New and FactoryObject (§2023:16.2), which the runtime implements and every BASE-derived class inherits, ask the same
    /// question of the class they are invoked through (<see cref="StandardMethodCrossing.Binds"/>). An object of no compiled
    /// class — a plain BASE object, or BASE's own factory — answers the newest edition.</summary>
    [GeneratedCodeCallable]
    protected internal virtual int __Edition => 2023;

    /// <summary>The FACTORY type of the class this INSTANCE object belongs to — overridden by every emitted instance class,
    /// so the most-derived override is the object's run-time class's. Null for a factory object (whose own type is
    /// its factory type). ISO §2023:9.3.6 match rule 3 d) 5. asks it of the object a method is invoked on: an ACTIVE-CLASS
    /// FACTORY formal "shall evaluate to an object reference to the factory of the class specified in the invocation"
    /// (<see cref="ActivationMatch.Matches"/>).</summary>
    [GeneratedCodeCallable]
    protected internal virtual Type? __FactoryClassType => null;

    /// <summary>The INSTANCE type of the class this FACTORY object belongs to — overridden by every emitted factory
    /// class. Null for an instance object (whose own type is its class). §2023:9.3.6 match rule 3 d) 4.: an ACTIVE-CLASS
    /// formal "shall evaluate to an object reference of the same class specified in the invocation".</summary>
    [GeneratedCodeCallable]
    protected internal virtual Type? __InstanceClassType => null;

    /// <summary>Normalize an identifier-2 method-name value (§2023:14.9.23.4 GR2a): the content IS a
    /// user-defined word — formed by the one externalized-name rule (<see cref="ExternalizedNames.Form"/>: leading
    /// and trailing spaces, which include the PIC X padding, are not part of the name) and case-insensitive
    /// (§2023:8.3.2.2) by the ONE Annex C fold, <see cref="CobolNames.Fold(string)"/> (not the host's
    /// case mapping, which disagrees with Annex C on the extended letters). The ONE word mapping: the
    /// INVOKE literal is normalized through it at bind time, and every generated case label is the method's
    /// EXTERNALIZED name through it (<c>OoMethodSymbol.DispatchKey</c>). The fold is 2023's at every edition, so an
    /// identifier-2 value reaches it already written in the compiled program's edition spelling
    /// (<see cref="ExternalizedNames.FormInEdition"/>), as the
    /// literal does through <c>OoBinder.OoMethodNameOf</c>.</summary>
    [GeneratedCodeCallable]
    public static string NormalizeMethodName(string raw) => CobolNames.Fold(ExternalizedNames.Form(raw));

    /// <summary>Adopt this object's CLASS static storage — every method's WORKING-STORAGE, OO deep-dive D3 — into
    /// <paramref name="runUnit"/> (<see cref="RunUnit.AdoptStaticStorage"/>). Called once, on the
    /// FACTORY object, when the run unit creates it (<see cref="RunUnit.FactoryObject{T}"/>). A generated factory
    /// whose class or factory half has method working-storage overrides it, adopting its own two resets and then
    /// calling the base, so every class on the inheritance chain adopts its static storage; a class with none
    /// inherits this empty root.</summary>
    [GeneratedCodeCallable]
    protected internal virtual void __AdoptRunUnitStorage(RunUnit runUnit) { }

    /// <summary>The INVOKE null-receiver guard (§2023:14.9.23.4 GR5): emitted before every instance dispatch —
    /// <c>CobolObject.RequireNonNull(recv).M(args)</c> — so a null object reference raises EC-OO-NULL (fatal,
    /// Table 13) through the EC engine when checking for it is enabled at the INVOKE, and otherwise terminates the run unit
    /// with no condition raised (<see cref="ExceptionEngine.OoNullViolation"/>).</summary>
    [GeneratedCodeCallable]
    public static T RequireNonNull<T>(T? receiver) where T : class =>
        receiver ?? throw ExceptionState.OoNullViolation(
            "INVOKE: the object reference used as the receiver is null (ISO §2023:14.9.23.4 GR5)");

    /// <summary>The object <paramref name="reference"/> of another module's class as the class or interface <typeparamref name="T"/> that its class conformed to when the module executing this was compiled
    /// (ISO §2023:9.3.10, §2023:9.3.11). The class deployed may have been compiled again without it. No statement that converts a reference has an exception condition for that, so the run unit ends
    /// with the reason, before the object is used as what it is not (DESIGN-external-repository §15.4).</summary>
    [GeneratedCodeCallable]
    public static T Conforming<T>(object? reference) where T : class =>
        reference is null ? null! : reference as T ?? throw NotConforming(reference.GetType(), typeof(T));

    private static CobolImplementorFatalException NotConforming(Type type, Type to) => new(
        $"the class '{type.Name}' of the deployed module '{type.Assembly.GetName().Name}' does not inherit from or implement '{ClassOf(to.Name)}' of the module '{to.Assembly.GetName().Name}', "
        + "as it did when this program was compiled: one of the modules was compiled again");

    /// <summary>The class whose interface the generated type <paramref name="name"/> is, or the class or interface it is itself.</summary>
    private static string ClassOf(string name)
    {
        foreach (string prefix in (ReadOnlySpan<string>)["__FACTORYIF_", "__CLASSIF_", "__FACTORY_"])
            if (name.StartsWith(prefix, StringComparison.Ordinal)) return name[prefix.Length..];
        return name;
    }

    /// <summary>⛔ THE ACTIVE-CLASS RETURNING ITEM'S CONFORMANCE FOR A UNIVERSAL INVOCATION (ISO §2023:14.9.23.4 GR7c) with
    /// §2023:14.8.3.3 rule 2 b) 4.), asked BEFORE the bound method runs by every method whose returning item is
    /// described ACTIVE-CLASS — each emitted <c>__CobolInvoke</c> case that has one, and the standard class BASE's New and
    /// FactoryObject (§2023:16.2). The method was invoked through a universal reference, so its ACTIVE-CLASS item is sent as a
    /// universal object reference (<see cref="ReturningConformance.ActiveClassReturningViolation"/>) and a receiving item
    /// described with a class, an interface or ACTIVE-CLASS does not conform, whichever class the returned object has.
    /// EC-OO-UNIVERSAL is set to exist "if checking for it is enabled in both the activated method and the activating
    /// runtime element" (<paramref name="enabledInMethod"/> is the method's half, a property of its source; the standard
    /// class has none, so BASE passes true), the invocation is not successful and the method does not run. Unchecked,
    /// nothing is set and the invocation proceeds: the delivery narrows the object to the receiving item
    /// (<see cref="NarrowUniversal{T}"/>), so a typed field still never holds an object it cannot.</summary>
    /// <param name="enabledInMethod">Checking for EC-OO-UNIVERSAL is enabled in the activated method.</param>
    /// <param name="what">The INVOKE and method, for the message.</param>
    /// <param name="receiving">The invocation's returning item.</param>
    /// <param name="sending">The method's returning item.</param>
    [GeneratedCodeCallable]
    public static void CheckActiveClassReturning(bool enabledInMethod, string what, ActivationDescription receiving,
                                                 ActivationDescription sending)
    {
        if (!enabledInMethod || !ExceptionState.OoUniversalChecking) return;
        if (ReturningConformance.ActiveClassReturningViolation(receiving, sending) is { } why)
            throw new CobolFatalException("EC-OO-UNIVERSAL", $"{what}: {why} (ISO §2023:14.9.23.4 GR7c)");
    }

    /// <summary>⛔ THE ACTIVE-CLASS FORMAL'S CONFORMANCE FOR A UNIVERSAL INVOCATION (ISO §2023:14.9.23.4 GR7c) with §2023:14.8.2.3.2
    /// rule 4) — the formal half of <see cref="CheckActiveClassReturning"/>, asked by each emitted
    /// <c>__CobolInvoke</c> case for each of its ACTIVE-CLASS formals, after §2023:9.3.6's match bound the method and before
    /// it runs. The method was invoked through a universal reference, which rule 4 a) / b) do not admit, so the argument
    /// supplied for an ACTIVE-CLASS formal does not conform (<see cref="ArgumentConformance.ActiveClassFormalViolation"/>).
    /// EC-OO-UNIVERSAL is set to exist "if checking for it is enabled in both the activated method and the activating
    /// runtime element", the invocation is not successful and the method does not run; unchecked, nothing is set and the
    /// invocation proceeds (the match already required an object of the class the method runs on).</summary>
    /// <param name="enabledInMethod">Checking for EC-OO-UNIVERSAL is enabled in the activated method.</param>
    /// <param name="what">The INVOKE and method, for the message.</param>
    /// <param name="argument">The argument supplied for the formal.</param>
    /// <param name="formal">The method's formal parameter.</param>
    [GeneratedCodeCallable]
    public static void CheckActiveClassFormal(bool enabledInMethod, string what, ActivationDescription argument,
                                              ActivationDescription formal)
    {
        if (!enabledInMethod || !ExceptionState.OoUniversalChecking) return;
        if (ArgumentConformance.ActiveClassFormalViolation(argument, formal) is { } why)
            throw new CobolFatalException("EC-OO-UNIVERSAL", $"{what}: {why} (ISO §2023:14.9.23.4 GR7c)");
    }

    /// <summary>Deliver an object reference that crossed a UNIVERSAL invocation (D10) into a receiving item of type
    /// <typeparamref name="T"/>. The delivery follows the SET rules (§2023:14.8.3.3), and through a universal receiver the
    /// class of the object is a RUNTIME fact: the §2023:9.3.6 rule 6 match (<see cref="ActivationMatch.ReturningMatches"/>)
    /// already refused a method whose returning item's DESCRIPTION a SET could not send into the receiving item (an
    /// unrelated class, an interface the class does not implement), but a returning item described
    /// ACTIVE-CLASS — the standard class BASE's New and FactoryObject among them (§2023:16.2) — references an object of the
    /// class the method was invoked on (§2023:13.18.60.4 GR22e), which only the object can answer. This is the FLOOR under
    /// the conformance rules, never the rule: §2023:14.8.3.3 rule 2 conformance of an ACTIVE-CLASS item is decided by how the
    /// method was invoked, before the method runs (<see cref="CheckActiveClassReturning"/>), and this
    /// delivery runs for the invocation that proceeds because no checking was enabled. A non-conforming object
    /// is §2023:14.9.23.4 GR7c's EC-OO-UNIVERSAL when the activator checks for it,
    /// and otherwise still cannot proceed into typed code (<see cref="CobolImplementorFatalException"/>) — never an
    /// unchecked cast's InvalidCastException.
    /// <para>The SET of a typed object reference from EXCEPTION-OBJECT, which is a universal object reference (§2023:8.4.3.6.3
    /// SR2), narrows through here too: its run-time type check is Table 13's EC-OO-UNIVERSAL ("A
    /// runtime type check failed"), raised only when the SET enables it, as every condition is (§2023:14.6.13.1.1).
    /// <paramref name="rule"/> names the rule the delivery is checked under, for the message.</para></summary>
    [GeneratedCodeCallable]
    public static T? NarrowUniversal<T>(object? value, string what, string rule) where T : class
    {
        if (value is null or T) return (T?)value;
        string detail = $"{what}: the object delivered is {ClassOf(value)}, which does not conform "
            + $"to the receiving item's class '{DeclaredName(typeof(T))}' ({rule})";
        if (ExceptionState.OoUniversalChecking) throw new CobolFatalException("EC-OO-UNIVERSAL", detail);
        throw new CobolImplementorFatalException(detail);
    }

    /// <summary>⛔ THE OBJECT-VIEW'S RUN-TIME CONFORMANCE CHECK (ISO §2023:8.4.3.5.4 GR2–GR6): the object
    /// <paramref name="value"/> references, seen through an AS phrase whose description emits as
    /// <typeparamref name="T"/> — an instance class (GR2), a factory class (GR3, the D11 sibling singleton type), an
    /// interface (GR6) — and, with <paramref name="exactClass"/> (the ONLY phrase, GR4/GR5), of exactly that class.
    /// A null reference references no object, so there is nothing for GR2–GR6 to find non-conforming.
    /// <para>A non-conforming object sets EC-OO-CONFORMANCE (Table 13 fatal) when the condition is enabled
    /// (§2023:14.8.1 NOTE 3). With checking off the standard sets nothing and the view proceeds: an object that is
    /// still a <typeparamref name="T"/> (it failed only ONLY's exact-class test) is viewed as one; an object of an
    /// unrelated class cannot be held by typed code at all, so the run unit stops with an implementor-defined fatal
    /// error — the <see cref="NarrowUniversal{T}"/> posture, never an unchecked cast's InvalidCastException.</para>
    /// </summary>
    [GeneratedCodeCallable]
    public static T? ObjectView<T>(object? value, bool exactClass, string what) where T : class
    {
        if (value is null) return null;
        if (value is T conforming && (!exactClass || value.GetType() == typeof(T))) return conforming;
        string detail = $"{what}: the object referenced is {ClassOf(value)}, which does not conform to "
            + $"the object-view's description ('{DeclaredName(typeof(T))}'{(exactClass ? " ONLY" : "")}) (ISO §2023:8.4.3.5.4)";
        ExceptionState.OoConformanceError(detail);
        if (value is T lenient) return lenient;
        throw new CobolImplementorFatalException(detail);
    }

    // ── Per-object instance-file connectors (M2-OO-1i, ISO §2023:9.3.1) ──────────────────────────────────────────
    // An OBJECT- or FACTORY-paragraph (non-EXTERNAL) file connector belongs to its object (an instance, or a factory object, §2023:9.3.9): it is minted per object
    // (CobolFile.MintInstanceKey), registered in the emitted ctor, tracked here, and implicitly CLOSED when the
    // object is deleted (§2023:9.1.4 — the runtime executes an implicit CLOSE "for file connectors in an object when
    // the object is deleted"; the §2023:9.1.4 NOTE licenses this happening during garbage collection). The run-unit
    // FileRegistry.CloseAll() at run-unit termination remains the backstop for objects not yet finalized.

    /// <summary>The minted connector keys of this object's instance files (null until the emitted ctor tracks the
    /// first one). Each class's ctor tracks its OWN files, so an inherited-plus-own object accumulates the whole
    /// chain here (the finalizer closes them all).</summary>
    private System.Collections.Generic.List<string>? __instFiles;

    /// <summary>The file registry of the RUN UNIT that created this object — the registry its instance files were
    /// registered in, captured on the constructing thread when the first one is tracked. The finalizer enqueues
    /// its closes HERE: it runs on the GC finalizer thread, where the ambient
    /// <see cref="RunUnit.Current"/> (an <see cref="System.Threading.AsyncLocal{T}"/>) is empty, so resolving the
    /// registry there reached a fresh ORPHAN run unit whose queue nothing drains, and the file stayed open until
    /// run-unit termination (a later OPEN OUTPUT of the same physical file: status 61).</summary>
    private FileRegistry? __instFilesOwner;

    /// <summary>Every COBOL object suppresses finalization by default — the overwhelming common case owns no files,
    /// and a finalizer on the universal object root would put EVERY object on the GC finalization queue. Only an
    /// object that actually tracks an instance file re-registers (<see cref="__TrackInstanceFile"/>), so the §2023:9.1.4
    /// deletion-time CLOSE burdens the GC for exactly the objects that need it.</summary>
    [GeneratedCodeCallable]
    protected CobolObject() => System.GC.SuppressFinalize(this);

    /// <summary>Record a per-object instance-file connector key for the deletion-time implicit CLOSE (§2023:9.1.4).
    /// Called from the emitted object constructor after the file registers; the FIRST tracked file re-arms the
    /// finalizer this object suppressed at construction.</summary>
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
    /// object owns. This runs on the GC finalizer THREAD, so it must NOT touch the single-thread file registries
    /// directly — it only ENQUEUES each key on the OWNING run unit's registry (<see cref="__instFilesOwner"/>;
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
