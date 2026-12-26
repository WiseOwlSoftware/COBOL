// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Model;


namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>An INVOKE's resolved call form (OO deep-dive D1/D5 — the binder chooses; both backends render).</summary>
public enum InvokeForm
{
    /// <summary>The standard class BASE's New (ISO §2023:16.2.1) on a NAMED factory object: <c>INVOKE Class "New"
    /// RETURNING obj</c> (<see cref="BoundInvoke.ClassClrName"/> — the class's factory singleton) or through a FACTORY OF
    /// reference (<see cref="BoundInvoke.Receiver"/>). Both render <c>obj = (T)factory.__New()</c>: the runtime
    /// __FACTORY_BASE's one body, whose covariant <c>__Create</c> is the generated constructor (deep-dive D4).</summary>
    New,
    /// <summary><c>INVOKE obj "M" …</c> → <c>RequireNonNull(obj).M(…)</c> — virtual dispatch on the runtime
    /// class (§2023:9.3.6) behind the §2023:14.9.23.4 GR5 null guard.</summary>
    Instance,
    /// <summary><c>INVOKE SELF "M" …</c> → <c>this.M(…)</c> — VIRTUAL dispatch on the RUNTIME class
    /// (§2023:8.4.3.8.4 GR2: a subclass override wins even when the SELF call sits in an inherited base method —
    /// oo_self_polymorphic). Never null — no guard (slice 3b).</summary>
    Self,
    /// <summary><c>INVOKE SUPER "M" …</c>, an UNQUALIFIED SUPER: §2023:8.4.3.8.4 GR3 bases the restricted search on the methods of
    /// the RUNTIME class, ignoring the containing class and its subclasses, so the call dispatches on the runtime class through
    /// the containing class's SUPER ENTRY (<c>NamingConvention.SuperEntryName</c>), whose body reaches the selected method
    /// non-virtually (a base call or a SUPER target) and which each runtime class whose answer differs overrides
    /// (<c>OoClassSymbol.SuperEntryOverrides</c>). An override calling its superclass's method cannot recurse
    /// (slice 3b).</summary>
    Super,
    /// <summary><c>INVOKE object-class-name-1 OF SUPER "M" …</c>, a QUALIFIED SUPER: §2023:8.4.3.8.4 GR4 searches
    /// object-class-name-1's methods alone, whatever the runtime class, so the call reaches the selected method non-virtually
    /// (a base call or a SUPER target).</summary>
    SuperOf,
    /// <summary><c>INVOKE class-name "M" …</c> (non-NEW) → <c>__FACTORY_CLS.__Instance.M(…)</c> — a FACTORY
    /// method through the class's factory singleton (§2023:11.4/§2023:9.3.6; brief D11 — never null, no guard;
    /// virtual, so an inherited factory override dispatches).</summary>
    Factory,
    /// <summary><c>INVOKE SELF "New" RETURNING r</c> inside a FACTORY method → <c>r = (T)this.__New()</c>
    /// (§2023:16.2.1.2 GR1 ACTIVE-CLASS creation: the covariant per-class <c>__Create</c> override makes an inherited
    /// factory MAKE create the RUNTIME factory's class — the canonical factory pattern). VIRTUAL, like every SELF
    /// call: a subclass's <c>NEW OVERRIDE</c> runs.</summary>
    NewSelf,
    /// <summary><c>INVOKE SUPER "New" RETURNING r</c> inside a FACTORY method: the standard class BASE's own New as
    /// §2023:8.4.3.8.4 GR3 selects it on the runtime class (<see cref="Super"/>), reached NON-virtually from there, so a
    /// <c>NEW OVERRIDE</c> that delegates to it creates the object instead of recursing into itself The object it creates is still the RUNTIME factory's class (the virtual <c>__Create</c>).</summary>
    NewSuper,
    /// <summary><c>INVOKE object-class-name-1 OF SUPER "New" RETURNING r</c> inside a FACTORY method: New as GR4 selects it
    /// (<see cref="SuperOf"/>), reached non-virtually.</summary>
    NewSuperOf,
}

/// <summary>A bound INVOKE (ISO §2023:14.9.23; deep-dive D5): the RESOLVED call form plus everything the backend
/// needs to render it — no name lookup happens at emit time. <paramref name="ClassClrName"/> is the emitted C#
/// type (New form); <paramref name="Receiver"/>/<paramref name="MethodClrName"/> drive the Instance form (the
/// method name is the ROSTER's exact spelling — COBOL names compare case-insensitively, §2023:8.3.2.2, and the
/// C# override chain must reuse one spelling — the legacy trap-#2 rule); <paramref name="Returning"/> receives
/// the invocation result (NEW's created object, or the method's <paramref name="ReturningSource"/> item per
/// §2023:14.9.23.4 GR8); <paramref name="Args"/> carries the positionally-bound USING arguments (D6 — GR3).
/// <paramref name="Method"/> is the method the binder selected, when it selected one of a class: a SUPER call's code
/// generator asks whether the emitted derivation reaches it by a base call (<c>OoClassSymbol.SuperCallReaches</c>).</summary>
public sealed record BoundInvoke(
    InvokeForm Form, ClrTypeName? ClassClrName, Place? Receiver, string? MethodClrName, Place? Returning,
    IReadOnlyList<BoundInvokeArg>? Args = null, DataItem? ReturningSource = null,
    ClrTypeName? OwnerClrName = null, OoMethodSymbol? Method = null)
    : BoundStatement, IProfiledStatement
{
    /// <inheritdoc/>
    public WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile CheckingProfile { get; init; }
        = WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile.None;

    /// <inheritdoc/>
    public BoundStatement WithCheckingProfile(WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile profile)
        => this with { CheckingProfile = profile };

    /// <summary>⛔ THE SAME INVOCATION BY THE NAME OF THE METHOD, for an object whose class resolves the name by a search of its own
    /// (<see cref="WiseOwl.Cobol.Runtime.CobolObject.ResolvesApart"/>; §2023:9.3.6: "it is the class of the actual object referenced at runtime that is used in resolving a method
    /// invocation"). Null when no other class can be the object's, and at COBOL-2002, which binds by the name (§2002:9.3.5).</summary>
    public InvocationByName? ByName { get; init; }

    /// <summary>⛔ WHAT THE INVOCATION TELLS THE CLASS OF THE OBJECT, which resolves the method (§2023:9.3.6): the last argument of a method that takes it
    /// (<see cref="OoMethodSymbol.TakesInvocation"/>). Null when the object's class is known and has one method of the name, and at COBOL-2002,
    /// which binds by the name (§2002:9.3.5).</summary>
    public InvocationMatch? Invocation { get; init; }

    /// <summary>The first of the described class's methods that share the CLR member of <see cref="Method"/>, which the call names: <see cref="Method"/> itself unless the invocation
    /// binds a later one of the class's methods (<see cref="MethodRoster.Candidates"/>), which the member then selects.</summary>
    public OoMethodSymbol? Presented { get; init; }

    /// <summary>The class the method was resolved in (§2023:9.3.6): the receiver's class for an INVOKE through a typed object reference or a class-name, null when the method
    /// was found otherwise (SELF, SUPER, an interface's prototype, a property's accessor). Its emitted derivation names the type that declares the method's C# member
    /// (<c>OoClassSymbol.DefinitionSite</c>): a class that carries its superclass as a copy declares the copy's methods in a type of its own.</summary>
    public OoClassSymbol? ReceiverClass { get; init; }

    /// <summary>The interface the method was resolved in (§2023:14.9.23.3 SR4e): the receiver's interface for an INVOKE of a method, or of a property's
    /// accessor, through a reference described with an interface-name, null otherwise. The interface that declares the method's C# member is the one that presents it (<c>OoInterfaceSymbol.Presenting</c>).</summary>
    public OoInterfaceSymbol? ReceiverInterface { get; init; }

    /// <summary>Why the invocation as a whole does not match the method the binder selected under §2023:9.3.6 match rules 1, 6 or 7 — the argument
    /// count, the presence of a RETURNING item, the returning items' SET / MOVE validity — or null when it does. Reachable for rule 1 only under
    /// <c>--conformance-checking off</c>, whose conformance check would otherwise refuse the source (kb/Work PB7520).</summary>
    public string? InvocationNoMatch { get; init; }

    /// <summary>The temporary, of the method's returning item's own description, that receives the result when identifier-4 matches the method's
    /// returning item under §2023:9.3.6 rule 7 but does not conform to it (§2023:14.8.3.3) — reachable only under <c>--conformance-checking off</c>.
    /// The emitter delivers the result into it unchanged, then MOVEs it to <see cref="Returning"/>, which was identified at the start of the
    /// statement (§2023:14.9.23.4 GR7a). Null for every conforming pair (kb/Work PB7521).</summary>
    public Place? ReturningVia { get; init; }

    /// <summary>Why no method is located for this invocation when it runs (§2023:14.9.23.4 GR7b; §2023:9.3.6 6)), or null when the method the binder selected
    /// matches it: <see cref="InvocationNoMatch"/>, else the first argument's <see cref="BoundInvokeArg.NoMatch"/>. The statement compiles and raises
    /// EC-OO-METHOD in place of the activation (kb/Work PB7491, PB7520).</summary>
    public string? NoMatch => InvocationNoMatch ?? Args?.FirstOrDefault(a => a.NoMatch is not null)?.NoMatch;
}

/// <summary>A typed invocation as the search that the class of its object makes reads it (<see cref="BoundInvoke.ByName"/>).</summary>
/// <param name="Written">How many arguments the statement writes; <see cref="BoundInvoke.Args"/> ends with the omitted trailing ones.</param>
/// <param name="Returning">The description of the invocation's returning item, or null when it has none.</param>
public sealed record InvocationByName(int Written, WiseOwl.Cobol.Runtime.ActivationDescription? Returning);

/// <summary>An argument for a method whose parameter the statement does not see (<see cref="BoundInvoke.ByName"/>).</summary>
/// <param name="Description">The operand.</param>
/// <param name="Equivalent">The data item it is or, for a literal, is considered to be equivalent to (§2023:9.3.6), or null when no item describes it.</param>
/// <param name="Literal">The positions a literal is written with; null for any other operand.</param>
/// <param name="Operand">The operand as a CALL sends it to a formal parameter it does not see, before the statement's evaluation of it was held (<see cref="BoundInvokeArg.Sent"/>);
/// null for SELF and for one passed by reference.</param>
/// <param name="Mode">How it is passed.</param>
public sealed record ArgumentByName(WiseOwl.Cobol.Runtime.ActivationDescription Description, WiseOwl.Cobol.Runtime.ActivationDescription? Equivalent,
    WiseOwl.Cobol.Runtime.LiteralShape? Literal, BoundCallArg? Operand, WiseOwl.Cobol.Runtime.CobolPassMode Mode);

/// <summary>How an invocation meets the methods of its name that the class of its object can have, which generated code states as a
/// <see cref="WiseOwl.Cobol.Runtime.MethodInvocation"/>: how each argument meets an <paramref name="Elementary"/> parameter and a <paramref name="Group"/> one, the
/// <paramref name="Returning"/> item's description when it can decide (<see cref="OoMethodSymbol.ReturningVaries"/>), and why the method the compiler sees does not match
/// (<paramref name="NoMatch"/>), null when it does.</summary>
public sealed record InvocationMatch(string Elementary, string Group, WiseOwl.Cobol.Runtime.ActivationDescription? Returning, string? NoMatch)
{
    /// <summary>Whether every argument matches its parameter in a method whose parameters are of <paramref name="kinds"/>
    /// (<see cref="OoMethodSymbol.ParameterKinds"/>), the question <see cref="WiseOwl.Cobol.Runtime.MethodInvocation.Select"/> asks when the statement runs.</summary>
    public bool MatchesParameters(string kinds) => !kinds.Where((kind, i) =>
        (kind is WiseOwl.Cobol.Runtime.MethodInvocation.GroupKind ? Group : Elementary)[i] is WiseOwl.Cobol.Runtime.MethodInvocation.NoMatch).Any();
}

/// <summary>One bound INVOKE argument (deep-dive D6; §2023:14.9.23.4 GR6): the FORMAL it corresponds to
/// positionally (its description drives the marshaling — §2023:14.8.2's strict conformance was validated at bind,
/// so the crossing is type-preserving), the identifier source place OR the literal (the bound nonnumeric literal,
/// which keeps its CATEGORY, or the raw numeric text), and whether the argument writes back (BY REFERENCE identifier —
/// changes visible to the caller; BY CONTENT and the §2023:14.9.23.3 SR 10 object-data auto-CONTENT case do not).
/// <para>⛔ THE NONNUMERIC LITERAL IS THE BOUND LITERAL, NOT ITS DECODED STRING: a national literal is
/// "usage NATIONAL" (§2023:8.3.3.5.4 GR3a), and the crossing into a plain-group formal is §2023:14.9.25.4 GR4's unconverted move,
/// which sends the sender's representation - a fact the characters alone do not state. (A boolean literal rides
/// <see cref="ContentBool"/>.)</para></summary>
public sealed record BoundInvokeArg(
    DataItem Formal, Place? Source, string? NumericLiteral, BoundStringLiteral? StringLiteral, bool WriteBack,
    bool ByContent = false)
{
    /// <summary><see cref="BoundCallArg.IsSetFunctionPointer"/> of an INVOKE argument: a method's formal is always known.</summary>
    public bool IsSetFunctionPointer => ByContent
        && (Source is { Item.Pic.Category: PicCategory.FunctionPointer } || Address is { Function: not null });

    /// <summary>A BY CONTENT <b>arithmetic-expression-1</b> argument (ISO §2023:14.9.23.2) — the
    /// operand shape the format admits that is neither an identifier nor a literal, so it has no
    /// <see cref="Source"/> and no literal text.</summary>
    /// <remarks>
    /// It is BY CONTENT by construction: §2023:14.9.23.3 SR9 confines BY REFERENCE to an identifier, and an
    /// expression has no storage to write back to — <see cref="WriteBack"/> is always false for it.
    /// </remarks>
    public BoundExpr? ContentExpr { get; init; }

    /// <summary>True when <see cref="ContentExpr"/> is a sole FUNCTION-IDENTIFIER's or counter register's value rather than an arithmetic expression
    /// (<see cref="BoundComputedOperand.FunctionValue"/>): a MOVE sender (§2023:14.9.25.4 GR1) that crosses into a plain-group formal
    /// as the digits GR4's move stores.</summary>
    public bool ContentFunctionValue { get; init; }

    /// <summary>A BY CONTENT <b>boolean-expression-1</b> argument (ISO §2023:14.9.23.2) — the third
    /// operand shape the format's BY CONTENT branch admits, and the one BY VALUE deliberately does not.</summary>
    /// <remarks>
    /// It is its OWN value channel, not a spelling of <see cref="ContentExpr"/>: a boolean expression evaluates
    /// to a '0'/'1' bit-string value (§2023:8.8.2; D-B1) whose length is fixed by §2023:8.8.2 GR10, never to an
    /// algebraic value, so it can neither be rendered by the numeric renderer nor stored by the numeric store.
    /// A bare boolean LITERAL argument rides this same slot — it is a boolean VALUE with no storage, which is
    /// exactly what this channel carries. BY CONTENT by construction, like <see cref="ContentExpr"/>.
    /// </remarks>
    public BoundBoolExpr? ContentBool { get; init; }

    /// <summary>A figurative-constant or ALL-literal <b>literal-2</b> (a <see cref="BoundFigurative"/> or
    /// <see cref="BoundAllLiteral"/>; ISO §2023:8.3.3.6.3 SR1 — "A figurative constant may be used whenever 'literal'
    /// appears in a format"). Its OWN channel, not a spelling of <see cref="StringLiteral"/>: its
    /// value has no length of its own — §2023:14.2.3 GR9's MOVE into the formal's allocated record sizes it
    /// (§2023:8.3.3.6.4 GR2) and the formal's category picks HIGH-/LOW-VALUE's sequence — so the emitter renders it
    /// through the ONE argument fill the CALL and function lanes use (<c>CallArgumentNodes.FigurativeArgument</c>).
    /// BY CONTENT by construction: a literal never meets SR9 (§2023:14.9.23.4 GR6a.2).</summary>
    public BoundOperand? ContentFill { get; init; }

    /// <summary>The argument is OMITTED: the OMITTED phrase was written (ISO §2023:14.9.23.2) or the
    /// argument is a trailing one omitted from the statement (§2023:14.8.2.1; §2023:9.3.6 match rule 1). It has no source and no literal;
    /// the omitted-argument condition for <see cref="Formal"/> shall be true in the invoked method (§2023:14.9.23.4
    /// GR9), and the binder has proved the formal OPTIONAL (§2023:14.9.23.3 SR18).</summary>
    public bool Omitted { get; init; }

    /// <summary>An ADDRESS-IDENTIFIER argument (§2023:14.9.23.3 SR9): no <see cref="Source"/>, no
    /// literal — the pointer VALUE §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1 create, a SENDING operand whatever the
    /// written phrase (SR19), so <see cref="WriteBack"/> is always false for it.</summary>
    public BoundAddressOperand? Address { get; init; }

    /// <summary>The predefined NULL as the argument: an identifier (§2023:8.4.3.1.2 Format 6,
    /// the NULL object reference of class object, §2023:8.4.3.7.3 SR2; Format 8, the NULL address of class pointer,
    /// §2023:8.4.3.10.1) passed BY CONTENT into a formal of class object reference or pointer — whichever the formal's
    /// class makes it (§2023:8.4.3.10.3 SR1 names "the associated data item's class"), so the value that crosses is the
    /// formal's own null. No <see cref="Source"/>, no literal, never written back.</summary>
    public bool PredefinedNull { get; init; }

    /// <summary>The predefined object reference SELF as the argument (ISO §2023:8.4.3.8): the object on
    /// which the containing method runs, passed BY CONTENT into an object-reference formal — no
    /// <see cref="Source"/>, never written back (§2023:8.4.3.8.3 bars SELF as a receiving operand).</summary>
    public bool SelfObject { get; init; }

    /// <summary>Why this BY REFERENCE argument, which conforms to <see cref="Formal"/> (§2023:14.8.2), does not MATCH it under §2023:9.3.6 match rule 3 — an
    /// alphanumeric group opposite an elementary alphanumeric formal — or null when it matches. No method the search inspects matches (<c>OoBinder.OoBindSearchedInvoke</c>),
    /// so the invocation never locates one (<see cref="BoundInvoke.NoMatch"/>).</summary>
    public string? NoMatch { get; init; }

    /// <summary>Whether the argument matches its formal EXACTLY (§2023:9.3.6): every argument passed by reference or omitted, and one passed by
    /// content or by value whose description is the formal's. Read by the method search alone.</summary>
    public bool MatchesExactly { get; init; }

    /// <summary>Whether the argument is a literal that the MOVE to its formal truncates (<see cref="WiseOwl.Cobol.Compiler.Oo.LiteralTruncation"/>), so that the invocation matches the
    /// method in resolution step 5 only (§2023:9.3.6). Read by the method search alone.</summary>
    public bool Truncated { get; init; }

    /// <summary>The argument for a method of another signature, when the statement can reach one.</summary>
    public ArgumentByName? ByName { get; init; }

    /// <summary>The operand of <see cref="ByName"/> as the statement evaluated it at its beginning (§2023:14.9.23.4 GR7a): the held item, expression or boolean value of this argument.</summary>
    public BoundCallArg? Sent => ByName?.Operand is not { } operand ? null : operand with
    {
        Mode = ByName.Mode,
        Place = operand.Place is null ? null : Source,
        Value = operand.Value is BoundComputedOperand computed && ContentExpr is { } held ? computed with { Expr = held } : operand.Value,
        ContentBool = operand.ContentBool is null ? null : ContentBool,
    };

    /// <summary>How the argument meets the parameter of a method of the name whose parameter is of the other kind (<see cref="OoMethodSymbol.ParameterKinds"/>):
    /// an alphanumeric group for an elementary <see cref="Formal"/>, an elementary item for a group. <see cref="MethodMatch.None"/> for a formal
    /// of one kind.</summary>
    public MethodMatch OfOtherKind { get; init; }

    /// <summary>For a reference-modified argument passed by reference whose length is a run-time value, the number of positions it has to have to match an elementary
    /// parameter (§2023:9.3.6 match rule 3 e); docs/conformance D-RM1), <see cref="Formal"/> or the one of the other kind: the evaluated length decides when the
    /// statement runs. Null for every other argument, and for a slice that matches at no length or at every one.</summary>
    public int? MatchingLength { get; init; }

    /// <summary>For a BY CONTENT argument whose value differs between the two kinds of parameter, an item described as the other kind, which the value for a method of
    /// that kind is converted to: the activating element allocates the record the method it activates describes (§2023:14.2.3 GR9), and
    /// the class of the object selects that method. Null when the two values are the same.</summary>
    public DataItem? ConvertedForOtherKind { get; init; }
}

/// <summary>A bound UNIVERSAL-receiver INVOKE (deep-dive D10/D-U5): there is NO formal roster at compile
/// time, so the bound facts differ in KIND from <see cref="BoundInvoke"/> — the method selector is a
/// literal, as the source writes it, OR a data-item Place read at runtime (§2023:14.9.23.3 SR7), and every argument
/// carries its caller-side DESCRIPTION (<see cref="WiseOwl.Cobol.Runtime.ActivationDescription"/>, built by
/// <see cref="WiseOwl.Cobol.Compiler.Oo.ActivationDescriptions"/>), which the callee's generated switch hands to the run-time
/// relations: no §2023:9.3.6 match is EC-OO-METHOD after the INHERITS walk, a bound method's §2023:14.8 violation is
/// §2023:14.9.23.4 GR7c's EC-OO-UNIVERSAL. Every argument is BY REFERENCE (SR6 — implicit),
/// so every argument writes back through its box.</summary>
public sealed record BoundInvokeUniversal(
    Place Receiver, string? MethodLiteral, Place? MethodSource,
    IReadOnlyList<BoundUniversalArg> Args, Place? Returning,
    WiseOwl.Cobol.Runtime.ActivationDescription? ReturningDescription)
    : BoundStatement, IProfiledStatement
{
    /// <inheritdoc/>
    public WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile CheckingProfile { get; init; }
        = WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile.None;

    /// <inheritdoc/>
    public BoundStatement WithCheckingProfile(WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile profile)
        => this with { CheckingProfile = profile };

}

/// <summary>An INVOKE whose identifier-1 is the predefined object reference NULL (ISO §2023:14.9.23). It is
/// legal source: §2023:14.9.23.3 SR1 asks only that identifier-1 be an object reference, and §2023:8.4.3.7.3 SR2 describes NULL
/// as "class object and category object reference" and "not a universal object reference", so no method roster exists
/// to select from (SR4 a)–i) each name a description NULL does not have) and no formal exists for an argument to
/// conform to. Its meaning is §2023:14.9.23.4 GR5 — "If identifier-1 is null, the EC-OO-NULL exception condition is set to
/// exist and execution of the INVOKE statement is terminated" — so the node carries no arguments and no returning item:
/// the binder screened them by the syntax rules that read no method, and nothing is ever passed or delivered. The
/// activations an argument carries still run ahead of the node, since §2023:14.9.23.4 GR7a evaluates the arguments with
/// identifier-1 at the beginning of the statement (see <c>OoBinder.OoBindNullInvoke</c>).</summary>
public sealed record BoundInvokeNull : BoundStatement;

/// <summary>One universal-dispatch argument: the storage and its description.</summary>
public sealed record BoundUniversalArg(Place? Source, WiseOwl.Cobol.Runtime.ActivationDescription Description)
{
    /// <summary>An ADDRESS-IDENTIFIER argument (ISO §2023:14.9.23.3 SR9): no <see cref="Source"/> — the
    /// pointer VALUE §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1 create crosses in the box under its class-pointer
    /// <see cref="Description"/>, and SR19 makes it a SENDING operand, so the box is never copied back.</summary>
    public BoundAddressOperand? Address { get; init; }
}

/// <summary>SET Format 5 — object-reference assignment (ISO §2023:14.9.39 :31162; D-U7): copy ONE sender
/// reference into each target in order (GR9/GR10). The sender is a Place, the NULL figurative, SELF
/// (legal only inside a method; renders <c>this</c>), a class-name (SR13 — renders the D11 factory
/// singleton <c>{SourceFactoryCs}.__Instance</c>), or the EXCEPTION-OBJECT register (§2023:8.4.3.6 — the
/// EC-OO wave; implicitly UNIVERSAL, so every receiver is a universal object reference).</summary>
public sealed record BoundSetObjectRef(IReadOnlyList<Place> Targets, Place? Source, bool SourceIsNull, bool SourceIsSelf) : BoundStatement
{
    public ClrTypeName? SourceFactoryCs { get; init; }
    public bool FromExceptionObject { get; init; }
}

/// <summary>⛔ AN OBJECT-VIEW (ISO §2023:8.4.3.5, identifier Format 5) — the statement pre-op that gives one written
/// <c>identifier-1 AS …</c> its value. §2023:8.4.3.5.4 GR1: "This reference of identifier-1 is treated at
/// compile-time as though it had the description specified by the AS phrase", so the view IS a reference to
/// identifier-1's object under <see cref="View"/>; the binder gives it that description by storing the reference
/// into <see cref="Target"/>, a compiler temporary DESCRIBED <see cref="View"/>, and every object-reference position
/// then reads the temporary exactly as it reads an inline invocation's temporary. §2023:8.4.3.5.4 GR2-GR6 are the run-time
/// conformance check of the object against that description (EC-OO-CONFORMANCE, Table 13 fatal, checked when the
/// condition is enabled — §2023:14.8.1 NOTE 3); §2023:8.4.3.5.4 GR7's UNIVERSAL view checks nothing.</summary>
/// <param name="Target">The view's temporary (a USAGE OBJECT REFERENCE item described <see cref="View"/>).</param>
/// <param name="Source">identifier-1's object reference; null when identifier-1 is SELF (§2023:8.4.3.8).</param>
/// <param name="View">The description the AS phrase specifies (GR2-GR7).</param>
/// <param name="Written">The object-view as written, for the run-time diagnostic.</param>
public sealed record BoundObjectView(Place Target, Place? Source, ObjectRefDescriptor View, string Written) : BoundStatement;

/// <summary>SELF written as an identifier operand (ISO §2023:8.4.3.1.2 Format 6; §2023:8.4.3.8) — a relation
/// operand (§2023:8.8.4.2.15), an argument, a RAISING phrase's identifier-1. §2023:8.4.3.8.4 GR1: SELF references "the object
/// that was used to invoke the method in which the reference to SELF … appears", and §2023:8.4.3.8.3 SR7 describes it as
/// class object, category object reference, not universal. The binder gives it the one description that says
/// exactly that — ACTIVE-CLASS (§2023:13.18.60.4 GR22e), "the same class as the object that was used to invoke the
/// method"), FACTORY OF in a factory method — on a compiler temporary this statement pre-op fills with the
/// reference, so every position reads it as it reads an object-view's or an inline invocation's temporary. No
/// conformance check: the object is, by GR1, of that class. SR2 forbids SELF as a receiving operand, so nothing
/// writes through the temporary.</summary>
/// <param name="Target">The temporary (a USAGE OBJECT REFERENCE ACTIVE-CLASS item).</param>
public sealed record BoundSelfReference(Place Target) : BoundStatement;

/// <summary>A method-context <c>GOBACK</c> / (pre-2023) <c>EXIT METHOD</c> (ISO §2023:14.9.18.4 GR4; deep-dive D8 —
/// the one decision that silently miscompiles if missed): terminates the executing METHOD only, returning
/// control to the INVOKE site — never the run unit (<see cref="BoundStop"/>) and never the program activation
/// (<see cref="BoundGoback"/>). Rendered by <c>DispatchState.ReturnToActivator</c>: <c>ElementReturn.Returned</c> returned up
/// the nested bounded <c>__MDispatch</c> frames an out-of-line PERFORM stacks, each of which tests for it, or, below a frame
/// that does not, <c>throw new MethodReturn()</c>, caught at the method's public entry.</summary>
public sealed record BoundMethodReturn(BoundRaising? Raising = null) : BoundStatement, IBoundTransfersControl;
// Raising: GOBACK/EXIT METHOD … RAISING from a method (§2023:14.9.18.4 GR1b; the EC-OO wave) — STAGED before
// the method's return; the INVOKE site's pickup applies the §2023:14.6.13.1.5 activator rules AFTER the
// RETURNING delivery + copy-outs (GR1b's result-before-exception ordering falls out of the method entry).
