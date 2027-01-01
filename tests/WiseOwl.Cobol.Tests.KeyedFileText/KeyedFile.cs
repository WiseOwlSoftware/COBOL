// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Tests.KeyedFileText;

/// <summary>
/// What a relative or indexed file holds, as text that a person can read and a test can compare: its fixed file attributes (§2023:9.1.6), every record in the order of the prime record key or of the
/// relative record numbers, and for each alternate record key the records in the order of that key.
/// <para>The records are read by the runtime as a program reads them, with START and READ NEXT. Two files with the same text are the same file to every program.</para>
/// <para>A file that is damaged has a text too, which says what is wrong: a record or a key that cannot be read, a page of the file with two owners or none.</para>
/// </summary>
public static class KeyedFile
{
    private const string Name = "F";

    /// <summary>The text of the file at <paramref name="path"/>; null when it is no relative or indexed file. Its lines end at LF, and it is ASCII.</summary>
    public static string? TextOf(string path)
    {
        StoreFormat format;
        FixedFileAttributes? attributes;
        using (var bytes = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
            format = MetaPage.Describes(bytes, out attributes);
        if (format == StoreFormat.Damaged) return "a keyed file whose attributes cannot be read\n";
        if (format != StoreFormat.Described) return null;
        var text = new StringBuilder();
        Describe(text, attributes!);
        if (new Reading(path, attributes!, text).Everything() is { } orders) PagesWithoutOneOwner(path, orders, text);
        return text.ToString();
    }

    private static void Describe(StringBuilder text, FixedFileAttributes attributes)
    {
        text.Append(attributes.Organization).Append(", ").Append(attributes.Varying ? "variable" : "fixed").Append(" records of ");
        if (attributes.MinRecordSize != attributes.MaxRecordSize) text.Append(Number(attributes.MinRecordSize)).Append(" to ");
        text.Append(Number(attributes.MaxRecordSize)).Append(" bytes\n");
        for (int i = 0; i < attributes.Keys.Count; i++)
        {
            var key = attributes.Keys[i];
            text.Append(i == 0 ? "RECORD KEY" : "ALTERNATE RECORD KEY " + Number(i)).Append(": bytes ")
                .AppendJoin(" and ", key.Segments.Select(static s => $"{Number(s.Offset + 1)}-{Number(s.Offset + s.Length)}"))
                .Append(", sequence ").Append(key.Collation);
            if (key.Duplicates) text.Append(", DUPLICATES");
            if (key.Suppress is { } suppress) text.Append(", SUPPRESS WHEN ").Append(Quoted(suppress));
            text.Append('\n');
        }
    }

    /// <summary>One reading of a file, through a connector that is declared as the file describes itself.</summary>
    private sealed class Reading(string path, FixedFileAttributes attributes, StringBuilder text)
    {
        private readonly FileRegistry _files = new();

        /// <summary>Each record by what identifies it: the value of the prime key, or the record number.</summary>
        private readonly Dictionary<string, string> _records = new(StringComparer.Ordinal);

        private bool IsIndexed => attributes.Organization == FixedFileAttributes.Indexed;

        /// <summary>Adds what the file holds. The orders of its keys; null when it cannot be opened.</summary>
        public StoreOrders? Everything()
        {
            // The sequence of a key is recorded as the identity of its weights, and no sequence can be made from that.
            foreach (var key in attributes.Keys)
                if (key.Collation != FixedFileAttributes.NativeFingerprint)
                    throw new NotSupportedException($"a key of {path} has the collating sequence {key.Collation}; a text is made only of a file whose keys have the native sequence");
            Declare();
            _files.Open(Name, FileOpenMode.Input, path, assignDynamic: false, page: null);
            string opened = _files.Status(Name);
            if (opened != "00")
            {
                text.Append("OPEN INPUT answers ").Append(opened).Append('\n');
                return null;
            }
            try
            {
                Records();
                for (int alternate = 0; alternate < attributes.Keys.Count - 1; alternate++) ByAlternate(alternate);
                return ((KeyedConnector)_files.Connectors[Name]).Orders;
            }
            finally { _files.CloseAll(); }
        }

        private void Declare()
        {
            int width = attributes.MaxRecordSize;
            var (min, max) = attributes.Varying ? (attributes.MinRecordSize, attributes.MaxRecordSize) : (-1, -1);
            if (!IsIndexed)
            {
                _files.Registration.RegisterRelative(Name, path, width, optional: false, FileAccessMode.Dynamic, relativeKeyDigits: 18, min, max);
                return;
            }
            _files.Registration.RegisterIndexed(Name, path, width, optional: false, FileAccessMode.Dynamic, [.. attributes.Keys[0].Segments], min, max);
            foreach (var key in attributes.Keys.Skip(1)) _files.Registration.AddAlternateKey(Name, [.. key.Segments], key.Duplicates, suppress: key.Suppress);
        }

        private void Records()
        {
            text.Append("\nRecords:\n");
            int count = 0;
            while (Next(out string record))
            {
                string identity = IsIndexed ? KeyOf(0, record) : _files.Connectors[Name].LastReadRecordId;
                if (!_records.TryAdd(identity, record)) text.Append("the same again: ");
                if (!IsIndexed) text.Append(identity).Append(' ');
                text.Append(Quoted(record)).Append('\n');
                count++;
            }
            text.Append(Number(count)).Append(" records\n");
        }

        /// <summary>The records in the order of an alternate key: its value, and the prime key's of the record that has it. The record itself is there only when it is another than the prime key gives.</summary>
        private void ByAlternate(int alternate)
        {
            text.Append("\nBy ALTERNATE RECORD KEY ").Append(Number(alternate + 1)).Append(":\n");
            int count = 0;
            var lowest = TransferRecord.Undivided(new string('\0', attributes.MaxRecordSize));
            string started = _files.StartIndexed(Name, alternate, ">=", lowest, StartKeyLength.OfWidth(attributes.Keys[alternate + 1].Segments.Sum(static s => s.Length)));
            if (started == "00")
                while (Next(out string record))
                {
                    string prime = KeyOf(0, record);
                    text.Append(Quoted(KeyOf(alternate + 1, record))).Append(" of ").Append(Quoted(prime));
                    if (!_records.TryGetValue(prime, out string? same) || same != record) text.Append(" is another record: ").Append(Quoted(record));
                    text.Append('\n');
                    count++;
                }
            else if (started != "23") text.Append("START answers ").Append(started).Append('\n');
            text.Append(Number(count)).Append(" records\n");
        }

        /// <summary>READ NEXT. False at the end of the file, and at an unsuccessful one, which the text says.</summary>
        private bool Next(out string record)
        {
            string status = _files.ReadShared(Name, previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out record);
            if (status == "10") return false;
            if (status[0] != '0')
            {
                text.Append("READ NEXT answers ").Append(status).Append('\n');
                return false;
            }
            record = record[..Math.Min(record.Length, _files.LastReadLength(Name))];
            return true;
        }

        /// <summary>The value of a key in <paramref name="record"/>; what a short record does not have of it is not there.</summary>
        private string KeyOf(int key, string record) => string.Concat(attributes.Keys[key].Segments.Select(s =>
            record[Math.Min(s.Offset, record.Length)..Math.Min(s.Offset + s.Length, record.Length)]));
    }

    /// <summary>Every page of the file has one owner: a tree, the log, a list, or it is free. What a program reads does not show one that has not. Only a store that may write knows its free pages, so a
    /// copy is opened, and the file is left as it is.</summary>
    private static void PagesWithoutOneOwner(string path, StoreOrders orders, StringBuilder text)
    {
        string copy = Path.GetTempFileName();
        try
        {
            File.Copy(path, copy, overwrite: true);
            using var handle = File.OpenHandle(copy, FileMode.Open, FileAccess.ReadWrite);
            var status = PagedFile.Open(new HandlePageMedium(handle), writable: true, coherent: false, orders, out var store);
            if (status != StoreStatus.Ok)
            {
                text.Append("the pages cannot be read: ").Append(status).Append('\n');
                return;
            }
            try
            {
                var owners = store!.Account();
                for (uint page = 0; page < store.Meta.PageCount; page++)   // the medium can have room behind them that is no page yet
                    if (!owners.ContainsKey(page)) text.Append("page ").Append(Number(page)).Append(" has no owner\n");
            }
            catch (InvalidOperationException twice) { text.Append(twice.Message).Append('\n'); }
            catch (TornPage) { text.Append("a page cannot be read\n"); }
            finally { store!.Pages.CloseCache(); }
        }
        finally { File.Delete(copy); }
    }

    /// <summary>The bytes between quotation marks: a printable character as itself, the quotation mark and the backslash after a backslash, and every other byte as \xHH; HIGH-VALUE is the
    /// byte FF. Twelve or more of one character are \{the character*how many}.</summary>
    public static string Quoted(string bytes)
    {
        var text = new StringBuilder("\"");
        for (int i = 0, run; i < bytes.Length; i += run)
        {
            char c = bytes[i];
            for (run = 1; i + run < bytes.Length && bytes[i + run] == c; run++) { }
            string one = c switch
            {
                '"' or '\\' => "\\" + c,
                >= ' ' and <= '~' => c.ToString(),
                _ => "\\x" + ((byte)c).ToString("X2", CultureInfo.InvariantCulture),
            };
            if (run >= 12) text.Append("\\{").Append(one).Append('*').Append(Number(run)).Append('}');
            else text.Insert(text.Length, one, run);
        }
        return text.Append('"').ToString();
    }

    private static string Number(long value) => value.ToString(CultureInfo.InvariantCulture);
}
