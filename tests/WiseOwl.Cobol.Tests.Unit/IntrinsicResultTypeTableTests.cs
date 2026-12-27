// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using System.Text;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.IntrinsicResultTypeTableTests.Cls;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY FUNCTION WHOSE TYPE FOLLOWS ITS ARGUMENTS, OVER EVERY KIND OF ARGUMENT. Each such function carries a result-type table in
/// its own clause (§2023:15.7.1 and its siblings; the 2002 and 2014 texts carry the same rows), keyed on the argument's CLASS
/// (§2023:8.5.2.1 Table 2). <see cref="IntrinsicResultTypeDriftTests"/> holds each catalog row to having a rule; this test holds each rule
/// to its table: the argument kinds are one list, each with the class, usage and integer-ness the standard gives it, the functions
/// are a second, each with the rule its clause prints, and every pair is bound by the compiler and compared. MAX and MIN take every
/// ordered pair of kinds, so an argument that states its class to one position and not to another cannot pass.
/// <para>A national numeric-edited item and a nested index function are the two kinds whose class the storage category cannot tell
/// (it is NumericEdited and Numeric).</para>
/// </summary>
public sealed class IntrinsicResultTypeTableTests
{
    /// <summary>The Table 2 class of an argument kind.</summary>
    internal enum Cls { Alphabetic, Alphanumeric, National, Boolean, Index, Numeric }

    /// <summary>What an argument is, beyond its class: the distinctions the functions' argument rules make.</summary>
    internal enum Form { Item, Literal, Function, Expression }

    /// <summary>One kind of argument. <paramref name="Usage"/> is 'D' display, 'N' national, 'B' bit, 'C' any other, '-' none stated;
    /// <paramref name="Edited"/> is category numeric-edited.</summary>
    internal sealed record Kind(string Text, Cls Class, char Usage, Form Form = Form.Item, bool Integer = false, bool Unsigned = true, bool Edited = false)
    {
        public bool IsString => Class is Alphabetic or Alphanumeric or National;

        /// <summary>Alphabetic and alphanumeric mix (§2023:15.59.3 AR2); every other class is its own block.</summary>
        public Cls Block => Class is Alphabetic ? Alphanumeric : Class;
    }

    private const string Data = """
        01 WA PIC A(2) VALUE "AB".
        01 WX PIC X(2) VALUE "AB".
        01 WXE PIC XBX.
        01 WZ PIC Z9.
        01 GA.
           05 GA1 PIC X(2).
        01 WN PIC N(2) VALUE N"AB".
        01 WNE PIC NBN.
        01 WZN PIC Z9 USAGE NATIONAL.
        01 GN GROUP-USAGE NATIONAL.
           05 GN1 PIC N(2).
        01 B1 PIC 1(4).
        01 BN PIC 1(4) USAGE NATIONAL.
        01 BT PIC 1(4) USAGE BIT.
        01 GB GROUP-USAGE BIT.
           05 GB1 PIC 1(4) USAGE BIT.
        01 WI PIC 99 VALUE 12.
        01 WIN PIC 99 USAGE NATIONAL.
        01 WIC PIC S9(4) USAGE COMP.
        01 WS PIC 9V9.
        01 WSN PIC 9V9 USAGE NATIONAL.
        01 WF USAGE FLOAT-LONG.
        01 IX1 USAGE INDEX.
        01 IX2 USAGE INDEX.
        01 TT.
           05 TZN PIC Z9 USAGE NATIONAL OCCURS 2.
           05 TIX USAGE INDEX OCCURS 2.
           05 TI PIC 99 OCCURS 2.
        """;

    private static readonly Kind[] Kinds =
    [
        new("WA", Alphabetic, 'D'),
        new("WX", Alphanumeric, 'D'),
        new("WXE", Alphanumeric, 'D'),
        new("WZ", Alphanumeric, 'D', Edited: true),           // Table 2: "Numeric-edited (if usage is display)"
        new("GA", Alphanumeric, 'D'),                         // §2023:8.5.2.1: class alphanumeric, "as though it had a usage of display"
        new("WN", National, 'N'),
        new("WNE", National, 'N'),
        new("WZN", National, 'N', Edited: true),              // Table 2: "Numeric-edited (if usage is national)"
        new("GN", National, 'N'),
        new("B1", Cls.Boolean, 'D'),
        new("BN", Cls.Boolean, 'N'),
        new("BT", Cls.Boolean, 'B'),
        new("GB", Cls.Boolean, 'B'),
        new("WI", Numeric, 'D', Integer: true),
        new("WIN", Numeric, 'N', Integer: true),
        new("WIC", Numeric, 'C', Integer: true, Unsigned: false),
        new("WS", Numeric, 'D'),
        new("WSN", Numeric, 'N'),
        new("WF", Numeric, 'C', Unsigned: false),
        new("IX1", Cls.Index, 'C'),
        // A subscripted element is the item its description says.
        new("TZN (1)", National, 'N', Edited: true),
        new("TIX (1)", Cls.Index, 'C'),
        // Reference modification (§2023:8.4.3.3.4 GR6): numeric and numeric-edited become alphanumeric, or national "if the usage is national".
        new("WA (1:1)", Alphabetic, 'D'),
        new("WI (1:1)", Alphanumeric, 'D'),
        new("WIN (1:1)", National, 'N'),
        new("WZ (1:1)", Alphanumeric, 'D'),
        new("WZN (1:1)", National, 'N'),
        new("B1 (1:1)", Cls.Boolean, 'D'),
        // Literals (§2023:8.3.3).
        new("\"AB\"", Alphanumeric, 'D', Form.Literal),
        new("N\"AB\"", National, 'N', Form.Literal),
        new("12", Numeric, 'D', Form.Literal, Integer: true),
        new("1.5", Numeric, 'D', Form.Literal),
        // Functions, one of each type a function can return (§2023:15.2), and each way to return it.
        new("FUNCTION CHAR (66)", Alphanumeric, 'D', Form.Function),
        new("FUNCTION LOWER-CASE (WA)", Alphanumeric, 'D', Form.Function),
        new("FUNCTION MAX (WA WX)", Alphanumeric, 'D', Form.Function),
        new("FUNCTION NATIONAL-OF (\"AB\")", National, 'N', Form.Function),
        new("FUNCTION UPPER-CASE (WZN)", National, 'N', Form.Function),
        new("FUNCTION MAX (WZN WZN)", National, 'N', Form.Function),
        new("FUNCTION BOOLEAN-OF-INTEGER (2 4)", Cls.Boolean, 'B', Form.Function),
        new("FUNCTION ORD (WX (1:1))", Numeric, '-', Form.Function, Integer: true),
        new("FUNCTION LENGTH (WX)", Numeric, '-', Form.Function, Integer: true),
        new("FUNCTION ABS (WI)", Numeric, '-', Form.Function, Integer: true),
        new("FUNCTION ABS (WS)", Numeric, '-', Form.Function),
        new("FUNCTION SQRT (4)", Numeric, '-', Form.Function),
        new("FUNCTION HIGHEST-ALGEBRAIC (WI)", Numeric, '-', Form.Function, Integer: true),
        new("FUNCTION HIGHEST-ALGEBRAIC (WZN)", Numeric, '-', Form.Function),
        new("FUNCTION MAX (IX1 IX2)", Cls.Index, 'C', Form.Function),
        new("FUNCTION MIN (FUNCTION MAX (IX1 IX2) IX1)", Cls.Index, 'C', Form.Function),
        // Arithmetic expressions (§2023:15.3 AR6 and AR10).
        new("WI + 1", Numeric, '-', Form.Expression, Integer: true),
        new("WI / 7", Numeric, '-', Form.Expression),
    ];

    /// <summary>The functions of COBOL-2023 whose type is chosen in a way of its own (§2023:15.19.1 the destination-format, §2023:15.18.1 the usage).</summary>
    private static readonly Kind[] Kinds2023 =
    [
        new("FUNCTION CONVERT (WX ANUM NAT)", National, 'N', Form.Function),
        new("FUNCTION CONVERT (WN NAT ANUM)", Alphanumeric, 'D', Form.Function),
        new("FUNCTION CONCAT (WZN WZN)", National, 'N', Form.Function),
        new("FUNCTION CONCAT (WI WI)", Alphanumeric, 'D', Form.Function),
    ];

    /// <summary>Kinds only a function whose format repeats an argument takes (§2023:15.3, the subscript ALL).</summary>
    private static readonly Kind[] AllKinds =
    [
        new("TZN (ALL)", National, 'N', Edited: true),
        new("TIX (ALL)", Cls.Index, 'C'),
        new("TI (ALL)", Numeric, 'D', Integer: true),
    ];

    /// <summary>A call and the type its clause's table gives it; null when its argument rules refuse it.</summary>
    private sealed record Case(string Call, IntrinsicType? Type);

    private static IntrinsicType Following(Kind k) => k.Class is National ? IntrinsicType.National : IntrinsicType.Alphanumeric;

    private static IntrinsicType IntegerOrNumeric(bool integer) => integer ? IntrinsicType.Integer : IntrinsicType.Numeric;

    /// <summary>§2023:15.59.1 / §2023:15.63.1 over a list of one class (§2023:15.59.3 AR1 and AR2), and null for a list the rules refuse.</summary>
    private static IntrinsicType? Uniform(params Kind[] args)
    {
        if (args.Any(a => a.Class is Cls.Boolean) || args.Select(a => a.Block).Distinct().Count() != 1) return null;
        return args[0].Block switch
        {
            Alphanumeric => IntrinsicType.Alphanumeric,
            National => IntrinsicType.National,
            Cls.Index => IntrinsicType.Index,
            _ => IntegerOrNumeric(args.All(a => a.Integer)),
        };
    }

    private static List<Case> CasesOf(int edition)
    {
        Kind[] kinds = [.. Kinds, .. edition >= 2023 ? Kinds2023 : []];
        var cases = new List<Case>();
        void Add(string call, IntrinsicType? type) => cases.Add(new(call, type));

        foreach (string name in (string[])["MAX", "MIN"])      // §2023:15.59.1, §2023:15.63.1
        {
            foreach (var k in kinds.Concat(AllKinds)) Add($"{name} ({k.Text})", Uniform(k));
            foreach (var a in kinds)
                foreach (var b in kinds)
                    Add($"{name} ({a.Text}, {b.Text})", Uniform(a, b));
            // A figurative constant has no class of its own (§2023:8.3.3.6.4 GR1, GR4): the other argument decides, wherever it stands.
            foreach (var k in kinds.Where(k => k.IsString || k.Class is Numeric))
            {
                Add($"{name} (ZERO, {k.Text})", Uniform(k));
                Add($"{name} ({k.Text}, ZERO)", Uniform(k));
                if (!k.IsString) continue;
                Add($"{name} (SPACE, {k.Text})", Uniform(k));
                Add($"{name} ({k.Text}, QUOTE)", Uniform(k));
            }
            Add($"{name} (SPACE, QUOTE)", IntrinsicType.Alphanumeric);
            Add($"{name} (ZERO, SPACE)", IntrinsicType.Alphanumeric);
            Add($"{name} (ZERO, ZERO)", IntrinsicType.Integer);
        }

        foreach (string name in (string[])["SUM", "RANGE"])     // §2023:15.88.1, §2023:15.76.1
        {
            foreach (var k in kinds.Concat(AllKinds)) Add($"{name} ({k.Text})", k.Class is Numeric ? IntegerOrNumeric(k.Integer) : null);
            foreach (var a in kinds.Where(k => k.Class is Numeric))
                foreach (var b in kinds.Where(k => k.Class is Numeric))
                    Add($"{name} ({a.Text}, {b.Text})", IntegerOrNumeric(a.Integer && b.Integer));
        }

        foreach (var k in kinds)
        {
            Add($"ABS ({k.Text})", k.Class is Numeric ? IntegerOrNumeric(k.Integer) : null);   // §2023:15.7.1

            foreach (string name in (string[])["LOWER-CASE", "UPPER-CASE", "REVERSE"])         // §2023:15.57.1, §2023:15.97.1, §2023:15.78.1
                Add($"{name} ({k.Text})", k.IsString ? Following(k) : null);

            // §2023:15.43.1, §2023:15.58.1; §2023:15.43.3 AR1: "a data item of category numeric or numeric-edited" and no integer or numeric function.
            bool described = k.Form is Form.Item && (k.Class is Numeric || k.Edited);
            foreach (string name in (string[])["HIGHEST-ALGEBRAIC", "LOWEST-ALGEBRAIC"])
                Add($"{name} ({k.Text})", described ? IntegerOrNumeric(k.Integer) : null);

            if (edition < 2014) continue;
            if (k.Form is not Form.Literal) Add($"TRIM ({k.Text})", k.IsString ? Following(k) : null);   // §2023:15.96.1

            if (edition < 2023) continue;
            Add($"SMALLEST-ALGEBRAIC ({k.Text})", k.Form is Form.Item && k.Class is Numeric ? IntegerOrNumeric(k.Integer) : null);   // §2023:15.83.1
            string other = k.Class is National ? "N\"A\"" : "\"A\"";
            Add($"SUBSTITUTE ({k.Text} {other} {other})", k.IsString ? Following(k) : null);   // §2023:15.87.1
            // §2023:15.19.1: the destination-format decides. §2023:15.19.3 AR7: a source-format of ANY takes "any usage, except index" and the
            // reference usages.
            Add($"CONVERT ({k.Text} ANY ANUM HEX)", k.Class is Cls.Index ? null : IntrinsicType.Alphanumeric);
            Add($"CONVERT ({k.Text} ANY NAT HEX)", k.Class is Cls.Index ? null : IntrinsicType.National);
            // A function of type integer or numeric has no usage (§2023:15.2), so the two usage-keyed tables have no row for one.
            if (k.Usage == '-') continue;
            IntrinsicType? byUsage = k.Usage switch { 'N' => IntrinsicType.National, 'D' => IntrinsicType.Alphanumeric, _ => null };
            // §2023:15.18.1 and §2023:15.18.3: usage display or national, and a numeric argument an unsigned integer.
            Add($"CONCAT ({k.Text} {k.Text})", k.Class is Numeric && !(k.Integer && k.Unsigned) ? null : byUsage);
            // §2023:15.12.1 and §2023:15.12.3 AR1: "a usage display or national data item or literal".
            Add($"BASECONVERT ({k.Text} 16 10)", byUsage);
        }

        if (edition < 2014) return cases;
        // §2023:15.38.1 to §2023:15.41.1: the type of the format, "a national or alphanumeric literal" (§2023:15.38.3 AR1).
        foreach (var (prefix, type) in ((string, IntrinsicType)[])[("", IntrinsicType.Alphanumeric), ("N", IntrinsicType.National)])
        {
            Add($"FORMATTED-DATE ({prefix}\"YYYYMMDD\" 1)", type);
            Add($"FORMATTED-TIME ({prefix}\"hhmmss\" 1)", type);
            Add($"FORMATTED-DATETIME ({prefix}\"YYYYMMDDThhmmss\" 1 1)", type);
            Add($"FORMATTED-CURRENT-DATE ({prefix}\"YYYYMMDDThhmmss\")", type);
        }
        return cases;
    }

    /// <summary>Every admitted call has the type its table gives; every other call is refused.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void EveryArgumentKind_GivesTheTypeOfTheFunctionsTable(int edition)
    {
        var cases = CasesOf(edition);
        var wrong = new List<string>();

        var refused = cases.Where(c => c.Type is null).ToList();
        var (_, refusals) = Bind(refused, edition);
        wrong.AddRange(refused.Where((_, i) => !refusals.ContainsKey(i)).Select(c => $"{c.Call}: accepted, and its argument rules refuse it"));

        var admitted = cases.Where(c => c.Type is not null).ToList();
        var (types, errors) = Bind(admitted, edition);
        wrong.AddRange(errors.Select(e => $"{admitted[e.Key].Call}: refused, {e.Value}"));
        if (errors.Count == 0)
        {
            Assert.Equal(admitted.Count, types.Count);
            wrong.AddRange(admitted.Zip(types).Where(p => p.First.Type != p.Second).Select(p => $"{p.First.Call}: {p.Second}, the table gives {p.First.Type}"));
        }

        Assert.True(wrong.Count == 0, $"{wrong.Count} of {cases.Count} calls at COBOL-{edition}:\n" + string.Join("\n", wrong));
        Assert.True(refused.Count > 1000 && admitted.Count > 500, $"the sweep shrank: {refused.Count} refused, {admitted.Count} admitted");
    }

    /// <summary>Bind one program that relates each call to itself, a statement of its own each (a relation takes an operand of every
    /// type, §2023:8.8.4.2), and read each call's type in order, with the errors keyed by the case whose lines they name.</summary>
    private static (List<IntrinsicType> Types, Dictionary<int, string> Errors) Bind(List<Case> cases, int edition)
    {
        var source = new StringBuilder();
        source.Append("IDENTIFICATION DIVISION.\nPROGRAM-ID. TYPES.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n")
            .Append(Data.ReplaceLineEndings("\n")).Append("\nPROCEDURE DIVISION.\nP.\n");
        int first = source.ToString().Count(c => c == '\n');   // the zero-based line of the first case (SourceLocation.Line)
        foreach (var c in cases) source.Append($"IF FUNCTION {c.Call} =\nFUNCTION {c.Call}\nCONTINUE.\n");
        source.Append("STOP RUN.\n");

        string path = Path.Combine(Path.GetTempPath(), $"resulttypes_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source.ToString());
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(edition) }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var context = new EditionContext(EditionInfo.Of(edition));
            var bound = new CompilationGroupBinder().Bind(tree!, context);
            var errors = new Dictionary<int, string>();
            foreach (var d in context.Records.Where(d => d.Severity is DiagnosticSeverity.Error))
                errors.TryAdd(((d.Location ?? throw new InvalidOperationException($"an error with no location: {d}")).Line - first) / 3, $"{d.Code} {d.Message}");
            Assert.DoesNotContain(errors.Keys, k => k < 0 || k >= cases.Count);
            var types = errors.Count > 0 ? [] : bound.Units.Single().Bound.Paragraphs.SelectMany(p => p.Statements).OfType<BoundIf>()
                .Select(s => TypeOf(s.Condition)).ToList();
            return (types, errors);
        }
        finally { FileHarness.TryDelete(path); }
    }

    /// <summary>The type of the relation's subject: the outermost function of the condition, or the one of the literal the binder folded it to.</summary>
    private static IntrinsicType TypeOf(BoundCondition condition)
    {
        foreach (object node in BoundValueWalk.SelfAndDescendants(condition))
            switch (node)
            {
                // CONVERT's type follows a keyword phrase, which the arguments the resolver reads do not hold: its category carries the choice.
                case BoundIntrinsicCall { Sig.Result: IntrinsicResultRule.FollowsDestinationFormat } convert:
                    return convert.ResultCategory is PicCategory.National ? IntrinsicType.National : IntrinsicType.Alphanumeric;
                case BoundIntrinsicCall call: return call.ResultType;
                case BoundNumericLiteral { FunctionType: { } folded }: return folded;
                case BoundNumLiteral { FunctionType: { } folded }: return folded;
            }
        throw new InvalidOperationException($"no function in {condition}");
    }
}
