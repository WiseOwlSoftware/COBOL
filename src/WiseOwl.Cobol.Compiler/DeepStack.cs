// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.ExceptionServices;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Compiler;

/// <summary>
/// ⛔ A COMPILATION HAS A STACK OF ITS OWN. Every phase walks a tree by recursion, as deep as the source nests: an expression of 3,000 added terms is a tree 3,000 operators deep, an EVALUATE of
/// 1,500 WHEN phrases as many ELSE IFs. The caller's stack is the host's (1 MiB for the main thread of a Windows process), so on it a legal program would end the process. A compilation
/// (<see cref="CompilerDriver.Compile"/>) and a pass over a finished module called apart from one (<c>Closures.Convert</c>, <c>BodyDivision.Divide</c>) run here.
/// </summary>
internal static class DeepStack
{
    /// <summary>The stack of the work, reserved and committed as it is used.</summary>
    private const int StackBytes = 256 * 1024 * 1024;

    [ThreadStatic] private static bool s_here;

    /// <summary>What <paramref name="work"/> returns, run on a deep stack; an exception of it is thrown to the caller. Work that is on one already goes on there.</summary>
    public static T Run<T>(Func<T> work)
    {
        if (s_here) return work();
        T result = default!;
        ExceptionDispatchInfo? thrown = null;
        var timings = PhaseTimings.Current;
        var thread = new Thread(() =>
        {
            s_here = true;
            using var recorded = PhaseTimings.Continue(timings);   // a recording is the thread's
            try { result = work(); }
            catch (Exception exception) { thrown = ExceptionDispatchInfo.Capture(exception); }
        }, StackBytes);
        thread.Start();
        thread.Join();
        thrown?.Throw();
        return result;
    }
}
