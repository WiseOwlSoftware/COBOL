// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ HOW THE TREE STATES LONG TEXT (kb/Work PB8240). A string constant is an entry of the assembly's user-string heap (ECMA-335 II.24.2.4), which an <c>ldstr</c> addresses with 24 bits, so all the
/// text constants of one module share 16 MB, 8,388,608 characters. The text a figurative constant or an <c>ALL literal</c> stands for is repeated "until the size of the resultant string is greater than
/// or equal to the number of character positions in the associated data item" (ISO §2023:8.3.3.6.4 GR2), so one item of 10,000,000 positions passes that limit. Repeated text longer than
/// <see cref="Threshold"/> is therefore a fill of its unit: <c>new string(c, n)</c> or <c>CobolString.Repeat(unit, n)</c>, never the expanded characters.
/// <list type="bullet">
/// <item><see cref="Repeated"/> states the text of an <c>ALL literal</c> at a width known at compile time: every lowering of one calls it.</item>
/// <item><see cref="Compact"/> is the one pass over the finished module that finds the runs in the long constants a composer made of several parts (a group's VALUE cut to its members, a level-88
/// value, folded neighbours), so no composer has a rule of its own.</item>
/// <item><see cref="HeapBytes"/> measures what the module's text still takes; past <see cref="HeapLimit"/> no back end can write the assembly (COBOL9740,
/// <see cref="TreePrinterBackend"/>).</item>
/// </list>
/// </summary>
internal static class LongText
{
    /// <summary>The longest text that is always one constant. A program would need 8,192 different texts of this length to fill the heap.</summary>
    public const int Threshold = 1024;

    /// <summary>The bytes the user-string heap can address (a 24-bit offset, ECMA-335 III.1.9), less the room a printer's own strings take.</summary>
    public const long HeapLimit = 0x1000000 - 0x10000;

    /// <summary>The longest unit a run is looked for with: longer than the longest literal of any edition (8,191 characters, ISO §2023:8.3.3.2.3 SR1).</summary>
    private const int LongestUnit = 8192;

    /// <summary>The characters that must agree before a distance is tried as a period.</summary>
    private const int Probe = 32;

    /// <summary>The shortest run that becomes a call.</summary>
    private const int ShortestRun = Threshold / 2;

    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly CtorRef StringOfFill = new(Text, [Char, Int]);

    /// <summary>The text of <paramref name="literal"/> repeated to <paramref name="width"/> characters (ISO §2023:8.3.3.6.4 GR2; <see cref="CobolString.FigToWidth"/>, the runtime's one rule):
    /// a constant when it is short, else the literal's whole repetitions as a call and its cut last one as a constant.</summary>
    public static EmitExpr Repeated(EmitBuilder b, string literal, int width)
    {
        if (width <= Threshold || literal.Length > width / 2) return b.Constant(Text, CobolString.FigToWidth(literal, width));
        if (literal.Length == 0) return Run(b, " ", width);
        int rest = width % literal.Length;
        var whole = Run(b, literal, width / literal.Length);
        return rest == 0 ? whole : b.Concat(whole, b.Constant(Text, literal[..rest]));
    }

    private static EmitExpr Run(EmitBuilder b, string unit, int count) =>
        unit.Length == 1
            ? b.New(StringOfFill, b.Constant(Char, unit[0]), b.Constant(Int, count))
            : b.Call(RuntimeRefs.CobolString.Repeat, null, b.Constant(Text, unit), b.Constant(Int, count));

    // ── the pass ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><paramref name="module"/> with every long string constant a body or an initializer evaluates stated by its runs (<see cref="Pieces"/>). A module without one is returned as it is: the
    /// pass then only walks it.</summary>
    public static EmitModule Compact(EmitModule module)
    {
        bool any = false;
        Constants(module, text => any |= text.Length > Threshold);
        if (!any) return module;
        return module with
        {
            Units = [.. module.Units.Select(unit => unit with { Body = EmitRewrite.Rewrite(unit.Body, Shorter) })],
            Declaration = EmitRewrite.Rewrite(module.Declaration, Shorter),
        };
    }

    /// <summary>The bytes the module's string constants take in the user-string heap: each different text once, two bytes a character, a trailing byte and the length before it (ECMA-335 II.24.2.4).</summary>
    public static long HeapBytes(EmitModule module)
    {
        long all = 0;
        Constants(module, text => all += Bytes(text));
        if (all <= HeapLimit) return all;   // the sum with its duplicates is within the limit, so the sum without them is
        var seen = new HashSet<string>(StringComparer.Ordinal);
        long different = 0;
        Constants(module, text => { if (seen.Add(text)) different += Bytes(text); });
        return different;
    }

    private static long Bytes(string text)
    {
        long blob = 2L * text.Length + 1;
        return blob + (blob < 0x80 ? 1 : blob < 0x4000 ? 2 : 4);
    }

    /// <summary>Hand each string constant the module's code loads to <paramref name="text"/>. A declared constant, a parameter's default and an attribute's argument are blobs of the metadata, not
    /// entries of the user-string heap.</summary>
    private static void Constants(EmitModule module, Action<string> text)
    {
        bool Enter(EmitNode node)
        {
            if (node is Constant { Value: string s }) text(s);
            return !IsMetadata(node);
        }
        foreach (var unit in module.Units) EmitWalk.Walk(unit.Body, Enter);
        EmitWalk.Walk(module.Declaration, Enter);
    }

    private static bool IsMetadata(object node) => node is ConstDecl or ParameterDecl or AttributeUse;

    /// <summary>The rewrite's map: a long constant that is an expression becomes its runs; a constant the C# language requires to be one (a case label, a pattern) stays, and so does the metadata's.</summary>
    private static object? Shorter(object node) => node switch
    {
        Constant { Value: string { Length: > Threshold } text } c => FromPieces(c, text),
        Constant or EmitValue or ConstantCase or EmitPattern => node,
        _ when IsMetadata(node) => node,
        _ => null,
    };

    private static EmitExpr FromPieces(Constant constant, string text)
    {
        var pieces = Pieces(text);
        if (pieces is [{ Count: 1 }]) return constant;
        var b = new EmitBuilder();
        using var family = b.Family(constant.Origin);
        ImmutableArray<EmitExpr> parts = [.. pieces.Select(p => p.Count == 1 ? b.Constant(constant.ConstantType, p.Unit) : Run(b, p.Unit, p.Count))];
        return parts.Length == 1 ? parts[0] : b.Concat(parts);
    }

    /// <summary>A stretch of a text: <paramref name="Unit"/> repeated <paramref name="Count"/> times.</summary>
    internal readonly record struct Piece(string Unit, int Count);

    /// <summary><paramref name="text"/> as consecutive stretches, each a run of a repeated unit or text that repeats nothing for long (<c>Count</c> 1). The search starts at positions half a
    /// <see cref="ShortestRun"/> apart, so a run of that length and a half crosses one; there the next place the following <see cref="Probe"/> characters recur gives a period to try, and the run is
    /// extended to both sides while the text agrees with itself at that distance.</summary>
    internal static List<Piece> Pieces(string text)
    {
        var pieces = new List<Piece>();
        var all = text.AsSpan();
        int plain = 0;   // where the text no run has taken yet begins
        for (int at = 0; at + ShortestRun / 2 <= all.Length;)
        {
            if (RunAt(all, at) is (int period, int end))
            {
                int start = at;
                while (start > plain && all[start - 1] == all[start - 1 + period]) start--;
                int count = (end - start) / period;
                if (count >= 2 && (long)count * period >= ShortestRun)
                {
                    if (start > plain) pieces.Add(new Piece(text[plain..start], 1));
                    pieces.Add(new Piece(text.Substring(start, period), count));
                    plain = at = start + count * period;
                    continue;
                }
            }
            at += ShortestRun / 2;
        }
        if (plain < text.Length) pieces.Add(new Piece(text[plain..], 1));
        return pieces;
    }

    /// <summary>The period of the run that holds the position <paramref name="at"/> and where the run ends, or null when none does.</summary>
    private static (int Period, int End)? RunAt(ReadOnlySpan<char> text, int at)
    {
        int last = Math.Min(LongestUnit, text.Length - at - Probe);
        if (last < 1) return null;
        var probe = text.Slice(at, Probe);
        for (int period = 1; period <= last; period++)
        {
            int found = text.Slice(at + period, last - period + Probe).IndexOf(probe);
            if (found < 0) return null;
            period += found;
            int length = period + text[at..].CommonPrefixLength(text[(at + period)..]);
            if (length >= 2 * period && length >= ShortestRun / 2) return (period, at + length);
        }
        return null;
    }
}
