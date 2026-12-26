// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>Which of the three alternatives of the <c>USAGE OBJECT REFERENCE</c> general format
/// (ISO §2023:13.18.60.2) a description took — plus the "no optional phrase at all" case §2023:13.18.60.4 GR22b names
/// UNIVERSAL. The printed format is
/// <code>
/// OBJECT REFERENCE [ interface-name-1                            ]
///                  [ [ FACTORY OF ] ACTIVE-CLASS                 ]
///                  [ [ FACTORY OF ] object-class-name-1 [ ONLY ] ]
/// </code>
/// (rendered from the canonical PDF, printed folio 503 — the bracket pair encloses three stacked
/// alternatives, so at most one is written).</summary>
public enum ObjectRefKind
{
    /// <summary>No optional phrase — §2023:13.18.60.4 GR22b: "If none of the optional phrases is specified,
    /// this data item is called a universal object reference. Its content may be a reference to any
    /// object."</summary>
    Universal,

    /// <summary>interface-name-1 — §2023:13.18.60.4 GR22c: "If interface-name-1 is specified, the object
    /// referenced by this data item shall implement interface-1." Neither FACTORY nor ONLY may accompany it:
    /// this alternative of the general format carries no such phrase.</summary>
    Interface,

    /// <summary>object-class-name-1, optionally FACTORY OF and/or ONLY — §2023:13.18.60.4 GR22d.</summary>
    ObjectClass,

    /// <summary>ACTIVE-CLASS, optionally FACTORY OF — §2023:13.18.60.4 GR22e: "the object referenced by this
    /// data item shall be of the same class as the object that was used to invoke the method in which this
    /// data description entry is specified". §2023:13.18.60.3 SR16 confines it to a factory definition, an
    /// instance definition, or the linkage or local-storage section of a method definition.</summary>
    ActiveClass,
}

/// <summary>
/// ⛔ THE OBJECT-REFERENCE DESCRIPTION, AS A TUPLE — the four INDEPENDENT axes ISO §2023:13.18.60.2 prints
/// (<see cref="Kind"/> × <see cref="Factory"/> × <see cref="Only"/> × <see cref="Name"/>), carried on
/// <see cref="PicInfo.ObjectRef"/> for every category-<c>ObjectReference</c> item.
/// <para>
/// It replaced a single nullable <c>string? ObjectClassName</c>. That scalar could spell only
/// "universal" (null) and "some name" (non-null): ACTIVE-CLASS and ONLY had no grammar alternative and were
/// REJECTED OUTRIGHT as legal COBOL-2002+ source, FACTORY OF was loud-staged, and the KIND was re-derived
/// downstream by asking the class table twice — so every one of §2023:14.9.39.3's SET Format-5 rules that
/// DISCRIMINATES on an unmodelled axis (SR10 b/c, SR11, SR12 a1/a3/b/c, SR13, SR14) had no expressible
/// subject. Consumers now ASK this descriptor instead of guessing, which is also what retires the
/// "universal" test being spelled "no class name recorded" — a test that is equally true of a factory, an
/// interface or an ACTIVE-CLASS reference and so misdiagnosed them the moment they became declarable.
/// </para>
/// <para>
/// <b>The GR22 reading of each axis</b> (§2023:13.18.60.4 GR22 — "It shall contain either null or a reference to an
/// object, subject to the following rules"): b) no phrase ⇒ any object; c) interface-name-1 ⇒ an object that
/// IMPLEMENTS it; d) object-class-name-1 ⇒ d)1. without ONLY, that class OR A SUBCLASS (d)1.a. its factory
/// object when FACTORY is written, d)1.b. an instance object otherwise), d)2. with ONLY, EXACTLY that class
/// (d)2.a. factory, d)2.b. instance); e) ACTIVE-CLASS ⇒ the class of the object that invoked the containing
/// method (e)1. its factory object when FACTORY is written, e)2. an instance object otherwise).
/// </para>
/// </summary>
/// <param name="Kind">Which general-format alternative was written.</param>
/// <param name="Name">
/// The class or interface this reference is STATICALLY BOUND to, uppercase-insensitive as written:
/// interface-name-1 for <see cref="ObjectRefKind.Interface"/>, object-class-name-1 for
/// <see cref="ObjectRefKind.ObjectClass"/>, and — for <see cref="ObjectRefKind.ActiveClass"/> — the CONTAINING
/// class when the entry is written in a factory definition, an instance definition, or a method definition of a
/// class — and NULL when it is written in a method PROTOTYPE of an interface definition, which §2023:13.18.60.3 SR16 also
/// admits (a prototype is a method definition) and which has no class: the description is then owner-less
/// (<see cref="ActiveClass"/>). Otherwise null ONLY for <see cref="ObjectRefKind.Universal"/>. Carrying the containing class here is what lets §2023:14.9.39.3 SR12b.2
/// ("the class containing the data item referenced by identifier-4 shall be the same class or a subclass of
/// …") be asked of the descriptor rather than re-derived from the binder's ambient state at each use.
/// </param>
/// <param name="Factory">The FACTORY OF phrase (GR22 d)1.a./d)2.a./e)1.) — the item holds a class's FACTORY
/// object, never an instance. Never true for <see cref="ObjectRefKind.Interface"/> or
/// <see cref="ObjectRefKind.Universal"/>: their general-format alternatives carry no FACTORY phrase.</param>
/// <param name="Only">The ONLY phrase (GR22 d)2.) — the referenced object is of EXACTLY the named class, not a
/// subclass. Legal only on the object-class-name-1 alternative.</param>
/// <param name="Formal">True when <paramref name="Name"/> is a PARAMETER-NAME of the parameterized class or interface
/// definition being bound as itself (OO deep-dive D12 determination 6). ISO §2023:11.3.4 GR6: "Parameter-name-1
/// may be specified within this class definition only where an object-class-name or an interface-name is permitted", so a
/// formal description takes the alternative its REPOSITORY specifier declares (<see cref="ObjectRefKind.ObjectClass"/> for
/// <c>CLASS T</c>, <see cref="ObjectRefKind.Interface"/> for <c>INTERFACE T</c>) — it IS that alternative — while the class
/// or interface it names is each expansion's actual (§2023:9.3.8.2.4: "treated as if the actual parameter classes or interfaces
/// were substituted for the parameters throughout the class definition"). So every question about the description that
/// turns on WHICH class or interface it names is the expansion's, and every other one (the alternative itself, the FACTORY
/// and ONLY axes, the identity of two references to one parameter-name) is asked of the skeleton. Only a skeleton's own
/// binders produce one: an expansion's re-parsed text has every formal replaced, and nothing emits a
/// skeleton.</param>
/// <param name="Identity">The EXTERNALIZED name of the class or interface <paramref name="Name"/> resolved to where the
/// description was written (ISO §2023:11.3.4 GR1, §2023:11.6.4 GR1: the name "that is externalized to the operating environment";
/// DESIGN-external-repository §6.4) — null for a universal description, a FORMAL one, and one whose name resolved to
/// nothing. A word is per source element and a class's emitted name per group, so what two separately compiled groups
/// agree on is this identity: the readers that hold no class table
/// (<c>PrototypeSignatures.Identity</c> over <c>ActivationDescriptions.Of(item, null)</c>, and <see cref="KeyText"/>) spell it. It is a
/// function of <paramref name="Name"/> over the group's one class table, so it is NOT part of the description's equality
/// (<see cref="Equals(ObjectRefDescriptor)"/>): two descriptions of one class are one description whoever built them. The
/// descriptor names the class by identity and never holds its symbol, because <c>Binding.Model</c> may not reference
/// <c>Compiler.Oo</c> (the allowed edges of DESIGN-architecture-review §8.1).</param>
/// <param name="ClrName">The emitted CLR type name of the class or interface (<c>OoClassSymbol.ClrName</c>): the word's
/// upper-case fold (<c>DataItem.WordIdentifier</c>) for a class of the compilation group, so null stands for it, and the FULL
/// name under <c>global::</c> for one IMPORTED from another assembly (DESIGN-external-repository §10.1). Like
/// <paramref name="Identity"/> a function of <paramref name="Name"/> over the class table, so not part of the equality.</param>
/// <param name="Carried">The class <paramref name="Name"/> names is CARRIED (<c>OoClassSymbol.IsCarried</c>): an
/// object of it may be of a class that carries its definitions as a copy and does not derive from its emitted type (every
/// class that is not FINAL, since a module compiled later may copy it), so a
/// reference that admits a subclass is typed by the class's interface (<see cref="Class"/>). A function of
/// <paramref name="Name"/> over the class table like <paramref name="Identity"/>, so not part of the equality.</param>
/// <param name="Standard">The class <paramref name="Name"/> names is the standard class BASE (<c>OoSymbolOrigin.Standard</c>, §2023:16.1), which the runtime declares:
/// a function of <paramref name="Name"/> over the class table like <paramref name="Identity"/>, so not part of the equality.</param>
/// <param name="DisplayName">The class or interface name as the program wrote it, for a message: <paramref name="Name"/> is the
/// comparison key, which below ISO COBOL-2023 holds a private-use stand-in for a character the edition does not fold
/// (§2002:8.1.2.1 GR4c). Null when no written spelling is known apart from the key. Like <paramref name="Identity"/> a function of
/// <paramref name="Name"/> over the class table, so not part of the equality.</param>
public readonly record struct ObjectRefDescriptor(ObjectRefKind Kind, string? Name, bool Factory, bool Only,
    bool Formal = false, string? Identity = null, string? ClrName = null, bool Carried = false, bool Standard = false,
    string? DisplayName = null)
{
    /// <summary>⛔ The class or interface name written was refused where it is written (COBOL0813, or the object-view's own rule): the item is an
    /// object reference, and no rule can say of which class. So a rule that asks its CLASS (a method or a property of it, a relation of two
    /// classes) is not asked, and one that asks whether it is an object reference is. Not part of the equality.</summary>
    public bool NameRefused { get; init; }

    /// <summary>The name a message prints: the word as written, else the key itself.</summary>
    public string? Written => DisplayName ?? Name;

    /// <summary>Equality over the four ISO axes and the formal marker; <see cref="Identity"/> is excluded (see its parameter).</summary>
    public bool Equals(ObjectRefDescriptor other) =>
        Kind == other.Kind && Name == other.Name && Factory == other.Factory && Only == other.Only && Formal == other.Formal;

    public override int GetHashCode() => HashCode.Combine(Kind, Name, Factory, Only, Formal);

    /// <summary>This description with the class or interface its name resolved to (<see cref="Identity"/>,
    /// <see cref="ClrName"/>); <paramref name="clrName"/> is null for a symbol of the compilation group.</summary>
    public ObjectRefDescriptor Resolved(string identity, string? clrName) => this with { Identity = identity, ClrName = clrName };

    /// <summary>The bare <c>USAGE OBJECT REFERENCE</c> — §2023:13.18.60.4 GR22b.</summary>
    public static ObjectRefDescriptor Universal { get; } = new(ObjectRefKind.Universal, null, false, false);

    /// <summary><c>USAGE OBJECT REFERENCE interface-name-1</c> — GR22 c).</summary>
    public static ObjectRefDescriptor Interface(string name) => new(ObjectRefKind.Interface, name, false, false);

    /// <summary><c>USAGE OBJECT REFERENCE [FACTORY OF] object-class-name-1 [ONLY]</c> — GR22 d).</summary>
    public static ObjectRefDescriptor ObjectClass(string name, bool factory = false, bool only = false)
        => new(ObjectRefKind.ObjectClass, name, factory, only);

    /// <summary>A description written with a PARAMETER-NAME of the definition being bound as itself (see
    /// <see cref="Formal"/>): the alternative its REPOSITORY specifier declares — the interface-name alternative for
    /// <c>INTERFACE parameter-name</c>, which carries neither FACTORY OF nor ONLY — with the phrases as written.</summary>
    public static ObjectRefDescriptor FormalParameter(string parameterName, bool isInterface, bool factory, bool only)
        => isInterface ? new(ObjectRefKind.Interface, parameterName, false, false, Formal: true)
            : new(ObjectRefKind.ObjectClass, parameterName, factory, only, Formal: true);

    /// <summary><c>USAGE OBJECT REFERENCE [FACTORY OF] ACTIVE-CLASS</c> — GR22 e). <paramref name="containing"/>
    /// is the class the entry is written in: a factory definition, an instance definition, or a method definition of
    /// a class (§2023:13.18.60.3 SR16). It is NULL for the one SR16 placement that has no class — a method PROTOTYPE of an
    /// interface definition (a prototype IS a method definition, §2023:10.6.1 NOTE): the description is OWNER-LESS there,
    /// and rightly so, because the class whose object the phrase names is a property of the activation (GR22 e)), not
    /// of the description (§2023:9.3.8.2.3 GR2d compares only the phrase and the FACTORY presence).</summary>
    public static ObjectRefDescriptor ActiveClass(string? containing, bool factory = false)
        => new(ObjectRefKind.ActiveClass, containing, factory, false);

    /// <summary>True for an ACTIVE-CLASS description: the class it names is the ACTIVATION's (GR22 e)), so it crosses
    /// the method ABI as the universal object type and is viewed as its containing class inside the body (see
    /// <c>OoSignatureNodes.FormalCrossingType</c>) — one wire type for the method, every override of it and every
    /// interface prototype it implements.</summary>
    public bool IsActiveClass => Kind is ObjectRefKind.ActiveClass;

    /// <summary>True for the bare form — GR22 b), "its content may be a reference to any object". This is the
    /// ONE place "universal" is decided ("no class name recorded" is not the test,
    /// being equally true of every other shape).</summary>
    public bool IsUniversal => Kind is ObjectRefKind.Universal;

    /// <summary>⛔ The class a reference of this description is typed by, as the carrier holds it (<see cref="Carrier.ObjectReference"/>): its emitted type name, and which
    /// runtime type of the standard class BASE it is when <see cref="Standard"/>. Universal → <c>CobolObject</c> (D-U1). Otherwise the name mapping the ClassUnit emission convention
    /// uses (<c>DataItem.WordIdentifier</c> — two spellings of one COBOL word are one class, §2023:8.1.3.2 GR3), plus
    /// behind <c>NamingConvention.FactoryClassName</c> when FACTORY OF was written, because a factory object's emitted
    /// type is the sibling singleton class (design D11), not the instance class. ACTIVE-CLASS emits its
    /// CONTAINING class: GR22 e) admits that class or, through inheritance of the method, a subclass — both of
    /// which are assignable to it, so the containing class is the sound static bound. A <see cref="Carried"/> class's
    /// reference that admits a subclass (all but ONLY, GR22 d)2.) is its class or factory INTERFACE, which every class
    /// carrying a copy of it implements.</summary>
    public ClassRef Class
    {
        get
        {
            if (Kind is ObjectRefKind.Universal || Name is null) return new(UniversalClrName);
            string cls = ClrName ?? DataItem.WordIdentifier(Name);
            if (IsCarriedInterface)
                return new(Factory ? NamingConvention.FactoryInterfaceName(cls) : NamingConvention.ClassInterfaceName(cls));
            return new(Factory ? NamingConvention.FactoryClassName(cls) : cls, !Standard ? StandardClass.None : Factory ? StandardClass.BaseFactory : StandardClass.Base);
        }
    }

    /// <summary>True when <see cref="Class"/> is a carried class's interface (see <see cref="Carried"/>).</summary>
    private bool IsCarriedInterface => Carried && !Only && Kind is ObjectRefKind.ObjectClass or ObjectRefKind.ActiveClass;

    /// <summary>The emitted C# type of a universal object reference (D-U1) — the runtime root every emitted class derives
    /// from. The ONE spelling <see cref="Class"/> and the method ABI's return-type projection
    /// (<c>OoSignatureNodes.ReturnProjection</c>) both read.</summary>
    public const string UniversalClrName = "CobolObject";

    /// <summary>True when the emitted C# type is an INTERFACE (<c>OoEmitter.EmitInterfaceUnit</c>) — the one description
    /// kind C# cannot convert to <see cref="UniversalClrName"/> without a cast (a class type converts up implicitly; an
    /// interface type to a class type does not, CS0266), and so the one a COVARIANT RETURN needs the explicit
    /// conversion for: §2023:9.3.8.2.3 GR5a admits ANY object reference where interface-2's returning item is
    /// universal.</summary>
    public bool IsClrInterface => Kind is ObjectRefKind.Interface || IsCarriedInterface;

    /// <summary>How the description reads back in a diagnostic — the phrases as written, so a message never
    /// has to say "universal" about a typed reference. The ONE spelling is the run-time
    /// operand's (<see cref="ObjectReferenceOperand.Spelled"/>), which the §2023:14.9.39.3 table's own refusals read.</summary>
    public string Spelled => new ObjectReferenceOperand(RuntimeKind, Name, Factory, Only, null, null, DisplayName).Spelled;

    /// <summary>The run-time kind of this description (<see cref="ObjectReferenceKind"/>) — the ONE mapping between the
    /// compiler's and the runtime's names for the four §2023:13.18.60.2 alternatives.</summary>
    public ObjectReferenceKind RuntimeKind => Kind switch
    {
        ObjectRefKind.Universal => ObjectReferenceKind.Universal,
        ObjectRefKind.Interface => ObjectReferenceKind.Interface,
        ObjectRefKind.ActiveClass => ObjectReferenceKind.ActiveClass,
        _ => ObjectReferenceKind.ObjectClass,
    };

    /// <summary>⛔ WHAT THE TYPE-IDENTITY KEY SAYS OF THE REFERENCE (<c>StrongTypeModel.TypeIdentityKey</c>, compared across separately compiled programs): the alternative of the
    /// general format, its phrases, and the class or interface by its EXTERNALIZED name (<see cref="Identity"/>). "The same … USAGE clauses" (§2023:8.5.3.1) are clauses that name the
    /// same class, and two compilation groups agree on nothing else of it: its word is per source element, and its emitted type per group (§2023:8.3.2.2; kb/Work PB9742).</summary>
    public string KeyText => $"{Kind}{(Factory ? " FACTORY" : "")}{(Only ? " ONLY" : "")}{((Identity ?? Name) is { } named ? $" \"{CobolNames.Fold(named)}\"" : "")}";

    /// <summary>The general-format phrase text, for a message that must echo the description verbatim.</summary>
    public override string ToString() => Kind switch
    {
        ObjectRefKind.Universal => "OBJECT REFERENCE",
        ObjectRefKind.Interface => $"OBJECT REFERENCE {Written}",
        ObjectRefKind.ActiveClass => $"OBJECT REFERENCE {(Factory ? "FACTORY OF " : "")}ACTIVE-CLASS",
        _ => $"OBJECT REFERENCE {(Factory ? "FACTORY OF " : "")}{Name}{(Only ? " ONLY" : "")}",
    };
}
