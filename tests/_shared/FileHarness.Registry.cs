// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>The half of <see cref="FileHarness"/> that drives a <see cref="FileRegistry"/>: declare, open, seed, position, read and write.
/// The registry is the runtime's own, so a test project compiles this file only where the runtime's <c>InternalsVisibleTo</c>
/// names it.</summary>
public static partial class FileHarness
{
    /// <summary>⛔ THE ACCESS MODE A CONNECTOR THAT OPENS IN <paramref name="mode"/> CAN DECLARE. §2023:14.9.27.3 SR2:
    /// <i>"The EXTEND phrase shall be specified only if the access mode of the file connector referenced by file-name-1 is
    /// sequential"</i>, and the compiler refuses the other declarations (COBOL2372), so a RELATIVE or INDEXED connector
    /// opened EXTEND in a test is a state no program reaches. Every other open mode is legal under every access mode, and
    /// DYNAMIC is the one that admits both statement forms, so it is what the harness declares when the OPEN does not force
    /// SEQUENTIAL. A theory that crosses open modes registers each connector with <c>access: AccessFor(mode)</c> and opens it
    /// through <see cref="Open"/>, which fails the test that disagrees.</summary>
    internal static FileAccessMode AccessFor(FileOpenMode mode) =>
        mode == FileOpenMode.Extend ? FileAccessMode.Sequential : FileAccessMode.Dynamic;

    /// <summary>The access mode <see cref="Register"/> declared for each connector it registered (the registry keeps the
    /// physical file a connector names, <see cref="FileRegistry.HostPathOf"/>, but not its access mode). Weak on the
    /// registry, so a test's registry takes its entries with it.</summary>
    private static readonly ConditionalWeakTable<FileRegistry, Dictionary<string, FileAccessMode>> Declared = new();

    /// <summary>Fail the test that would OPEN <paramref name="name"/> in <paramref name="mode"/> over a declaration no
    /// program makes: EXTEND over a connector <see cref="Register"/> declared with RANDOM or DYNAMIC access (§2023:14.9.27.3 SR2,
    /// <see cref="AccessFor"/>). A connector no <see cref="Register"/> call declared is not checked, so a test that
    /// registers one with the registry's own methods keeps its own declaration. <see cref="Open"/> and the unit tests'
    /// <c>OpenStatic</c> shorthand both call it; a call straight to <c>FileRegistry.OpenShared</c> or <c>reg.Open</c> on a
    /// connector <see cref="Register"/> declared does not, and is not checked.</summary>
    internal static void AssertDeclarationAdmits(FileRegistry reg, string name, FileOpenMode mode)
    {
        if (mode != FileOpenMode.Extend || !Declared.TryGetValue(reg, out var declarations)
            || !declarations.TryGetValue(name, out var access) || access == FileAccessMode.Sequential) return;
        Assert.Fail($"OPEN EXTEND over '{name}' declared with {access} access: §2023:14.9.27.3 SR2 allows EXTEND only "
            + "for sequential access, so this declaration is no program (FileHarness.AccessFor gives the declaration "
            + "an OPEN in this mode can make).");
    }

    /// <summary>OPEN <paramref name="name"/> in <paramref name="mode"/>, as <c>OPEN mode name</c> does for a connector
    /// <see cref="Register"/> declared, after <see cref="AssertDeclarationAdmits"/>. The connector must have been
    /// registered through <see cref="Register"/>.</summary>
    internal static void Open(FileRegistry reg, string name, FileOpenMode mode)
    {
        Assert.True(Declared.TryGetValue(reg, out var declarations) && declarations.ContainsKey(name),
            $"'{name}' was not registered through FileHarness.Register, so its declaration cannot be checked");
        AssertDeclarationAdmits(reg, name, mode);
        reg.Open(name, mode, reg.HostPathOf(name), assignDynamic: false, page: null);
    }

    /// <summary>Register <paramref name="name"/> over <paramref name="host"/> as the program declares it: dynamic access
    /// (or <paramref name="access"/>, which a connector opened EXTEND sets to <see cref="AccessFor"/>'s answer; a SEQUENTIAL
    /// file has only sequential access, so it ignores it), the sharing
    /// <paramref name="sharing"/> under <paramref name="lockMode"/> (no sharing clause at all when
    /// <paramref name="sharing"/> is null: the NO OTHER default). With <paramref name="alternateKey"/> an INDEXED file also
    /// has an alternate key WITH DUPLICATES over the payload (positions 5-8), so a record is two trees' entries. Every
    /// connector on one physical file declares the SAME attributes, because §2023:14.9.27.4 GR10 compares them at each
    /// OPEN. <paramref name="edition"/> is the ISO edition the declaring program was compiled for (the CLI's
    /// <c>--std</c>), which a connector reads for each behaviour that differs by edition (<c>DialectBehaviors</c>).</summary>
    internal static void Register(FileRegistry reg, string name, string host, FileOrg org,
        FileSharing? sharing = FileSharing.AllOther, FileLockMode lockMode = FileLockMode.Manual, bool optional = false,
        FileAccessMode access = FileAccessMode.Dynamic, bool alternateKey = false, int edition = 2023, int recordWidth = 8)
    {
        Assert.True(!alternateKey || org == FileOrg.Indexed, "only an INDEXED file has an alternate key");
        Declared.GetOrCreateValue(reg)[name] = org == FileOrg.Sequential ? FileAccessMode.Sequential : access;
        switch (org)
        {
            case FileOrg.Sequential:
                reg.Registration.Register(name, host, recordWidth, lineSequential: false, optional: optional, varyMin: -1, varyMax: -1,
                    edition: edition);
                break;
            case FileOrg.Relative:
                reg.Registration.RegisterRelative(name, host, recordWidth, optional: optional, accessMode: access,
                    relativeKeyDigits: 4, varyMin: -1, varyMax: -1, edition: edition);
                break;
            case FileOrg.Indexed:
                reg.Registration.RegisterIndexed(name, host, recordWidth, optional: optional, accessMode: access,
                    primeKey: [new(0, 4)], varyMin: -1, varyMax: -1, edition: edition);
                break;
            default:
                throw new ArgumentOutOfRangeException(nameof(org), org, "a new organization owes its arm here");
        }
        if (alternateKey) reg.Registration.AddAlternateKey(name, [new(4, 4)], duplicates: true);
        if (sharing is { } s) reg.Sharing.RegisterSharing(name, s, lockMode, multiple: false);
    }

    /// <summary>Make record <paramref name="n"/> the one the next statement names: a RELATIVE file's relative key; an
    /// INDEXED file's key is in the record image, so nothing to do.</summary>
    internal static void Position(FileRegistry reg, string name, FileOrg org, int n)
    {
        if (org == FileOrg.Relative) reg.SetRelativeKey(name, n);
    }

    internal static string Write(FileRegistry reg, string name, FileOrg org, int n, string payload)
    {
        Position(reg, name, org, n);
        return reg.WriteShared(name, TransferRecord.Undivided(Rec(n, payload)), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null);
    }

    internal static string Rewrite(FileRegistry reg, string name, FileOrg org, int n, string payload)
    {
        Position(reg, name, org, n);
        return reg.RewriteShared(name, TransferRecord.Undivided(Rec(n, payload)), -1, FileRecordLock.None, FileRetryKind.None, 0);
    }

    /// <summary>A DELETE RECORD of record <paramref name="n"/>: not for a SEQUENTIAL file (§2023:14.9.10.3 SR1).</summary>
    internal static string Delete(FileRegistry reg, string name, FileOrg org, int n)
    {
        Assert.True(org != FileOrg.Sequential, "§2023:14.9.10.3 SR1: DELETE RECORD is not for a file with sequential organization");
        Position(reg, name, org, n);
        return reg.DeleteShared(name, TransferRecord.Undivided(Rec(n, "    ")), FileRetryKind.None, 0);
    }

    /// <summary>A random READ of record <paramref name="n"/> by its key: a keyed organization's statement (a SEQUENTIAL
    /// file is read with <see cref="ReadNext"/>).</summary>
    internal static string Read(FileRegistry reg, string name, FileOrg org, int n, out string image,
        FileRecordLock phrase = FileRecordLock.None, bool ignoringLock = false, FileRetryKind retry = FileRetryKind.None,
        long amount = 0)
    {
        Assert.True(org != FileOrg.Sequential, "a keyed READ names a key, which a sequential file has none of");
        Position(reg, name, org, n);
        return reg.ReadKeyedShared(name, keyIndex: -1, TransferRecord.Undivided(Rec(n, "    ")), phrase, ignoringLock, retry, amount, out image);
    }

    /// <summary>READ NEXT (or READ PREVIOUS when <paramref name="previous"/>) on any organization: the record after the
    /// one the connector is positioned at.</summary>
    internal static string ReadNext(FileRegistry reg, string name, out string image, FileRecordLock phrase = FileRecordLock.None,
        bool ignoringLock = false, bool previous = false) =>
        reg.ReadShared(name, previous, phrase, advancingOnLock: false, ignoringLock, FileRetryKind.None, 0, out image);

    /// <summary>A file whose record <i>n</i> (1 to <paramref name="payloads"/>.Length) carries <c>payloads[n - 1]</c>,
    /// written by an OUTPUT connector with no sharing clause and CLOSEd (so committed). The file has the alternate key
    /// of <see cref="Register"/> when <paramref name="alternateKey"/>.</summary>
    public static void Seed(string host, FileOrg org, string[] payloads, bool alternateKey = false) =>
        Seed(host, org, [.. payloads.Select((payload, i) => (i + 1, payload))], alternateKey);

    /// <summary>A file whose records are exactly <paramref name="records"/> (key, payload), in that order: for a file whose
    /// keys are not 1 to n.</summary>
    public static void Seed(string host, FileOrg org, (int Key, string Payload)[] records, bool alternateKey = false)
    {
        var seed = new FileRegistry();
        Register(seed, "S", host, org, sharing: null, alternateKey: alternateKey);
        seed.Open("S", FileOpenMode.Output, host, assignDynamic: false, page: null);
        Assert.Equal("00", seed.Status("S"));
        foreach (var (key, payload) in records) Assert.Equal("00", Write(seed, "S", org, key, payload));
        seed.Close("S");
        Assert.Equal("00", seed.Status("S"));
    }

    /// <summary>Tear the record whose image is <paramref name="record"/> where a statement reads it, and nothing an OPEN needs: in an
    /// INDEXED file its pages, in a RELATIVE one its slot, into which the record is put first (<see cref="PutInSlots"/>). The number of
    /// pages torn.</summary>
    internal static int TearRecord(string host, FileOrg org, ReadOnlySpan<byte> record)
    {
        if (org != FileOrg.Relative) return TearPagesCarrying(host, record);
        var extents = PutInSlots(host);
        return TearPagesCarrying(host, record, page => extents.Any(extent => extent.First <= page && page < extent.End));
    }

    /// <summary>Have every record of the closed RELATIVE file <paramref name="host"/>, which has <see cref="Register"/>'s attributes, in its
    /// slot. A checkpoint writes the slots whose records of the log the checkpoint before it has proven
    /// (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.20). That one was the CLOSE's, so one more writes them all, and no OPEN needs
    /// their log any more. Returns the extents the slots are in.</summary>
    internal static List<PageRun> PutInSlots(string host)
    {
        var file = new RelativeConnector(host, 8, FileAccessMode.Dynamic, relativeKeyDigits: 4);
        Assert.Equal("00", file.Open(FileOpenMode.IO));
        var store = file.PagedStore!;
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        var slots = Assert.IsType<RecordSlots>(store.Current.Slots);
        Assert.Equal(0, slots.Changed);   // none waits for its slot
        var extents = new List<PageRun>();
        slots.Reach(extents.Add);
        Assert.Equal("00", file.Close());
        return extents;
    }

    /// <summary>A file of <paramref name="records"/> records, 1 to n, each payload "AAAA", CLOSEd.</summary>
    public static void SeedRecords(string host, FileOrg org, int records) =>
        Seed(host, org, [.. Enumerable.Repeat("AAAA", records)]);
}
