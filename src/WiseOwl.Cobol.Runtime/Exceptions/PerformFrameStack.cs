// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The run unit's active exception-checking PERFORM statements (Format 3, §2023:14.9.28.4 GR17-GR22) and the selection of a WHEN phrase among them.
/// </summary>
/// <param name="activations">The run unit's activation record: a when phrase sees the conditions of its own activation.</param>
[GeneratedCodeCallable]
public sealed class PerformFrameStack(IActivationIdentity activations)
{
    /// <summary>The active Format-3 PERFORM interceptor frames (innermost on top). A List, not a
    /// <c>Stack&lt;T&gt;</c>, so <see cref="RunTopFrame"/> can walk it top-down by index (§2023:14.9.28.4 GR17, the
    /// innermost PERFORM whose imperative-statement-1 is executing). Run-unit-scoped for free (this engine is per
    /// run unit); nesting is the stack; each frame carries the activation that pushed it.</summary>
    private readonly List<PerformFrame> _perform = new();

    // ── A when phrase sees the conditions of its own activation, and only those ─────────────────
    // §2023:14.9.28.4 GR17's scope word is "during the execution of imperative-statement-1": dynamic within the
    // activation, so a raise in a paragraph PERFORMed from imp-1 is selected exactly like one written in it (GR1's
    // range; §2023:9.1.12 GR1 "an active PERFORM statement"; §2023:14.6.13.1.4 GR2 "the executed statement"). It stops at the
    // activation boundary, because the condition does: an exception status indicator "exists for each function,
    // method, or program" (§2023:14.6.13.1.1), and a condition reaches the activator only by propagation (GOBACK / EXIT
    // … RAISING, §2023:14.9.18.4 GR1b; PROPAGATE ON, §2023:14.6.13.1.3 GR6), raised again "in the activating runtime
    // element" with the CALL or INVOKE as its statement (§2023:14.9.33.4 GR2a.2), where this walk, now in the
    // activator, finds the WHEN. The boundary is the run unit's one activation record (ModuleStack), which every
    // activation mechanism pushes (CALL, function activation, nested CALL, every method), so no mechanism can
    // forget it. A callee whose raise sites consult the frame stack therefore never runs the activator's WHEN
    // inside itself. Enablement stays lexical and is a
    // separate question: GR14's implicit TURN is a directive written before imp-1's first statement (§2023:7.3.25.4 GR6).

    /// <summary>Push the interceptor frame the emitted Format-3 PERFORM installs around imperative-statement-1
    /// (paired with <see cref="PopPerformFrame"/> in a generated <c>finally</c>, so any unwind still balances),
    /// stamping it with the running activation (<see cref="PerformFrame.Activation"/>).</summary>
    /// <param name="f">The frame of the statement.</param>
    [GeneratedCodeCallable]
    public void PushPerformFrame(PerformFrame f)
    {
        f.Activation = activations.CurrentActivation;
        _perform.Add(f);
    }

    /// <summary>Pop the top interceptor frame at the end of a Format-3 PERFORM (before its FINALLY runs, so imp-5
    /// behaves as if in a Format-2 PERFORM, GR21).</summary>
    [GeneratedCodeCallable]
    public void PopPerformFrame() => _perform.RemoveAt(_perform.Count - 1);

    /// <summary>Select and run the innermost matching WHEN handler of an active exception-checking PERFORM
    /// (ISO §2023:14.9.28.4 GR17, the closest PERFORM whose imperative-statement-1 is executing; GR18 WHEN OTHER;
    /// GR21, a frame is transparent to exception conditions raised while it is handling). Walks the stack
    /// innermost→outermost and stops at the first frame another activation pushed (the rule above: an activation's
    /// frames are always the top of the stack, since a deeper activation's frames are popped before it returns),
    /// skipping frames already <see cref="PerformFrame.Handling"/>; the first frame whose
    /// matcher does not return <see cref="DispatchResult.NoHandler"/> handled it, and its returned dispatch action (a
    /// <see cref="DispatchResult"/> or a pc) is passed back to the raise site. Every frame
    /// visited in this resolution stays marked <c>Handling</c> until it completes (deferred clear), so an
    /// exception raised inside a selected (outer) handler is not re-caught by a skipped inner frame whose imp-1 is
    /// suspended. When no frame matches, returns <see cref="DispatchResult.NoHandler"/> (the protocol's one "nothing
    /// selected" value) and the caller falls to the USE dispatch (<c>__EcDispatch</c>), GR17's
    /// "otherwise" tail.
    /// <para>An exception object is an exception condition too (§2023:14.6.13.1.1), so it goes the same way: with no exception-name, it is
    /// taken by the closest WHEN OTHER (docs/conformance D-PERFORM-WHEN-OTHER-OBJECT).</para></summary>
    /// <param name="ec">The exception-name that is raised, or null for an exception object.</param>
    /// <param name="file">The file-name of an EC-I-O condition, or null.</param>
    [GeneratedCodeCallable]
    public int RunTopFrame(string? ec, string? file)
    {
        var marked = new List<PerformFrame>(4);   // per-raise (the EC path is rare); re-entrancy-safe
        long running = activations.CurrentActivation;
        try
        {
            for (int i = _perform.Count - 1; i >= 0; i--)   // innermost → the running activation's outermost frame
            {
                var f = _perform[i];
                if (f.Activation != running) break;         // the activator's frames: reached only by propagation
                if (f.Handling) continue;                   // GR21: its own imp-1/handler is transparent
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
