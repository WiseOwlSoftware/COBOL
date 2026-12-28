// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>What ends a process without unwinding it (an interrupt from the terminal, a termination request, a terminal or session
/// that goes away, an exception no one handles) and what the process still owes then: a terminal in screen mode is given back
/// (<see cref="ScreenDevice.LeaveAll"/>), and the whole records of the open sequential files go out (<see cref="RecordWriter.ReleaseAll"/>).
/// Nothing else of a run unit's end runs, and the signal is left to its default action, so the process ends by the signal and its
/// parent sees that.</summary>
/// <remarks>.NET watches the keyboard's interrupts only (SIGINT and SIGQUIT). At SIGTERM and SIGHUP a process that registered nothing ends at once, with neither
/// <see cref="AppDomain.ProcessExit"/> nor the echo and line editing that <see cref="Console"/> takes from a Unix terminal while it reads keys or a
/// line; for a signal that is registered .NET gives them back before the default action. So whatever owes something at such
/// an end, a terminal that is read included, calls <see cref="Watch"/> when it begins to. A signal the process was started to
/// ignore (<c>nohup</c>) stays ignored, and nothing is given back.</remarks>
internal static class UnwoundlessEnds
{
    private static readonly Lock Watching = new();
    private static volatile PosixSignalRegistration[]? _registrations;

    /// <summary>Watch the ends from now on, once per process.</summary>
    public static void Watch()
    {
        if (_registrations is not null) return;
        lock (Watching)
        {
            if (_registrations is not null) return;
            var taken = new List<PosixSignalRegistration>();
            foreach (var signal in new[] { PosixSignal.SIGINT, PosixSignal.SIGTERM, PosixSignal.SIGHUP, PosixSignal.SIGQUIT })
                try { taken.Add(PosixSignalRegistration.Create(signal, static _ => SettleWhatIsOwed())); }
                catch (Exception e) when (e is PlatformNotSupportedException or IOException) { }   // a host without the signal
            AppDomain.CurrentDomain.UnhandledException += static (_, _) => SettleWhatIsOwed();
            _registrations = [.. taken];
        }
    }

    /// <summary>The terminal first: what the records report (<see cref="LostRecords"/>) is then text below the screen.</summary>
    private static void SettleWhatIsOwed()
    {
        ScreenDevice.LeaveAll();
        RecordWriter.ReleaseAll();
    }
}
