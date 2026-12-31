// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>
/// A file connector of the reference: the statements on a relative or an indexed file as the general rules of ISO/IEC 1989:2023 state them, each rule
/// cited where it is written. It is made to be read against the clauses, not to be fast.
/// <para>Where the standard leaves something to the implementor, the choice is the one docs/conformance records: the order in which the conditions of
/// one statement are tested (DOC-A.1-104), a permanent error that stays in effect until the CLOSE (DOC-A.1-105), and 2 147 483 647 as the highest
/// relative record number (DOC-A.1-107).</para>
/// </summary>
internal sealed class ReferenceConnector(string name, ReferenceFile file, Declaration declared)
{
    /// <summary>§2023:9.1.11, the conditions the file position indicator can hold, and what established the value in it.</summary>
    private enum Position { NoValidRecord, OptionalFileNotPresent, NoNextOrPrevious, AfterOpen, AfterStart, AfterRead }

    /// <summary>The whole state of the connector; <c>Opening</c> counts its OPEN statements, so it says by which of them it is open.</summary>
    private sealed record State(int Opening, FileOpenMode? Mode, Position At, int KeyOfReference, string Value, long Arrival, long Number,
        bool LastReadOrStartFailed, ReferenceRecord? JustRead, string? HighestWritten, long LastNumberWritten, string? Permanent, string Status, bool RefusedAtLockLimit = false);

    private static readonly State Closed = new(0, null, Position.NoValidRecord, 0, "", 0, 0, false, null, null, 0, null, "00");

    private State _s = Closed;

    private int _openings;

    /// <summary>The records this connector holds locked: relative record numbers, or prime record keys.</summary>
    private HashSet<object> _locks = [];

    public string Name => name;

    /// <summary>Whether the next sequential WRITE after an OPEN OUTPUT of a relative file has the number of a record that is there: another connector wrote it.</summary>
    public bool NextNumberIsTaken => !file.Shape.Indexed && declared.Access is FileAccessMode.Sequential && _s.Mode is FileOpenMode.Output
        && file.First(0, r => r.Number > _s.LastNumberWritten) is not null;

    /// <summary>Whether the last READ was by an alternate key without DUPLICATES and <paramref name="image"/> has the value of that key in the record it made
    /// available.</summary>
    public bool StandsAtUniqueValueOf(string image)
    {
        if (_s.At is not Position.AfterRead || _s.KeyOfReference == 0 || image.Length < file.Shape.Minimum) return false;
        var key = file.Shape.Keys[_s.KeyOfReference];
        return !key.Duplicates && key.Compare(key.Of(image), _s.Value) == 0;
    }

    /// <summary>Whether a READ was refused with '54' since the file position indicator was set.</summary>
    public bool RefusedAtLockLimit => _s.RefusedAtLockLimit;

    /// <summary>Whether the connector is open on an optional file that was not present.</summary>
    public bool WithoutFile => _s.At is Position.OptionalFileNotPresent;

    public Declaration Declared => declared;

    public FileOpenMode? Mode => _s.Mode;

    public string Status => _s.Status;

    /// <summary>The record the next sequential REWRITE or DELETE names, when the last statement was a successful READ.</summary>
    public ReferenceRecord? JustRead => _s.JustRead;

    /// <summary>What a COMMIT keeps for the ROLLBACK (§2023:14.9.36.4 GR3).</summary>
    public object Save() => _s;

    /// <summary>§2023:14.9.36.4 GR3: open or closed as at the COMMIT. The text does not name the file position indicator, and docs/conformance (A.4.3,
    /// determination h) says: a connector that stayed open keeps the one it has (§2023:9.1.11), one that is opened again gets the one of the COMMIT, and
    /// the next sequential WRITE goes where it would have gone then. The last statement executed on a connector that is opened again was the CLOSE, so a
    /// sequential REWRITE or DELETE has no READ before it (§2023:9.1.13.7 3)), and a permanent error ended with that CLOSE (DOC-A.1-105).</summary>
    public void Restore(object state)
    {
        var then = (State)state;
        _s = _s.Mode is not null && _s.Opening == then.Opening
            ? _s with { HighestWritten = then.HighestWritten, LastNumberWritten = then.LastNumberWritten, Status = then.Status }
            : then with { JustRead = null, Permanent = null };
        _locks = [];   // §2023:9.1.16: "A ROLLBACK statement releases all record locks"
        file.Openers.Remove(this);
        if (_s.Mode is not null && _s.At != Position.OptionalFileNotPresent) file.Openers.Add(this);
    }

    /// <summary>Whether a ROLLBACK to <paramref name="state"/> opens the connector again on an optional file that was not present then and is now.</summary>
    public bool WouldFindItsFile(object state) =>
        (State)state is { At: Position.OptionalFileNotPresent } then && file.Present && !(_s.Mode is not null && _s.Opening == then.Opening);

    /// <summary>Whether the next record locked would be one more than a connector can lock.</summary>
    public bool AtLockLimit => LockLimitReached(this);   // no record is the connector itself

    public bool HoldsLocks => _locks.Count > 0;

    public void ReleaseLocks() => _locks = [];

    private Answer End(Answer answer)
    {
        _s = _s with { Status = answer.Status };
        return answer;
    }

    private Answer End(string status) => End(new Answer(status));

    // ── OPEN and CLOSE ──────────────────────────────────────────────────────────────────────────────────────────

    public Answer Open(FileOpenMode mode)
    {
        if (_s.Permanent is { } p) return End(p);
        if (_s.Mode is not null) return EndOther("41");                                                   // §2023:14.9.27.4 GR2
        if (!file.Present && mode is not FileOpenMode.Output && !declared.Optional) return End("35");     // Table 18
        if (file.Present && !file.Openers.TrueForAll(o => Admits(declared.Sharing, mode, o.Declared.Sharing, o.Mode!.Value))) return End("61");
        string status = !file.Present && mode is not FileOpenMode.Output ? "05" : "00";                   // §2023:9.1.13.2 4) a)
        var at = mode is FileOpenMode.Input or FileOpenMode.IO ? Position.AfterOpen : Position.NoValidRecord;
        if (mode is FileOpenMode.Output || !file.Present && mode is not FileOpenMode.Input)
        {
            file.Present = true;
            file.Records = [];                                                                            // GR17, GR18
        }
        else if (!file.Present) at = Position.OptionalFileNotPresent;                                     // GR13
        var last = mode is FileOpenMode.Extend ? file.First(0, _ => true, reverse: true) : null;          // GR15
        _s = Closed with
        {
            Opening = ++_openings, Mode = mode, At = at, Number = 1,                                                             // GR14
            HighestWritten = last is not null && file.Shape.Indexed ? file.ValueOf(0, last) : null,
            Status = status,
        };
        if (at != Position.OptionalFileNotPresent) file.Openers.Add(this);
        return new Answer(status);
    }

    /// <summary>Table 19 of §2023:14.9.27.4: whether an OPEN is admitted beside a connector that is open.</summary>
    private static bool Admits(FileSharing sharing, FileOpenMode mode, FileSharing existing, FileOpenMode existingMode) =>
        sharing is not FileSharing.NoOther && existing is not FileSharing.NoOther && mode is not FileOpenMode.Output
        && (existing is FileSharing.AllOther || mode is FileOpenMode.Input) && (sharing is FileSharing.AllOther || existingMode is FileOpenMode.Input);

    public Answer Close()
    {
        if (_s.Mode is null) return End("42");                                                            // §2023:14.9.6.4 GR1
        file.Openers.Remove(this);
        _locks = [];                                                                                      // §2023:9.1.16
        _s = Closed;
        return new Answer("00");
    }

    // ── READ (§2023:14.9.30.4) ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>Format 1, READ NEXT and READ PREVIOUS.</summary>
    public Answer ReadNext(bool previous, FileRecordLock phrase, bool ignoringLock)
    {
        if (ReadRefused() is { } refused) return refused;
        if (_s.LastReadOrStartFailed) return Failed("46");                                                // GR21, first sentence
        if (_s.At is Position.OptionalFileNotPresent) return Failed("10");
        if (_s.At is Position.NoNextOrPrevious) return Failed("10", Position.NoNextOrPrevious);
        var found = file.Shape.Indexed ? NextIndexed(previous) : NextRelative(previous);
        if (found is null) return Failed("10", Position.NoNextOrPrevious);                                // GR24
        if (Conflicts(found, phrase, ignoringLock) is { } conflict) return Conflict(conflict);            // before '14': DOC-A.1-104
        if (!file.Shape.Indexed && TooLargeForItsKey(found.Number)) return Failed("14", Position.NoNextOrPrevious);   // GR21, relative d)
        return MadeAvailable(found, _s.KeyOfReference, phrase, ignoringLock, sequential: true, previous);
    }

    /// <summary>GR21, relative b) (<i>"the first existing record that is selected is made available, regardless of whether NEXT or PREVIOUS is
    /// specified"</i>) and c).</summary>
    private ReferenceRecord? NextRelative(bool previous) => _s.At is Position.AfterOpen or Position.AfterStart
        ? file.First(0, r => r.Number >= _s.Number)
        : file.First(0, r => previous ? r.Number < _s.Number : r.Number > _s.Number, previous);

    private ReferenceRecord? NextIndexed(bool previous)
    {
        int k = _s.KeyOfReference;
        var key = file.Shape.Keys[k];
        return _s.At switch
        {
            Position.AfterOpen => previous ? null : file.First(k, _ => true),                             // GR21 d) 1 (GR14: the lowest value) and d) 3
            Position.AfterStart => file.First(k, r =>                                                     // d) 1 and d) 2
                key.Compare(file.ValueOf(k, r), _s.Value) is var c && (previous ? c <= 0 : c >= 0), previous),
            _ => file.First(k, r =>                                                                       // e), and f) for a key with duplicates
            {
                int c = key.Compare(file.ValueOf(k, r), _s.Value);
                if (c == 0 && key.Duplicates) c = r.Arrivals[k].CompareTo(_s.Arrival);
                return previous ? c < 0 : c > 0;
            }, previous),
        };
    }

    /// <summary>Format 2, the random READ by <paramref name="number"/>, or by the value key <paramref name="key"/> has in <paramref name="area"/>.</summary>
    public Answer ReadKey(int key, string area, long number, FileRecordLock phrase, bool ignoringLock)
    {
        if (ReadRefused() is { } refused) return refused;
        if (_s.At is Position.OptionalFileNotPresent) return Failed("23");   // GR28
        ReferenceRecord? found;
        if (!file.Shape.Indexed) found = file.First(0, r => r.Number == number);                          // GR29
        else
        {
            string value = file.Shape.Keys[key].Of(area);
            found = file.First(key, r => file.Shape.Keys[key].Compare(file.ValueOf(key, r), value) == 0);   // GR32: the first that was released
        }
        if (found is null) return Failed("23");
        if (Conflicts(found, phrase, ignoringLock) is { } conflict) return Conflict(conflict);
        return MadeAvailable(found, key, phrase, ignoringLock, sequential: false, previous: false);
    }

    private Answer? ReadRefused()
    {
        ReleaseSingleLock();
        if (_s.Permanent is { } p) return Failed(p);
        if (_s.Mode is not (FileOpenMode.Input or FileOpenMode.IO)) return EndOther("47");                // GR2
        return null;
    }

    private Answer MadeAvailable(ReferenceRecord found, int key, FileRecordLock phrase, bool ignoringLock, bool sequential, bool previous)
    {
        string value = file.Shape.Indexed ? file.ValueOf(key, found) : "";
        long arrival = file.Shape.Indexed ? found.Arrivals[key] : 0;
        bool duplicate = false;
        if (sequential && key > 0)                                                                        // GR27
        {
            var by = file.Shape.Keys[key];
            duplicate = file.First(key, r => by.Compare(file.ValueOf(key, r), value) == 0
                && (previous ? r.Arrivals[key] < arrival : r.Arrivals[key] > arrival)) is not null;
        }
        if (Locking && phrase is FileRecordLock.WithNoLock) _locks.Remove(Identity(found));               // GR11 b)
        else if (TakesLock(phrase, ignoringLock)) _locks.Add(Identity(found));                            // GR11 c), d)
        _s = _s with
        {
            At = Position.AfterRead, KeyOfReference = key, Value = value, Arrival = arrival, Number = found.Number,   // GR21 g), relative f), GR29, GR32
            LastReadOrStartFailed = false, JustRead = found, RefusedAtLockLimit = false,
        };
        return End(new Answer(duplicate ? "02" : "00", found.Image, found.Number));
    }

    /// <summary>GR18 and GR24 b), and §2023:14.9.41.4 GR7: what an unsuccessful READ or START leaves. That the optional file of this OPEN is not present stays
    /// true whatever a statement leaves (Table 18: the first read, and by GR28 and §2023:14.9.41.4 GR5 every random READ and START, finds it so).</summary>
    private Answer Failed(string status, Position at = Position.NoValidRecord)
    {
        if (_s.At is Position.OptionalFileNotPresent) at = Position.OptionalFileNotPresent;
        _s = _s with { At = at, KeyOfReference = 0, LastReadOrStartFailed = true, JustRead = null };
        return End(status);
    }

    /// <summary>GR10: the file position indicator and the key of reference are unchanged, so the statement can be executed again.</summary>
    private Answer Conflict(string status)
    {
        _s = _s with { RefusedAtLockLimit = _s.RefusedAtLockLimit || status == "54" };
        return EndOther(status);
    }

    /// <summary>The record operation conflict (§2023:9.1.13.8) a READ of <paramref name="found"/> meets. The text gives no order for a record that another
    /// connector has locked when this one also has no lock left to give; the runtime names its own limit first.</summary>
    private string? Conflicts(ReferenceRecord found, FileRecordLock phrase, bool ignoringLock) =>
        TakesLock(phrase, ignoringLock) && LockLimitReached(Identity(found)) ? "54" : LockedByAnother(found) && !ignoringLock ? "51" : null;

    private bool TakesLock(FileRecordLock phrase, bool ignoringLock) =>
        Locking && !ignoringLock && (declared.LockMode is FileLockMode.Automatic ? phrase is not FileRecordLock.WithNoLock : phrase is FileRecordLock.WithLock);

    private bool TooLargeForItsKey(long number) =>
        declared.RelativeKeyDigits > 0 && number.ToString(CultureInfo.InvariantCulture).Length > declared.RelativeKeyDigits;

    // ── START (§2023:14.9.41.4) ─────────────────────────────────────────────────────────────────────────────────

    /// <summary>START with a KEY phrase: relation <paramref name="op"/> with <paramref name="number"/>, or with the first <paramref name="length"/>
    /// characters of key <paramref name="key"/> in <paramref name="area"/>.</summary>
    public Answer Start(int key, string op, string area, int length, long number)
    {
        if (StartRefused() is { } refused) return refused;
        bool reverse = op[0] == '<';                                                                      // GR9 a), b); GR17 c), d)
        bool Holds(int c) => op switch { "==" => c == 0, ">" => c > 0, ">=" => c >= 0, "<" => c < 0, _ => c <= 0 };
        if (!file.Shape.Indexed) return Started(file.First(0, r => Holds(r.Number.CompareTo(number)), reverse), 0);
        var by = file.Shape.Keys[key];
        if (length < 1 || length > by.Length) return Failed("23");                                        // GR14
        string operand = by.Of(area)[..length];                                                           // GR17 a), b)
        return Started(file.First(key, r => Holds(by.Compare(file.ValueOf(key, r)[..length], operand)), reverse), key);   // GR17 e)
    }

    public Answer StartFirstLast(bool last) =>                                                            // GR11, GR12, GR18, GR19
        StartRefused() ?? Started(file.First(0, _ => true, last), 0);

    private Answer? StartRefused()
    {
        if (_s.Permanent is { } p) return Failed(p);
        if (_s.Mode is not (FileOpenMode.Input or FileOpenMode.IO)) return EndOther("47");                // GR1
        if (_s.At is Position.OptionalFileNotPresent) return Failed("23");   // GR5
        return null;
    }

    private Answer Started(ReferenceRecord? found, int key)
    {
        if (found is null) return Failed("23");
        _s = _s with
        {
            At = Position.AfterStart, KeyOfReference = key, Value = file.Shape.Indexed ? file.ValueOf(key, found) : "", Number = found.Number,
            LastReadOrStartFailed = false, JustRead = null, RefusedAtLockLimit = false,
        };
        return End("00");
    }

    // ── WRITE (§2023:14.9.51.4), REWRITE (§2023:14.9.35.4), DELETE (§2023:14.9.10.4) ────────────────────────────

    public Answer Write(string image, long number, FileRecordLock phrase)
    {
        ReleaseSingleLock();
        if (_s.Permanent is { } p) return End(p);
        bool sequential = declared.Access is FileAccessMode.Sequential;
        if (sequential ? _s.Mode is not (FileOpenMode.Output or FileOpenMode.Extend) : _s.Mode is not (FileOpenMode.Output or FileOpenMode.IO))
            return EndOther("48");                                                                        // GR3
        if (image.Length < file.Shape.Minimum || image.Length > file.Shape.Maximum) return EndOther("44");   // GR14
        bool duplicate = false;
        ReferenceRecord written;
        if (file.Shape.Indexed)
        {
            var prime = file.Shape.Keys[0];
            string value = prime.Of(image);
            if (sequential && _s.HighestWritten is { } highest && prime.Compare(value, highest) <= 0) return EndOther("21");   // GR38, GR42 a)
            if (file.First(0, r => prime.Compare(file.ValueOf(0, r), value) == 0) is not null) return EndOther("22");         // GR42 b)
            if (AlternateRefused(image, replaced: null, out duplicate)) return EndOther("22");            // GR42 c)
            if (phrase is FileRecordLock.WithLock && LockLimitReached(Identity(new ReferenceRecord(0, image, [])))) return EndOther("54");
            _s = _s with { HighestWritten = value };
            long arrival = file.NextArrival();
            written = new ReferenceRecord(0, image, [.. file.Shape.Keys.Select(_ => arrival)]);           // GR40
        }
        else
        {
            if (sequential)                                                                               // GR29 a), GR30
            {
                long highest = _s.Mode is FileOpenMode.Extend ? file.First(0, _ => true, reverse: true)?.Number ?? 0 : 0;
                number = Math.Max(_s.LastNumberWritten, highest) + 1;
                if (TooLargeForItsKey(number)) return EndOther("24");                                     // GR33 c)
            }
            else if (number is < 1 or > int.MaxValue)                                                     // GR29 b)
            {
                _s = _s with { Permanent = "34" };
                return EndOther("34");
            }
            if (file.First(0, r => r.Number == number) is not null) return EndOther("22");                // GR33 a)
            if (phrase is FileRecordLock.WithLock && LockLimitReached(number)) return EndOther("54");
            written = new ReferenceRecord(number, image, []);
            _s = _s with { LastNumberWritten = number };
        }
        file.Records.Add(written);
        if (Locking && phrase is FileRecordLock.WithLock) _locks.Add(Identity(written));                  // GR11
        return EndOther(duplicate ? "02" : "00", sequential ? written.Number : 0);
    }

    public Answer Rewrite(string image, long number, FileRecordLock phrase)
    {
        if (MutationRefused(image, number, out var target) is { } refused) return refused;
        if (image.Length < file.Shape.Minimum || image.Length > file.Shape.Maximum) return EndOther("44");   // GR20
        if (file.Shape.Indexed && declared.Access is FileAccessMode.Sequential
            && file.Shape.Keys[0].Compare(file.Shape.Keys[0].Of(image), file.ValueOf(0, _s.JustRead!)) != 0) return EndOther("21");   // GR22
        if (target is null) return EndOther("23");                                                        // GR21, GR23
        if (AlternateRefused(image, target, out bool duplicate)) return EndOther("22");                   // GR25 c)
        if (phrase is FileRecordLock.WithLock && LockLimitReached(Identity(target))) return EndOther("54");
        long arrival = file.NextArrival();
        var replacing = target with
        {
            Image = image,
            Arrivals = [.. target.Arrivals.Select((was, k) => k > 0 && Changed(k, image, target) ? arrival : was)],   // GR24 a), b)
        };
        file.Records[file.Records.IndexOf(target)] = replacing;
        if (Locking)                                                                                      // GR12
        {
            if (phrase is FileRecordLock.WithLock) _locks.Add(Identity(replacing));
            else if (!declared.Multiple || phrase is FileRecordLock.WithNoLock) _locks.Remove(Identity(replacing));
        }
        return EndOther(duplicate ? "02" : "00");
    }

    public Answer Delete(string area, long number)
    {
        if (MutationRefused(area, number, out var target) is { } refused) return refused;
        if (target is null) return EndOther("23");                                                        // GR3, GR4
        file.Records.Remove(target);
        _locks.Remove(Identity(target));                                                                  // GR7 a) 1, b)
        return EndOther("00");
    }

    /// <summary>What REWRITE and DELETE have in common: the open mode, the READ that sequential access needs before them, the record they name and
    /// another connector's lock on it.</summary>
    private Answer? MutationRefused(string area, long number, out ReferenceRecord? target)
    {
        target = null;
        var held = _locks;
        ReleaseSingleLock();
        if (_s.Permanent is { } p) return End(p);
        if (_s.Mode is not FileOpenMode.IO) return EndOther("49");                                        // §2023:14.9.35.4 GR3, §2023:14.9.10.4 GR1
        if (declared.Access is FileAccessMode.Sequential)
        {
            if (_s.JustRead is not { } read) return EndOther("43");                                       // §2023:14.9.35.4 GR5, §2023:14.9.10.4 GR2
            target = file.First(0, r => Identity(r).Equals(Identity(read)));                              // gone when another connector deleted it
        }
        else if (file.Shape.Indexed)
        {
            string value = file.Shape.Keys[0].Of(area);
            target = file.First(0, r => file.Shape.Keys[0].Compare(file.ValueOf(0, r), value) == 0);
        }
        else target = file.First(0, r => r.Number == number);
        // the lock on the record itself goes only when the statement completes: §2023:14.9.35.4 GR12 a), §2023:14.9.10.4 GR7 a)
        if (target is not null && held.Contains(Identity(target))) _locks.Add(Identity(target));
        return target is not null && LockedByAnother(target) ? EndOther("51") : null;                     // §2023:14.9.35.4 GR11, §2023:14.9.10.4 GR6
    }

    /// <summary>Whether an alternate key without DUPLICATES would have a value twice; <paramref name="duplicate"/>: whether the record creates a duplicate
    /// value of a key that allows it (§2023:9.1.13.2 2) c)). A value the REWRITE does not change creates nothing.</summary>
    private bool AlternateRefused(string image, ReferenceRecord? replaced, out bool duplicate)
    {
        duplicate = false;
        bool refused = false;
        for (int k = 1; k < file.Shape.Keys.Length; k++)
        {
            var key = file.Shape.Keys[k];
            string value = key.Of(image);
            if (key.Suppressed(value) || replaced is not null && !Changed(k, image, replaced)) continue;   // GR41; GR24
            if (file.First(k, r => !ReferenceEquals(r, replaced) && key.Compare(file.ValueOf(k, r), value) == 0) is null) continue;
            if (key.Duplicates) duplicate = true;
            else refused = true;
        }
        return refused;
    }

    /// <summary>§2023:14.9.35.4 GR24, last paragraph: <i>"The comparison used for determining changes to the key is based on the collating sequence"</i>.</summary>
    private bool Changed(int key, string image, ReferenceRecord record) =>
        file.Shape.Keys[key].Compare(file.Shape.Keys[key].Of(image), file.ValueOf(key, record)) != 0;

    /// <summary>The end of a statement that made no record available: it leaves the file position indicator as it is (§2023:9.1.11), and a REWRITE or a
    /// DELETE in sequential access after it has no READ before it (§2023:9.1.13.7 3)).</summary>
    private Answer EndOther(string status, long number = 0)
    {
        _s = _s with { JustRead = null };
        return End(new Answer(status, null, number));
    }

    // ── Record locks (§2023:9.1.16) ─────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:12.4.5.9.4 GR6, of single record locking: <i>"Execution of any I-O statement except START releases any previously locked record in
    /// that file for that file connector."</i></summary>
    private void ReleaseSingleLock()
    {
        if (!declared.Multiple) _locks = [];
    }

    /// <summary>§2023:12.4.5.9.4 GR1 and GR3.</summary>
    private bool Locking => declared.LockMode is not FileLockMode.None && declared.Sharing is not FileSharing.NoOther;

    /// <summary>The record as a lock names it: two prime key values that the collating sequence holds equal are one.</summary>
    private object Identity(ReferenceRecord record)
    {
        if (!file.Shape.Indexed) return record.Number;
        var key = file.Shape.Keys[0];
        return string.Join(',', file.ValueOf(0, record).Select(c => key.Order is null ? c : key.Order[c]));
    }

    /// <summary>§2023:12.4.5.9.4 GR7: <i>"Any I-O statement that attempts to obtain a record lock that would exceed either limit is unsuccessful"</i>; 15 is the
    /// implementor's limit for a file connector, tested when the statement has passed its other rules (DOC-A.1-104). A run unit's changes under commit control
    /// are held without one.</summary>
    private bool LockLimitReached(object record) => Locking && !declared.CommitControlled && _locks.Count >= 15 && !_locks.Contains(record);

    private bool LockedByAnother(ReferenceRecord record) =>
        file.Openers.Exists(o => !ReferenceEquals(o, this) && o._locks.Contains(Identity(record)));
}
