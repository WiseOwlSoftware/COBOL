// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Backend.Cil.IlFixtures;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ THE STATEMENT-SKELETON DIFFERENTIAL (kb/Work PB6862, plan r2 W1-6; the library is <see cref="StatementSkeleton"/>): for each
/// sequence-point range the Roslyn image and each CIL writer's image hold the same member references, field accesses and
/// strings. Two layers:
/// <list type="bullet">
/// <item>PLANTED PAIRS prove the comparison itself: a loop tested at the top against the same loop tested at the bottom
/// (equal, the condition under the body's point, or under its own point as Roslyn lays out a <c>while</c>), and pairs that
/// differ by exactly one member, field or string (reported, with the kind and both sides).</item>
/// <item>The WITNESSES (<see cref="CilWitnesses"/>) are compiled by the C# back end and by each CIL writer; the Roslyn image is
/// compared with srm's and with cecil's, and srm's with cecil's (the lowering is writer-neutral, so those two are equal).</item>
/// </list>
/// </summary>
public sealed class CilStatementSkeletonTests
{
    private const TypeAttributes StaticClass = TypeAttributes.Public | TypeAttributes.Abstract | TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit;

    // ── The planted pairs ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>What a planted module calls, loads and stores, so a pair differs in exactly one of them.</summary>
    private readonly record struct Plan(bool Rotated, string BodyCallee = "Max", string Text = "T", string FieldName = "F1", bool Hidden = false, bool PointAtCondition = false);

    /// <summary>Four statements: (1) TOTAL = 0 and I = 0; (2) the loop, whose condition calls Math.Max(I, 0) and tests it against 3;
    /// (3) the body, TOTAL = Math.Max|Min(TOTAL, I) and I = I + 1; (4) a string, a static field and the return. A top-tested loop
    /// holds its condition at the head of statement 2; a bottom-tested loop enters it by a <c>br</c> and holds it after the body,
    /// under statement 3's point, or (<see cref="Plan.PointAtCondition"/>, Roslyn's layout of a <c>while</c>: the <c>br</c> under
    /// statement 1's range with no point of its own) under statement 2's point, marked at the condition.</summary>
    private static IlModule Module(Plan plan)
    {
        IlModule m = NewModule("Skeleton");
        var bcl = new Bcl(m);
        IlDocument source = m.Document("skeleton/loop.cob");
        IlTypeDef type = m.DefineType("Fixtures", "Skeleton", StaticClass, bcl.Object);
        IlTypeRef math = bcl.Type("System", "Math");
        IlMethodRef max = m.MethodRef(math, "Max", Static(I4, I4, I4)), body = m.MethodRef(math, plan.BodyCallee, Static(I4, I4, I4));
        IlFieldDef f1 = type.DefineField("F1", FieldAttributes.Public | FieldAttributes.Static, I4);
        IlFieldDef f2 = type.DefineField("F2", FieldAttributes.Public | FieldAttributes.Static, I4);
        IlFieldDef field = plan.FieldName == "F1" ? f1 : f2;
        Method(type, "Run", Static(I4), [], b =>
        {
            IlLocal total = b.DeclareLocal(I4), i = b.DeclareLocal(I4);
            IlLabel top = b.DefineLabel(), check = b.DefineLabel(), exit = b.DefineLabel();
            b.MarkSequencePoint(source, 1, 8, 1, 30);
            b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Stloc, total); b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Stloc, i);

            if (!plan.PointAtCondition) b.MarkSequencePoint(source, 2, 8, 2, 40);
            if (plan.Rotated)
            {
                b.Branch(IlOp.Br, check);
                b.MarkLabel(top);
            }
            else
            {
                b.MarkLabel(top);
                Condition(b, i, max);
                b.Branch(IlOp.Bge, exit);
            }

            b.MarkSequencePoint(source, 3, 8, 3, 40);
            b.Emit(IlOp.Ldloc, total); b.Emit(IlOp.Ldloc, i);
            if (plan.Hidden) b.MarkHiddenSequencePoint(source);
            b.Emit(IlOp.Call, body); b.Emit(IlOp.Stloc, total);
            b.Emit(IlOp.Ldloc, i); b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Add); b.Emit(IlOp.Stloc, i);
            if (plan.Rotated)
            {
                b.MarkLabel(check);
                if (plan.PointAtCondition) b.MarkSequencePoint(source, 2, 8, 2, 40);
                Condition(b, i, max);
                b.Branch(IlOp.Blt, top);
            }
            else
            {
                b.Branch(IlOp.Br, top);
                b.MarkLabel(exit);
            }

            b.MarkSequencePoint(source, 4, 8, 4, 40);
            b.Emit(IlOp.Ldstr, plan.Text); b.Emit(IlOp.Pop);
            b.Emit(IlOp.Ldsfld, field); b.Emit(IlOp.Pop);
            b.Emit(IlOp.Ldloc, total);
            b.Emit(IlOp.Ret);
        });
        return m;
    }

    /// <summary>I = Math.Max(I, 0) compared with 3: the loop's condition operands (the caller emits the branch).</summary>
    private static void Condition(IlBodyBuilder b, IlLocal i, IlMethodRef max)
    {
        b.Emit(IlOp.Ldloc, i); b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Call, max); b.Emit(IlOp.Ldc_I4, 3);
    }

    private static SkeletonReport Differ(Plan left, Plan right, IIlWriter writer)
    {
        Emitted l = Emitted.Write(writer, Module(left)), r = Emitted.Write(writer, Module(right));
        return StatementSkeleton.Compare((l.Pe, l.Pdb), (r.Pe, r.Pdb));
    }

    public static TheoryData<string> WriterNames => Writers.Names;

    /// <summary>A loop tested at the top and the same loop tested at the bottom (its condition under the body's point) have
    /// the same skeleton: the rotation is normalized, and the four ranges are all compared.</summary>
    [Theory]
    [MemberData(nameof(WriterNames))]
    public void ARotatedLoop_HasTheSameSkeleton(string writer)
    {
        SkeletonReport report = Differ(new Plan(Rotated: false), new Plan(Rotated: true), Writers.Of(writer));
        Assert.True(report.Equal, report.Describe());
        Assert.Equal(4, report.Ranges);
    }

    /// <summary>ROSLYN'S LAYOUT (kb/Work PB6862 review R1-1; a MOVE then an inline PERFORM UNTIL compiled with <c>--backend
    /// csharp</c>): the entry <c>br</c> carries no point and lies in the statement before the loop, and the condition after the
    /// body starts with the loop's own visible point. That condition is the loop's range already, so it is not moved, and the
    /// image equals the top-tested loop's. Moving it would put the condition under statement 1 and leave statement 2 empty.</summary>
    [Theory]
    [MemberData(nameof(WriterNames))]
    public void RoslynsLoopLayout_PointAtTheCondition_HasTheSkeletonOfATopTestedLoop(string writer)
    {
        SkeletonReport report = Differ(new Plan(Rotated: false), new Plan(Rotated: true, PointAtCondition: true), Writers.Of(writer));
        Assert.True(report.Equal, report.Describe());
        Assert.Equal(4, report.Ranges);
        SkeletonReport againstRotated = Differ(new Plan(Rotated: true), new Plan(Rotated: true, PointAtCondition: true), Writers.Of(writer));
        Assert.True(againstRotated.Equal, againstRotated.Describe());
    }

    /// <summary>Hidden points end no range: a hidden point inside statement 3 changes no range, and is only counted.</summary>
    [Theory]
    [MemberData(nameof(WriterNames))]
    public void AHiddenPoint_EndsNoRange_AndIsCounted(string writer)
    {
        SkeletonReport report = Differ(new Plan(Rotated: false), new Plan(Rotated: true, Hidden: true), Writers.Of(writer));
        Assert.True(report.Equal, report.Describe());
        Assert.Equal(4, report.Ranges);
        Assert.Equal((0, 1), (report.HiddenLeft, report.HiddenRight));
    }

    /// <summary>Without the normalization the same pair would differ: the bottom condition lies under statement 3's point.
    /// The pair differs by rotation only; this pins that the equality above is the normalization's, by checking the rotated
    /// module's own ranges hold the condition's member where a top-tested loop holds it (statement 2), not under statement 3.</summary>
    [Theory]
    [MemberData(nameof(WriterNames))]
    public void ARotatedLoopsCondition_IsAttributedToItsEntryRange(string writer)
    {
        Emitted rotated = Emitted.Write(Writers.Of(writer), Module(new Plan(Rotated: true)));
        // Compare the rotated image with a top-tested one whose BODY calls Min: only statement 3's member differs, so the
        // condition's Max under statement 3's point in the rotated image is not reported there.
        Emitted other = Emitted.Write(Writers.Of(writer), Module(new Plan(Rotated: false, BodyCallee: "Min")));
        SkeletonDifference only = Assert.Single(StatementSkeleton.Compare((rotated.Pe, rotated.Pdb), (other.Pe, other.Pdb)).Differences);
        Assert.Equal(SkeletonKind.Member, only.Kind);
        Assert.Contains("(3,8)-(3,40)", only.Range);
        Assert.Contains("Math::Max", Assert.Single(only.Left));
        Assert.Contains("Math::Min", Assert.Single(only.Right));
    }

    [Theory]
    [MemberData(nameof(WriterNames))]
    public void AMemberReference_ThatDiffers_IsReported(string writer)
    {
        SkeletonReport report = Differ(new Plan(Rotated: true), new Plan(Rotated: true, BodyCallee: "Min"), Writers.Of(writer));
        SkeletonDifference d = Assert.Single(report.Differences);
        Assert.Equal(SkeletonKind.Member, d.Kind);
        Assert.Contains("(3,8)-(3,40)", d.Range);
        Assert.Contains("Max", Assert.Single(d.Left));
        Assert.Contains("Min", Assert.Single(d.Right));
    }

    [Theory]
    [MemberData(nameof(WriterNames))]
    public void AFieldAccess_ThatDiffers_IsReported(string writer)
    {
        SkeletonReport report = Differ(new Plan(Rotated: false), new Plan(Rotated: false, FieldName: "F2"), Writers.Of(writer));
        SkeletonDifference d = Assert.Single(report.Differences);
        Assert.Equal(SkeletonKind.Field, d.Kind);
        Assert.Contains("(4,8)-(4,40)", d.Range);
        Assert.Contains("::F1", Assert.Single(d.Left));
        Assert.Contains("::F2", Assert.Single(d.Right));
    }

    [Theory]
    [MemberData(nameof(WriterNames))]
    public void AString_ThatDiffers_IsReported(string writer)
    {
        SkeletonReport report = Differ(new Plan(Rotated: false), new Plan(Rotated: false, Text: "U"), Writers.Of(writer));
        SkeletonDifference d = Assert.Single(report.Differences);
        Assert.Equal(SkeletonKind.String, d.Kind);
        Assert.Contains("(4,8)-(4,40)", d.Range);
        Assert.Equal("\"T\"", Assert.Single(d.Left));
        Assert.Equal("\"U\"", Assert.Single(d.Right));
        Assert.Contains("\"Kind\":\"String\"", report.ToJson());
    }

    // ── The witnesses ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.All.Select(w => w.Name)];

    private static bool Update => Environment.GetEnvironmentVariable("WISEOWL_COBOL_UPDATE_SNAPSHOTS") == "1";

    private static string BaselineDirectory => Path.Combine(TestRepo.Root, "tests", "WiseOwl.Cobol.Tests.Unit", "Backend", "Cil", "Families", "skeleton-baseline");

    private static string BaselineFile(string witness) => Path.Combine(BaselineDirectory, witness + ".txt");

    /// <summary>Every baseline names an enrolled witness (kb/Work PB6862 review R1-3): a baseline whose witness was renamed or
    /// removed from <see cref="CilWitnesses"/> is never read again, so it is an orphan and fails here by name.</summary>
    [Fact]
    public void EveryBaseline_NamesAnEnrolledWitness()
    {
        string[] orphans = Orphans(Directory.EnumerateFiles(BaselineDirectory), CilWitnesses.All.Select(w => w.Name));
        Assert.True(orphans.Length == 0, $"skeleton-baseline/ holds file(s) of no enrolled witness: {string.Join(", ", orphans)}");
    }

    /// <summary>The orphan check finds a renamed witness's baseline and a file that is no baseline, and passes an enrolled one.</summary>
    [Fact]
    public void TheOrphanCheck_FindsABaselineOfNoWitness()
    {
        string[] files = [Path.Combine("d", "cil2.txt"), Path.Combine("d", "renamed.txt"), Path.Combine("d", "cil3.bak")];
        Assert.Equal(["cil3.bak", "renamed.txt"], Orphans(files, ["cil2", "cil3"]));
    }

    /// <summary>The files of <paramref name="files"/> that are not <c>&lt;witness&gt;.txt</c> of an enrolled witness, by name.</summary>
    private static string[] Orphans(IEnumerable<string> files, IEnumerable<string> witnesses)
    {
        HashSet<string> enrolled = new(witnesses, StringComparer.Ordinal);
        return [.. files
            .Where(f => Path.GetExtension(f) != ".txt" || !enrolled.Contains(Path.GetFileNameWithoutExtension(f)))
            .Select(f => Path.GetFileName(f))
            .Order(StringComparer.Ordinal)];
    }

    /// <summary>A report's differences as baseline text: one entry per differing range and kind, both sides in full.</summary>
    private static string Lines(SkeletonReport report) => string.Concat(report.Differences.Select(d =>
        $"{d.Method} @ {d.Range} {d.Kind}\n  roslyn: {string.Join(" ; ", d.Left)}\n  cil:    {string.Join(" ; ", d.Right)}\n"));

    /// <summary>For each witness: srm's and cecil's images have ONE skeleton (one lowering, two writers: no difference at all),
    /// and the Roslyn image's skeleton against EACH writer's is the recorded baseline of the witness
    /// (<c>skeleton-baseline/&lt;witness&gt;.txt</c>): the differences the two emitters have today. The baseline is exact, so a NEW
    /// difference fails, and a closed one fails until its entry is removed (re-baseline with
    /// <c>WISEOWL_COBOL_UPDATE_SNAPSHOTS=1</c>, local only). The census's <c>skeleton</c> column is this comparison over the whole
    /// population; the baseline is its witness subset.</summary>
    [Theory]
    [MemberData(nameof(Witnesses))]
    public void TheWitnesses_HaveTheSkeletonOfTheRoslynImage_ApartFromTheBaseline(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            (byte[] Pe, byte[] Pdb)[] images = [.. compilations.Select(c => (File.ReadAllBytes(c.Dll), File.ReadAllBytes(c.Pdb)))];
            SkeletonReport writers = StatementSkeleton.Compare(images[1], images[2]);
            Assert.True(writers.Equal, $"{witness}: srm and cecil skeletons differ\n{writers.Describe()}");
            string srm = Lines(StatementSkeleton.Compare(images[0], images[1])), cecil = Lines(StatementSkeleton.Compare(images[0], images[2]));
            Assert.True(srm == cecil, $"{witness}: roslyn against srm and against cecil differ\nsrm:\n{srm}\ncecil:\n{cecil}");
            string file = BaselineFile(name);
            if (Update)
            {
                Directory.CreateDirectory(Path.GetDirectoryName(file)!);
                if (srm.Length == 0) File.Delete(file); else File.WriteAllText(file, srm);
                return;
            }
            string expected = File.Exists(file) ? File.ReadAllText(file).ReplaceLineEndings("\n") : "";
            Assert.True(expected == srm, $"{witness}: the Roslyn image's skeleton against the CIL images' is not the baseline\nbaseline ({file}):\n{expected}\nactual:\n{srm}");
        });
    }
}
