// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>Where the last whole record of a file ends, for whoever is about to add records behind it. A file whose records have a length word can end in one that its writer did not finish: it died in
/// the write (<see cref="RecordFraming.EndsInAnUnfinishedRecord"/>). What was found is kept, so each question reads only what has been added since.</summary>
internal sealed class EndOfTheRecords
{
    private long _end, _wholeLength = -1;

    /// <summary>The end of the last whole record of <paramref name="file"/>, which has <paramref name="length"/> bytes. Nobody may be in the middle of a write at the end of the file. Of the other forms
    /// the end of the file: <see cref="RecordForm.LackingBehind"/> tells what completes a record there, and <see cref="LineEndRule"/> what ends a line. Throws <see cref="TornRecordException"/> for a file
    /// that is damaged.</summary>
    internal long Of(RecordForm.ReadAt file, long length, RecordForm form)
    {
        if (form.Kind is not RecordFormKind.Framed || length == _wholeLength) return length;
        Is(RecordFraming.EndOfTheRecords(file, _end > 0 && _end <= length ? _end : null, length, form), length);
        return _end;
    }

    /// <summary>The last whole record ends at <paramref name="end"/>, in a file of <paramref name="length"/> bytes.</summary>
    internal void Is(long end, long length) => (_end, _wholeLength) = (end, end == length ? length : -1);

    /// <summary>Cut what <paramref name="file"/> has behind <paramref name="end"/>, the end of its last whole record: the record there is nobody's, its writer is dead, and the next one takes its place.
    /// Returns where the last whole record ends then, with nothing behind it. This is the one place that cuts an unfinished record off. The end of the file is held, which keeps the writers of this
    /// runtime away and no other tool: one that is still copying the file shows the same picture. So the file is watched first, for two seconds, and cut only when its length has stood still. One that
    /// grows is not cut: when its last record is whole meanwhile the answer is its end, and otherwise an <see cref="IOException"/> says that no record can be added now.</summary>
    /// <param name="file">The handle that cuts.</param>
    /// <param name="end">Where the last whole record ends as <paramref name="endOf"/> found it.</param>
    /// <param name="endOf">Finds it again in a file of another length.</param>
    /// <param name="hostPath">The file's path, for the report.</param>
    /// <param name="sync">Brings the file to the medium at once: after a power failure the rest would be found again, behind what was written over its first bytes.</param>
    internal static long Cut(FileStream file, long end, Func<long, long> endOf, string hostPath, Action sync)
    {
        long length = file.Length;
        bool hasGrown = false;
        for (int wait = 1; wait <= LongestWaitBeforeACut; wait *= 2)
        {
            if (Pause.Value is { } pause) pause(wait);
            else Thread.Sleep(wait);
            if (file.Length is var now && now == length) continue;
            (length, hasGrown) = (now, true);
            try
            {
                end = endOf(length);
                if (end == length) return length;
            }
            catch (TornRecordException) { }   // in the middle of what is being written
        }
        if (hasGrown) throw new IOException($"'{hostPath}' ends in an unfinished record and is being written by another program: no record can be added behind it");
        file.SetLength(end);
        sync();
        LostRecords.ReportUnfinishedRecord(hostPath, length - end);
        return end;
    }

    /// <summary>The last and longest of the doubling waits before a cut, in milliseconds. They are two seconds together, twice as long as a reader waits, because a cut cannot be taken back.</summary>
    private const int LongestWaitBeforeACut = 1024;

    /// <summary>How a test waits, which is told the milliseconds; null for a sleep.</summary>
    internal static readonly AsyncLocal<Action<int>?> Pause = new();

    /// <summary>The bytes of <paramref name="file"/> by their place.</summary>
    internal static RecordForm.ReadAt Places(FileStream file) => (at, into) =>
    {
        file.Position = at;
        return file.ReadAtLeast(into, into.Length, throwOnEndOfStream: false);
    };
}
