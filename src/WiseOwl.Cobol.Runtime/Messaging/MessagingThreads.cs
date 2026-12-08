// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Net.Sockets;

namespace WiseOwl.Cobol.Runtime.Messaging;

/// <summary>
/// ⛔ THE ONE START OF A THREAD THE TRANSPORT OWNS (docs/rearchitecture/DESIGN-message-control.md §5.5, kb/Work PB6789). Every accept loop, link pump and bell read blocks
/// on a socket, and none may wait on the thread pool: a run unit's own blocking work, or a host's, can hold every pool thread, and the pool adds one only about every half
/// second, so a SEND whose Hello waits for a pool thread to accept it waits for as many injections as threads were blocked ahead of it. Nor may their IO be the pool's:
/// the runtime completes an asynchronous socket operation on a pool thread (on Windows the IO poller queues each completion there). So these threads are dedicated,
/// they block in the socket's synchronous calls, and they are background threads that never hold a process open.
/// <para><b>⛔ THE ONE FAULT RULE OF THESE THREADS (kb/Work PB6887, PB6921).</b> A transport thread has no caller, and an exception that leaves it is the CLR's
/// unhandled-exception abort of the whole process (134 on Linux) however far the run unit has got. So each body catches every exception at the step that can throw it, and
/// it sorts what it caught through <see cref="Sort"/>, the rule's one home: the ways a socket's life ends are its normal end and stay quiet; anything else is a fault of this implementation,
/// and the body hands it to its transport's fault report (<see cref="ReportFault"/> unless a test replaces it) and recovers as it would from an end. <see cref="Start"/>
/// guards each body the same way, so an exception no step caught is reported, never an abort.</para>
/// </summary>
internal static class MessagingThreads
{
    /// <summary>Starts <paramref name="body"/> on a dedicated background thread named <paramref name="name"/>; an exception that leaves the body goes to <paramref name="fault"/>.</summary>
    internal static void Start(string name, Action body, Action<string, Exception> fault) =>
        new Thread(() =>
        {
            try { body(); }
            catch (Exception e) { fault(name, e); }
        }) { IsBackground = true, Name = name }.Start();

    /// <summary>Whether <paramref name="caught"/> is one of the ways a socket's life ends: the peer reset or the OS refused (<see cref="IOException"/>,
    /// <see cref="SocketException"/>), this side's close (<see cref="ObjectDisposedException"/>, <see cref="OperationCanceledException"/>), or a frame that does not decode
    /// (<see cref="InvalidDataException"/>; design 6 closes such a link). Every other exception is a fault (the type's remarks).</summary>
    private static bool IsStreamEnd(Exception caught) =>
        caught is IOException or SocketException or ObjectDisposedException or OperationCanceledException or InvalidDataException;

    /// <summary>⛔ THE FAULT RULE'S ONE HOME: what a transport thread's step, or a step of the run unit's messaging end, caught. A socket's end (<see cref="IsStreamEnd"/>)
    /// stays quiet; anything else goes to <paramref name="fault"/> with <paramref name="where"/>, the thread or step that caught it. Every catch-all of the messaging
    /// runtime calls this, so no site can drop the filter (kb/Work PB6887, PB6921).</summary>
    internal static void Sort(Exception caught, string where, Action<string, Exception> fault)
    {
        if (!IsStreamEnd(caught)) fault(where, caught);
    }

    /// <summary>The process's report of a transport fault: one line on standard error naming the thread or step and the whole exception, its stack included. A server
    /// started by a requestor has its standard error in its log (<c>WISEOWL_COBOL_MCS_LOG</c>, <see cref="ServerActivation"/>), so the log names the fault too.</summary>
    internal static void ReportFault(string where, Exception fault) =>
        Console.Error.WriteLine($"WiseOwl COBOL: messaging fault in {where}: {fault}");
}
