// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using System.Runtime.ExceptionServices;

namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>
/// A compilation has a stack of its own. Every phase walks a tree by recursion, as deep as the source nests: an expression of 3,000 added terms is a tree 3,000 operators deep, an EVALUATE of
/// 1,500 WHEN phrases as many ELSE IFs. The caller's stack is the host's (1 MiB for the main thread of a Windows process), so on it a legal program would end the process. A compilation
/// (<c>CompilerDriver.Compile</c>), a pass over a finished module called apart from one (<c>Closures.Convert</c>, <c>BodyDivision.Divide</c>) and the whole command (<c>Program.Main</c>)
/// run here.
/// <para>A host that has no memory left cannot let a stack grow, and the runtime then ends the process with the words "Stack overflow", which says nothing of memory and can be caught nowhere.
/// So the memory of the work is asked for first (<see cref="HostMemory.Require"/>) and the part of the stack that work of ordinary depth uses is committed before it starts
/// (<see cref="CommittedStackBytes"/>).</para>
/// </summary>
public static class DeepStack
{
    /// <summary>The stack of the work, reserved and committed as it is used.</summary>
    private const int StackBytes = 256 * 1024 * 1024;

    /// <summary>The part of the stack that is committed before the work starts: more than a compilation of ordinary depth uses.</summary>
    private const int CommittedStackBytes = 2 * 1024 * 1024;

    [ThreadStatic] private static bool s_here;

    /// <summary>What <paramref name="work"/> returns, run on a deep stack; an exception of it is thrown to the caller. Work that is on one already goes on there.</summary>
    public static T Run<T>(Func<T> work)
    {
        if (s_here) return work();
        HostMemory.Require();
        T result = default!;
        ExceptionDispatchInfo? thrown = null;
        var timings = PhaseTimings.Current;
        var thread = new Thread(() =>
        {
            s_here = true;
            using var recorded = PhaseTimings.Continue(timings);   // a recording is the thread's
            CommitStack();
            try { result = work(); }
            catch (Exception exception) { thrown = ExceptionDispatchInfo.Capture(exception); }
        }, StackBytes);
        thread.Start();
        thread.Join();
        thrown?.Throw();
        return result;
    }

    /// <summary>Commit the first part of this thread's stack: a stack allocation touches every page of it, and a page once touched stays the thread's.</summary>
    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void CommitStack()
    {
        Span<byte> touched = stackalloc byte[CommittedStackBytes];
        touched[0] = 0;
    }
}
