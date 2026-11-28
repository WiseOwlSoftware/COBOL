// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The record forms of a sequential file (<c>RecordCodec</c>, kb/Work PB2306; <c>DESIGN-architecture-review.md</c> §8.3):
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

            var shared = new PhysicalFileTable.State();
            var extender = new SequentialConnector(host, recordWidth: 8, lineSequential: true, varyMin: 1, varyMax: 8);
            extender.AssociatePhysical(shared, "F", locksRecords: true);
            Assert.Equal(FileStatusCode.Success, extender.Open(FileOpenMode.Extend));
            Assert.Equal(FileStatusCode.Success, extender.Write("DDD", 3, page: null));
            Assert.Equal("4", extender.LastWrittenRecordId);
            extender.Close();
        }
        finally { FileHarness.TryDelete(host); }
    }
}
