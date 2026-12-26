// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// START FIRST and START LAST on a sequential file whose medium cannot be positioned is I-O status 23: §2014:9.1.12.4 GR3 d,
/// "a START statement is attempted on a sequential file that has no records or that does not support the ability to position at
/// the specified record". A COBOL program cannot name such a medium on every host, so the case runs over the fault-injecting
/// medium's non-seekable read handle; the control is the same file on a medium that can be positioned.
/// </summary>
public sealed class StartUnpositionableMediumTests
{
    [Theory]
    [InlineData(2002, false, false, "23")]
    [InlineData(2002, false, true, "23")]
    [InlineData(2014, false, false, "23")]
    [InlineData(2014, false, true, "23")]
    [InlineData(2023, false, false, "23")]
    [InlineData(2023, false, true, "23")]
    [InlineData(2014, true, false, "00")]   // (control) a medium that can be positioned
    [InlineData(2014, true, true, "00")]
    public void Start_OnAMediumThatCannotBePositioned_Is23(int edition, bool positionable, bool last, string expected)
    {
        string host = FileHarness.Tmp("startpos");
        try
        {
            File.WriteAllBytes(host, "REC1REC2"u8.ToArray());
            var reg = new FileRegistry { Medium = new FaultHostMedium { NonSeekableReads = !positionable } };
            reg.Registration.Register("F", host, recordWidth: 4, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: edition);
            reg.OpenStatic("F", FileOpenMode.Input);
            Assert.Equal("00", reg.Status("F"));
            reg.StartFirstLast("F", last);
            Assert.Equal(expected, reg.Status("F"));
            reg.Close("F");
        }
        finally { FileHarness.TryDelete(host); }
    }
}
