// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// One endpoint on the ENTRY MUTEX of a physical file: the lock that makes a change or a retrieval of a sequential file, and every step of a transaction
/// journal, one step to every other run unit (docs/rearchitecture/DESIGN-runtime-library.md 2.2.2.15), and the answer to "has a transaction begun on the
/// file since I last looked". It is held exclusively for a change and for a journal's steps, and shared for a retrieval.
/// <para><b>One lock file, kept open.</b> The mutex is a kernel lock on one file of the physical file's lock directory
/// (<see cref="FenceName"/><c>/mutex</c>), which every endpoint opens once and keeps open, so a hold is one lock call and no name is made, listed or
/// renamed. It is not a byte of the physical file, because that file may not exist (a creation's first change precedes it, a DELETE FILE removes it).
/// The lock belongs to the open file and goes with it, so a killed run unit holds nothing. It is a byte range on Windows
/// (<see cref="WindowsByteRangeLocks"/>) and on Linux (<see cref="OfdRegionLocks"/>), and a whole-file lock on every other Unix
/// (<see cref="WholeFileLock"/>).</para>
/// <para><b>The file's length counts the transactions.</b> <see cref="AnnounceTransaction"/> adds to it, under the exclusive hold and before the
/// transaction's first file is made. An endpoint that listed the lock directory and found no transaction (<see cref="NoteNoTransaction"/>) need not
/// list it again until the length moves (<see cref="NoTransactionSince"/>). A transaction that is refused the end of the file counts too
/// (<see cref="AnnounceRefusal"/>). The count is in the file and not in a lock, so a transaction whose owner
/// died, which holds no lock, is found all the same.</para>
/// <para><b>Making and retiring the file.</b> An endpoint holds <see cref="UseByte"/> shared for as long as it has the file open. One that closes gives it back
/// and asks for it exclusively, without waiting: a refusal means that another endpoint stays, or that another one is taking the file away. The one that
/// gets it makes the length odd and then removes the name and the directories. An endpoint that opened the file just before finds, once it has the lock, that the
/// name is gone or leads to another file (<see cref="HostFileIdentity.AreOneFile"/>), or that its file has no name left, and opens the file that stands then. When
/// the name leads to the file it holds, it asks for the lock through that second handle too: a refusal proves that this host carries the lock.</para>
/// <para><b>Lost races and hosts without the lock.</b> A try that lost a race to an endpoint that was closing says nothing about the host: it is made again for as
/// long as the caller waits, and answers <see cref="RegionLockResult.Held"/> to one that does not. <see cref="RegionLockResult.Unavailable"/> is a finding: the
/// host refused the lock file, or a second handle on the locked file met no lock. An endpoint remembers it (<see cref="_refused"/>), and asks the host once at each later hold
/// and not again and again.</para>
/// <para><b>A waiting change is let in before new readers.</b> A change that finds the mutex held takes <see cref="TurnByte"/> while it waits, and a
/// retrieval that finds the turn taken waits for it first. Without it, readers in number would hold the mutex without a gap.</para>
/// <para><b>Unsent records.</b> A connector that leaves the record of a successful WRITE in its input-output areas holds <see cref="UnsentByte"/> shared until the areas
/// are sent (<see cref="HoldUnsent"/>), and a transaction does not take the end of the file while another endpoint holds it (<see cref="UnsentElsewhere"/>). So whoever
/// holds it may send at any time and meets no transaction that would take the records back. It is taken under a hold of the mutex, shared or exclusive, and asked
/// about under the exclusive one, so no record comes to wait between the question and what it decides. A refused transaction moves the count
/// (<see cref="AnnounceRefusal"/>), which every WRITE reads for its own question: the holder finds that it is waited for with no further call
/// (<see cref="UnsentIsAwaited"/>).</para>
/// <para><b>Another version of the runtime.</b> Previews 1 and 2 hold the mutex by renaming a file per endpoint and know no other form of it. The directory the
/// lock file is in has the name of a transaction's holder, and it is no file, which they read as a transaction whose owner they cannot observe: it holds the
/// whole file. So while an endpoint of this version stands, a statement of theirs is refused ('51'; '61' or '62' for an OPEN or a DELETE FILE)
/// and never changes the file beside this one. An endpoint of this version waits out a statement of theirs that was under way when the directory
/// came (<see cref="AwaitOlderHolders"/>). A transaction has the same files in every version, and each finds the other's.</para>
/// </summary>
internal sealed class EntryMutex : IDisposable
{
    /// <summary>A WIRE VALUE: the directory the lock file is in. <c>txn-</c>, an id and <c>.live</c> is the name of a transaction's holder
    /// (<c>FileJournal</c>), and no transaction has the id 0.</summary>
    internal const string FenceName = "txn-0.live";

    /// <summary>A WIRE VALUE: the lock file.</summary>
    internal const string FileName = "mutex";

    /// <summary>A WIRE VALUE: the byte that is the mutex.</summary>
    private const long MutexByte = HostRegionLocks.EntryMutexByte;

    /// <summary>A WIRE VALUE: the byte an exclusive request holds while it waits for <see cref="MutexByte"/>.</summary>
    private const long TurnByte = HostRegionLocks.EntryTurnByte;

    /// <summary>No count: the file is retired, or nothing is known of it.</summary>
    private const long Unknown = -1;

    /// <summary>A WIRE VALUE: the byte an endpoint holds for its life.</summary>
    private const long UseByte = HostRegionLocks.EntryUseByte;

    /// <summary>A WIRE VALUE: the byte an endpoint holds while its connector has unsent records.</summary>
    private const long UnsentByte = HostRegionLocks.EntryUnsentByte;

    private readonly string _hostPath;

    /// <summary>The lock directory, or null for a path no lock directory can be named beside: the mutex is then
    /// <see cref="RegionLockResult.Unavailable"/>.</summary>
    private readonly string? _directory;

    /// <summary>Whether the lock is <see cref="WholeFileLock"/> and not a byte range: the turn is then a lock on the directory
    /// (<see cref="_turn"/>).</summary>
    private readonly bool _wholeFile;

    /// <summary>The lock file; and, on a host that locks whole files, what carries the turn (the fence directory) and the unsent records (the lock directory).</summary>
    private SafeFileHandle? _file, _turn, _unsent;
    private bool _writable, _held, _exclusive, _disposed;

    /// <summary>Whether this endpoint holds <see cref="UnsentByte"/>.</summary>
    internal bool HoldsUnsent { get; private set; }

    /// <summary>Whether the count has moved since this endpoint took <see cref="UnsentByte"/>, as its last reading found: another run unit was refused the end of the file, or has begun
    /// a transaction that has not asked for it yet.</summary>
    internal bool UnsentIsAwaited => HoldsUnsent && _count != _countAtUnsent;

    /// <summary><see cref="UnsentIsAwaited"/> as the lock file says it now, for a connector that executes no statement.</summary>
    internal bool FindsUnsentAwaited()
    {
        if (!_held) Look();
        return UnsentIsAwaited;
    }

    /// <summary>The host refused this endpoint the lock at its last hold. A denial that was made certain once, by asking again after a pause, is then believed at once.</summary>
    private bool _refused;

    /// <summary>Whether the host tells how many names an open file has (<see cref="HostFileIdentity.LengthWhileNamed"/>).</summary>
    private readonly bool _countsNames = !DoesNotCountNames.Value;

    /// <summary>Test seam: the endpoints made on this flow are on a host that does not tell how many names an open file has.</summary>
    internal static readonly AsyncLocal<bool> DoesNotCountNames = new();

    /// <summary>Whether the host tells which file a handle is on (<see cref="HostFileIdentity.AreOneFile"/>).</summary>
    private readonly bool _tellsFiles = !DoesNotTellFiles.Value;

    /// <summary>Test seam: the endpoints made on this flow are on a host that does not tell which file a handle is on.</summary>
    internal static readonly AsyncLocal<bool> DoesNotTellFiles = new();

    /// <summary>The transactions the last reading of the file counted, and the count at which the directory held none.</summary>
    private long _count = Unknown, _clearAt = Unknown;

    /// <summary>The count when the endpoint took <see cref="UnsentByte"/>.</summary>
    private long _countAtUnsent = Unknown;

    private EntryMutex(string hostPath)
    {
        _hostPath = hostPath;
        _wholeFile = !OperatingSystem.IsWindows() && (!OfdRegionLocks.Available || HostRegionLocks.ForcesLockFiles);
        try { _directory = SidecarLockFiles.LockDirectoryOf(hostPath); }
        catch (Exception e) when (e is ArgumentException or NotSupportedException or PathTooLongException) { }
    }

    /// <summary>An endpoint for the physical file at <paramref name="hostPath"/>. It touches nothing on the host until its first hold.</summary>
    internal static EntryMutex For(string hostPath) => new(hostPath);

    /// <summary>Whether this endpoint holds the mutex now, exclusively or shared.</summary>
    internal bool IsHeld => _held;

    /// <summary>How often this endpoint has opened the lock file: once, unless the file was retired or removed under it.</summary>
    internal int Joins { get; private set; }

    /// <summary>How often this endpoint has asked the host for the lock file, whatever the host answered.</summary>
    internal int Tries { get; private set; }

    /// <summary>Test seam: told before each hold is asked for, when the lock file has been opened and is not locked yet, after a hold is granted and after each
    /// release.</summary>
    internal Action<Moment>? Observer { private get; set; }

    /// <summary>Test seam: whether try N to open the lock file (0 for the first) is lost, as an endpoint that takes the file away makes it lose.</summary>
    internal Func<int, bool>? LosesTheRace { private get; set; }

    /// <summary>What <see cref="Observer"/> is told.</summary>
    internal enum Moment { Asked, Opened, Granted, Released }

    // ── Hold and release ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Hold the mutex, exclusively or shared, waiting for the holders in the way when <paramref name="wait"/>.
    /// <see cref="RegionLockResult.Unavailable"/>: this host does not carry the lock here, or this process may not enter the lock directory or, for an
    /// exclusive hold, write the file (DOC-A.1-75). <see cref="RegionLockResult.Held"/> is the answer to a caller that does not wait. Holds do not stack: a shared
    /// one that is asked to be exclusive is given back first, so an endpoint never waits for itself, and what was read under it is to be read again.</summary>
    internal RegionLockResult Hold(bool exclusive, bool wait = true)
    {
        Observer?.Invoke(Moment.Asked);
        var answer = Take(exclusive, wait);
        _refused = answer == RegionLockResult.Unavailable;
        if (answer == RegionLockResult.Ok) Observer?.Invoke(Moment.Granted);
        return answer;
    }

    private RegionLockResult Take(bool exclusive, bool wait)
    {
        if (_disposed || _directory is null) return RegionLockResult.Unavailable;
        if (_held && (_exclusive || !exclusive)) return RegionLockResult.Ok;
        Unlock();
        try
        {
            while (true)
            {
                if (_file is null && Join(exclusive, wait) is var joined and not RegionLockResult.Ok) return joined;
                if (!_held)
                {
                    if (exclusive && !_writable) return RegionLockResult.Unavailable;
                    if (Lock(exclusive, wait, out _) is var taken and not RegionLockResult.Ok) return taken;
                    (_held, _exclusive) = (true, exclusive);
                }
                if ((_count = CountOrUnknown()) != Unknown) return RegionLockResult.Ok;
                Leave();   // the last endpoint to close took the file away: open the one that stands now
            }
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            Leave();
            return RegionLockResult.Unavailable;
        }
    }

    /// <summary>Give the mutex back; nothing when it is not held.</summary>
    internal void Release()
    {
        if (!_held) return;
        Unlock();
        Observer?.Invoke(Moment.Released);
    }

    private void Unlock()
    {
        if (!_held) return;
        _held = false;
        Free(_file!, MutexByte);
    }

    /// <summary>The kernel's lock on the mutex, a waiting change ahead of the readers that come after it. <paramref name="waited"/>: another endpoint held it.</summary>
    private RegionLockResult Lock(bool exclusive, bool wait, out bool waited)
    {
        waited = false;
        if (!exclusive && wait && AChangeIsWaiting() && Ask(TurnFile, TurnByte, exclusive: false, wait: true) == RegionLockResult.Ok) Free(TurnFile, TurnByte);
        var atOnce = Ask(_file!, MutexByte, exclusive, wait: false);
        if (atOnce != RegionLockResult.Held || !wait) return atOnce;
        waited = true;
        if (!exclusive) return Ask(_file!, MutexByte, exclusive: false, wait: true);
        bool turn = Ask(TurnFile, TurnByte, exclusive: true, wait: true) == RegionLockResult.Ok;
        try { return Ask(_file!, MutexByte, exclusive: true, wait: true); }
        finally { if (turn) Free(TurnFile, TurnByte); }
    }

    // ── Unsent records ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Hold the byte of the connectors with unsent records, under a hold of the mutex. False when the host does not give it: the record must then be sent
    /// under the hold of the mutex and not wait.</summary>
    internal bool HoldUnsent()
    {
        if (HoldsUnsent) return true;
        if (!_held) throw new InvalidOperationException("A record comes to wait under the entry mutex.");
        _countAtUnsent = _count;
        return HoldsUnsent = OpenUnsent() && Ask(UnsentFile, UnsentByte, exclusive: false, wait: false) == RegionLockResult.Ok;
    }

    /// <summary>The unsent records are sent, or withdrawn: give the byte back. It needs no hold of the mutex.</summary>
    internal void ReleaseUnsent()
    {
        if (!HoldsUnsent) return;
        HoldsUnsent = false;
        Free(UnsentFile, UnsentByte);
    }

    /// <summary>Whether another endpoint's connector has unsent records (<see cref="RegionLockResult.Held"/>), asked under the exclusive hold: none comes to have
    /// any while the hold stands. <see cref="RegionLockResult.Unavailable"/> when the host does not say.</summary>
    internal RegionLockResult UnsentElsewhere()
    {
        if (!_held || !_exclusive) throw new InvalidOperationException("A transaction takes the end of the file under the entry mutex.");
        if (!OpenUnsent()) return RegionLockResult.Unavailable;
        var asked = Ask(UnsentFile, UnsentByte, exclusive: true, wait: false);
        if (asked == RegionLockResult.Ok) Free(UnsentFile, UnsentByte);
        return asked;
    }

    private SafeFileHandle UnsentFile => _unsent ?? _file!;

    private bool OpenUnsent()
    {
        if (!_wholeFile || _unsent is not null) return true;
        try
        {
            _unsent = HostFile.OpenMutexTurn(_directory!);
            return true;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return false; }
    }

    // ── The transactions ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Whether no transaction has begun on the file since the lock directory was last found to hold none
    /// (<see cref="NoteNoTransaction"/>). Under a hold it stays true for as long as the hold stands, because a transaction begins under an exclusive one.
    /// Without one it is true of the moment it is asked, as a listing of the directory made at that moment would be. False when nothing is known: the
    /// directory is then to be listed.</summary>
    internal bool NoTransactionSince()
    {
        if (!_held) Look();
        return _clearAt != Unknown && _count == _clearAt;
    }

    /// <summary>Whether a listing of the lock directory found no transaction and the count of that moment is known.</summary>
    internal bool KnewNone => _clearAt != Unknown;

    /// <summary>The lock directory, listed after the last <see cref="Hold"/> or <see cref="NoTransactionSince"/>, holds no transaction that the endpoint's
    /// owner would meet. It is remembered only when the endpoint holds the mutex: outside a hold a transaction may have been counted whose files are not
    /// there yet.</summary>
    internal void NoteNoTransaction()
    {
        if (_held) _clearAt = _count;
    }

    /// <summary>Take the lock file away when nobody uses it: what a killed run unit leaves. Asked by an entry step that finds the file in the
    /// directory it lists and has no endpoint of its own.</summary>
    internal static void RetireUnused(EntryMutex mutex)
    {
        using (mutex)
            if (mutex.Take(exclusive: false, wait: false) == RegionLockResult.Ok) mutex.Unlock();
    }

    /// <summary>A transaction is about to begin: every endpoint lists the lock directory again. The caller holds the mutex exclusively. Throws when the
    /// host refuses it: the transaction does not begin.</summary>
    internal void AnnounceTransaction() => MoveTheCount();

    /// <summary>A transaction was refused the end of the file because of another endpoint's unsent records (<see cref="UnsentElsewhere"/>): that endpoint finds the count moved
    /// (<see cref="UnsentIsAwaited"/>). The caller holds the mutex exclusively.</summary>
    internal void AnnounceRefusal() => MoveTheCount();

    private void MoveTheCount()
    {
        if (!_held || !_exclusive) throw new InvalidOperationException("The count moves under the entry mutex.");
        _count += 2;
        RandomAccess.SetLength(_file!, _count);
    }

    /// <summary>Read the count without a hold. A file that is retired is left, for the next hold to open its successor.</summary>
    private void Look()
    {
        if (_file is null) return;
        _count = CountOrUnknown();
        if (_count == Unknown) Leave();
    }

    private long Count()
    {
        long length = HostFileIdentity.LengthWhileNamed(_file!, _countsNames) ?? Unknown;
        return (length & 1) == 0 ? length : Unknown;
    }

    /// <summary>The count of a file that was good when it was opened. One the host no longer knows (a network file system answers so when another computer removed
    /// it) is retired.</summary>
    private long CountOrUnknown()
    {
        try { return Count(); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return Unknown; }
    }

    // ── The life of the lock file ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>Open the lock file, made if it is not there, and prove that it carries the mutex. The hold it proves this with is the one the
    /// caller asked for, and it is kept: a change that has waited for its turn does not give it up to a retrieval that came later. A try that lost its race
    /// to an endpoint that was closing is made again, paced as a publication is (<see cref="SidecarLockFiles.RetryPauseCeiling"/>), up to <see cref="LostTries"/>
    /// in a row. A try that waited for another endpoint, for the lock itself or for one taking the file away, was that endpoint's progress and starts the count again. One that waited for nobody may have lost
    /// to something that never ends: a name that leads nowhere, another program that has the file open and shares it with nobody, a host that says of no file that it is
    /// the one of that name. So tries that are lost to nobody are bounded, and the answer is then <see cref="RegionLockResult.Unavailable"/>.</summary>
    private RegionLockResult Join(bool exclusive, bool wait)
    {
        string fence = Path.Combine(_directory!, FenceName), path = Path.Combine(fence, FileName);
        bool waited = false;
        for (int lost = 0, denied = 0; ; lost = waited ? 1 : lost + 1)
        {
            if (lost >= (_refused ? DeniedAttempts : LostTries)) return RegionLockResult.Unavailable;
            waited = false;
            SidecarLockFiles.PauseBeforeRetry(Math.Min(lost, SidecarLockFiles.PublishAttempts));
            if (LosesTheRace?.Invoke(lost) == true) continue;
            Tries++;
            if (!HostFile.ContainingDirectoryExists(_directory!)) return RegionLockResult.Unavailable;   // the physical file's own directory is not there
            try
            {
                // Nobody takes the physical file's own directory away in a race. A host that finds no place for a name in it makes none there, however often it is
                // asked: the directory of a process under /proc answers so.
                try { HostFile.CreateLockDirectory(_directory!); }
                catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { return RegionLockResult.Unavailable; }
                HostFile.CreateLockDirectory(fence);
                _file = HostFile.OpenMutexFile(path, create: true, isPatient: !_refused, out _writable);
                if (_wholeFile) _turn = HostFile.OpenMutexTurn(fence);
                Joins++;
                Observer?.Invoke(Moment.Opened);
                if (exclusive && !_writable) return Refuse(RegionLockResult.Unavailable);
                if (!_wholeFile)
                {
                    var used = Ask(_file, UseByte, exclusive: false, wait: false);
                    if (waited = used == RegionLockResult.Held) used = Ask(_file, UseByte, exclusive: false, wait: true);
                    if (used != RegionLockResult.Ok) return Refuse(used);
                }
                var held = Lock(exclusive, wait, out bool behindAnother);
                waited |= behindAnother;
                if (held != RegionLockResult.Ok) return Refuse(held);
                (_held, _exclusive) = (true, exclusive);
                var named = WhatTheNameLeadsTo(path);
                if (named == Named.TheLockedFile && IsInUse(path, wait, out named))
                {
                    AwaitOlderHolders();
                    return RegionLockResult.Ok;
                }
                if (named == Named.NoLock) return Refuse(RegionLockResult.Unavailable);
            }
            catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException || e is IOException io && HostFaultClassifier.IsSharingRefusal(io)) { }
            // Windows answers so for a name whose removal is under way.
            catch (UnauthorizedAccessException) when (HostFile.ShareModesAreMandatory && !_refused && denied++ < DeniedAttempts) { }
            Leave();
        }

        RegionLockResult Refuse(RegionLockResult answer)
        {
            Leave();
            return answer;
        }
    }

    /// <summary>How many tries in a row are lost, to nobody that was seen, before the lock is not to be had here: about a second. After a hold that found so,
    /// <see cref="DeniedAttempts"/> suffice.</summary>
    internal const int LostTries = 2 * SidecarLockFiles.PublishAttempts;

    /// <summary>How many times an open that Windows denies is made again before the denial is believed.</summary>
    private const int DeniedAttempts = 4;

    /// <summary>What the name of the lock file leads to, asked by an endpoint that holds the lock of the file it opened.</summary>
    private enum Named
    {
        /// <summary>The file it holds, and the lock is met there.</summary>
        TheLockedFile,

        /// <summary>Another file: the one it holds was taken away.</summary>
        AnotherFile,

        /// <summary>No file that carries the mutex for this process: the lock is not met there, it is a dead endpoint's that this process may not make good, or the
        /// host does not say which file it is.</summary>
        NoLock,
    }

    /// <summary>Whether the file just locked is not one an endpoint has taken away. An odd length under a name that stands is that of an endpoint that died
    /// before it removed the name: it is made even again, under the exclusive hold, so that no count made meanwhile is lost. A shared hold is given up for that
    /// one, and the name is asked again (<paramref name="named"/>), because the file can be taken away in between.</summary>
    private bool IsInUse(string path, bool wait, out Named named)
    {
        named = Named.TheLockedFile;
        if (HostFileIdentity.LengthWhileNamed(_file!, _countsNames) is not long length) return false;
        if ((length & 1) == 0) return true;
        if (!_writable)
        {
            named = Named.NoLock;   // no count this process may trust, and none it may write
            return false;
        }
        if (!_exclusive)
        {
            Unlock();
            if (Lock(exclusive: true, wait, out _) != RegionLockResult.Ok) return false;
            (_held, _exclusive) = (true, true);
            if ((named = WhatTheNameLeadsTo(path)) != Named.TheLockedFile || HostFileIdentity.LengthWhileNamed(_file!, _countsNames) is not long now) return false;
            length = now;
        }
        if ((length & 1) != 0) RandomAccess.SetLength(_file!, length + 1);
        return true;
    }

    /// <summary>What <paramref name="path"/> leads to while this endpoint holds the lock. A lock that is met there proves nothing by itself: another endpoint may
    /// hold the lock of another file, and two would hold the mutex. So where the host does not say which file a handle is on, the mutex is not had, unless the host
    /// lets no name be taken from an open file. Throws <see cref="FileNotFoundException"/> when the name is gone.</summary>
    private Named WhatTheNameLeadsTo(string path)
    {
        using var other = HostFile.OpenMutexFile(path, create: false, isPatient: false, out _);
        bool? same = _tellsFiles ? HostFileIdentity.AreOneFile(_file!, other) : null;
        if (same is false) return Named.AnotherFile;
        return (same is true || HostFile.ShareModesAreMandatory) && LockIsMet() ? Named.TheLockedFile : Named.NoLock;

        bool LockIsMet()
        {
            if (!OperatingSystem.IsWindows() && !_wholeFile) return OfdRegionLocks.HeldByAnother(other, MutexByte) == RegionLockResult.Held;   // asks for no writable handle
            var asked = Ask(other, MutexByte, exclusive: true, wait: false);
            if (asked == RegionLockResult.Ok) Free(other, MutexByte);
            return asked == RegionLockResult.Held;
        }
    }

    /// <summary>Wait for the statements of an earlier version of the runtime that hold their form of the mutex now. None begins after this endpoint's
    /// directory is there: each looks for transactions after it has taken its mutex, and finds the directory.</summary>
    private void AwaitOlderHolders()
    {
        using var older = SidecarRegionLocks.ForPath(_hostPath);
        if (older.HeldByAnother(MutexByte) != RegionLockResult.Ok && older.Hold(MutexByte, exclusive: true, wait: true) != RegionLockResult.Ok)
            throw new IOException($"the entry mutex of '{_hostPath}' is held by a run unit this process cannot observe (DOC-A.1-75)");
    }

    /// <summary>Give up the open file; its name stays. What it holds is given back before it is closed: a process that another thread is starting has a copy of
    /// the descriptor for a moment, and the locks with it (<see cref="OfdRegionLocks.Release"/>).</summary>
    private void Leave()
    {
        Unlock();
        ReleaseUnsent();
        if (_file is not null && !_wholeFile) Free(_file, UseByte);
        _file?.Dispose();
        _turn?.Dispose();
        _unsent?.Dispose();
        (_file, _turn, _unsent, _count, _clearAt) = (null, null, null, Unknown, Unknown);
    }

    /// <summary>Close the endpoint. The last one takes the file and its directories away.</summary>
    public void Dispose()
    {
        if (_disposed) return;
        _disposed = true;
        Release();
        ReleaseUnsent();
        if (_file is null) return;
        string fence = Path.Combine(_directory!, FenceName), path = Path.Combine(fence, FileName);
        bool removed = false;
        try { removed = _writable && IsTheLast() && Retire(path); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // the file stays for the next endpoint, which goes the same way
        Leave();
        if (!removed) return;
        SidecarLockFiles.RetireDirectory(fence);
        SidecarLockFiles.RetireDirectory(_directory!);
    }

    /// <summary>Whether no other endpoint has the file open; it is then this one's to take away. A host that locks whole files has no byte for the question, and
    /// answers whether nobody has unsent records and nobody holds the mutex: an endpoint that has the file open then finds it taken away at its next hold. The unsent records are asked about first.
    /// Of two endpoints that close at one time the second is refused there and holds nothing that would refuse the first one the mutex, so they do not both leave the file.</summary>
    private bool IsTheLast()
    {
        if (!_wholeFile) Free(_file!, UseByte);
        else if (!OpenUnsent() || Ask(UnsentFile, UnsentByte, exclusive: true, wait: false) != RegionLockResult.Ok) return false;
        return Ask(_file!, _wholeFile ? MutexByte : UseByte, exclusive: true, wait: false) == RegionLockResult.Ok;
    }

    private bool Retire(string path)
    {
        if (HostFile.ShareModesAreMandatory)
        {
            Leave();   // the host removes no file that is open; an endpoint that opens it from here on keeps it and takes it away itself
            return SidecarLockFiles.Retire(path);
        }
        if (Count() is not (>= 0 and var count)) return false;   // taken away already
        RandomAccess.SetLength(_file!, count + 1);
        return SidecarLockFiles.TryDelete(path);
    }

    /// <summary>A death, for a witness: the handles close as the operating environment closes a killed process's, and the names stay.</summary>
    internal void DropAsADeathDoes()
    {
        _disposed = true;
        Leave();
    }

    // ── The host's lock ─────────────────────────────────────────────────────────────────────────────────────────────

    private SafeFileHandle TurnFile => _turn ?? _file!;

    /// <summary>The host's answer. Only another endpoint's hold is waited for: where another program has locked the whole of the lock file
    /// (<see cref="HostRegionLocks.IsLockedWhole"/>) this process has no lock there.</summary>
    private RegionLockResult Ask(SafeFileHandle file, long offset, bool exclusive, bool wait)
    {
        if (_wholeFile) return WholeFileLock.Ask(file, exclusive, wait);
        var atOnce = AskForTheByte(waits: false);
        if (atOnce != RegionLockResult.Held || !wait) return atOnce;
        return HostRegionLocks.IsLockedWhole(HandleRegionLocks.Host.Open(file, _hostPath, _writable)) ? RegionLockResult.Unavailable : AskForTheByte(waits: true);

        RegionLockResult AskForTheByte(bool waits) =>
            OperatingSystem.IsWindows() ? WindowsByteRangeLocks.Lock(file, offset, 1, exclusive, waits) : OfdRegionLocks.Hold(file, offset, exclusive, waits);
    }

    private void Free(SafeFileHandle file, long offset)
    {
        if (OperatingSystem.IsWindows()) WindowsByteRangeLocks.Unlock(file, offset, 1);
        else if (_wholeFile) WholeFileLock.Free(file);
        else OfdRegionLocks.Release(file, offset, 1);
    }

    /// <summary>Whether a change is waiting for the mutex.</summary>
    internal bool AChangeIsWaiting()
    {
        if (OperatingSystem.IsWindows()) return WindowsByteRangeLocks.HeldExclusivelyByAnother(_file!, TurnByte) != RegionLockResult.Ok;
        if (!_wholeFile) return OfdRegionLocks.HeldByAnother(_file!, TurnByte, against: false) != RegionLockResult.Ok;
        if (Ask(TurnFile, TurnByte, exclusive: false, wait: false) != RegionLockResult.Ok) return true;
        Free(TurnFile, TurnByte);
        return false;
    }
}
