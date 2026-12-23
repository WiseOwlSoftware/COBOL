// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Holds the ISO §2023:15.3 argument-class table (<c>IntrinsicArgumentRules.Verified</c>) to the standard and to the
/// operands it must admit and refuse.
/// </summary>
/// <remarks>
/// <para>
/// The defect behind it: <c>FUNCTION REVERSE</c> over a numeric item and <c>FUNCTION ABS</c> over an alphanumeric one
/// both compiled clean and produced garbage, because no §15 argument rule was enforced. A position's class is declared
/// ONCE, as an <c>ArgClass</c> in the function's <c>IntrinsicArgumentRules.Verified</c> schema.
/// </para>
/// </remarks>
[Trait("Sweep", "tree")]
public sealed class IntrinsicArgumentClassDriftTests
{
    private static string BinderSource() =>
        File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Procedure", "Verbs", "IntrinsicBinder.cs"));

    /// <summary>A screened function is one the catalog actually has — read from the live table, never from its spelling.</summary>
    [Fact]
    public void EveryVerifiedRule_NamesARealFunction()
    {
        foreach (var (key, _) in IntrinsicArgumentRules.Verified)
            Assert.True(IntrinsicCatalog.TryGet(key.Word, out _),
                $"verified rule names FUNCTION {key.Word}, which is not in IntrinsicCatalog — the screen can never fire");
    }

    /// <summary>
    /// The diagnostic cites the clauses the screen actually implements, and says CLASS — because the whole
    /// defect turns on §2023:8.5.2.1 Table 2 being a CLASS table, not a category one.
    /// </summary>
    [Fact]
    public void TheDiagnostic_CitesTheGoverningClauses()
    {
        string catalog = File.ReadAllText(
            TestRepo.Src("WiseOwl.Cobol.Editions", "Diagnostics", "DiagnosticCatalog.cs"));
        int at = catalog.IndexOf("COBOL1627", StringComparison.Ordinal);
        Assert.True(at > 0, "COBOL1627 (intrinsic-argument-class) is not in the catalog");
        string block = catalog[at..Math.Min(catalog.Length, at + 2400)];
        foreach (string cite in new[] { "§2023:15.3", "§2023:8.5.2.1", "§2023:4.2.2" })
            Assert.True(block.Contains(cite, StringComparison.Ordinal), $"COBOL1627 no longer cites {cite}");
    }

    /// <summary>The LOCALE functions' arity is the catalog row's (<c>BindLocaleFunction</c> asks
    /// <c>RowArityRefused</c>), and the row must say what the arm's walk reads: the schema's operands, then one optional
    /// locale-name (§2023:15.3 argument type 8).</summary>
    [Theory]
    [InlineData("LOCALE-COMPARE")]
    [InlineData("LOCALE-DATE")]
    [InlineData("LOCALE-TIME")]
    [InlineData("LOCALE-TIME-FROM-SECONDS")]
    public void EachLocaleFunctionRow_IsItsOperandsAndOneOptionalLocaleName(string name)
    {
        Assert.True(IntrinsicCatalog.TryGet(name, out var sig), $"{name} is no catalog function");
        var schema = IntrinsicArgumentRules.SchemaOf(sig);
        Assert.True(schema is { HasLocaleName: true }, $"{name} has no locale-name position");
        Assert.Equal(schema.OperandCount, sig.MinArgs);
        Assert.Equal(schema.OperandCount + 1, sig.MaxArgs);
    }

    /// <summary>A function with a <c>Verified</c> schema is NOT also listed as deliberately
    /// unscreened. BASECONVERT and CONCAT were in both: the second table kept saying "an axis this ordinal table
    /// cannot express" about positions the first one screened, so argument-2/-3 of BASECONVERT lost their class
    /// screen to a sentence that was only true of argument-1. A position a class cannot carry is DECLARED with
    /// <c>ArgClass.Unscreened</c> inside the schema instead.</summary>
    [Fact]
    public void NoFunction_IsBothVerified_AndDeliberatelyUnscreened()
    {
        var both = IntrinsicArgumentRules.Verified.Keys
            .Where(IntrinsicArgumentRules.DeliberatelyUnscreened.ContainsKey)
            .Select(k => k.Word)
            .Order()
            .ToList();
        Assert.True(both.Count == 0,
            $"function(s) in BOTH Verified and DeliberatelyUnscreened: [{string.Join(", ", both)}] — a function with "
            + "any class-ruled position belongs in Verified (declare its non-class positions with "
            + "ArgClass.Unscreened); DeliberatelyUnscreened is for a function with NO class rule.");
    }

    /// <summary>A bare reference to an elementary item of <paramref name="usage"/> — the operand shape the
    /// §2023:15.3 type-6 screen sees for <c>FUNCTION CHAR(WS-F)</c>.</summary>
    private static BoundFieldOperand ItemOperand(Usage usage, PicInfo pic) =>
        new(new MemberPlace(
            new AccessPath([TestSegments.RootField("WS_" + usage, new StorageType.Scalar(Carrier.Int64))]),
            new DataItem { Level = 1, CobolName = "WS-" + usage, ClrName = "WS_" + usage, Pic = pic }));

    /// <summary>Every <see cref="Usage"/> whose synthesized profile is a FLOATING-POINT item (§2023:14.6.8.3 plus the
    /// COMP-1/COMP-2 synonyms), derived from <see cref="PicInfo.IsFloat"/> rather than listed — a new float
    /// usage joins the sweep below the moment it lands.</summary>
    public static TheoryData<Usage> FloatUsages()
    {
        var d = new TheoryData<Usage>();
        foreach (var u in Enum.GetValues<Usage>())
            if (PicInfo.FloatItem(u).IsFloat) d.Add(u);
        return d;
    }

    /// <summary>
    /// ⛔ EVERY 'i' ARGUMENT POSITION REJECTS A FLOATING-POINT ITEM, at every floating-point usage. This is the drift test, and it is written over the SCHEMA TABLE rather
    /// than over a list of functions, so a new <c>Uniform('i', …)</c> or <c>Schema(… ['i','i','i'])</c> row is
    /// swept the day it is added and a new float <see cref="Usage"/> member the day it is modelled.
    /// </summary>
    /// <remarks>
    /// ⚠ THE DEFECT IT GUARDS WAS INVISIBLE BY CONSTRUCTION, which is why the assertion is over the whole
    /// cross-product and not over one witness. ISO §2023:5.5 2)b)2. defines an integer operand written as an
    /// identifier as "a <b>fixed-point</b> numeric data item … whose description does not include any digit
    /// positions to the right of the radix point" — TWO conditions. A floating-point item is PICTURE-less, so
    /// <see cref="PicInfo.FloatItem"/> gives it <c>Scale: 0</c> and the SECOND condition is vacuously
    /// satisfied; the screen tested only that one, so <c>FUNCTION TEST-DATE-YYYYMMDD</c> over a COMP-2 holding
    /// 20240229.9 compiled clean and answered "valid date". A test that named one function and one usage would
    /// have passed while the other twenty positions and eight usages stayed open.
    /// </remarks>
    [Theory]
    [MemberData(nameof(FloatUsages))]
    public void EveryIntegerArgumentPosition_RejectsAFloatingPointItem(Usage usage)
    {
        var op = ItemOperand(usage, PicInfo.FloatItem(usage));

        // The sibling classifier §2023:15.2 type 5 asks the SAME question of the SAME operand and must agree —
        // it is what enforces every statement rule that says "shall be an integer" (§2023:14.9.28.3 SR2).
        Assert.False(IntrinsicResultType.IsIntegerOperand(op),
            $"IntrinsicResultType.IsIntegerOperand answers TRUE for a USAGE {usage} item — §2023:5.5 2)b)2. requires "
            + "a FIXED-POINT numeric data item, and a floating-point item is PICTURE-less (Scale 0), so a "
            + "scale-only test admits it. PERFORM … TIMES over it iterates the truncated value silently.");

        var positions = IntrinsicArgumentRules.Verified
            .SelectMany(kv => kv.Value.Positions
                .Select((r, i) => (Fn: kv.Key.Word, Ordinal: i + 1, Rule: r))
                .Concat(kv.Value.Tail is { } t ? [(kv.Key.Word, kv.Value.Positions.Length + 1, t)] : []))
            .Where(x => x.Rule.Class == ArgClass.Integer)
            .ToList();
        Assert.True(positions.Count >= 8,
            $"only {positions.Count} 'i' argument position(s) found in the Verified schema table — the table "
            + "shape changed and this guard has gone blind; fix the walk, do not lower the floor.");

        var admitted = positions
            .Where(x => IntrinsicArgumentRules.Violation(x.Rule, op, EditionInfo.Latest, ArithmeticMode.Native, x.Fn) is null)
            .Select(x => $"FUNCTION {x.Fn} argument-{x.Ordinal}")
            .Order()
            .ToList();
        Assert.True(admitted.Count == 0,
            $"USAGE {usage} (a floating-point item, ISO §2023:14.6.8.3) is ADMITTED at 'i' (§2023:15.3 type 6) "
            + $"position(s): [{string.Join("; ", admitted)}]. §2023:15.3 type 6 requires an integer data item or an "
            + "always-integral arithmetic expression, and §2023:5.5 2)b)2. makes an integer data item a FIXED-POINT "
            + "one. Fix PicInfo.IsIntegerDescription — the ONE primitive both integer screens read — never the "
            + "individual arm.");
    }

    /// <summary>
    /// The ADMITTED half, so the arm above cannot be "fixed" into a rejecter of legal source (the PB1 failure
    /// mode from the opposite direction): a fixed-point integer item and a scale-0 P-scaled item stay
    /// admissible at every 'i' position, and <c>IsIntegerOperand</c> still answers true for them.
    /// </summary>
    [Fact]
    public void EveryIntegerArgumentPosition_StillAdmitsAFixedPointIntegerItem()
    {
        // PIC 9(4) — category numeric, scale 0, usage display: §2023:5.5 2)b)2.'s integer data item exactly.
        var pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: false);
        var op = ItemOperand(Usage.Display, pic);
        Assert.True(IntrinsicResultType.IsIntegerOperand(op));

        var rejected = IntrinsicArgumentRules.Verified
            .SelectMany(kv => kv.Value.Positions
                .Select((r, i) => (Fn: kv.Key.Word, Ordinal: i + 1, Rule: r))
                .Concat(kv.Value.Tail is { } t ? [(kv.Key.Word, kv.Value.Positions.Length + 1, t)] : []))
            .Where(x => x.Rule.Class == ArgClass.Integer && IntrinsicArgumentRules.Violation(x.Rule, op, EditionInfo.Latest, ArithmeticMode.Native, x.Fn) is { } why)
            .Select(x => $"FUNCTION {x.Fn} argument-{x.Ordinal}: {IntrinsicArgumentRules.Violation(x.Rule, op, EditionInfo.Latest, ArithmeticMode.Native, x.Fn)}")
            .Order()
            .ToList();
        Assert.True(rejected.Count == 0,
            $"a PIC 9(4) integer item is REJECTED at 'i' position(s): [{string.Join("; ", rejected)}] — §2023:15.3 "
            + "type 6 admits an integer data item, and §2023:5.5 2)b)2. says this is one.");
    }

    /// <summary>One data-item witness per <see cref="CobolClass"/> member a PICTURE can present, with the
    /// member each is BUILT to present — the bank the two cross-argument facts below are written over, so a new
    /// lattice member joins them the day it is modelled rather than the day someone remembers it.</summary>
    /// <remarks>⚠ Each witness is checked against <c>ClassOf</c> before it is used: a bank that silently stopped
    /// presenting the class it names would turn both facts green for the wrong reason
    /// (<c>feedback_green_gates_arent_evidence</c>).</remarks>
    private static List<(CobolClass Class, BoundFieldOperand Op)> ClassWitnesses()
    {
        (CobolClass Cls, PicInfo Pic)[] bank =
        [
            (CobolClass.Alphanumeric, new PicInfo(PicCategory.Alphanumeric, Usage.Display, 4, 0, 0, false)),
            (CobolClass.Alphabetic,
                new PicInfo(PicCategory.Alphanumeric, Usage.Display, 4, 0, 0, false) { IsAlphabetic = true }),
            // PIC ZZ9 — category numeric-edited, usage display: §2023:8.5.2.1 Table 2 class ALPHANUMERIC, and the
            // refined member the lattice reports for it. THIS is the witness.
            (CobolClass.NumericEditedDeEditing, new PicInfo(PicCategory.NumericEdited, Usage.Display, 3, 3, 0, false)),
            (CobolClass.National, new PicInfo(PicCategory.National, Usage.National, 4, 0, 0, false)),
            // PIC ZZ9 USAGE NATIONAL — Table 2 splits the numeric-edited row on usage: class NATIONAL.
            (CobolClass.NumericEditedNational, new PicInfo(PicCategory.NumericEdited, Usage.National, 3, 3, 0, false)),
            (CobolClass.Numeric, new PicInfo(PicCategory.Numeric, Usage.Display, 4, 4, 0, false)),
            (CobolClass.Boolean, new PicInfo(PicCategory.Boolean, Usage.Bit, 8, 0, 0, false)),
            (CobolClass.Object, new PicInfo(PicCategory.ObjectReference, Usage.ObjectReference, 8, 0, 0, false)),
            (CobolClass.Pointer, new PicInfo(PicCategory.Pointer, Usage.Pointer, 8, 0, 0, false)),
            (CobolClass.MessageTag, new PicInfo(PicCategory.MessageTag, Usage.MessageTag, 0, 0, 0, false)),
            (CobolClass.Index, new PicInfo(PicCategory.Numeric, Usage.Index, 8, 9, 0, false)),
        ];
        var built = new List<(CobolClass, BoundFieldOperand)>();
        foreach (var (cls, pic) in bank)
        {
            var op = ItemOperand(pic.Usage, pic);
            Assert.True(IntrinsicArgumentRules.ClassOf(op) == cls,
                $"the {cls} witness classifies as {IntrinsicArgumentRules.ClassOf(op)?.ToString() ?? "<undecidable>"} "
                + "— the bank has rotted and every fact written over it is green for the wrong reason; fix the "
                + "witness, never the assertion.");
            built.Add((cls, op));
        }
        // Every member of the lattice is represented, so "swept the whole enum" is a fact and not a hope.
        foreach (var m in Enum.GetValues<CobolClass>())
            Assert.Contains(m, built.Select(b => b.Item1));
        return built;
    }

    /// <summary>The rule governing argument position <paramref name="i"/> of a schema (its own row, or the
    /// variadic tail).</summary>
    private static ArgRule? RuleAt(ArgSchema s, int i) =>
        i < s.Positions.Length ? s.Positions[i] : s.Tail;

    /// <summary>
    /// ⛔ EVERY CROSS-ARGUMENT RULE ACCEPTS TWO OPERANDS OF ONE §2023:8.5.2.1 TABLE-2 CLASS. This is
    /// the drift test the fix is paired with, and it is written over the SCHEMA TABLE and the whole
    /// <see cref="CobolClass"/> lattice rather than over a list of functions, so a new cross rule is swept the
    /// day its row is added and a new refined class member the day it is modelled.
    /// </summary>
    /// <remarks>
    /// <para>
    /// ⛔ EVERY cross clause in the catalogue is CLASS-worded, which is what makes this assertion total rather
    /// than per-function: §2023:15.37.3 AR2 makes argument-2 "a data item or literal of either class alphabetic or
    /// alphanumeric", §2023:15.96.3 AR2 makes it "a single character that is either class alphabetic or class
    /// alphanumeric", §2023:15.87.3 AR2 says it per argument-2/argument-3 pair, §2023:15.59.3 AR2 / §2023:15.63.3 AR2 / §2023:15.71.3 AR3 /
    /// §2023:15.72.3 AR3 say "All arguments shall be of the same class", §2023:15.68.3 AR2 says "of the same class as
    /// argument-1" — even though its own r1 is category-worded — and §2023:15.48.3 AR3 / §2023:15.79.3 AR3 / §2023:15.92.3 AR2's
    /// "the same type as argument-1" is read as the class. So a screen may MERGE two Table-2 classes (§2023:15.59.3
    /// r2's own alphabetic/alphanumeric exception) but may never SPLIT one.
    /// </para>
    /// <para>
    /// ⚠ THE DEFECT IT GUARDS WAS SELF-REFUTING AND STILL SHIPPED. <c>CrossViolation</c> normalized candidates
    /// with a hand-written one-case fold (Alphabetic → Alphanumeric) instead of the Table-2 class projection, so
    /// <c>CobolClass.NumericEditedDeEditing</c> — whose own doc comment reads "Anywhere a rule says 'shall be of
    /// CLASS alphanumeric', this counts as alphanumeric" — stayed in a block of its own and intersected empty
    /// against an ordinary alphanumeric operand. TEN catalogued functions rejected legal source, and written as
    /// <c>FUNCTION FIND-STRING("ABC" &lt;PIC ZZ9&gt;)</c> the message said it outright: "argument-2 is of class
    /// alphanumeric (numeric-edited), which cannot agree with argument-1". A test naming one function and one
    /// class would have passed while the other nine stayed open.
    /// </para>
    /// </remarks>
    [Fact]
    public void EveryCrossArgumentRule_AcceptsTwoOperandsOfOneTable2Class()
    {
        var witnesses = ClassWitnesses();
        var crossSchemas = IntrinsicArgumentRules.Verified.Where(kv => kv.Value.Cross != CrossArgRule.None).ToList();
        Assert.True(crossSchemas.Count >= 10,
            $"only {crossSchemas.Count} schema(s) carry a cross-argument rule — the table shape changed and this "
            + "guard has gone blind; fix the walk, do not lower the floor.");

        var rejected = new List<string>();
        int exercised = 0;
        foreach (var (fn, schema) in crossSchemas.Select(kv => (kv.Key.Word, kv.Value)))
        {
            foreach (var (ca, opA) in witnesses)
            {
                foreach (var (cb, opB) in witnesses)
                {
                    // Only pairs Table 2 puts in ONE class: a cross rule is free to reject anything else.
                    if (IntrinsicArgumentRules.TableTwoClass(ca) != IntrinsicArgumentRules.TableTwoClass(cb)) continue;
                    // …and only pairs the PER-POSITION screen already admits, so this fact measures the cross
                    // screen alone and never re-litigates §15.x.3 r1.
                    if (RuleAt(schema, 0) is not { } r0 || IntrinsicArgumentRules.Violation(r0, opA, EditionInfo.Latest, ArithmeticMode.Native, fn) is not null) continue;
                    if (RuleAt(schema, 1) is not { } r1 || IntrinsicArgumentRules.Violation(r1, opB, EditionInfo.Latest, ArithmeticMode.Native, fn) is not null) continue;
                    exercised++;
                    if (IntrinsicArgumentRules.CrossViolation(schema, [opA, opB], EditionInfo.Latest, fn) is { } why)
                        rejected.Add($"FUNCTION {fn}({ca} {cb}): {why}");
                }
            }
        }
        Assert.True(exercised >= 20,
            $"only {exercised} admissible same-class pair(s) reached CrossViolation — the witness bank or the "
            + "per-position filter has gone blind; fix the walk, do not lower the floor.");
        Assert.True(rejected.Count == 0,
            "a cross-argument rule REJECTED two operands of one §2023:8.5.2.1 Table-2 class — it is SPLITTING a class "
            + $"the standard does not split (kb/Work PB305):{Environment.NewLine}"
            + string.Join(Environment.NewLine, rejected.Order()));
    }

    /// <summary>
    /// ⛔ EVERY CLASS-WORDED ARGUMENT KIND'S ADMISSIBLE SET IS CLOSED UNDER ITS §2023:8.5.2.1 TABLE-2 CLASS: if it
    /// admits a class, it admits every lattice member of that class. This is what keeps
    /// <c>IntrinsicArgumentRules.ByClass</c> honest — a hand-edit back to a literal member list fails here.
    /// </summary>
    /// <remarks>
    /// ⚠ THERE IS NO CATEGORY-WORDED KIND, AND NO EXEMPTION FROM THIS RULE. A kind exempt from it
    /// (as 't', the NUMVAL / FORMATTED-* family, would be) would be a hand-listed CATEGORY set that admits the edited items
    /// its own clauses ("of category alphanumeric or national", §2023:15.68.3 AR1) exclude. A category-worded position is
    /// the derived class set plus an <c>ArgPredicateKind.CharacterCategory</c> predicate, so every kind is a
    /// class set and this closure holds for all of them; a new kind with a literal member list turns this red.
    /// </remarks>
    [Fact]
    public void EveryClassWordedArgumentKind_IsClosedUnderItsTable2Class()
    {
        var kinds = IntrinsicArgumentRules.Verified.Values
            .SelectMany(s => s.Positions.Select(p => p.Class).Concat(s.Tail is { } t ? [t.Class] : []))
            .Distinct()
            .Where(k => IntrinsicArgumentRules.Admissible(k) is not null)
            .Order()
            .ToList();
        Assert.True(kinds.Count >= 5,
            $"only {kinds.Count} screened kind code(s) found in the Verified schema table — the table shape "
            + "changed and this guard has gone blind; fix the walk, do not lower the floor.");

        var open = new List<string>();
        foreach (ArgClass k in kinds)
        {
            var ok = IntrinsicArgumentRules.Admissible(k)!;
            foreach (var admitted in ok)
                foreach (var m in Enum.GetValues<CobolClass>())
                    if (IntrinsicArgumentRules.TableTwoClass(m) == IntrinsicArgumentRules.TableTwoClass(admitted)
                        && !ok.Contains(m))
                        open.Add($"kind '{k}' admits {admitted} but not {m}, which §2023:8.5.2.1 Table 2 puts in the "
                            + $"same class ({IntrinsicArgumentRules.TableTwoClass(m)})");
        }
        Assert.True(open.Count == 0,
            "a CLASS-worded argument kind admits only part of a §2023:8.5.2.1 Table-2 class — state it with "
            + "IntrinsicArgumentRules.ByClass; a CATEGORY-worded rule is the class set plus the CharacterCategory "
            + $"predicate, never a hand-listed category set:{Environment.NewLine}"
            + string.Join(Environment.NewLine, open.Distinct().Order()));
    }

    /// <summary>
    /// ⛔ A FUNCTION'S STRING-ARGUMENT RULE IS WORDED CATEGORY OR CLASS, AND THE ROW CARRIES THE <c>CharacterCategory</c>
    /// PREDICATE EXACTLY WHEN THE CLAUSE SAYS CATEGORY (§2023:8.5.2.1's closing sentence: "Use of the name of
    /// a data class or data category in the rules of COBOL refers to the category unless class is specifically
    /// indicated"). The wording table is declared HERE, beside the clause text it was read from, and the clause text
    /// is checked against the specification on every build, so a re-worded or mis-attributed row fails.
    /// </summary>
    /// <remarks>
    /// Two mechanisms must not answer §2023:15.68.3 AR1: a generic string set that admits a numeric-edited item beside a bespoke
    /// IntrinsicBinder arm that rejects it for NUMVAL-C alone make which one bites an accident of call order, and NUMVAL
    /// and NUMVAL-F (the same category wording) screen nothing finer than the class. The
    /// predicate is the one owner, and this test is what keeps the wording table and the rows in agreement.
    /// </remarks>
    [Fact]
    public void CategoryWordedStringArguments_CarryTheCategoryPredicate_AndClassWordedOnesDoNot()
    {
        // function → (clause, a sentence of its argument-1 rule as printed, wording).
        var wording = new (string Function, string Clause, string Text, bool Category)[]
        {
            ("NUMVAL", "15.67.3", "Argument-1 shall be an alphanumeric or national literal or an alphanumeric or national data item", true),
            ("NUMVAL-F", "15.69.3", "Argument-1 shall be an alphanumeric or national literal or data item", true),
            ("NUMVAL-C", "15.68.3", "Argument-1 shall be of category alphanumeric or national", true),
            ("TEST-NUMVAL-C", "15.94.3", "The argument rules for the TEST-NUMVAL-C function are the same as those specified in 15.68, NUMVAL-C function, Arguments", true),
            ("ORD", "15.70.3", "Argument-1 shall be one character position in length and shall be of category alphabetic, alphanumeric, or national", true),
            ("TEST-NUMVAL", "15.93.3", "a data item of class alphanumeric or national", false),
            ("TEST-NUMVAL-F", "15.95.3", "a data item of class alphanumeric or national", false),
            ("LOCALE-DATE", "15.52.3", "Argument-1 shall be of class alphanumeric or national and shall be 8 character positions in length", false),
            ("LOCALE-TIME", "15.53.3", "Argument-1 shall be of class alphanumeric or national and shall be 6 character positions in length", false),
        };

        string spec = File.ReadAllText(TestRepo.Specs("ISO_COBOL_2023.md"));
        var problems = new List<string>();
        foreach (var (fn, clause, text, category) in wording)
        {
            // The clause's own text, not any occurrence of the sentence: slice from its heading to the next heading.
            var m = Regex.Match(spec, $"(?m)^#+ {Regex.Escape(clause)} .*$");
            if (!m.Success) { problems.Add($"{fn}: no heading for §{clause} in the specification"); continue; }
            int from = m.Index, to = spec.IndexOf("\n#", from + m.Length, StringComparison.Ordinal);
            string body = spec[from..(to < 0 ? spec.Length : to)];
            if (!body.Contains(text, StringComparison.Ordinal))
                problems.Add($"{fn}: §{clause} no longer prints \"{text}\"");

            var schema = IntrinsicArgumentRules.Verified[new(fn)];
            var rule = schema.At(0) ?? throw new InvalidOperationException($"{fn} declares no argument-1 rule");
            bool hasPredicate = rule.Predicates.Any(p => p.Kind == ArgPredicateKind.CharacterCategory);
            if (hasPredicate != category)
                problems.Add($"{fn}: §{clause} is worded {(category ? "CATEGORY" : "CLASS")} but its row "
                    + (hasPredicate ? "carries" : "lacks") + " the CharacterCategory predicate");
        }
        Assert.True(problems.Count == 0, string.Join(Environment.NewLine, problems));

        // The deleted second mechanism stays deleted: no function-specific "EDITED category" rejection in the binder.
        Assert.DoesNotContain("is of an EDITED category", BinderSource(), StringComparison.Ordinal);
    }

    /// <summary>
    /// ⛔ A CATEGORY PREDICATE STARTS IN THE EDITION WHOSE RULE SAYS CATEGORY. The 1989 intrinsic function
    /// module words ORD's argument by CLASS — §1989:A.2.31.3 AR1 "must be class alphabetic or alphanumeric" — and the 1985
    /// alphanumeric class holds the numeric edited and alphanumeric edited categories (§1985:IV.4.3.3), so a row that carried
    /// §2023:15.70.3 AR1's category wording at every edition refused a one-character PIC Z item at <c>--std 85</c>. NUMVAL and
    /// NUMVAL-C say "alphanumeric data item" there (§1989:A.2.29.3 AR1, §1989:A.2.30.3 AR1), the category, so their predicate
    /// holds from 85. Every CharacterCategory row of a function the 1989 module has is listed with its 1989 rule and the edition
    /// its predicate must start in, and a 1985 function's category row missing from the list fails. (The quotations are held to
    /// the standard by the CITATIONS audit, never by a compiler test opening the Markdown.)
    /// </summary>
    [Fact]
    public void CategoryPredicates_StartInTheEditionWhoseRuleSaysCategory()
    {
        // function → (its 1989 argument-1 rule, the edition the category predicate starts in):
        //   §1989:A.2.29.3 AR1 "Argument-1 must be a nonnumeric literal or alphanumeric data item" (the category);
        //   §1989:A.2.30.3 AR1 "Argument-1 must be a nonnumeric literal or alphanumeric data item" (the category);
        //   §1989:A.2.31.3 AR1 "Argument-1 must be one character in length and must be class alphabetic or alphanumeric".
        var wording = new (string Function, string Rule, int Since)[]
        {
            ("NUMVAL", "§1989:A.2.29.3 AR1", 85),
            ("NUMVAL-C", "§1989:A.2.30.3 AR1", 85),
            ("ORD", "§1989:A.2.31.3 AR1", 2002),
        };
        var problems = new List<string>();
        foreach (var (fn, rule, since) in wording)
        {
            var predicate = IntrinsicArgumentRules.Verified[new(fn)].At(0)?.Predicates
                .SingleOrDefault(p => p.Kind == ArgPredicateKind.CharacterCategory);
            if (predicate is not { } p) problems.Add($"{fn}: its row carries no CharacterCategory predicate");
            else if (p.Since != since) problems.Add($"{fn}: its CharacterCategory predicate starts at {p.Since}, {rule} says {since}");
        }
        // Every CharacterCategory row of a 1985 function is in the table above, so the next one cannot be forgotten.
        foreach (var (key, schema) in IntrinsicArgumentRules.Verified)
            if (key.Word is var fn && IntrinsicCatalog.TryGet(fn, out var sig) && sig.IntroducedIn == 85
                && schema.At(0)?.Predicates.Any(p => p.Kind == ArgPredicateKind.CharacterCategory) == true
                && !wording.Any(w => w.Function == fn))
                problems.Add($"{fn}: a 1985 function with a CharacterCategory predicate, missing from the 1989 wording table");
        Assert.True(problems.Count == 0, string.Join(Environment.NewLine, problems));
    }

    /// <summary>
    /// ⛔ EVERY OPERAND POSITION THAT §2023:15.6 TABLE 21 TYPES <c>Int</c> AND NOTHING ELSE IS KIND <c>'i'</c> IN THE VERIFIED
    /// TABLE. §2023:8.4.3.2.3 SR11 ("A numeric function shall not be specified where an integer operand is
    /// required") is only as complete as the table of integer positions, and that table was HAND-MAINTAINED: RANDOM's
    /// seed (Table 21: <c>Int1</c>) and COMBINED-DATETIME's argument-1 were typed class-numeric, so a numeric function
    /// stood where an integer is required. The positions are DERIVED from the standard's own table now, so the next
    /// function typed Int that nobody remembered to mark fails here instead of compiling.
    /// </summary>
    /// <remarks>
    /// A position whose alternatives are all <c>Int…</c> is integer-typed; one that also lists <c>Num</c> (ABS, RANGE,
    /// SUM) admits numeric operands and is not asked. A <c>Key</c>, <c>Ord</c> or <c>Loc</c> item is a NAME, not an
    /// operand, and does not occupy a position (the convention the Verified rows already use); <c>Key4 and Int4</c>
    /// (FIND-STRING) is an integer operand with its keyword. BASECONVERT's argument-2 and argument-3 are
    /// <c>Int</c> positions and <c>'i'</c> in its schema (argument-1 is <c>UnscreenedKind</c>, owned by
    /// <c>CheckBaseConvertArgs</c>); only <c>DeliberatelyUnscreened</c> functions are skipped.
    /// </remarks>
    [Fact]
    public void EveryTable21IntegerPosition_IsTypedInteger_InTheVerifiedTable()
    {
        string[] lines = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2023.md"));
        int start = Array.FindIndex(lines, l => l.StartsWith("**Table 21", StringComparison.Ordinal));
        Assert.True(start >= 0, "Table 21 is gone from the transcription — this guard has gone blind");

        var problems = new List<string>();
        int integerPositions = 0;
        for (int i = start + 1; i < lines.Length; i++)
        {
            if (lines[i].StartsWith('#')) break;          // the next heading ends the table's section
            if (!lines[i].StartsWith('|')) continue;      // the figure notes the transcription interleaves
            string[] cells = lines[i].Trim('|').Split('|').Select(c => c.Trim()).ToArray();
            if (cells.Length < 2 || !Regex.IsMatch(cells[0], "^[A-Z][A-Z0-9-]+$")) continue;
            string function = cells[0];

            // Operand positions: drop the NAME items, keep the operand tokens of the rest.
            var positions = new List<string[]>();
            foreach (string item in cells[1].Split(','))
            {
                var operands = item.Split([" or ", " and "], StringSplitOptions.RemoveEmptyEntries)
                    .Select(t => t.Trim())
                    .Where(t => t.Length > 0 && !Regex.IsMatch(t, "^(Key|Ord|Loc)"))
                    .ToArray();
                if (operands.Length > 0) positions.Add(operands);
            }

            for (int p = 0; p < positions.Count; p++)
            {
                if (!positions[p].All(t => t.StartsWith("Int", StringComparison.Ordinal))) continue;
                integerPositions++;
                if (IntrinsicArgumentRules.DeliberatelyUnscreened.ContainsKey(new(function))) continue;
                if (!IntrinsicArgumentRules.Verified.TryGetValue(new(function), out var schema))
                {
                    problems.Add($"{function}: Table 21 types argument position {p + 1} Int, and the function has no Verified row");
                    continue;
                }
                ArgClass? kind = schema.At(p)?.Class;
                if (kind != ArgClass.Integer)
                    problems.Add($"{function}: Table 21 types operand position {p + 1} Int (§2023:15.3 type 6), but its Verified "
                        + $"kind is '{(kind?.ToString() ?? "none")}' — SR11 cannot bar a numeric function from it");
            }
        }

        Assert.True(integerPositions >= 30,
            $"only {integerPositions} Int-only Table 21 position(s) found — the table shape changed and this guard "
            + "has gone blind; fix the walk, do not lower the floor.");
        Assert.True(problems.Count == 0, string.Join(Environment.NewLine, problems));
    }

    /// <summary>
    /// The refusal of an argument's class names exactly what the position accepts, at each edition the function exists in: every class or
    /// category in the list is admitted, the numeric-edited category is admitted by a list of classes (§2023:8.5.2.1 Table 2 puts it in
    /// class alphanumeric or national) and refused by a list of categories, and COBOL-85, whose data has three classes
    /// (§1985:IV.4.3.3 p1), is offered no class national.
    /// </summary>
    [Fact]
    public void TheClassScreensMessage_NamesOnlyWhatThePositionAccepts()
    {
        var witnesses = ClassWitnesses().ToList();
        var problems = new List<string>();
        int classLists = 0, categoryLists = 0;
        foreach (int year in new[] { 85, 2002, 2014, 2023 })
        {
            var edition = EditionInfo.Of(year);
            foreach (var (key, schema) in IntrinsicArgumentRules.Verified)
            {
                string fn = key.Word;
                if (!IntrinsicCatalog.TryGet(fn, out var sig) || sig.IntroducedIn > year) continue;
                for (int i = 0; i < schema.Positions.Length + 1; i++)
                {
                    if (RuleAt(schema, i) is not { } rule || IntrinsicArgumentRules.IsName(rule.Class)) continue;
                    string? Refusal(BoundOperand op) =>
                        rule.Predicates.Where(p => p.Kind == ArgPredicateKind.CharacterCategory && p.AppliesAt(year))
                            .Select(p => IntrinsicArgumentRules.PredicateViolation(p, op, null, edition, fn)).FirstOrDefault(w => w is not null)
                        ?? IntrinsicArgumentRules.Violation(rule, op, edition, ArithmeticMode.Native, fn);
                    foreach (string why in witnesses.Select(w => Refusal(w.Item2)).OfType<string>().Distinct())
                    {
                        var m = Regex.Match(why, "(?:requires (class)|shall be of (category)) ([a-z, ()-]+)$");
                        if (!m.Success) continue;
                        bool category = m.Groups[2].Success;
                        if (category) categoryLists++; else classLists++;
                        string where = $"{year} FUNCTION {fn} argument-{i + 1}: \"{why}\"";
                        string[] named = m.Groups[3].Value.Split([", ", " or "], StringSplitOptions.RemoveEmptyEntries);
                        if (year == 85 && named.Contains("national")) problems.Add($"{where} offers a class COBOL-85 does not have");
                        foreach (string name in named)
                        {
                            if (!witnesses.Any(w => IntrinsicArgumentRules.Name(w.Item1) == name))
                                problems.Add($"{where} names '{name}', of which there is no witness");
                            foreach (var (cls, op) in witnesses.Where(w => IntrinsicArgumentRules.Name(w.Item1) == name))
                                if (Refusal(op) is { } refused) problems.Add($"{where} names '{name}' and refuses {cls}: {refused}");
                            foreach (var (cls, op) in witnesses.Where(w => IntrinsicArgumentRules.Name(w.Item1) != name
                                         && IntrinsicArgumentRules.Name(IntrinsicArgumentRules.TableTwoClass(w.Item1)) == name))
                                if (Refusal(op) is null == category)
                                    problems.Add($"{where} {(category ? "names categories and admits" : "names classes and refuses")} {cls}");
                        }
                    }
                }
            }
        }
        Assert.True(classLists >= 40 && categoryLists >= 10,
            $"{classLists} list(s) of classes and {categoryLists} of categories read — the message's wording changed and this test reads nothing");
        Assert.True(problems.Count == 0, string.Join(Environment.NewLine, problems.Distinct().Order()));
    }

    /// <summary>A message names an operand by the number its function's general format gives it: STANDARD-COMPARE is "( argument-1
    /// argument-2 [ ordering-name-1 ] [ argument-4 ] )" (§2023:15.85.2), so its third operand is argument-4, and it is the only format
    /// with a name before a numbered argument. In every other schema an operand's number is its place.</summary>
    [Fact]
    public void AnOperandsNumber_IsTheGeneralFormats()
    {
        Assert.Equal([1, 2, 4], Enumerable.Range(0, 3).Select(IntrinsicArgumentRules.Verified[new("STANDARD-COMPARE")].NumberOf));
        foreach (var (key, schema) in IntrinsicArgumentRules.Verified.Where(kv => kv.Key.Word != "STANDARD-COMPARE"))
            for (int i = 0; i < schema.OperandCount + (schema.Tail is null ? 0 : 3); i++)
                Assert.True(schema.NumberOf(i) == i + 1, $"FUNCTION {key.Word}: operand {i + 1} is called argument-{schema.NumberOf(i)}");
    }
}
