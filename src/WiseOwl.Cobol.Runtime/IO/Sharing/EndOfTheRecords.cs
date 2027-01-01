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
        Is(RecordFraming.EndOfTheRecords(file, _end <= length ? _end : 0, length, form), length);
        return _end;
    }

    /// <summary>The last whole record ends at <paramref name="end"/>, in a file of <paramref name="length"/> bytes.</summary>
    internal void Is(long end, long length) => (_end, _wholeLength) = (end, end == length ? length : -1);

    /// <summary>Cut what <paramref name="file"/> has behind <paramref name="end"/>, the end of its last whole record: the record there is nobody's, its writer is dead, and the next one takes its place.
    /// The end of the file is held. <paramref name="sync"/> brings the file to the medium at once: after a power failure the rest would be found again, behind what was written over its first bytes.</summary>
    internal static void Cut(FileStream file, long end, string hostPath, Action sync)
    {
        long rest = file.Length - end;
        file.SetLength(end);
        sync();
        LostRecords.ReportUnfinishedRecord(hostPath, rest);
    }

    /// <summary>The bytes of <paramref name="file"/> by their place.</summary>
    internal static RecordForm.ReadAt Places(FileStream file) => (at, into) =>
    {
        file.Position = at;
        return file.ReadAtLeast(into, into.Length, throwOnEndOfStream: false);
    };
}
