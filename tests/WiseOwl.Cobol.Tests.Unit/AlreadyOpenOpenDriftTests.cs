// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ AN OPEN OF AN OPEN FILE CONNECTOR ANSWERS '41' AND CHANGES NOTHING. ISO §2023:14.9.27.4 GR2:
/// <i>"The file connector referenced by file-name-1 shall not be open. If it is open, the execution of the OPEN
/// statement is unsuccessful and the I-O status associated with file-name-1 is set to '41'"</i>; GR25: <i>"If the
/// execution of the OPEN statement is unsuccessful, the file is not affected"</i>.
/// <para>A registry that arbitrated the request against Table 19 (answering '61' when a sibling connector's mode
/// refused it), registered an OPEN phrase's record-locking posture, set the REVERSED request, associated the physical
/// file's state and handed down the request's sharing mode — all on the STILL-OPEN connector — and only then let
/// <see cref="FileConnector.Open"/> refuse it would let the unsuccessful OPEN change how the open file shares, locks and
/// releases its records. <c>OpenStatement.RefusedAsAlreadyOpen</c> answers first.</para>
/// </summary>
public sealed class AlreadyOpenOpenDriftTests
{
    private static FileConnector Connector(FileRegistry reg, string name) =>
        (FileConnector)typeof(FileRegistry).GetMethod("Require", BindingFlags.Instance | BindingFlags.NonPublic)!
            .Invoke(reg, [name])!;

    private static bool ReversedRequested(FileConnector c) =>
        (bool)typeof(SequentialConnector).GetProperty("ReversedRequested", BindingFlags.Instance | BindingFlags.NonPublic)!
            .GetValue(c)!;

    /// <summary>A file opened EXTEND SHARING WITH ALL OTHER and then re-opened plainly (whose implementor default is
    /// SHARING WITH NO OTHER) answers '41' and keeps the sharing mode, the physical-file association and the
    /// record-locking posture of the OPEN that is still in force; a re-OPEN carrying a SHARING phrase gains no
    /// posture, and one carrying REVERSED requests no reversal.</summary>
    [Fact]
    public void AReOpen_Answers41_AndLeavesTheOpenConnectorAsItWas()
    {
        string host = FileHarness.Tmp("reopen");
        try
        {
            var reg = new FileRegistry();
            reg.Registration.Register("F", host, recordWidth: 4, lineSequential: false, optional: true, varyMin: -1, varyMax: -1);
            reg.OpenShared("F", FileOpenMode.Extend, hasSharingOverride: true, FileSharing.AllOther, FileRetryKind.None, 0,
                OpenTapePhrase.None, reg.HostPathOf("F"), assignDynamic: false, page: null);
            Assert.Equal("05", reg.Status("F"));
            var c = Connector(reg, "F");
            var physical = c.Physical;
            var shared = c.SharedPhysical;
            Assert.Equal(FileSharing.AllOther, c.HostSharing);

            reg.OpenStatic("F", FileOpenMode.Extend);
            Assert.Equal("41", reg.Status("F"));
            Assert.Equal(FileSharing.AllOther, c.HostSharing);
            Assert.Same(physical, c.Physical);
            Assert.Same(shared, c.SharedPhysical);

            reg.OpenTapeStatic("F", FileOpenMode.Input, OpenTapePhrase.Reversed);
            Assert.Equal("41", reg.Status("F"));
            Assert.False(ReversedRequested(c));
            reg.Close("F");

            // A clause-less connector re-opened WITH a SHARING phrase gains no record-locking posture.
            var plain = new FileRegistry();
            plain.Registration.Register("P", host, recordWidth: 4, lineSequential: false, optional: false, varyMin: -1, varyMax: -1);
            plain.OpenStatic("P", FileOpenMode.Input);
            Assert.Equal("00", plain.Status("P"));
            plain.OpenShared("P", FileOpenMode.Input, hasSharingOverride: true, FileSharing.AllOther, FileRetryKind.None, 0,
                OpenTapePhrase.None, plain.HostPathOf("P"), assignDynamic: false, page: null);
            Assert.Equal("41", plain.Status("P"));
            Assert.Null(Connector(plain, "P").SharedPhysical);
            plain.Close("P");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>GR2 precedes the sharing rules (docs/CONFORMANCE.md DOC-A.1-104: the first failing general rule
    /// decides), so a re-OPEN whose request a SIBLING connector's sharing mode would refuse is still '41', never
    /// Table 19's '61'.</summary>
    [Fact]
    public void AReOpenThatASiblingWouldRefuse_IsStill41()
    {
        string host = FileHarness.Tmp("sibling");
        try
        {
            File.WriteAllText(host, "AAAABBBB");
            var reg = new FileRegistry();
            reg.Registration.Register("F", host, recordWidth: 4, lineSequential: false, optional: false, varyMin: -1, varyMax: -1);
            reg.Registration.Register("G", host, recordWidth: 4, lineSequential: false, optional: false, varyMin: -1, varyMax: -1);
            reg.OpenStatic("F", FileOpenMode.Input);
            reg.OpenStatic("G", FileOpenMode.Input);
            Assert.Equal("00", reg.Status("G"));
            reg.OpenStatic("F", FileOpenMode.IO);       // NO OTHER (the I-O default) against G's READ ONLY: Table 19 refuses
            Assert.Equal("41", reg.Status("F"));
            reg.Close("F");
            reg.Close("G");
        }
        finally { FileHarness.TryDelete(host); }
    }
}
