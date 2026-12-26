// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ── The EC exception-condition model (ISO §2023:14.6.13 / §2023:14.9.29 / §2023:14.9.33 / §2023:14.9.49 F3;
//    CONDITIONS_EXCEPTIONS_DESIGN D9–D12) ─────────────────────────────────────────────────────────────

/// <summary>The per-statement EC checking decision, computed at BIND time from the compile-time TurnState
/// (deep-dive D10 — bound nodes carry no parse context, so the line-anchored TURN fold happens in the binder and
/// its RESULT travels on the bound tree; the emitter renders guards from this record only).</summary>
/// <param name="Enabled">The enabled (level-3 exception-name, file, with-location) triples RELEVANT to this
/// statement's kind — EC-SIZE-* for arithmetic, EC-I-O-* per referenced file connector, EC-OVERFLOW-* for
/// STRING/UNSTRING, EC-PROGRAM-* for CALL/CANCEL, EC-ARGUMENT-FUNCTION for intrinsic-bearing statements. An
/// empty decision binds NO wrapper (the zero-scaffolding rule), unless <see cref="IdentificationEndsStatement"/> holds of a statement whose operands activate a runtime element. ⛔ <b>WithLocation is PER
/// (name, file) PAIR, never per statement</b> — §2023:15.32.3 RV1 / §2023:15.30.3 RV1 key the 63-spaces/one-space answer on
/// "the TURN directive … that enabled checking for THE EXCEPTION CONDITION associated with the last exception
/// status": one condition enabled WITH LOCATION must not make a sibling condition's raise record location
/// information (kb/Work R06 — the former per-statement bool did exactly that).</param>
/// <param name="StatementName">The uppercase statement name (§2023:15.32.3 RV2, Table 12).</param>
/// <param name="Location">The pre-rendered §2023:15.30.3 RV2 location string ("element; para[ OF section]; line").</param>
public sealed record EcStatementInfo(
    IReadOnlyList<(string Ec, FileModel? File, bool WithLocation)> Enabled,
    string StatementName,
    string Location)
{
    /// <summary>What the statement's own rule says of a condition raised while it identifies its operands. Set by <c>EcNameSetBinder.EcWrap</c>.</summary>
    public IdentificationRule Identification { get; init; }

    /// <summary>The names whose checking is enabled here only for a file that is in one of the open modes a WHEN phrase names (<see cref="TurnState.EnabledInModes"/>). They
    /// are no names of <see cref="Enabled"/>: the statement's I-O hook asks the file's mode when the condition is detected (<c>EcState.IoChecksFor</c>).</summary>
    public IReadOnlyList<(string Ec, FileModel? File, EnabledModes Modes)> EnabledInModes { get; init; } = [];

    /// <summary>⛔ A CONDITION RAISED WHILE THE STATEMENT IDENTIFIES ITS OPERANDS ENDS IT (<see cref="Identification"/>). A fatal condition ends every statement; this is what a
    /// NONFATAL one needs, whose raise otherwise returns to the statement (§2023:14.6.13.1.4 3) and 4)); an exception object is one, and no TURN enables it
    /// (§2023:14.6.13.1.5). The raise sites that read it are <c>ExceptionState.IdentificationEndsStatement</c>'s.</summary>
    public bool IdentificationEndsStatement => Identification is not IdentificationRule.StatementGoesOn;
}

/// <summary>The rule a statement has of its own for a condition raised while it identifies its operands.</summary>
public enum IdentificationRule
{
    /// <summary>None: the general rule of the condition decides (§2023:14.6.13.1.4).</summary>
    StatementGoesOn,

    /// <summary>An arithmetic statement with a SIZE ERROR phrase, from COBOL-2002: "Any exception condition, including EC-SIZE, that is raised during item identification for the
    /// operands … is processed as defined for that exception condition and execution of the arithmetic statement ceases" (§2023:14.7.5 p2; §2014:14.7.4 p2; §2002:14.6.4 p2).</summary>
    ArithmeticCeases,

    /// <summary>A CALL or an INVOKE statement: its operands are evaluated at its beginning, and "If an exception condition exists, no program is called" (§2023:14.9.4.4 GR3a;
    /// §2014:14.9.4.3 GR3a; §2002:14.8.4.3 GR3a) and "no method is invoked" (§2023:14.9.23.4 GR7a; §2014:14.9.22.3 GR7a; §2002:14.8.22.3 GR7a). What the element propagates
    /// is no condition of an operand, so the rule ends where the element returns (<c>OperandEvaluationEmitter.ElementReturned</c>).</summary>
    NothingActivated,
}

/// <summary>A statement bound under ENABLED exception-condition checking (>>TURN … CHECKING ON in scope at its
/// line, §2023:7.3.25.4 GR6): the emitter sets the statement EC context, emits <paramref name="Inner"/> with the
/// per-raise-point guards, and clears it. Absent wherever checking is off — checking-off emits NOTHING new — save round a statement that an exception object an operand's
/// activation propagates can end (<see cref="EcStatementInfo.IdentificationEndsStatement"/>), for which a group with no EC feature emits nothing either.</summary>
public sealed record BoundEcChecked(BoundStatement Inner, EcStatementInfo Info) : BoundStatement, IBoundStatementLayer
{
    /// <inheritdoc/>
    public IEnumerable<BoundStatement> Layered() => [Inner];

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with { Inner = map(Inner) };
}

/// <summary>A statement that carries its own §2023:7.3.25 checking state to run time because the exception-name it may raise is NOT known at compile time:
/// the activating statements CALL, INVOKE (typed or universal) and the lowered user-defined-function reference, and the messaging statements SEND and RECEIVE.
/// <para><b>Activation.</b> ISO §2023:14.9.18.4 GR1b: a condition a <c>GOBACK / EXIT … RAISING</c> stages in the activated element "is raised in the activating
/// runtime element if checking for that exception condition is enabled in the ACTIVATING runtime element". The activated element cannot answer that — under
/// separate compilation it cannot even see this element — and the propagated name is not known until run time (<c>RAISING LAST EXCEPTION</c>), so the answer
/// travels as the activating STATEMENT's own checking state and is consulted by the site's propagation pickup.</para>
/// <para><b>Messaging.</b> The message control system raises every EC-MCS condition, and a requestor's RECEIVE raises the name a server chose to send (§2023:14.9.38.4
/// GR8): the runtime asks the statement's profile whether checking for the name is enabled (DESIGN-message-control.md §4.5).</para>
/// Implementing this interface is the one thing that obliges a bound node to carry the profile; the test is taken from the statement's profile, not in the callee at bind
/// time, so the pickup is gated more finely than the compilation group's EC participation.</summary>
public interface IProfiledStatement
{
    /// <summary>The §2023:7.3.25 checking state governing THIS statement in THIS source element
    /// (<c>TurnState.ProfileAt</c>), queryable at run time for a name chosen at run time.</summary>
    WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile CheckingProfile { get; }

    /// <summary>Return this node carrying <paramref name="profile"/>. It exists so ONE site — the
    /// <c>BindStatement</c> exit every statement funnels through — stamps every activating node, including the
    /// hoisted ones inside a desugar sequence: a new activating node inherits the stamp by implementing the
    /// interface, never by remembering to set a property at its own construction site.</summary>
    BoundStatement WithCheckingProfile(WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile profile);
}

/// <summary><c>RAISE EXCEPTION exception-name-1</c> (ISO §2023:14.9.29; SR1 — level-3 only, validated at bind).
/// The TURN decision is baked in at bind time (§2023:14.6.13.1.1: an exception condition is raised only when checking
/// is enabled): <paramref name="Enabled"/> false + nonfatal ⇒ the statement is a no-op (§2023:14.6.13.1.4 first
/// sentence — "execution continues as if the exception did not occur"); false + fatal ⇒ the implementor-defined
/// §2023:14.6.13.1.3 GR8 case — this implementation terminates loudly (§1.4) through the runtime's one unchecked abort, which
/// names no condition (<c>ExceptionState.RaiseNotEnabled</c>). The RAISE identifier-1 (exception object)
/// form binds loud until the OO wave.</summary>
public sealed record BoundRaise(
    string EcName, bool Fatal, bool Enabled, bool WithLocation, string Location) : BoundStatement;

/// <summary><c>RESUME AT {NEXT STATEMENT | procedure-name}</c> (ISO §2023:14.9.33): unwinds the active declarative
/// via the runtime ResumeSignal; <paramref name="TargetPc"/> is the resolved NONdeclarative pc (SR3), or the
/// <see cref="WiseOwl.Cobol.Runtime.Exceptions.DispatchResult.ResumeNext"/> sentinel — the raise site then falls through past the raising statement (GR2).</summary>
public sealed record BoundResume(int TargetPc) : BoundStatement;

/// <summary><c>SET LAST EXCEPTION TO OFF</c> (ISO §2023:14.9.39 Format 13): clears the run-unit last exception
/// status (§2023:14.6.13.1.1).</summary>
public sealed record BoundSetLastException : BoundStatement;

/// <summary>The bound RAISING phrase of GOBACK / EXIT PROGRAM (ISO §2023:14.9.18.2 / §2023:14.9.14.2 Format 2): either a
/// level-3 <paramref name="EcName"/> (with its catalog <paramref name="Fatal"/>ity and the bind-time TURN
/// <paramref name="Enabled"/> decision at the statement's line) or <paramref name="IsLast"/> (RAISING LAST
/// EXCEPTION — re-stages the current last exception status). The identifier (exception-object) form binds loud
/// until the OO wave.</summary>
public sealed record BoundRaising(string? EcName, bool IsLast, bool Fatal,
    Place? ObjectSource = null,
    // kb/Work R07 — the RAISING statement's §2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands, per-condition like BoundRaise's
    // (§2023:7.3.25.4 GR7 keys them on the TURN governing THIS name at THIS line). StatementName is the Table 12
    // name: GOBACK, or EXIT (EXIT PROGRAM / FUNCTION / METHOD are formats of the EXIT statement).
    bool WithLocation = false, string? StatementName = null, string? Location = null,
    // The LAST leg's §2023:14.9.18.4 GR1b.3.a input: the containing source element's PROCEDURE DIVISION header RAISING
    // list. A level-3 EC-USER condition NOT in it propagates as EC-RAISING-NOT-SPECIFIED instead — decidable only
    // at run time, because the LAST arm's name is.
    IReadOnlyList<string>? PdRaising = null);
// ObjectSource: the GOBACK/EXIT … RAISING identifier-1 leg (§2023:14.9.18.3 SR4; the EC-OO wave) — exactly one
// of EcName / IsLast / ObjectSource is set. Objects are NOT TURN-gated (§2023:7.3.25 takes names only), so the
// Fatal field is meaningless on this leg (the §2023:14.6.13.1.5 activator rules decide fatality).
//
// ⛔ THERE IS DELIBERATELY NO `Enabled` FIELD (and ExceptionCheckingProfileDriftTests keeps it
// that way). §2023:14.9.18.4 GR1b asks whether checking is enabled in the ACTIVATING runtime element, and the
// activator is not known when this node is bound — it is not even in the compilation group under separate
// compilation. The enablement test lives at the activating statement, which carries its own
// <see cref="WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile"/>; staging here is unconditional.

/// <summary>RAISE identifier-1 (ISO §2023:14.9.29; §2023:14.6.13.1.5 — the EC-OO wave): raise an exception OBJECT.
/// <paramref name="Source"/> is the object reference raised: a data item, or the temporary a computed identifier or SELF
/// fills (SELF through the one OO identifier door). NEVER fatal by itself (GR2): the F4 declarative runs if
/// one matches, else execution continues with the next statement.</summary>
public sealed record BoundRaiseObject(Place Source) : BoundStatement;
