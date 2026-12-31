// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>Host-filesystem probes shared by every file organization. <b>This is the one place the runtime
/// asks the operating environment about a physical FILE</b>, two questions, each asked once per OPEN by
/// <see cref="FileConnector.Open"/> and never by an organization body: <see cref="Probe"/> ("is it there, and
/// may this process observe it?", handed down to <c>OpenCore</c>; <c>DeleteFileStatement.Execute</c> takes the same
/// answer for §2023:14.9.10.4 GR14/GR16) and <see cref="PermitsWrite"/> ("may this process write it?", §2023:14.9.27.4
/// GR16 / §2023:9.1.13.6 GR6a). <c>File.Exists</c>,
/// <c>FileInfo.Exists</c> and <c>File.GetAttributes</c> are forbidden everywhere else under
/// <c>WiseOwl.Cobol.Runtime/IO</c>, because every hand-written probe is another chance to answer "absent" to a
/// question the operating environment refused to answer at all, and <see cref="PermitsWrite"/> may be called
/// only from <see cref="FileConnector"/>, because a capability asked inside one organization's arm is a
/// capability the other organizations do not ask.
/// <para>It is also the one place a host-path <b>stream</b> is opened: <see cref="OpenConnectorStream"/>,
/// <see cref="OpenConnectorWriteStream"/> and <see cref="OpenConnectorStore"/> (a connector's own long-lived
/// handles) and <see cref="OpenAuxiliary"/> (a short-lived handle the runtime
/// takes for its own bookkeeping over a path a connector of this run unit may already hold). The share mode is
/// derived here from the role, never spelled at a call site, because a call site that omits it inherits the
/// .NET constructor default and the default is wrong in both directions: <c>new FileStream(p, m, a)</c> is
/// <c>FileShare.Read</c> and <c>new FileStream(p, m)</c> is <c>FileShare.None</c>, so a bookkeeping read of a
/// file the connector holds open for WRITE is refused by the operating environment and the refusal escapes an
/// OPEN that §2023:9.1.15 and Table 19 had already allowed (<c>OPEN EXTEND</c> on a sharing-active
/// LINE SEQUENTIAL file would kill the run unit with an unhandled <c>IOException</c> naming "another process" that
/// is the program itself). Every other stream/content open under
/// <c>WiseOwl.Cobol.Runtime/IO</c> is forbidden for the same reason <c>File.Exists</c> is: the mistake is invisible in
/// review and costs a crash.</para>
/// <para>What it does not hold: the reading of a host failure (<see cref="HostFaultClassifier"/>: the errno and
/// HRESULT tables and the I-O status a DELETE FILE or WRITE answers for one), the size of a connector's input-output areas
/// (<see cref="IoAreaSizing"/>), the file vocabulary's enums (one file each) and the shared append stream
/// (<see cref="SharedAppendStream"/>). The lock-file and lock-directory primitives, the directory fsync and the sort work file stay
/// here: each asks the operating environment a question or opens a stream, which this type is the one home of.</para></summary>
internal static class HostFile
{
    /// <summary>The one answer to "do these two host paths name one physical file?", for the two
    /// tables keyed on the physical file, Table 19's arbitration state (<c>PhysicalFileTable</c>) and the keyed record
    /// stores (<c>StoreTable</c>), and every other comparison of two connectors' host paths. The paths are the
    /// absolute spellings <see cref="CobolFile.ResolveHostPath"/> produces, so <c>data.dat</c>, <c>./data.dat</c> and
    /// the full path are one key; this comparer adds the host file system's case rule: case-insensitive where the
    /// default file systems are (Windows, macOS), case-sensitive elsewhere, where <c>Cust.dat</c> and
    /// <c>cust.dat</c> are two files. A case-insensitive comparison of the verbatim ASSIGN text would instead make two
    /// spellings of one file two physical files (two record stores, no Table 19 conflict between them) and, on Linux,
    /// two files one.</summary>
    public static StringComparer PhysicalFileComparer { get; } =
        FileSystemFoldsCase ? StringComparer.OrdinalIgnoreCase : StringComparer.Ordinal;   // not a COBOL word: a host file path

    /// <summary>Does this host's DEFAULT file system treat two spellings that differ only in case as one file
    /// (Windows, macOS)? The one fact behind <see cref="PhysicalFileComparer"/> and <see cref="PhysicalFileKey"/>.</summary>
    private static bool FileSystemFoldsCase => OperatingSystem.IsWindows() || OperatingSystem.IsMacOS();

    /// <summary>The identity of <paramref name="name"/> (a file name, or any path) as a string that another process
    /// computes identically: equal for two spellings exactly when <see cref="PhysicalFileComparer"/> calls them equal.
    /// A comparer decides within one process; a name another run unit must derive from the same physical file (the
    /// lock directory <see cref="SidecarColumnLockHost"/> publishes beside it) needs the identity
    /// spelled, so the case rule is applied here and nowhere else.</summary>
    internal static string PhysicalFileKey(string name) => FileSystemFoldsCase ? name.ToUpperInvariant() : name;

    /// <summary>Which physical file <paramref name="handle"/> is open on (<see cref="PhysicalFileIdentity"/>), or
    /// null where the host cannot tell. A path names a physical file at the instant it is asked
    /// (<see cref="PhysicalFileComparer"/>); a handle keeps naming the one it was opened on, also once that file is removed or
    /// renamed away and another is made at its path outside the run unit, which a host that lets a file be unlinked under an
    /// open handle (Linux) permits whatever the handle's share mode.</summary>
    internal static PhysicalFileIdentity? IdentityOf(Microsoft.Win32.SafeHandles.SafeFileHandle handle) => HostFileIdentity.Of(handle);

    /// <summary>Which physical file <paramref name="hostPath"/> names now (<see cref="IdentityOf"/>), or null when it names none
    /// or the host cannot tell. It opens nothing another handle could refuse, or be refused by.</summary>
    internal static PhysicalFileIdentity? IdentityAt(string hostPath) => HostFileIdentity.At(hostPath);

    /// <summary>How many bytes the physical file <paramref name="hostPath"/> names holds. A name that is a symbolic link names the file
    /// at its end, where <see cref="FileInfo.Length"/> answers for the link itself: the length of its text on Linux and macOS, 0 on
    /// Windows. It takes no handle, so it is refused by no other handle and refuses none. Throws <see cref="FileNotFoundException"/>
    /// when the name, or the link, names no file.</summary>
    internal static long LengthOf(string hostPath)
    {
        FileSystemInfo named = new FileInfo(hostPath);
        if (named.LinkTarget is not null) named = named.ResolveLinkTarget(returnFinalTarget: true) ?? named;
        return ((FileInfo)named).Length;
    }

    /// <summary>Probe the physical file at <paramref name="hostPath"/>, distinguishing §2023:9.1.13.6 GR5's
    /// absent from §2023:14.9.27.4 GR3's present-but-unauthorized. Never throws for either of those two.
    /// <para>The probe is <c>File.GetAttributes</c> rather than <c>File.Exists</c> precisely because its
    /// failures carry the distinction: a missing file or directory raises
    /// <see cref="FileNotFoundException"/>/<see cref="DirectoryNotFoundException"/>, while a refused one raises
    /// <see cref="UnauthorizedAccessException"/>. <c>File.Exists</c> collapses both to <c>false</c>.</para>
    /// <para>A directory at the path answers <see cref="FilePresence.Absent"/>: §2023:9.1.6's fixed file attributes
    /// describe a <i>physical file</i>, and a directory of that name is not one, so "the physical file is not
    /// present" (§2023:9.1.13.6 GR5) is the true statement about it. That is also the answer <c>File.Exists</c>
    /// gives. DELETE FILE on a directory therefore answers §2023:14.9.10.4 GR14's '05', the successful completion for
    /// a file that is not there, and not a '37' ("insufficient authority"), which would be wrong.</para>
    /// <para>A symbolic link whose target does not exist (<see cref="MissingTarget"/>) names no present file either; an OPEN that creates the
    /// file creates the target (<see cref="CreatedAt"/>).</para>
    /// <para>A path the host will not accept as a file name at all, too long for it
    /// (<see cref="PathTooLongException"/>), or malformed (<see cref="ArgumentException"/>,
    /// <see cref="NotSupportedException"/>), likewise names no present file. That is a statement about the
    /// path, not an input-output failure, so it belongs with Absent rather than with '30'; it is also the
    /// reading the keyed store's meta-page read (<c>Store.MetaPage.Describes</c>) takes, and the answer
    /// <c>File.Exists</c> gives.</para>
    /// <para>Every other <see cref="IOException"/> propagates on purpose: §2023:9.1.13.6 GR1's '30' (<i>"A
    /// permanent error exists and no further information is available concerning the input-output
    /// operation"</i>) is mapped in exactly one place (<see cref="FileConnector.Open"/>'s catch) and a probe
    /// that swallowed it here would have to guess between '35' and '37' for a file it never reached.</para></summary>
    public static FilePresence Probe(string hostPath)
    {
        try
        {
            var attributes = File.GetAttributes(hostPath);
            return attributes.HasFlag(FileAttributes.Directory) || attributes.HasFlag(FileAttributes.ReparsePoint) && MissingTarget(hostPath) is not null
                ? FilePresence.Absent : FilePresence.Present;
        }
        catch (FileNotFoundException) { return FilePresence.Absent; }              // §2023:9.1.13.6 GR5
        catch (DirectoryNotFoundException) { return FilePresence.Absent; }         // §2023:9.1.13.6 GR5
        catch (UnauthorizedAccessException) { return FilePresence.Unauthorized; }  // §2023:14.9.27.4 GR3 / item 6 b)
        catch (PathTooLongException) { return FilePresence.Absent; }               // a path shape, not an I/O failure
        catch (ArgumentException) { return FilePresence.Absent; }                  // not a file name the host takes
        catch (NotSupportedException) { return FilePresence.Absent; }
    }

    /// <summary>The path of the file the symbolic link <paramref name="hostPath"/> names, at the end of its links, when there is none; null when the
    /// path is no link, or names a file or a directory. A loop of links is the host's <see cref="IOException"/>.</summary>
    private static string? MissingTarget(string hostPath) =>
        new FileInfo(hostPath) is { LinkTarget: not null } link && link.ResolveLinkTarget(returnFinalTarget: true) is { } target && !Path.Exists(target.FullName)
            ? target.FullName : null;

    /// <summary>The path a handle opened with <paramref name="mode"/> is taken at. A creation that refuses a FILE already there
    /// (<see cref="FileMode.CreateNew"/>) is made at the end of the links: the host takes the link itself for that file, though it names none.</summary>
    private static string CreatedAt(string hostPath, FileMode mode) =>
        mode == FileMode.CreateNew ? MissingTarget(hostPath) ?? hostPath : hostPath;

    /// <summary>Whether the operating environment permits write operations on the present physical file at
    /// <paramref name="hostPath"/>: the question §2023:14.9.27.4 GR16 and §2023:9.1.13.6 GR6a price at '37'.
    /// <para>The probe is a real write open, because nothing weaker answers the question the standard asks.
    /// A read-only ATTRIBUTE, a mode bit and a deny-write ACE are three different mechanisms with the same
    /// consequence, and a host may add a fourth; asking the host to hand over a writable handle asks about the
    /// consequence rather than about any one mechanism. <c>FileMode.Open</c> (never <c>Create</c>/<c>Truncate</c>)
    /// with no bytes written leaves the file byte-for-byte and timestamp-for-timestamp as it was, which
    /// §2023:14.9.27.4 GR25 requires of an OPEN that is about to be unsuccessful (<i>"If the execution of the OPEN
    /// statement is unsuccessful, the file is not affected"</i>) and which the successful path needs just as
    /// much: the probe closes before the organization's own stream opens. <c>FileShare.ReadWrite</c> is the
    /// most permissive request there is, so the probe itself never manufactures a sharing failure that the
    /// organization's own open would not have hit.</para>
    /// <para>Only <see cref="UnauthorizedAccessException"/> is an answer. Every other
    /// <see cref="IOException"/> propagates on purpose, exactly as <see cref="Probe"/>'s do: §2023:9.1.13.6 GR1's
    /// '30' (<i>"A permanent error exists and no further information is available concerning the input-output
    /// operation"</i>) is mapped in one place (<see cref="FileConnector.Open"/>'s catch) and a probe that
    /// swallowed a host refusal here would have to invent "writable" for a file it never reached. The sequential
    /// organization answers this way too, since its I-O/EXTEND streams are themselves write
    /// opens; the probe makes the keyed organizations answer the same way.</para></summary>
    public static bool PermitsWrite(string hostPath)
    {
        try
        {
            using var _ = HostStream.Open(hostPath, FileMode.Open, FileAccess.Write, FileShare.ReadWrite, bufferSize: 1, FileOptions.None);
            return true;
        }
        catch (UnauthorizedAccessException) { return false; }   // §2023:9.1.13.6 GR6a: '37'
    }

    /// <summary>The one host classification of a refusal as "a file is there already": did a handle opened
    /// <see cref="FileMode.CreateNew"/> fail because the path names a file? That is what an OPEN that decided on its presence probe to
    /// create the file meets when another run unit made it between the probe and the handle: the file is that run unit's, and the
    /// OPEN is made again from its start over the file that stands (<c>FileConnector.Open</c>). Windows reports
    /// <c>ERROR_FILE_EXISTS</c> (80) or <c>ERROR_ALREADY_EXISTS</c> (183) as the HRESULT <c>0x8007xxxx</c>; .NET on Unix surfaces
    /// <c>EEXIST</c> (<see cref="HostFaultClassifier.UnixAlreadyExists"/>) as the raw errno. The host's own words, as <see cref="HostFaultClassifier.IsSharingRefusal"/> reads
    /// them.
    /// <para>A file, never a directory: the presence probe answers Absent for a directory at the path
    /// (<see cref="Probe"/>), so a creating arm's <see cref="FileMode.CreateNew"/> handle can meet one, and Unix reports that as the
    /// same <c>EEXIST</c> a file made meanwhile gets, where Windows reports <c>UnauthorizedAccessException</c>. That refusal is
    /// <see cref="IsDirectoryInTheWay"/>'s, never a race to make the OPEN again for.</para></summary>
    internal static bool IsAlreadyExists(IOException refusal, string hostPath) => HostFaultClassifier.IsExistsRefusal(refusal) && !Directory.Exists(hostPath);

    /// <summary>Did a creating handle fail because a directory has the path's name (<see cref="IsAlreadyExists"/>'s other half)? Windows
    /// answers that with <see cref="UnauthorizedAccessException"/>, which the OPEN maps to §2023:14.9.27.4 GR3's '37'; Unix answers
    /// <c>EEXIST</c>, which this classifies so the OPEN reaches the same '37' on both hosts.</summary>
    internal static bool IsDirectoryInTheWay(IOException refusal, string hostPath) => HostFaultClassifier.IsExistsRefusal(refusal) && Directory.Exists(hostPath);

    /// <summary>Is the present physical file at <paramref name="hostPath"/> held open by a handle this call does
    /// not own: §2023:9.1.13.9 GR2's <i>"that physical file is currently open by another file connector"</i>, asked of
    /// the host for a connector that is not this run unit's?
    /// <para>Asked by REQUESTING exclusive access, because the delete itself cannot answer it on every host.
    /// Windows refuses to delete a file any handle holds without <c>FILE_SHARE_DELETE</c>, but a Unix unlink
    /// never consults open handles, so a DELETE FILE there would destroy a file another run unit is reading and
    /// report success. A <see cref="FileShare.None"/> request is refused by every outstanding handle on both
    /// (Windows' share modes; on a Unix an exclusive <c>flock</c>, or what stands for it (<see cref="LinuxHostHandle"/>), against the one every
    /// connector's own handle takes), and the refusal is classified by <see cref="HostFaultClassifier.IsSharingRefusal"/>. The
    /// request opens for READ with <see cref="FileMode.Open"/>, so it cannot create, truncate or change the file;
    /// a file this process may not READ is not refused here: insufficient authority is the delete's own
    /// question (§2023:14.9.10.4 GR16), answered by the delete.</para></summary>
    public static bool IsHeldByAnother(string hostPath)
    {
        try
        {
            using var _ = HostStream.Open(hostPath, FileMode.Open, FileAccess.Read, FileShare.None, bufferSize: 1, FileOptions.None);
            return false;
        }
        catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return true; }
        // Not a sharing question: an absent file is GR14's, a refused one GR16's, any other failure the delete's
        // own, each answered by the caller's presence probe or by the delete, never guessed here.
        catch (IOException) { return false; }
        catch (UnauthorizedAccessException) { return false; }
    }

    /// <summary><see cref="IsHeldByAnother"/> beside a column holder of the asker's own (<see cref="OpenColumnHolder"/>:
    /// a read handle that admits every reader and writer, which a <see cref="FileShare.None"/> request would meet as another's).
    /// A READ request that admits only readers, so it is refused by every outstanding handle that can
    /// WRITE or that refuses a reader, and admitted by the holder. What it does not see is a handle that only reads: one that
    /// refuses writers refuses the OPEN OUTPUT's own handle, before anything is truncated, and one that admits writers
    /// admitted the truncation itself; every connector of another run unit holds a column, which an OUTPUT row refuses
    /// (<see cref="Table19"/>). Answers as <see cref="IsHeldByAnother"/> does for everything that is not a sharing
    /// question.</summary>
    internal static bool IsWrittenOrExcludedByAnother(string hostPath)
    {
        try
        {
            using var _ = HostStream.Open(hostPath, FileMode.Open, FileAccess.Read, FileShare.Read, bufferSize: 1, FileOptions.None);
            return false;
        }
        catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return true; }
        catch (IOException) { return false; }
        catch (UnauthorizedAccessException) { return false; }
    }

    // ── The lock FILE of a holder (SidecarLockFiles) ─────────────────────────────────
    // A host whose lock is a file per holder asks the operating environment three things about a lock file, and asks
    // them here: create-and-hold one (OpenLockHolder), is its holder alive (ProbeLockFile), and make its directory
    // (CreateLockDirectory). The probe answers more than two states, because a two-valued answer would read
    // "I may not open it" as "nobody holds it".

    /// <summary>What a holder's lock file says about its holder, as <see cref="ProbeLockFile"/> reads it.</summary>
    internal enum LockFileState
    {
        /// <summary>A holder keeps the lock: the host refused the probe because the holder's own handle excludes it.</summary>
        Live,
        /// <summary>No handle holds the lock: the probe opened the file freely, so its holder was killed (or never
        /// finished publishing it). The caller may delete it.</summary>
        Dead,
        /// <summary>The holder is alive and holds nothing at this moment (<see cref="ToggleLockFile"/>): it conflicts with no request, and its file is
        /// not swept.</summary>
        Idle,
        /// <summary>The file is gone: its holder closed, or another tester swept it, since the caller listed it.</summary>
        Gone,
        /// <summary>This process cannot tell: the file belongs to a user who gave it no read access to this one, it is
        /// not a file, or the host failed for a reason that is not a sharing refusal. Neither free nor swept: a caller
        /// that cannot observe a holder cannot say there is none.</summary>
        Unobservable,
    }

    /// <summary>Create the lock file of one holder at <paramref name="lockFilePath"/> and hold it open: the other
    /// half of <see cref="ProbeLockFile"/>, for a host whose lock is a file per holder
    /// (<see cref="SidecarLockFiles"/>). It is a lock file, not a physical file: nothing a program
    /// reads or writes is ever in it.
    /// <para><see cref="FileMode.CreateNew"/>, so a name is one holder's for ever. A holder takes the exclusive lock
    /// and a tester asks for a shared one, so two testers never exclude each other: a tester that held the lock for its
    /// probe would make a dead file look live to the next tester, and that tester's OPEN would be refused '61' for no
    /// connector. .NET takes <c>LOCK_EX</c> for <see cref="FileShare.None"/> and
    /// <c>LOCK_SH</c> for every other value, so on Unix the holder asks for <see cref="FileShare.None"/>; Windows' share
    /// modes are mandatory and per-access, and there <see cref="FileShare.Delete"/> alone refuses every other read while
    /// letting the open file be renamed (publication renames it). A <see cref="ProbeLockFile"/> is therefore refused
    /// while this stream lives, and no holder's stream refuses another holder's tester. And its permissions are the lock directory's, not the creator's umask: the file is
    /// created with the mode the process's umask leaves (0600 under a umask of 077) which another user who may enter
    /// the directory cannot open, so its holder would read as unobservable to every tester of that user. A lock file
    /// holds no data; it is given the read and write bits of its directory, and always its owner's own: the holder probes
    /// its own file before publishing it, and a directory whose owner bits lack read (write and search only) would leave
    /// the holder blind to its own lock, read as a host that cannot hold one, and the OPEN granted with none.
    /// Throws what a <see cref="FileStream"/> throws; the caller maps it.</para></summary>
    internal static FileStream OpenLockHolder(string lockFilePath)
    {
        var stream = new FileStream(lockFilePath, FileMode.CreateNew, FileAccess.ReadWrite,
            ShareModesAreMandatory ? FileShare.Delete : FileShare.None, bufferSize: 1, FileOptions.None);
        if (!OperatingSystem.IsWindows()) GiveTheDirectorysMode(stream.SafeFileHandle, lockFilePath);
        return stream;
    }

    /// <summary>Give a new lock file the read and write bits of the directory it is in, and always its owner's own, whatever the process's umask left it
    /// (<see cref="OpenLockHolder"/>).</summary>
    [System.Runtime.Versioning.UnsupportedOSPlatform("windows")]
    internal static void GiveTheDirectorysMode(SafeFileHandle lockFile, string lockFilePath)
    {
        try
        {
            const UnixFileMode readWrite = UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.GroupRead
                | UnixFileMode.GroupWrite | UnixFileMode.OtherRead | UnixFileMode.OtherWrite;
            File.SetUnixFileMode(lockFile, (File.GetUnixFileMode(Path.GetDirectoryName(lockFilePath)!) & readWrite)
                | UnixFileMode.UserRead | UnixFileMode.UserWrite);
        }
        // A file system with no Unix modes (FAT, exFAT, an SMB share) refuses the change; its files carry the
        // mount's permissions for every user, which is the sharing the change exists to give. The lock itself is
        // unaffected, so the holder is kept: only the cross-user alignment is best effort.
        catch (UnauthorizedAccessException) { }
        catch (IOException) { }
    }

    /// <summary>Open the lock file of an entry mutex (<see cref="EntryMutex"/>) at <paramref name="path"/> for reading and writing, made when it is not
    /// there and <paramref name="create"/>; for reading alone (<paramref name="writable"/> false) where this process may not write it. Every endpoint opens
    /// the one file, so no share mode refuses another endpoint, and the handle holds no lock: on Unix it is made by <c>open(2)</c>, because .NET would take
    /// a <c>flock</c> on it. Windows refuses its removal while it is open. <paramref name="isPatient"/>: a file this process may not write is asked for again after a
    /// pause, because its maker gives it its mode a moment after it is made. Throws <see cref="FileNotFoundException"/> or
    /// <see cref="DirectoryNotFoundException"/> when a closing endpoint took the file or its directory away, and <see cref="IOException"/> when the name is a
    /// pipe's or a device's.</summary>
    internal static SafeFileHandle OpenMutexFile(string path, bool create, bool isPatient, out bool writable)
    {
        writable = true;
        if (OperatingSystem.IsWindows())
        {
            try { return File.OpenHandle(path, create ? FileMode.OpenOrCreate : FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite); }
            catch (UnauthorizedAccessException) when (File.Exists(path))
            {
                writable = false;
                return File.OpenHandle(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
            }
        }
        for (int attempt = 0; ; attempt++)
        {
            try { return OpenLockFile(path, writable: true); }
            catch (FileNotFoundException) when (create && attempt < SidecarLockFiles.PublishAttempts)
            {
                try
                {
                    using var made = File.OpenHandle(path, FileMode.CreateNew, FileAccess.Write, FileShare.ReadWrite);
                    GiveTheDirectorysMode(made, path);
                }
                catch (IOException e) when (HostFaultClassifier.IsExistsRefusal(e)) { }   // another endpoint made it
            }
            catch (UnauthorizedAccessException)
            {
                if (!isPatient || attempt >= 3) break;
                SidecarLockFiles.PauseBeforeRetry(attempt + 1);
            }
        }
        writable = false;
        return OpenLockFile(path, writable: false);
    }

    private static SafeFileHandle OpenLockFile(string path, bool writable)
    {
        var file = OpenWithoutALock(path, writable);
        if (file.Type == FileHandleType.RegularFile) return file;
        file.Dispose();
        throw new IOException($"'{path}' is no regular file: it carries no lock.");
    }

    /// <summary>The directory an entry mutex's lock file is in, opened to be locked: the turn of a host that locks whole files
    /// (<see cref="WholeFileLock"/>).</summary>
    internal static SafeFileHandle OpenMutexTurn(string directory) => OpenWithoutALock(directory, writable: false);

    /// <summary><c>open(2)</c> of a name that exists. No child process inherits the descriptor, and a pipe is not waited for.</summary>
    private static SafeFileHandle OpenWithoutALock(string path, bool writable)
    {
        const int O_RDWR = 2, ENOENT = 2, EPERM = 1, EACCES = 13, EROFS = 30;   // the same on every Unix
        int closeOnExec = OperatingSystem.IsLinux() ? 0x80000 : OperatingSystem.IsFreeBSD() ? 0x100000 : 0x1000000;
        int doNotWait = OperatingSystem.IsLinux() ? 0x800 : 0x4;
        int fd = LibC.Open(path, (writable ? O_RDWR : LibC.O_RDONLY) | closeOnExec | doNotWait);
        if (fd >= 0) return new SafeFileHandle(fd, ownsHandle: true);
        int errno = Marshal.GetLastPInvokeError();
        throw errno switch
        {
            ENOENT => new FileNotFoundException("The lock file is not there.", path),
            EPERM or EACCES or EROFS => new UnauthorizedAccessException($"'{path}' may not be opened by this process."),
            _ => new IOException($"'{path}' cannot be opened: errno {errno}.", errno),
        };
    }

    /// <summary>Is the holder of the lock file at <paramref name="lockFilePath"/> alive? Asked by requesting the file
    /// for READ under a share mode that admits every other reader and writer, which only a holder's
    /// <see cref="OpenLockHolder"/>'s exclusive share mode refuses, so the question never excludes another asker, and a file nobody holds
    /// is simply opened and closed. The four answers are <see cref="LockFileState"/>'s; only the sharing refusal is
    /// <see cref="LockFileState.Live"/> and only a free open is <see cref="LockFileState.Dead"/>.
    /// <para>"Access denied" is always an answer, asked once. Windows also answers it for a DELETE-PENDING file (deleted
    /// while another handle still has it open), which is a file about to be gone, not another user's, and no bound on
    /// asking again tells the two apart. So no name a prober reads
    /// is ever deleted in place: <see cref="SidecarLockFiles.Retire"/> renames it away first, and only the retired name,
    /// which nobody probes, can be delete-pending.</para></summary>
    internal static LockFileState ProbeLockFile(string lockFilePath)
    {
        try
        {
            // Unbuffered: ToggleLockFile reads one byte at a time.
            using var stream = new FileStream(lockFilePath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete, bufferSize: 0);
            // A holder's share mode refused the open above. A file that opened freely is dead, unless it is of the older kind whose life and hold are
            // byte ranges that the open does not meet.
            return OperatingSystem.IsWindows() ? ToggleLockFile.Read(stream) : LockFileState.Dead;
        }
        catch (FileNotFoundException) { return LockFileState.Gone; }
        catch (DirectoryNotFoundException) { return LockFileState.Gone; }
        catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return LockFileState.Live; }
        catch (IOException) { return LockFileState.Unobservable; }
        catch (UnauthorizedAccessException) { return LockFileState.Unobservable; }   // another user's file, or a directory
    }

    /// <summary>Whether the directory <paramref name="path"/> (a physical file, or a lock directory beside one) lives in is there.</summary>
    internal static bool ContainingDirectoryExists(string path) =>
        Path.GetDirectoryName(Path.GetFullPath(path)) is not { } parent || Directory.Exists(parent);

    /// <summary>Create the lock directory <paramref name="directory"/> beside a physical file, with the permissions of
    /// the directory the physical file is in: the first holder's umask (0755 at the default 022) would
    /// make a second user who may write the physical file's directory unable to publish into the lock directory, and
    /// that user's OPEN would be granted where §2023:9.1.15 GR2 requires the refusal. Only the creator applies the mode, and
    /// only to a directory it created; a directory that exists is the first holder's and is left as it is. Windows has
    /// no such mode.
    /// <para><c>EEXIST</c> from the creation is the closing-sibling race, not a host failure, unless a file holds the
    /// name (<see cref="IsClosingSiblingRace"/>). The last holder's CLOSE removes the empty directory
    /// (<see cref="SidecarLockFiles.RetireDirectory"/>), and an <c>rmdir</c> can land between .NET's <c>mkdir</c>,
    /// answered <c>EEXIST</c> because a sibling had just made the directory, and .NET's own check that the name is a
    /// directory: .NET then throws the <c>EEXIST</c> as an <see cref="IOException"/>, which every caller would read as a lock
    /// directory the host cannot hold, so that a waiting region hold would answer <see cref="RegionLockResult.Unavailable"/> and
    /// the store mutex would go untaken. So here it returns, as .NET itself
    /// answers the same race on Windows, which fails an existing name only when a file is there: with nothing left at the
    /// name, the publication that follows meets the missing directory and publishes again
    /// (<see cref="SidecarLockFiles.Publish"/>); with a directory there again (a sibling's next publication made it after
    /// the CLOSE), it is another holder's, as at the first probe above.</para>
    /// <para>Never the physical file's own directory: a <paramref name="directory"/> whose parent is not there
    /// (<see cref="ContainingDirectoryExists"/>) throws <see cref="DirectoryNotFoundException"/>, which the publication answers with no
    /// holder, nothing beside the file being there to hold (<see cref="SidecarLockFiles.Publish"/>).</para></summary>
    internal static void CreateLockDirectory(string directory)
    {
        // Never the physical file's own directory: the lock directory lives beside the file, and
        // Directory.CreateDirectory makes every missing parent, so a lock taken for a file whose directory was removed outside the
        // run unit would make that directory again, and the OPEN that should answer '30' (§2023:9.1.13.6 GR1) would create the file in it.
        if (!ContainingDirectoryExists(directory))
            throw new DirectoryNotFoundException($"the directory of the lock directory '{directory}' is not there");
        if (OperatingSystem.IsWindows()) { Directory.CreateDirectory(directory); return; }
        // Exists: another holder's. A file at the name falls through to the creation, whose EEXIST stands (below): the
        // host refusing the lock directory, which no pause outwaits (Publish paces a race that repeats).
        try { if ((File.GetAttributes(directory) & FileAttributes.Directory) != 0) return; }
        catch (FileNotFoundException) { }
        catch (DirectoryNotFoundException) { }
        try { Directory.CreateDirectory(directory); }
        catch (IOException e) when (IsClosingSiblingRace(e, directory)) { return; }
        try
        {
            const UnixFileMode shared = UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.UserExecute
                | UnixFileMode.GroupRead | UnixFileMode.GroupWrite | UnixFileMode.GroupExecute
                | UnixFileMode.OtherRead | UnixFileMode.OtherWrite | UnixFileMode.OtherExecute | UnixFileMode.StickyBit;
            File.SetUnixFileMode(directory, File.GetUnixFileMode(Path.GetDirectoryName(directory)!) & shared);
        }
        catch (UnauthorizedAccessException) { }   // not ours to chmod (a sibling created it a moment ago): its mode stands
        catch (IOException) { }                   // the directory is gone again: the publisher's retry creates it
    }

    /// <summary>Is <paramref name="failure"/>, thrown by a Unix <see cref="Directory.CreateDirectory(string)"/> of
    /// <paramref name="directory"/>, the closing-sibling race (<see cref="CreateLockDirectory"/>)? It is
    /// when the failure is <c>EEXIST</c> and no file holds the name now: the name is empty (a sibling's CLOSE removed the
    /// directory .NET's <c>mkdir</c> met) or a directory again (a sibling's next publication made it after that CLOSE).
    /// Both arms are the race, and .NET on Windows answers both as success; only a file at the name, or a name the host
    /// will not describe, is the host refusing the lock directory, and the <c>EEXIST</c> stands.</summary>
    internal static bool IsClosingSiblingRace(IOException failure, string directory)
    {
        if (failure.HResult != HostFaultClassifier.UnixAlreadyExists) return false;
        try { return (File.GetAttributes(directory) & FileAttributes.Directory) != 0; }   // made again: another holder's
        catch (FileNotFoundException) { return true; }                                     // removed: publish creates it again
        catch (DirectoryNotFoundException) { return true; }
        catch (IOException) { return false; }
        catch (UnauthorizedAccessException) { return false; }
    }

    /// <summary>Are this host's share modes mandatory and per-access: a handle opened with <see cref="FileShare.Read"/>
    /// refuses an outside writer, and one opened <see cref="FileShare.None"/> refuses every other handle? That is
    /// Windows; every other host reaches <see cref="FileShare"/> through .NET's advisory <c>flock</c>, which has two
    /// states. The platform question is asked here, once, and it is
    /// pinned by measurement: <c>FileLockPostureDriftTests.TheHostsShareModeSemanticsAreTheDocumentedOnes</c> asserts
    /// <c>OperatingSystem.IsWindows == HostCapability.Sharing.SeparatesReadersFromWriters</c> against real handles,
    /// so if a host moves the gate goes red rather than this line being trusted.</summary>
    public static bool ShareModesAreMandatory => OperatingSystem.IsWindows();

    /// <summary>Would a handle carrying <paramref name="share"/> admit a handle of this run unit (or of any
    /// other) writing to the same physical file? Only <c>SHARING WITH ALL OTHER</c> does (§2023:9.1.15 GR3). The
    /// sequential organization's question about another writer, and only that one; four places ask it:
    /// <see cref="OpenConnectorWriteStream"/> (true: the <see cref="SharedAppendStream"/>, which lands each
    /// release at the physical end as it stands at that moment, §2023:14.9.51.4 GR19; false: the plain
    /// append of the only writable handle there is), <c>SequentialConnector.ReleaseRecord</c>'s ordinal (counted
    /// off the medium rather than minted), the <c>OPEN EXTEND</c> that seeds the mint only when it
    /// is false, and <c>SequentialConnector.EnsureReaderCoherent</c> (a reader re-anchors at every frame when
    /// another run unit's writer may exist).
    /// <para>It does not decide the RELEASE. <c>SequentialConnector.ReleaseRecord</c>'s
    /// flush asks <see cref="AdmitsAnotherRunUnit"/>: §2023:14.9.51.4 GR12 releases the record to the operating
    /// environment at the WRITE, and §2023:9.1.15 GR2 admits an INPUT connector beside a <c>SHARING WITH READ ONLY</c>
    /// writer, so that writer flushes every record too; only <c>SHARING WITH NO OTHER</c> keeps the buffered
    /// load.</para>
    /// <para>A bit test rather than <c>HasFlag</c>: <c>SequentialConnector.ReleaseRecord</c> asks this once per
    /// released record, which is the sequential WRITE path.</para></summary>
    public static bool AdmitsAnotherWriter(FileShare share) => (share & FileShare.Write) != 0;

    /// <summary>Would a handle carrying <paramref name="share"/> admit any other run unit's connector (reader or
    /// writer) to the same physical file? Every sharing mode but <c>SHARING WITH NO OTHER</c> does (§2023:9.1.15 GR1),
    /// <i>"The sharing with no other mode specifies exclusive access to a physical file"</i>). The predicate an engine
    /// that writes the file at every statement needs:
    /// such a writer must serialize against the INPUT reader that §2023:9.1.15 GR2 admits beside a
    /// <c>SHARING WITH READ ONLY</c> writer, or the reader meets a half-written path. Two places ask it:
    /// <c>KeyedConnector.TakeFileLock</c> (the keyed store engine's coherence, its statements under the store mutex)
    /// and <c>SequentialConnector.ReleaseRecord</c>'s flush (§2023:14.9.51.4 GR12: that same INPUT reader must find in
    /// the physical file every record a WRITE answered '00' for). It does not replace
    /// <see cref="AdmitsAnotherWriter"/>, which the sequential organization still asks for what another writer may
    /// do: its append stream, its ordinal and its reader's re-anchoring.</summary>
    public static bool AdmitsAnotherRunUnit(FileShare share) => share != FileShare.None;

    // ── The third question: what may OTHER handles do while this one is open? ───────────────────────────────

    /// <summary>A file connector's own long-lived READ or READ-WRITE stream on its physical file.
    /// <paramref name="share"/> is <see cref="FileConnector.HostShare"/>: the ISO §2023:9.1.15 <b>file lock</b>,
    /// derived once by <see cref="FileLockPosture"/> from the connector's arbitrated sharing mode and the set of
    /// connectors Table 19 has already admitted on the physical file, and handed down by the registry
    /// immediately before the OPEN body runs.
    /// <para>The posture is not decided here, and not at a call site. It is not a
    /// <c>sharedConnector ? ReadWrite : Read</c> ternary (one boolean standing for "this SELECT wrote a SHARING
    /// or LOCK MODE clause") which would answer §2023:9.1.15 backwards in both directions: a
    /// <c>SHARING WITH NO OTHER</c> connector, the one the standard calls <i>exclusive</i>, would get the most
    /// permissive handle, and two clause-less connectors Table 19 permits to share one file would be refused by the
    /// host and answer '30'. <see cref="FileLockPosture"/> is where the rule lives; this
    /// role only spends it.</para>
    /// <para>The handle holds no buffer of its own, in any posture. The sequential
    /// connector above it keeps one buffer, its <see cref="StreamReader"/>'s, which holds the connector's
    /// input-output areas (<see cref="IoAreaSizing.InputOutputAreaBytes"/>), and invalidates it when a sibling releases a
    /// record (<c>SequentialConnector.EnsureReaderCoherent</c>), but it can only discard the buffer it owns: a
    /// second, lower buffer keeps the superseded bytes and hands them straight back, because
    /// <see cref="FileStream.Seek"/> reuses its read buffer whenever the target offset falls inside it. That is
    /// measured: with the invalidation in place and this handle still 4096-byte buffered, a sibling's REWRITE
    /// stays invisible. §2023:14.9.30.4 GR21c selects <i>"the first existing record in the physical file"</i>;
    /// one managed buffer between the connector and the file is the most that leaves true. A handle that is
    /// unbuffered only where the posture admits another writer and 4096-byte buffered elsewhere would put the
    /// connector's area in the handle in one posture and in the reader in the other, so RESERVE integer-1 would have no
    /// one place to size (§2023:12.4.5.14.3 GR1); the areas are always the reader's.</para></summary>
    public static FileStream OpenConnectorStream(string hostPath, FileMode mode, FileAccess access,
        FileShare share, FileOptions options = FileOptions.None) =>
        HostStream.Open(CreatedAt(hostPath, mode), mode, access, share, bufferSize: 1, options);

    /// <summary>A RELATIVE or INDEXED connector's own long-lived handle: its §2023:9.1.15 file lock, the handle the keyed
    /// store engine's pages travel through (<c>Store.RunUnitPageMedium</c>), and the handle its
    /// cross-run-unit store mutex and record locks are held by. Unbuffered, like the sequential read
    /// handle (<see cref="OpenConnectorStream"/>): every page read and write is positional, one page per call
    /// (<c>Store.HandlePageMedium</c>), into the run unit's page cache, whose floor is the connector's input-output
    /// areas (sized by <see cref="IoAreaSizing.InputOutputAreaBuffer"/>, §2023:12.4.5.14.3 GR1),
    /// because a statement that may meet another run unit's writer reads pages that run unit has rewritten,
    /// and a stream buffer would hand back the superseded bytes.
    /// <paramref name="share"/> is <see cref="FileConnector.HostShare"/>, the posture <see cref="FileLockPosture"/>
    /// derived.</summary>
    public static FileStream OpenConnectorStore(string hostPath, FileMode mode, FileAccess access, FileShare share) =>
        HostStream.Open(CreatedAt(hostPath, mode), mode, access, share, bufferSize: 1, FileOptions.None);

    /// <summary>The handle a Table 19 COLUMN is published through where the host's locks belong to a handle and the
    /// file lock is its share mode (<see cref="HandleColumnLockHost"/>): a READ handle that admits every
    /// other reader and writer, held for the life of the OPEN, so it adds nothing to what the connector's own handle
    /// refuses, and is itself refused by exactly one posture, <see cref="FileShare.None"/>, which is §2023:9.1.15 GR1's
    /// exclusive access (a connector that holds it takes no column). Throws what <see cref="File.OpenHandle(string, FileMode,
    /// FileAccess, FileShare, FileOptions, long)"/> throws; the caller maps it.</summary>
    internal static Microsoft.Win32.SafeHandles.SafeFileHandle OpenColumnHolder(string hostPath) =>
        File.OpenHandle(hostPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite, FileOptions.None);

    /// <summary>A SHORT-LIVED stream the runtime opens for its own bookkeeping over a host path: the write-base
    /// measurement of a shared <c>OPEN EXTEND</c>, the §2023:14.9.27.4 GR10 store-header read, the varying framing's
    /// parse check. Every one of them runs before the connector's own handle for that OPEN exists, which is the
    /// property that lets this role be permissive without weakening anything: it is never the handle a COBOL
    /// statement is served through, and it never stands in for a §2023:9.1.15 file lock.
    /// <para>A keyed store's page I-O is not on this list: it travels through the connector's own long-lived
    /// <see cref="OpenConnectorStore"/> handle, which the RELATIVE and INDEXED organizations hold for the life of the
    /// OPEN and which carries their file lock.</para>
    /// It is <b>always</b> <see cref="FileShare.ReadWrite"/>, and the reason is not permissiveness for
    /// its own sake: the path may already be held open by a file connector of this run unit, and a handle's
    /// share mode has to admit the access every outstanding handle already holds or the operating environment
    /// refuses it. A refusal here is a failure the COBOL statement never asked for, §2023:9.1.15 and §2023:14.9.27.4
    /// Table 19 had already allowed the open, and the standard's only outcomes for an OPEN are an I-O status
    /// (§2023:14.9.27.4 GR25 / §2023:9.1.13.6), so it must never be manufactured by the runtime's own second handle.
    /// <see cref="FileOptions.SequentialScan"/> because every one of these is a single
    /// forward pass over the whole file.</summary>
    public static FileStream OpenAuxiliary(string hostPath, FileMode mode, FileAccess access) =>
        HostStream.Open(CreatedAt(hostPath, mode), mode, access, FileShare.ReadWrite, 4096, FileOptions.SequentialScan);

    /// <summary>The sixth role: a transient file of a sequential file's transaction journal in the file's lock directory,
    /// the record <c>txn-&lt;id&gt;.journal</c> and the
    /// before file <c>txn-&lt;id&gt;.before</c>. It is not a physical file: no file connector names it and nothing a program reads
    /// is in it. Its share mode admits every other reader, writer and deleter, because the record of a live transaction is
    /// read by every other run unit's lock test and entry step (its holdings, its decision) while its owner appends to it, and
    /// a retirement renames or deletes it while a tester may still hold it (<see cref="SidecarLockFiles.Retire"/>).
    /// Unbuffered (<c>bufferSize: 1</c>): every append is handed to the operating environment at once, so the sync that
    /// follows it (<see cref="FileStream.Flush(bool)"/>) is the journal's write-ahead point.</summary>
    internal static FileStream OpenTransient(string path, FileMode mode, FileAccess access) =>
        HostStream.Open(path, mode, access, FileShare.ReadWrite | FileShare.Delete, bufferSize: 1, FileOptions.None);

    /// <summary>What a transaction's log refuses to every other handle: any of them where share modes are mandatory, with the deletion admitted so that its holder can rename it away
    /// (<see cref="SidecarLockFiles.Retire"/>); elsewhere <see cref="FileShare.None"/> is the exclusive lock.</summary>
    internal static FileShare TransactionLogShare => ShareModesAreMandatory ? FileShare.Delete : FileShare.None;

    /// <summary>Make the log of a transaction (<see cref="TransactionLog"/>) and hold it: no other handle on it can be had while the stream is open, which is how every other program knows
    /// that the owner lives (<see cref="TakeTransactionLog"/>). Unbuffered.</summary>
    internal static FileStream CreateTransactionLog(string path) =>
        HostStream.Open(path, FileMode.CreateNew, FileAccess.ReadWrite, TransactionLogShare, bufferSize: 1, FileOptions.None);

    /// <summary>Open a transaction's log that is there, and hold it. Unbuffered.</summary>
    internal static FileStream OpenTransactionLog(string path, FileAccess access) =>
        HostStream.Open(path, FileMode.Open, access, TransactionLogShare, bufferSize: 1, FileOptions.None);

    /// <summary>Take over the log at <paramref name="path"/> if its owner is dead: <see cref="LockFileState.Dead"/> with <paramref name="log"/> held exclusively, which can write unless
    /// this process may only read it. <see cref="LockFileState.Live"/> while its owner, or another program that took it over, holds it. <see cref="LockFileState.Unobservable"/> when the
    /// host does not tell. <paramref name="open"/> is the medium's <see cref="OpenTransactionLog"/>.</summary>
    internal static LockFileState TakeTransactionLog(string path, Func<string, FileAccess, FileStream> open, out FileStream? log)
    {
        log = null;
        try
        {
            try { log = open(path, FileAccess.ReadWrite); }
            catch (UnauthorizedAccessException) { log = open(path, FileAccess.Read); }
            return LockFileState.Dead;
        }
        catch (FileNotFoundException) { return LockFileState.Gone; }
        catch (DirectoryNotFoundException) { return LockFileState.Gone; }
        catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return LockFileState.Live; }
        catch (IOException) { return LockFileState.Unobservable; }
        catch (UnauthorizedAccessException) { return LockFileState.Unobservable; }
    }

    /// <summary>The seventh role: the device of an X3.23-1985 RERUN clause's integer-1 RECORDS form (§1985:VII.2.12.4 GR1 b, GR2 d),
    /// a host file the program names by an implementor-name and no COBOL statement opens. A rerun point opens it,
    /// appends one line and closes it, so the handle is short-lived and takes the end of the file as it stands at that open
    /// (<see cref="FileMode.Append"/> makes the device on its first rerun point). It is <see cref="FileShare.ReadWrite"/> for the
    /// reason of <see cref="OpenAuxiliary"/>: the path may be one a connector of this run unit holds (the program reads the device
    /// back through a file of its own), and a share mode that refused it would manufacture a failure no statement asked for.
    /// <see cref="FileOptions.None"/> and unbuffered, so the line is handed to the operating environment when it is written.</summary>
    internal static FileStream OpenRerunDevice(string hostPath) =>
        HostStream.Open(hostPath, FileMode.Append, FileAccess.Write, FileShare.ReadWrite, bufferSize: 1, FileOptions.None);

    /// <summary>The eighth role: the file of a message device (DESIGN-communication-facility §6 "Devices"), which a statement of the MCS opens, positions, writes and closes. Every run
    /// unit of the MCS may hold it at once, so it is <see cref="FileShare.ReadWrite"/>, and the store mutex orders their writes. It is unbuffered and
    /// <see cref="FileOptions.WriteThrough"/> (<c>FILE_FLAG_WRITE_THROUGH</c> on Windows, <c>O_SYNC</c> elsewhere): a write returns once its bytes and the size change it makes are on
    /// the medium.</summary>
    internal static FileStream OpenMessageDevice(string hostPath, FileMode mode) =>
        HostStream.Open(hostPath, mode, FileAccess.Write, FileShare.ReadWrite, bufferSize: 1, FileOptions.WriteThrough);

    /// <summary>The directory sync:
    /// make the creations and removals of names in <paramref name="directory"/> durable,
    /// so that a file created and synced is not absent after a power loss and a file removed does not return. .NET has no
    /// API for it, and the determination per host is recorded in docs/conformance beside DOC-A.1-75:
    /// <list type="bullet">
    /// <item><b>Linux and macOS</b>, <c>open(directory, O_RDONLY)</c> and <c>fsync</c> on the descriptor. The two-argument
    /// <c>open</c> is safe to declare on Apple's arm64 too: the variadic mode argument is read only with <c>O_CREAT</c>, and
    /// no variadic argument is passed. On macOS <c>fsync</c> orders the directory's metadata in the kernel without forcing
    /// the drive's cache (<c>F_FULLFSYNC</c> is reached only through the variadic <c>fcntl</c> that
    /// <see cref="SidecarLockFiles"/> avoids), the same reach <see cref="FileStream.Flush(bool)"/> has there.</item>
    /// <item><b>Windows</b>, nothing to call: NTFS and ReFS journal every creation and removal of a name, and the next
    /// <c>FlushFileBuffers</c> of any file on the volume forces that journal through the point it was written at, so the
    /// sync of the record or of the physical file the protocol makes after each directory sync carries it.</item>
    /// </list>
    /// Throws <see cref="IOException"/> when the host refuses the sync; the caller treats it as a refused sync.</summary>
    internal static void SyncDirectory(string directory)
    {
        if (OperatingSystem.IsWindows()) return;
        int fd = LibC.Open(directory, LibC.O_RDONLY);
        if (fd < 0)
            throw new IOException($"the directory '{directory}' could not be opened to be synced (errno {Marshal.GetLastPInvokeError()})");
        try
        {
            if (LibC.Fsync(fd) != 0)
                throw new IOException($"the sync of the directory '{directory}' was refused (errno {Marshal.GetLastPInvokeError()})");
        }
        finally { _ = LibC.Close(fd); }
    }

    /// <summary>The fifth role: a SORT/MERGE statement's temporary RUN file (docs/conformance/3
    /// D-SWK), a new file in <paramref name="directory"/> that no COBOL file connector names and no other handle may
    /// share, written and read back through this one handle (<see cref="SortRunFile"/>). It never outlives the handle:
    /// on Windows it is opened <see cref="FileOptions.DeleteOnClose"/>, which the operating environment honours when
    /// the process is killed too; elsewhere it is unlinked at once, so its storage goes when the handle closes. The
    /// caller turns an I-O failure here into its own fatal stop (the directory is named in the message).</summary>
    /// <param name="directory">The work directory (<see cref="SortMemory.Directory"/>).</param>
    /// <param name="bufferBytes">The handle's buffer size.</param>
    internal static FileStream CreateSortWork(string directory, int bufferBytes)
    {
        string path = Path.Combine(directory, $"wiseowl-cobol-sort-{Environment.ProcessId}-{Guid.NewGuid():N}.tmp");
        bool windows = OperatingSystem.IsWindows();
        var fs = HostStream.Open(path, FileMode.CreateNew, FileAccess.ReadWrite, FileShare.None, bufferBytes,
            windows ? FileOptions.DeleteOnClose : FileOptions.None);
        if (!windows)
        {
            try { File.Delete(path); }   // the open handle keeps the storage until it closes
            catch { fs.Dispose(); throw; }
        }
        return fs;
    }

    /// <summary>A file connector's own long-lived write stream: the third role, and the one .NET does not
    /// have. <c>FileMode.Append</c> is not the host's atomic append: it seeks to the end once, at open, and
    /// every later write goes at that stream's own position (and <c>FileMode.Create</c> anchors at zero). That
    /// is right for the connector that holds the physical file to itself and wrong the moment §2023:9.1.15 lets a
    /// second connector write to the same file, both writers anchor at the same offset and the later one
    /// overwrites the earlier record, on '00' from both WRITEs.
    /// <para>So the posture decides, not the call site and not a clause. When
    /// <paramref name="share"/> does not admit another writer (<c>SHARING WITH NO OTHER</c>'s
    /// <see cref="FileShare.None"/>, <c>READ ONLY</c>'s and the undetermined implementor default's
    /// <see cref="FileShare.Read"/>, with no writing sibling admitted) this connector holds the only writable
    /// handle there is, so it gets the plain stream plus <see cref="FileOptions.SequentialScan"/>. When the
    /// posture does admit another writer (the posture is
    /// a derived fact rather than a clause's side effect, so a clause-less pair the arbiter permits is
    /// covered too) it gets <see cref="SharedAppendStream"/>, which positions at the physical end before every
    /// write: the semantics §2023:14.9.51.4 GR19 asks for, <i>"the added records follow the records present in the
    /// physical file when it was opened"</i>, read at the moment each record is added rather than once at the
    /// OPEN.</para>
    /// <para>Either way the handle is unbuffered (<c>bufferSize: 1</c>). The connector's
    /// input-output areas are its own <see cref="StreamWriter"/>'s buffer (<see cref="IoAreaSizing.InputOutputAreaBuffer"/>):
    /// a connector that may share the file with any other connector, a reader or a writer, flushes it at every
    /// release (§2023:14.9.51.4 GR12), and a second buffer between that release and the file is exactly
    /// the thing that would hide the record from the other connector; a connector that admits no other (<c>SHARING WITH NO
    /// OTHER</c>) lets it fill, so the RESERVE clause's areas, not a fixed host buffer, decide when its records
    /// reach the medium (§2023:12.4.5.14.3 GR1), a difference no connector can observe.</para>
    /// <para><paramref name="mode"/> is <see cref="FileMode.Append"/> for <c>OPEN EXTEND</c> and
    /// <see cref="FileMode.Create"/> for <c>OPEN OUTPUT</c>. Table 19 admits an incoming EXTEND against an
    /// existing connector open in the OUTPUT mode (its <c>extend I-O output</c> column group), so the OUTPUT
    /// writer needs the same choice the EXTEND writer does; a <c>Create</c> under
    /// <see cref="SharedAppendStream"/> truncates first and then appends from zero, which is the same
    /// sequence.</para>
    /// <para><paramref name="access"/> is the connector's <c>FileConnector.HostAccess</c> for its open mode, never a
    /// literal here: a writer whose record locks are published to other run units through this
    /// handle reads as well as writes (<c>SequentialConnector.HostAccess</c>).</para></summary>
    public static Stream OpenConnectorWriteStream(string hostPath, FileMode mode, FileAccess access, FileShare share) =>
        WriteStreamOf(mode, share, (hostMode, options) => HostStream.Open(CreatedAt(hostPath, hostMode), hostMode, access,
            share, bufferSize: 1, options));

    /// <summary>The one decision of <see cref="OpenConnectorWriteStream"/> (the repositioning <see cref="SharedAppendStream"/>
    /// or the plain stream, the host mode and the position) over a handle <paramref name="open"/> takes with the host mode and
    /// options it is given, so a medium that opens its own handles (a fault-injecting test medium,
    /// <see cref="IHostMedium"/>) gets the same write stream.</summary>
    internal static Stream WriteStreamOf(FileMode mode, FileShare share, Func<FileMode, FileOptions, FileStream> open) =>
        AdmitsAnotherWriter(share)
            ? new SharedAppendStream(open(HostWriteMode(mode), FileOptions.None))
            : AtEndWhenAppending(open(HostWriteMode(mode), FileOptions.SequentialScan), mode);

    /// <summary>The <see cref="FileMode"/> a write stream is opened with: .NET refuses <see cref="FileMode.Append"/>
    /// for any access but bare <see cref="FileAccess.Write"/>, so a writer that also reads opens the
    /// file as <see cref="FileMode.Open"/> and is positioned at the end by <see cref="AtEndWhenAppending"/> (the plain arm) or by
    /// every write (<see cref="SharedAppendStream"/>).
    /// <para><see cref="FileMode.Append"/> is the EXTEND of a file the probe found PRESENT, never a creation (a creation decided on an
    /// absent probe is <see cref="FileMode.CreateNew"/>): .NET's Append and the Open+seek spelling of a reading
    /// writer alike are therefore host mode Open, which refuses a file removed since the probe so the OPEN is made again
    /// (<see cref="HostFaultClassifier.IsRemoved"/>) instead of creating the file empty and answering success.</para></summary>
    private static FileMode HostWriteMode(FileMode mode) =>
        mode == FileMode.Append ? FileMode.Open : mode;

    /// <summary>Position an appending writer at the end of the file, as <see cref="FileMode.Append"/> does at open.</summary>
    private static FileStream AtEndWhenAppending(FileStream stream, FileMode mode)
    {
        if (mode == FileMode.Append) stream.Seek(0, SeekOrigin.End);
        return stream;
    }

    /// <summary>The host stream beneath a connector stream one of the roles above opened: the handle that is the
    /// connector's §2023:9.1.15 file lock (<c>FileConnector.FileLock</c>), through which its §2023:9.1.16 record locks are
    /// published to other run units (<see cref="HostRegionLocks"/>), and whose
    /// <see cref="FileStream.CanRead"/>/<see cref="FileStream.CanWrite"/> are the access the host granted, the one
    /// answer to "what does this handle take?", where a wrapper's own capabilities
    /// (<see cref="SharedAppendStream.CanRead"/> is false over a read-write handle) answer a different question.</summary>
    internal static FileStream FileOf(Stream connectorStream) => connectorStream switch
    {
        SharedAppendStream shared => shared.Host,
        FileStream plain => plain,
        _ => throw new ArgumentException($"{connectorStream.GetType().Name} is not a stream a HostFile role opened.",
            nameof(connectorStream)),
    };
}
