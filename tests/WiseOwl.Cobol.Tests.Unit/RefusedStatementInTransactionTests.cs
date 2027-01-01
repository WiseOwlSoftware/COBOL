// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A statement that is refused inside a transaction leaves it as it was (§2023:14.9.27.4 GR25 for an OPEN: <i>"the file is not affected"</i>): the COMMIT after it applies the changes of every
/// statement that was successful, to every file (§2023:14.9.7.4 GR3), and the ROLLBACK takes back all of them (§2023:14.9.36.4 GR3).
/// </summary>
[Trait("Host", "ReFS")]
public sealed class RefusedStatementInTransactionTests
{
    public enum Refused
    {
        /// <summary>OPEN OUTPUT of the changed file, which another run unit has open ('61').</summary>
        OutputOfTheChangedFile,

        /// <summary>The same, and the other run unit has had it open since before the change.</summary>
        OutputOfTheChangedFileInUseBefore,

        /// <summary>The same, and the changed file was open for output at the last COMMIT.</summary>
        OutputOfTheFileOpenAtTheCommit,

        /// <summary>OPEN OUTPUT of a file that the transaction has not touched, and another run unit has open ('61').</summary>
        OutputOfAFileInUse,

        /// <summary>OPEN OUTPUT where no file can be made ('30').</summary>
        OutputWithoutADirectory,

        /// <summary>OPEN OUTPUT whose note or new content the medium does not take ('30').</summary>
        OutputThatTheMediumRefuses,

        /// <summary>OPEN I-O of a file that may not be written ('37').</summary>
        ReadOnly,

        /// <summary>OPEN of a file with other attributes ('39').</summary>
        OtherAttributes,

        /// <summary>DELETE FILE of the changed file, which another run unit has open ('62').</summary>
        DeleteOfTheChangedFile,

        /// <summary>The same, and the other run unit has had it open since before the change.</summary>
        DeleteOfTheChangedFileInUseBefore,

        /// <summary>The same, and the changed file was open for output at the last COMMIT.</summary>
        DeleteOfTheFileOpenAtTheCommit,

        /// <summary>DELETE FILE of a file that another run unit has open ('62').</summary>
        DeleteOfAFileInUse,

        /// <summary>WRITE of a record whose key is there ('22').</summary>
        SameKey,

        /// <summary>WRITE behind a record whose number is the greatest that the relative key data item holds ('24').</summary>
        KeyBeyondTheBoundary,

        /// <summary>A record that another run unit has locked ('51').</summary>
        LockedRecord,
    }

    public static TheoryData<FileOrg, Refused, bool> Cases()
    {
        var cases = new TheoryData<FileOrg, Refused, bool>();
        foreach (var org in Enum.GetValues<FileOrg>())
            foreach (var refused in Enum.GetValues<Refused>())
                foreach (bool commits in new[] { true, false })
                {
                    if (refused is Refused.SameKey && org is FileOrg.Sequential) continue;
                    if (refused is Refused.KeyBeyondTheBoundary && org is not FileOrg.Relative) continue;
                    cases.Add(org, refused, commits);
                }
        return cases;
    }

    [Theory]
    [MemberData(nameof(Cases))]
    public void The_transaction_is_as_it_was(FileOrg org, Refused refused, bool commits)
    {
        string directory = ScratchDirectory.Create("refused-");
        string Host(string name) => Path.Combine(directory, name);
        var other = new FileRegistry();
        bool refuses = false;
        var medium = new FaultHostMedium
        {
            BeforeOperation = o =>
            {
                if (refuses) throw new IOException($"the test medium refuses {o}");
            },
        };
        var own = new FileRegistry { Medium = medium };
        try
        {
            string[] old = ["AAAA", "BBBB"];
            var organizations = new Dictionary<string, FileOrg> { ["F"] = org, ["PLAIN"] = FileOrg.Sequential, ["KEYED"] = FileOrg.Indexed };
            foreach (var (name, its) in organizations) FileHarness.Seed(Host(name), its, old);
            FileHarness.Seed(Host("H"), org, old);
            if (refused is Refused.OutputOfTheChangedFileInUseBefore or Refused.DeleteOfTheChangedFileInUseBefore) OtherOpens("F");
            foreach (var (name, its) in organizations)
            {
                if (name == "F" && refused is (Refused.OutputOfTheFileOpenAtTheCommit or Refused.DeleteOfTheFileOpenAtTheCommit)) MakeTheFileAndCommit();
                else
                {
                    Register(own, name, Host(name), its, FileOpenMode.Extend);
                    Assert.Equal("00", Open(own, name, FileOpenMode.Extend));
                }
                Assert.Equal("00", FileHarness.Write(own, name, its, 3, "NEW3"));
            }

            Assert.Equal(StatusOf(refused), Refuse());
            refuses = false;

            Assert.Equal("00", FileHarness.Write(own, "PLAIN", FileOrg.Sequential, 4, "NEW4"));   // the transaction goes on
            string? failed = commits ? own.Transactions.Commit() : own.Transactions.Rollback();
            Assert.True(failed is null, $"the {(commits ? "COMMIT" : "ROLLBACK")} is refused at {failed}: '{(failed is null ? "" : own.Status(failed))}'");
            other.CloseAll();
            own.CloseAll();
            Assert.Equal(!commits ? old : refused is Refused.KeyBeyondTheBoundary ? [.. old, "NEW3", "LAST"] : [.. old, "NEW3"], Contents(Host("F"), org));
            Assert.Equal(commits ? [.. old, "NEW3", "NEW4"] : old, Contents(Host("PLAIN"), FileOrg.Sequential));
            Assert.Equal(commits ? [.. old, "NEW3"] : old, Contents(Host("KEYED"), FileOrg.Indexed));
            if (refused is not Refused.OtherAttributes) Assert.Equal(old, Contents(Host("H"), org));
            Assert.Empty(Directory.EnumerateDirectories(directory));
        }
        finally
        {
            if (File.Exists(Host("H"))) File.SetAttributes(Host("H"), FileAttributes.Normal);
            other.CloseAll();
            own.CloseAll();
            ScratchDirectory.Remove(directory);
        }

        string Refuse()
        {
            switch (refused)
            {
                case Refused.OutputOfTheChangedFile:
                    own.Close("F");
                    OtherOpens("F");
                    return Open(own, "F", FileOpenMode.Output);
                case Refused.OutputOfTheChangedFileInUseBefore or Refused.OutputOfTheFileOpenAtTheCommit:
                    own.Close("F");
                    return Open(own, "F", FileOpenMode.Output);
                case Refused.OutputOfAFileInUse:
                    OtherOpens("H");
                    return OpenAnother("H", FileOpenMode.Output);
                case Refused.OutputWithoutADirectory: return OpenAnother(Path.Combine("none", "H"), FileOpenMode.Output);
                case Refused.OutputThatTheMediumRefuses:
                    // The note is the run unit's medium's to write; the new content of a relative or indexed file is its store's.
                    refuses = true;
                    IOException? Refusal() => refuses ? new IOException("the test medium refuses the store") : null;
                    PageMediumObserver.Value = inner => new RefusingPageMedium(inner, write: _ => Refusal(), sync: Refusal, grow: Refusal);
                    try { return OpenAnother("H", FileOpenMode.Output); }
                    finally { PageMediumObserver.Value = null; }
                case Refused.ReadOnly:
                    File.SetAttributes(Host("H"), FileAttributes.ReadOnly);
                    return OpenAnother("H", FileOpenMode.IO);
                case Refused.OtherAttributes:
                    if (org is FileOrg.Sequential) File.AppendAllText(Host("H"), "CCC");   // it does not consist of records of eight bytes
                    else FileHarness.Seed(Host("H"), org is FileOrg.Relative ? FileOrg.Indexed : FileOrg.Relative, ["AAAA"]);
                    return OpenAnother("H", FileOpenMode.Extend);
                case Refused.DeleteOfTheChangedFile:
                    own.Close("F");
                    OtherOpens("F");
                    return own.DeleteFile("F");
                case Refused.DeleteOfTheChangedFileInUseBefore or Refused.DeleteOfTheFileOpenAtTheCommit:
                    own.Close("F");
                    return own.DeleteFile("F");
                case Refused.DeleteOfAFileInUse:
                    OtherOpens("H");
                    Register(own, "H", Host("H"), org, FileOpenMode.IO);
                    return own.DeleteFile("H");
                case Refused.SameKey:
                    OpenForUpdate();
                    return FileHarness.Write(own, "F", org, 1, "SAME");
                case Refused.KeyBeyondTheBoundary:
                    OpenForUpdate();
                    Assert.Equal("00", FileHarness.Write(own, "F", org, 9_999, "LAST"));
                    own.Close("F");
                    Register(own, "F", Host("F"), org, FileOpenMode.Extend);
                    Assert.Equal("00", Open(own, "F", FileOpenMode.Extend));
                    return FileHarness.Write(own, "F", org, 0, "MORE");
                default:
                    Register(other, "F", Host("F"), org, FileOpenMode.IO, isCovered: false);
                    Assert.Equal("00", Open(other, "F", FileOpenMode.IO));
                    Assert.Equal("00", FileHarness.ReadNext(other, "F", out _, FileRecordLock.WithLock));
                    OpenForUpdate();
                    return FileHarness.ReadNext(own, "F", out _);
            }
        }

        void MakeTheFileAndCommit()
        {
            Register(own, "F", Host("F"), org, FileOpenMode.Output);
            Assert.Equal("00", Open(own, "F", FileOpenMode.Output));
            for (int i = 0; i < 2; i++) Assert.Equal("00", FileHarness.Write(own, "F", org, i + 1, i == 0 ? "AAAA" : "BBBB"));
            Assert.Null(own.Transactions.Commit());
            OtherOpens("F");
        }

        void OpenForUpdate()
        {
            own.Close("F");
            Register(own, "F", Host("F"), org, FileOpenMode.IO);
            Assert.Equal("00", Open(own, "F", FileOpenMode.IO));
        }

        void OtherOpens(string name)
        {
            Register(other, name, Host(name), org, FileOpenMode.Input, isCovered: false);
            Assert.Equal("00", Open(other, name, FileOpenMode.Input));
        }

        string OpenAnother(string name, FileOpenMode mode)
        {
            Register(own, "H", Host(name), org, mode);
            return Open(own, "H", mode);
        }
    }

    private static string StatusOf(Refused refused) => refused switch
    {
        Refused.OutputOfTheChangedFile or Refused.OutputOfTheChangedFileInUseBefore or Refused.OutputOfTheFileOpenAtTheCommit or Refused.OutputOfAFileInUse => "61",   // §2023:9.1.13.9 GR1
        Refused.OutputWithoutADirectory or Refused.OutputThatTheMediumRefuses => "30",
        Refused.ReadOnly => "37",
        Refused.OtherAttributes => "39",
        Refused.DeleteOfTheChangedFile or Refused.DeleteOfTheChangedFileInUseBefore or Refused.DeleteOfTheFileOpenAtTheCommit or Refused.DeleteOfAFileInUse => "62",
        Refused.SameKey => "22",
        Refused.KeyBeyondTheBoundary => "24",
        _ => "51",
    };

    private static void Register(FileRegistry files, string name, string host, FileOrg org, FileOpenMode mode, bool isCovered = true)
    {
        FileHarness.Register(files, name, host, org, access: FileHarness.AccessFor(mode));
        if (isCovered) files.Transactions.RegisterCommitControl(name);
    }

    private static string Open(FileRegistry files, string name, FileOpenMode mode)
    {
        FileHarness.Open(files, name, mode);
        return files.Status(name);
    }

    /// <summary>What another program finds.</summary>
    private static List<string> Contents(string host, FileOrg org)
    {
        var files = new FileRegistry();
        FileHarness.Register(files, "R", host, org);
        Assert.Equal("00", Open(files, "R", FileOpenMode.Input));
        var records = new List<string>();
        while (FileHarness.ReadNext(files, "R", out string record) == "00") records.Add(record[4..]);
        Assert.Equal("10", files.Status("R"));
        files.CloseAll();
        return records;
    }
}
