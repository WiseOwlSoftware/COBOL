// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The run unit's record of the declarative procedures now executing, which answers whether one completed normally
/// (§2023:14.6.13.1.2 GR1).
/// </summary>
/// <param name="activations">The run unit's activation record: a declarative's rule is that of the running element's edition.</param>
[GeneratedCodeCallable]
public sealed class DeclarativeActivations(IActivationIdentity activations)
{
    // "Normal completion of a declarative procedure": a declarative does not complete normally when an EXIT PROGRAM, GOBACK,
    // RESUME or STOP of its own source unit is executed during it. That is the whole of GR1 at COBOL-2002 and COBOL-2014
    // (§2002:14.5.12.1.1 GR1, §2014:14.6.12.1.1 GR1, which also list EXIT FUNCTION and EXIT METHOD); COBOL-2023 adds "or a
    // fatal exception occurs within the scope of the declarative". A statement that ends the declarative leaves through its
    // own signal. What the declarative survives leaves no trace in its control flow and lands here: the fatal exception, a
    // RESUME that §2023:14.9.33.4 GR1 made a CONTINUE, and a RESUME that ended another declarative run during this one. The
    // scope is dynamic (a declarative may PERFORM procedures and CALL programs), so the record is run-unit state, a stack of
    // the declaratives now executing. The edition is each declarative's own: a run unit can mix them.

    private readonly List<(object Owner, bool FatalCounts, bool NotNormal)> _declaratives = [];

    /// <summary>A declarative begins executing: open its activation record, under the rule of the running element's
    /// edition. <paramref name="owner"/> is the identity of
    /// the invoking element's guard array (the emitted <c>__useActive</c>, per program instance), which is how "a
    /// RESUME … specified in this program" is told from one in another program of the call chain. Returns the token
    /// <see cref="LeaveDeclarative"/> and <see cref="DeclarativeNotNormal"/> take.</summary>
    /// <param name="owner">The guard array of the program instance or method invocation.</param>
    [GeneratedCodeCallable]
    public int EnterDeclarative(object owner)
    {
        _declaratives.Add((owner, FatalCounts: DialectBehaviors.IsActive(DialectBehavior.FatalExceptionEndsDeclarativeAbnormally, activations.Running.Edition), NotNormal: false));
        IO.IoStatusTrace.Enter(_declaratives.Count, SelectedBy);
        SelectedBy = null;   // taken: a declarative this one runs was not selected by that status
        return _declaratives.Count - 1;
    }

    /// <summary>The declarative whose record <paramref name="token"/> names stops executing (the emitted finally, so
    /// it runs on every unwind): close it and any record a nested unwind left above it. A token of −1 (the
    /// invoker was running something that is not a declarative) is a no-op.</summary>
    /// <param name="token">The answer of <see cref="EnterDeclarative"/>.</param>
    [GeneratedCodeCallable]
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
    internal int Depth => _declaratives.Count;

    /// <summary>Did the declarative <paramref name="token"/> names fail to complete normally (§2023:14.6.13.1.2 GR1;
    /// §2014:14.6.12.1.1 GR1; §2002:14.5.12.1.1 GR1)?
    /// False for the −1 token of a non-declarative.</summary>
    /// <param name="token">The answer of <see cref="EnterDeclarative"/>.</param>
    [GeneratedCodeCallable]
    public bool DeclarativeNotNormal(int token) =>
        token >= 0 && token < _declaratives.Count && _declaratives[token].NotNormal;

    /// <summary>Mark every open declarative record of <paramref name="owner"/> as not having completed normally: one of
    /// its RESUME statements was executed, and the rule's wording is "a RESUME … that is specified in this … program", so
    /// another program's declaratives in the call chain are not marked. The rule is the same at every edition
    /// (§2002:14.5.12.1.1 GR1, §2014:14.6.12.1.1 GR1, §2023:14.6.13.1.2 GR1). Both arms of a RESUME ask it: the one
    /// §2023:14.9.33.4 GR1 made a CONTINUE, where it stands, and the one that ends its declarative, in <c>__RunUse</c>'s
    /// landing, for the declaratives of the same program that were running when that one was selected.</summary>
    /// <param name="owner">The guard array of the program instance or method invocation.</param>
    [GeneratedCodeCallable]
    public void MarkDeclarativesNotNormal(object owner)
    {
        foreach (ref var declarative in System.Runtime.InteropServices.CollectionsMarshal.AsSpan(_declaratives))
            if (ReferenceEquals(declarative.Owner, owner)) declarative.NotNormal = true;
    }

    /// <summary>A fatal exception condition was raised: every open declarative of a COBOL-2023 element has not completed
    /// normally (§2023:14.6.13.1.2 GR1, "a fatal exception occurs within the scope of the declarative", whose scope is
    /// dynamic, so a fatal inside a CALLed program is within its caller's declarative). COBOL-2002 and COBOL-2014 have no such
    /// condition: a declarative of theirs that handled the exception and ran to its end completed normally.</summary>
    internal void MarkFatalInDeclaratives()
    {
        foreach (ref var declarative in System.Runtime.InteropServices.CollectionsMarshal.AsSpan(_declaratives))
            if (declarative.FatalCounts) declarative.NotNormal = true;
    }
}
