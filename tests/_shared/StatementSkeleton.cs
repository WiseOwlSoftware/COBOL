// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>What a statement-skeleton difference is about (kb/Work PB6862).</summary>
internal enum SkeletonKind
{
    /// <summary>The method references the range calls, constructs or takes the address of, in order.</summary>
    Member,
    /// <summary>The fields the range loads or stores, in order.</summary>
    Field,
    /// <summary>The string literals the range loads, in order.</summary>
    String,
    /// <summary>The range exists in one image only and holds no member, field or string (a range with facts reports those instead).</summary>
    Range,
}

/// <summary>
/// ONE DIFFERING SEQUENCE-POINT RANGE (the per-case record of the census's <c>skeleton</c> column, kb/Work PB6862): the method
/// and the range, the kind of fact that differs, and both sides' values in IL order, so a consumer prints or counts them with
/// no re-reading of the images.
/// </summary>
/// <param name="Method">The method as <c>Type::Name signature</c> (a nested type as <c>Outer/Inner</c>).</param>
/// <param name="Range">The range as its statement's document and span, <c>doc (line,col)-(line,col)</c>.</param>
/// <param name="Kind">What differs.</param>
/// <param name="Left">The left image's values (for <see cref="SkeletonKind.Range"/>, <c>present</c> or <c>absent</c>).</param>
/// <param name="Right">The right image's values.</param>
internal sealed record SkeletonDifference(string Method, string Range, SkeletonKind Kind, ImmutableArray<string> Left, ImmutableArray<string> Right);

/// <summary>The differential of two images.</summary>
/// <param name="Ranges">The ranges of both images, each counted once (a range both images hold is one).</param>
/// <param name="HiddenLeft">The left image's hidden sequence points (0xFEEFEE), which are not ranges (see <see cref="StatementSkeleton"/>).</param>
/// <param name="HiddenRight">The right image's hidden sequence points.</param>
/// <param name="Differences">The differing ranges, in the left image's method and range order, then the right's.</param>
internal sealed record SkeletonReport(int Ranges, int HiddenLeft, int HiddenRight, ImmutableArray<SkeletonDifference> Differences)
{
    private static readonly JsonSerializerOptions s_json = new() { Converters = { new JsonStringEnumConverter() }, WriteIndented = false };

    /// <summary>Whether the two images' skeletons are equal.</summary>
    public bool Equal => Differences.IsEmpty;

    /// <summary>The report as one JSON object (the census's record).</summary>
    public string ToJson() => JsonSerializer.Serialize(this, s_json);

    /// <summary>The differences as text a failed assertion prints, at most <paramref name="max"/> of them.</summary>
    public string Describe(int max = 20)
    {
        var w = new StringBuilder();
        w.Append(Differences.Length).Append(" differing range(s) of ").Append(Ranges).Append('\n');
        foreach (SkeletonDifference d in Differences.Take(max))
            w.Append("  ").Append(d.Method).Append(" @ ").Append(d.Range).Append(' ').Append(d.Kind)
                .Append("\n    left:  ").Append(string.Join(" | ", d.Left)).Append("\n    right: ").Append(string.Join(" | ", d.Right)).Append('\n');
        if (Differences.Length > max) w.Append("  ... ").Append(Differences.Length - max).Append(" more\n");
        return w.ToString();
    }
}

/// <summary>
/// THE STATEMENT-SKELETON DIFFERENTIAL (kb/Work PB6862, plan r2 W1-6): for each sequence-point range of two images of one
/// program (the Roslyn image and a CIL writer's, or the two CIL writers'), the member references, the field accesses and the
/// strings of the range's code, compared as ordered lists. It reads the two assemblies and portable PDBs with
/// System.Reflection.Metadata and renders operands by name (<see cref="IlDecodedView.Methods"/>), so it is independent of
/// both back ends and callable from the gate test and from the census.
/// <list type="bullet">
/// <item>A RANGE is a statement's: a visible sequence point and the code from it to the method's next visible point (or the body's
/// end), the reading <c>ObjectCodeMapReader</c> gives (DESIGN-listing section 6.9), with the points of one span merged into one
/// range (the C# back end writes one point per C# statement a COBOL statement lowers to, a CIL back end one), their code
/// concatenated in IL order. That reader is internal to the compiler assembly and
/// <c>tests/_shared</c> compiles into projects that do not reference it, so the same rule is written here over the same
/// metadata reader. Code before a method's first visible point is no range.</item>
/// <item>HIDDEN POINTS (0xFEEFEE) END NO RANGE: their code belongs to the range before them, as in the reader. Their equality is
/// the census's D5 column (the visible and hidden point sets); this differential reports only their counts, so one fact is
/// judged in one place.</item>
/// <item>LOOP ROTATION: a loop tested at the bottom is entered by an unconditional <c>br</c> to its condition; a loop tested at
/// the top has the condition where the <c>br</c> would be. Roslyn and a hand writer place it differently, and a writer may put
/// the bottom condition under the last body statement's point. The condition block of a bottom-tested loop (from the <c>br</c>'s
/// target to the backward branch) is attributed to the range of the entry <c>br</c>, appended after that range's other code,
/// which is where a top-tested loop's condition is read. A rotated but equivalent loop then compares equal. A condition block
/// in which a visible point starts is NOT moved: it is already a statement's own range (Roslyn's layout of every <c>while</c>,
/// the loop's point at the condition and none on the entry <c>br</c>), where a top-tested loop holds it too.</item>
/// </list>
/// </summary>
internal static class StatementSkeleton
{
    /// <summary>Compare <paramref name="left"/> and <paramref name="right"/>.</summary>
    public static SkeletonReport Compare((byte[] Pe, byte[] Pdb) left, (byte[] Pe, byte[] Pdb) right)
    {
        Image l = Read(left.Pe, left.Pdb), r = Read(right.Pe, right.Pdb);
        var differences = ImmutableArray.CreateBuilder<SkeletonDifference>();
        int ranges = 0;
        foreach (string method in l.Methods.Keys.Concat(r.Methods.Keys.Where(k => !l.Methods.ContainsKey(k))))
        {
            l.Methods.TryGetValue(method, out Dictionary<string, Facts>? lm);
            r.Methods.TryGetValue(method, out Dictionary<string, Facts>? rm);
            foreach (string range in (lm?.Keys ?? Enumerable.Empty<string>()).Concat((rm?.Keys ?? Enumerable.Empty<string>()).Where(k => lm is null || !lm.ContainsKey(k))))
            {
                ranges++;
                Facts? a = null, b = null;
                lm?.TryGetValue(range, out a);
                rm?.TryGetValue(range, out b);
                Add(differences, method, range, a, b);
            }
        }
        return new SkeletonReport(ranges, l.Hidden, r.Hidden, differences.ToImmutable());
    }

    private static void Add(ImmutableArray<SkeletonDifference>.Builder into, string method, string range, Facts? a, Facts? b)
    {
        Facts left = a ?? Facts.None, right = b ?? Facts.None;
        bool any = false;
        foreach (var (kind, x, y) in new[]
        {
            (SkeletonKind.Member, left.Members, right.Members),
            (SkeletonKind.Field, left.Fields, right.Fields),
            (SkeletonKind.String, left.Strings, right.Strings),
        })
            if (!x.SequenceEqual(y))
            {
                into.Add(new SkeletonDifference(method, range, kind, x, y));
                any = true;
            }
        if (!any && (a is null) != (b is null))
            into.Add(new SkeletonDifference(method, range, SkeletonKind.Range, [a is null ? "absent" : "present"], [b is null ? "absent" : "present"]));
    }

    /// <summary>The three fact lists of one range, each in IL order (a moved loop condition last).</summary>
    private sealed record Facts(ImmutableArray<string> Members, ImmutableArray<string> Fields, ImmutableArray<string> Strings)
    {
        public static readonly Facts None = new([], [], []);
    }

    /// <summary>One image: its ranges by method and range key, and its hidden point count.</summary>
    private sealed record Image(Dictionary<string, Dictionary<string, Facts>> Methods, int Hidden);

    private static Image Read(byte[] pe, byte[] pdb)
    {
        using MetadataReaderProvider provider = MetadataReaderProvider.FromPortablePdbImage(ImmutableArray.Create(pdb));
        MetadataReader debug = provider.GetMetadataReader();
        var methods = new Dictionary<string, Dictionary<string, Facts>>(StringComparer.Ordinal);
        int hidden = 0;
        foreach (IlDecodedView.DecodedMethod method in IlDecodedView.Methods(pe))
        {
            MethodDebugInformation info = debug.GetMethodDebugInformation(method.Handle.ToDebugInformationHandle());
            if (info.SequencePointsBlob.IsNil) continue;
            var visible = new List<SequencePoint>();
            foreach (SequencePoint point in info.GetSequencePoints())
                if (point.IsHidden) hidden++;
                else visible.Add(point);
            if (visible.Count == 0) continue;
            visible.Sort((x, y) => x.Offset.CompareTo(y.Offset));

            ImmutableArray<IlDecodedView.Instruction> code = method.Instructions;
            int[] owner = new int[code.Length];
            int current = -1, next = 0;
            for (int i = 0; i < code.Length; i++)
            {
                while (next < visible.Count && visible[next].Offset <= code[i].Offset) current = next++;
                owner[i] = current;
            }
            bool[] moved = new bool[code.Length];
            Rotate(code, owner, moved, visible);

            // A range is a STATEMENT's: the points of one span (the C# back end writes one per C# statement a COBOL statement
            // lowers to, a CIL back end one) are one range, their code concatenated in IL order.
            var groups = new Dictionary<string, int>(StringComparer.Ordinal);
            var group = new int[visible.Count];
            for (int r = 0; r < visible.Count; r++)
            {
                SequencePoint p = visible[r];
                string span = $"{debug.GetString(debug.GetDocument(p.Document).Name)} ({p.StartLine},{p.StartColumn})-({p.EndLine},{p.EndColumn})";
                if (!groups.TryGetValue(span, out group[r])) groups.Add(span, group[r] = groups.Count);
            }

            // Bucket the code once: a range's own instructions in IL order, then the loop conditions attributed to it.
            var own = new List<IlDecodedView.Instruction>[groups.Count];
            var attributed = new List<IlDecodedView.Instruction>[groups.Count];
            for (int g = 0; g < groups.Count; g++) (own[g], attributed[g]) = ([], []);
            for (int i = 0; i < code.Length; i++)
                if (owner[i] >= 0) (moved[i] ? attributed : own)[group[owner[i]]].Add(code[i]);

            var byRange = new Dictionary<string, Facts>(StringComparer.Ordinal);
            foreach (var (span, g) in groups)
            {
                var members = ImmutableArray.CreateBuilder<string>();
                var fields = ImmutableArray.CreateBuilder<string>();
                var strings = ImmutableArray.CreateBuilder<string>();
                foreach (IlDecodedView.Instruction instruction in own[g].Concat(attributed[g]))
                    if (instruction.IsMember) members.Add(instruction.Operand);
                    else if (instruction.IsField) fields.Add(instruction.Operand);
                    else if (instruction.IsString) strings.Add(instruction.Operand);
                byRange.Add(span, new Facts(members.ToImmutable(), fields.ToImmutable(), strings.ToImmutable()));
            }
            methods[method.Key] = byRange;
        }
        return new Image(methods, hidden);
    }

    /// <summary>Attribute the condition block of each bottom-tested loop to the range of its entry branch (see the type's
    /// summary): the instruction before a backward branch's target is an unconditional <c>br</c> to a label C inside the loop,
    /// and the instructions from C to the backward branch are the condition. A condition in which a visible point starts is the
    /// loop's own range already and stays where it is.</summary>
    private static void Rotate(ImmutableArray<IlDecodedView.Instruction> code, int[] owner, bool[] moved, List<SequencePoint> visible)
    {
        for (int back = 0; back < code.Length; back++)
        {
            IlDecodedView.Instruction branch = code[back];
            if (branch.Targets.Length != 1 || branch.Targets[0] > branch.Offset) continue;
            int head = IndexAt(code, branch.Targets[0]);
            if (head <= 0) continue;
            IlDecodedView.Instruction entry = code[head - 1];
            if (!entry.IsUnconditionalBranch || entry.Targets.Length != 1) continue;
            int condition = entry.Targets[0];
            if (condition < code[head].Offset || condition > branch.Offset || owner[head - 1] < 0) continue;
            if (visible.Exists(p => p.Offset >= condition && p.Offset <= branch.Offset)) continue;
            for (int j = IndexAt(code, condition); j >= 0 && j <= back; j++)
            {
                owner[j] = owner[head - 1];
                moved[j] = true;
            }
        }
    }

    private static int IndexAt(ImmutableArray<IlDecodedView.Instruction> code, int offset)
    {
        int lo = 0, hi = code.Length - 1;
        while (lo <= hi)
        {
            int mid = (lo + hi) >>> 1;
            if (code[mid].Offset == offset) return mid;
            if (code[mid].Offset < offset) lo = mid + 1; else hi = mid - 1;
        }
        return -1;
    }
}
