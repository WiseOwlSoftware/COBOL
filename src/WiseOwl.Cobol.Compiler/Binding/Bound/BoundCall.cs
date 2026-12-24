// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// The CALL / CANCEL / EXIT PROGRAM / GOBACK bound nodes (P7 Step 10j: the binder half moved to
// Binding/Procedure/Verbs/CallBinder.cs; these types STAY here — Udf cross-constructs
// BoundCallProgram, the VersionConformancePass gates read UsedOverflowSpelling/ReturningSource, and
// the source-generated visitor keys on this namespace).

// ── Bound nodes — CALL / CANCEL / EXIT PROGRAM / GOBACK (ISO §2023:14.9.4 / §2023:14.9.5 / §2023:14.9.14 / §2023:14.9.18;
//    INTERPROGRAM_DESIGN D1–D4) ────────────────────────────────────────────────────────────────────────

/// <summary>One CALL USING argument: its resolved pass mode (the §2023:14.9.4.4 GR5 transitivity already applied at
/// bind time), and either a resolved <see cref="Place"/> (a data-reference argument) or a bound
/// <see cref="Value"/> operand (a literal — inherently BY CONTENT — or a BY VALUE expression, §2023:14.9.4.3 SR4).
/// <para>⛔ THE OPERAND'S KIND IS §2023:14.9.4.4 GR8's ANSWER, STATED ONCE BY THE BINDER: "An argument that
/// consists merely of a single identifier or literal is regarded as an identifier or literal rather than an arithmetic or
/// boolean expression". A written numeric literal — its sign included, §2023:8.3.3.3.2 SR2 — is a
/// <see cref="BoundNumericLiteral"/> in every mode and every lane (the parse-tree reduction
/// <c>ActivationArguments.Reduce</c> finds it), and a <see cref="BoundComputedOperand"/> is an arithmetic expression or
/// a function value, never a literal: the expression binder drops grouping parentheses, so <c>(3)</c> binds to the
/// <see cref="BoundNumLiteral"/> <c>3</c> does, and no reader of the bound tree can tell them apart. A reader that
/// recovered a literal from a computed operand took <c>(3)</c> for the literal 3 (a plain-group formal stored it).</para></summary>
public sealed record BoundCallArg(CobolPassMode Mode, Place? Place, BoundOperand? Value, bool Omitted = false)
{
    /// <summary>Whether a SET statement sends this argument, a function-pointer data item, into the record allocated for the
    /// formal parameter, and so §2023:14.9.39.4 GR14 screens its address: BY VALUE (§2023:14.2.3 GR10), and BY CONTENT to an element
    /// whose formal the activating element knows (GR9's second regime; the first allocates a record "without conversion" and names
    /// no statement). BY REFERENCE shares the storage and sends nothing.</summary>
    public bool IsSetFunctionPointer => Place is { Item.Pic.Category: PicCategory.FunctionPointer }
        && (Mode is CobolPassMode.Value || Mode is CobolPassMode.Content && Formal is not null);

    /// <summary>A <b>boolean-expression-1</b> argument (ISO §2023:14.9.4.2 Format 2) — the third of
    /// the BY CONTENT brace's four operand shapes, and the one the BY VALUE brace deliberately does not print.
    /// <para>It is its OWN value channel, not a spelling of <see cref="Value"/>: a boolean expression evaluates
    /// to a '0'/'1' bit-string value (§2023:8.8.2) whose length is fixed by §2023:8.8.2 GR10, never to an algebraic
    /// value, so it can neither be rendered by the numeric renderer nor stored by the numeric store. The exact
    /// counterpart of <c>BoundInvokeArg.ContentBool</c>, which serves the INVOKE side of the same rule;
    /// this slot is what closes §2023:14.9.4.3 SR17's third channel on the CALL side.</para>
    /// <para>BY CONTENT by construction — an expression has no storage to write back to.</para></summary>
    public BoundBoolExpr? ContentBool { get; init; }

    /// <summary>An ADDRESS-IDENTIFIER argument (ISO §2023:14.9.4.3 SR3) — §2023:8.4.3.1.2 identifier
    /// Format 9, in its DATA arm (§2023:8.4.3.11, <c>ADDRESS OF identifier-1</c>). Its OWN value channel beside
    /// <see cref="Place"/> and <see cref="Value"/>, because it is neither: §2023:8.4.3.11.4 GR1 makes it "a unique data
    /// item of class pointer and category data-pointer", which has no storage of the program's to alias.
    /// <para>⛔ SR4 makes it a SENDING operand WHATEVER the mode — "If the BY REFERENCE phrase is not specified
    /// or implied for an identifier-2 OR IF IDENTIFIER-2 IS AN ADDRESS-IDENTIFIER, identifier-2 is a sending
    /// operand" — and SR5 withholds the receiving role from it, so it always crosses as a detached pointer
    /// VALUE: a callee's store into its formal reaches that value and never the program's storage (Annex D:
    /// "it will never be updated even when passed by reference"). <see cref="Mode"/> still records the mode
    /// the source wrote, which the §2023:14.9.4.3 SR19/SR21 mode correspondence reads.</para></summary>
    public BoundAddressOf? DataAddress { get; init; }

    /// <summary>The PROGRAM arm of the same identifier Format 9 (§2023:8.4.3.13, <c>ADDRESS OF PROGRAM …</c>) —
    /// "a unique data item of class pointer and category program-pointer" (§2023:8.4.3.13.4 GR1), crossing exactly
    /// as <see cref="DataAddress"/> does.</summary>
    public BoundProgramAddress? ProgramAddress { get; init; }

    /// <summary>The CORRESPONDING FORMAL PARAMETER (ISO §2023:14.2.3 GR2 — the positional correspondence), when the
    /// activated element's description is known to the ACTIVATING element at bind time, and null otherwise.
    /// <para>⛔ It is null whenever the activating element holds no signature of the activated program
    /// (<see cref="BoundCallProgram.CalleeSignatureKnown"/> false): §2023:14.2.3 GR9's FIRST branch — "a program for which
    /// there is no program-specifier in the REPOSITORY paragraph of the activating runtime element and there is no
    /// NESTED phrase specified on the CALL statement", whose argument "is moved to this allocated record without
    /// conversion" — but ALSO a COMPUTE crossing the call site cannot see: a CALL by data-name or through a
    /// program-pointer that reaches a program the element has a program-specifier for. Those are landed at the activation
    /// boundary through the formal's registered carrier instead (<c>ProgramTable.CallProgram</c>).</para>
    /// <para>Set for a Format-2 CALL (AS NESTED or a program prototype whose §2023:12.3.8.4 GR10 details the group or the repository supplies) and
    /// for a user-defined FUNCTION reference. <c>CallEmitter.ArgText</c> reads it to perform GR9/GR10's COMPUTE
    /// and GR9's MOVE into a non-numeric formal's record on the ACTIVATING side, where
    /// those rules put them; when it is null the site states the MOVE's sending half instead (<c>CobolArg.Sending</c>).</para></summary>
    public DataItem? Formal { get; init; }

    /// <summary>The argument's §2023:14.8.2 description (<c>ActivationDescriptions.OfCallArgument</c>) when the activated
    /// program is not a definition this compilation group compiles (<see cref="BoundCallProgram.CalleeCompiledHere"/>
    /// false): what §2023:14.9.4.4 GR3d compares with the activated program's registered formal at call initiation. Null otherwise, and for an omitted argument.</summary>
    public WiseOwl.Cobol.Runtime.ActivationDescription? Description { get; init; }

    /// <summary>The argument with <paramref name="held"/>, its operand as <c>OperandOrder</c> holds it against a later argument's activation
    /// (§2023:14.6.4 GR7, §2023:8.4.3.2.4 GR2), in the place of the one written. Holding an operand changes when it is evaluated and not what it is:
    /// a numeric expression or function value stays a value (<see cref="BoundHeldValue"/>, or a register read from the item that holds it), so the crossing lands it for the formal
    /// (§2023:14.2.3 GR9, GR10) and moves a function's digits into a group formal as it does for the operand unheld; the holding item's own description is no argument's. An
    /// operand with characters, or a data item, crosses as the item that holds it.</summary>
    internal BoundCallArg Holding(BoundOperand held) => held switch
    {
        BoundFieldOperand { Place: { DenotedItem.Pic.IsClassNumeric: true } place } when Value is BoundComputedOperand written =>
            this with { Value = written with { Expr = new BoundNumRef(place) } },
        BoundFieldOperand { Place: var place } => this with { Place = place, Value = null, ContentBool = null },
        _ => this with { Place = null, Value = held, ContentBool = null },
    };
}

/// <summary><c>CALL {literal|identifier} [USING …] [RETURNING …] [ON …][NOT ON …]</c> (ISO §2023:14.9.4 Format 1).
/// <paramref name="LiteralName"/> is the static target (SR2 — a non-zero-length alphanumeric literal);
/// <paramref name="DynamicName"/> the runtime-resolved identifier target (GR3b). The exception phrases carry
/// the bound imperatives; the OVERFLOW-vs-EXCEPTION spelling is edition-gated at bind time and semantically
/// identical here (at 85 the only exception condition IS the resolution failure the OVERFLOW phrase catches).</summary>
public sealed record BoundCallProgram(
    string? LiteralName,
    BoundOperand? DynamicName,
    IReadOnlyList<BoundCallArg> Args,
    Place? Returning,
    IReadOnlyList<BoundStatement>? OnException,
    IReadOnlyList<BoundStatement>? NotOnException) : BoundStatement, IProfiledStatement
{
    /// <inheritdoc/>
    public WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile CheckingProfile { get; init; }
        = WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile.None;

    /// <inheritdoc/>
    public BoundStatement WithCheckingProfile(WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile profile)
        => this with { CheckingProfile = profile };

    /// <summary>The CALL's RECEIVING operands in written order — each BY REFERENCE argument (the activated program may
    /// change it) and the RETURNING item (§2023:14.9.4.4 GR4) — every one identified at the start of the statement (GR3 a)).
    /// The ONE list both the binder's claim of an object-property receiver and the emitter's placement of its accessors
    /// read.</summary>
    public static IEnumerable<Place?> Receivers(IEnumerable<BoundCallArg> args, Place? returning) =>
        [.. args.Where(a => a.Mode == CobolPassMode.Reference).Select(a => a.Place), returning];


    /// <summary>True when this node is the lowering of a user-defined FUNCTION reference (M2-UDF): a locate
    /// miss stamps EC-FUNCTION-NOT-FOUND (Fatal, ISO §2023:8.4.3.2.4 GR6b / Table 13) rather than the CALL's
    /// EC-PROGRAM-NOT-FOUND. Runtime dispatch is otherwise identical (the shared activation ABI).</summary>
    public bool IsFunction { get; init; }

    /// <summary>⛔ THE ACTIVATION'S OWN IDENTIFICATION POINT (ISO §2023:14.9.4.4 GR3a: "item identification is done for identifier-3 at the beginning of the execution of the
    /// CALL statement"; §2023:14.2.3 GR8 fixes each BY REFERENCE argument's storage area at the same point; §2023:8.4.3.2.4 GR1 makes a function activation's the same): the
    /// run-time fragments of the aliasing operands (<c>CallBinder.IdentifyAliasing</c>) evaluated into statement locals, which <see cref="Args"/> and <see cref="Returning"/>
    /// read. The activation owns it rather than a pre-op ahead of it because the activated element reaches that storage through the activating element's accessors for the
    /// whole activation, so the identified locals live as long as the accessors that read them. Null when no aliasing operand has a run-time fragment.</summary>
    public BoundIdentify? Identify { get; init; }

    /// <summary>True when this CALL was written with the archaic ON OVERFLOW spelling (in either the ON or the NOT
    /// ON phrase) — the COBOL-74-carried synonym for ON EXCEPTION, REMOVED at ISO 2023 (Annex E.2 item 1c). The
    /// edition gate reads this in <see cref="Validation.VersionConformancePass"/> (rearch PHASE-03 Step 14d); the
    /// bound handlers are otherwise identical to the ON EXCEPTION form.</summary>
    public bool UsedOverflowSpelling { get; init; }

    /// <summary>True when <see cref="DynamicName"/> is a POINTER operand that holds the activated element's
    /// address, never a name string: a PROGRAM-POINTER CALL target (ISO §2023:14.9.4.3 SR1 — identifier-1 may
    /// reference a program-pointer data item; P10 Step 7) activates through <c>ProgramRegistry.CallPointer</c>,
    /// and — with <see cref="IsFunction"/> — a function-identifier written with function-pointer-name-1
    /// (§2023:8.4.3.2.4 GR4/GR6c) activates through <c>ProgramRegistry.CallFunctionPointer</c>. The
    /// category of the operand and <see cref="IsFunction"/> always agree; the emitter's ONE invocation renderer
    /// reads the flag pair.</summary>
    public bool IsPointerTarget { get; init; }

    /// <summary>The path in whose scope of program-names <see cref="LiteralName"/> is located when a program-prototype-name identifies the
    /// program (<c>ProgramPrototype.ScopePath</c>: §2023:12.3.8.4 GR10, §2023:8.4.6.8). Null for a name the CALL itself writes, whose
    /// scope is the calling element's (§2023:8.4.6.3).</summary>
    public string? ScopePath { get; init; }

    /// <summary>True when the ACTIVATING element held the activated element's formal parameters and RETURNING item when it
    /// was compiled — an AS NESTED call, a program-prototype whose details §2023:12.3.8.4 GR10 a) / b) took from this
    /// compilation group or GR10 c) from the external repository, a user-defined function (§2023:12.3.8.4 GR11) — so §2023:14.8.2 /
    /// §2023:14.8.3 were checked at bind time and every argument carries its <see cref="BoundCallArg.Formal"/>. False for the
    /// lane whose activated program is located by name at run time with no compile-time signature: a dynamic Format-1 CALL.
    /// It decides whether the site lands its arguments itself
    /// (<c>CallEmitter.LandsAtRunTime</c>); whether it describes them is <see cref="CalleeCompiledHere"/>'s question.</summary>
    public bool CalleeSignatureKnown { get; init; }

    /// <summary>⛔ True only when the element this site activates is a DEFINITION this compilation group compiles — an AS
    /// NESTED call, a program-prototype CALL through §2023:12.3.8.4 GR10a's definition (or §2023:8.4.6.8's containing program)
    /// that names no other program, a user-defined function GR11 a) or §2023:8.4.6.6 resolved to its definition — so the
    /// activated element cannot differ from the signature the bind checked. Everywhere else the activated element is
    /// compiled elsewhere and can be recompiled with another signature after this site (a GR10 b) / GR11 b) prototype
    /// whose definition is in another group, GR10 c), a dynamic or pointer CALL), and §2023:14.9.4.4 GR3d — "the rules for
    /// conformance specified in 14.8.2, Parameters and 14.8.3, Returning items apply" to "the program being called" —
    /// is asked at run time against the activated element's registered formals: the site describes its operands
    /// (<c>CallEmitter.DescribesOperands</c>; DESIGN-external-repository §4.2).</summary>
    public bool CalleeCompiledHere { get; init; }

    /// <summary>The RETURNING item's §2023:14.8.3 description (<c>ActivationDescriptions.OfPlace</c>) when
    /// <see cref="CalleeCompiledHere"/> is false, for §2023:14.9.4.4 GR3d's run-time comparison with the activated program's
    /// registered returning item; null otherwise.</summary>
    public WiseOwl.Cobol.Runtime.ActivationDescription? ReturningDescription { get; init; }
}

/// <summary><c>CANCEL {literal|identifier}…</c> (ISO §2023:14.9.5): each target's next CALL finds its initial state
/// (GR3); contained programs cascade in reverse source order (GR4); open files close implicitly (GR9).
/// <paramref name="RefusesEveryActiveProgram"/> is which edition's GR5 the statement obeys
/// (<see cref="WiseOwl.Cobol.Runtime.DialectBehavior.CancelRefusesEveryActiveProgram"/>): from 2002 a CANCEL of
/// any active program raises EC-PROGRAM-CANCEL-ACTIVE; at 85 only one of a program called and not exited does, and a
/// CANCEL of the run unit's main program, never called, takes no action (§1985:X.5.3.4 GR8).
/// A target's <c>ScopePath</c> is <see cref="BoundCallProgram.ScopePath"/>'s fact, set for a target written as a
/// program-prototype-name (§2023:14.9.5.4 GR1 c).</summary>
public sealed record BoundCancel(
    IReadOnlyList<(string? LiteralName, BoundOperand? DynamicName, string? ScopePath)> Targets, bool RefusesEveryActiveProgram) : BoundStatement;

/// <summary><c>EXIT PROGRAM [RAISING …]</c> (ISO §2023:14.9.14 Format 2): in a program NOT under the control of a
/// calling runtime element it is equivalent to CONTINUE (GR2 — "no exception condition is raised even if the
/// RAISING phrase is specified"); in a called program it returns to the activator per the GOBACK rules (GR3),
/// staging <paramref name="Raising"/> for re-raise in the activator. The distinction is a RUNTIME property of
/// the activation, so the bound node is unconditional and the emitted code tests the activation flag.
/// (Archaic at 2023 — Annex F.1; flagged, not rejected.)</summary>
public sealed record BoundExitProgram(BoundRaising? Raising = null) : BoundStatement;

/// <summary><c>GOBACK [RETURNING x] [RAISING … | WITH {NORMAL|ERROR} STATUS [value]]</c> (ISO §2023:14.9.18):
/// terminates the executing program — return to the caller in a called program (GR2), STOP-equivalent in a main
/// program (GR3). <paramref name="ReturningSource"/> moves into the procedure-division RETURNING item before
/// return (the activation result, GR2); <paramref name="Raising"/> stages an exception condition for re-raise in
/// the activator; <paramref name="Status"/> (COBOL-2023; §2023:14.9.18.2's choice indicators let it accompany RAISING) passes the termination
/// status to the OS — but ONLY in a main program (GR3/GR10; a called-program status phrase is inert, GR2), so the
/// emit guards it with <c>!__asCalled</c>. COBOL-2002+ (the STATUS phrase 2023+).</summary>
public sealed record BoundGoback(BoundOperand? ReturningSource, BoundRaising? Raising = null,
    TerminationStatus? Status = null) : BoundStatement, IBoundTransfersControl
{
    /// <summary>The move of <see cref="ReturningSource"/> into the program's procedure-division RETURNING item,
    /// BOUND through <c>MoveBinder.BindMoveOf</c> (<see cref="ImplicitMovePhrase.GobackReturning"/>) so the
    /// written GOBACK RETURNING gets the syntax screens and storage facts an explicit MOVE of the same pair does
    /// (the binder builds it, not the emitter). Null when there is no RETURNING phrase, or when the
    /// program has no RETURNING item: then the binder has folded <see cref="ReturningSource"/> into
    /// <see cref="Status"/> (the extension's main-program exit status).</summary>
    public BoundMove? ReturningMove { get; init; }
}
