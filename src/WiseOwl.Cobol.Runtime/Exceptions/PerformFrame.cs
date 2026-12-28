// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// One active Format-3 (exception-checking) PERFORM frame (ISO/IEC 1989:2023 §2023:14.9.28.4 GR17-GR22). The emitted
/// PERFORM pushes a frame onto <see cref="ExceptionEngine"/>'s ambient stack around imperative-statement-1 and pops
/// it in a <c>finally</c>; a raise site inside imp-1 consults the top matching frame (via
/// <see cref="PerformFrameStack.RunTopFrame"/>) before the USE declaratives (GR17, "any USE declarative that would
/// normally match … is ignored"). The <see cref="Matcher"/> closure performs the tier-ordered WHEN selection
/// (§2023:14.9.49.4 GR3c-g) and runs the matching imp-2 (+ WHEN COMMON imp-4) as bounded pc-ranges, returning the
/// per-statement dispatch action the raise site consumes.
/// </summary>
[GeneratedCodeCallable]
public sealed class PerformFrame
{
    /// <summary>The parameterless constructor generated code calls.</summary>
    [GeneratedCodeCallable]
    public PerformFrame() { }

    /// <summary>The tier-ordered WHEN selector the emitted PERFORM installs. Given the raised exception-name (null for an exception
    /// object, which no exception-name of a WHEN phrase names and WHEN OTHER takes) and (for EC-I-O) the file-connector key, it returns the per-statement dispatch-result action,
    /// <see cref="DispatchResult.Normal"/> handled/continue, <see cref="DispatchResult.ResumeNext"/> RESUME AT NEXT STATEMENT, or a pc <c>&gt;= 0</c> (the last is
    /// unreachable from a WHEN body: RESUME AT procedure-name in a WHEN is bind-rejected, COBOL1610), or
    /// <see cref="DispatchResult.NoHandler"/> when neither a WHEN nor WHEN OTHER selects <c>(ec, file)</c>, the one
    /// "nothing selected" value of the protocol every selection path answers in (a handler that ran never answers it,
    /// <see cref="DispatchResult.RanAHandler"/>). <c>file</c> is null for a
    /// non-I-O condition. <c>fatal</c> is deliberately not a parameter: the fatal-vs-nonfatal split (GR20) is
    /// realized by each raise site's own throw idiom, not by the matcher.</summary>
    [GeneratedCodeCallable]
    public required Func<string? /*ec*/, string? /*file*/, int> Matcher { get; init; }

    /// <summary>GR21 transparency: set while this frame is the one whose handler bodies (imp-2..5) are running, so
    /// an exception condition raised inside a handler is not re-caught by this same PERFORM (nor by an outer frame
    /// whose imp-1 is suspended while this handler runs), see <see cref="PerformFrameStack.RunTopFrame"/>.</summary>
    public bool Handling { get; set; }

    /// <summary>The activation that pushed this frame (<see cref="ModuleStack.CurrentActivation"/> at the push),
    /// stamped by <see cref="PerformFrameStack.PushPerformFrame"/>, never by the emitted code. A WHEN phrase selects
    /// only a condition raised in its own activation: an exception status indicator "exists for each
    /// function, method, or program" (ISO §2023:14.6.13.1.1), and a condition reaches an activator only by propagation,
    /// which raises it "in the activating runtime element" (§2023:14.9.18.4 GR1b, §2023:14.6.13.1.3 GR6) at the activating
    /// statement (§2023:14.9.33.4 GR2a.2). <see cref="PerformFrameStack.RunTopFrame"/> stops at the first frame of
    /// another activation.</summary>
    internal long Activation { get; set; }
}
