// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Each statement that a transaction changes a plain file with, and its COMMIT, under every fault at every operation of the medium: the file is as at the last COMMIT or has all of the
/// change (§2023:9.1.18.1), and a run unit that was told success finds its change (§2023:14.9.7.4 GR3).</summary>
[Trait("Host", "ReFS")]
public sealed class TransactionStatementSweepTests : SequentialCommitControlHarness
{
    [Theory]
    [MemberData(nameof(Framings))]
    public void Records_rewritten_and_added_and_an_added_one_rewritten(bool line) => Sweep("C1C2", "C1C2", "Y1C2X1Y2", line, u =>
    {
        Ok(u.Open(FileOpenMode.IO));
        Ok(u.Read(out _));
        Ok(u.Rewrite("Y1"));
        Ok(u.Close());
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        Ok(u.Write("X2"));
        Ok(u.Close());
        Ok(u.Open(FileOpenMode.IO));
        for (int i = 0; i < 4; i++) Ok(u.Read(out _));
        Ok(u.Rewrite("Y2"));
        OkCommit(u);
    });

    [Theory]
    [MemberData(nameof(Framings))]
    public void New_content(bool line) => Sweep("C1C2C3", "C1C2C3", "X1", line, u =>
    {
        Ok(u.Open(FileOpenMode.Output));
        Ok(u.Write("X1"));
        OkCommit(u);
    });

    [Theory]
    [MemberData(nameof(Framings))]
    public void A_file_deleted_and_created_again(bool line) => Sweep("C1C2C3", "C1C2C3", "X1X2", line, u =>
    {
        Ok(u.DeleteFile());
        Ok(u.Open(FileOpenMode.Output));
        Ok(u.Write("X1"));
        Ok(u.Write("X2"));
        OkCommit(u);
    });

    [Fact]
    public void A_file_created_and_deleted() => Sweep(null, null, null, line: false, u =>
    {
        Ok(u.Open(FileOpenMode.Output));
        Ok(u.Write("X1"));
        Ok(u.Close());
        Ok(u.DeleteFile());
        OkCommit(u);
    });
}
