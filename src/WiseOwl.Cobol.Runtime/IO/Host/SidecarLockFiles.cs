// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The lock-file primitive of every host that has no open-file-description locks, macOS above all:
/// one lock file per holder, in a lock directory beside the physical file, published atomically and probed
/// without excluding any other prober. <see cref="SidecarColumnLockHost"/> (the §2023:9.1.15 file lock) and
/// <see cref="SidecarRegionLocks"/> (the §2023:9.1.16 record locks and the store mutex) are two POLICIES over this one
/// mechanism, so the rules that make it race-free are written here and nowhere else.
/// <para><b>The directory.</b> <c>.wolk-&lt;16 hex&gt;</c>, named by the SHA-256 of the physical file's name under the
/// host's case rule (<see cref="HostFile.PhysicalFileKey"/>), so two spellings of one file reach one directory and two
/// runtime versions find each other. It is created with the permissions of the physical file's directory
/// (<see cref="HostFile.CreateLockDirectory"/>) and its files carry the directory's read and write bits
/// (<see cref="HostFile.OpenLockHolder"/>), so a second user who may use the physical file's directory can publish into
/// it and read the first user's files.</para>
/// <para><b>A holder is a file whose lock is held.</b> The file is held open through a <see cref="FileStream"/> that
/// takes an exclusive advisory lock (<see cref="HostFile.OpenLockHolder"/>); a prober asks for a shared one
/// (<see cref="HostFile.ProbeLockFile"/>), refused exactly while the holder lives. The kernel drops the lock with the
/// descriptor, so a run unit that is killed holds nothing and its file reads <see cref="HostFile.LockFileState.Dead"/>.
/// No native call is made: <c>fcntl</c> is variadic, which Apple's arm64 ABI passes differently from a fixed signature,
/// and its open-file-description commands are private there.</para>
/// <para><b>Publication is atomic.</b> A holder creates and locks <c>pending-&lt;guid&gt;</c> and only then RENAMES it to
/// its final name (a rename keeps the open file description, hence the lock). A
/// tester reads only final names, so a file it can open freely is dead or being closed, never half-published, and it
/// deletes it, which keeps a crashed run unit's litter from growing. A pending file it can open freely it deletes too;
/// a publisher that loses that race publishes again.</para>
/// <para><b>Probing never excludes a prober</b>: holders are exclusive and probes are shared, so two
/// run units sweeping one dead file at the same instant both open it, and neither reads the other as a holder.
/// Exclusive probes would refuse a request '61' for a connector that does not exist.</para>
/// <para><b>Capability is measured, not assumed.</b> The lock .NET takes is advisory, absent on a network
/// file system and switched off by <c>DOTNET_SYSTEM_IO_DISABLEFILELOCKING</c>; and a file system can lose a file that is renamed
/// while it is open (the 9P mount of a Windows drive under WSL lists the new name and opens nothing by it until the file closes). So a
/// holder probes its file as a tester does, by its final name, and, if the probe is not refused, the host cannot hold the lock here and <see cref="Publish"/> answers
/// <see cref="RegionLockResult.Unavailable"/>, as it throws for a directory the process may not write. The caller maps both to
/// <see cref="RunUnitFileLock.Outcome.Unavailable"/> (or its region equivalent).</para>
/// <para><b>No name a prober reads is ever deleted in place</b> (<see cref="Retire"/>): where share modes are mandatory
/// (Windows), a file deleted while another handle has it open stays listed, DELETE-PENDING, and every open of it is
/// "access denied" (the very answer an unobservable holder gives) until the last handle closes. So a lock file there
/// is first renamed to <c>gone-&lt;guid&gt;</c>, a name no tester probes, and only then deleted: a tester that listed the
/// old name reads <see cref="HostFile.LockFileState.Gone"/>, and "access denied" stays a decisive answer
/// (<see cref="HostFile.ProbeLockFile"/>). A Unix file is gone the instant it is unlinked, so there it is deleted.</para>
/// <para><b>The CLOSE.</b> The holder's file loses its name before its descriptor closes (a <c>fork</c> for
/// <c>CALL "SYSTEM"</c> holds a copy of the description until its <c>exec</c>, and a name nobody can see cannot refuse a
/// successor for those milliseconds, the window <see cref="OfdRegionLocks.Release"/> closes on Linux), and the directory
/// goes with its last file, by the same rule as the files: <b>the lock directory is never deleted in place either</b>
/// (<see cref="RetireDirectory"/>). Where share modes are mandatory it passes through DELETE-PENDING under
/// its own name for as long as any other handle on it is open, and a publisher's <c>CreateNew</c> inside it and a tester's
/// listing of it are then "access denied": read as a directory this user may not write, so that a waiting hold would answer
/// <see cref="RunUnitFileLock.Outcome.Unavailable"/> and an OPEN a spurious '61'. So it is renamed away first.
/// <b>What it is not:</b> a lock on the file's inode, two spellings that reach one file through
/// a symbolic or hard link name two lock directories, the identity every table here uses
/// (<see cref="HostFile.PhysicalFileComparer"/>); and a program that takes no part in the protocol is not seen.</para>
/// </summary>
internal static class SidecarLockFiles
{
    /// <summary>A wire value: the lock directory is <c>.wolk-</c> + 16 hex digits of the SHA-256 of the physical
    /// file's name key, so two runtime versions find each other.</summary>
    private const string DirectoryPrefix = ".wolk-";

    /// <summary>A wire value: a holder's file before publication. A tester reaps one it can open freely.</summary>
    private const string PendingPrefix = "pending-";

    /// <summary>A wire value: a lock file renamed away before its deletion (<see cref="Retire"/>). No tester probes
    /// one; a tester that lists the whole directory deletes one a crash left behind. After <see cref="DirectoryPrefix"/> it
    /// also names a lock directory renamed away before its deletion (<see cref="RetireDirectory"/>).</summary>
    private const string RetiredPrefix = "gone-";

    /// <summary>How often a publication tries when a tester or a closing sibling removed what it was standing on, paced
    /// by <see cref="RetryPauseCeiling"/>. Exhausting them is a host that cannot be trusted, not a refusal.</summary>
    internal const int PublishAttempts = 12;

    /// <summary>The longest pause, in milliseconds, before retry number <paramref name="retry"/> (1 is the first retry)
    /// of a publication: the schedule is time, not a count of immediate tries. The first retry is
    /// immediate (<see cref="Thread.Yield"/>): a tester that reaped the pending file, or a sibling that retired the
    /// directory, is a race lost once. Every later retry sleeps a jittered span of up to twice the longest one before it,
    /// to a cap, because a lost race that repeats has not finished. On Linux a directory in the middle of its
    /// <c>rmdir</c> still answers <c>stat</c> and an empty listing while every creation inside it answers <c>ENOENT</c>
    /// (the kernel marks the inode dead, and the name stays resolvable until the remover, preempted under load, finishes
    /// unlinking it). Under load that lasts many milliseconds, so immediate tries, microseconds apart, can all fall
    /// inside the window. The ceilings sum to about
    /// 0.6 s: far past that window, and spent only when the race does not end.</summary>
    internal static int RetryPauseCeiling(int retry) => retry <= 1 ? 0 : Math.Min(1 << (retry - 1), 128);

    /// <summary>The lock directory of the physical file: beside it, named by the hash of its name key.</summary>
    internal static string LockDirectoryOf(string hostPath)
    {
        string full = Path.GetFullPath(hostPath);
        string parent = Path.GetDirectoryName(full) ?? throw new ArgumentException("A physical file has a directory.", nameof(hostPath));
        string key = HostFile.PhysicalFileKey(Path.GetFileName(full));
        byte[] digest = SHA256.HashData(Encoding.UTF8.GetBytes(key));
        return Path.Combine(parent, DirectoryPrefix + Convert.ToHexString(digest, 0, 8).ToLowerInvariant());
    }

    /// <summary>Is <paramref name="name"/> a holder that has not finished publishing?</summary>
    internal static bool IsPending(string name) => name.StartsWith(PendingPrefix, StringComparison.Ordinal);

    /// <summary>Is <paramref name="name"/> a lock file renamed away for deletion (<see cref="Retire"/>)?</summary>
    internal static bool IsRetired(string name) => name.StartsWith(RetiredPrefix, StringComparison.Ordinal);

    /// <summary>Create, lock, verify and name this holder's file. <paramref name="finalName"/> maps the publication's
    /// unique id to the file's published name. A lost race (a vanished directory or pending file) publishes again, paced
    /// by <see cref="RetryPauseCeiling"/> because a directory mid-<c>rmdir</c> refuses creation for milliseconds.
    /// Throws what a file operation throws for a directory the process may not write; the caller
    /// maps it.
    /// <para><b>The result tells the two ways to fail apart</b>, because a caller answers them
    /// differently and a bare null would cover both. <see cref="RegionLockResult.Ok"/>: published, in
    /// <paramref name="holder"/>. <see cref="RegionLockResult.Unavailable"/>: the host takes no lock here (a filesystem
    /// that does not hold the advisory lock, or no directory beside which to hold one), so it cannot see a holder either.
    /// <see cref="RegionLockResult.Held"/>: every one of the <see cref="PublishAttempts"/> tries lost its race, as when
    /// a closing sibling removed the lock directory, or a tester reaped the pending file, or held it as it was locked or
    /// renamed; a failure to publish and not a finding about the host, so the holders already published are there to be seen and a request
    /// one of them refuses is refused (<see cref="Sharing.SidecarColumnLockHost"/>, <see cref="SidecarRegionLocks.Hold"/>);
    /// the same vocabulary as <see cref="HandleColumnLockHost"/>'s publication loop. <paramref name="holder"/> is null
    /// unless <c>Ok</c>.</para></summary>
    internal static RegionLockResult Publish(string directory, Func<Guid, string> finalName, out LockFileHolder? holder)
    {
        holder = null;
        for (int attempt = 0; attempt < PublishAttempts; attempt++)
        {
            PauseBeforeRetry(attempt);
            try { HostFile.CreateLockDirectory(directory); }
            catch (DirectoryNotFoundException) when (!HostFile.ContainingDirectoryExists(directory))
            {
                return RegionLockResult.Unavailable;   // the physical file's own directory is not there: nothing beside it can be held (CreateLockDirectory)
            }
            if (RaceInjector.Value?.Invoke(attempt) == true) continue;   // a test's lost race (RaceInjector)
            var id = Guid.NewGuid();
            string pending = Path.Combine(directory, PendingPrefix + id.ToString("N"));
            FileStream? stream = null;
            try
            {
                stream = HostFile.OpenLockHolder(pending);
                string published = Path.Combine(directory, finalName(id));
                File.Move(pending, published);   // a pending file a tester reaped before it was locked is not there to rename: a lost race
                if (HostFile.ProbeLockFile(published) != HostFile.LockFileState.Live)
                {
                    // The host takes no lock here, or will not say, or does not reach the locked file by its new name. No tester
                    // deletes a file whose lock it meets, so its absence is not a lost race.
                    Abandon(stream, published);
                    RetireDirectory(directory);
                    return RegionLockResult.Unavailable;
                }
                holder = new LockFileHolder(stream, published, directory);
                return RegionLockResult.Ok;
            }
            catch (DirectoryNotFoundException) { Abandon(stream, pending); }   // a closing sibling removed the empty directory
            catch (FileNotFoundException) { Abandon(stream, pending); }        // a tester reaped the pending file
            catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { Abandon(stream, pending); }   // a tester held it as we locked or renamed it
        }
        return RegionLockResult.Held;   // every try lost its race: not a host that takes no lock (the remarks)
    }

    /// <summary>Make the log <paramref name="name"/> of the run unit's transaction in <paramref name="directory"/>, which is made if need be, and hold it. Its mode is its directory's, as a
    /// lock file's is, so that another user who may use the physical file can finish a COMMIT that this one left.
    /// <para>The host makes the file before it locks it, so another program can take the empty log for a dead owner's in between, and remove it. So the log is asked for by its name once it
    /// is held, as any other program asks: from the answer "live" on nobody takes it. Where a second handle on it is to be had, the host holds no lock here, a transaction that lives cannot
    /// be told from a dead one, and none begins.</para>
    /// Throws what a file operation throws where the directory cannot be made or written, and <see cref="IOException"/> in the last case.</summary>
    /// <param name="directory">The directory beside the physical file.</param>
    /// <param name="name">The log's name.</param>
    /// <param name="create">The medium's <see cref="HostFile.CreateHeldFile"/>.</param>
    internal static FileStream CreateHeldFile(string directory, string name, Func<string, FileStream> create)
    {
        string path = Path.Combine(directory, name);
        for (int attempt = 0; attempt < PublishAttempts; attempt++)
        {
            PauseBeforeRetry(attempt);
            HostFile.CreateLockDirectory(directory);
            FileStream log;
            try { log = create(path); }
            catch (IOException e) when (HostFaultClassifier.IsRemoved(e)) { continue; }   // a sibling's CLOSE removed the empty directory, or is removing it: then the name is there, and nothing can be made in it
            catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e) || HostFaultClassifier.IsExistsRefusal(e)) { continue; }   // another program has the empty log, and removes it
            if (!OperatingSystem.IsWindows()) HostFile.GiveTheDirectorysMode(log.SafeFileHandle, path);
            var state = HostFile.ProbeLockFile(path);
            if (state is HostFile.LockFileState.Live) return log;
            log.Dispose();
            if (state is HostFile.LockFileState.Gone) continue;
            Retire(path);
            RetireDirectory(directory);
            throw new IOException($"the host cannot hold a transaction's log in '{directory}' (DOC-A.1-75)");
        }
        throw new IOException($"every try to make a transaction's log in '{directory}' lost its race to another program");
    }

    /// <summary>The pause before try <paramref name="attempt"/> (0 is the first, which waits for nothing) of a publication, or of
    /// another step that loses its races to other programs.</summary>
    internal static void PauseBeforeRetry(int attempt)
    {
        if (attempt > 0) Pause(attempt);
    }

    /// <summary>The pause before retry <paramref name="retry"/> of <see cref="Publish"/>, on <see cref="RetryPauseCeiling"/>'s
    /// schedule and jittered, so two publications that lost to each other do not retry in step.</summary>
    private static void Pause(int retry)
    {
        if (PauseObserver.Value is { } observe) { observe(retry); return; }
        int ceiling = RetryPauseCeiling(retry);
        if (ceiling == 0) Thread.Yield();
        else Thread.Sleep(Random.Shared.Next(1, ceiling + 1));
    }

    /// <summary>Test seam: when set, the pause before retry N of <see cref="Publish"/> is reported (N, 1 for the first retry)
    /// instead of performed, so a test asserts that a publication that keeps losing its race waits, and on which retries,
    /// without timing a sleep (the precedent of <c>RetryDiscipline.PauseObserver</c>). An
    /// <see cref="AsyncLocal{T}"/>, so only the calling test's own flow observes.</summary>
    internal static readonly AsyncLocal<Action<int>?> PauseObserver = new();

    /// <summary>Test seam: when set, attempt N of <see cref="Publish"/> (0 for the first) is lost when the function answers
    /// true, as a sibling's removal of the directory loses it (nothing is published and the next attempt is paced), so a
    /// test drives the publication every try of which is lost without a host that holds a directory mid-<c>rmdir</c> on
    /// demand. An <see cref="AsyncLocal{T}"/>, as <see cref="PauseObserver"/> is: only the calling
    /// test's own flow loses attempts.</summary>
    internal static readonly AsyncLocal<Func<int, bool>?> RaceInjector = new();

    /// <summary>Probe the holder file <paramref name="path"/>, and delete it when its holder is dead. The returned state
    /// is what the caller acts on: <see cref="HostFile.LockFileState.Live"/> and <see cref="HostFile.LockFileState.Unobservable"/>
    /// are holders (or what might be one) that nobody may sweep; <see cref="HostFile.LockFileState.Dead"/> and
    /// <see cref="HostFile.LockFileState.Gone"/> are nobody.</summary>
    internal static HostFile.LockFileState Observe(string path)
    {
        var state = HostFile.ProbeLockFile(path);
        if (state == HostFile.LockFileState.Dead) Retire(path);   // a holder that was killed (or a publisher racing us, which publishes again)
        return state;
    }

    internal static void Abandon(FileStream? stream, string path)
    {
        stream?.Dispose();
        Retire(path);
    }

    /// <summary>Remove the lock file <paramref name="path"/> so that no prober ever meets it DELETE-PENDING (class
    /// remarks): where share modes are mandatory it is renamed to a retired name first, which keeps every open handle
    /// (a holder's own, a tester's probe) and takes the name out of every tester's reach, and the retired name is then
    /// deleted; elsewhere it is deleted. A file another tester retired first is simply gone. Returns whether this call took the
    /// name: a caller that asks again after it did would ask about whatever has the name by then.</summary>
    internal static bool Retire(string path)
    {
        if (!HostFile.ShareModesAreMandatory) return TryDelete(path);
        string retired = Path.Combine(Path.GetDirectoryName(path)!, RetiredPrefix + Guid.NewGuid().ToString("N"));
        try { File.Move(path, retired); }
        catch (IOException) { return false; }                    // gone already: another tester retired it, or the directory went
        catch (UnauthorizedAccessException) { return false; }    // not ours to rename: left for its owner's CLOSE
        TryDelete(retired);                                      // delete-pending while a handle lives, under a name nobody probes
        return true;
    }

    internal static bool TryDelete(string path)
    {
        try { File.Delete(path); }
        catch (IOException) { return false; }                    // held by a tester (Windows), or the directory is gone: the next tester reaps it
        catch (UnauthorizedAccessException) { return false; }    // not ours to delete: left for its owner's CLOSE
        return true;
    }

    /// <summary>Remove the empty lock directory <paramref name="directory"/> so that no publisher or tester ever meets
    /// it DELETE-PENDING (class remarks): where share modes are mandatory it is renamed to
    /// <c>.wolk-gone-&lt;number&gt;</c> first, a name no one enters, and the retired name is then deleted; elsewhere it is
    /// deleted, an unlink being atomic. A retired name in it is what a process that was killed between a rename and the deletion left, and a pending file whose lock
    /// nobody holds what one left that was killed as it published; both are deleted first. A
    /// directory with any other entry is another holder's and is left standing, and so is
    /// one the host will not rename (a holder published into it in the meantime, which the host refuses to move while the
    /// holder's file is open): the next holder's CLOSE removes it. A publisher that resolved the old name before the
    /// rename finds it gone and publishes again (<see cref="Publish"/>).</summary>
    internal static void RetireDirectory(string directory)
    {
        if (!HostFile.ShareModesAreMandatory)
        {
            if (!TryDeleteDirectory(directory) && RemovesWhatTheKilledLeft(directory)) TryDeleteDirectory(directory);
            return;
        }
        if (!RemovesWhatTheKilledLeft(directory)) return;
        string beside = Path.Combine(Path.GetDirectoryName(directory)!, DirectoryPrefix + RetiredPrefix);
        for (int number = 0; number < RetiredNames && Directory.Exists(directory); number++)   // gone: a sibling's CLOSE won
        {
            string retired = beside + number.ToString(CultureInfo.InvariantCulture);
            if (Directory.Exists(retired)) DeleteRetiredDirectory(retired);   // of a process that was killed here, or that is at it now
            try { Directory.Move(directory, retired); }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException) { continue; }   // the name is on its way out, or a holder is publishing into the directory
            DeleteRetiredDirectory(retired);
            while (++number < RetiredNames && Directory.Exists(beside + number.ToString(CultureInfo.InvariantCulture))) DeleteRetiredDirectory(beside + number.ToString(CultureInfo.InvariantCulture));
            return;
        }
    }

    /// <summary>How many names a lock directory that is on its way out can have. They are few, and the same for all, so what a process leaves that is killed between the rename and the deletion is met,
    /// and deleted, by the next one that removes a lock directory there, and nobody has to look for it. One that gets none of them leaves its directory to the next holder's CLOSE.</summary>
    private const int RetiredNames = 8;

    /// <summary>Delete a directory that has its retired name, which nobody enters. It can have something in it: a holder that was publishing made its file between the look
    /// at the directory and its new name, and publishes again under the old one. The host gives no new name to
    /// a directory in which a file is open, so what is there is nobody's. A name of any other kind stays, and the directory with it.</summary>
    private static void DeleteRetiredDirectory(string retired)
    {
        if (TryDeleteDirectory(retired)) return;
        try
        {
            foreach (string entry in Directory.EnumerateFileSystemEntries(retired))
            {
                string name = Path.GetFileName(entry);
                if (IsRetiredDirectory(name)) DeleteRetiredDirectory(entry);
                else if (IsRetired(name) || IsPending(name)) TryDelete(entry);
            }
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // gone meanwhile
        TryDeleteDirectory(retired);
    }

    private static bool IsRetiredDirectory(string name) => name.StartsWith(DirectoryPrefix + RetiredPrefix, StringComparison.Ordinal);

    /// <summary>Delete what killed processes left in <paramref name="directory"/>. False at the first entry that is somebody's: the directory stays, and is not read further, so
    /// a CLOSE beside many holders does not pay for each.</summary>
    private static bool RemovesWhatTheKilledLeft(string directory)
    {
        try
        {
            foreach (string entry in Directory.EnumerateFileSystemEntries(directory))
            {
                string name = Path.GetFileName(entry);
                if (IsRetiredDirectory(name))
                {
                    DeleteRetiredDirectory(entry);   // whoever retired it may be deleting it at this moment: nobody enters it, so it keeps nothing here
                    continue;
                }
                bool gone = IsRetired(name) ? TryDelete(entry)
                    : IsPending(name) && Observe(entry) is HostFile.LockFileState.Dead or HostFile.LockFileState.Gone;
                if (!gone) return false;
            }
            return true;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return false; }   // the directory is gone, or not this user's to list
    }

    private static bool TryDeleteDirectory(string directory)
    {
        try { Directory.Delete(directory); }
        catch (IOException) { return false; }                  // not empty: another holder's files, or a sibling's CLOSE won the race
        catch (UnauthorizedAccessException) { return false; }
        return true;
    }

    /// <summary>The published holder: closing it deletes the holder's file and, if it was the last, the directory.</summary>
    internal sealed class LockFileHolder(FileStream stream, string path, string directory) : IDisposable
    {
        private FileStream? _stream = stream;

        /// <summary>The file's current full path: <see cref="Rename"/> moves it.</summary>
        private string _path = path;

        /// <summary>The file's published name: what a tester skips when it asks for holders other than itself.</summary>
        internal string Name { get; private set; } = Path.GetFileName(path);

        /// <summary>Rename the holder's file in place, keeping its lock: a rename keeps the open file description,
        /// hence the lock, exactly as <see cref="Publish"/>'s own publication does, so a holder that is to be named a holder again and
        /// again (<see cref="SidecarRegionLocks"/>'s parked store mutex) costs one rename each way, not a publication and a
        /// retirement each time. False, the holder unchanged in name, when the host refused the rename or the file is gone (a
        /// tester retired it, or the directory went): the caller disposes the holder and publishes a new one.</summary>
        internal bool Rename(string newName)
        {
            if (_stream is null) return false;
            string target = Path.Combine(directory, newName);
            try { File.Move(_path, target); }
            catch (IOException) { return false; }
            catch (UnauthorizedAccessException) { return false; }
            (_path, Name) = (target, newName);
            return true;
        }

        public void Dispose()
        {
            if (_stream is not { } held) return;
            _stream = null;
            bool taken = Retire(_path);     // the name goes first: see the class remarks
            held.Dispose();
            if (!taken) Retire(_path);      // a name the host would not take from its holder goes once nothing holds it
            RetireDirectory(directory);
        }

        /// <summary>A death, for a witness: the descriptor closes as the
        /// operating environment closes a killed process's, so the lock goes and the name stays, for the next tester to find
        /// <see cref="HostFile.LockFileState.Dead"/> and sweep.</summary>
        internal void DropAsADeathDoes()
        {
            _stream?.Dispose();
            _stream = null;
        }
    }
}
