// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The VERSION TEST MATRIX catalogue (docs/VERSION_TEST_MATRIX_DESIGN.md; Phase 1) and its row generators — the
/// data half of the matrix, held in ONE non-generic type so the twelve partitions of
/// <see cref="VersionMatrixTestsBase{TSlot}"/> share a single parse of <c>constructs/</c> rather than one per
/// closed generic type.
/// </summary>
/// <remarks>
/// The catalogue is the CANONICAL <c>tests/version-matrix/constructs/</c> (design §10 #5 — the
/// VERSION_CHANGE_REFERENCE.md tables and the future in-code registry are renderings of that file; extend it,
/// never fork).
/// </remarks>
internal static class VersionMatrixCatalogue
{
    internal sealed record Construct(string Id, string Description, int IntroducedIn, int? RemovedIn, string Vcr,
        string Source, string Status, string? ExpectDiagnostic, int? ObsoleteIn, string? ExpectDiagnosticBelow,
        IReadOnlyDictionary<string, string>? Copybooks = null, string? Declined = null,
        InitialReferenceFormat SourceFormat = TestSourceFormat.Inline, int? ArchaicIn = null, string? Requires = null)
    {
        /// <summary>The first edition that flags the construct COBOL0903: the earlier of its archaic and obsolete edges.</summary>
        internal int? FlaggedFrom => ArchaicIn is { } a ? Math.Min(a, ObsoleteIn ?? a) : ObsoleteIn;
    }

    internal static IReadOnlyList<Construct> All { get; } = LoadCatalogue();

    /// <summary>Id → construct. The theories look a construct up per ROW (2,127 of them), so this is a dictionary
    /// rather than the linear <c>First(…)</c> scan it replaced.</summary>
    internal static IReadOnlyDictionary<string, Construct> ById { get; } =
        All.ToDictionary(c => c.Id, StringComparer.Ordinal);

    internal static IEnumerable<Construct> Active => All.Where(c => c.Status == "active");

    /// <summary>The matrix expected-outcome function f(case, V) (design §2). A DECLINED row (<see cref="Construct.Declined"/>)
    /// compiles at no edition: below its introduction its gate refuses it, and from it the implementation does not
    /// claim the optional element (Annex A.4.1), so its decline refuses it.</summary>
    internal static bool ExpectCompiles(Construct c, int edition)
        => c.Declined is null && edition >= c.IntroducedIn && (c.RemovedIn is null || edition < c.RemovedIn);

    /// <summary>The code a REJECT cell expects, or null when the row names none. Below the introduction of the older construct
    /// the row's program is written with (<see cref="Construct.Requires"/>: an exception-name stands in a TURN directive), that
    /// construct is refused and the code is its own. Below the row's introduction a dual-window
    /// row names its below-edge code (<see cref="Construct.ExpectDiagnosticBelow"/>, 0900 not-yet-introduced); inside
    /// the availability window a declined row names its decline (<see cref="Construct.Declined"/>); otherwise the
    /// row's <see cref="Construct.ExpectDiagnostic"/>.</summary>
    internal static string? ExpectedRejection(Construct c, int edition)
        => c.Requires is { } older && edition < ById[older].IntroducedIn ? ExpectedRejection(ById[older], edition)
           : edition < c.IntroducedIn ? c.ExpectDiagnosticBelow ?? c.ExpectDiagnostic
           : c.Declined is { } declined && (c.RemovedIn is null || edition < c.RemovedIn) ? declined
           : c.ExpectDiagnostic;

    /// <summary>Every (active construct × edition) cell — the introduction-gating matrix, both ways.</summary>
    internal static IEnumerable<object[]> Matrix()
    {
        // status:"pending" rows are catalogued (their edition metadata is frozen by the registry drift tests)
        // but not yet implemented — their compile assertions activate when the owning roadmap phase lands.
        foreach (var c in Active)
        {
            foreach (int v in EditionHarness.Editions)
            {
                yield return [c.Id, v];
            }
        }
    }

    /// <summary>Every (active construct × edition BELOW its introduction) cell.</summary>
    internal static IEnumerable<object[]> IntroducedMatrix()
    {
        foreach (var c in Active)
        {
            foreach (int v in EditionHarness.Editions.Where(v => v < c.IntroducedIn))
            {
                yield return [c.Id, v];
            }
        }
    }

    /// <summary>Every (removed construct × edition ≥ removedIn) cell. A DECLINED row is not among them: the implementation
    /// does not provide it (the ENTER statement), so there is no pre-removal meaning for
    /// <c>--permissive</c> to preserve.</summary>
    internal static IEnumerable<object[]> RemovedMatrix()
    {
        foreach (var c in Active.Where(c => c.RemovedIn is not null && c.Declined is null))
        {
            foreach (int v in EditionHarness.Editions.Where(v => v >= c.RemovedIn))
            {
                yield return [c.Id, v];
            }
        }
    }

    /// <summary>Every (obsolete-flagged construct × edition inside its availability window) cell.</summary>
    internal static IEnumerable<object[]> ObsoleteMatrix()
    {
        foreach (var c in Active.Where(c => c.FlaggedFrom is not null))
        {
            foreach (int v in EditionHarness.Editions.Where(v => v >= c.IntroducedIn
                                                                 && v < (c.RemovedIn ?? int.MaxValue)))
            {
                yield return [c.Id, v];
            }
        }
    }

    /// <summary>The continuity witness set × later editions: every corpus green∪divergent program crossed with
    /// 2002/2014/2023.</summary>
    internal static IEnumerable<object[]> ContinuityCells() =>
        from name in CorpusManifest.Green().Select(r => r.Name)
        from edition in new[] { 2002, 2014, 2023 }
        select new object[] { name, edition };

    /// <summary>A COBOL-85 program that a later edition's own general format refuses (INV-1 class (c), a format whose
    /// printed sequence changed): the editions that refuse it, the one code every error of the refusal carries, and
    /// the rule. The rows are <c>tests/version-matrix/continuity-refusals.json</c>.</summary>
    internal sealed record ContinuityRefusal(string Program, IReadOnlyList<int> Editions, string Code, string Rule);

    internal static IReadOnlyDictionary<string, ContinuityRefusal> ContinuityRefusals { get; } = LoadContinuityRefusals();

    /// <summary>The refusal <paramref name="program"/> is declared to draw at <paramref name="edition"/>, or null when
    /// INV-1 requires it to compile there.</summary>
    internal static ContinuityRefusal? RefusalAt(string program, int edition) =>
        ContinuityRefusals.TryGetValue(program, out var r) && r.Editions.Contains(edition) ? r : null;

    /// <summary>Asserts a declared refusal (<paramref name="errors"/> is the compile's error list). Permissive, where a
    /// documented removal only warns, the compile fails with the declared code and no other error: that leg isolates
    /// the refusal the row records. Strict, the compile fails with the declared code or an edition-band code
    /// (<see cref="VersionMatrixTests.EditionBandCode"/>) on every error: a removal strict refuses (class (a)) can end
    /// the compile before the sequence check runs, as the fixed-form word continuation removed by 2023 does in NC401M.
    /// Any other error is not a refusal INV-1 allows and is reported as a regression.</summary>
    internal static void AssertDeclaredRefusal(ContinuityRefusal refusal, int edition, bool ok, IReadOnlyList<Diagnostic> errors, bool permissive)
    {
        string leg = permissive ? "permissive" : "strict";
        Assert.False(ok, $"[INV-1 refusal] {refusal.Program} is declared refused at COBOL-{edition} ({refusal.Code}: "
            + $"{refusal.Rule}) but compiled {leg}");
        Assert.True(errors.Count > 0
                    && (!permissive || errors.Any(e => e.Code == refusal.Code))
                    && errors.All(e => e.Code == refusal.Code
                                       || (!permissive && VersionMatrixTests.EditionBandCode.IsMatch(e.ToString()))),
            $"[INV-1 refusal] {refusal.Program} {leg} at COBOL-{edition} must be refused by {refusal.Code}"
            + $"{(permissive ? " alone" : " or edition-band codes only")} ({refusal.Rule}):\n" + string.Join("\n", errors));
    }

    private static IReadOnlyDictionary<string, ContinuityRefusal> LoadContinuityRefusals()
    {
        string path = TestRepo.VersionMatrix("continuity-refusals.json");
        using var doc = JsonDocument.Parse(File.ReadAllText(path));
        var rows = new Dictionary<string, ContinuityRefusal>(StringComparer.Ordinal);
        foreach (var e in doc.RootElement.GetProperty("refusals").EnumerateArray())
        {
            var row = new ContinuityRefusal(
                e.GetProperty("program").GetString()!,
                [.. e.GetProperty("editions").EnumerateArray().Select(v => v.GetInt32())],
                e.GetProperty("code").GetString()!,
                e.GetProperty("rule").GetString()!);
            // A row names a continuity witness at the editions INV-1 sweeps; anything else is a broken row.
            if (!CorpusManifest.Green().Any(r => r.Name == row.Program)
                || row.Editions.Count == 0 || row.Editions.Any(v => v is not (2002 or 2014 or 2023))
                || !rows.TryAdd(row.Program, row))
                throw new InvalidOperationException($"{path}: {row.Program} is not one green corpus program refused at "
                    + "editions among 2002, 2014 and 2023, written once");
        }

        return rows;
    }

    private static IReadOnlyList<Construct> LoadCatalogue()
    {
        var list = new List<Construct>();
        foreach (var e in TestRepo.ConstructRows())
        {
            list.Add(new Construct(
                e.GetProperty("id").GetString()!,
                e.GetProperty("description").GetString()!,
                e.GetProperty("introducedIn").GetInt32(),
                e.GetProperty("removedIn").ValueKind == JsonValueKind.Null ? null : e.GetProperty("removedIn").GetInt32(),
                e.GetProperty("vcr").GetString()!,
                e.GetProperty("source").GetString()!,
                e.TryGetProperty("status", out var s) ? s.GetString()! : "active",
                e.TryGetProperty("expectDiagnostic", out var d) ? d.GetString() : null,
                e.TryGetProperty("obsoleteIn", out var o) && o.ValueKind != JsonValueKind.Null ? o.GetInt32() : null,
                e.TryGetProperty("expectDiagnosticBelow", out var db) ? db.GetString() : null,
                // A row whose program COPYs library text carries that text (file name -> content): it is staged
                // beside the program and named as a --copy directory (a missing text is COBOL3620).
                e.TryGetProperty("copybooks", out var cb)
                    ? cb.EnumerateObject().ToDictionary(p => p.Name, p => p.Value.GetString()!, StringComparer.Ordinal)
                    : null,
                // A DECLINED row: the code that refuses the construct at and after its introduction,
                // because Wise Owl COBOL does not claim the optional element it belongs to (Annex A.4.1).
                e.TryGetProperty("declined", out var dc) ? dc.GetString() : null,
                // The reference format the row's program is written in (kb/Work PB6033): free form unless the row
                // says "fixed" — a row that exercises a fixed-form rule. Never the detector.
                e.TryGetProperty("sourceFormat", out var sf) ? StatedFormat(e.GetProperty("id").GetString()!, sf.GetString()) : TestSourceFormat.Inline,
                // The first edition whose archaic list names the construct.
                e.TryGetProperty("archaicIn", out var ar) && ar.ValueKind != JsonValueKind.Null ? ar.GetInt32() : null,
                // The row of an older construct the program needs, whose gate refuses it below that construct's introduction.
                e.TryGetProperty("requires", out var rq) ? rq.GetString() : null));
        }

        return list;
    }

    /// <summary>A row's <c>sourceFormat</c>: <c>fixed</c> or <c>free</c>. Anything else, <c>auto</c> included, is a broken row.</summary>
    private static InitialReferenceFormat StatedFormat(string id, string? value) =>
        ClosedSetOption<InitialReferenceFormat>.TryParse(value, out var format) && format is InitialReferenceFormat.Fixed or InitialReferenceFormat.Free
            ? format
            : throw new InvalidOperationException($"construct row {id}: sourceFormat is fixed or free, not '{value}'");
}

/// <summary>
/// VERSION TEST MATRIX (docs/VERSION_TEST_MATRIX_DESIGN.md; Phase 1). Tests the compiler as N per-ISO-edition
/// compilers: a (construct × target-edition) matrix whose expected outcome is COMPUTED from each construct's
/// edition metadata — compiles iff <c>introducedIn ≤ V</c> and not removed by V (the design's <c>f(case, V)</c>).
/// Compilation goes through <see cref="EditionHarness"/> — the one per-edition compile path.
///
/// Covered today: INTRODUCTION-GATING both ways (INV-2) and CONTINUITY (INV-1, the FULL corpus witness set).
/// Not yet: removed-construct gating and behavior variants (INV-3) — those await the EditionValidator (Phase 2);
/// their rows join the construct catalogue with <c>removedIn</c>/variant metadata as that lands.
/// </summary>
/// <remarks>
/// ⛔ THIS CLASS IS PARTITIONED — see <see cref="TestPartitioning"/> (plan §11 A13). It held <b>2,127 theory rows
/// running SERIALLY for 720.5 s</b> on the battery #41 trx, i.e. essentially the WHOLE 721 s Conformance leg was
/// this one class on one of 32 cores, because xUnit 2.9.2 makes each test CLASS one collection. The rows are
/// declared ONCE here and sliced <c>index % <see cref="Partitions"/></c> ways by the concrete
/// <c>VersionMatrixTests_P0 … _P11</c> below, each of which is its own collection. The partitions keep
/// <c>VersionMatrixTests</c> in their names so every existing <c>FullyQualifiedName~VersionMatrixTests</c> filter
/// (plan §0, CI's shard matrix, <c>.claude/skills/gate</c>) still selects them unchanged.
/// </remarks>
/// <typeparam name="TSlot">This partition's slot.</typeparam>
public abstract class VersionMatrixTestsBase<TSlot>
    where TSlot : ITestPartitionSlot
{
    /// <summary>Partition count, chosen from the MEASURED serial cost: 720.5 s ÷ 12 ≈ 60 s per collection, which
    /// is at the assembly's own throughput floor (1,948 s of test time ÷ 32 cores ≈ 61 s), so a thirteenth
    /// partition would buy nothing.</summary>
    public const int Partitions = 12;

    [PartitionedRowSource(nameof(Matrix))]
    public static IEnumerable<object[]> AllMatrix() => VersionMatrixCatalogue.Matrix();

    /// <summary>This partition's share of the (construct × edition) matrix.</summary>
    public static IEnumerable<object[]> Matrix() => TestPartitioning.SliceRows<TSlot>(AllMatrix(), Partitions);

    [Theory]
    [MemberData(nameof(Matrix))]
    public void Construct_MatchesEditionExpectation(string constructId, int edition)
    {
        var c = VersionMatrixCatalogue.ById[constructId];
        bool expectCompiles = VersionMatrixCatalogue.ExpectCompiles(c, edition);
        var (ok, diagnostics) = EditionHarness.Compile(c.Source, edition, c.Copybooks, c.SourceFormat);

        if (expectCompiles)
        {
            Assert.True(ok, $"[{constructId}] expected to COMPILE at COBOL-{edition} (introduced {c.IntroducedIn}"
                + $"{(c.RemovedIn is { } r ? $", removed {r}" : "")}; {c.Vcr}) but failed:\n{string.Join("\n", diagnostics)}");
        }
        else
        {
            Assert.False(ok, $"[{constructId}] expected to be REJECTED at COBOL-{edition} ("
                + (c.Declined is { } dc && edition >= c.IntroducedIn ? $"declined, {dc}"
                   : $"not valid until {c.IntroducedIn}{(c.RemovedIn is { } r ? $" / removed {r}" : "")}")
                + $"; {c.Vcr}) but it compiled.");
            // The two-obligation rule's diagnostic half: reject cells assert the QUALITY of the rejection
            // once their edition-band code exists (P2.7 — expectDiagnostic in the construct catalogue). A DUAL-window
            // row (introduced ≥2002 AND removed — e.g. EXIT METHOD, method WS) rejects with DIFFERENT codes at
            // the two edges: expectDiagnosticBelow (0900 not-yet-introduced) below introducedIn,
            // expectDiagnostic (0902 removed) at/after removedIn (the exit-method-window reactivation
            // contract, landed with OO slice 2). A DECLINED row names its decline from its introduction.
            // ExpectedRejection is the one statement of that choice.
            if (VersionMatrixCatalogue.ExpectedRejection(c, edition) is { } code)
            {
                EditionHarness.AssertHasDiagnostic(diagnostics, code);
            }
            // ⛔ ONE STATEMENT, ONE ERROR: a declined row the edition then removes is refused by the
            // gate from its removal on, and the binder's own decline must stay silent there, or the statement draws both.
            if (c.Declined is { } declined && c.RemovedIn is { } removedIn && edition >= removedIn)
            {
                Assert.DoesNotContain(diagnostics, d => d.ToString().Contains(declined, StringComparison.Ordinal));
            }
        }
    }

    [PartitionedRowSource(nameof(IntroducedMatrix))]
    public static IEnumerable<object[]> AllIntroducedMatrix() => VersionMatrixCatalogue.IntroducedMatrix();

    /// <summary>This partition's share of the below-introduction cells.</summary>
    public static IEnumerable<object[]> IntroducedMatrix() =>
        TestPartitioning.SliceRows<TSlot>(AllIntroducedMatrix(), Partitions);

    /// <summary>The introduction contract's SECOND axis (CA14): a construct the targeted edition has NOT YET
    /// acquired is an error under <c>--permissive</c> too, never a warning. <c>--permissive</c> is the §10 #1
    /// MIGRATION mode — it exists so a program written against an older edition still compiles against a newer
    /// one, which is meaningful only for constructs an edition REMOVED. No pre-existing program can legally
    /// contain a construct its own edition had not yet acquired, so there is nothing to migrate and nothing to
    /// be lenient about; <see cref="EditionSeverityPolicy"/> already says so
    /// (<c>For(NotYetIntroduced) =&gt; Error</c> on both axes).
    /// <para>⛔ THIS TEST IS THE REASON THE POLICY IS NOW AUTOMATIC. Until CA14 the permissive axis was tested
    /// ONLY for removal rows, so the ONE site that routed an introduction through the removed-severity seam
    /// (SYNCHRONIZED on a group item) accepted it with a warning under <c>--permissive</c> for two phases with
    /// nothing red. A new introduction row joins this theory the moment it enters the construct catalogue.</para></summary>
    [Theory]
    [MemberData(nameof(IntroducedMatrix))]
    public void IntroducedConstruct_IsRejectedUnderPermissive(string constructId, int edition)
    {
        var c = VersionMatrixCatalogue.ById[constructId];
        var (ok, errors, warnings) = EditionHarness.CompileFull(c.Source, edition, permissive: true, copybooks: c.Copybooks, format: c.SourceFormat);
        Assert.False(ok, $"[{constructId}] is a COBOL-{c.IntroducedIn} introduction and must be REJECTED at "
            + $"COBOL-{edition} under --permissive as well as strict — permissive is the migration mode for "
            + $"REMOVED constructs, not a licence for future ones ({c.Vcr}). It compiled"
            + (warnings.Count > 0 ? $", warning only:\n{string.Join("\n", warnings)}" : " clean."));
        // Same code selection as the strict theory: a dual-window row rejects with its below-edge code.
        if (VersionMatrixCatalogue.ExpectedRejection(c, edition) is { } code)
        {
            EditionHarness.AssertHasDiagnostic(errors, code);
        }
    }

    [PartitionedRowSource(nameof(RemovedMatrix))]
    public static IEnumerable<object[]> AllRemovedMatrix() => VersionMatrixCatalogue.RemovedMatrix();

    /// <summary>This partition's share of the removed-construct cells.</summary>
    public static IEnumerable<object[]> RemovedMatrix() =>
        TestPartitioning.SliceRows<TSlot>(AllRemovedMatrix(), Partitions);

    /// <summary>The §10 #1 migration contract (P2.7): a construct the targeted edition REMOVED must COMPILE
    /// under <c>--permissive</c> — with its edition-band diagnostic carried as a WARNING — preserving the
    /// pre-removal semantics. One theory row per (removed-construct × edition ≥ removedIn).</summary>
    [Theory]
    [MemberData(nameof(RemovedMatrix))]
    public void RemovedConstruct_CompilesPermissive_WithWarning(string constructId, int edition)
    {
        var c = VersionMatrixCatalogue.ById[constructId];
        var (ok, errors, warnings) = EditionHarness.CompileFull(c.Source, edition, permissive: true, copybooks: c.Copybooks, format: c.SourceFormat);
        Assert.True(ok, $"[{constructId}] permissive at COBOL-{edition} must COMPILE (the §10 #1 migration "
            + $"contract): {string.Join("\n", errors)}");
        if (c.ExpectDiagnostic is { } code)
        {
            EditionHarness.AssertHasDiagnostic(warnings, code);
        }
    }

    [PartitionedRowSource(nameof(ObsoleteMatrix))]
    public static IEnumerable<object[]> AllObsoleteMatrix() => VersionMatrixCatalogue.ObsoleteMatrix();

    /// <summary>This partition's share of the obsolete-flag cells.</summary>
    public static IEnumerable<object[]> ObsoleteMatrix() =>
        TestPartitioning.SliceRows<TSlot>(AllObsoleteMatrix(), Partitions);

    /// <summary>The archaic/obsolete flag contract (P2.6, ISO §2023:4.2.12/§2023:4.2.13): an <c>obsoleteIn</c> or <c>archaicIn</c> row
    /// COMPILES throughout its availability window (the element remains conforming) and carries the FIXED
    /// 0903 band WARNING exactly at editions ≥ the earlier of the two, worded "archaic" until <c>obsoleteIn</c> and "obsolete" from it
    /// — never below (a 1985 obsolete element's obsoleteIn is 85, §1985:C.1). A DUAL row
    /// (obsolete then later REMOVED — QUOTE→numeric: obsolete 2014 per Annex E.2 item 21, removed 2023) is
    /// bounded below its <c>removedIn</c>; the removal edge is the ValidAt/RemovedMatrix theories' job and
    /// carries the row's <c>expectDiagnostic</c> (0902), while the obsolete verdict's code is ALWAYS 0903
    /// (<c>ConstructRegistry.Check</c> emits <c>EditionCodes.ObsoleteFlag</c> for every Obsolete verdict).</summary>
    [Theory]
    [MemberData(nameof(ObsoleteMatrix))]
    public void ObsoleteConstruct_CompilesEverywhere_WarnsFromObsoleteEdition(string constructId, int edition)
    {
        var c = VersionMatrixCatalogue.ById[constructId];
        var (ok, errors, warnings) = EditionHarness.CompileFull(c.Source, edition, copybooks: c.Copybooks, format: c.SourceFormat);
        Assert.True(ok, $"[{constructId}] must COMPILE at COBOL-{edition} (archaic ≠ removed): {string.Join("\n", errors)}");
        if (edition >= c.FlaggedFrom)
        {
            EditionHarness.AssertHasDiagnostic(warnings, "COBOL0903");
            // The wording is the edition's own list's (§2002:3.1.10, §2023:4.2.12 archaic; §2023:4.2.13 obsolete).
            bool obsolete = edition >= c.ObsoleteIn;
            string standing = obsolete ? "obsolete" : "archaic";
            Assert.True(warnings.Any(w => w.Code == "COBOL0903" && w.ToString().Contains(standing) && (obsolete || !w.Message.Contains("obsolete as of"))),
                $"[{constructId}] at COBOL-{edition} the COBOL0903 warning should say '{standing}': {string.Join("\n", warnings)}");
        }
        else
        {
            EditionHarness.AssertNoDiagnostic(warnings, "COBOL0903");
        }
    }

    [PartitionedRowSource(nameof(ContinuityCells))]
    public static IEnumerable<object[]> AllContinuityCells() => VersionMatrixCatalogue.ContinuityCells();

    /// <summary>This partition's share of the continuity witness set × later editions.</summary>
    public static IEnumerable<object[]> ContinuityCells() =>
        TestPartitioning.SliceRows<TSlot>(AllContinuityCells(), Partitions);

    /// <summary>INV-1 (continuity), RESTATED at the P2.7 flip (the §10 #1 migration posture) and PROMOTED at rearch
    /// P3 step 8 from a 13-row seed to the FULL in-process sweep — the authoritative gate, replacing the out-of-band
    /// bash sweep (kept only as a CLI convenience). Runs over the corpus witness set (every green∪divergent program
    /// compiles at 85 by definition) × {2002,2014,2023} via the SAME <c>[Theory][MemberData]</c> mechanism as
    /// <see cref="NistDifferentialTestsBase{TSlot}.NistProgram_MatchesGolden"/>. A program that compiles at 85 must
    /// STILL compile at each later edition **UNDER PERMISSIVE** — a permissive break is a regression. Under STRICT a
    /// rejection is legitimate (the removed '85 elements every NIST program carries — LABEL RECORDS in every FD, …)
    /// but must trace to a recognized edition-band code (COBOL08xx/09xx), never a generic parse error. Uses
    /// <c>CheckOnly</c> (parse + edition-validate + bind, no Roslyn backend — the verdict is settled pre-backend,
    /// DEVLOG 627).</summary>
    [Theory]
    [MemberData(nameof(ContinuityCells))]
    public void Cobol85Program_StillCompilesAtLaterEdition(string testName, int edition)
    {
        // INV-1 class (c): a later edition whose own general format orders the same elements otherwise refuses the
        // program, permissive and strict alike (tests/version-matrix/continuity-refusals.json).
        if (VersionMatrixCatalogue.RefusalAt(testName, edition) is { } refusal)
        {
            var (pOk, pErr) = EditionHarness.CompileNist(testName, edition, permissive: true, checkOnly: true);
            VersionMatrixCatalogue.AssertDeclaredRefusal(refusal, edition, pOk, pErr, permissive: true);
            var (sOk, sErr) = EditionHarness.CompileNist(testName, edition, permissive: false, checkOnly: true);
            VersionMatrixCatalogue.AssertDeclaredRefusal(refusal, edition, sOk, sErr, permissive: false);
            return;
        }

        // Permissive: the §10 #1 migration contract — a documented removal warns, never breaks.
        var (permOk, permDiag) = EditionHarness.CompileNist(testName, edition, permissive: true, checkOnly: true);
        Assert.True(permOk, $"[INV-1 continuity] {testName} (compiles at 85) failed PERMISSIVE at COBOL-{edition}; "
            + $"permissive must accept documented removals with warnings (§10 #1) — this is a regression:\n"
            + string.Join("\n", permDiag));

        // Strict: a rejection is legitimate, but a rejection with NO edition-band code (a generic COBOL0001 / a
        // non-edition bind error) is the co-equal-diagnostic violation.
        var (strictOk, strictDiag) = EditionHarness.CompileNist(testName, edition, permissive: false, checkOnly: true);
        if (!strictOk)
        {
            Assert.True(strictDiag.Any(d => VersionMatrixTests.EditionBandCode.IsMatch(d.ToString())),
                $"[INV-1 diagnosis] {testName} strict@COBOL-{edition} was rejected WITHOUT a recognized edition-band "
                + "code (COBOL08xx/09xx):\n" + string.Join("\n", strictDiag));
        }
    }
}

// ⛔ THE TWELVE PARTITIONS. Each is its own xUnit collection, which is the entire point — see
// TestPartitioning for why xUnit v2 offers no other lever, and TestPartitionAudit for the drift gate that
// proves these twelve cover every row of every theory above exactly once. Adding or removing one WITHOUT
// changing VersionMatrixTestsBase<>.Partitions is a RED, not a silent row drop.
/// <summary>Version-matrix partition 0 of <see cref="VersionMatrixTestsBase{TSlot}.Partitions"/>.</summary>
public sealed class VersionMatrixTests_P0 : VersionMatrixTestsBase<Slot0>;

/// <summary>Version-matrix partition 1.</summary>
public sealed class VersionMatrixTests_P1 : VersionMatrixTestsBase<Slot1>;

/// <summary>Version-matrix partition 2.</summary>
public sealed class VersionMatrixTests_P2 : VersionMatrixTestsBase<Slot2>;

/// <summary>Version-matrix partition 3.</summary>
public sealed class VersionMatrixTests_P3 : VersionMatrixTestsBase<Slot3>;

/// <summary>Version-matrix partition 4.</summary>
public sealed class VersionMatrixTests_P4 : VersionMatrixTestsBase<Slot4>;

/// <summary>Version-matrix partition 5.</summary>
public sealed class VersionMatrixTests_P5 : VersionMatrixTestsBase<Slot5>;

/// <summary>Version-matrix partition 6.</summary>
public sealed class VersionMatrixTests_P6 : VersionMatrixTestsBase<Slot6>;

/// <summary>Version-matrix partition 7.</summary>
public sealed class VersionMatrixTests_P7 : VersionMatrixTestsBase<Slot7>;

/// <summary>Version-matrix partition 8.</summary>
public sealed class VersionMatrixTests_P8 : VersionMatrixTestsBase<Slot8>;

/// <summary>Version-matrix partition 9.</summary>
public sealed class VersionMatrixTests_P9 : VersionMatrixTestsBase<Slot9>;

/// <summary>Version-matrix partition 10.</summary>
public sealed class VersionMatrixTests_P10 : VersionMatrixTestsBase<Slot10>;

/// <summary>Version-matrix partition 11.</summary>
public sealed class VersionMatrixTests_P11 : VersionMatrixTestsBase<Slot11>;

/// <summary>
/// The version matrix's WHOLE-CATALOGUE facts — the assertions that are about the catalogue itself rather than
/// about one (construct × edition) cell, so they must run ONCE and are deliberately NOT on the partitioned base
/// (an inherited <c>[Fact]</c> would run twelve times and inflate the count twelvefold).
/// </summary>
public sealed class VersionMatrixTests
{
    /// <summary>A recognized edition diagnostic (the 0900–0903 band or any pinned 08xx gate, plus the 15xx
    /// conformance-requirement band) — as opposed to a generic <c>COBOL0001</c> parse error. The point is "a COBOL####
    /// code diagnosed the edition delta." The 15xx band is included because a version-conditioned structural SR read
    /// directly in the binder (the CheckDigitCapacity/binder-reads-edition doctrine — e.g. VCR 18/31's external-file
    /// FILE-STATUS/RELATIVE-KEY consistency, COBOL1573/1575) reports in that band, not 08xx/09xx: for a CONTINUITY
    /// witness (green at 85 by construction), ANY 15xx ERROR surfacing only at a later edition is necessarily
    /// edition-conditioned — an edition-invariant 15xx SR would have errored at 85 too and excluded the program from
    /// the green set — so it is a legitimate recognized-edition rejection, never a generic parse error.</summary>
    internal static readonly System.Text.RegularExpressions.Regex EditionBandCode =
        new(@"COBOL(0[89]|15)\d\d", System.Text.RegularExpressions.RegexOptions.Compiled);

    /// <summary>Every pending row must carry its activation contract: an owning-phase note in the description
    /// and edition metadata good enough to freeze — pending is a scheduling state, never a metadata hole.</summary>
    [Fact]
    public void PendingRows_AreCataloguedWithActivationContracts()
    {
        foreach (var c in VersionMatrixCatalogue.All.Where(c => c.Status == "pending"))
        {
            Assert.Contains("PENDING", c.Description, StringComparison.Ordinal);
            Assert.False(string.IsNullOrWhiteSpace(c.Vcr), $"{c.Id}: pending row without a vcr citation");
            Assert.False(string.IsNullOrWhiteSpace(c.Source), $"{c.Id}: pending row without a source program");
        }

        Assert.All(VersionMatrixCatalogue.All,
            c => Assert.True(c.Status is "active" or "pending", $"{c.Id}: bad status '{c.Status}'"));
    }

    /// <summary>The ST representative is a DOCUMENTED removal, not a continuity witness: NIST programs carry
    /// obsolete '85 elements DELETED by ISO/IEC 1989:2002 — ST101A's FDs write LABEL RECORDS (0902, the
    /// validator's first gate, DEVLOG 588) and its SD writes DATA RECORDS (0873, still binder-side) — so it
    /// must compile at 85 and REJECT at 2002+ STRICT with a recognized edition-band code. The validator
    /// fail-fasts BEFORE Emit, so today only the 0902s surface; once P2.6 migrates the SD 0873 gate into the
    /// validator (one enforcement site), BOTH appear in the one pass — re-assert 0873 then. Under PERMISSIVE
    /// it must COMPILE (the removals warn), which the continuity theory above already witnesses.</summary>
    [Fact]
    public void St101A_DocumentedRemovals_RejectStrictAt2002Plus()
    {
        var (ok85, _) = EditionHarness.CompileNist("ST101A", 85);
        Assert.True(ok85, "ST101A must compile at --std 85");
        var (ok, diagnostics) = EditionHarness.CompileNist("ST101A", 2023);
        Assert.False(ok, "ST101A's removed '85 elements must be rejected at COBOL-2023 strict");
        Assert.Contains(diagnostics, d => d.Code == "COBOL0902");   // the FD LABEL RECORDS gate
        // Both removed elements surface in the ONE validator pass because the SD DATA RECORDS 0873 gate
        // is validator-side (Table-7 row 7.1): the fail-fast does not hide it behind Emit.
        Assert.Contains(diagnostics, d => d.Code == "COBOL0873");
    }
}
