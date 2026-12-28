// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>One method of a class roster (ISO §2023:11.7): the COBOL name, the emitted C# method name, the header
/// USING/RETURNING presence recorded at pass-1, and, filled by <c>OoDataBinder.BindMethodData</c> at class
/// bind time (before any statement binds, so every INVOKE site in the group sees the full signature), the
/// resolved formal list, RETURNING item, and data roots.</summary>
public sealed record OoMethodSymbol
{
    /// <summary>A method of origin <paramref name="origin"/>: <see cref="OoSymbolOrigin.Source"/> (a METHOD-ID of this group, whose
    /// definition the bind session's source map holds), <see cref="OoSymbolOrigin.Standard"/> (the standard class BASE's,
    /// ISO §2023:16.2), <see cref="OoSymbolOrigin.Imported"/> (read from an assembly of the external repository)
    /// or <see cref="OoSymbolOrigin.Generated"/> (a PROPERTY clause's accessor, ISO §2023:13.18.42).</summary>
    public OoMethodSymbol(string name, bool hasUsing, bool hasReturning, OoSymbolOrigin origin)
    {
        (Name, HasUsing, HasReturning, Origin) = (name, hasUsing, hasReturning, origin);
    }

    /// <summary>The COBOL method name (an accessor's is its pinned GET/SET family name, ISO §2023:11.7.4 GR1a).</summary>
    public string Name { get; }

    /// <summary>Whether the PROCEDURE DIVISION header has a USING phrase (an accessor's formal for a SET).</summary>
    public bool HasUsing { get; }

    /// <summary>Whether the PROCEDURE DIVISION header has a RETURNING phrase (an accessor's result for a GET).</summary>
    public bool HasReturning { get; }

    /// <summary>Where this method came from (<see cref="OoSymbolOrigin"/>): the one question every consumer asks, never "has it a
    /// definition". It pairs <see cref="OoClassSymbol.Origin"/>: a method is <see cref="OoSymbolOrigin.Source"/> exactly
    /// when it has a METHOD-ID definition, which the bind session's <c>SourceMap.Of</c> answers; a standard, a generated
    /// and an imported method have no body to bind and no position of their own, so asking for one is a loud internal error.</summary>
    public OoSymbolOrigin Origin { get; }

    /// <summary>The name this method is externalized under (ISO §2023:11.7.4 GR1b): "the name is
    /// method-name-1. However, literal-1, if specified, is the name of method that is externalized to the
    /// operating environment"). It defaults to <see cref="Name"/>, and it is the roster key: §2023:14.9.23.2
    /// gives INVOKE no word form for the method at all (only literal-1 or identifier-2) and §2023:14.9.23.4
    /// GR2 a) resolves that literal "as described in 8.3.2.2, User-defined words", i.e. against the
    /// externalized name. Keying the roster here also realizes §2023:11.7.3 SR9's "if method-name-1 OR
    /// literal-1 is the same as a method-name inherited or implemented" without a second lookup path.</summary>
    public string ExternalizedName { get => _externalizedName ?? Name; init => _externalizedName = value; }
    private readonly string? _externalizedName;

    /// <summary>The method's name as a message prints it where the name, not the METHOD-ID paragraph, is meant: the literal of an AS phrase
    /// that gives another name than the word, else the word as written.</summary>
    public string InvokedName => new ExternalizedMethodName(Name) == RosterKey ? DisplayName : ExternalizedName;

    /// <summary><see cref="ExternalizedName"/> as the roster key every class and interface roster is keyed by
    /// (<see cref="ExternalizedMethodName"/>).</summary>
    public ExternalizedMethodName RosterKey => new(ExternalizedName);

    /// <summary>The CLR member the method is presented by (<see cref="MethodSlotKey"/>), stated without its C# name: every walk that asks what
    /// C# dispatch of a member reaches (<see cref="OoClassSymbol.BaseCallReach"/>, <see cref="OoClassSymbol.CopyRenders"/>) compares it, because a
    /// class can inherit two methods of one name that do not conform to each other, and those are two members (§2023:9.3.6). An override has the
    /// member of the method it overrides (<see cref="OverriddenRoot"/>). Read once every restricted pointer has its prototype, as the C# names are.</summary>
    public MethodSlotKey Slot => _slot ??= new(RosterKey, IsFactory,
        !HasRuntimeMember && OverriddenRoot.Binding is { } described ? WiseOwl.Cobol.Compiler.Binding.Model.MethodSignatureKey.Digest(described) : "");
    private MethodSlotKey? _slot;

    /// <summary>The key a UNIVERSAL dispatch selects this method by: §2023:8.3.2.2 1) treats a universal
    /// INVOKE's method-name "as a COBOL word that maps to the externalized name of the method to be invoked", so the
    /// key is <see cref="ExternalizedName"/>, the same roster key the typed path resolves by, under the one
    /// case-insensitive word mapping the invocation side applies (<see cref="WiseOwl.Cobol.Runtime.Control.CobolObject.NormalizeMethodName"/>,
    /// the Annex C fold, <see cref="WiseOwl.Cobol.Runtime.CobolNames"/>). Never <see cref="Name"/>: an AS phrase replaces it.</summary>
    public string DispatchKey => WiseOwl.Cobol.Runtime.Control.CobolObject.NormalizeMethodName(ExternalizedName);

    /// <summary>The emitted CLR method name: the module's ABI, the same for every backend and the one the
    /// repository records (<c>MethodRecord.ClrName</c>). Starts as the sanitized-uppercase COBOL name; an OVERRIDE adopts
    /// its base slot's name verbatim (C# requires the override member name to match), and a collision with
    /// the owning class's type name (C# CS0542) or an emitted field takes a deterministic suffix, always a
    /// SYMBOL-level rename so every INVOKE site in the group follows automatically (§2023:8.3.2.2: the
    /// user-word→externalized-name mapping is implementor-defined).</summary>
    public required string ClrName { get; set; }

    /// <summary>The class that declares this method (set at pass-1): the marshaling qualifier for the
    /// formal's class-level statics (numeric profiles) at CONTENT-conversion call sites.</summary>
    public OoClassSymbol Owner { get; set; } = null!;

    /// <summary>The method's checking slice (<see cref="MethodChecking"/>): §2023:14.9.23.4 GR7c's EC-OO-UNIVERSAL half
    /// at the method's procedure division header, §2023:14.8.4.1's activated-method EC-EXTERNAL mask and automatic propagation
    /// (§2023:7.3.21.4 GR1/GR3), written by <c>CheckingFold</c> once every method symbol exists and before any
    /// method body binds, and read by the binder and by the lowering (<c>UniversalDispatchEmitter</c>).
    /// <para>It is folded in the binder and not in the lowering because code generation owns no TurnState: every
    /// <c>&gt;&gt;TURN</c> query in the compiler lives in the binder and code generation consumes only the results. Reading
    /// TurnState from an emitter would be a second mechanism for a job the binder already does.</para></summary>
    public MethodChecking Checking { get; set; } = MethodChecking.None;

    /// <summary>True for a FACTORY method (§2023:11.4): the SELF/SUPER roster selector and diagnostic wording;
    /// its formals' profiles/statics live on the FACTORY class, so CONTENT-conversion call sites qualify by
    /// <see cref="OoClassSymbol.FactoryClrName"/>.</summary>
    public bool IsFactory { get; init; }

    /// <summary>The emitted C# type that declares this method's formals' profile statics: the FACTORY class of
    /// <see cref="Owner"/> for a factory method, its instance class otherwise, and for a prototype the interface that declares it
    /// (<see cref="DeclaringInterface"/>), whichever interface the reference it is invoked through is described with (§2023:9.3.10: an interface
    /// has the inherited one's method specifications). The one place that choice is made, whatever the call form.</summary>
    public ClrTypeName ProfileOwnerClrName => DeclaringInterface is { } declaring ? declaring.ClrName : IsFactory ? Owner.FactoryClrName : Owner.ClrName;

    /// <summary>The interface whose definition declares this method prototype; null for a method of a class. Set once, as the interface takes the prototype
    /// (<c>OoInterfaceSymbol.TryAddPrototype</c>).</summary>
    public OoInterfaceSymbol? DeclaringInterface { get; internal set; }

    /// <summary>METHOD-ID … OVERRIDE (§2023:11.7.3 SR3/SR4a): an explicit override declaration. Redefining an inherited
    /// method without it violates SR4a, COBOL0837 (an error; under <c>--permissive</c> a warning, and the override is
    /// inferred from the name). A prototype that writes the phrase breaks SR2 (4212) and not SR4b, whose condition is that
    /// the phrase is not specified.</summary>
    public bool HasOverride { get; init; }

    /// <summary>METHOD-ID … [IS] FINAL (§2023:11.7.4 GR3, shall not be overridden; 0839 on the attempt). Emits
    /// C# <c>sealed override</c> (or a non-virtual fresh slot at a root).</summary>
    public bool IsFinal { get; init; }

    /// <summary>The property-accessor identity (§2023:11.7/§2023:13.18.42): 'G'/'S' for a GET/SET
    /// accessor of <see cref="PropertyName"/> (explicit <c>METHOD-ID. GET|SET PROPERTY p</c> or synthesized
    /// from a PROPERTY clause), '\0' for an ordinary named method. Accessor rosters key by the pinned
    /// implementor-defined names <c>__GET_&lt;P&gt;</c>/<c>__SET_&lt;P&gt;</c> (§2023:11.7.4 GR1a, the `__`
    /// cannot-collide rule), so override/0829/implements machinery applies to accessors unchanged.</summary>
    public char Accessor { get; init; }
    public string? PropertyName { get; init; }

    /// <summary>The word this group wrote for the method (<c>CobolWordRule.WrittenSpelling</c>): the METHOD-ID's method-name, the
    /// property-name of a property method, or the data-name a PROPERTY clause's accessor is generated from as its entry wrote it;
    /// null for a standard or imported method, which no word of this group declares.</summary>
    public string? WrittenName { get; init; }

    /// <summary>The name a diagnostic prints for <see cref="Name"/>: the method-name as written (<see cref="WrittenName"/>, which at 2002
    /// differs from the comparison spelling for a letter Annex D does not fold); for an accessor, the implementor-defined roster name
    /// (§2023:11.7.4 GR1a) formed from the property-name as written, so no stand-in reaches the message either.</summary>
    public string DisplayName => (Accessor, WrittenName) switch
    {
        (_, null) => Name,
        ('G', var w) => NamingConvention.GetAccessorName(w),
        ('S', var w) => NamingConvention.SetAccessorName(w),
        (_, var w) => w,
    };

    /// <summary>The method as the SOURCE names it, for a diagnostic: <c>GET PROPERTY p</c> / <c>SET PROPERTY p</c>
    /// for an accessor (whose <see cref="Name"/> is the implementor-defined roster name of §2023:11.7.4 GR1a), never
    /// written by the user), else the method-name.</summary>
    public string SourceName => Accessor switch
    {
        'G' => $"GET PROPERTY {WrittenName ?? PropertyName}",
        'S' => $"SET PROPERTY {WrittenName ?? PropertyName}",
        _ => DisplayName,
    };

    /// <summary>Which method of the standard class BASE this is (ISO §2023:16.2, its factory interface's New, its
    /// object interface's FactoryObject), or <see cref="StandardMethod.None"/> for every method written in the
    /// compilation group. Set exactly when <see cref="Origin"/> is <see cref="OoSymbolOrigin.Standard"/>: such a method has no METHOD-ID in
    /// source and no COBOL body: the runtime class <c>WiseOwl.Cobol.Runtime.Control.BASE</c> is its
    /// implementation, so an invocation site binds it through its own form rather than the user-method tail.</summary>
    public StandardMethod Standard { get; init; }

    /// <summary>True when <see cref="ClrName"/> is a fact no compilation of this group may change, a standard method's (the
    /// runtime's member) or an imported one's (the built assembly's), so
    /// <c>OverrideResolver.NameMethodSlots</c> names a slot after it and never renames it.</summary>
    public bool HasFixedClrName => Origin is OoSymbolOrigin.Standard or OoSymbolOrigin.Imported;

    /// <summary>The method's own OPTIONS paragraph folded over the class channel's model (§2023:10.6.1 method
    /// skeleton / §2023:11.9.4 GR1): null when the method writes none. BindMethodRoster swaps it
    /// in around this method's body bind.</summary>
    public OptionsModel? MethodOptions { get; set; }

    /// <summary>The method's PD-header RAISING phrase (§2023:14.2.1), partitioned by <c>RaisingPhrase.Partition</c>
    /// into the §2023:14.2.1 tuples: loaded into the statement binder's per-source-element state before this
    /// method's body binds (a method is a source element, §2023:14.9.18.3 SR2/SR4).</summary>
    public List<RaisingTarget> Raising { get; } = [];

    /// <summary>For a PROPERTY-clause-synthesized accessor: the subject data item (the emitter renders a
    /// direct field read/write, observably identical to the spec's implicit MOVE method, §2023:13.18.42.4 GR1/GR2,
    /// because the cloned descriptions are identical by construction). Null for explicit
    /// GET/SET PROPERTY methods (they carry real bodies).</summary>
    public DataItem? PropertySubject { get; set; }

    /// <summary>The formals the method has a linkage entry for: every formal of a written method, and none of a PROPERTY clause's accessor (<see cref="PropertySubject"/>), whose
    /// one formal carries the object's own property subject as its description and is no parameter of a body. A fact of a formal PARAMETER put on a formal's item (its
    /// omitted-argument guard, its character channel) is put on these: on the subject it would be a fact of the object's data, read wherever the class names that item.</summary>
    public IEnumerable<OoFormal> LinkageFormals => PropertySubject is null && Binding is { } b ? b.Formals : [];
    /// <summary>The half of the description known after data binding: attached by
    /// <c>OoDataBinder.BindMethodData</c> once this method's data has bound; the pc range is stamped into it
    /// later still by <c>ProcedureDivisionBinder.BindMethodRoster</c>. Reading it before attach is a null dereference: the
    /// intended type-level ordering guard (never a silent -1 sentinel).</summary>
    public OoMethodBinding? Binding { get; internal set; }

    /// <summary>The method's own name scope (§2023:11.7.4 GR5 shadowing; sibling invisibility).</summary>
    public OoMethodDataScope DataScope { get; } = new();

    /// <summary>The base-chain method this method overrides (§2023:9.3.6 dispatch is on the runtime
    /// class; emitted as C# <c>override</c>), or null for a fresh <c>virtual</c> slot. Marked by roster key
    /// by <c>OverrideResolver.ResolveOverrides</c> once every roster (PROPERTY-clause accessors included) is
    /// complete; the signature conformance (§2023:9.3.8.2) validates right after
    /// (<c>OoConformance.ValidateOverrideSignatures</c>).</summary>
    public OoMethodSymbol? OverrideOf
    {
        get;
        set => (field, _slot) = (value, null);   // the member is the overridden method's
    }

    /// <summary>What method resolution distinguishes this method by, beside its name: the clauses of its parameters and returning
    /// item that make up the method resolution signature (§2023:9.3.5.3 items 3 to 6, §2014:9.3.5.2), as one canonical text, equal
    /// for two methods of one name exactly when they have the same signature. Null at COBOL-2002, whose resolution asks the name
    /// alone (§2002:9.3.5), so that two methods of one name are the same method to it. Written by
    /// <c>OverrideResolver.DescribeSignatures</c> once every formal is described and before any body binds; read by the OVERRIDE rules
    /// (§2023:11.7.3 SR3, SR4), and by <see cref="IsMatchedAlike"/>, which asks more.</summary>
    public string? ResolutionSignature { get; internal set; }

    /// <summary>Whether every invocation that matches this method matches <paramref name="other"/>, of the same name, and as exactly, so that a search which
    /// inspects this one first never binds <paramref name="other"/> (§2023:9.3.6). The match rules ask more than the clauses of the signature
    /// (§2023:9.3.5.3): the BY REFERENCE or BY VALUE and the OPTIONAL phrase of each parameter (match rules 3, 4 and 5, a) and b)), and, for a
    /// literal, the length of a group and the items of a variable-length one, which decide whether the MOVE truncates it (rules 4 d) and 5 d)).
    /// Those are what the CLR member states (<see cref="Slot"/>). At COBOL-2002 the name is all that is asked.</summary>
    public bool IsMatchedAlike(OoMethodSymbol other) =>
        ResolutionSignature == other.ResolutionSignature && (ResolutionSignature is null || Slot == other.Slot);

    /// <summary>The kind of each parameter (<see cref="ItemDescriptions.KindOf"/>), where the signatures of two conforming methods of this
    /// name can differ. The answer other than its kind is the same for every method that shares this one's CLR member. A parameter passed by value is
    /// of class numeric, message-tag, object or pointer (§2023:14.2.2 SR2).</summary>
    public string ParameterKinds => string.Concat(Binding!.Formals.Select(f =>
        f.ByValue ? WiseOwl.Cobol.Runtime.Control.MethodInvocation.OnlyKind : ItemDescriptions.KindOf(f.Item)));

    /// <summary>Whether the method's returning item is an object reference, which another method of the name can describe by a subclass, an
    /// implementing class or an inheriting interface (§2023:9.3.8.2.3 rule 5).</summary>
    public bool ReturnsVaryingObject => Binding!.Returning?.Pic is { Category: PicCategory.ObjectReference };

    /// <summary>Whether another method of the name can describe the returning item otherwise, which gives it another signature (§2023:9.3.5.3 6)): an object reference
    /// (<see cref="ReturnsVaryingObject"/>), or an alphanumeric group or the elementary item equivalent to one, as for a parameter.</summary>
    public bool ReturningVaries => ReturnsVaryingObject
        || Binding!.Returning is { } returning && ItemDescriptions.KindOf(returning) is not WiseOwl.Cobol.Runtime.Control.MethodInvocation.OnlyKind;

    /// <summary>The method at the root of this one's override chain: the one reached through every <see cref="OverrideOf"/> that overrides
    /// nothing (this method itself when it overrides nothing). It declares the CLR member all of them share.</summary>
    public OoMethodSymbol OverriddenRoot
    {
        get
        {
            var root = this;
            while (root.OverrideOf is { } overridden) root = overridden;
            return root;
        }
    }

    /// <summary>Whether the method's CLR member is the runtime's of the standard class BASE: a method of BASE or of its interfaces, one that overrides it, and a method
    /// of its name and description in a class that does not inherit BASE (<see cref="OoStandardClasses.HasRuntimeMemberShape"/>). The member takes no parameter and
    /// returns the universal class.</summary>
    public bool HasRuntimeMember => OverriddenRoot is { Origin: OoSymbolOrigin.Standard } || OoStandardClasses.HasRuntimeMemberShape(OverriddenRoot);

    /// <summary>Whether the method's CLR member takes the invocation (<see cref="WiseOwl.Cobol.Runtime.Control.MethodInvocation"/>), its last parameter: exactly
    /// when a class can have a second method of the name with another signature, so that the class of the object has a choice to
    /// make (§2023:9.3.6). It is part of the method ABI, alike at every edition and for every method that shares the member. The runtime's member
    /// (<see cref="HasRuntimeMember"/>) takes none: every method that conforms to one of the standard class BASE has its signature.</summary>
    public bool TakesInvocation => !HasRuntimeMember && Binding is not null
        && (ReturningVaries || ParameterKinds.Any(k => k is not WiseOwl.Cobol.Runtime.Control.MethodInvocation.OnlyKind));
}
