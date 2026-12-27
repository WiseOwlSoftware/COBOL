// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Control.Signals;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The run unit's exception conditions: the checking state of the executing statement, the raise of a condition and where control goes after it
/// (§2023:14.6.13.1). One instance per run unit, owned by <see cref="RunUnit"/>. What else the conditions of a run unit need is held by its parts: the last
/// exception status (<see cref="Last"/>), what crosses to an activator (<see cref="Propagation"/>), the declaratives now executing
/// (<see cref="Declaratives"/>), the active exception-checking PERFORM statements (<see cref="PerformFrames"/>) and the breach of a function's
/// argument rules (<see cref="Arguments"/>). Every caller, generated code included, reaches it as <c>RunUnit.Current.Exceptions</c>.
/// A condition is recorded only when checking for it is enabled (§2023:14.6.13.1.1): the generated raise sites are themselves gated by the
/// compile-time TurnState.
/// </summary>
[GeneratedCodeCallable]
public sealed class ExceptionEngine
{
    /// <summary>The run unit's engine, linked to the run unit's one activation record (<see cref="ModuleStack"/>)
    /// so a staged <c>GOBACK / EXIT … RAISING</c> condition can name the activation it was staged for
    /// (§2023:14.9.18.4 GR1b).</summary>
    /// <param name="activations">The run unit's activation record.</param>
    public ExceptionEngine(IActivationIdentity activations)
    {
        _activations = activations;
        Propagation = new(activations, this);
        Declaratives = new(activations);
        PerformFrames = new(activations);
        Arguments = new(this);
    }

    private readonly IActivationIdentity _activations;

    /// <summary>The run unit's last exception status (§2023:14.6.13.1.1).</summary>
    [GeneratedCodeCallable]
    public LastExceptionStatus Last { get; } = new();

    /// <summary>The conditions and objects staged for an activator (<c>GOBACK / EXIT … RAISING</c>).</summary>
    [GeneratedCodeCallable]
    public ExceptionPropagation Propagation { get; }

    /// <summary>The declarative procedures now executing.</summary>
    [GeneratedCodeCallable]
    public DeclarativeActivations Declaratives { get; }

    /// <summary>The active exception-checking PERFORM statements.</summary>
    [GeneratedCodeCallable]
    public PerformFrameStack PerformFrames { get; }

    /// <summary>The breach of an intrinsic function's argument rules.</summary>
    public ArgumentExceptions Arguments { get; }

    /// <summary>Record a raised exception OBJECT (§2023:14.6.13.1.5 (1)/(2): EXCEPTION-OBJECT references the
    /// object; the last exception status indicates an exception object, realized as the
    /// <see cref="LastExceptionStatus.ObjectSentinel"/> name). Exception objects are NOT TURN-gated (§2023:7.3.25
    /// takes exception-NAMES only) and a RAISE of an object is never fatal by itself (§2023:14.9.29.4 GR2).</summary>
    /// <param name="obj">The object the RAISE statement names.</param>
    [GeneratedCodeCallable]
    public void SetObject(CobolObject? obj) => Last.Record(obj);

    // ── The ambient statement context (§2023:15.32.3 RV2 / §2023:15.30.3 RV2). The (Table-12 statement
    // name, location) pair is a property of the RAISING STATEMENT, so it travels ambiently: the emitted
    // checked-statement wrapper enters it (with the set of names whose enabling TURN carried WITH LOCATION,
    // the pair is per-condition, §2023:15.32.3 RV1) and restores the prior context on exit, and
    // every raise site that calls the 2-argument Set, SEARCH's range conditions, CONTINUE AFTER, the
    // nonfatal ambient gates, the runtime string/storage sites, picks the pair up without threading it.
    // ──────────────────────────────────────────────────────────────────────────────────────────────

    // The context lives in the checking state (CheckingFlags.Statement), so it has the flags' scope: a checking
    // baseline (PushAllCheckingOff, an activation, a USE procedure, a PERFORMed range) starts other source text with
    // no context, and its restore brings the activating statement's back.

    /// <summary>Enter a checked statement's ambient context; returns the prior context for the emitted
    /// finally's <see cref="ExitStatement"/> (save/restore, so a nested activation, a CALL inside the
    /// statement, restores the caller's context on return).</summary>
    /// <param name="stmt">The name of the statement, for EXCEPTION-STATEMENT.</param>
    /// <param name="loc">Its place in the source, for EXCEPTION-LOCATION.</param>
    /// <param name="locNames">The exception-names a TURN directive covers WITH LOCATION at the statement.</param>
    [GeneratedCodeCallable]
    public (string? Stmt, string? Loc, string[]? Names) EnterStatement(string stmt, string loc, string[] locNames)
    {
        var prior = _checking.Statement;
        _checking.Statement = (stmt, loc, locNames);
        return prior;
    }

    /// <summary>Restore the prior ambient statement context (the emitted finally).</summary>
    /// <param name="prior">The answer of <see cref="EnterStatement"/>.</param>
    [GeneratedCodeCallable]
    public void ExitStatement((string? Stmt, string? Loc, string[]? Names) prior) => _checking.Statement = prior;

    /// <summary>Record a raised non-I-O exception condition (§2023:14.6.13.1.1: sets the last exception status;
    /// EXCEPTION-OBJECT is set to null, §2023:14.9.29.4 GR1). With no explicit pair, the §2023:15.32.3 RV2 / §2023:15.30.3 RV2
    /// operands come from the ambient statement context, and only when the raised name is one the enabling
    /// TURN covered WITH LOCATION at this statement (r1 answers spaces for the rest).</summary>
    /// <param name="name">The exception-name, in any case.</param>
    /// <param name="fatal">Whether the condition is fatal.</param>
    /// <param name="statement">The name of the statement; null takes the executing statement's.</param>
    /// <param name="location">Its place in the source; read only when <paramref name="statement"/> is given.</param>
    [GeneratedCodeCallable]
    public void Set(string name, bool fatal, string? statement = null, string? location = null)
    {
        name = name.ToUpperInvariant();
        if (statement is null && _checking.Statement is { LocationNames: { } names } ambient
            && System.Array.IndexOf(names, name) >= 0)
        {
            statement = ambient.Name;
            location = ambient.Location;
        }
        Last.Record(name, fatal, statement, location);
        Propagation.DropObject();
        if (fatal) Declaratives.MarkFatalInDeclaratives();
    }

    /// <summary>Record a raised EC-I-O exception condition with its file connector and I-O status
    /// (the §2023:15.28 EXCEPTION-FILE information).</summary>
    /// <param name="name">The EC-I-O exception-name.</param>
    /// <param name="fatal">Whether the condition is fatal.</param>
    /// <param name="file">The file-name as the SELECT clause spells it.</param>
    /// <param name="ioStatus">The two characters of the file's I-O status.</param>
    /// <param name="statement">As for <see cref="Set"/>.</param>
    /// <param name="location">As for <see cref="Set"/>.</param>
    [GeneratedCodeCallable]
    public void SetIo(string name, bool fatal, string file, string ioStatus, string? statement = null, string? location = null)
    {
        Set(name, fatal, statement, location);
        Last.Associate(file, ioStatus);
    }

    /// <summary>The termination of a statement with no SIZE ERROR phrase whose size error <paramref name="ecName"/>, already recorded (<see cref="Set"/>), no procedure resumed: "size error"
    /// with the statement the status names, marked processed (<see cref="CobolFatalException.Dispatched"/>), so the guards around it let it pass to the run-unit boundary (§2023:14.6.12).</summary>
    /// <param name="ecName">The exception-name.</param>
    [GeneratedCodeCallable]
    public CobolFatalException SizeErrorNotResumed(string ecName) =>
        new(ecName, "size error and not resumed (ISO §2023:14.7.5; §2023:14.6.13.1.3 GR5/GR7)" + (Last.Statement is { } statement ? " in " + statement.TrimEnd() : "")) { Dispatched = true };

    /// <summary><c>SET LAST EXCEPTION TO OFF</c> (ISO §2023:14.9.39 Format 13): the last exception status indicates
    /// that no exception condition exists.</summary>
    [GeneratedCodeCallable]
    public void Clear()
    {
        Last.Clear();
        Propagation.Clear();
    }

    // ── The ambient checking flags: one save/restore discipline ──────────────────────

    /// <summary>The executing statement's checking state as one value: see <see cref="CheckingFlags"/>.</summary>
    private CheckingFlags _checking;

    /// <summary>Is checking for <paramref name="condition"/> enabled at the executing statement?</summary>
    /// <param name="condition">The condition.</param>
    [GeneratedCodeCallable]
    public bool IsChecked(CheckedCondition condition) => _checking[condition];

    /// <summary>Enable or disable checking for <paramref name="condition"/>, inside a scope that <see cref="BeginChecking"/> opened.</summary>
    /// <param name="condition">The condition.</param>
    /// <param name="enabled">Whether checking is on.</param>
    public void SetChecking(CheckedCondition condition, bool enabled) => _checking.Set(condition, enabled);

    /// <summary>Open a statement's checking scope: enable the conditions its own source line enables, in addition to those in force, and return the state before, which the scope's
    /// <c>finally</c> hands back to <see cref="RestoreChecking"/>. Leaving the statement restores what was in force: it never assumes "off" (clearing a flag would clear an
    /// enclosing statement's enable, and the raise site it guarded later in the same statement would read "not enabled").</summary>
    /// <param name="low">The conditions of values 0 to 63, bit i for the <see cref="CheckedCondition"/> of value i (<see cref="CheckingFlags.Encode"/>).</param>
    /// <param name="high">The conditions of values 64 to 127, bit i for the condition of value 64 + i.</param>
    [GeneratedCodeCallable]
    public CheckingFlags BeginChecking(ulong low, ulong high)
    {
        var saved = _checking;
        _checking.Enable(new UInt128(high, low));
        return saved;
    }

    /// <summary>Open a checking scope at the <b>baseline</b>, return the current state and disable all of it: every
    /// flag, and the ambient statement context the same value carries (<see cref="CheckingFlags.Statement"/>). Pair with <see cref="RestoreChecking"/> in a <c>finally</c>.
    ///
    /// <para>Enablement is a property of the SOURCE TEXT at the executing statement (§2023:7.3.25.4 GR6: checking "is
    /// enabled for the procedure division statements and procedure division headers that follow in the
    /// compilation group"; GR5: a TURN inside a statement "applies to any succeeding statement … whether or not
    /// that succeeding statement is within the scope of the statement in which the TURN directive is
    /// specified"). So wherever control reaches OTHER source statements while a statement guard's flags are
    /// standing, those statements start from all-off and set only what their own lines enable: a nested
    /// statement list inside a guarded statement, a procedure range run by a guarded PERFORM / SORT / MERGE, a
    /// USE procedure or exception-checking PERFORM handler (<c>__RunUse</c>), and an activation, a CALL or
    /// function activation (<c>ProgramTable.CallProgram</c>) or a method body. §2023:14.9.28.4 GR14's "implicit PUSH
    /// ALL followed by TURN OFF ALL" for imp-2..imp-5 is one instance of this, not a separate mechanism.</para></summary>
    [GeneratedCodeCallable]
    public CheckingFlags PushAllCheckingOff()
    {
        var saved = _checking;
        _checking = default;   // TURN OFF ALL: every flag the value holds
        return saved;
    }

    /// <summary>Close a checking scope opened by <see cref="BeginChecking"/> or <see cref="PushAllCheckingOff"/>:
    /// restore the ambient state it returned (GR14's <b>implicit POP ALL</b> is this).</summary>
    /// <param name="saved">The state the scope began with.</param>
    [GeneratedCodeCallable]
    public void RestoreChecking(CheckingFlags saved) => _checking = saved;

    // ── §2023:14.6.13.1.1's RAISE rule, written once ───────────────────────────────────────────────────────────────
    //
    // "If checking for an exception condition is enabled and an exception status indicator is set as a result of an
    // exception detected during the execution of a statement, the associated exception condition is raised, the
    // last exception status is updated …" (§2023:14.6.13.1.1): and, the same clause's contrapositive, "if checking for
    // an exception that occurs is not enabled, no exception condition is raised". A raise site names the condition and
    // nothing else: the bit it is checked by, the name it records, Table 13's fatality and what its own rule says of the interrupted
    // operation are all the condition's one row of ExceptionCatalog, so no site can read a neighbour's bit or state a fatality.

    /// <summary>Raise <paramref name="condition"/> when checking for it is enabled at the executing statement; otherwise nothing is
    /// recorded and the raise site's documented outcome stands (<see cref="CheckedCondition"/>).
    /// <para><b>A fatal condition</b> records the last exception status and throws <see cref="CobolFatalException"/>, which the emitted
    /// statement guard catches for the §2023:14.6.13.1.3 #4/#5 dispatch (a USE declarative, an exception-checking PERFORM's WHEN) and
    /// otherwise carries to the run-unit boundary for #7's abnormal termination.</para>
    /// <para><b>A nonfatal condition</b> records the last exception status and runs the §2023:14.6.13.1.4 #3 selection, the half a runtime
    /// raise site must not skip: "If checking for that exception condition is enabled, processing of the statement is
    /// interrupted and one of the following occurs in the order specified … 3) If there is an applicable USE
    /// statement in the source unit that specifies the exception-name associated with the exception condition …
    /// the associated declarative is executed … 4) Execution of the statement continues as specified in the
    /// rules for that statement." #3 and #4 are alternatives, so the outcome is decided by whether a declarative
    /// qualified:</para>
    /// <list type="bullet">
    /// <item><see cref="DispatchResult.NoHandler"/>, no qualifying declarative (or this element has no F3 machinery at all): #4, the raise
    /// site returns and its documented outcome stands (the substitution character is stored, the table
    /// grows, the range is empty).</item>
    /// <item><see cref="DispatchResult.Normal"/>, a USE procedure or a WHEN phrase ran and completed. Where execution goes on is
    /// <see cref="NonfatalOutcome(int, AfterProcedure)"/>'s one rule: at COBOL-2023 after the interrupted statement, unless the condition's own
    /// rule goes on inside it (<see cref="EcInfo.After"/>); at COBOL-2002 and COBOL-2014 inside it, so the raise site returns and the
    /// statement finishes.</item>
    /// <item><see cref="DispatchResult.ResumeNext"/> / <c>≥ 0</c>, RESUME AT NEXT STATEMENT (§2023:14.9.33.4 GR2) / RESUME AT procedure-name
    /// (GR3, ≡ GO TO): an explicit transfer of control out of the interrupted statement, which unwinds the rest
    /// of it through <see cref="RaiseResumeSignal"/>, the raise site's own leg of the unwind, landing at the
    /// emitted nonfatal-gate wrapper (the declarative's own <see cref="ResumeSignal"/> leg ended at
    /// <c>__RunUse</c>, which is where this result came from).</item>
    /// </list>
    /// <para>The dispatcher is the activation's, never a captured one: <see cref="ActivationContext.Selector"/> is the
    /// running activation's, pushed with its frame by the activation boundary (<c>ProgramTable</c>) and installed by a
    /// method's prologue, so a condition raised inside a CALLed program selects that program's declaratives
    /// (§2023:14.9.49.4 GR4a) and never the activator's.</para></summary>
    /// <param name="condition">The condition that exists.</param>
    /// <param name="detail">What happened, the text of a fatal condition's termination. A nonfatal condition carries none.</param>
    /// <returns>Whether the condition was raised and the raise site goes on.</returns>
    [GeneratedCodeCallable]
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
    /// <param name="condition">The condition of the rule.</param>
    /// <param name="detail">What happened, with the rule; the text of the message.</param>
    public CobolImplementorFatalException Violation(CheckedCondition condition, string detail)
    {
        RaiseIfEnabled(condition, detail);
        return UncheckedAbort(ExceptionCatalog.Of(condition).Name, detail);
    }

    /// <summary>Where control goes after a nonfatal condition was processed, the one rule, read by every raise site: the emitted
    /// selections (<c>ConditionRaiseEmitter.Select</c>) and the run time's own (<see cref="RaiseIfEnabled"/>). <paramref name="selected"/> is the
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
    /// <param name="selected">What the selection of a procedure answered (<see cref="DispatchResult"/>).</param>
    /// <param name="fatal">Whether the condition is fatal.</param>
    [GeneratedCodeCallable]
    public int NonfatalOutcomeOf(int selected, bool fatal) => fatal ? selected : NonfatalOutcome(selected, AfterProcedure.LeavesTheStatement);

    /// <summary>The outcome of a nonfatal condition raised while an argument of a FUNCTION or of an inline method invocation is evaluated: "no function is activated and execution
    /// proceeds as specified in General rule 6f" (§2023:8.4.3.2.4 GR6a; §2014:8.4.2.2.3 GR6a; §2002:8.4.2.2.3 GR5a, 5f). The function-identifier references "a temporary data item
    /// whose value is determined when the function is referenced" (GR1), which then has no value, and no statement has a rule for an operand without one: the statement is left, whether
    /// or not a procedure ran (determination D-FUNCTION-NOT-ACTIVATED). The emitted raise site of a condition that an activation propagates into an argument asks it; a condition
    /// the run time raises there is known by <see cref="BeginArguments"/>. <paramref name="fatal"/> as in <see cref="NonfatalOutcomeOf"/>.</summary>
    /// <param name="selected">What the selection of a procedure answered (<see cref="DispatchResult"/>).</param>
    /// <param name="fatal">Whether the condition is fatal.</param>
    [GeneratedCodeCallable]
    public int ArgumentOutcomeOf(int selected, bool fatal) => fatal ? selected : NonfatalOutcome(selected, AfterProcedure.LeavesTheStatement, ends: true);

    /// <summary><see cref="ArgumentOutcomeOf"/> for an exception object (<see cref="ObjectOutcomeOf"/>).</summary>
    /// <param name="selected">What the selection of a procedure answered (<see cref="DispatchResult"/>).</param>
    [GeneratedCodeCallable]
    public int ArgumentObjectOutcomeOf(int selected) => DispatchResult.FinishesStatement(selected) && selected != DispatchResult.NoHandler ? WithoutValue() : selected;

    /// <summary>The answer for an operand that has no value. The evaluation of every argument it stands in is over with it.</summary>
    private int WithoutValue()
    {
        _checking.ArgumentDepth = 0;
        return DispatchResult.NoValue;
    }

    /// <summary>The arguments of a FUNCTION or a method are evaluated from here to <see cref="EndArguments"/>: a nonfatal condition the run time raises meanwhile, which is
    /// EC-DATA-CONVERSION of a content an argument reads (docs/conformance DOC-A.1-31), keeps the element from being activated (<see cref="ArgumentOutcomeOf"/>). It is the
    /// only nonfatal condition of an operand's evaluation the run time raises itself, so nothing is counted while it is not checked. A condition that leaves the evaluation leaves
    /// the count to the statement's checking scope, which restores it, and to <see cref="WithoutValue"/>.</summary>
    /// <returns>The state <see cref="EndArguments"/> takes back.</returns>
    [GeneratedCodeCallable]
    public int BeginArguments()
    {
        int outer = _checking.ArgumentDepth;
        if (_checking[CheckedCondition.DataConversion]) _checking.ArgumentDepth = outer + 1;
        return outer;
    }

    /// <summary>The arguments are evaluated and the element is activated, or has returned (<see cref="BeginArguments"/>).</summary>
    /// <param name="outer">The answer of <see cref="BeginArguments"/>.</param>
    [GeneratedCodeCallable]
    public void EndArguments(int outer) => _checking.ArgumentDepth = outer;

    /// <summary>The result of the selection for an exception object an activation propagated to the evaluation of an operand. An object is not one of the conditions
    /// of <see cref="NonfatalOutcome(int, AfterProcedure)"/>: after its procedure "execution continues as specified in the activating statement for normal execution"
    /// (§2023:14.6.13.1.5), except that a statement which such a condition ends while it identifies its operands is left (<see cref="IdentificationEndsStatement"/>). One no
    /// procedure took is raised as EC-OO-EXCEPTION next, whose selection decides.</summary>
    /// <param name="selected">What the selection of a procedure answered (<see cref="DispatchResult"/>).</param>
    [GeneratedCodeCallable]
    public int ObjectOutcomeOf(int selected) =>
        IdentificationEndsStatement ? ArgumentObjectOutcomeOf(selected) : selected;

    /// <summary>True while a statement runs whose own rule ends it when a condition was raised while its operands were identified (<see cref="NonfatalOutcome(int, AfterProcedure)"/>):
    /// an arithmetic statement with a SIZE ERROR phrase, of which "execution … ceases" (§2023:14.7.5 p2; §2014:14.7.4 p2; §2002:14.6.4 p2), and a CALL or INVOKE statement until
    /// its element returns, for "If an exception condition exists, no program is called" (§2023:14.9.4.4 GR3a; §2014:14.9.4.3 GR3a; §2002:14.8.4.3 GR3a; INVOKE §2023:14.9.23.4
    /// GR7a). Every nonfatal condition such an arithmetic statement can raise is one of its operands' identification (its own arithmetic raises the EC-SIZE names, which are
    /// fatal), so the whole statement stands under it. The statements of a phrase do not, nor does the activated element (<see cref="PushAllCheckingOff"/>).</summary>
    [GeneratedCodeCallable]
    public bool IdentificationEndsStatement
    {
        get => _checking.IdentificationEndsStatement;
        set => _checking.IdentificationEndsStatement = value;
    }

    /// <summary>The checking state (<see cref="EcCheckingProfile.Encoded"/>) of the statement whose execution evaluates the activations written in clauses
    /// (<see cref="EcCheckingProfile.OfEvaluatingStatement"/>); empty when it enables nothing.</summary>
    [GeneratedCodeCallable]
    public string ClauseChecking
    {
        get => _checking.ClauseChecking ?? "";
        set => _checking.ClauseChecking = value;
    }

    /// <summary>The result the input-output check hands a successful statement after it selected over a warning
    /// (<see cref="DispatchResult.ForHandledWarning"/>), counted for the statement's NOT phrase. The operation is complete, so there is
    /// nothing of it to leave (§2023:14.9.49.4 GR7 b), GR12 b)).</summary>
    /// <param name="selected">What the selection of a procedure answered (<see cref="DispatchResult"/>).</param>
    [GeneratedCodeCallable]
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
    [GeneratedCodeCallable]
    public int HandledNonfatals => _activations.Running.HandledNonfatals;

    /// <summary>True while the executing statement is one whose own rule goes on after a nonfatal condition: GENERATE and TERMINATE
    /// ("execution resumes at the next report item, line, or report group", §2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5) and VALIDATE
    /// ("execution continues as if the exception condition had not been set to exist", §2023:14.9.50.4 GR6). Checking state of the
    /// statement like every other flag here, so a procedure or a called element that runs meanwhile starts without it.</summary>
    [GeneratedCodeCallable]
    public bool NonfatalGoesOnChecking
    {
        get => _checking.NonfatalGoesOn;
        set => _checking.NonfatalGoesOn = value;
    }

    /// <summary>True while the executing activation is a COBOL-85 runtime element: the running activation's
    /// <see cref="ActivationContext.IsCobol85"/>, pushed with its frame by the activation boundary (<c>ProgramTable</c>) from
    /// <see cref="ICobolProgram.Edition"/>, so a CALLed element of another edition answers by its own text. It is a property of
    /// the element's edition, never checking state: no PUSH ALL clears it and no TURN sets it (COBOL-85 has no exception
    /// conditions), which is why it is not a <see cref="CheckingFlags"/> field. Its readers are the run-time answers that differ by
    /// edition, and only those: <see cref="ArgumentExceptions.ArgumentError(string)"/> (what a broken argument rule does), <see cref="RefModViolation"/>
    /// (a reference modification out of range terminates without naming an exception condition) and <see cref="EditionRule"/>
    /// (which edition's rule a run-time message cites).</summary>
    [EditionDerived]
    public bool IsCobol85 => _activations.Running.IsCobol85;

    /// <summary>The edition the executing activation was compiled for (85, 2002, 2014 or 2023; 2023 before the run unit's first
    /// activation): <see cref="ActivationContext.Edition"/>. Every exception a COBOL program ends with states its message in it
    /// (<see cref="CitingInForce"/>).</summary>
    public int Edition => _activations.Running.Edition;

    /// <summary>A run-time message in the executing element's edition, asked by the constructors of the exceptions a run unit
    /// can end with (<see cref="CobolFatalException"/>, <see cref="CobolImplementorFatalException"/>, <see cref="CobolCallException"/>),
    /// so a site names the 2023 rule once and no path misses the choice: at COBOL-2002 and COBOL-2014 each citation becomes that
    /// edition's (<see cref="IsoCitations.InForce"/>). The run-time twin of the compiler's <c>EditionInfo.CitingInForce</c>.</summary>
    internal string CitingInForce(string message) => IsoCitations.InForce(Edition, message);

    /// <summary><see cref="CitingInForce"/> of the run unit in progress; the message itself where there is none (a
    /// host's own use of a runtime type), which this does not establish.</summary>
    internal static string CitingInRunUnit(string message) => RunUnit.TryCurrent?.Exceptions.CitingInForce(message) ?? message;

    /// <summary>The rule a run-time message cites, in the executing element's edition:<paramref name="rule1985"/>,
    /// a rule of ANSI X3.23-1985 or of its 1989 intrinsic-function amendment, printed bare in its edition form
    /// (<c>§1989:A.2.14.3 AR1</c>, <c>§1985:IV.4.3.8.4.4 GR4</c>), when the activation is a COBOL-85 element (<see cref="IsCobol85"/>),
    /// otherwise <paramref name="later"/> as the site writes it (its <c>ISO </c> designation included), a 2023 rule that
    /// <see cref="CitingInForce"/> restates at COBOL-2002 and COBOL-2014. The run-time twin of
    /// the compiler's <c>EditionInfo.CiteRule</c>: a message the run time builds (a function body's value check, the ref-mod range
    /// test) names its rule through this, so a COBOL-85 run is never sent to a 2023 clause; a rule the compiler supplies to the run
    /// time (a catalog row's domain rule) is chosen by <c>EditionInfo.CiteRule</c> where it is emitted. The drift test
    /// <c>RuntimeMessageEditionDriftTests</c> refuses a breach message of a 1989 function that cites a later clause directly.</summary>
    /// <param name="rule1985">The rule of the 1985 text, with its section sign.</param>
    /// <param name="later">The rule of the later editions, with its designation.</param>
    public string EditionRule(string rule1985, string later) => IsoCitations.Choose(Edition, rule1985, later);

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
    /// range: a zero-length result (unless the REF-MOD-ZERO-LENGTH directive is in effect), a specified negative
    /// length (never relaxable), a leftmost &lt; 1, or a position outside the data item (ISO §2023:8.4.3.3.4
    /// item 5b/5c; Table 13 Fatal). This never returns. When checking is enabled the condition is
    /// raised first (<see cref="RaiseIfEnabled"/>: set, then <see cref="CobolFatalException"/> for the statement
    /// guard's USE dispatch, else the run unit's termination per §2023:14.6.13.1.3 #5/#7). When checking is OFF it throws
    /// the stop that raises NO condition (<see cref="UncheckedAbort"/>: a <see cref="CobolFatalException"/> would
    /// let an enclosing statement's guard set the status and run a USE declarative for a condition that does not exist):
    /// §2023:8.4.3.3.4 GR5c makes the range a `shall`, and the standard names
    /// no outcome for the violated `shall` with checking not enabled, so this implementation's rule (lenient
    /// wherever the standard names the outcome, loud abort wherever it names none) decides:
    /// the unchecked run unit terminates with a runtime error and never clamps or
    /// pads (a reference modification that addresses storage no item owns has no result to return). It is the
    /// twin of <c>CobolPtr.Deref</c>'s unconditional throw.
    /// <para>A COBOL-85 activation (<see cref="IsCobol85"/>) has no exception conditions, so none is named or raised: the 1985 rule
    /// is a "must" (§1985:IV.4.3.8.4.4 GR4: "The evaluation of length must result in a positive nonzero integer") with no outcome
    /// stated, and the run unit is terminated with the message alone (<see cref="CobolImplementorFatalException"/>, the termination
    /// <see cref="ArgumentExceptions.ArgumentError(string)"/> takes at 85), its rule cited through <see cref="EditionRule"/>.</para></summary>
    /// <param name="detail">The reference and what is wrong with it; the text of the message.</param>
    [System.Diagnostics.CodeAnalysis.DoesNotReturn]
    public void RefModViolation(string detail)
    {
        if (IsCobol85) throw new CobolImplementorFatalException(detail);
        throw Violation(CheckedCondition.BoundRefMod, detail);
    }

    /// <summary>The one loud abort of a checking-off condition: the stop that ends the run unit for a violation whose
    /// checking is not enabled, a <see cref="CobolImplementorFatalException"/> for the caller to throw, never <see cref="CobolFatalException"/>.
    /// §2023:14.6.13.1.1: "if checking for an exception that occurs is not enabled, no exception condition is raised", so the
    /// stop must not be selectable by an emitted statement guard (<c>catch (CobolFatalException e) when (e.EcName == …)</c>, which
    /// would set the last exception status and run a USE declarative for a condition that does not exist), and §2023:14.9.18.4
    /// GR1b raises a condition in the activating element only if checking is enabled there, so an enclosing or activating element
    /// that enables the name must not see this stop as that condition either. The undefined result (NOTE 3 of §2023:14.6.13.1.1)
    /// is defined here as termination. The message names the condition so the stop stays diagnosable, and says it was not raised.
    /// <para>Every checking-gated violation helper that must not return when checking is off ends here (the helper returns the stop and
    /// the caller writes the <c>throw</c>, so the compiler's flow analysis sees the path end):
    /// <see cref="Violation"/>, <see cref="ArgumentExceptions.ArgumentFunctionViolation"/>, and the RAISE of a fatal exception-name whose checking is not enabled
    /// (<see cref="RaiseNotEnabled"/>). No runtime or emitted site throws a condition-naming exception except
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
    /// raises only the conditions the presenting statement enables and takes the not-enabled disposition (DOC-A.1-70) for
    /// the rest; <see cref="SizeChecks.None"/> is the selector of the compose's unchecked render.</summary>
    [GeneratedCodeCallable]
    public SizeChecks SizeChecksEnabled =>
        (IsChecked(CheckedCondition.SizeOverflow) ? SizeChecks.Overflow : SizeChecks.None)
        | (IsChecked(CheckedCondition.SizeUnderflow) ? SizeChecks.Underflow : SizeChecks.None)
        | (IsChecked(CheckedCondition.SizeTruncation) ? SizeChecks.Truncation : SizeChecks.None);

    /// <summary>The current activation's activating-element EC-FLOW-APPLY-COMMIT checking (Table 13: "Invocation of a
    /// runtime element with an APPLY COMMIT clause in effect by a runtime element for which commit and rollback is not
    /// permitted"): the running activation's <see cref="ActivationContext.ActivatorApplyCommit"/>, latched by the activation
    /// boundary from <see cref="CheckedCondition.FlowApplyCommit"/> before the activated element's checking scope opens and pushed with
    /// its frame, false at the main program's activation (no activating element). The clause's activation
    /// raises under it (<c>TransactionControl.Activate</c>).</summary>
    internal bool ActivatorFlowApplyCommit => _activations.Running.ActivatorApplyCommit;

    /// <summary>Raise EC-RANGE-PERFORM-VARYING when a PERFORM VARYING (or AFTER) initializes an index-name from a
    /// data-item FROM operand whose value is not positive (&lt;= 0) at the time of initialization (ISO §2023:14.9.28.4 GR3;
    /// Table 13 Fatal). The <paramref name="value"/> is the data item's value (GR3 tests the data item,
    /// not the post-conversion index). Same fatal throw/dispatch contract as <see cref="RefModViolation"/>.</summary>
    /// <param name="value">The value of the FROM item.</param>
    /// <param name="detail">The statement and the item; the text of the message.</param>
    [GeneratedCodeCallable]
    public void PerformVaryingIndexError(long value, string detail)
    {
        if (value <= 0) RaiseIfEnabled(CheckedCondition.RangePerformVarying, detail);
    }

    // ── §2023:14.7.6 last paragraph, the CORRESPONDING deferral ────────────────────────────────────────────────────
    // "For any statement with the CORRESPONDING phrase, if any of the implied statements would set the
    // EC-DATA-INCOMPATIBLE exception condition to exist, the EC-DATA-INCOMPATIBLE exception condition is set to
    // exist after all of the implied statements are completed." A fatal raise inside pair 1 would abandon pairs
    // 2..n, which is precisely what that sentence forbids, so inside the region the raise is latched instead,
    // the implied statements all run (with the undefined results §2023:14.6.13.2 GR2 permits), and the emitter
    // raises once on the way out. This is the same discipline §2023:14.7.6's SIZE ERROR paragraph already gets from
    // ArithmeticEmitter's latching __sizeErr flag; one shape for both of the clause's aggregation sentences.
    // A flat flag suffices because the implied statements of a CORRESPONDING are simple MOVE/ADD/SUBTRACT (the
    // syntax admits no nested CORRESPONDING) and nothing inside the region can raise, so no declarative can run
    // re-entrantly during it.
    private CheckedCondition? _deferred;
    private string? _deferredDetail;

    /// <summary>Enter the §2023:14.7.6 CORRESPONDING deferral region: an EC-DATA-INCOMPATIBLE that an implied
    /// statement would raise is latched rather than thrown.</summary>
    [GeneratedCodeCallable]
    public void DataIncompatibleDeferBegin()
    {
        _deferred = CheckedCondition.DataIncompatible;
        _deferredDetail = null;
    }

    /// <summary>Leave the region (always, including on an unrelated fatal), returning the latched detail: null
    /// when no implied statement would have set the condition. The caller raises it outside its <c>finally</c>,
    /// so a different exception already in flight is never displaced by this one.</summary>
    [GeneratedCodeCallable]
    public string? DataIncompatibleDeferEnd()
    {
        _deferred = null;
        string? pending = _deferredDetail;
        _deferredDetail = null;
        return pending;
    }

    /// <summary>The activating element's EC-EXTERNAL half (§2023:14.8.4.1), as <see cref="ExternalChecks"/> bits: read
    /// from the statement guard's checking flags by every activation boundary (a CALL or function activation in
    /// <c>ProgramTable.CallProgram</c>, a method activation in <c>ExternalTable.DescribeAtMethodActivation</c>)
    /// before the activated element's own checking scope opens. The flags are a saved-and-restored scope, so the
    /// half cannot leak into a later statement.</summary>
    public int ExternalActivatingMask =>
        (IsChecked(CheckedCondition.ExternalFormatConflict) ? (int)ExternalChecks.FormatConflict : 0)
        | (IsChecked(CheckedCondition.ExternalDataMismatch) ? (int)ExternalChecks.DataMismatch : 0)
        | (IsChecked(CheckedCondition.ExternalFileMismatch) ? (int)ExternalChecks.FileMismatch : 0);

    /// <summary>The value of an intrinsic function whose evaluation began at <see cref="BeginArguments"/>, which answered <paramref name="outer"/>. The call reads its arguments
    /// inside one expression, so the two calls stand in that expression round it.</summary>
    /// <param name="outer">The answer of <see cref="BeginArguments"/>.</param>
    /// <param name="value">The value of the function.</param>
    [GeneratedCodeCallable]
    public T ArgumentsEvaluated<T>(int outer, T value)
    {
        EndArguments(outer);
        return value;
    }

    /// <summary>The stop a RAISE of a fatal exception-name ends with when checking for that name is not enabled at the RAISE:
    /// §2023:14.6.13.1.1, "if checking for an exception that occurs is not enabled, no exception
    /// condition is raised", so the stop names no condition an enclosing or activating statement guard could select; whether
    /// execution continues is the implementor's (§2023:14.6.13.1.3 GR8), and this implementation terminates, through the one
    /// unchecked abort (<see cref="UncheckedAbort"/>). The emitter writes <c>throw ExceptionEngine.RaiseNotEnabled(…)</c>.</summary>
    /// <param name="ec">The exception-name the RAISE statement gives.</param>
    [GeneratedCodeCallable]
    public static CobolImplementorFatalException RaiseNotEnabled(string ec) => UncheckedAbort(ec, "RAISE " + ec);
}
