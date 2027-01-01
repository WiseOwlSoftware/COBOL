// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using Xunit;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// ⛔ THE ONE FILE TEST HARNESS: open, seed, position, read and write a SEQUENTIAL, RELATIVE or
/// INDEXED file through a <c>FileRegistry</c> from a test, tear its pages, and (in the Unit project) ask the host
/// whether another run unit meets the store mutex. Nine test classes each wrote these helpers privately (and the tests
/// that followed them copied them again), so a change to the connector API or to the store-mutex shape took an edit per
/// copy and the copies could drift. A file test that needs one of them calls it here; a new helper of this job is written
/// here, never beside a test. A fourth organization is one new <see cref="FileOrg"/> arm in <c>Register</c>, and
/// <c>FileLockPostureDriftTests.EveryOrganisationsHandleAccessLiesInThatBand</c> is red until it is added.
///
/// <para><b>Three files, one class.</b> <c>tests/Directory.Build.props</c> links <c>tests/_shared</c> into every test project, so a
/// Conformance test that runs a compiled program over a file calls the same helpers as a Unit test. This file asks nothing of the
/// runtime but its public surface. <c>FileHarness.Registry.cs</c> beside it drives a <c>FileRegistry</c>, which is internal to the
/// runtime, so it is compiled where the runtime grants its internals (every project but Characterization). <c>MutexHeld</c>, the
/// probe of the region host, is <c>FileHarness.StoreMutex.cs</c> in the Unit project.</para>
///
/// <para><b>The file.</b> An 8-character record: the key in positions 1-4 (also the relative record number, so one
/// <see cref="Rec"/> serves every organization; a sequential file simply carries it as data) and a 4-character
/// payload. Dynamic access, except for a connector that OPENs EXTEND (<c>AccessFor</c>, §2023:14.9.27.3 SR2);
/// one prime key. A test with a different record layout (an alternate key, a wider record, a
/// LINE SEQUENTIAL file) registers its own file and may still use <see cref="Tmp"/>, <see cref="TryDelete"/> and
/// <see cref="Rec"/>.</para>
/// </summary>
public static partial class FileHarness
{
    /// <summary>The organizations that keep a store of keyed pages (RELATIVE and INDEXED): what a keyed-store test runs
    /// both of.</summary>
    public static readonly FileOrg[] KeyedOrgs = [FileOrg.Relative, FileOrg.Indexed];

    /// <summary>A fresh path under this test process's temporary root (<see cref="ScratchDirectory.Root"/>), unique per
    /// call (the file is not created). What <see cref="TryDelete"/> does not take — a file a test could not delete, the
    /// runtime's <c>.wolk-</c> lock directory a fault-injecting test leaves beside it for the next run unit to settle —
    /// goes with the root.</summary>
    public static string Tmp(string tag) => Path.Combine(ScratchDirectory.Root, $"file-{tag}-{Guid.NewGuid():N}.dat");

    /// <summary>Delete the physical file. ONE artifact per physical file (kb/Work PB802): a keyed file's §2023:9.1.6 fixed file
    /// attributes are the store header INSIDE it, so deleting the data file deletes them. A read-only file (a test that
    /// made it unwritable) goes too; a file that does not exist is no error; a refusal (a handle another process holds) is
    /// REPORTED, never swallowed (<see cref="HarnessLog.ReportLeft"/>). It never throws, so it can run in a
    /// <c>finally</c> without replacing the test's own failure.</summary>
    public static void TryDelete(string host)
    {
        try
        {
            var file = new FileInfo(host);
            if (!file.Exists) return;
            if (file.IsReadOnly) file.IsReadOnly = false;
            file.Delete();
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            if (File.Exists(host))
                HarnessLog.ReportLeft(host, e, "it goes with this test process's temporary root");
        }
    }

    /// <summary>The LOCK MODE a declaration of <paramref name="sharing"/> needs and no more: §2023:14.9.27.3 SR8 requires the
    /// LOCK MODE clause where the ALL phrase is specified in the SHARING clause (SHARING WITH ALL OTHER), and the other
    /// sharing modes need none.</summary>
    public static FileLockMode LockModeRequiredBy(FileSharing sharing) =>
        sharing == FileSharing.AllOther ? FileLockMode.Manual : FileLockMode.None;

    /// <summary>Record <paramref name="n"/>'s image: its key (also its relative record number) and a payload.</summary>
    public static string Rec(int n, string payload) => $"{n:0000}{payload}";

    /// <summary>Tear <paramref name="host"/>'s store: in every page that carries <paramref name="record"/>'s bytes the first of
    /// them is flipped, so the checksum over them (a page's, a slot's, or that of a record of the log) fails at the next read, and
    /// what needs them answers the permanent error '30' (§2023:9.1.13.6 GR1; 2.2.1.6 R3). Scans every page from the first: a record
    /// image is never in a meta page. With <paramref name="among"/> only those pages are torn. Returns the number of pages torn, and
    /// fails the test when it is none (the record was not found).
    /// <para>The newest changes of a relative file are in its log alone, which the OPEN needs: a test of a record's own damage calls
    /// <c>TearRecord</c>.</para></summary>
    public static int TearPagesCarrying(string host, ReadOnlySpan<byte> record, Func<uint, bool>? among = null)
    {
        const int PageSize = IoAreaSizing.InputOutputAreaBytes;
        byte[] file = File.ReadAllBytes(host);
        int torn = 0;
        for (int page = 0; page < file.Length / PageSize; page++)
        {
            int at = file.AsSpan(page * PageSize, PageSize).IndexOf(record);
            if (at < 0 || among?.Invoke((uint)page) == false) continue;
            file[page * PageSize + at] ^= 0xFF;
            torn++;
        }
        Assert.True(torn > 0, "the record was found");
        File.WriteAllBytes(host, file);
        return torn;
    }
}
