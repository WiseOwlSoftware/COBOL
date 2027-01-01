// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.KeyedFileText;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// A relative or indexed file that a NIST program writes is compared as the text of what it holds (<see cref="KeyedFile.TextOf"/>). These tests show that the text has everything a program can find in the
/// file: a file that differs in one thing has another text, two files that differ in their bytes alone have the same one, and a damaged file is never equal to a sound one.
/// </summary>
public sealed class NistKeyedFilesTests
{
    /// <summary>A file of records of eight bytes: a key of two, an alternate key of two, and four more.</summary>
    private sealed record Made
    {
        public bool Indexed { get; init; } = true;
        public int Width { get; init; } = 8;
        public int Shortest { get; init; } = -1;
        public KeySegment Prime { get; init; } = new(0, 2);
        public KeySegment Alternate { get; init; } = new(2, 2);
        public bool Duplicates { get; init; } = true;
        public string? Suppress { get; init; }
        public int Alternates { get; init; } = 1;

        /// <summary>What is written, in this order; a relative record has its number before a colon.</summary>
        public string[] Records { get; init; } = ["01BBaaaa", "03AAcccc", "02BBbbbb"];
    }

    private static readonly Made Relative = new() { Indexed = false, Records = ["1:aaaaaaaa", "4:dddddddd", "2:bbbbbbbb"] };

    private static FileRegistry Declared(string path, Made made)
    {
        var files = new FileRegistry();
        int longest = made.Shortest < 0 ? -1 : made.Width;
        if (!made.Indexed)
            files.Registration.RegisterRelative("F", path, made.Width, optional: false, FileAccessMode.Dynamic, relativeKeyDigits: 4, made.Shortest, longest);
        else
        {
            files.Registration.RegisterIndexed("F", path, made.Width, optional: false, FileAccessMode.Dynamic, [made.Prime], made.Shortest, longest);
            for (int i = 0; i < made.Alternates; i++)
                files.Registration.AddAlternateKey("F", [made.Alternate with { Offset = made.Alternate.Offset + 2 * i }], made.Duplicates, suppress: made.Suppress);
        }
        return files;
    }

    private static void Open(FileRegistry files, string path, FileOpenMode mode)
    {
        files.Open("F", mode, path, assignDynamic: false, page: null);
        Assert.Equal("00", files.Status("F"));
    }

    private static string Write(FileRegistry files, Made made, string record)
    {
        if (made.Indexed) return files.Connectors["F"].WriteOperation(record, record.Length, null, default, null, nationalRecord: false);
        int colon = record.IndexOf(':');
        files.SetRelativeKey("F", long.Parse(record[..colon], System.Globalization.CultureInfo.InvariantCulture));
        return files.Connectors["F"].WriteOperation(record[(colon + 1)..], record.Length - colon - 1, null, default, null, nationalRecord: false);
    }

    private static void Make(string path, Made made)
    {
        var files = Declared(path, made);
        Open(files, path, FileOpenMode.Output);
        foreach (string record in made.Records) Assert.StartsWith("0", Write(files, made, record));
        files.CloseAll();
    }

    private static void In(Action<string> test)
    {
        string dir = ScratchDirectory.Create("nistkeyed");
        try { test(dir); }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>What the grading finds when a program wrote <paramref name="written"/> and its golden was made of <paramref name="golden"/>.</summary>
    private static IReadOnlyList<string> Graded(string dir, Action<string> golden, Action<string> written)
    {
        string goldens = Path.Combine(dir, "golden"), first = Path.Combine(dir, "first"), second = Path.Combine(dir, "second");
        Directory.CreateDirectory(first);
        Directory.CreateDirectory(second);
        var nothing = new Dictionary<string, long>();
        golden(Path.Combine(first, "tf024.txt"));
        NistOutputs.Capture(goldens, NistOutputs.Written(first, nothing, reportName: null));
        written(Path.Combine(second, "tf024.txt"));
        return NistOutputs.Grade(NistOutputs.Written(second, nothing, reportName: null), goldens);
    }

    /// <summary>The records by the prime key, and by the alternate key with equal values in the order in which they were written (§2023:14.9.30.4 GR21).</summary>
    [Fact]
    public void The_text_of_an_indexed_file_has_its_attributes_its_records_and_their_order_by_each_alternate_key() => In(dir =>
    {
        string path = Path.Combine(dir, "f");
        Make(path, new() { Records = ["02BB\"\\bb", "03AA\0\uFFFFcc", "01BBaaaa"], Suppress = "ZZ" });
        Assert.Equal("""
            INDEXED, fixed records of 8 bytes
            RECORD KEY: bytes 1-2, sequence NATIVE
            ALTERNATE RECORD KEY 1: bytes 3-4, sequence NATIVE, DUPLICATES, SUPPRESS WHEN "ZZ"

            Records:
            "01BBaaaa"
            "02BB\"\\bb"
            "03AA\x00\xFFcc"
            3 records

            By ALTERNATE RECORD KEY 1:
            "AA" of "03"
            "BB" of "02"
            "BB" of "01"
            3 records

            """.ReplaceLineEndings("\n"), KeyedFile.TextOf(path));
    });

    [Fact]
    public void The_text_of_a_relative_file_has_each_record_with_its_number() => In(dir =>
    {
        string path = Path.Combine(dir, "f");
        Make(path, Relative with { Shortest = 2, Width = 40, Records = ["1:aa", "7:" + new string('g', 40), "3:c c"] });
        Assert.Equal("""
            RELATIVE, variable records of 2 to 40 bytes

            Records:
            1 "aa"
            3 "c c"
            7 "\{g*40}"
            3 records

            """.ReplaceLineEndings("\n"), KeyedFile.TextOf(path));
    });

    public static TheoryData<string> Differences() => [.. Differing.Keys];

    private static readonly Dictionary<string, (Made Golden, Made Written)> Differing = new()
    {
        ["a byte of a record"] = (new(), new() { Records = ["01BBaaaa", "03AAcccc", "02BBbbbX"] }),
        ["a record less"] = (new(), new() { Records = ["01BBaaaa", "03AAcccc"] }),
        ["a record more"] = (new(), new() { Records = ["01BBaaaa", "03AAcccc", "02BBbbbb", "04CCdddd"] }),
        ["the order of equal alternate keys"] = (new(), new() { Records = ["02BBbbbb", "03AAcccc", "01BBaaaa"] }),
        ["the longest record"] = (new() { Shortest = 4, Width = 8 }, new() { Shortest = 4, Width = 9 }),
        ["the shortest record"] = (new() { Shortest = 4, Width = 8 }, new() { Shortest = 5, Width = 8 }),
        ["fixed or variable"] = (new(), new() { Shortest = 8, Width = 8 }),
        ["the length of a record"] = (new() { Shortest = 4, Width = 8 }, new() { Shortest = 4, Width = 8, Records = ["01BBaaaa", "03AAcccc", "02BBbbb"] }),
        ["a space at the end"] = (new() { Shortest = 4, Width = 8, Records = ["01BBaaa"] }, new() { Shortest = 4, Width = 8, Records = ["01BBaaa "] }),
        ["the place of the prime key"] = (new(), new() { Prime = new(0, 3) }),
        ["the place of an alternate key"] = (new(), new() { Alternate = new(2, 3) }),
        ["a second alternate key"] = (new(), new() { Alternates = 2 }),
        ["DUPLICATES"] = (new() { Records = ["01BBaaaa"] }, new() { Duplicates = false, Records = ["01BBaaaa"] }),
        ["SUPPRESS WHEN"] = (new(), new() { Suppress = "ZZ" }),
        ["the value of SUPPRESS WHEN"] = (new() { Suppress = "YY" }, new() { Suppress = "ZZ" }),
        ["the organization"] = (new() { Alternates = 0, Records = ["01BBaaaa"] }, Relative with { Records = ["1:01BBaaaa"] }),
        ["the number of a relative record"] = (Relative, Relative with { Records = ["1:aaaaaaaa", "5:dddddddd", "2:bbbbbbbb"] }),
        ["a byte of a relative record"] = (Relative, Relative with { Records = ["1:aaaaaaaa", "4:dddddddd", "2:bbbbbbbX"] }),
        ["a relative record less"] = (Relative, Relative with { Records = ["1:aaaaaaaa", "4:dddddddd"] }),
    };

    [Theory]
    [MemberData(nameof(Differences))]
    public void A_file_that_differs_in_one_thing_is_a_problem(string difference) => In(dir =>
    {
        var (golden, written) = Differing[difference];
        Assert.StartsWith("tf024.txt: differs from its golden at byte ", Assert.Single(Graded(dir, path => Make(path, golden), path => Make(path, written))));
    });

    /// <summary>The same records, by another way: other records before them that are gone, a record that was rewritten, and the file opened again in between. The bytes are others, and nothing of that is a
    /// problem.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void Files_that_differ_in_their_bytes_alone_are_equal(bool indexed) => In(dir =>
    {
        var made = indexed ? new Made() : Relative;
        var bytes = new List<byte[]>();
        var problems = Graded(dir,
            path => { Make(path, made); bytes.Add(File.ReadAllBytes(path)); },
            path =>
            {
                Make(path, made with { Records = indexed ? ["90ZZzzzz", "91ZZzzzz"] : ["8:zzzzzzzz", "9:zzzzzzzz"] });
                var files = Declared(path, made);
                Open(files, path, FileOpenMode.IO);
                foreach (string record in made.Records) Assert.StartsWith("0", Write(files, made, record));
                foreach (string gone in indexed ? ["90ZZzzzz", "91ZZzzzz"] : new[] { "8", "9" })
                {
                    if (!indexed) files.SetRelativeKey("F", long.Parse(gone, System.Globalization.CultureInfo.InvariantCulture));
                    Assert.Equal("00", files.Connectors["F"].DeleteOperation(gone, null));
                }
                files.CloseAll();
                bytes.Add(File.ReadAllBytes(path));
            });
        Assert.NotEqual(bytes[0], bytes[1]);
        Assert.Empty(problems);
    });

    /// <summary>Whatever byte of the file is changed on the medium, its text is that of the sound file or says what is wrong: it never gives another record as one that is there.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void A_damaged_file_is_equal_to_the_sound_one_or_says_what_is_wrong(bool indexed) => In(dir =>
    {
        string path = Path.Combine(dir, "f"), other = Path.Combine(dir, "g");
        Make(path, indexed ? new Made() : Relative);
        string sound = KeyedFile.TextOf(path)!;
        byte[] bytes = File.ReadAllBytes(path);
        int told = 0;
        for (int at = 7; at < bytes.Length; at += 997)
        {
            bytes[at] ^= 0x10;
            File.WriteAllBytes(other, bytes);
            bytes[at] ^= 0x10;
            string? text = KeyedFile.TextOf(other);
            if (text == sound) continue;
            told++;
            Assert.True(text is null || text.Contains(" answers ", StringComparison.Ordinal) || text.Contains("cannot be read", StringComparison.Ordinal)
                || text.Contains(" has no owner", StringComparison.Ordinal), $"byte {at}: {text}");
        }
        Assert.True(told > 0, "no byte of the file matters");
    });

    /// <summary>A page that no part of the file has, which no READ finds, is a problem.</summary>
    [Fact]
    public void A_page_without_an_owner_is_a_problem() => In(dir =>
    {
        string problem = Assert.Single(Graded(dir, path => Make(path, new()), path =>
        {
            Make(path, new());
            // The file says that it has one page more than its parts have.
            byte[] bytes = File.ReadAllBytes(path);
            for (uint slot = 0; slot < MetaPage.MetaPages; slot++)
                if (MetaPage.Decode(bytes.AsSpan((int)slot * PageHeader.PageSize, PageHeader.PageSize), slot) is { } meta)
                    (meta with { PageCount = meta.PageCount + 1 }).Encode(slot).CopyTo(bytes.AsSpan((int)slot * PageHeader.PageSize));
            File.WriteAllBytes(path, [.. bytes, .. new byte[PageHeader.PageSize]]);
        }));
        Assert.StartsWith("tf024.txt: differs from its golden at byte ", problem);
    });

    /// <summary>A file of another kind has no such text, whatever is in it, and is compared byte for byte.</summary>
    [Fact]
    public void A_file_that_is_neither_relative_nor_indexed_has_no_text() => In(dir =>
    {
        string path = Path.Combine(dir, "f");
        foreach (byte[] bytes in new byte[][] { [], "INDEXED, fixed records of 8 bytes\n"u8.ToArray(), [.. new byte[32], .. "CBNFSTR"u8], new byte[20_000] })
        {
            File.WriteAllBytes(path, bytes);
            Assert.Null(KeyedFile.TextOf(path));
        }
    });

    /// <summary>A key in a sequence that is not the native one cannot be read from the file alone, and no text is made that would be equal to another.</summary>
    [Fact]
    public void A_file_with_another_collating_sequence_is_refused() => In(dir =>
    {
        string path = Path.Combine(dir, "f");
        var attributes = new FixedFileAttributes(FixedFileAttributes.Indexed, false, 8, 8, [new([new(0, 2)], false, null, "0123456789ABCDEF")]);
        using (var file = File.OpenHandle(path, FileMode.CreateNew, FileAccess.ReadWrite))
        {
            Assert.Equal(StoreStatus.Ok, PagedFile.Create(new HandlePageMedium(file), StoreKind.ToCreate(attributes), coherent: false, StoreOrders.Unknown, out var store));
            Assert.Equal(StoreStatus.Ok, store!.Close());
        }
        Assert.Throws<NotSupportedException>(() => KeyedFile.TextOf(path));
    });

    /// <summary>The falsification on real programs: an indexed and a relative file are graded, and one digit in the last record of the golden makes the grading red.</summary>
    [Theory]
    [InlineData("IX101A", "tf024.txt")]
    [InlineData("RL101A", "tf021.txt")]
    public void A_file_of_a_program_is_graded_by_what_it_holds(string program, string file) => In(dir =>
    {
        var run = NistRunner.Run(program);
        Assert.True(run.Ok, run.Detail);
        string real = NistOutputs.GoldenDir(program);
        Assert.Empty(NistOutputs.Grade(run.Written, real));
        foreach (string golden in Directory.EnumerateFiles(real)) File.Copy(golden, Path.Combine(dir, Path.GetFileName(golden)));
        string target = Path.Combine(dir, file), text = File.ReadAllText(target, Encoding.ASCII);
        int at = text.LastIndexOf("RECNO=", StringComparison.Ordinal) + "RECNO=".Length;
        File.WriteAllText(target, text[..at] + (text[at] == '9' ? '8' : '9') + text[(at + 1)..], Encoding.ASCII);
        Assert.StartsWith($"{file}: differs from its golden at byte {at} ", Assert.Single(NistOutputs.Grade(run.Written, dir)));
    });
}
