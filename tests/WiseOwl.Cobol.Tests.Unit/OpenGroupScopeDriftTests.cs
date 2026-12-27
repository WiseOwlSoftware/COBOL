// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Diagnostics;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ISO §2023:14.9.27.2's REPEATED GROUP kept structural. The OPEN statement's general format has an
/// outer brace pair — verified against the printed page — around the whole group
/// <c>{open-mode} [sharing-phrase] [retry-phrase] {file-name-1 [WITH NO REWIND]} …</c>, carrying its own
/// trailing ellipsis; §2023:14.9.27.4 GR20 then makes the statement equal to "a separate OPEN statement … for each
/// file-name … each hav[ing] the same open mode specification, the sharing-phrase, retry-phrase, and REWIND
/// phrase as specified in the OPEN statement". The open mode in that list is unarguably per group, so the
/// phrases beside it are too.
///
/// <para>The bound tree is asserted directly: each file-name's entry carries the phrases of its own group, in both leak
/// directions (<see cref="EachOpenEntry_CarriesOnlyItsOwnGroupsPhrases"/>).</para>
/// </summary>
public sealed class OpenGroupScopeDriftTests
{
    // ── the bound shape, observed: each file-name's entry carries ITS OWN group's phrases ────────────────

    /// <summary>The four file connectors every fixture below opens. None carries a SHARING or LOCK MODE clause, so
    /// the only sharing an entry can show is the one its OPEN group wrote (§2023:14.9.27.4 GR23).</summary>
    private const string Fixture = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB675OGS.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F-SEED ASSIGN TO "pb675a.dat" ORGANIZATION IS SEQUENTIAL.
            SELECT F-E ASSIGN TO "pb675b.dat" ORGANIZATION IS SEQUENTIAL.
            SELECT F-F ASSIGN TO "pb675c.dat" ORGANIZATION IS SEQUENTIAL.
            SELECT F-G ASSIGN TO "pb675d.dat" ORGANIZATION IS SEQUENTIAL.
        DATA DIVISION.
        FILE SECTION.
        FD F-SEED.
        01 SEED-REC PIC X(5).
        FD F-E.
        01 E-REC PIC X(5).
        FD F-F.
        01 F-REC PIC X(5).
        FD F-G.
        01 G-REC PIC X(5).
        PROCEDURE DIVISION.
        MAIN.
            {open}.
            STOP RUN.
        """;

    /// <summary>Bind <paramref name="openStatement"/> at COBOL-2023 (the SHARING phrase is a 2002 introduction) and
    /// return the statement's per-file-name entries in source order — the implicit-statement series flattened, which
    /// is GR20's own normal form. ⛔ Asserting that the bind produced exactly the entries the source names is what
    /// stops a binder that dropped a group, or stopped binding the statement at all, from reading as a pass.</summary>
    private static List<BoundOpenFile> BindOpenEntries(string openStatement)
    {
        string path = Path.Combine(Path.GetTempPath(), $"pb675ogs_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, Fixture.Replace("{open}", openStatement, StringComparison.Ordinal));
        try
        {
            var diags = new DiagnosticBag();
            var frontend = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(2023) });
            var parsed = frontend.Parse(path, diags);
            var tree = parsed.Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var edition = new EditionContext(EditionInfo.Of(2023));
            var bound = new CompilationGroupBinder().Bind(tree!, edition, parsed.Directives);
            Assert.Empty(edition.Diagnostics);
            var entries = new List<BoundOpenFile>();
            foreach (BoundStatement statement in bound.Units.SelectMany(u => u.Bound.Paragraphs).SelectMany(p => p.Statements))
            {
                Collect(statement, entries);
            }

            return entries;
        }
        finally { FileHarness.TryDelete(path); }
    }

    private static void Collect(BoundStatement statement, List<BoundOpenFile> into)
    {
        switch (statement)
        {
            case BoundImplicitSeries series:
                foreach (BoundStatement member in series.Members) { Collect(member, into); }
                break;
            case BoundOpen open:
                into.AddRange(open.Files);
                break;
        }
    }

    /// <summary>⛔ THE OPEN-GROUP-SCOPE GOLDEN CANNOT WITNESS THE RETRY PHRASE. Once every OPEN is
    /// arbitrated against Table 19 a RETRY phrase leaking from one group into its sibling does not
    /// move any printed I-O status — the leaked phrase only routes the sibling through the phrase-bearing runtime
    /// entry, whose posture equals the one an unregistered connector already arbitrates under — so
    /// <c>conformance:cases/14.9.27-OPEN/pb316_open_group_scope</c> parts (1) and (2) are green whether or not the
    /// phrase leaks. The defect to catch lives in the BOUND TREE, so it is asserted there: each entry of the
    /// statement carries the retry-phrase and sharing-phrase of the group that wrote it (§2023:14.9.27.4 GR20: "These
    /// separate OPEN statements would each have the same open mode specification, the sharing-phrase,
    /// retry-phrase, and REWIND phrase as specified in the OPEN statement"). A leak runs forward (a group inherits
    /// an earlier group's phrase) under one hoisting and backward (a statement-scope phrase reaches an earlier
    /// group) under another, so the rows split the two directions: a phrase-less file AFTER a phrase-bearing group
    /// witnesses the forward leak (rows 2 to 7, counting from 1), a phrase-less file BEFORE one witnesses the
    /// backward leak (rows 1, 3, 6 and 7), and rows 3, 6 and 7 carry both. Row 1 alone does not catch a
    /// forward-only leak and rows 2, 4 and 5 alone do not catch a backward-only one: trim the theory only to rows
    /// that keep both directions.</summary>
    [Theory]
    [InlineData("OPEN INPUT F-SEED INPUT RETRY 2 TIMES F-E",
        new[] { "F-SEED||", "F-E|Times|" })]
    [InlineData("OPEN INPUT RETRY 2 TIMES F-E INPUT F-SEED",
        new[] { "F-E|Times|", "F-SEED||" })]
    [InlineData("OPEN INPUT F-SEED INPUT RETRY FOREVER F-E INPUT F-F",
        new[] { "F-SEED||", "F-E|Forever|", "F-F||" })]
    [InlineData("OPEN INPUT RETRY 2 TIMES F-E F-F INPUT F-SEED",
        new[] { "F-E|Times|", "F-F|Times|", "F-SEED||" })]
    [InlineData("OPEN INPUT RETRY 2 TIMES F-E INPUT RETRY FOREVER F-F INPUT F-SEED",
        new[] { "F-E|Times|", "F-F|Forever|", "F-SEED||" })]
    [InlineData("OPEN INPUT F-SEED INPUT SHARING WITH NO OTHER RETRY 2 TIMES F-E INPUT F-F",
        new[] { "F-SEED||", "F-E|Times|NoOther", "F-F||" })]
    [InlineData("OPEN INPUT SHARING WITH READ ONLY F-E INPUT RETRY FOREVER F-F INPUT F-SEED",
        new[] { "F-E||ReadOnly", "F-F|Forever|", "F-SEED||" })]
    public void EachOpenEntry_CarriesOnlyItsOwnGroupsPhrases(string open, string[] expected)
    {
        var entries = BindOpenEntries(open);

        // file | RETRY kind (empty for none) | SHARING mode (empty for none)
        Assert.Equal(expected, entries.Select(e => $"{e.File.CobolName}|{e.Retry?.Kind}|{e.Sharing}"));
    }
}
