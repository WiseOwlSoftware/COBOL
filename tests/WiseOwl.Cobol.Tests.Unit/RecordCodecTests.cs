// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The record forms of a sequential file (<c>RecordCodec</c>; <c>DESIGN-architecture-review.md</c> §8.3):
/// the form is the file's ORGANIZATION first, so a LINE SEQUENTIAL file is a file of lines whatever its RECORD VARYING
/// clause says, and every question the connector asks of the medium — the next record, where a record starts, how many
/// records a range holds — is answered by that one form.
/// </summary>
public sealed class RecordCodecTests
{
    /// <summary>§2023:12.4.5.10.3 GR2: <i>"Each record in a line sequential file is terminated by an implementor-defined
    /// line delimiter"</i>, so the records a line sequential file holds are its lines, and a RECORD VARYING clause changes
    /// only their bounds. §2023:14.9.51.4 GR19: the records an extend-mode connector adds <i>"follow the records present in
    /// the physical file"</i>, and their §2023:9.1.16 identity is their ordinal there. Before the record forms had one
    /// home, the count that seeds that ordinal asked IsVarying before the organization and walked a line sequential
    /// RECORD VARYING file as length-framed records: it read "AAAA" as a length word, found the file too short for it and
    /// counted no records, so the fourth record was released as ordinal 1.</summary>
    [Fact]
    public void ALineSequentialVaryingFile_IsCountedByItsLines()
    {
        string host = FileHarness.Tmp("ls-varying-count");
        try
        {
            var writer = new SequentialConnector(host, recordWidth: 8, lineSequential: true, varyMin: 1, varyMax: 8);
            Assert.Equal(FileStatusCode.Success, writer.Open(FileOpenMode.Output));
            foreach (string record in new[] { "AAAA", "BBBBBB", "CC" })
                Assert.Equal(FileStatusCode.Success, writer.Write(record, record.Length, page: null));
            writer.Close();

            var shared = new PhysicalFileTable.State(new PhysicalFileTable());
            var extender = new SequentialConnector(host, recordWidth: 8, lineSequential: true, varyMin: 1, varyMax: 8);
            extender.AssociatePhysical(shared, "F", locksRecords: true);
            Assert.Equal(FileStatusCode.Success, extender.Open(FileOpenMode.Extend));
            Assert.Equal("4", extender.NextRecordId());
            Assert.Equal(FileStatusCode.Success, extender.Write("DDD", 3, page: null));
            Assert.Equal("5", extender.NextRecordId());
            extender.Close();
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The same count seen as a lock (I11's lock contention, §2023:9.1.16: <i>"While locked by a given file
    /// connector, a record is not accessible to another file connector in the same or a different run unit"</i>): two
    /// connectors sharing a line sequential RECORD VARYING file WITH ALL OTHER extend it, each record WITH LOCK. Their
    /// records follow the one already present (§2023:14.9.51.4 GR19), so the observer finds ordinals 2 and 3 locked and
    /// ordinal 1, the record that already existed, free. Each writer numbers its release off the medium
    /// (<c>PhysicalOrdinalOfRelease</c>), through the same line-form count.</summary>
    [Fact]
    public void ALineSequentialVaryingFile_SharedExtendReleasesLockTheirOwnOrdinals()
    {
        string host = FileHarness.Tmp("ls-varying-locks");
        try
        {
            var reg = new FileRegistry();
            foreach (string name in new[] { "S", "A", "B", "O" })
                reg.Registration.Register(name, host, recordWidth: 4, lineSequential: true, optional: false, varyMin: 3, varyMax: 8);
            reg.OpenStatic("S", FileOpenMode.Output);
            Assert.Equal(FileStatusCode.Success, reg.WriteShared("S", TransferRecord.Undivided("SEED"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            reg.Close("S");

            foreach (string name in new[] { "A", "B", "O" })
                reg.Sharing.RegisterSharing(name, FileSharing.AllOther, FileLockMode.Manual, multiple: false);
            reg.OpenStatic("A", FileOpenMode.Extend);
            reg.OpenStatic("B", FileOpenMode.Extend);
            Assert.Equal(FileStatusCode.Success, reg.WriteShared("A", TransferRecord.Undivided("AAAA"), -1, FileRecordLock.WithLock, FileRetryKind.None, 0, page: null));
            Assert.Equal(FileStatusCode.Success, reg.WriteShared("B", TransferRecord.Undivided("BBBB"), -1, FileRecordLock.WithLock, FileRetryKind.None, 0, page: null));
            Assert.False(reg.IsLockedByOther("O", "1"), "Ordinal 1 is the record that already existed.");
            Assert.True(reg.IsLockedByOther("O", "2"), "A's record follows the one line the file held, so it is ordinal 2.");
            Assert.True(reg.IsLockedByOther("O", "3"), "B's record follows A's, so it is ordinal 3.");
            reg.Close("A");
            reg.Close("B");
        }
        finally { FileHarness.TryDelete(host); }
    }
}
