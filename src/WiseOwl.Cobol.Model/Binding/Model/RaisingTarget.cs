// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>Which of the three alternatives of the procedure-division-header RAISING phrase (ISO §2023:14.2.1) one
/// element took:
/// <code>
/// RAISING { exception-name-1                   } …
///         { [ FACTORY OF ] object-class-name-1 }
///         { interface-name-1                   }
/// </code>
/// (measured off the printed diagram, PDF page 557 / printed folio 527 — FACTORY underlined, OF not).</summary>
public enum RaisingTargetKind
{
    /// <summary>exception-name-1 — §2023:14.2.2 SR7: "a level-3 exception-name for EC-USER".</summary>
    ExceptionName,

    /// <summary>[FACTORY OF] object-class-name-1 — §2023:14.2.2 SR8: "the name of a class specified in the REPOSITORY
    /// paragraph".</summary>
    ObjectClass,

    /// <summary>interface-name-1 — §2023:14.2.2 SR9: "the name of an interface specified in the REPOSITORY
    /// paragraph". Its alternative carries no FACTORY phrase.</summary>
    Interface,
}

/// <summary>
/// ⛔ ONE ELEMENT OF THE RAISING PHRASE, AS A TUPLE — kind × subject × FACTORY, the axes
/// §2023:14.2.1 prints. One tuple per element (not parallel string lists of EC names and class names) because the
/// rules that CONSUME the phrase need FACTORY and an interface slot as subjects:
/// §2023:14.9.18.3 SR4 a)/c) and §2023:14.9.14.3 SR5 a)/c) compare "the presence or absence of the FACTORY phrase … in the
/// data description entry of identifier-1 [and] in the RAISING phrase", and SR4 b)/SR5 b) ask whether an
/// interface "conform[s] to an interface specified in the RAISING phrase". The same tuple
/// <see cref="ObjectRefDescriptor"/> gives the identifier side, so the comparison is flag-to-flag.
/// <para>⛔ A CLASS OR INTERFACE ELEMENT IS ITS SYMBOL, set where the phrase is resolved (<c>RaisingPhrase.Partition</c>, in the
/// REPOSITORY scope of the source element; <c>ImportedOoSymbols</c>, by the identity the external repository records) and never
/// looked up again. The word a phrase writes is the source element's (§2023:12.3.8.4 GR2: a specifier's AS phrase and the external
/// repository both let it differ from the class's own name), so a rule that compared or resolved the word would know only a class
/// that the same compilation group defines under that word. The group has one symbol for each class and interface it can name, so
/// two elements name one class exactly when they hold one symbol.</para>
/// </summary>
public readonly record struct RaisingTarget
{
    private RaisingTarget(RaisingTargetKind kind, string name, OoClassSymbol? cls, bool factory, OoInterfaceSymbol? iface) =>
        (Kind, Name, Class, Factory, Interface) = (kind, name, cls, factory, iface);

    /// <summary>exception-name-1, by its catalog name.</summary>
    public static RaisingTarget OfException(string name) => new(RaisingTargetKind.ExceptionName, name, null, false, null);

    /// <summary>[FACTORY OF] object-class-name-1. <paramref name="written"/> is the word the phrase writes, null for a phrase read
    /// from the external repository.</summary>
    public static RaisingTarget Of(OoClassSymbol cls, bool factory, string? written = null) =>
        new(RaisingTargetKind.ObjectClass, written ?? cls.DisplayName, cls, factory, null);

    /// <summary>interface-name-1. <paramref name="written"/> is as for a class.</summary>
    public static RaisingTarget Of(OoInterfaceSymbol iface, string? written = null) =>
        new(RaisingTargetKind.Interface, written ?? iface.DisplayName, null, false, iface);

    /// <summary>Which alternative was written.</summary>
    public RaisingTargetKind Kind { get; }

    /// <summary>The catalog name of an <see cref="RaisingTargetKind.ExceptionName"/>; for a class or an interface the name a
    /// diagnostic prints, which identifies nothing.</summary>
    public string Name { get; }

    /// <summary>The class of an <see cref="RaisingTargetKind.ObjectClass"/> element; null for the other two.</summary>
    public OoClassSymbol? Class { get; }

    /// <summary>The FACTORY phrase, only ever true for <see cref="RaisingTargetKind.ObjectClass"/>.</summary>
    public bool Factory { get; }

    /// <summary>The interface of an <see cref="RaisingTargetKind.Interface"/> element; null for the other two.</summary>
    public OoInterfaceSymbol? Interface { get; }

    /// <summary>How the element reads back in a diagnostic — the phrase as written.</summary>
    public string Spelled => Kind switch
    {
        RaisingTargetKind.ObjectClass => (Factory ? "FACTORY OF " : "") + Name,
        _ => Name,
    };
}
