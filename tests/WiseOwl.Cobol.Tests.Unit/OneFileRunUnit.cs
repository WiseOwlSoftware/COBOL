// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A run unit that has one plain file open, which others may have open too, and commits changes to it: the runtime's parts of a COMMIT without a connector.</summary>
internal sealed class OneFileRunUnit
{
    private readonly RunUnitChanges _changes;
    private readonly string _path;
    private readonly RecordFormKind _kind;
    private bool _isOpen = true;
    private long _order;

    /// <summary>The run unit has the file at <paramref name="path"/> open. A <see cref="RecordFormKind.Fixed"/> record has four bytes.</summary>
    internal OneFileRunUnit(string path, FaultHostMedium medium, RecordFormKind kind = RecordFormKind.Fixed)
    {
        (_path, Medium, _kind) = (path, medium, kind);
        _changes = new(medium, () => ++_order) { IsInUse = _ => _isOpen };
    }

    internal FaultHostMedium Medium { get; }

    /// <summary><paramref name="records"/>, each of four characters, as they lie in a file.</summary>
    internal static byte[] Bytes(RecordFormKind kind, params IEnumerable<string> records) => [.. records.SelectMany(record =>
    {
        byte[] text = Encoding.Latin1.GetBytes(record), head = new byte[4];
        BinaryPrimitives.WriteInt32LittleEndian(head, text.Length);
        return kind switch { RecordFormKind.Framed => [.. head, .. text], RecordFormKind.Lines => [.. text, (byte)'\n'], _ => text };
    })];

    /// <summary>The transaction's changes, begun with this call unless they were.</summary>
    internal FileChanges Begin()
    {
        var file = _changes.Begin(_path, HostFile.IdentityAt(_path));
        file.AdmitsAnotherWriter = true;
        file.Log.Form(new(_kind, _kind is RecordFormKind.Fixed ? 4 : 0));
        if (_kind is RecordFormKind.Lines) file.Log.LineEnd(new([(byte)'\n'], FormFeedEnds: false));
        return file;
    }

    /// <summary>OPEN OUTPUT: what the file holds is replaced.</summary>
    internal void Replace()
    {
        var file = Begin();
        file.NoteTheReplacement(_changes.Id);
        file.Log.Replaced(new(LoggedOrganization.Plain, new FileInfo(_path).Length, NewContentName: null));
        Begin();
    }

    internal void Write(params IEnumerable<string> records)
    {
        foreach (string record in records) Begin().Log.Appended(Bytes(_kind, record));
    }

    internal CommitProgress Commit(params string[] records) => Commit(static _ => { }, records);

    internal CommitProgress Commit(Action<ChangeBuffer> more, params string[] records)
    {
        var file = Begin();
        more(file.Log);
        Write(records);
        var commit = new RunUnitCommit(Medium, _changes.Logs, _changes.Id, [new LoggedCommitPart(Medium, file, () => null, () => null, () => { })]);
        var progress = commit.Run();
        for (int again = 0; again < 3 && progress is CommitProgress.Unknown or CommitProgress.Owed; again++) progress = commit.Continue();
        if (progress is CommitProgress.Refused) file.RemoveTheNote();
        _changes.End(file);
        _changes.NextTransaction();
        return progress;
    }

    internal void Close()
    {
        _isOpen = false;
        _changes.LeaveTheClosed();
    }
}
