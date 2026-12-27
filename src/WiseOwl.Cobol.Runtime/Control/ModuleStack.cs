// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The run-unit module call-name stack backing FUNCTION MODULE-NAME (ISO §2023:15.65). <see cref="ProgramTable"/>
/// pushes a frame at every activation boundary (RunMain for the main program; CallProgram for every CALL /
/// cross-assembly CALL / user-function reference / nested-program CALL) and pops it on return, so the top of
/// stack is always the currently running runtime element. Each frame carries the element's own name, the
/// outermost program-id of its compilation unit (§2023:15.65.4 RV7 CURRENT), and whether it is a nested (contained)
/// program (r8 NESTED). One instance per run unit on <see cref="RunUnit"/>. (The r numbers in this file are the
/// returned-value rules of §2023:15.65.4.)
///
/// Each frame also records whether its element is RECURSIVE (§2023:8.6.6), so <see cref="AnyRecursive"/> answers COMMIT's
/// and ROLLBACK's "under the control of a recursive runtime element" for a RECURSIVE program, a function and a method
/// alike.
///
/// OO method (INVOKE) activation does not funnel through CallProgram (methods are not registry nodes), so the
/// push is emitted inside the method body (<c>MethodEmitter</c>, in a try/finally) rather than at any
/// call site: a method is reached by a typed direct call, by the universal <c>__CobolInvoke</c> switch, and by
/// an inline invocation, and a per-site push would be three arms of one dispatch.
///
/// Leaving a method off the stack would not conform: neither r3 nor r4 (§2023:15.65.4 RV3/r4) leaves to the
/// implementor what is returned for a method. r3 is about a
/// runtime element that is not a COBOL runtime element; a COBOL method is one. r4 is about the form of the name
/// and explicitly lists "method-id" among the forms an implementor may return, which presumes the element is on
/// the stack. Meanwhile r5 names "an INVOKE statement" as an activation mechanism outright. Omitting the method
/// gives three wrong answers inside every method: CURRENT returns the caller, STACK omits the method, and
/// ACTIVATING returns the single space r5 reserves for a main program.
/// </summary>
[GeneratedCodeCallable]
public sealed class ModuleStack : IActivationIdentity
{
    private readonly record struct Frame(string Name, string Outermost, bool IsNested, bool IsMain, bool Recursive, long Activation,
        ActivationContext Context);

    private readonly List<Frame> _stack = [];

    /// <summary>How many of the running activations are RECURSIVE runtime elements (§2023:8.6.6: a program carrying the
    /// RECURSIVE attribute, and every function and method, "Functions and methods are always recursive"). Kept beside
    /// the frames because this stack is the run unit's one record of what is running, and a method is a frame here and
    /// nowhere else (it is no <see cref="ProgramTable"/> node).</summary>
    private int _recursiveFrames;

    /// <summary>The last activation identity handed out: monotonic for the life of the run unit and never
    /// reset, so no two activations, live or finished, ever share one.</summary>
    private long _lastActivation;

    /// <summary>Push the run-unit main program (TOP-LEVEL, §2023:15.65.4 RV10; ACTIVATING → single space, r5).
    /// <paramref name="recursive"/>: it carries the RECURSIVE attribute (§2023:8.6.6). <paramref name="context"/>: the
    /// activation's own facts; null inherits the running context.</summary>
    /// <param name="name">The element's own name.</param>
    /// <param name="recursive">Whether the element can be activated while it is active.</param>
    /// <param name="context">The facts of the activation.</param>
    public void PushMain(string name, bool recursive, ActivationContext? context = null)
    {
        var running = context ?? Running;
        // The run unit's edition is its main program's: the context outside every activation takes the
        // main's edition, so the run unit's epilogue, which runs after the main frame is popped (the implicit CLOSE of every open
        // file, §2023:14.6.11 GR2; §1985:VI.6.24.4 GR2), cites the rules of the run unit's edition. Nothing else reads the root.
        if (_stack.Count == 0) _root = _root with { Edition = running.Edition };
        Add(new(name, name, IsNested: false, IsMain: true, recursive, ++_lastActivation, running));
    }

    /// <summary>Push a CALLed or referenced element (its name, its compilation unit's outermost program-id, and
    /// whether it is a contained/nested program). <paramref name="recursive"/>: the element is a RECURSIVE runtime
    /// element, a program with the RECURSIVE attribute or a function (§2023:8.6.6; a method's frame is <see cref="PushMethod"/>'s). <paramref name="context"/>:
    /// the activation's own facts; null inherits the running context.</summary>
    /// <param name="name">The element's own name.</param>
    /// <param name="outermost">The program-id of the outermost element of its compilation unit.</param>
    /// <param name="isNested">Whether it is contained in another program.</param>
    /// <param name="recursive">Whether the element can be activated while it is active.</param>
    /// <param name="context">The facts of the activation.</param>
    public void Push(string name, string outermost, bool isNested, bool recursive, ActivationContext? context = null)
        => Add(new(name, outermost, isNested, IsMain: false, recursive, ++_lastActivation, context ?? Running));

    /// <summary>Push the frame of an activated METHOD: the method's name, its class (the compilation unit's outermost element) and the edition the
    /// method's text was compiled for, so that a run-time answer inside it is its own edition's and not its invoker's. A method is always recursive (§2023:8.6.6).
    /// The rest of the running context is inherited: the prologue installs the method's selector (<see cref="InstallSelector"/>) where its selection is in scope.</summary>
    /// <param name="name">The method's name.</param>
    /// <param name="className">The name of its class.</param>
    /// <param name="edition">The edition the method was compiled for, as its year.</param>
    [GeneratedCodeCallable]
    public void PushMethod(string name, string className, int edition) =>
        Add(new(name, className, IsNested: false, IsMain: false, Recursive: true, ++_lastActivation, Running with { Edition = edition }));

    /// <summary>Whether a program, a function or a method was activated in this run unit.</summary>
    internal bool HasActivated => _lastActivation > 0;

    private void Add(Frame f)
    {
        _stack.Add(f);
        if (f.Recursive) _recursiveFrames++;
    }

    /// <summary>Whether a RECURSIVE runtime element is running (§2023:8.6.6): whatever runs while one is active runs "under the
    /// control of a recursive runtime element", which §2023:9.1.18.7, §2023:12.4.6.3.4 GR3, §2023:14.9.7.4 GR2 and §2023:14.9.36.4 GR2 forbid
    /// for COMMIT, ROLLBACK and the activation of an APPLY COMMIT clause. One answer for every
    /// kind of recursive element, because every activation mechanism pushes its frame here.</summary>
    public bool AnyRecursive => _recursiveFrames > 0;

    // ── Activation identity ─────────────────────────────────────────────────────────────────────
    // This stack is the run unit's one record of which activation is running: every activation mechanism
    // §2023:15.65.4 RV5 names pushes a frame here (ProgramTable.CallProgram / RunMain for a CALL, a function reference
    // and the main program; the method body itself for an INVOKE and an inline invocation). So it is also the
    // one place that can answer §2023:14.9.18.4 GR1b's question "which activation is the ACTIVATING runtime element
    // of the element that is returning with RAISING": a question with no other runtime chokepoint, because a
    // typed INVOKE is a direct .NET call. Each frame therefore carries a unique activation identity.

    /// <summary>The identity of the running activation (the top frame), or 0 outside any activation.</summary>
    public long CurrentActivation => _stack.Count > 0 ? _stack[^1].Activation : 0;

    /// <summary>Whether the running activation is the run unit's main program: the element the operating environment activated to establish the run
    /// unit (pushed by <see cref="PushMain"/>), and so the only one the message control system can have scheduled (§1985:XIV.2.2.4 GR28).</summary>
    public bool RunningIsMain => _stack.Count > 0 && _stack[^1].IsMain;

    /// <summary>The identity of the activation that activated the running one (the frame beneath the top), or
    /// −1 when the running element was activated by the operating environment or a non-COBOL host: an
    /// identity no activation ever has, so nothing staged for it can be taken.</summary>
    public long ActivatingActivation => _stack.Count >= 2 ? _stack[^2].Activation : -1;

    // ── Activation context ───────────────────────────────────────────────────────────────────────
    // The facts that belong to one activation (ActivationContext) ride on its frame, so the pop that ends the activation
    // restores the activator's with nothing saved by hand at any boundary.

    /// <summary>The context outside every activation (no frame): null selector, no activator half, and COBOL-85 exactly when the
    /// run unit's main program is (<see cref="PushMain"/>; COBOL-2023 before a main activates, as under a .NET host).</summary>
    private ActivationContext _root = new(null, Edition: 2023, 0, false);

    /// <inheritdoc/>
    public ActivationContext Running
    {
        get => _stack.Count > 0 ? _stack[^1].Context : _root;
        set
        {
            if (_stack.Count > 0) _stack[^1] = _stack[^1] with { Context = value };
            else _root = value;
        }
    }

    /// <summary>Install <paramref name="selector"/> as the running activation's nonfatal selector (§2023:14.6.13.1.4 #3,
    /// §2023:14.9.49.4 GR4a): a method's prologue, where its own USE selection is in scope. The method's
    /// frame pop restores its invoker's.</summary>
    /// <param name="selector">Finds the USE declarative for a nonfatal exception condition.</param>
    [GeneratedCodeCallable]
    public void InstallSelector(INonfatalSelector selector) => Running = Running with { Selector = selector };

    /// <summary>Pop the current element on activation return (paired with every push in a finally).</summary>
    [GeneratedCodeCallable]
    public void Pop()
    {
        if (_stack.Count == 0) return;
        if (_stack[^1].Recursive) _recursiveFrames--;
        _stack.RemoveAt(_stack.Count - 1);
    }


    /// <summary>Resolve MODULE-NAME for its keyword argument (<see cref="ModuleNameKeyword"/>). Returns the
    /// §2023:15.65.4-defined value, trimmed (a dynamic-length result, r1, no trailing spaces).</summary>
    /// <param name="keyword">Which module the argument asks for.</param>
    [GeneratedCodeCallable]
    public string Name(ModuleNameKeyword keyword)
    {
        var s = _stack;
        if (s.Count == 0) return " ";                        // no running element: a non-COBOL context (r3)
        Frame top = s[^1];
        switch (keyword)
        {
            case ModuleNameKeyword.Current:   // CURRENT: the outermost program of the currently running compilation unit (r7)
                return top.Outermost;
            case ModuleNameKeyword.Activating:   // ACTIVATING (r5/r6)
                if (top.IsMain) return " ";                  // a main program → a single space (r5)
                return s.Count >= 2 ? s[^2].Name : " ";      // the element that activated the current one
            case ModuleNameKeyword.Nested:   // NESTED: the most recently nested currently-running program (r8)
                for (int i = s.Count - 1; i >= 0; i--) if (s[i].IsNested) return s[i].Name;
                return top.Name;                             // no nested frame (argument rule 1 violated): implementor-defined (r3/r4)
            case ModuleNameKeyword.Stack:   // STACK (r9): built exactly as r9 defines it, in terms of the other keywords.
            {
                // r9: "The first entry is the name of the runtime element that would be returned if the CURRENT
                // keyword were specified. The penultimate entry is the runtime element name that would be returned
                // if the TOP-LEVEL keyword were specified. The final entry is a single space indicating the
                // operating environment. The series of module names following the first one are the names of the
                // runtime elements that would have been returned if the ACTIVATING keyword were specified within
                // the previous module in the list."
                //
                // So: entry[0] = CURRENT (r7, the outermost of the running unit); every entry after it is the
                // ACTIVATING chain (r5, the element name of the frame below); the last chain entry is s[0].Name,
                // which IS TOP-LEVEL (r10) and therefore lands penultimate as r9 requires.
                //
                // No collapse of consecutive same-compilation-unit frames: it would lose real depth. A collapse
                // would avoid a "MAIN;MAIN" duplicate for a nested program, but it would also swallow every recursive activation:
                // three nested CALLs of one RECURSIVE program would report `R;MAIN; `, one entry, while ACTIVATING in
                // the same frame correctly answers `R`. STACK and ACTIVATING would contradict each other on plain
                // COBOL with no OO involved, and a stack list that silently drops recursion is worse than a
                // cosmetic repeat: the repeat is visible, the missing frames are not.
                //
                // The cost, documented (docs/conformance DOC-A.1-135): a contained program now yields
                // `MAIN;MAIN; `, CURRENT is outermost-granularity (r7) while ACTIVATING is element-granularity
                // (r5), so for a nested program the first two entries coincide. That is r9's own composition, not
                // a defect; §2023:15.65.1's looser "a list of all the module names" reading was the alternative and it
                // cannot represent recursion at all.
                var sb = new System.Text.StringBuilder();
                sb.Append(top.Outermost);                    // entry 0 = CURRENT (r7)
                for (int i = s.Count - 2; i >= 0; i--)       // the ACTIVATING chain (r5), ending at TOP-LEVEL (r10)
                    sb.Append(';').Append(s[i].Name);
                sb.Append("; ");                             // final entry = a single space (the operating environment)
                return sb.ToString();
            }
            case ModuleNameKeyword.TopLevel:   // TOP-LEVEL: "the runtime element that was activated by the operating environment to
                      // initiate the run unit" (r10). Frame 0 is that element only when it was pushed as the MAIN
                      // (ProgramTable.RunMain → PushMain); a host that drives a COBOL element without RunMain
                      // (RunUnit.Run / ProgramTable.CallProgram from .NET) leaves frame 0 an ordinary CALLed frame,
                      // then the element the environment activated is the non-COBOL host, and r3's documented
                      // value applies (a single space, docs/conformance A.1 item 134; RV-15.65.4-10).
                return s[0].IsMain ? s[0].Name : " ";
            default:
                // Every keyword has its arm; a value outside the enum is a defect of the caller, never a single space.
                throw new ArgumentOutOfRangeException(nameof(keyword), keyword, "not a MODULE-NAME keyword (ISO §2023:15.65.2)");
        }
    }
}
