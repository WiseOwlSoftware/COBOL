// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.


namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE STANDARD CLASSES OF ISO/IEC 1989:2023 CLAUSE 16 — the one place the compiler knows what they are.
///
/// <para><b>The rule.</b> §2023:16.1: "A standard class BASE shall be provided by the implementation. It may be used
/// as the root of a class hierarchy to provide standard object life-cycle function. This use is not required".
/// §2023:16.2 gives its two formal interfaces — BaseFactoryInterface (the factory method <c>New</c>, returning
/// <c>object reference active-class</c>) and BaseInterface (the instance method <c>FactoryObject</c>, returning
/// <c>object reference factory of active-class</c>) — and its NOTE says "The standard class BASE need not be
/// implemented in COBOL". It is not: its implementation is the runtime pair <c>WiseOwl.Cobol.Runtime.BASE</c> /
/// <c>__FACTORY_BASE</c>, whose names are exactly the ones the emitted-type convention
/// (<see cref="ObjectRefDescriptor.ClrTypeName"/>: sanitize + uppercase, plus
/// <see cref="NamingConvention.FactoryClassName"/>) gives the class-name BASE — so a class inheriting it, a typed
/// <c>USAGE OBJECT REFERENCE BASE</c> and a <c>FACTORY OF BASE</c> all name the runtime types with no special
/// case anywhere in the emitter.</para>
///
/// <para><b>How a source element reaches it.</b> Like every class, only through its REPOSITORY paragraph
/// (§2023:8.4.6.4; §2023:11.3.3 SR2 for INHERITS): a class-specifier <c>CLASS BASE</c> requires "information in the
/// external repository for the class" (§2023:12.3.8.3 SR6, and the implementation's own standard class is always
/// there. How a specifier and that information choose the class "is implementor-defined" (§2023:12.3.8.4 GR6): a class
/// DEFINED under the same name is the one the specifier means, whether the compilation group defines it or the external repository
/// holds it, so a program means one class whether its units are compiled together or apart; the standard class answers only a name no
/// program's definition claims (<c>ObjectClassNames</c>). Its IDENTITY, the externalized name a repository record and a run-time
/// description name it by, is <see cref="BaseIdentity"/>, which no program's class can have (<see cref="ReservedIdentityPrefix"/>), so a
/// record that names the standard class names it whatever class BASE a program defines beside it.</para>
///
/// <para><b>What it is NOT.</b> It is never in <c>OoClassTable.Classes</c> — it has no source, binds no
/// data and emits nothing — so every pass over the group's definitions is unaffected. It is reached only through
/// a base link (<see cref="OoClassSymbol.Base"/>), which is how its methods join a subclass's factory and instance
/// interfaces (§2023:9.3.9: "The subclass has all the methods defined for the inherited class definition"). A class
/// that does not inherit BASE has no New at all, which is what makes <c>INVOKE root-class "NEW"</c> the §2023:14.9.23.3
/// SR3 violation it is.</para>
/// </summary>
public static class OoStandardClasses
{
    /// <summary>The name of the standard class (§2023:16.1). Case-insensitive like every class-name (§2023:8.3.2.2).</summary>
    public const string BaseName = "BASE";

    /// <summary>The namespace of the standard class's runtime types, which begins the externalized name of each of the standard's own class and
    /// interfaces and of no other: the implementor defines "the formation and mapping rules" of an externalized name (§2023:8.3.2.2), and
    /// this one's refuse the prefix to a CLASS-ID and an INTERFACE-ID (<c>OoClassTableBuilder</c>; DOC-A.1-68).</summary>
    public const string ReservedIdentityPrefix = "WiseOwl.Cobol.Runtime.";

    /// <summary>The standard class's identity (<see cref="OoClassSymbol.ExternalizedName"/>): what a class-specifier's
    /// <c>AS "WiseOwl.Cobol.Runtime.BASE"</c>, a repository record and a run-time description name it by.</summary>
    public const string BaseIdentity = ReservedIdentityPrefix + BaseName;

    /// <summary>The runtime type of BASE's objects by its full name, as an imported class's is (<c>NamingConvention.ImportedTypeName</c>):
    /// a class the group defines under the name BASE has the emitted name <c>BASE</c>, and is another type.</summary>
    public const string BaseClrName = "global::" + BaseIdentity;

    /// <summary>The runtime type of BASE's factory object, <c>WiseOwl.Cobol.Runtime.__FACTORY_BASE</c> — the emitted-type
    /// convention's name for <see cref="BaseClrName"/>, never a second spelling of it.</summary>
    public static readonly string BaseFactoryClrName = NamingConvention.FactoryClassName(BaseClrName);

    /// <summary>The method-name of BaseFactoryInterface's factory method, as §2023:16.2 spells it (method-names compare
    /// case-insensitively, §2023:8.3.2.2, so <c>INVOKE C "NEW"</c> names it).</summary>
    public const string NewMethodName = "New";

    /// <summary>The method-name of BaseInterface's instance method, as §2023:16.2 spells it.</summary>
    public const string FactoryObjectMethodName = "FactoryObject";

    /// <summary>The runtime member that implements New: the virtual <c>__New()</c> of <c>__FACTORY_BASE</c>, which
    /// creates through the covariant <c>__Create</c> every BASE-derived factory class overrides (OO deep-dive D4). It is
    /// NOT the uppercase method-name: a COBOL <c>METHOD-ID. NEW OVERRIDE.</c> in a BASE subclass adopts it as a C#
    /// <c>override</c>, and a factory method NEW of a class outside BASE's hierarchy takes the name too (<see cref="RuntimeMemberName"/>).</summary>
    public const string NewClrName = "__New";

    /// <summary>The runtime member that implements FactoryObject: the virtual <c>__FactoryObject()</c> of
    /// <c>WiseOwl.Cobol.Runtime.BASE</c>, which a COBOL <c>METHOD-ID. FactoryObject OVERRIDE.</c> adopts as a C#
    /// <c>override</c> (its slot is named by <c>OverrideResolver.NameMethodSlots</c>). It is NOT the uppercase method-name,
    /// for the reason <see cref="NewClrName"/> is not: a class named FactoryObject may override it, and a C# member may not
    /// be named like its enclosing type (CS0542), so the slot's name is one no class-name spells.</summary>
    public const string FactoryObjectClrName = "__FactoryObject";

    /// <summary>⛔ THE RUNTIME MEMBER A METHOD-NAME OF BASE TAKES IN EVERY CLASS: the name of the C# member of <paramref name="m"/>, a class's method, when BASE has a method
    /// of that name in the same half, else null. A class that inherits BASE and, beside it, a class that is no subclass of BASE and defines the name has both methods
    /// (§2023:9.3.9), in one C# slot, which is the runtime's; so the class that defines the name writes that member whether or not such a class is in its module.</summary>
    public static string? RuntimeMemberName(OoMethodSymbol m) =>
        m.Owner is null ? null
        : m.IsFactory ? m.RosterKey == new ExternalizedMethodName(NewMethodName) ? NewClrName : null
        : m.RosterKey == new ExternalizedMethodName(FactoryObjectMethodName) ? FactoryObjectClrName : null;

    /// <summary>Whether <paramref name="m"/>'s C# member has the runtime member's shape too, no parameter and the universal class returned: a method of the name described as
    /// BASE's is (§2023:16.2: no parameter, an ACTIVE-CLASS returning item, FACTORY OF for FactoryObject). A method of the name described otherwise does not conform to BASE's (§2023:9.3.8.2.3
    /// rules 1, 4 and 5), so it is a CLR member of its own name (<see cref="OoMethodSymbol.Slot"/>) beside the runtime's in a class that inherits both.</summary>
    public static bool HasRuntimeMemberShape(OoMethodSymbol m) =>
        RuntimeMemberName(m) is not null && m.Binding is { Formals.Count: 0, Returning.Pic.ObjectRef: { IsActiveClass: true } described } && described.Factory != m.IsFactory;

    /// <summary>The interface-name of BASE's factory interface, as §2023:16.2 prints it.</summary>
    public const string BaseFactoryInterfaceName = "BaseFactoryInterface";

    /// <summary>The interface-name of BASE's object interface, as §2023:16.2 prints it.</summary>
    public const string BaseInterfaceName = "BaseInterface";

    /// <summary>The runtime type of BaseFactoryInterface, <c>WiseOwl.Cobol.Runtime.IBaseFactoryInterface</c>. An emitted type's name
    /// is its word's upper-case fold (<c>DataItem.WordIdentifier</c>), which this is not, so an interface of the group spelled like
    /// the standard one never takes its type's name.</summary>
    public const string BaseFactoryInterfaceClrName = "IBaseFactoryInterface";

    /// <summary>The runtime type of BaseInterface, <c>WiseOwl.Cobol.Runtime.IBaseInterface</c>, a name no emitted type has, as
    /// <see cref="BaseFactoryInterfaceClrName"/> is.</summary>
    public const string BaseInterfaceClrName = "IBaseInterface";

    /// <summary>The identity of the class, or with <paramref name="isInterface"/> the interface, the implementation provides that a specifier states as
    /// <paramref name="name"/>, by the name the standard gives it (ISO §2023:16.1, §2023:16.2) or by that identity; null when it is none.</summary>
    internal static string? IdentityOf(string name, bool isInterface)
    {
        ReadOnlySpan<string> standard = isInterface ? [BaseInterfaceName, BaseFactoryInterfaceName] : [BaseName];
        foreach (string own in standard)
            if (Runtime.ExternalizedNames.Same(name, own) || Runtime.ExternalizedNames.Same(name, ReservedIdentityPrefix + own))
                return ReservedIdentityPrefix + own;
        return null;
    }

    /// <summary>Build one compilation group's symbol for the standard class BASE, with its §2023:16.2 method rosters and the two
    /// interfaces its halves implement (§2023:16.2: "The implementation of the BASE class shall be described with an IMPLEMENTS
    /// clause that references the interface defined here").
    /// One per <c>OoClassTable</c> (never a shared static): a group's pass-1 marks overrides against it,
    /// and a symbol shared across compilations would carry one group's facts into the next.</summary>
    public static OoClassSymbol BuildBase()
    {
        var cls = new OoClassSymbol(Oo.OoClassTable.ImportedKey(BaseIdentity), BaseClrName, OoSymbolOrigin.Standard)
        {
            WrittenName = BaseName,
            ExternalizedName = BaseIdentity,
        };

        // §2023:16.2 BaseFactoryInterface: `Method-id. New. … 01 outObject usage object reference active-class.
        // Procedure division returning outObject.` No formal parameters.
        cls.TryAddFactoryMethod(Standard(cls, NewMethodName, StandardMethod.New, factory: true,
            returning: cls.ActiveClass(factory: false), returningName: "outObject"));

        // §2023:16.2 BaseInterface: `Method-id. FactoryObject. … 01 outFactory usage object reference factory of
        // active-class. Procedure division returning outFactory.` No formal parameters.
        cls.TryAddMethod(Standard(cls, FactoryObjectMethodName, StandardMethod.FactoryObject, factory: false,
            returning: cls.ActiveClass(factory: true), returningName: "outFactory"));
        cls.FactoryImplements.Add(BuildInterface(BaseFactoryInterfaceName, BaseFactoryInterfaceClrName, cls.FactoryMethods));
        cls.Implements.Add(BuildInterface(BaseInterfaceName, BaseInterfaceClrName, cls.Methods));
        return cls;
    }

    /// <summary>One of the two standard interfaces: a prototype for each method of <paramref name="methods"/> (BASE's half that
    /// implements it), under the member name the runtime gives that method. Its key is its identity's
    /// (<c>OoClassTable.ImportedInterfaceKey</c>), as an imported interface's is, so an interface of the group with the same word is
    /// never taken for it.</summary>
    private static OoInterfaceSymbol BuildInterface(string name, string clrName, IReadOnlyList<OoMethodSymbol> methods)
    {
        string identity = ReservedIdentityPrefix + name;
        var iface = new OoInterfaceSymbol(Oo.OoClassTable.ImportedInterfaceKey(identity), clrName, OoSymbolOrigin.Standard)
        {
            WrittenName = name,
            ExternalizedName = identity,
        };
        foreach (var m in methods)
            // A prototype has no owner and is no implementation: a call through the interface is an ordinary interface call.
            iface.TryAddPrototype(new OoMethodSymbol(m.Name, hasUsing: false, hasReturning: true, OoSymbolOrigin.Standard)
            {
                ClrName = m.ClrName,
                Binding = new OoMethodBinding
                {
                    Returning = ReturningItem(m.Binding!.Returning!.CobolName!,
                        ObjectRefDescriptor.ActiveClass(containing: null, factory: m.Standard is StandardMethod.FactoryObject)),
                },
            });
        return iface;
    }

    private static DataItem ReturningItem(string name, ObjectRefDescriptor described) =>
        new() { Level = 1, CobolName = name, ClrName = name, Pic = PicInfo.ObjectReferenceItem(described) };

    private static OoMethodSymbol Standard(OoClassSymbol owner, string name, StandardMethod which, bool factory,
        ObjectRefDescriptor returning, string returningName)
    {
        // The symbol carries the §2023:16.2 signature as a real OoMethodBinding, so every consumer that reads a method's
        // signature — override conformance (§2023:11.7.3 SR9), the crossing form of each item, the universal
        // dispatch descriptors — sees BASE's methods exactly as it sees a method written in COBOL.
        var m = new OoMethodSymbol(name, hasUsing: false, hasReturning: true, OoSymbolOrigin.Standard)
        {
            ClrName = which is StandardMethod.New ? NewClrName : FactoryObjectClrName,
            Owner = owner, IsFactory = factory, Standard = which,
        };
        m.Binding = new OoMethodBinding { Returning = ReturningItem(returningName, returning) };
        return m;
    }
}
