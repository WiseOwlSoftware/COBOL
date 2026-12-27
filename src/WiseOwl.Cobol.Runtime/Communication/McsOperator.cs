// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Mcs;

namespace WiseOwl.Cobol.Runtime.Communication;

/// <summary>
/// The operator's two actions on a message control system, the commands <c>cobol mcs status</c> and <c>cobol mcs reset</c>. Neither is a run unit's statement: each opens the
/// store for itself, takes the locks it needs and gives everything back before it answers.
/// <para>It is public because the runtime grants no <c>InternalsVisibleTo</c> to the command-line driver. It is that driver's ABI, not an API for a hand-written caller.</para>
/// </summary>
[EditorBrowsable(EditorBrowsableState.Never)]
public static class McsOperator
{
    /// <summary>What the MCS of <paramref name="directory"/> holds (null: the directory <c>WISEOWL_COBOL_MCS</c> names, else the current one). It reads the store in one hold of its
    /// mutex, waiting for a run unit's statement, changes nothing and rings no bell.</summary>
    /// <param name="directory">The MCS directory.</param>
    public static McsStatus Status(string? directory)
    {
        string root = McsDirectory.Resolve(directory).Path;
        DefinitionFile? definitions = null;
        string? definitionsProblem = null;
        try { definitions = DefinitionFile.Read(root); }
        catch (Exception e) when (MessageStore.IsUnusable(e)) { definitionsProblem = e.Message; }
        var status = new McsStatus
        {
            Directory = root,
            Definitions = definitionsProblem is not null ? McsDefinitionsState.Unusable : definitions is null ? McsDefinitionsState.Absent : McsDefinitionsState.Usable,
            DefinitionsProblem = definitionsProblem,
            Store = McsStoreState.Absent,
            LockHost = HostRegionLocks.HostOfThisProcess == HandleRegionLocks.Host ? "file handles" : "lock files",
        };
        try
        {
            using var stream = HostFile.OpenConnectorStore(StorePath(root), FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
            using var regions = HostRegionLocks.Open(stream.SafeFileHandle, stream.Name, writable: false);
            return HostRegionLocks.HoldStoreMutex(regions) == RegionLockResult.Ok
                ? Read(status, definitions, OpenTables(stream))
                : status with { Store = McsStoreState.LocksUnavailable };
        }
        catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { return status; }
        catch (Exception e) when (MessageStore.IsUnusable(e)) { return status with { Store = McsStoreState.Refused, StoreProblem = e.Message }; }
    }

    /// <summary>Empty the store of <paramref name="directory"/>'s MCS (null: as in <see cref="Status"/>) and delete the bells dead run units left. It takes the store's mutex and then
    /// the byte every open session holds shared, both exclusively and without waiting, so it refuses while a run unit has the MCS open, and a run unit that starts meanwhile waits
    /// for it. The store is recreated by the engine's creation, in the file it has, so an interrupted reset leaves the old store or the empty one. The devices' files are output already
    /// delivered and are left as they are.</summary>
    /// <param name="directory">The MCS directory.</param>
    public static McsResetResult Reset(string? directory)
    {
        var mcs = McsDirectory.Resolve(directory);
        McsResetResult Answer(McsResetOutcome outcome, int bells = 0, string? problem = null) => new(mcs.Path, outcome, bells, problem);
        try
        {
            using var stream = HostFile.OpenConnectorStore(StorePath(mcs.Path), FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite);
            using var regions = HostRegionLocks.Open(stream.SafeFileHandle, stream.Name, writable: true);
            foreach (long needed in new[] { HostRegionLocks.StoreMutexByte, HostRegionLocks.McsPresenceByte })
            {
                var held = regions.Hold(needed, exclusive: true, wait: false);
                if (held != RegionLockResult.Ok) return Answer(held == RegionLockResult.Held ? McsResetOutcome.InUse : McsResetOutcome.LocksUnavailable);
            }
            var bells = LeftoverBells(stream, mcs);   // read before the store that names them goes
            if (PagedFile.Create(Medium(stream), StoreKind.Message, coherent: true, KeyOrders.Ordinal, out var store, out _) != StoreStatus.Ok || store!.Close() != StoreStatus.Ok)
                return Answer(McsResetOutcome.Refused, problem: $"the host refused to write '{stream.Name}'");
            int deleted = bells.Count(DeleteBell);
            Sockets(mcs)?.RetireEmptyFolders();
            return Answer(McsResetOutcome.Reset, deleted);
        }
        catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { return Answer(McsResetOutcome.NoStore); }
        catch (Exception e) when (MessageStore.IsUnusable(e)) { return Answer(McsResetOutcome.Refused, problem: e.Message); }
    }

    private static string StorePath(string root) => Path.Combine(root, MessageStore.StoreFile);

    private static IPageMedium Medium(FileStream stream) => PageMediumObserver.Observe(new HandlePageMedium(stream.SafeFileHandle));

    /// <summary>The store's tables, read only: the adoption rule runs in memory and nothing is written. A file of no bytes is a store no statement has created yet, and has no
    /// tables. The caller holds the mutex.</summary>
    /// <exception cref="McsRefusalException">The file is no message store the engine can read.</exception>
    private static McsTables? OpenTables(FileStream stream)
    {
        if (RandomAccess.GetLength(stream.SafeFileHandle) == 0) return null;
        if (PagedFile.Open(Medium(stream), writable: false, coherent: true, KeyOrders.Ordinal, out var file, messageStore: true) != StoreStatus.Ok)
            throw new McsRefusalException($"'{stream.Name}' cannot be read as a message store");
        return new McsTables(new PagedTree(file!, KeyOrders.Ordinal, file!.Meta.PrimeRoot));
    }

    private static McsStatus Read(McsStatus status, DefinitionFile? definitions, McsTables? tables)
    {
        if (tables?.Meta is not { } meta) return status with { Store = McsStoreState.Unseeded };
        return status with
        {
            Store = McsStoreState.Seeded,
            Identity = Convert.ToHexStringLower(meta.Identity),
            DefinitionsHash = Convert.ToHexStringLower(meta.DefinitionsHash),
            DefinitionsMatch = definitions is not null && meta.DefinitionsHash.AsSpan().SequenceEqual(definitions.Hash),
            Endpoints = [.. tables.EndpointKeys().Select(key => EndpointOf(tables, key))],
            Devices = [.. tables.DeviceEnds().Select(row => new McsDeviceStatus(row.Device, row.End, LengthOf(McsStore.DeviceFile(status.Directory, row.Device))))],
            Waits = [.. tables.Waits().Select(wait => new McsWaitStatus(KindOf(wait.Kind), NameOf(wait.Path), wait.RunId, wait.Stamp, wait.BellPath, File.Exists(wait.BellPath)))],
            BackstopFires = meta.BackstopFires,
            BackstopFinds = meta.BackstopFinds,
            BellUnavailable = meta.BellUnavailable,
        };
    }

    /// <summary>The endpoint whose <c>Endpoints</c> row has the key <paramref name="key"/>: the table's tag, the kind, then the name, or a queue's levels each ended by 0x01.</summary>
    private static McsEndpointStatus EndpointOf(McsTables tables, byte[] key)
    {
        var kind = (EndpointKind)key[1];
        string[] path = Encoding.UTF8.GetString(key, 2, key.Length - 2).Split('\u0001', StringSplitOptions.RemoveEmptyEntries);
        ulong? messages = kind switch
        {
            EndpointKind.Queue => tables.CompleteMessages(path),
            EndpointKind.Destination => tables.OutboundCount(path[0]),
            _ => null,
        };
        return new McsEndpointStatus(KindOf(kind), NameOf(path), tables.Endpoint(kind, path)!.Enabled, messages);
    }

    private static string NameOf(string[] path) => string.Join('/', path);

    private static McsEndpointKind KindOf(EndpointKind kind) => kind switch
    {
        EndpointKind.Queue => McsEndpointKind.Queue,
        EndpointKind.Source => McsEndpointKind.Source,
        EndpointKind.Destination => McsEndpointKind.Destination,
        EndpointKind.Terminal => McsEndpointKind.Terminal,
        _ => throw new McsRefusalException($"the store holds an endpoint of the unknown kind {(byte)kind}"),
    };

    private static long? LengthOf(string path) => File.Exists(path) ? HostFile.LengthOf(path) : null;

    /// <summary>The bells no run unit listens on, since none has the MCS open: the ones the store's waiting RECEIVEs name, which may be another user's, and every one of this
    /// user's socket directory for the MCS. A row's path counts only when it is a bell's, <c>bell/&lt;its run id&gt;</c>, so a damaged store never names another file. A store
    /// that cannot be read, which a reset is there to replace, names none.</summary>
    private static HashSet<string> LeftoverBells(FileStream stream, McsDirectory mcs)
    {
        var bells = new HashSet<string>(StringComparer.Ordinal);
        try
        {
            foreach (var wait in OpenTables(stream)?.Waits() ?? [])
                if (Path.GetFileName(wait.BellPath) == wait.RunId && Path.GetFileName(Path.GetDirectoryName(wait.BellPath)) == MessageBell.Folder)
                    bells.Add(Path.GetFullPath(wait.BellPath));
        }
        catch (Exception e) when (MessageStore.IsUnusable(e)) { }
        try
        {
            if (Sockets(mcs) is { } sockets && Path.Combine(sockets.Path, MessageBell.Folder) is var folder && Directory.Exists(folder))
                bells.UnionWith(Directory.EnumerateFiles(folder).Select(Path.GetFullPath));
        }
        catch (Exception e) when (MessageStore.IsUnusable(e)) { }
        return bells;
    }

    /// <summary>This user's socket directory for <paramref name="mcs"/>, or null when there is none or it may not be used.</summary>
    private static McsSocketDirectory? Sockets(McsDirectory mcs)
    {
        try { return McsSocketDirectory.Find(mcs.Identity); }
        catch (McsSocketDirectoryRefusedException) { return null; }
    }

    /// <summary>Delete a bell's file; false when there is none or the host refuses, which leaves a file nobody listens on.</summary>
    private static bool DeleteBell(string bell)
    {
        if (!File.Exists(bell)) return false;
        McsSocketDirectory.DeleteQuietly(bell);
        return !File.Exists(bell);
    }
}
