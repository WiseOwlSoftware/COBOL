// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Repository;

/// <summary>
/// The identity of one published unit (docs/rearchitecture/DESIGN-external-repository.md §5.3, §6.2):
/// its kind, its user-defined word and its externalized name (ISO §2023:8.3.2.2, §2023:8.13), carried by the unit's host-entry
/// class — a program, a function or a prototype — or by its public CLR type — a class or an interface. Every unit of a
/// module carries one whether or not the module carries signatures (§2023:7.1), and the assembly's
/// <see cref="CobolRepositoryAttribute.Units"/> index lists the same rows.
/// <para>Like every attribute of the repository schema it is <c>sealed</c>, not inherited, takes its identity in one
/// constructor and every other fact as a named property of a primitive, <c>string</c>, array or <c>int</c>-backed enum
/// type, and references no <c>System.Type</c>, so a reader decodes it from metadata without loading the assembly (§6).</para>
/// </summary>
/// <param name="kind">What the unit is.</param>
/// <param name="name">The unit's user-defined word as declared (the program-name, user-function-name, class-name or
/// interface-name); the word <see cref="CobolRepositoryAttribute.Units"/> lists.</param>
/// <param name="externalizedName">The unit's externalized name as formed (DOC-A.1-68), compared by the Annex C fold.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
[AttributeUsage(AttributeTargets.Class | AttributeTargets.Interface, Inherited = false, AllowMultiple = false)]
public sealed class CobolUnitAttribute(RepositoryUnitKind kind, string name, string externalizedName) : Attribute
{
    /// <summary>What the unit is.</summary>
    public RepositoryUnitKind Kind { get; } = kind;

    /// <summary>The unit's user-defined word as declared.</summary>
    public string Name { get; } = name;

    /// <summary>The unit's externalized name as formed.</summary>
    public string ExternalizedName { get; } = externalizedName;

    // The signature facts of ISO §2023:8.13 that belong to the unit rather than to a formal, written only by a module built with
    // --repository-update on (§2023:7.1, §2023:9.1). A currency and a RAISING element are structured values, so each is flattened into
    // parallel arrays of one length (§2023:6.2 rule 3); absent arrays are an empty list.

    /// <summary>The entry convention (§2023:8.13 "the entry convention of the source unit"); written whenever the module carries
    /// signatures.</summary>
    public string? EntryConvention { get; set; }

    /// <summary>Whether the DECIMAL-POINT IS COMMA clause is specified in the source unit (§2023:8.13).</summary>
    public bool DecimalPointIsComma { get; set; }

    /// <summary>The currency symbols the source unit defines (§2023:8.13), ordered by symbol; one per element of
    /// <see cref="CurrencyText"/> and <see cref="CurrencyClass"/>.</summary>
    public char[]? CurrencySymbol { get; set; }

    /// <summary>The currency string each symbol stands for (ISO §2023:12.3.7.4 GR13).</summary>
    public string[]? CurrencyText { get; set; }

    /// <summary>The class of the literal that defined each currency string (ISO §2023:12.3.7.3 SR28).</summary>
    public RepositoryLiteralClass[]? CurrencyClass { get; set; }

    /// <summary>The kind of each element of the PROCEDURE DIVISION header's RAISING phrase (§2023:8.13 "the exceptions that may be
    /// raised"); one per element of <see cref="RaisingIdentity"/> and <see cref="RaisingFactory"/>.</summary>
    public RepositoryRaisingKind[]? RaisingKind { get; set; }

    /// <summary>Each RAISING element's identity: an exception-name as written, or the externalized name of the class or
    /// interface it resolved to in the publishing element (DESIGN-external-repository §6.4).</summary>
    public string[]? RaisingIdentity { get; set; }

    /// <summary>Each RAISING element's FACTORY phrase.</summary>
    public bool[]? RaisingFactory { get; set; }

    // The facts of a class or an interface (§2023:6.1 ClassRecord), written only with the signatures. Every other class identity
    // is its externalized name (DESIGN-external-repository §6.4); the factory is a CLR type of its own, named here by its
    // type name in this type's namespace, never by a System.Type (§2023:6.2 "Anchoring").

    /// <summary>CLASS-ID … IS FINAL (ISO §2023:11.3.4 GR3: the class shall not be a superclass).</summary>
    public bool Final { get; set; }

    /// <summary>The externalized names of the class's superclasses, in the order its INHERITS clause writes them (ISO §2023:11.3.2;
    /// §2002:9.3.5 GRL2.2 inspects them in that order); absent for a root class and for an interface.</summary>
    public string[]? Superclasses { get; set; }

    /// <summary>The externalized name of the superclass whose type the class's type derives from, when that is not the first of
    /// <see cref="Superclasses"/>: the class carries every other class of its lineage as a copy (multiple inheritance),
    ///so this says which type of its derivation renders each superclass's methods; absent otherwise.</summary>
    public string? EmittedBase { get; set; }

    /// <summary>An object of a class whose type does not derive from this class's may be an object of it: the class is not FINAL, so a
    /// class of a module compiled later may carry it as a copy of its definitions (multiple inheritance), or a class of its own compilation
    /// does. Its module declares its class and factory interfaces, and every reference to it that admits a subclass is typed by
    /// them.</summary>
    public bool Carried { get; set; }

    /// <summary>The method names an unqualified SUPER in the class's object methods searches for (ISO §2023:8.4.3.8.4 GR3: the answer
    /// depends on the runtime class), so a subclass compiled in another module can ask whether its lineage changes the answer;
    /// absent when there is none.</summary>
    public string[]? SuperSearches { get; set; }

    /// <summary>The same as <see cref="SuperSearches"/> for the class's factory methods.</summary>
    public string[]? FactorySuperSearches { get; set; }

    /// <summary>The externalized names of the interfaces the class's object IMPLEMENTS (ISO §2023:11.8.2), or that an interface
    /// INHERITS (ISO §2023:11.6.2), in the order written.</summary>
    public string[]? Implements { get; set; }

    /// <summary>The externalized names of the interfaces the class's FACTORY IMPLEMENTS (ISO §2023:11.4.2), in the order written.</summary>
    public string[]? FactoryImplements { get; set; }

    /// <summary>The name of the CLR type that is the class's factory, in this type's namespace; its methods carry the
    /// factory methods' <see cref="CobolMethodAttribute"/>s and its own <see cref="CobolPropertyAttribute"/>s.</summary>
    public string? FactoryType { get; set; }

    // An EXPANSION of a parameterized class or interface (kind Expansion; ISO §2023:9.3.12, §2023:9.3.13; DESIGN-external-repository §10.5):
    // which definition it expands, with which actuals, the key that says what it MEANS and where it lives. Every identity is an
    // externalized name (§2023:6.4).

    /// <summary>The externalized name of the parameterized definition this unit expands (ISO §2023:12.3.8.4 GR5 / GR8).</summary>
    public string? ExpandsDefinition { get; set; }

    /// <summary>The externalized names of the actual parameters, in USING order.</summary>
    public string[]? ExpandsActuals { get; set; }

    /// <summary>The expansion's key: a SHA-256, in lower-case hexadecimal, over everything that decides what the expansion means
    /// (the skeleton, its compile state, the records of everything it names). Two expansions with one key are the same class.</summary>
    public string? ExpansionKey { get; set; }

    /// <summary>The labeled digest of each component the <see cref="ExpansionKey"/> is made of (<c>label=digest</c>, in a fixed order):
    /// the definition, the skeleton's source, its compile state, each resolution and each actual. A compilation that finds the expansion
    /// stale compares them with its own to name the first component that changed.</summary>
    public string[]? ExpansionParts { get; set; }

    /// <summary>The simple name of the assembly each class or interface the expansion names lived in when it was made: the
    /// definition's specifier resolutions in their order, then the actuals in USING order; empty for one the standard supplies. The
    /// <see cref="ExpansionKey"/> hashes a class's record and not its home, so an expansion serves a compilation only when these are the
    /// homes of the classes that compilation names.</summary>
    public string[]? ExpansionHomes { get; set; }

    /// <summary>The expansion is the only unit of its own assembly (its code names no class or interface of the expanding
    /// group); otherwise it lives in the expanding group's assembly.</summary>
    public bool ExpansionOwnAssembly { get; set; }
}
