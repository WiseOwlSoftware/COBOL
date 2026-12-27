// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The conditions and exception objects that cross from a returning runtime element to the one that activated it: what a
/// <c>GOBACK / EXIT … RAISING</c> stages, and the raise in the activator (§2023:14.9.18.4 GR1b, §2023:14.9.14.4 GR3, §2023:14.6.13.1.3 GR6,
/// §2023:14.6.13.1.5).
/// </summary>
/// <param name="activations">The run unit's activation record: a staged condition names the activation it was staged for.</param>
/// <param name="engine">The engine that raises a taken condition and whose last exception status RAISING LAST EXCEPTION stages.</param>
[GeneratedCodeCallable]
public sealed class ExceptionPropagation(IActivationIdentity activations, ExceptionEngine engine)
{
    /// <summary>The condition a <c>GOBACK / EXIT … RAISING</c> staged for its activator. <paramref name="File"/> and
    /// <paramref name="IoStatus"/> are the file connector and I-O status an EC-I-O condition is associated with: the LAST phrase sets
    /// "that exception condition … to exist in the activating runtime element" (§2023:14.9.18.4 GR1b3a), the one raised, whose origin
    /// is the input-output statement, so <c>FUNCTION EXCEPTION-FILE</c> gives its status and file-name there (§2023:15.28.4 RV1c). They
    /// are null for a condition the RAISING phrase names (RV1b) and for one of no file.</summary>
    private readonly record struct StagedCondition(
        string Name, bool Fatal, string? Statement, string? Location, long For, string? File = null, string? IoStatus = null);

    private StagedCondition? _propagated;

    // ── A staged condition names the activation it was staged for ──────────────────────────────
    // §2023:14.9.18.4 GR1b raises the condition "in the activating runtime element if checking for that exception
    // condition is enabled in the activating runtime element": one element, the one the returning element
    // returns to. The slot is run-unit-wide, so without an owner a condition that an activator with no pickup (an
    // EC-free group, which has no scaffolding) left standing would be taken by the next EC-active pickup anywhere in
    // the run unit, running a declarative for a condition that was never raised there. An INVOKE is a direct .NET
    // call with no common point that could discard it. So the rule is written here, once, for every activation
    // mechanism: staging records the activating
    // activation's identity (ModuleStack.ActivatingActivation, the frame beneath the returning element's own), and
    // a pickup takes the condition only when it runs IN that activation (ModuleStack.CurrentActivation). A staging
    // no pickup in its activator ever takes is simply never raised, which is GR1 b) for an unchecked activator.

    /// <summary>The activation a staging made now is for: the activator of the running (returning) element.</summary>
    private long StagingFor => activations.ActivatingActivation;

    /// <summary>A staging made for <paramref name="stagedFor"/> is this pickup's to take: the pickup runs in that
    /// activation. A staging for any other activation is left alone, never raised here, and never discarded
    /// here either, because its own activator's pickup may still be ahead of it.</summary>
    private bool IsForThisActivation(long stagedFor) => stagedFor == activations.CurrentActivation;

    /// <summary>Stage an exception condition for the activator (GOBACK / EXIT PROGRAM / method-return … RAISING,
    /// §2023:14.9.18.4 GR1b / §2023:14.9.14.4 GR3). Staging is unconditional and raises nothing here: §2023:14.9.18.4 GR1b localises
    /// both the raise and its enablement test in the activating runtime element ("an exception condition is
    /// raised in the activating runtime element if checking for that exception condition is enabled in the
    /// activating runtime element") and <see cref="TakeRaisedPropagation"/> is where both happen.
    ///
    /// <para>This does not call <see cref="ExceptionEngine.Set"/>: that would make the returning element update the
    /// run unit's last exception status for a condition §2023:14.6.13.1.1 raises only "if checking for [it] is
    /// enabled", in the OTHER element. The §2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands the RAISING statement contributes
    /// travel WITH the staged condition and are applied by the raise, so they still reach the
    /// activator's declarative; they do not pre-empt the enablement question.</para></summary>
    /// <param name="name">The exception-name, in any case.</param>
    /// <param name="fatal">Whether the condition is fatal.</param>
    /// <param name="statement">The name of the statement that raises it, or null.</param>
    /// <param name="location">Its place in the source, or null.</param>
    [GeneratedCodeCallable]
    public void SetPropagating(string name, bool fatal, string? statement = null, string? location = null)
    {
        _propagated = new(name.ToUpperInvariant(), fatal, statement, location, StagingFor);
        _propagatedObject = default;   // the slots are mutually exclusive: a name supersedes a staged object
    }

    // ── The exception-OBJECT propagation slot (§2023:14.6.13.1.5; GOBACK/EXIT/EXIT METHOD … RAISING identifier).
    //    Mutually exclusive with _propagated: a GOBACK stages exactly one of a name or an object. ──

    private (bool Has, CobolObject? Obj, long For) _propagatedObject;

    /// <summary>Stage an exception OBJECT for the activator (GOBACK / EXIT PROGRAM / method-return RAISING
    /// identifier-1, §2023:14.9.18.4 GR1b): the returning element's status reflects the raise (GR1b1 via
    /// <see cref="ExceptionEngine.SetObject"/>); the ACTIVATING site consumes via <see cref="TakePropagatedObject"/> and
    /// applies the §2023:14.6.13.1.5 activator rules (F4 → declarative; none → EC-OO-EXCEPTION).</summary>
    /// <param name="obj">The object to propagate.</param>
    [GeneratedCodeCallable]
    public void SetPropagatingObject(CobolObject? obj)
    {
        engine.SetObject(obj);
        _propagatedObject = (true, obj, StagingFor);
        _propagated = null;
    }

    /// <summary>Consume the staged exception object at the activating CALL/INVOKE site, only when it was staged
    /// for this activation (the same identity test as <see cref="TakeRaisedPropagation"/>).</summary>
    /// <param name="obj">The staged object; null when the answer is false.</param>
    [GeneratedCodeCallable]
    public bool TakePropagatedObject(out CobolObject? obj)
    {
        obj = null;
        if (!_propagatedObject.Has || !IsForThisActivation(_propagatedObject.For)) return false;
        obj = _propagatedObject.Obj;
        _propagatedObject = default;
        return true;
    }

    /// <summary>Stage the LAST EXCEPTION for the activator: <c>GOBACK / EXIT … RAISING LAST EXCEPTION</c>,
    /// ISO §2023:14.9.18.4 GR1b.3
    ///
    /// <para><b>3 a)</b> "If an exception condition is currently raised, that exception condition is set to exist
    /// in the activating runtime element. If the exception condition is an exception object, additional rules are
    /// specified in 14.6.13.1.5 … If the exception condition is a level-3 exception for EC-USER and that
    /// exception condition is not specified in the RAISING phrase of the procedure division header of the source
    /// element in which this EXIT statement is contained, the EC-RAISING-NOT-SPECIFIED exception condition is set
    /// to exist in the activating runtime element instead of the EC-USER exception condition."
    /// Table 13 (§2023:14.6.13.1.6) makes EC-RAISING-NOT-SPECIFIED Fatal and names this case in its own third
    /// column.</para>
    /// <para><b>3 b)</b> "If no exception condition is raised, the RAISING phrase is ignored and no exception
    /// condition is set to exist in the activating runtime element": a clear status stages nothing.</para>
    ///
    /// <para>The substitution is a run-time question and has no compile-time twin: the static sibling of the same
    /// rule is §2023:14.9.18.3 SR2, discharged at bind (COBOL0717) for <c>RAISING EXCEPTION exception-name-1</c>,
    /// whose name is known then. Only the LAST arm reaches here, which is why this is the arm that needs the check.</para></summary>
    /// <param name="pdRaising">The containing source element's PROCEDURE DIVISION header RAISING list: the
    /// level-3 exception-names it specifies, or null when the header has no RAISING phrase. It crosses as the
    /// names, with no encoding: an encode/decode pair would be one membership rule written in two places, and
    /// the site executes once per activation return.</param>
    /// <param name="statement">§2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands for the substituted condition, which the
    /// RAISING statement itself causes; null unless its TURN carried WITH LOCATION (§2023:7.3.25.4 GR7). The
    /// unsubstituted condition keeps the operands of the raise that actually set the status.</param>
    /// <param name="location">See <paramref name="statement"/>.</param>
    /// <param name="objectApplicable">Is the current exception OBJECT (when the status is one) "an object whose class
    /// is specified, or whose class is a subclass of a class specified, in the RAISING phrase of the procedure
    /// division header of the source element containing this EXIT or GOBACK statement", or one that "implements an
    /// interface specified" there (§2023:14.6.13.1.5 EXIT/GOBACK item 1): the emitted type test over the element's one
    /// census (<c>ElementEmissionScope.PdRaisingObjectCsTypes</c>). When it is not, the GOBACK "is as if EXCEPTION
    /// EC-OO-EXCEPTION were specified in the RAISING phrase" and the named condition is staged instead of the object.
    /// Ignored for a named status: its PD-header rule is <paramref name="pdRaising"/>.</param>
    [GeneratedCodeCallable]
    public void SetPropagatingLast(bool objectApplicable, string[]? pdRaising = null, string? statement = null, string? location = null)
    {
        if (engine.Last.Name == LastExceptionStatus.ObjectSentinel)
        {
            // An OBJECT status re-propagates the OBJECT (GR1b3a's second sentence → the §2023:14.6.13.1.5 rules), item 1
            // admits it only when the PD-header RAISING phrase names its class or an interface it implements; the
            // static discharge of RAISING identifier-1 (the declared class is checked at bind, SR4/SR5)
            // cannot reach LAST, whose object's class is known only here.
            if (objectApplicable) { _propagatedObject = (true, engine.Last.ExceptionObject, StagingFor); _propagated = null; }
            else SetPropagating(OoException, ExceptionCatalog.IsFatal(OoException));
            return;
        }
        StageLastName(pdRaising, statement, location);
    }

    private void StageLastName(string[]? pdRaising, string? statement, string? location)
    {
        var last = engine.Last;
        if (last.Name is not { } n) return;   // GR1b3b: nothing is raised, the RAISING phrase is ignored
        if (ExceptionCatalog.UnderLevel2(n, "EC-USER") && !Names(pdRaising).Contains(n, CobolNames.Comparer))
        {
            // GR1b3a's third sentence: the fatality comes from the catalog (Table 13), never a literal here.
            _propagated = new(RaisingNotSpecified, ExceptionCatalog.IsFatal(RaisingNotSpecified), statement, location, StagingFor);
        }
        else
            _propagated = new(n, last.IsFatal, last.Statement, last.Location, StagingFor, last.File, last.IoStatus);
        _propagatedObject = default;   // the slots are mutually exclusive
    }

    private const string RaisingNotSpecified = "EC-RAISING-NOT-SPECIFIED";

    /// <summary>Automatic propagation of an unhandled fatal exception condition, ISO §2023:14.6.13.1.3 GR6: "If checking
    /// for the exception condition is enabled, and the exception condition is neither EC-FLOW-GLOBAL-EXIT nor
    /// EC-FLOW-GLOBAL-GOBACK, and there is an applicable PROPAGATE ON directive, the exception condition is propagated
    /// as if a GOBACK statement with the RAISING LAST EXCEPTION phrase were executed" (the §2023:7.3.21.4 GR2 effect of
    /// <c>&gt;&gt;PROPAGATE ON</c>). The emitted fatal default calls this only where the other three
    /// conditions already hold, checking is enabled (the raise happened), no declarative or WHEN phrase qualified,
    /// and the element was compiled under PROPAGATE ON, so what is decided here is the name exclusion, and the
    /// staging IS <see cref="StageLastName"/>: the condition just raised is the last exception status. Returns
    /// false (stage nothing) for the two excluded names, whose #7 termination then stands. The caller performs the
    /// GOBACK's return.</summary>
    /// <param name="name">The exception-name of the unhandled condition.</param>
    [GeneratedCodeCallable]
    public bool StageAutomaticPropagation(string name)
    {
        if (CobolNames.Same(name, "EC-FLOW-GLOBAL-EXIT")
            || CobolNames.Same(name, "EC-FLOW-GLOBAL-GOBACK"))
            return false;
        StageLastName(null, null, null);   // "as if … RAISING LAST EXCEPTION" - no PD-header operand: a fatal name is never EC-USER
        return true;
    }

    private const string OoException = "EC-OO-EXCEPTION";

    /// <summary>The activator-side conversion of a propagated exception OBJECT no declarative took, ISO §2023:14.6.13.1.5
    /// EXIT/GOBACK item 4: "Otherwise, execution of the EXIT or GOBACK statement in the activated element is as if
    /// EXCEPTION EC-OO-EXCEPTION were specified in the RAISING phrase, instead of an exception object." The pickup
    /// has just taken the object; this re-stages the named condition for this activation, so the pickup's one named
    /// arm (<see cref="TakeRaisedPropagation"/>) takes it through §2023:14.9.18.4 GR1b, raised only "if checking for
    /// that exception condition is enabled in the activating runtime element", exactly as the named arm of every
    /// other GOBACK … RAISING does. The staging is for the current activation, unlike
    /// <see cref="SetPropagating"/>'s (which names the running element's activator): the activator is the element
    /// running now.</summary>
    [GeneratedCodeCallable]
    public void ConvertObjectPropagationToNamed()
    {
        _propagated = new(OoException, ExceptionCatalog.IsFatal(OoException), null, null, activations.CurrentActivation);
        _propagatedObject = default;
    }

    private static string[] Names(string[]? names) => names ?? [];

    /// <summary>The activator-side raise of a staged <c>GOBACK / EXIT … RAISING</c> condition: ISO §2023:14.9.18.4
    /// GR1 b), written in the one element the rule names. Take the staged condition; raise it here only if
    /// checking for that condition is enabled in this element at this statement
    /// (<paramref name="activatorChecking"/> is the activating statement's §2023:7.3.25 profile); when it is, update
    /// the last exception status (§2023:14.6.13.1.1, "the associated exception condition is raised, the last
    /// exception status is set to indicate that exception condition") and report true so the site runs the
    /// §2023:14.9.49 Format-3 selection and the §2023:14.6.13.1.3/.4 disposition.
    ///
    /// <para>When it is not enabled the condition is discarded and false is reported: §2023:14.6.13.1.1's
    /// contrapositive ("if checking for an exception that occurs is not enabled, no exception condition is
    /// raised") so there is nothing for §2023:14.6.13.1.3 to dispose of, fatal or not. (The fatal arm does not
    /// terminate the run unit from inside the callee on the strength of §2023:14.6.13.1.3 #8: that rule's latitude governs what
    /// may happen once a fatal condition exists, and GR1 b) stops it coming into existence in an unchecked
    /// activator at all, the same rule <see cref="Control.ProgramTable"/> follows on the
    /// boundary-default path.)</para></summary>
    /// <param name="activatorChecking">The checking state of the activating statement, in the form of
    /// <see cref="EcCheckingProfile.Encoded"/>.</param>
    /// <param name="name">The exception-name of the raised condition; empty when the answer is false.</param>
    /// <param name="fatal">Whether the raised condition is fatal.</param>
    [GeneratedCodeCallable]
    public bool TakeRaisedPropagation(string activatorChecking, out string name, out bool fatal)
    {
        name = "";
        fatal = false;
        if (_propagated is not { } p || !IsForThisActivation(p.For)) return false;   // not staged for this activation
        _propagated = null;
        if (activatorChecking == EcCheckingProfile.OfEvaluatingStatement.Encoded) activatorChecking = engine.ClauseChecking;
        if (!EcCheckingProfile.Of(activatorChecking).Enabled(p.Name)) return false;   // GR1b: not raised here
        if (p is { File: { } file, IoStatus: { } ioStatus }) engine.SetIo(p.Name, p.Fatal, file, ioStatus, p.Statement, p.Location);
        else engine.Set(p.Name, p.Fatal, p.Statement, p.Location);
        name = p.Name;
        fatal = p.Fatal;
        return true;
    }

    /// <summary>A named raise supersedes a staged object (the two slots are exclusive).</summary>
    internal void DropObject() => _propagatedObject = default;

    /// <summary>Nothing is staged: <c>SET LAST EXCEPTION TO OFF</c> (§2023:14.9.39 Format 13).</summary>
    internal void Clear()
    {
        _propagated = null;
        _propagatedObject = default;
    }
}
