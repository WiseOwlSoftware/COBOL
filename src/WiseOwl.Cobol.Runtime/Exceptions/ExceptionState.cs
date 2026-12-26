// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The run-unit-wide LAST EXCEPTION STATUS register (ISO/IEC 1989:2023 §2023:14.6.13.1.1: "a last exception status
/// exists for the entire run unit … set to indicate the last level-3 exception condition that was raised"), plus
/// the associated information the EXCEPTION-FILE / EXCEPTION-LOCATION / EXCEPTION-STATEMENT functions interrogate
/// (§2023:15.28/§2023:15.30/§2023:15.32) and the propagation slot GOBACK/EXIT … RAISING uses to re-raise in the activator
/// (§2023:14.9.18 / §2023:14.9.14). It is written ONLY when checking for the condition is enabled (§2023:14.6.13.1.1) — the
/// generated raise sites are themselves gated by the compile-time TurnState. <c>SET LAST EXCEPTION TO OFF</c>
/// (SET Format 13, §2023:14.9.39) maps to <see cref="Clear"/>.
/// One INSTANCE per run unit, owned by <see cref="RunUnit"/> (DESIGN-runtime-library §2.6 — "a last exception
/// status exists for the entire run unit" makes the run unit the correct owner); the static
/// <see cref="ExceptionState"/> shim keeps the emitted surface unchanged pre-G8.
/// </summary>
public sealed class ExceptionEngine
{
    /// <summary>The run unit's engine, linked to the run unit's ONE activation record (<see cref="ModuleStack"/>)
    /// so a staged <c>GOBACK / EXIT … RAISING</c> condition can name the activation it was staged FOR
    /// (§2023:14.9.18.4 GR1b; Arm B).</summary>
    public ExceptionEngine(IActivationIdentity activations) => _activations = activations;

    private readonly IActivationIdentity _activations;
    /// <summary>The last raised level-3 exception-name (uppercase), or null when no exception condition exists.</summary>
    public string? LastName { get; private set; }

    /// <summary>Whether the last raised exception condition is fatal (Table 13 category; EC-*-IMP ⇒ fatal here).</summary>
    public bool LastFatal { get; private set; }

    /// <summary>The file-connector key associated with the last EC-I-O exception (null for non-I-O conditions
    /// and for an EC-I-O whose exception-name a RAISE, EXIT RAISING or GOBACK RAISING statement specifies — §2023:15.28.4 RV1b).</summary>
    public string? LastFile { get; private set; }

    /// <summary>The two-character I-O status associated with the last EC-I-O exception (§2023:15.28.4 RV1c).</summary>
    public string? LastIoStatus { get; private set; }

    /// <summary>The §2023:15.30.3 RV2 location string ("element; paragraph[ OF section]; line-id"), captured ONLY when
    /// the enabling TURN directive carried WITH LOCATION (§2023:7.3.25.4 GR7; the implementor choice of §2023:15.30.3 RV1 is
    /// NO information without LOCATION — recorded in the deep-dive).</summary>
    public string? LastLocation { get; private set; }

    /// <summary>The uppercase statement name that raised the last exception (§2023:15.32.3 RV2), captured only WITH
    /// LOCATION (r1 otherwise).</summary>
    public string? LastStatement { get; private set; }

    /// <summary>EXCEPTION-OBJECT (§2023:8.4.3.6) — the run unit's ONE predefined object reference (GR2):
    /// references the current exception object, null when none (GR1). Implicitly UNIVERSAL (§2023:8.4.3.6.3 SR2) —
    /// typed <see cref="CobolObject"/> per the D-U1 universal model. Set by RAISE identifier-1, by
    /// the GR1b2 activator-side pickup, and (GR15) it already holds the object when an F4 declarative
    /// enters; nulled by every NAMED raise (§2023:14.9.29.4 GR1) — one that is RAISED, i.e. whose checking is
    /// enabled (§2023:14.6.13.1.1; an un-raised RAISE nulls nothing, kb/Work PB867).</summary>
    public CobolObject? ExceptionObject { get; private set; }

    /// <summary>Record a raised exception OBJECT (§2023:14.6.13.1.5 (1)/(2): EXCEPTION-OBJECT references the
    /// object; the last exception status indicates an exception object — realized as the
    /// <see cref="ExceptionState.ObjectSentinel"/> LastName). Exception objects are NOT TURN-gated (§2023:7.3.25
    /// takes exception-NAMES only) and a RAISE of an object is never fatal by itself (§2023:14.9.29.4 GR2).</summary>
    public void SetObject(CobolObject? obj)
    {
        LastName = ExceptionState.ObjectSentinel;
        LastFatal = false;
        LastFile = null;
        LastIoStatus = null;
        LastStatement = null;
        LastLocation = null;
        ExceptionObject = obj;
    }

    // ── The AMBIENT statement context (kb/Work R14 — §2023:15.32.3 RV2 / §2023:15.30.3 RV2). The (Table-12 statement
    // name, location) pair is a property of the RAISING STATEMENT, so it travels ambiently: the emitted
    // checked-statement wrapper enters it (with the set of names whose enabling TURN carried WITH LOCATION —
    // the pair is per-CONDITION, §2023:15.32.3 RV1 / kb/Work R06) and restores the prior context on exit, and
    // every raise site that calls the 2-argument Set — SEARCH's range conditions, CONTINUE AFTER, the
    // nonfatal ambient gates, the runtime string/storage sites — picks the pair up WITHOUT threading it.
    // Before this channel, only the sites an emitter could hand literals to answered r2; every other site
    // returned 63 spaces under WITH LOCATION (the F3 defect family). ──────────────────────────────────────────

    // The context lives IN the checking state (CheckingFlags.Statement), so it has the flags' scope: a checking
    // BASELINE (PushAllCheckingOff — an activation, a USE procedure, a PERFORMed range) starts other source text with
    // no context, and its restore brings the activating statement's back.

    /// <summary>Enter a checked statement's ambient context; returns the PRIOR context for the emitted
    /// finally's <see cref="ExitStatement"/> (save/restore, so a nested activation — a CALL inside the
    /// statement — restores the caller's context on return).</summary>
    public (string? Stmt, string? Loc, string[]? Names) EnterStatement(string stmt, string loc, string[] locNames)
    {
        var prior = _checking.Statement;
        _checking.Statement = (stmt, loc, locNames);
        return prior;
    }

    /// <summary>Restore the prior ambient statement context (the emitted finally).</summary>
    public void ExitStatement((string? Stmt, string? Loc, string[]? Names) prior) => _checking.Statement = prior;

    /// <summary>Record a raised non-I-O exception condition (§2023:14.6.13.1.1: sets the last exception status;
    /// EXCEPTION-OBJECT is set to null — §2023:14.9.29.4 GR1). With no explicit pair, the §2023:15.32.3 RV2 / §2023:15.30.3 RV2
    /// operands come from the AMBIENT statement context — and only when the raised NAME is one the enabling
    /// TURN covered WITH LOCATION at this statement (r1 answers spaces for the rest).</summary>
    public void Set(string name, bool fatal, string? statement = null, string? location = null)
    {
        LastName = name.ToUpperInvariant();
        if (statement is null && _checking.Statement is { LocationNames: { } names } ambient
            && System.Array.IndexOf(names, LastName) >= 0)
        {
            statement = ambient.Name;
            location = ambient.Location;
        }
        LastFatal = fatal;
        LastFile = null;
        LastIoStatus = null;
        LastStatement = statement;
        LastLocation = location;
        ExceptionObject = null;
        _propagatedObject = default;   // a NAMED raise supersedes any staged object (the slots are exclusive)
        if (fatal) MarkFatalInDeclaratives();
    }

    // ── The DECLARATIVE ACTIVATION RECORD (§2023:14.6.13.1.2 GR1; Task B) ──────────────────────
    // "Normal completion of a declarative procedure": a declarative does not complete normally when an EXIT PROGRAM, GOBACK,
    // RESUME or STOP of its own source unit is executed during it. That is the whole of GR1 at COBOL-2002 and COBOL-2014
    // (§2002:14.5.12.1.1 GR1, §2014:14.6.12.1.1 GR1, which also list EXIT FUNCTION and EXIT METHOD); COBOL-2023 adds "or a
    // fatal exception occurs within the scope of the declarative". A statement that ends the declarative leaves through its
    // own signal. What the declarative survives leaves NO trace in its control flow and lands here: the fatal exception, a
    // RESUME that §2023:14.9.33.4 GR1 made a CONTINUE, and a RESUME that ended ANOTHER declarative run during this one. The
    // scope is DYNAMIC (a declarative may PERFORM procedures and CALL programs), so the record is run-unit state, a stack of
    // the declaratives now executing. The edition is each declarative's own: a run unit can mix them.

    private readonly List<(object Owner, bool FatalCounts, bool NotNormal)> _declaratives = [];

    /// <summary>A declarative begins executing: open its activation record, under the rule of the running element's
    /// <see cref="Edition"/>. <paramref name="owner"/> is the identity of
    /// the invoking element's guard array (the emitted <c>__useActive</c> — per program instance), which is how "a
    /// RESUME … specified in this program" is told from one in another program of the call chain. Returns the token
    /// <see cref="LeaveDeclarative"/> and <see cref="DeclarativeNotNormal"/> take.</summary>
    public int EnterDeclarative(object owner)
    {
        _declaratives.Add((owner, FatalCounts: DialectBehaviors.IsActive(DialectBehavior.FatalExceptionEndsDeclarativeAbnormally, Edition), NotNormal: false));
        IO.IoStatusTrace.Enter(_declaratives.Count, SelectedBy);
        SelectedBy = null;   // taken: a declarative this one runs was not selected by that status
        return _declaratives.Count - 1;
    }

    /// <summary>The declarative whose record <paramref name="token"/> names stops executing (the emitted finally, so
    /// it runs on every unwind): close it and any record a nested unwind left above it. A token of −1 — the
    /// invoker was running something that is not a declarative — is a no-op.</summary>
    public void LeaveDeclarative(int token)
    {
        if (token >= 0 && token < _declaratives.Count)
        {
            _declaratives.RemoveRange(token, _declaratives.Count - token);
            IO.IoStatusTrace.Leave(_declaratives.Count);
        }
    }

    /// <summary>The file whose I-O status selected the USE procedure the I-O hook is invoking now, or null: the I-O status trace's
    /// pairing of a declarative with its status (<c>IoStatusTrace.Select</c>).</summary>
    internal string? SelectedBy { get; set; }

    /// <summary>How many declaratives are executing now (the I-O status trace's USE-procedure depth).</summary>
    internal int DeclarativeDepth => _declaratives.Count;

    /// <summary>Did the declarative <paramref name="token"/> names fail to complete normally (§2023:14.6.13.1.2 GR1;
    /// §2014:14.6.12.1.1 GR1; §2002:14.5.12.1.1 GR1)?
    /// False for the −1 token of a non-declarative.</summary>
    public bool DeclarativeNotNormal(int token) =>
        token >= 0 && token < _declaratives.Count && _declaratives[token].NotNormal;

    /// <summary>Mark every open declarative record of <paramref name="owner"/> as not having completed normally: one of
    /// its RESUME statements was executed, and the rule's wording is "a RESUME … that is specified in this … program", so
    /// another program's declaratives in the call chain are not marked. The rule is the same at every edition
    /// (§2002:14.5.12.1.1 GR1, §2014:14.6.12.1.1 GR1, §2023:14.6.13.1.2 GR1). Both arms of a RESUME ask it: the one
    /// §2023:14.9.33.4 GR1 made a CONTINUE, where it stands, and the one that ends its declarative, in <c>__RunUse</c>'s
    /// landing, for the declaratives of the same program that were running when that one was selected.</summary>
    public void MarkDeclarativesNotNormal(object owner)
    {
        foreach (ref var declarative in System.Runtime.InteropServices.CollectionsMarshal.AsSpan(_declaratives))
            if (ReferenceEquals(declarative.Owner, owner)) declarative.NotNormal = true;
    }

    /// <summary>A fatal exception condition was raised: every open declarative of a COBOL-2023 element has not completed
    /// normally (§2023:14.6.13.1.2 GR1, "a fatal exception occurs within the scope of the declarative", whose scope is
    /// dynamic, so a fatal inside a CALLed program is within its caller's declarative). COBOL-2002 and COBOL-2014 have no such
    /// condition: a declarative of theirs that handled the exception and ran to its end completed normally.</summary>
    private void MarkFatalInDeclaratives()
    {
        foreach (ref var declarative in System.Runtime.InteropServices.CollectionsMarshal.AsSpan(_declaratives))
            if (declarative.FatalCounts) declarative.NotNormal = true;
    }

    /// <summary>Record a raised EC-I-O exception condition with its file connector and I-O status
    /// (the §2023:15.28 EXCEPTION-FILE information).</summary>
    public void SetIo(string name, bool fatal, string file, string ioStatus, string? statement = null, string? location = null)
    {
        Set(name, fatal, statement, location);
        LastFile = file;
        LastIoStatus = ioStatus;
    }

    /// <summary><c>SET LAST EXCEPTION TO OFF</c> (ISO §2023:14.9.39 Format 13): the last exception status indicates
    /// that no exception condition exists.</summary>
    public void Clear()
    {
        LastName = null;
        LastFatal = false;
        LastFile = null;
        LastIoStatus = null;
        LastStatement = null;
        LastLocation = null;
        ExceptionObject = null;
        _propagated = null;
        _propagatedObject = default;
    }

    // ── GOBACK / EXIT … RAISING propagation (§2023:14.9.18 GR / §2023:14.6.13.1.3 #6 shape) ────────────────────────────

    /// <summary>The condition a <c>GOBACK / EXIT … RAISING</c> staged for its activator. <paramref name="File"/> and
    /// <paramref name="IoStatus"/> are the file connector and I-O status an EC-I-O condition is associated with: the LAST phrase sets
    /// "that exception condition … to exist in the activating runtime element" (§2023:14.9.18.4 GR1b3a), the one raised, whose origin
    /// is the input-output statement, so <c>FUNCTION EXCEPTION-FILE</c> gives its status and file-name there (§2023:15.28.4 RV1c). They
    /// are null for a condition the RAISING phrase names (RV1b) and for one of no file.</summary>
    private readonly record struct StagedCondition(
        string Name, bool Fatal, string? Statement, string? Location, long For, string? File = null, string? IoStatus = null);

    private StagedCondition? _propagated;

    // ── ⛔ A STAGED CONDITION NAMES THE ACTIVATION IT WAS STAGED FOR (Arm B) ──────────────────────
    // §2023:14.9.18.4 GR1b raises the condition "in the ACTIVATING runtime element if checking for that exception
    // condition is enabled in the activating runtime element" — ONE element, the one the returning element
    // returns to. Before this, the slot was run-unit-wide and anonymous, and "who takes it" was left to whichever
    // pickup ran next: an activator that emitted no pickup (an EC-free group — zero scaffolding) left it standing,
    // and the next EC-active pickup ANYWHERE in the run unit took it, running a declarative for a condition that
    // was never raised (a separately compiled EC-free main INVOKEs a raising method; a later EC-active program's
    // INVOKE of a method that raises NOTHING then ran its declarative). A CALL site hid the hole only because the
    // registry discarded behind every pickup-free CALL; an INVOKE is a direct .NET call with no such chokepoint.
    // So the RULE is written here, once, for every activation mechanism: staging records the activating
    // activation's identity (ModuleStack.ActivatingActivation — the frame beneath the returning element's own), and
    // a pickup takes the condition only when it runs IN that activation (ModuleStack.CurrentActivation). A staging
    // no pickup in its activator ever takes is simply never raised, which is GR1 b) for an unchecked activator.

    /// <summary>The activation a staging made NOW is for — the activator of the running (returning) element.</summary>
    private long StagingFor => _activations.ActivatingActivation;

    /// <summary>A staging made for <paramref name="stagedFor"/> is this pickup's to take: the pickup runs in that
    /// activation. A staging for any other activation is left alone — never raised here, and never discarded
    /// here either, because its own activator's pickup may still be ahead of it.</summary>
    private bool IsForThisActivation(long stagedFor) => stagedFor == _activations.CurrentActivation;

    /// <summary>STAGE an exception condition for the ACTIVATOR (GOBACK / EXIT PROGRAM / method-return … RAISING,
    /// §2023:14.9.18.4 GR1b / §2023:14.9.14.4 GR3). Staging is UNCONDITIONAL and raises nothing here: §2023:14.9.18.4 GR1b localises
    /// both the raise and its enablement test in the activating runtime element — "an exception condition is
    /// raised in the activating runtime element if checking for that exception condition is enabled in the
    /// activating runtime element" — and <see cref="TakeRaisedPropagation"/> is where both happen.
    ///
    /// <para>⛔ THIS DOES NOT CALL <see cref="Set"/>: that would make the returning element update the
    /// run unit's last exception status for a condition §2023:14.6.13.1.1 raises only "if checking for [it] is
    /// enabled" — in the OTHER element. The §2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands the RAISING statement contributes
    /// travel WITH the staged condition and are applied by the raise, so they still reach the
    /// activator's declarative; they do not pre-empt the enablement question.</para></summary>
    public void SetPropagating(string name, bool fatal, string? statement = null, string? location = null)
    {
        _propagated = new(name.ToUpperInvariant(), fatal, statement, location, StagingFor);
        _propagatedObject = default;   // the slots are mutually exclusive — a name supersedes a staged object
    }

    // ── The exception-OBJECT propagation slot (§2023:14.6.13.1.5; GOBACK/EXIT/EXIT METHOD … RAISING identifier).
    //    Mutually exclusive with _propagated — a GOBACK stages exactly ONE of a name or an object. ──

    private (bool Has, CobolObject? Obj, long For) _propagatedObject;

    /// <summary>Stage an exception OBJECT for the activator (GOBACK / EXIT PROGRAM / method-return RAISING
    /// identifier-1, §2023:14.9.18.4 GR1b): the returning element's status reflects the raise (GR1b1 via
    /// <see cref="SetObject"/>); the ACTIVATING site consumes via <see cref="TakePropagatedObject"/> and
    /// applies the §2023:14.6.13.1.5 activator rules (F4 → declarative; none → EC-OO-EXCEPTION).</summary>
    public void SetPropagatingObject(CobolObject? obj)
    {
        SetObject(obj);
        _propagatedObject = (true, obj, StagingFor);
        _propagated = null;
    }

    /// <summary>Consume the staged exception object at the activating CALL/INVOKE site — only when it was staged
    /// for THIS activation (the same identity test as <see cref="TakeRaisedPropagation"/>).</summary>
    public bool TakePropagatedObject(out CobolObject? obj)
    {
        obj = null;
        if (!_propagatedObject.Has || !IsForThisActivation(_propagatedObject.For)) return false;
        obj = _propagatedObject.Obj;
        _propagatedObject = default;
        return true;
    }

    /// <summary>Stage the LAST EXCEPTION for the activator — <c>GOBACK / EXIT … RAISING LAST EXCEPTION</c>,
    /// ISO §2023:14.9.18.4 GR1b.3
    ///
    /// <para><b>3 a)</b> "If an exception condition is currently raised, that exception condition is set to exist
    /// in the activating runtime element. If the exception condition is an exception object, additional rules are
    /// specified in 14.6.13.1.5 … If the exception condition is a level-3 exception for EC-USER and that
    /// exception condition is not specified in the RAISING phrase of the procedure division header of the source
    /// element in which this EXIT statement is contained, the EC-RAISING-NOT-SPECIFIED exception condition is set
    /// to exist in the activating runtime element instead of the EC-USER exception condition."
    /// Table 13 (§2023:14.6.13.1.6) makes EC-RAISING-NOT-SPECIFIED Fatal and names THIS case in its own third
    /// column.</para>
    /// <para><b>3 b)</b> "If no exception condition is raised, the RAISING phrase is ignored and no exception
    /// condition is set to exist in the activating runtime element" — a clear status stages nothing.</para>
    ///
    /// <para>The substitution is a RUN-TIME question and has no compile-time twin: the STATIC sibling of the same
    /// rule is §2023:14.9.18.3 SR2, discharged at bind (COBOL0717) for <c>RAISING EXCEPTION exception-name-1</c>,
    /// whose name is known then. Only the LAST arm reaches here, which is why this is the arm that needs the check.</para></summary>
    /// <param name="pdRaising">The containing source element's PROCEDURE DIVISION header RAISING list — the
    /// level-3 exception-names it specifies, or null when the header has no RAISING phrase. It crosses as the
    /// NAMES, with no encoding: an encode/decode pair would be one membership rule written in two places, and
    /// the site executes once per activation return.</param>
    /// <param name="statement">§2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands for the SUBSTITUTED condition, which the
    /// RAISING statement itself causes; null unless its TURN carried WITH LOCATION (§2023:7.3.25.4 GR7). The
    /// unsubstituted condition keeps the operands of the raise that actually set the status.</param>
    /// <param name="location">See <paramref name="statement"/>.</param>
    /// <param name="objectApplicable">Is the current exception OBJECT (when the status is one) "an object whose class
    /// is specified, or whose class is a subclass of a class specified, in the RAISING phrase of the procedure
    /// division header of the source element containing this EXIT or GOBACK statement", or one that "implements an
    /// interface specified" there (§2023:14.6.13.1.5 EXIT/GOBACK item 1) — the emitted type test over the element's ONE
    /// census (<c>ElementEmissionScope.PdRaisingObjectCsTypes</c>). When it is not, the GOBACK "is as if EXCEPTION
    /// EC-OO-EXCEPTION were specified in the RAISING phrase" and the NAMED condition is staged instead of the object.
    /// Ignored for a named status: its PD-header rule is <paramref name="pdRaising"/>.</param>
    public void SetPropagatingLast(bool objectApplicable, string[]? pdRaising = null, string? statement = null, string? location = null)
    {
        if (LastName == ExceptionState.ObjectSentinel)
        {
            // An OBJECT status re-propagates the OBJECT (GR1b3a's second sentence → the §2023:14.6.13.1.5 rules) — item 1
            // admits it only when the PD-header RAISING phrase names its class or an interface it implements; the
            // static discharge of RAISING identifier-1 (D-EO5: the declared class is checked at bind, SR4/SR5)
            // cannot reach LAST, whose object's class is known only here.
            if (objectApplicable) { _propagatedObject = (true, ExceptionObject, StagingFor); _propagated = null; }
            else SetPropagating(OoException, ExceptionCatalog.IsFatal(OoException));
            return;
        }
        StageLastName(pdRaising, statement, location);
    }

    private void StageLastName(string[]? pdRaising, string? statement, string? location)
    {
        if (LastName is not { } n) return;   // GR1b3b — nothing is raised, the RAISING phrase is ignored
        if (ExceptionCatalog.UnderLevel2(n, "EC-USER") && !Names(pdRaising).Contains(n, CobolNames.Comparer))
        {
            // GR1b3a's third sentence — the fatality comes from the catalog (Table 13), never a literal here.
            _propagated = new(RaisingNotSpecified, ExceptionCatalog.IsFatal(RaisingNotSpecified), statement, location, StagingFor);
        }
        else
            _propagated = new(n, LastFatal, LastStatement, LastLocation, StagingFor, LastFile, LastIoStatus);
        _propagatedObject = default;   // the slots are mutually exclusive
    }

    private const string RaisingNotSpecified = "EC-RAISING-NOT-SPECIFIED";

    /// <summary>AUTOMATIC PROPAGATION of an unhandled FATAL exception condition — ISO §2023:14.6.13.1.3 GR6: "If checking
    /// for the exception condition is enabled, and the exception condition is neither EC-FLOW-GLOBAL-EXIT nor
    /// EC-FLOW-GLOBAL-GOBACK, and there is an applicable PROPAGATE ON directive, the exception condition is propagated
    /// as if a GOBACK statement with the RAISING LAST EXCEPTION phrase were executed" (the §2023:7.3.21.4 GR2 effect of
    /// <c>&gt;&gt;PROPAGATE ON</c>). The emitted fatal default calls this only where the other three
    /// conditions already hold — checking is enabled (the raise happened), no declarative or WHEN phrase qualified,
    /// and the element was compiled under PROPAGATE ON — so what is decided here is the name exclusion, and the
    /// staging IS <see cref="StageLastName"/>: the condition just raised is the last exception status. Returns
    /// false (stage nothing) for the two excluded names, whose #7 termination then stands. The caller performs the
    /// GOBACK's return.</summary>
    public bool StageAutomaticPropagation(string name)
    {
        if (CobolNames.Same(name, "EC-FLOW-GLOBAL-EXIT")
            || CobolNames.Same(name, "EC-FLOW-GLOBAL-GOBACK"))
            return false;
        StageLastName(null, null, null);   // "as if … RAISING LAST EXCEPTION" — no PD-header operand: a fatal name is never EC-USER
        return true;
    }

    private const string OoException = "EC-OO-EXCEPTION";

    /// <summary>The ACTIVATOR-SIDE conversion of a propagated exception OBJECT no declarative took — ISO §2023:14.6.13.1.5
    /// EXIT/GOBACK item 4: "Otherwise, execution of the EXIT or GOBACK statement in the activated element is as if
    /// EXCEPTION EC-OO-EXCEPTION were specified in the RAISING phrase, instead of an exception object." The pickup
    /// has just taken the object; this re-stages the NAMED condition for THIS activation, so the pickup's one named
    /// arm (<see cref="TakeRaisedPropagation"/>) takes it through §2023:14.9.18.4 GR1b — raised only "if checking for
    /// that exception condition is enabled in the activating runtime element" — exactly as the named arm of every
    /// other GOBACK … RAISING does. The staging is for the CURRENT activation, unlike
    /// <see cref="SetPropagating"/>'s (which names the running element's activator): the activator is the element
    /// running now.</summary>
    public void ConvertObjectPropagationToNamed()
    {
        _propagated = new(OoException, ExceptionCatalog.IsFatal(OoException), null, null, _activations.CurrentActivation);
        _propagatedObject = default;
    }

    private static string[] Names(string[]? names) => names ?? [];

    /// <summary>THE ACTIVATOR-SIDE RAISE of a staged <c>GOBACK / EXIT … RAISING</c> condition — ISO §2023:14.9.18.4
    /// GR1 b), written in the one element the rule names. Take the staged condition; raise it here only if
    /// checking for THAT condition is enabled in THIS element at THIS statement
    /// (<paramref name="activatorChecking"/> is the activating statement's §2023:7.3.25 profile); when it is, update
    /// the last exception status (§2023:14.6.13.1.1 — "the associated exception condition is raised, the last
    /// exception status is set to indicate that exception condition") and report true so the site runs the
    /// §2023:14.9.49 Format-3 selection and the §2023:14.6.13.1.3/.4 disposition.
    ///
    /// <para>When it is NOT enabled the condition is discarded and false is reported: §2023:14.6.13.1.1's
    /// contrapositive — "if checking for an exception that occurs is not enabled, no exception condition is
    /// raised" — so there is nothing for §2023:14.6.13.1.3 to dispose of, fatal or not. (The FATAL arm does not
    /// terminate the run unit from inside the CALLEE on the strength of §2023:14.6.13.1.3 #8: that rule's latitude governs what
    /// may happen once a fatal condition EXISTS, and GR1 b) stops it coming into existence in an unchecked
    /// activator at all — the same rule <see cref="Control.ProgramTable"/> follows on the
    /// boundary-default path.)</para></summary>
    public bool TakeRaisedPropagation(string activatorChecking, out string name, out bool fatal)
    {
        name = "";
        fatal = false;
        if (_propagated is not { } p || !IsForThisActivation(p.For)) return false;   // not staged for THIS activation
        _propagated = null;
        if (activatorChecking == EcCheckingProfile.OfEvaluatingStatement.Encoded) activatorChecking = ClauseChecking;
        if (!EcCheckingProfile.Of(activatorChecking).Enabled(p.Name)) return false;   // GR1b — not raised here
        if (p is { File: { } file, IoStatus: { } ioStatus }) SetIo(p.Name, p.Fatal, file, ioStatus, p.Statement, p.Location);
        else Set(p.Name, p.Fatal, p.Statement, p.Location);
        name = p.Name;
        fatal = p.Fatal;
        return true;
    }

    // ── The ambient checking flags: ONE save/restore discipline ──────────────────────

    /// <summary>The executing statement's checking state as ONE value: see <see cref="CheckingFlags"/>.</summary>
    private CheckingFlags _checking;

    /// <summary>Is checking for <paramref name="condition"/> enabled at the executing statement?</summary>
    public bool IsChecked(CheckedCondition condition) => _checking[condition];

    /// <summary>Enable or disable checking for <paramref name="condition"/>, inside a scope that <see cref="SaveChecking"/> opened.</summary>
    public void SetChecking(CheckedCondition condition, bool enabled) => _checking.Set(condition, enabled);

    /// <summary>Open a checking SCOPE that keeps the current state: return it so the scope's <c>finally</c> can
    /// hand it back to <see cref="RestoreChecking"/>. A statement guard takes this before it sets the flags its
    /// own statement enables, so leaving the statement RESTORES what was in force — it never assumes "off"
    /// (a reset to <c>= false</c> would clear an ENCLOSING statement's enable, and the raise
    /// site it guarded later in the same statement would read "not enabled").</summary>
    public CheckingFlags SaveChecking() => _checking;

    /// <summary>Open a checking scope at the <b>BASELINE</b> — return the current state and disable ALL of it: every
    /// flag, and the ambient statement context the same value carries (<see cref="CheckingFlags.Statement"/>). Pair with <see cref="RestoreChecking"/> in a <c>finally</c>.
    ///
    /// <para>Enablement is a property of the SOURCE TEXT at the executing statement (§2023:7.3.25.4 GR6: checking "is
    /// enabled for the procedure division statements and procedure division headers that follow in the
    /// compilation group"; GR5: a TURN inside a statement "applies to any succeeding statement … whether or not
    /// that succeeding statement is within the scope of the statement in which the TURN directive is
    /// specified"). So wherever control reaches OTHER source statements while a statement guard's flags are
    /// standing, those statements start from all-off and set only what their own lines enable: a nested
    /// statement list inside a guarded statement, a procedure range run by a guarded PERFORM / SORT / MERGE, a
    /// USE procedure or exception-checking PERFORM handler (<c>__RunUse</c>), and an ACTIVATION — a CALL or
    /// function activation (<c>ProgramTable.CallProgram</c>) or a method body. §2023:14.9.28.4 GR14's "implicit PUSH
    /// ALL followed by TURN OFF ALL" for imp-2..imp-5 is one instance of this, not a separate mechanism.</para></summary>
    public CheckingFlags PushAllCheckingOff()
    {
        var saved = _checking;
        _checking = default;   // TURN OFF ALL — every flag, including any added after this was written
        return saved;
    }

    /// <summary>Close a checking scope opened by <see cref="SaveChecking"/> or <see cref="PushAllCheckingOff"/>:
    /// restore the ambient state it returned (GR14's <b>implicit POP ALL</b> is this).</summary>
    public void RestoreChecking(CheckingFlags saved) => _checking = saved;

    // ── §2023:14.6.13.1.1's RAISE RULE, WRITTEN ONCE ───────────────────────────────────────────────────────────────
    //
    // "If checking for an exception condition is enabled and an exception status indicator is set as a result of an
    // exception detected during the execution of a statement, the associated exception condition is raised, the
    // last exception status is updated …" (§2023:14.6.13.1.1) — and, the same clause's contrapositive, "if checking for
    // an exception that occurs is not enabled, no exception condition is raised". A raise site names the condition and
    // nothing else: the bit it is checked by, the name it records, Table 13's fatality and what its own rule says of the interrupted
    // operation are all the condition's one row of ExceptionCatalog, so no site can read a neighbour's bit or state a fatality.

    /// <summary>Raise <paramref name="condition"/> when checking for it is enabled at the executing statement; otherwise nothing is
    /// recorded and the raise site's documented outcome stands (<see cref="CheckedCondition"/>).
    /// <para><b>A FATAL condition</b> records the last exception status and throws <see cref="CobolFatalException"/>, which the emitted
    /// statement guard catches for the §2023:14.6.13.1.3 #4/#5 dispatch (a USE declarative, an exception-checking PERFORM's WHEN) and
    /// otherwise carries to the run-unit boundary for #7's abnormal termination.</para>
    /// <para><b>A NONFATAL condition</b> records the last exception status and RUNS THE §2023:14.6.13.1.4 #3 SELECTION, the half a runtime
    /// raise site must not skip: "If checking for that exception condition is enabled, processing of the statement is
    /// INTERRUPTED and one of the following occurs in the order specified … 3) If there is an applicable USE
    /// statement in the source unit that specifies the exception-name associated with the exception condition …
    /// the associated declarative is executed … 4) Execution of the statement continues as specified in the
    /// rules for that statement." #3 and #4 are ALTERNATIVES, so the outcome is decided by whether a declarative
    /// qualified:</para>
    /// <list type="bullet">
    /// <item><see cref="DispatchResult.NoHandler"/> — no qualifying declarative (or this element has no F3 machinery at all): #4, the raise
    /// site returns and its documented outcome stands (the substitution character is stored, the table
    /// grows, the range is empty).</item>
    /// <item><see cref="DispatchResult.Normal"/> — a USE procedure or a WHEN phrase RAN and completed. Where execution goes on is
    /// <see cref="NonfatalOutcome(int, AfterProcedure)"/>'s one rule: at COBOL-2023 after the interrupted statement, unless the condition's own
    /// rule goes on inside it (<see cref="EcInfo.After"/>); at COBOL-2002 and COBOL-2014 inside it, so the raise site returns and the
    /// statement finishes.</item>
    /// <item><see cref="DispatchResult.ResumeNext"/> / <c>≥ 0</c> — RESUME AT NEXT STATEMENT (§2023:14.9.33.4 GR2) / RESUME AT procedure-name
    /// (GR3, ≡ GO TO): an explicit transfer of control out of the interrupted statement, which unwinds the rest
    /// of it through <see cref="RaiseResumeSignal"/> — the raise site's own leg of the unwind, landing at the
    /// emitted nonfatal-gate wrapper (the declarative's own <see cref="ResumeSignal"/> leg ended at
    /// <c>__RunUse</c>, which is where this result came from).</item>
    /// </list>
    /// <para>⛔ The dispatcher is the ACTIVATION's, never a captured one: <see cref="ActivationContext.Selector"/> is the
    /// running activation's, pushed with its frame by the activation boundary (<c>ProgramTable</c>) and installed by a
    /// method's prologue, so a condition raised inside a CALLed program selects THAT program's declaratives
    /// (§2023:14.9.49.4 GR4a) and never the activator's.</para></summary>
    /// <param name="condition">The condition that exists.</param>
    /// <param name="detail">What happened, the text of a fatal condition's termination. A nonfatal condition carries none.</param>
    /// <returns>Whether the condition was raised and the raise site goes on.</returns>
    public bool RaiseIfEnabled(CheckedCondition condition, string detail)
    {
        if (!_checking[condition]) return false;
        if (condition == _deferred)   // §2023:14.7.6's CORRESPONDING region (DataIncompatibleDeferBegin)
        {
            _deferredDetail ??= detail;
            return true;
        }
        var info = ExceptionCatalog.Of(condition);
        Set(info.Name, info.IsFatal);
        if (info.IsFatal) throw new CobolFatalException(info.Name, detail);
        int r = _activations.Running.Selector?.NonfatalDispatch(info.Name) ?? DispatchResult.NoHandler;
        r = NonfatalOutcome(r, info.After);
        if (DispatchResult.FinishesStatement(r)) return true;
        throw new RaiseResumeSignal(r);   // §2023:14.9.33.4 GR2 (DispatchResult.ResumeNext) / GR3 (≥ 0)
    }

    /// <summary>The stop of a raise site that cannot return: raises <paramref name="condition"/> (<see cref="RaiseIfEnabled"/>), which throws when
    /// checking for it is enabled, and otherwise returns the abort that raises no condition (<see cref="UncheckedAbort"/>) for the
    /// caller to throw. It is for a rule that leaves the statement without an outcome and without anything to go on with: a reference through no storage
    /// (§2023:13.18.5.4 GR3, GR4), an INVOKE with no receiver or no method (§2023:14.9.23.4 GR5, GR7b).</summary>
    public CobolImplementorFatalException Violation(CheckedCondition condition, string detail)
    {
        RaiseIfEnabled(condition, detail);
        return UncheckedAbort(ExceptionCatalog.Of(condition).Name, detail);
    }

    /// <summary>⛔ WHERE CONTROL GOES AFTER A NONFATAL CONDITION WAS PROCESSED, THE ONE RULE, read by every raise site: the emitted
    /// selections (<c>EcEmitter.Select</c>) and the run time's own (<see cref="RaiseIfEnabled"/>). <paramref name="selected"/> is the
    /// selection's result; the answer is <see cref="DispatchResult.ResumeNext"/> where the statement is left, as RESUME AT NEXT STATEMENT
    /// leaves it, <see cref="DispatchResult.NoValue"/> where the operand being evaluated has no value, a result of <see cref="DispatchResult.FinishesStatement"/> where it goes on, and a RESUME AT procedure-name as it came.
    /// <list type="bullet">
    /// <item>RESUME AT NEXT STATEMENT leaves the statement, unless the condition's rule lets the operation continue after it
    /// (<paramref name="after"/>).</item>
    /// <item>Under <see cref="IdentificationEndsStatement"/> "execution of the arithmetic statement ceases" (§2023:14.7.5 p2; §2014:14.7.4 p2;
    /// §2002:14.6.4 p2), "no program is called" (§2023:14.9.4.4 GR3a) and "no method is invoked" (§2023:14.9.23.4 GR7a), whether a procedure ran or none qualified, unless the condition's rule lets the operation continue: "Execution
    /// resumes as indicated for that exception condition". While an argument is evaluated (<see cref="BeginArguments"/>, <see cref="ArgumentOutcomeOf"/>) "no function is
    /// activated" in the same way (§2023:8.4.3.2.4 GR6a). The answer is then <see cref="DispatchResult.NoValue"/>.</item>
    /// <item>COBOL-2023, a procedure that completed (<see cref="DispatchResult.Normal"/>, or <see cref="DispatchResult.NotNormal"/>, which no
    /// rule of an interrupted statement keys on): "If the exception condition is not fatal, control is returned to an implicit CONTINUE statement following the
    /// statement whose execution caused the exception" (§2023:14.9.49.4 GR13 a), of a USE procedure; §2023:14.9.28.4 GR20 says the same
    /// of a WHEN phrase). The statement goes on instead where a rule says so: the condition's own (<paramref name="after"/>) or the statement's
    /// (<see cref="NonfatalGoesOnChecking"/>).</item>
    /// <item>COBOL-2002, COBOL-2014, the same procedure: "execution continues as specified in the statement for normal execution"
    /// (§2002:14.5.12.1.3 2); §2014:14.6.12.1.3 2)), and their USE statements have no rule like GR13 a). The statement goes on.</item>
    /// </list>
    /// After a procedure the statement's NOT phrase is not executed (the same rules' last sentence), which the count of
    /// <see cref="ActivationContext.HandledNonfatals"/> tells it.</summary>
    private int NonfatalOutcome(int selected, AfterProcedure after) => NonfatalOutcome(selected, after, IdentificationEndsStatement || _checking.ArgumentDepth > 0);

    /// <summary><inheritdoc cref="NonfatalOutcome(int, AfterProcedure)"/></summary>
    /// <param name="selected">The selection's result.</param>
    /// <param name="after">What the condition's own rule says.</param>
    /// <param name="ends">Whether the condition ends what is being evaluated: the statement's identification, or an argument.</param>
    private int NonfatalOutcome(int selected, AfterProcedure after, bool ends)
    {
        if (DispatchResult.IsTransfer(selected)) return selected;
        bool continuesAfterResumeNext = after is AfterProcedure.GoesOnAfterResumeNext or AfterProcedure.GoesOnEitherWay;
        if (selected == DispatchResult.ResumeNext && !continuesAfterResumeNext) return selected;
        if (selected != DispatchResult.NoHandler) NoteHandledNonfatal();
        if (selected == DispatchResult.ResumeNext) return DispatchResult.Normal;
        if (ends && !continuesAfterResumeNext) return WithoutValue();
        bool goesOn = selected == DispatchResult.NoHandler || after is AfterProcedure.GoesOn or AfterProcedure.GoesOnEitherWay || NonfatalGoesOnChecking
            || !DialectBehaviors.IsActive(DialectBehavior.NonfatalProcedureLeavesTheStatement, Edition);
        return goesOn ? selected : DispatchResult.ResumeNext;
    }

    /// <summary><see cref="NonfatalOutcome(int, AfterProcedure)"/> for an emitted raise site. <paramref name="fatal"/>: the condition a returning
    /// element propagated, or a message control statement set, is fatal, which is known at run time only; its result stands.</summary>
    public int NonfatalOutcomeOf(int selected, bool fatal) => fatal ? selected : NonfatalOutcome(selected, AfterProcedure.LeavesTheStatement);

    /// <summary>⛔ THE OUTCOME OF A NONFATAL CONDITION RAISED WHILE AN ARGUMENT OF A FUNCTION OR OF AN INLINE METHOD INVOCATION IS EVALUATED: "no function is activated and execution
    /// proceeds as specified in General rule 6f" (§2023:8.4.3.2.4 GR6a; §2014:8.4.2.2.3 GR6a; §2002:8.4.2.2.3 GR5a, 5f). The function-identifier references "a temporary data item
    /// whose value is determined when the function is referenced" (GR1), which then has no value, and no statement has a rule for an operand without one: the statement is left, whether
    /// or not a procedure ran (determination D-FUNCTION-NOT-ACTIVATED). The emitted raise site of a condition that an activation propagates into an argument asks it; a condition
    /// the run time raises there is known by <see cref="BeginArguments"/>. <paramref name="fatal"/> as in <see cref="NonfatalOutcomeOf"/>.</summary>
    public int ArgumentOutcomeOf(int selected, bool fatal) => fatal ? selected : NonfatalOutcome(selected, AfterProcedure.LeavesTheStatement, ends: true);

    /// <summary><see cref="ArgumentOutcomeOf"/> for an exception object (<see cref="ObjectOutcomeOf"/>).</summary>
    public int ArgumentObjectOutcomeOf(int selected) => DispatchResult.FinishesStatement(selected) && selected != DispatchResult.NoHandler ? WithoutValue() : selected;

    /// <summary>The answer for an operand that has no value. The evaluation of every argument it stands in is over with it.</summary>
    private int WithoutValue()
    {
        _checking.ArgumentDepth = 0;
        return DispatchResult.NoValue;
    }

    /// <summary>⛔ THE ARGUMENTS OF A FUNCTION OR A METHOD ARE EVALUATED FROM HERE to <see cref="EndArguments"/>: a nonfatal condition the run time raises meanwhile, which is
    /// EC-DATA-CONVERSION of a content an argument reads (docs/CONFORMANCE.md DOC-A.1-31), keeps the element from being activated (<see cref="ArgumentOutcomeOf"/>). It is the
    /// only nonfatal condition of an operand's evaluation the run time raises itself, so nothing is counted while it is not checked. A condition that leaves the evaluation leaves
    /// the count to the statement's checking scope, which restores it, and to <see cref="WithoutValue"/>.</summary>
    /// <returns>The state <see cref="EndArguments"/> takes back.</returns>
    public int BeginArguments()
    {
        int outer = _checking.ArgumentDepth;
        if (_checking[CheckedCondition.DataConversion]) _checking.ArgumentDepth = outer + 1;
        return outer;
    }

    /// <summary>The arguments are evaluated and the element is activated, or has returned (<see cref="BeginArguments"/>).</summary>
    public void EndArguments(int outer) => _checking.ArgumentDepth = outer;

    /// <summary>The result of the selection for an exception object an activation propagated to the evaluation of an operand. An object is not one of the conditions
    /// of <see cref="NonfatalOutcome(int, AfterProcedure)"/>: after its procedure "execution continues as specified in the activating statement for normal execution"
    /// (§2023:14.6.13.1.5), except that a statement which such a condition ends while it identifies its operands is left (<see cref="IdentificationEndsStatement"/>). One no
    /// procedure took is raised as EC-OO-EXCEPTION next, whose selection decides.</summary>
    public int ObjectOutcomeOf(int selected) =>
        IdentificationEndsStatement ? ArgumentObjectOutcomeOf(selected) : selected;

    /// <summary>True while a statement runs whose own rule ends it when a condition was raised while its operands were identified (<see cref="NonfatalOutcome(int, AfterProcedure)"/>):
    /// an arithmetic statement with a SIZE ERROR phrase, of which "execution … ceases" (§2023:14.7.5 p2; §2014:14.7.4 p2; §2002:14.6.4 p2), and a CALL or INVOKE statement until
    /// its element returns, for "If an exception condition exists, no program is called" (§2023:14.9.4.4 GR3a; §2014:14.9.4.3 GR3a; §2002:14.8.4.3 GR3a; INVOKE §2023:14.9.23.4
    /// GR7a). Every nonfatal condition such an arithmetic statement can raise is one of its operands' identification (its own arithmetic raises the EC-SIZE names, which are
    /// fatal), so the whole statement stands under it. The statements of a phrase do not, nor does the activated element (<see cref="PushAllCheckingOff"/>).</summary>
    public bool IdentificationEndsStatement
    {
        get => _checking.IdentificationEndsStatement;
        set => _checking.IdentificationEndsStatement = value;
    }

    /// <summary>The checking state (<see cref="EcCheckingProfile.Encoded"/>) of the statement whose execution evaluates the activations written in clauses
    /// (<see cref="EcCheckingProfile.OfEvaluatingStatement"/>); empty when it enables nothing.</summary>
    public string ClauseChecking
    {
        get => _checking.ClauseChecking ?? "";
        set => _checking.ClauseChecking = value;
    }

    /// <summary>The result the input-output check hands a SUCCESSFUL statement after it selected over a warning
    /// (<see cref="DispatchResult.ForHandledWarning"/>), counted for the statement's NOT phrase. The operation is complete, so there is
    /// nothing of it to leave (§2023:14.9.49.4 GR7 b), GR12 b)).</summary>
    public int HandledWarning(int selected)
    {
        int result = DispatchResult.ForHandledWarning(selected);
        if (result == DispatchResult.HandledNonfatal) NoteHandledNonfatal();
        return result;
    }

    private void NoteHandledNonfatal() =>
        _activations.Running = _activations.Running with { HandledNonfatals = _activations.Running.HandledNonfatals + 1 };

    /// <summary>The running activation's <see cref="ActivationContext.HandledNonfatals"/>, which a statement with a NOT phrase reads
    /// when it begins and again before the phrase.</summary>
    public int HandledNonfatals => _activations.Running.HandledNonfatals;

    /// <summary>True while the executing statement is one whose own rule goes on after a nonfatal condition: GENERATE and TERMINATE
    /// ("execution resumes at the next report item, line, or report group", §2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5) and VALIDATE
    /// ("execution continues as if the exception condition had not been set to exist", §2023:14.9.50.4 GR6). Checking state of the
    /// statement like every other flag here, so a procedure or a called element that runs meanwhile starts without it.</summary>
    public bool NonfatalGoesOnChecking
    {
        get => _checking.NonfatalGoesOn;
        set => _checking.NonfatalGoesOn = value;
    }

    /// <summary>True while the executing ACTIVATION is a COBOL-85 runtime element: the running activation's
    /// <see cref="ActivationContext.IsCobol85"/>, pushed with its frame by the activation boundary (<c>ProgramTable</c>) from
    /// <see cref="ICobolProgram.Edition"/>, so a CALLed element of another edition answers by its own text. It is a property of
    /// the element's EDITION, never checking state: no PUSH ALL clears it and no TURN sets it (COBOL-85 has no exception
    /// conditions), which is why it is not a <see cref="CheckingFlags"/> field. Its readers are the run-time answers that differ by
    /// edition, and only those: <see cref="ArgumentError(string)"/> (what a broken argument rule does), <see cref="RefModViolation"/>
    /// (a reference modification out of range terminates without naming an exception condition) and <see cref="EditionRule"/>
    /// (which edition's rule a run-time message cites).</summary>
    [EditionDerived]
    public bool IsCobol85 => _activations.Running.IsCobol85;

    /// <summary>The edition the executing ACTIVATION was compiled for (85, 2002, 2014 or 2023; 2023 before the run unit's first
    /// activation): <see cref="ActivationContext.Edition"/>. Every exception a COBOL program ends with states its message in it
    /// (<see cref="CitingInForce"/>).</summary>
    public int Edition => _activations.Running.Edition;

    /// <summary>⛔ A RUN-TIME MESSAGE IN THE EXECUTING ELEMENT'S EDITION, asked by the constructors of the exceptions a run unit
    /// can end with (<see cref="CobolFatalException"/>, <see cref="CobolImplementorFatalException"/>, <see cref="CobolCallException"/>),
    /// so a site names the 2023 rule once and no path misses the choice: at COBOL-2002 and COBOL-2014 each citation becomes that
    /// edition's (<see cref="IsoCitations.InForce"/>). The run-time twin of the compiler's <c>EditionInfo.CitingInForce</c>.</summary>
    internal string CitingInForce(string message) => IsoCitations.InForce(Edition, message);

    /// <summary>⛔ THE RULE A RUN-TIME MESSAGE CITES, IN THE EXECUTING ELEMENT'S EDITION: <paramref name="rule1985"/>
    /// — a rule of ANSI X3.23-1985 or of its 1989 intrinsic-function amendment, printed bare in its edition form
    /// (<c>§1989:A.2.14.3 AR1</c>, <c>§1985:IV.4.3.8.4.4 GR4</c>) — when the activation is a COBOL-85 element (<see cref="IsCobol85"/>),
    /// otherwise <paramref name="later"/> as the site writes it (its <c>ISO </c> designation included), a 2023 rule that
    /// <see cref="CitingInForce"/> restates at COBOL-2002 and COBOL-2014. The run-time twin of
    /// the compiler's <c>EditionInfo.CiteRule</c>: a message the run time builds (a function body's value check, the ref-mod range
    /// test) names its rule through this, so a COBOL-85 run is never sent to a 2023 clause; a rule the COMPILER supplies to the run
    /// time (a catalog row's domain rule) is chosen by <c>EditionInfo.CiteRule</c> where it is emitted. The drift test
    /// <c>RuntimeMessageEditionDriftTests</c> refuses a breach message of a 1989 function that cites a later clause directly.</summary>
    public string EditionRule(string rule1985, string later) => IsoCitations.Choose(Edition, rule1985, later);

    /// <summary>⛔ THE ONE ANSWER TO AN INTRINSIC ARGUMENT WHOSE VALUE BREAKS ITS FUNCTION'S ARGUMENT RULES: every
    /// run-time value check of every intrinsic function (a negative FACTORIAL argument, a date out of range, a zero divisor, an
    /// integer argument that is not an integer, a text the function cannot read ...) calls this, or one of its two text twins,
    /// and nothing else decides what the breach does.
    /// <list type="bullet">
    /// <item>A COBOL-85 activation (<see cref="IsCobol85"/>): the result is undefined — if the arguments "do not have
    /// values within the permissible range, then the result of such a reference is undefined" (§1989:A.2.2 p3; §1989:A.1.2.2 says
    /// the same of values that do not "comply with the specified constraints") — and the Correction Amendment's
    /// clarification "allows an implementation of amended third Standard COBOL to terminate processing" (§1993:p.B-46). The
    /// run unit is terminated with the message (<see cref="CobolImplementorFatalException"/>: it raises no exception condition,
    /// for COBOL-85 has none), so a 1985 program never runs on with a value the implementation made up.</item>
    /// <item>From COBOL-2002: EC-ARGUMENT-FUNCTION is set to exist (§2002:15.2 AR13, §2014:15.3 AR13, §2023:15.3 AR14). With
    /// checking enabled it is fatal (Table 13 — thrown as <see cref="CobolFatalException"/>, caught by the statement guard for
    /// USE F3 dispatch, else terminating the run unit per §2023:14.6.13.1.3 #7); otherwise "the implementor defines the result
    /// of the function reference" (the same rules), and this returns 0 (docs/CONFORMANCE.md DOC-A.1-90).</item>
    /// </list></summary>
    public long ArgumentError(string detail)
    {
        if (IsCobol85)
            throw new CobolImplementorFatalException(detail + "; at COBOL-85 the result of such a reference is undefined (§1989:A.2.2 p3) "
                + "and the run unit is terminated, as §1993:p.B-46 allows");
        RaiseIfEnabled(CheckedCondition.ArgumentFunction, detail);
        return 0;
    }

    /// <summary>A returned-value rule that gives no value for an argument no argument rule refuses (SIN of an infinity). §2023:15.3 AR14 sets
    /// EC-ARGUMENT-FUNCTION for "an incorrect value for that argument or for the returned value"; the earlier texts for the argument alone
    /// (<see cref="DialectBehavior.IncorrectReturnedValueIsArgumentError"/>), so there no condition exists and the function keeps what its
    /// operations give. Returns whether the reference is in error: its result is then <see cref="ArgumentError(string)"/>'s.</summary>
    internal bool ReturnedValueError(string detail)
    {
        if (!DialectBehaviors.IsActive(DialectBehavior.IncorrectReturnedValueIsArgumentError, Edition)) return false;
        ArgumentError(detail);
        return true;
    }

    /// <summary>An argument breach that has NO result to return (an ALL subscript over no occurrence, an empty argument list for a
    /// variadic function — §2023:15.3 AR14) — never completes: the condition is raised when checking is enabled
    /// (<see cref="ArgumentError(string)"/>; at COBOL-85 that already terminates), else the run unit terminates with no condition
    /// raised (<see cref="UncheckedAbort"/>), the implementor-defined outcome §2023:15.3 AR14 leaves for a function reference.
    /// Returns the stop to throw.</summary>
    public CobolImplementorFatalException ArgumentFunctionViolation(string detail)
    {
        ArgumentError(detail);
        return UncheckedAbort("EC-ARGUMENT-FUNCTION", detail);
    }

    /// <summary>The TEXT twin of <see cref="ArgumentError(string)"/>: raise EC-ARGUMENT-FUNCTION identically —
    /// same fatal path, same checking gate — and, checking off, hand back a <b>zero-length value</b> as the
    /// result of the function reference instead of the numeric zero.</summary>
    /// <remarks><para>⛔ ONE MECHANISM, ONE PLACE. The numeric half of "raise, then substitute"
    /// has always lived in exactly one place — <see cref="ArgumentError(string)"/>'s own <c>return 0</c>. The
    /// text half did not: every string-returning guard raised in one statement and wrote its own substitute in
    /// the next, and two statements that must agree eventually do not. <c>CobolIntrinsics.BooleanOfInteger</c>
    /// answered the one-position boolean <c>"0"</c> where its sibling <c>CobolIntrinsics.BaseConvert</c>
    /// answered the zero-length value, for the SAME documented determination. Raise and substitute are one
    /// expression here, so the pair cannot drift.</para>
    /// <para>⚠ THIS METHOD DOES NOT DECIDE THAT THE ANSWER IS ZERO LENGTH — the CALL SITE's citation does, and
    /// the two provenances are different obligations that must each be cited on their own:</para>
    /// <list type="bullet">
    /// <item>the STANDARD itself mandates it — §2023:15.87.4 RV1, "the returned value is of zero length"; or</item>
    /// <item>the standard hands the result to the implementor (§2023:15.3 AR14, §2023:15.4) and docs/CONFORMANCE.md
    /// writes the determination down — row <c>DOC-A.1-90</c>, whose zero-length class is every function whose
    /// returned LENGTH is itself derived from the rejected argument, and row <c>DOC-A.1-93</c>, a returned
    /// value past the documented maximum (<c>CobolIntrinsics.ReturnedValueMaximum</c>).</item>
    /// </list>
    /// <para>So a rejected text function does NOT automatically come here. Its sibling
    /// <see cref="ArgumentErrorSpaces(string, int)"/> carries row DOC-A.1-90's OTHER text class — the general
    /// alphanumeric/national "spaces" clause, for a function whose returned length is fixed by something that
    /// SURVIVES the rejection (the function itself for <c>CHAR</c> / <c>CHAR-NATIONAL</c>, the locale for the
    /// <c>LOCALE-DATE</c> / <c>LOCALE-TIME</c> family).</para></remarks>
    public string ArgumentErrorZeroLength(string detail)
    {
        ArgumentError(detail);      // the raise, the fatal path and the checking gate stay in ONE place
        return ArgumentSubstitute.ZeroLength;
    }

    /// <summary>The OTHER text twin of <see cref="ArgumentError(string)"/>: raise EC-ARGUMENT-FUNCTION
    /// identically — same fatal path, same checking gate — and, checking off, hand back
    /// <paramref name="positions"/> <b>SPACES</b>, docs/CONFORMANCE.md row <c>DOC-A.1-90</c>'s general clause
    /// for an alphanumeric or national result ("the zero value of the type the function returns").</summary>
    /// <remarks><para>⚠ THIS METHOD DOES NOT DECIDE EITHER THE CLASS OR THE LENGTH — the CALL SITE's citation
    /// does, which is why <paramref name="positions"/> has no default. Row DOC-A.1-90 settles the class by
    /// asking what determines the returned item's LENGTH:</para>
    /// <list type="bullet">
    /// <item>the REJECTED argument determines it — nothing survives, so the answer is the zero-length value and
    /// the site belongs at <see cref="ArgumentErrorZeroLength(string)"/> instead;</item>
    /// <item>the FUNCTION fixes it — <c>CHAR</c> / <c>CHAR-NATIONAL</c> return exactly one character position
    /// (§2023:15.15.4 / §2023:15.16.4), so one space;</item>
    /// <item>something else that SURVIVES the rejection fixes it — the LOCALE, for <c>LOCALE-DATE</c>,
    /// <c>LOCALE-TIME</c> and <c>LOCALE-TIME-FROM-SECONDS</c> (§2023:15.52.4 / §2023:15.53.4 / §2023:15.54.4 RV3, "the
    /// length of the returned value depends on the format indicated in the locale"). Rejecting argument-1 does
    /// not disturb the locale, so the zero-length class does not reach these and the general clause does. The
    /// locale's format is a culture pattern (DETERMINATION L10) whose rendered width varies with the VALUE as
    /// well as the format, so no single "the length the locale would have produced" exists once the value is
    /// rejected; the standard's own answer for an alphanumeric function whose length is content-derived and
    /// whose content is absent is <b>one alphanumeric space character</b> (§2023:15.30.3 RV1), and row DOC-A.1-90
    /// adopts it here.</item>
    /// </list></remarks>
    public string ArgumentErrorSpaces(string detail, int positions)
    {
        ArgumentError(detail);      // the raise, the fatal path and the checking gate stay in ONE place
        return ArgumentSubstitute.Spaces(positions);
    }

    /// <summary>The raise of <see cref="CheckedCondition.DataConversion"/> for the value an intrinsic function returns (CONVERT, §2023:15.19.4). The function is activated and its value stands, with the
    /// substitution character, so the condition is none of its own arguments': it is one of the argument the function itself is part of, or of the statement's operand.</summary>
    internal void ReturnedValueConversionError(string detail)
    {
        int depth = _checking.ArgumentDepth;
        _checking.ArgumentDepth = Math.Max(depth - 1, 0);
        RaiseIfEnabled(CheckedCondition.DataConversion, detail);
        _checking.ArgumentDepth = depth;
    }

    /// <summary>Raise EC-BOUND-REF-MOD for a reference-modification whose leftmost-position or length is out of
    /// range — a zero-length result (unless the REF-MOD-ZERO-LENGTH directive is in effect), a specified negative
    /// length (never relaxable, review C14), a leftmost &lt; 1, or a position outside the data item (ISO §2023:8.4.3.3.4
    /// item 5b/5c, spec :7085-7089; Table 13 Fatal). ⛔ THIS NEVER RETURNS. When checking is enabled the condition is
    /// raised first (<see cref="RaiseIfEnabled"/>: set, then <see cref="CobolFatalException"/> for the statement
    /// guard's USE dispatch, else the run unit's termination per §2023:14.6.13.1.3 #5/#7). When checking is OFF it throws
    /// the stop that raises NO condition (<see cref="UncheckedAbort"/>: a <see cref="CobolFatalException"/> would
    /// let an enclosing statement's guard set the status and run a USE declarative for a condition that does not exist):
    /// §2023:8.4.3.3.4 GR5c makes the range a `shall`, and the standard names
    /// no outcome for the violated `shall` with checking not enabled, so the owner's rule — lenient
    /// wherever the standard names the outcome, LOUD ABORT wherever it names none — decides, and kb/Work R60
    /// (part 2) confirmed it: the unchecked run unit terminates with a runtime error and never clamps or
    /// pads (a reference modification that addresses storage no item owns has no result to return). It is the
    /// twin of <c>CobolPtr.Deref</c>'s unconditional throw.
    /// <para>A COBOL-85 activation (<see cref="IsCobol85"/>) has no exception conditions, so none is named or raised: the 1985 rule
    /// is a "must" (§1985:IV.4.3.8.4.4 GR4: "The evaluation of length must result in a positive nonzero integer") with no outcome
    /// stated, and the run unit is terminated with the message alone (<see cref="CobolImplementorFatalException"/>, the termination
    /// <see cref="ArgumentError(string)"/> takes at 85), its rule cited through <see cref="EditionRule"/>.</para></summary>
    [System.Diagnostics.CodeAnalysis.DoesNotReturn]
    public void RefModViolation(string detail)
    {
        if (IsCobol85) throw new CobolImplementorFatalException(detail);
        throw Violation(CheckedCondition.BoundRefMod, detail);
    }

    /// <summary>⛔ THE ONE LOUD ABORT OF A CHECKING-OFF CONDITION: the stop that ends the run unit for a violation whose
    /// checking is not enabled, a <see cref="CobolImplementorFatalException"/> for the caller to throw — never <see cref="CobolFatalException"/>.
    /// §2023:14.6.13.1.1: "if checking for an exception that occurs is not enabled, no exception condition is raised", so the
    /// stop must not be selectable by an emitted statement guard (<c>catch (CobolFatalException e) when (e.EcName == …)</c>, which
    /// would set the last exception status and run a USE declarative for a condition that does not exist), and §2023:14.9.18.4
    /// GR1b raises a condition in the activating element only if checking is enabled THERE, so an enclosing or activating element
    /// that enables the name must not see this stop as that condition either. The undefined result (NOTE 3 of §2023:14.6.13.1.1)
    /// is defined here as termination. The message names the condition so the stop stays diagnosable, and says it was not raised.
    /// <para>Every checking-gated violation helper that must not return when checking is off ends here (the helper RETURNS the stop and
    /// the caller writes the <c>throw</c>, so the compiler's flow analysis sees the path end):
    /// <see cref="Violation"/>, <see cref="ArgumentFunctionViolation"/>, and the RAISE of a fatal exception-name whose checking is not enabled
    /// (<see cref="ExceptionState.RaiseNotEnabled"/>). No runtime or emitted site throws a condition-naming exception except
    /// through <see cref="RaiseIfEnabled"/> or an always-raised condition.</para></summary>
    /// <param name="ec">The exception-name.</param>
    /// <param name="detail">What was violated.</param>
    /// <param name="where">Where checking is not enabled, when that is not the element's directives alone.</param>
    internal static CobolImplementorFatalException UncheckedAbort(string ec, string detail, string where = "") =>
        new(
            $"{detail}; checking for {ec} is not enabled{where}, so no exception condition is raised and the run unit is terminated "
            + "(implementor-defined, ISO §2023:14.6.13.1.1)");

    /// <summary>The EC-SIZE conditions the executing GENERATE or TERMINATE enables, as the <see cref="SizeChecks"/> the
    /// checked kernels take. The report compose passes it to every checked operator it runs, so each
    /// raises only the conditions the PRESENTING statement enables and takes the not-enabled disposition (DOC-A.1-70) for
    /// the rest; <see cref="SizeChecks.None"/> is the selector of the compose's unchecked render.</summary>
    public SizeChecks SizeChecksEnabled =>
        (IsChecked(CheckedCondition.SizeOverflow) ? SizeChecks.Overflow : SizeChecks.None)
        | (IsChecked(CheckedCondition.SizeUnderflow) ? SizeChecks.Underflow : SizeChecks.None)
        | (IsChecked(CheckedCondition.SizeTruncation) ? SizeChecks.Truncation : SizeChecks.None);

    /// <summary>The current activation's ACTIVATING-element EC-FLOW-APPLY-COMMIT checking (Table 13: "Invocation of a
    /// runtime element with an APPLY COMMIT clause in effect by a runtime element for which commit and rollback is not
    /// permitted"): the running activation's <see cref="ActivationContext.ActivatorApplyCommit"/>, latched by the activation
    /// boundary from <see cref="CheckedCondition.FlowApplyCommit"/> before the activated element's checking scope opens and pushed with
    /// its frame, false at the main program's activation (no activating element). The clause's activation
    /// raises under it (<c>TransactionControl.Activate</c>).</summary>
    internal bool ActivatorFlowApplyCommit => _activations.Running.ActivatorApplyCommit;

    /// <summary>Raise EC-RANGE-PERFORM-VARYING when a PERFORM VARYING (or AFTER) initializes an INDEX-NAME from a
    /// data-item FROM operand whose value is NOT POSITIVE (&lt;= 0) at the time of initialization (ISO §2023:14.9.28.4 GR3,
    /// spec :29222; Table 13 Fatal). The <paramref name="value"/> is the DATA ITEM's value (GR3 tests the data item,
    /// not the post-conversion index). Same fatal throw/dispatch contract as <see cref="RefModViolation"/>.</summary>
    public void PerformVaryingIndexError(long value, string detail)
    {
        if (value <= 0) RaiseIfEnabled(CheckedCondition.RangePerformVarying, detail);
    }

    // ── §2023:14.7.6 last paragraph — the CORRESPONDING DEFERRAL ────────────────────────────────────────────────────
    // "For any statement with the CORRESPONDING phrase, if any of the implied statements would set the
    // EC-DATA-INCOMPATIBLE exception condition to exist, the EC-DATA-INCOMPATIBLE exception condition is set to
    // exist AFTER ALL OF THE IMPLIED STATEMENTS ARE COMPLETED." A fatal raise inside pair 1 would abandon pairs
    // 2..n, which is precisely what that sentence forbids — so inside the region the raise is LATCHED instead,
    // the implied statements all run (with the undefined results §2023:14.6.13.2 GR2 permits), and the emitter
    // raises once on the way out. This is the same discipline §2023:14.7.6's SIZE ERROR paragraph already gets from
    // ArithmeticEmitter's latching __sizeErr flag; one shape for both of the clause's aggregation sentences.
    // A flat flag suffices because the implied statements of a CORRESPONDING are simple MOVE/ADD/SUBTRACT — the
    // syntax admits no nested CORRESPONDING — and nothing inside the region can raise, so no declarative can run
    // re-entrantly during it.
    private CheckedCondition? _deferred;
    private string? _deferredDetail;

    /// <summary>Enter the §2023:14.7.6 CORRESPONDING deferral region: an EC-DATA-INCOMPATIBLE that an implied
    /// statement would raise is latched rather than thrown.</summary>
    public void DataIncompatibleDeferBegin()
    {
        _deferred = CheckedCondition.DataIncompatible;
        _deferredDetail = null;
    }

    /// <summary>Leave the region (always, including on an unrelated fatal), returning the latched detail — null
    /// when no implied statement would have set the condition. The caller raises it OUTSIDE its <c>finally</c>,
    /// so a different exception already in flight is never displaced by this one.</summary>
    public string? DataIncompatibleDeferEnd()
    {
        _deferred = null;
        string? pending = _deferredDetail;
        _deferredDetail = null;
        return pending;
    }

    /// <summary>⛔ THE ACTIVATING ELEMENT'S EC-EXTERNAL HALF (§2023:14.8.4.1), as <see cref="ExternalChecks"/> bits — read
    /// from the statement guard's checking flags by EVERY activation boundary (a CALL or function activation in
    /// <c>ProgramTable.CallProgram</c>, a method activation in <c>ExternalStore.DescribeAtMethodActivation</c>)
    /// BEFORE the activated element's own checking scope opens. The flags are a saved-and-restored SCOPE, so the half can never leak into a later statement — which is why this replaced the pending
    /// CALL-site mask register that every failure path had to remember to zero.</summary>
    public int ExternalActivatingMask =>
        (IsChecked(CheckedCondition.ExternalFormatConflict) ? (int)ExternalChecks.FormatConflict : 0)
        | (IsChecked(CheckedCondition.ExternalDataMismatch) ? (int)ExternalChecks.DataMismatch : 0)
        | (IsChecked(CheckedCondition.ExternalFileMismatch) ? (int)ExternalChecks.FileMismatch : 0);

    // ── Format-3 (exception-checking) PERFORM frame stack (§2023:14.9.28.4 GR17–GR22) ──────────────────────────────

    /// <summary>The active Format-3 PERFORM interceptor frames (innermost on top). A List, not a
    /// <c>Stack&lt;T&gt;</c>, so <see cref="RunTopFrame"/> can walk it top-down by index (§2023:14.9.28.4 GR17 — the
    /// innermost PERFORM whose imperative-statement-1 is executing). Run-unit-scoped for free (this engine is per
    /// run unit); nesting is the stack; each frame carries the activation that pushed it.</summary>
    private readonly List<PerformFrame> _perform = new();

    // ── ⛔ A WHEN PHRASE SEES THE CONDITIONS OF ITS OWN ACTIVATION, AND ONLY THOSE ─────────────────
    // §2023:14.9.28.4 GR17's scope word is "during the execution of imperative-statement-1": DYNAMIC within the
    // activation, so a raise in a paragraph PERFORMed from imp-1 is selected exactly like one written in it (GR1's
    // range; §2023:9.1.12 GR1 "an ACTIVE PERFORM statement"; §2023:14.6.13.1.4 GR2 "the EXECUTED statement"). It stops at the
    // activation boundary, because the condition does: an exception status indicator "exists for each function,
    // method, or program" (§2023:14.6.13.1.1), and a condition reaches the activator only by propagation (GOBACK / EXIT
    // … RAISING, §2023:14.9.18.4 GR1b; PROPAGATE ON, §2023:14.6.13.1.3 GR6), raised again "in the activating runtime
    // element" with the CALL or INVOKE as its statement (§2023:14.9.33.4 GR2a.2) — where this walk, now in the
    // activator, finds the WHEN. The boundary is the run unit's ONE activation record (ModuleStack), which every
    // activation mechanism pushes (CALL, function activation, nested CALL, every method), so no mechanism can
    // forget it. It replaced a frame-depth floor raised only by a method that itself held an exception-checking
    // PERFORM: a CALLed program or an ordinary method whose raise sites consulted the frame stack (any unit holding
    // one such PERFORM emits them) ran the ACTIVATOR's WHEN inside the callee. Enablement stays lexical and is a
    // separate question: GR14's implicit TURN is a directive written before imp-1's first statement (§2023:7.3.25.4 GR6).

    /// <summary>Push the interceptor frame the emitted Format-3 PERFORM installs around imperative-statement-1
    /// (paired with <see cref="PopPerformFrame"/> in a generated <c>finally</c>, so any unwind still balances),
    /// stamping it with the running activation (<see cref="PerformFrame.Activation"/>).</summary>
    public void PushPerformFrame(PerformFrame f)
    {
        f.Activation = _activations.CurrentActivation;
        _perform.Add(f);
    }

    /// <summary>Pop the top interceptor frame at the end of a Format-3 PERFORM (before its FINALLY runs, so imp-5
    /// behaves as if in a Format-2 PERFORM — GR21).</summary>
    public void PopPerformFrame() => _perform.RemoveAt(_perform.Count - 1);

    /// <summary>Select and run the innermost matching WHEN handler of an active exception-checking PERFORM
    /// (ISO §2023:14.9.28.4 GR17 — the closest PERFORM whose imperative-statement-1 is executing; GR18 WHEN OTHER;
    /// GR21 — a frame is transparent to exception conditions raised while it is handling). Walks the stack
    /// innermost→outermost and STOPS at the first frame another activation pushed (the rule above: an activation's
    /// frames are always the top of the stack, since a deeper activation's frames are popped before it returns),
    /// skipping frames already <see cref="PerformFrame.Handling"/>; the first frame whose
    /// matcher does not return <see cref="DispatchResult.NoHandler"/> handled it, and its returned dispatch action (a
    /// <see cref="DispatchResult"/> or a pc) is passed back to the raise site. Every frame
    /// visited in THIS resolution stays marked <c>Handling</c> until it completes (deferred clear), so an
    /// exception raised inside a selected (outer) handler is not re-caught by a skipped inner frame whose imp-1 is
    /// suspended. When no frame matches, returns <see cref="DispatchResult.NoHandler"/> — the protocol's one "nothing
    /// selected" value — and the caller falls to the USE dispatch (<c>__EcDispatch</c>), GR17's
    /// "otherwise" tail.</summary>
    public int RunTopFrame(string ec, string? file)
    {
        var marked = new List<PerformFrame>(4);   // per-raise (the EC path is rare); re-entrancy-safe
        long running = _activations.CurrentActivation;
        try
        {
            for (int i = _perform.Count - 1; i >= 0; i--)   // innermost → the running activation's outermost frame
            {
                var f = _perform[i];
                if (f.Activation != running) break;         // the activator's frames: reached only by propagation
                if (f.Handling) continue;                   // GR21 — its own imp-1/handler is transparent
                f.Handling = true;
                marked.Add(f);                              // deferred clear ⇒ stays Handling for the whole walk
                int a = f.Matcher(ec, file);                // runs imp-2 (+COMMON) synchronously iff it matches
                if (DispatchResult.RanAHandler(a)) return a;
            }
            return DispatchResult.NoHandler;                // → caller falls to __EcDispatch (USE)
        }
        finally { foreach (var f in marked) f.Handling = false; }
    }
}

/// <summary>
/// ⛔ THE TWO SUBSTITUTED TEXT RESULTS OF A REJECTED FUNCTION REFERENCE, EACH WRITTEN DOWN EXACTLY ONCE.
/// §2023:15.3 AR14 hands the result of a function reference whose argument rules were
/// violated to the implementor when EC-ARGUMENT-FUNCTION checking is off, and docs/CONFORMANCE.md row
/// <c>DOC-A.1-90</c> states the determination. Its NUMERIC half is
/// <see cref="ExceptionEngine.ArgumentError(string)"/>'s own <c>return 0</c>; its TEXT half is these two class
/// values, and <see cref="ExceptionEngine.ArgumentErrorZeroLength(string)"/> /
/// <see cref="ExceptionEngine.ArgumentErrorSpaces(string, int)"/> are the raise-and-substitute expressions
/// built over them.
/// <para>⚠ A GUARD NEVER SPELLS ITS OWN SUBSTITUTE. That is not style: while raise and substitute were two
/// statements, <c>BooleanOfInteger</c> answered <c>"0"</c> where <c>BaseConvert</c> answered the zero-length
/// value for the SAME determination, and the three LOCALE functions answered a zero-length value where
/// row DOC-A.1-90's own words give spaces — both silent, both in a user's program. The two members
/// below exist so a site that has ALREADY raised (a <c>bool</c> screening predicate whose callers substitute
/// differently by return type — <c>CobolDate.SecondsOutOfStandardForm</c>, <c>CobolDate.OffsetOutOfRange</c>)
/// still reads the class rather than writing a literal.</para>
/// </summary>
public static class ArgumentSubstitute
{
    /// <summary>Row DOC-A.1-90's zero-length class: the returned LENGTH is itself derived from the rejected
    /// argument, so nothing survives the rejection to size a result. Also the value §2023:15.87.4 RV1 states
    /// outright for SUBSTITUTE — that site shares the mechanism, not the determination.</summary>
    public static string ZeroLength => string.Empty;

    /// <summary>Row DOC-A.1-90's general alphanumeric/national clause — "the zero value of the type the
    /// function returns" — at the <paramref name="positions"/> the CALL SITE derives (see
    /// <see cref="ExceptionEngine.ArgumentErrorSpaces(string, int)"/>; one position for every site today).</summary>
    public static string Spaces(int positions) => positions == 1 ? " " : new string(' ', positions);
}

/// <summary>
/// The static facade over the run unit's <see cref="ExceptionEngine"/> (the emitted surface — generated raise
/// sites and the EXCEPTION-* function plumbing call these; kept name-stable pre-G8, DESIGN-runtime-library §2.1).
/// Every member forwards to <c>RunUnit.Current.Exceptions</c>.
/// </summary>
[GeneratedCodeCallable]
public static class ExceptionState
{
    /// <summary>§2023:15.33.3 RV1's literal EXCEPTION-STATUS value when the last exception is an exception
    /// OBJECT — the LastName sentinel (NOT a catalog exception-name; ExceptionCatalog.TryGet fails on it
    /// by design, and the EXCEPTION-* functions degrade correctly: not an IO name → "00", no location →
    /// spaces).</summary>
    public const string ObjectSentinel = "EXCEPTION-OBJECT";

    private static ExceptionEngine E => RunUnit.Current.Exceptions;

    /// <inheritdoc cref="ExceptionEngine.LastName"/>
    public static string? LastName => E.LastName;

    /// <inheritdoc cref="ExceptionEngine.LastFatal"/>
    public static bool LastFatal => E.LastFatal;

    /// <inheritdoc cref="ExceptionEngine.LastFile"/>
    public static string? LastFile => E.LastFile;

    /// <summary>The file connector key the last exception condition is associated with, or the empty string when it is associated with
    /// none: the selectors' file operand (§2023:14.9.49.4 GR3c and d, "the exception condition is associated with file-name-2").</summary>
    [GeneratedCodeCallable]
    public static string AssociatedFile() => E.LastFile ?? "";

    /// <inheritdoc cref="ExceptionEngine.LastIoStatus"/>
    public static string? LastIoStatus => E.LastIoStatus;

    /// <inheritdoc cref="ExceptionEngine.LastLocation"/>
    public static string? LastLocation => E.LastLocation;

    /// <inheritdoc cref="ExceptionEngine.LastStatement"/>
    [GeneratedCodeCallable]
    public static string? LastStatement => E.LastStatement;

    /// <inheritdoc cref="ExceptionEngine.ExceptionObject"/>
    [GeneratedCodeCallable]
    public static CobolObject? ExceptionObject => E.ExceptionObject;

    /// <inheritdoc cref="ExceptionEngine.SetObject"/>
    [GeneratedCodeCallable]
    public static void SetObject(CobolObject? obj) => E.SetObject(obj);

    /// <inheritdoc cref="ExceptionEngine.Set"/>
    [GeneratedCodeCallable]
    public static void Set(string name, bool fatal, string? statement = null, string? location = null)
        => E.Set(name, fatal, statement, location);

    /// <inheritdoc cref="ExceptionEngine.EnterStatement"/>
    [GeneratedCodeCallable]
    public static (string? Stmt, string? Loc, string[]? Names) EnterStatement(string stmt, string loc, string[] locNames)
        => E.EnterStatement(stmt, loc, locNames);

    /// <inheritdoc cref="ExceptionEngine.ExitStatement"/>
    [GeneratedCodeCallable]
    public static void ExitStatement((string? Stmt, string? Loc, string[]? Names) prior) => E.ExitStatement(prior);

    /// <inheritdoc cref="ExceptionEngine.SetIo"/>
    [GeneratedCodeCallable]
    public static void SetIo(string name, bool fatal, string file, string ioStatus, string? statement = null,
        string? location = null)
        => E.SetIo(name, fatal, file, ioStatus, statement, location);

    /// <inheritdoc cref="ExceptionEngine.Clear"/>
    [GeneratedCodeCallable]
    public static void Clear() => E.Clear();

    /// <inheritdoc cref="ExceptionEngine.SetPropagating"/>
    [GeneratedCodeCallable]
    public static void SetPropagating(string name, bool fatal, string? statement = null, string? location = null)
        => E.SetPropagating(name, fatal, statement, location);

    /// <inheritdoc cref="ExceptionEngine.SetPropagatingObject"/>
    [GeneratedCodeCallable]
    public static void SetPropagatingObject(CobolObject? obj) => E.SetPropagatingObject(obj);

    /// <inheritdoc cref="ExceptionEngine.TakePropagatedObject"/>
    [GeneratedCodeCallable]
    public static bool TakePropagatedObject(out CobolObject? obj) => E.TakePropagatedObject(out obj);

    /// <inheritdoc cref="ExceptionEngine.SetPropagatingLast"/>
    [GeneratedCodeCallable]
    public static void SetPropagatingLast(bool objectApplicable, string[]? pdRaising = null, string? statement = null, string? location = null)
        => E.SetPropagatingLast(objectApplicable, pdRaising, statement, location);

    /// <inheritdoc cref="ExceptionEngine.StageAutomaticPropagation"/>
    [GeneratedCodeCallable]
    public static bool StageAutomaticPropagation(string name) => E.StageAutomaticPropagation(name);

    /// <inheritdoc cref="ExceptionEngine.ConvertObjectPropagationToNamed"/>
    [GeneratedCodeCallable]
    public static void ConvertObjectPropagationToNamed() => E.ConvertObjectPropagationToNamed();

    /// <inheritdoc cref="ExceptionEngine.TakeRaisedPropagation"/>
    [GeneratedCodeCallable]
    public static bool TakeRaisedPropagation(string activatorChecking, out string name, out bool fatal)
        => E.TakeRaisedPropagation(activatorChecking, out name, out fatal);

    /// <inheritdoc cref="ExceptionEngine.EnterDeclarative"/>
    [GeneratedCodeCallable]
    public static int EnterDeclarative(object owner) => E.EnterDeclarative(owner);

    /// <inheritdoc cref="ExceptionEngine.LeaveDeclarative"/>
    [GeneratedCodeCallable]
    public static void LeaveDeclarative(int token) => E.LeaveDeclarative(token);

    /// <inheritdoc cref="ExceptionEngine.DeclarativeNotNormal"/>
    [GeneratedCodeCallable]
    public static bool DeclarativeNotNormal(int token) => E.DeclarativeNotNormal(token);

    /// <inheritdoc cref="ExceptionEngine.MarkDeclarativesNotNormal"/>
    [GeneratedCodeCallable]
    public static void MarkDeclarativesNotNormal(object owner) => E.MarkDeclarativesNotNormal(owner);

    /// <summary>The stop a RAISE of a FATAL exception-name ends with when checking for that name is not enabled at the RAISE:
    /// §2023:14.6.13.1.1, "if checking for an exception that occurs is not enabled, no exception
    /// condition is raised", so the stop names no condition an enclosing or activating statement guard could select; whether
    /// execution continues is the implementor's (§2023:14.6.13.1.3 GR8), and this implementation terminates, through the one
    /// unchecked abort (<see cref="ExceptionEngine.UncheckedAbort"/>). The emitter writes <c>throw ExceptionState.RaiseNotEnabled(…)</c>.</summary>
    [GeneratedCodeCallable]
    public static CobolImplementorFatalException RaiseNotEnabled(string ec) => ExceptionEngine.UncheckedAbort(ec, "RAISE " + ec);

    /// <inheritdoc cref="ExceptionEngine.SizeChecksEnabled"/>
    [GeneratedCodeCallable]
    public static SizeChecks SizeChecksEnabled => E.SizeChecksEnabled;

    /// <inheritdoc cref="ExceptionEngine.IsChecked"/>
    [GeneratedCodeCallable]
    public static bool IsChecked(CheckedCondition condition) => E.IsChecked(condition);

    /// <inheritdoc cref="ExceptionEngine.SetChecking"/>
    [GeneratedCodeCallable]
    public static void SetChecking(CheckedCondition condition, bool enabled) => E.SetChecking(condition, enabled);

    /// <inheritdoc cref="ExceptionEngine.RaiseIfEnabled"/>
    [GeneratedCodeCallable]
    public static bool RaiseIfEnabled(CheckedCondition condition, string detail) => E.RaiseIfEnabled(condition, detail);

    /// <inheritdoc cref="ExceptionEngine.Violation"/>
    public static CobolImplementorFatalException Violation(CheckedCondition condition, string detail) => E.Violation(condition, detail);

    /// <inheritdoc cref="ExceptionEngine.SaveChecking"/>
    [GeneratedCodeCallable]
    public static CheckingFlags SaveChecking() => E.SaveChecking();

    /// <inheritdoc cref="ExceptionEngine.PushAllCheckingOff"/>
    [GeneratedCodeCallable]
    public static CheckingFlags PushAllCheckingOff() => E.PushAllCheckingOff();

    /// <inheritdoc cref="ExceptionEngine.RestoreChecking"/>
    [GeneratedCodeCallable]
    public static void RestoreChecking(CheckingFlags saved) => E.RestoreChecking(saved);

    /// <inheritdoc cref="ExceptionEngine.IsCobol85"/>
    [EditionDerived]
    public static bool IsCobol85 => E.IsCobol85;

    /// <inheritdoc cref="ExceptionEngine.Edition"/>
    internal static int Edition => E.Edition;

    /// <inheritdoc cref="ExceptionEngine.EditionRule"/>
    public static string EditionRule(string rule1985, string later) => E.EditionRule(rule1985, later);

    /// <summary><see cref="ExceptionEngine.CitingInForce"/> of the run unit in progress; the message itself where there is none (a
    /// host's own use of a runtime type), which this does not establish.</summary>
    internal static string CitingInForce(string message) => RunUnit.TryCurrent?.Exceptions.CitingInForce(message) ?? message;

    /// <inheritdoc cref="ExceptionEngine.ReturnedValueError"/>
    internal static bool ReturnedValueError(string detail) => E.ReturnedValueError(detail);

    /// <inheritdoc cref="ExceptionEngine.ArgumentError"/>
    public static long ArgumentError(string detail) => E.ArgumentError(detail);

    /// <inheritdoc cref="ExceptionEngine.ArgumentFunctionViolation"/>
    public static CobolImplementorFatalException ArgumentFunctionViolation(string detail) => E.ArgumentFunctionViolation(detail);

    /// <inheritdoc cref="ExceptionEngine.ArgumentErrorZeroLength"/>
    public static string ArgumentErrorZeroLength(string detail) => E.ArgumentErrorZeroLength(detail);

    /// <inheritdoc cref="ExceptionEngine.ArgumentErrorSpaces"/>
    public static string ArgumentErrorSpaces(string detail, int positions) => E.ArgumentErrorSpaces(detail, positions);

    /// <inheritdoc cref="ExceptionEngine.ReturnedValueConversionError"/>
    internal static void ReturnedValueConversionError(string detail) => E.ReturnedValueConversionError(detail);

    /// <inheritdoc cref="ExceptionEngine.NonfatalOutcomeOf"/>
    [GeneratedCodeCallable]
    public static int NonfatalOutcomeOf(int selected, bool fatal) => E.NonfatalOutcomeOf(selected, fatal);

    /// <inheritdoc cref="ExceptionEngine.HandledWarning"/>
    [GeneratedCodeCallable]
    public static int HandledWarning(int selected) => E.HandledWarning(selected);

    /// <inheritdoc cref="ExceptionEngine.HandledNonfatals"/>
    [GeneratedCodeCallable]
    public static int HandledNonfatals => E.HandledNonfatals;

    /// <inheritdoc cref="ExceptionEngine.NonfatalGoesOnChecking"/>
    [GeneratedCodeCallable]
    public static bool NonfatalGoesOnChecking
    {
        get => E.NonfatalGoesOnChecking;
        set => E.NonfatalGoesOnChecking = value;
    }

    /// <inheritdoc cref="ExceptionEngine.IdentificationEndsStatement"/>
    [GeneratedCodeCallable]
    public static bool IdentificationEndsStatement
    {
        get => E.IdentificationEndsStatement;
        set => E.IdentificationEndsStatement = value;
    }

    /// <inheritdoc cref="ExceptionEngine.ClauseChecking"/>
    [GeneratedCodeCallable]
    public static string ClauseChecking
    {
        get => E.ClauseChecking;
        set => E.ClauseChecking = value;
    }

    /// <inheritdoc cref="ExceptionEngine.ObjectOutcomeOf"/>
    [GeneratedCodeCallable]
    public static int ObjectOutcomeOf(int selected) => E.ObjectOutcomeOf(selected);

    /// <inheritdoc cref="ExceptionEngine.ArgumentOutcomeOf"/>
    [GeneratedCodeCallable]
    public static int ArgumentOutcomeOf(int selected, bool fatal) => E.ArgumentOutcomeOf(selected, fatal);

    /// <inheritdoc cref="ExceptionEngine.ArgumentObjectOutcomeOf"/>
    [GeneratedCodeCallable]
    public static int ArgumentObjectOutcomeOf(int selected) => E.ArgumentObjectOutcomeOf(selected);

    /// <inheritdoc cref="ExceptionEngine.BeginArguments"/>
    [GeneratedCodeCallable]
    public static int BeginArguments() => E.BeginArguments();

    /// <inheritdoc cref="ExceptionEngine.EndArguments"/>
    [GeneratedCodeCallable]
    public static void EndArguments(int outer) => E.EndArguments(outer);

    /// <summary>The value of an intrinsic function whose evaluation began at <see cref="BeginArguments"/>, which answered <paramref name="outer"/>. The call reads its arguments
    /// inside one expression, so the two calls stand in that expression round it.</summary>
    [GeneratedCodeCallable]
    public static T ArgumentsEvaluated<T>(int outer, T value)
    {
        E.EndArguments(outer);
        return value;
    }

    /// <inheritdoc cref="ExceptionEngine.RefModViolation"/>
    [System.Diagnostics.CodeAnalysis.DoesNotReturn]
    public static void RefModViolation(string detail) => E.RefModViolation(detail);

    /// <inheritdoc cref="ExceptionEngine.PerformVaryingIndexError"/>
    [GeneratedCodeCallable]
    public static void PerformVaryingIndexError(long value, string detail) => E.PerformVaryingIndexError(value, detail);

    /// <inheritdoc cref="ExceptionEngine.DataIncompatibleDeferBegin"/>
    [GeneratedCodeCallable]
    public static void DataIncompatibleDeferBegin() => E.DataIncompatibleDeferBegin();

    /// <inheritdoc cref="ExceptionEngine.DataIncompatibleDeferEnd"/>
    [GeneratedCodeCallable]
    public static string? DataIncompatibleDeferEnd() => E.DataIncompatibleDeferEnd();

    /// <inheritdoc cref="ExceptionEngine.PushPerformFrame"/>
    [GeneratedCodeCallable]
    public static void PushPerformFrame(PerformFrame f) => E.PushPerformFrame(f);

    /// <inheritdoc cref="ExceptionEngine.PopPerformFrame"/>
    [GeneratedCodeCallable]
    public static void PopPerformFrame() => E.PopPerformFrame();

    /// <inheritdoc cref="ExceptionEngine.RunTopFrame"/>
    [GeneratedCodeCallable]
    public static int RunTopFrame(string ec, string? file) => E.RunTopFrame(ec, file);
}
