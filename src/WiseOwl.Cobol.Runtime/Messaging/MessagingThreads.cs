// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Messaging;

/// <summary>
/// ⛔ THE ONE START OF A THREAD THE TRANSPORT OWNS (docs/rearchitecture/DESIGN-message-control.md §5.5, kb/Work PB6789). Every accept loop, link pump and bell read blocks
/// on a socket, and none may wait on the thread pool: a run unit's own blocking work, or a host's, can hold every pool thread, and the pool adds one only about every half
/// second, so a SEND whose Hello waits for a pool thread to accept it waits for as many injections as threads were blocked ahead of it. Nor may their IO be the pool's:
/// the runtime completes an asynchronous socket operation on a pool thread (on Windows the IO poller queues each completion there). So these threads are dedicated,
/// they block in the socket's synchronous calls, and they are background threads that never hold a process open.
/// </summary>
internal static class MessagingThreads
{
    /// <summary>Starts <paramref name="body"/> on a dedicated background thread named <paramref name="name"/>.</summary>
    internal static void Start(string name, Action body) =>
        new Thread(() => body()) { IsBackground = true, Name = name }.Start();
}
