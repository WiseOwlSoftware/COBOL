// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A floating-point argument moves a call to the binary64 lane only when the WHOLE argument run can ride it —
/// asserted over every catalogued numeric function that has no binary64 body, not over the one function that was reported.
/// </summary>
/// <remarks>
/// <para><b>The rule.</b> ISO §2023:15.3 types the argument positions: type 6 is "An arithmetic expression that will
/// always result in an integer value or an integer data item shall be specified" and type 10 "Numeric. An
/// arithmetic expression or a numeric data item shall be specified" — those two have a numeric value. Types
/// 1/2/9 (alphabetic / alphanumeric / national), 3 (boolean), 5 (index), 11 (object) and 13 (pointer) name
/// character, bit and reference operands, which have none. §2023:15.4.1 grants the binary64 lane its licence —
/// "When native arithmetic is in effect and an equivalent arithmetic expression is specified, the value returned
/// is an implementor-defined approximation of the value of that expression" — and a function with a non-numeric
/// argument position has neither that expression nor a binary64 carrier for the position.</para>
///
/// <para><b>Why this test exists.</b> <c>IntrinsicRenderer.RenderNum</c>'s float dispatch asked
/// "is ANY argument floating" and then rendered EVERY argument through one binary64 conversion. For
/// FIND-STRING — §2023:15.37.3 AR1 "Argument-1 shall be a data item or literal of class alphabetic, alphanumeric, or
/// national", r3 "argument-3 shall be an integer data item or integer literal" — a float argument-3 therefore
/// moved the whole call: the two string operands became <c>(double)NumericText.FromAlphanumeric(…)</c>, the
/// LAST/ANYCASE phrases were dropped, and the emitted call named a <c>FindStringReal</c> body that does not
/// exist. Measured under <c>--permissive</c> (the lane the §2023:15.3 type-6 screen leaves the
/// float form reachable in): <c>error CS0117: 'CobolIntrinsics' does not contain a definition for
/// 'FindStringReal'</c> — and the same for <c>OrdReal</c>, <c>TestNumvalReal</c> and
/// <c>IntegerOfBooleanReal</c>. A Roslyn error on the generated C# is an internal failure escaping at the wrong
/// stage, which is what makes this a crash class rather than a wrong answer.</para>
///
/// <para><b>What makes it a drift test rather than one more golden.</b> The POPULATION is derived: every
/// row whose result type reaches the numeric channel and whose <see cref="NumericProfile"/> declares no binary64 body. Add such a
/// function and its fixture joins the probe.</para>
///
/// <para><b>The probe is the GENERATED C#</b>, because the property is about which BODY is called: a call that
/// stayed in its own lane names the catalog row's own runtime method, never that name with a <c>Real</c> suffix
/// (<c>NumericRecipe.Binary64</c>). A compile that fails in the BACKEND is a failure outright —
/// that is the defect's own signature.</para>
/// </remarks>
public sealed class IntrinsicFloatLaneArgumentRunDriftTests : WiseOwlCobolTestBase
{
    /// <summary>One reference per row without a binary64 body, with a <c>FLOAT-LONG</c> operand at a position the
    /// function's own §15.x.3 rules describe — an integer position where the row has one (FIND-STRING's
    /// argument-3, §2023:15.37.3 AR3), else the string position itself, which <c>--permissive</c> reaches through the
    /// DA6 coercion. The KEY is the catalog's function name — that is what ties this table to the sweep.</summary>
    private static readonly Dictionary<string, string> Fixtures = new(StringComparer.OrdinalIgnoreCase)
    {
        ["LENGTH"] = "1 + FUNCTION LENGTH(FUNCTION SQRT(FL)) * R",
        ["BYTE-LENGTH"] = "1 + FUNCTION BYTE-LENGTH(FUNCTION SQRT(FL)) * R",
        ["MOD"] = "1 + FUNCTION MOD(FL 2) * R",
        ["FACTORIAL"] = "1 + FUNCTION FACTORIAL(FL) * R",
        ["DATE-OF-INTEGER"] = "1 + FUNCTION DATE-OF-INTEGER(FL) * R",
        ["DAY-OF-INTEGER"] = "1 + FUNCTION DAY-OF-INTEGER(FL) * R",
        ["INTEGER-OF-DATE"] = "1 + FUNCTION INTEGER-OF-DATE(FL) * R",
        ["INTEGER-OF-DAY"] = "1 + FUNCTION INTEGER-OF-DAY(FL) * R",
        ["DATE-TO-YYYYMMDD"] = "1 + FUNCTION DATE-TO-YYYYMMDD(FL) * R",
        ["DAY-TO-YYYYDDD"] = "1 + FUNCTION DAY-TO-YYYYDDD(FL) * R",
        ["YEAR-TO-YYYY"] = "1 + FUNCTION YEAR-TO-YYYY(FL) * R",
        ["TEST-DATE-YYYYMMDD"] = "1 + FUNCTION TEST-DATE-YYYYMMDD(FL) * R",
        ["TEST-DAY-YYYYDDD"] = "1 + FUNCTION TEST-DAY-YYYYDDD(FL) * R",
        ["FIND-STRING"] = "FUNCTION FIND-STRING(WS-HAY WS-NDL START AFTER FL)",
        ["ORD"] = "FUNCTION ORD(FL)",
        ["INTEGER-OF-BOOLEAN"] = "FUNCTION INTEGER-OF-BOOLEAN(FL)",
        ["NUMVAL"] = "FUNCTION NUMVAL(FL)",
        ["NUMVAL-C"] = "FUNCTION NUMVAL-C(FL)",
        ["NUMVAL-F"] = "FUNCTION NUMVAL-F(FL)",
        ["TEST-NUMVAL"] = "FUNCTION TEST-NUMVAL(FL)",
        ["TEST-NUMVAL-C"] = "FUNCTION TEST-NUMVAL-C(FL)",
        ["TEST-NUMVAL-F"] = "FUNCTION TEST-NUMVAL-F(FL)",
        ["INTEGER-OF-FORMATTED-DATE"] = "FUNCTION INTEGER-OF-FORMATTED-DATE(\"YYYYMMDD\" FL)",
        ["SECONDS-FROM-FORMATTED-TIME"] = "FUNCTION SECONDS-FROM-FORMATTED-TIME(\"hhmmss\" FL)",
        ["TEST-FORMATTED-DATETIME"] = "FUNCTION TEST-FORMATTED-DATETIME(\"YYYYMMDD\" FL)",
    };

    /// <summary>An argument count past every DECLARED position of every schema, so the variadic TAIL is
    /// exercised too. The schema is asked per position, so any count at or beyond the
    /// widest schema gives the function-level answer; the widest today declares four.</summary>
    internal const int PastEveryDeclaredPosition = 8;

    /// <summary>Every catalog row that (a) returns a NUMERIC or INTEGER value, so <c>RenderNum</c>'s float
    /// dispatch is the channel it reaches, and (b) declares no binary64 body (<see cref="CarrierColumns.Binary64"/>), the fact
    /// <see cref="FunctionCarrierLaw"/> decides on.</summary>
    private static List<string> RowsWithoutABinary64Body() =>
        [.. IntrinsicCatalog.All
            .Where(sig => sig.Type is IntrinsicType.Numeric or IntrinsicType.Integer && sig.MaxArgs != 0)
            // A row the binder always folds (the ALGEBRAIC family) never reaches the renderer; LENGTH and BYTE-LENGTH fold too, but a
            // run-time length does reach it.
            .Where(sig => sig.Bind == IntrinsicBind.Runtime || sig.Id is IntrinsicFunction.Length or IntrinsicFunction.ByteLength)
            .Where(sig => !NumericProfiles.Required(sig.Id).Columns.HasFlag(CarrierColumns.Binary64))
            .Select(sig => sig.Name)];

    /// <summary>The binary64 bodies of the lowering's recipes.</summary>
    private static readonly string[] Binary64Bodies =
        [.. FunctionTable<FunctionRecipe>.Functions.Select(f => (FunctionRecipes.Recipe(f) as NumericRecipe)?.Binary64?.Body.Method).OfType<string>()];

    [Fact]
    public void AFloatArgument_NeverMovesACallWithoutABinary64BodyToTheBinary64Lane()
    {
        var offenders = new List<string>();
        int i = 0;
        foreach (string name in RowsWithoutABinary64Body().Order(StringComparer.Ordinal))
        {
            string programId = "PB635D" + (++i).ToString("00");
            var result = CompileWithAFloatArgument(programId, Fixtures[name]);

            // ⛔ THE DEFECT'S OWN SIGNATURE. A BackendError is Roslyn refusing the generated C# — an internal
            // failure escaping at the wrong stage, on source the front end accepted. It is never an acceptable
            // outcome, whatever the verdict on the source itself is.
            if (result.Status == CompilerDriver.Outcome.BackendError)
            {
                offenders.Add($"{name}: {Fixtures[name]} reached the BACKEND and failed there — "
                    + string.Join(" | ", result.Diagnostics.Errors()));
                continue;
            }
            if (result.GeneratedSourcePath is not { } csPath || !File.Exists(csPath)) continue;
            string generated = File.ReadAllText(csPath);
            // The function has no binary64 body, so any binary64 body named but its argument's own is the lane's.
            string? realName = Binary64Bodies.FirstOrDefault(body => body != nameof(Runtime.Intrinsics.NumericFunctions.Sqrt) && generated.Contains("." + body + "(", StringComparison.Ordinal));
            if (realName is not null)
                offenders.Add($"{name}: the emitted C# calls {realName} — a float argument moved the whole call "
                    + "to the binary64 lane, where every argument including the non-numeric ones is converted to "
                    + "double and the function's phrases are dropped");
        }
        Assert.True(offenders.Count == 0,
            "ISO §2023:15.3 types each argument position, and only types 6 and 10 have a numeric value; §2023:15.4.1's "
            + "binary64 licence covers a function's equivalent arithmetic expression, not a call whose operands "
            + "are character strings. These moved to the binary64 lane on the strength of ONE floating-point "
            + "argument (kb/Work PB635):\n  " + string.Join("\n  ", offenders));
    }

    /// <summary>
    /// ⛔ THE OTHER DIRECTION. <see cref="FunctionCarrierLaw"/> takes a call to the binary64 body the profile declares, and that body converts
    /// every argument to binary64. A function with one and a non-numeric §2023:15.3 position would answer from the converted characters: the
    /// failure would be a wrong ANSWER, not a crash.
    /// </summary>
    [Fact]
    public void NoFunctionWithABinary64Body_HasANonNumericArgumentPosition()
    {
        var mixed = IntrinsicCatalog.All
            .Where(sig => NumericProfiles.Of(sig.Id)?.Columns.HasFlag(CarrierColumns.Binary64) is true && !EveryPositionIsNumeric(sig.Id))
            .Select(sig => sig.Name)
            .Order(StringComparer.Ordinal)
            .ToList();
        Assert.True(mixed.Count == 0,
            "a function with a binary64 body declares a non-numeric §2023:15.3 argument position, and the law takes a call to that "
            + "body on one floating-point argument: every argument, the character ones included, would be converted to double "
            + "and the answer would be wrong (kb/Work PB635). The profile's "
            + $"column or the schema is wrong:\n  {string.Join("\n  ", mixed)}");
    }

    /// <summary>Is every position the function's argument schema describes numeric (§2023:15.3 types 6 and 10)? MAX and its siblings state
    /// the classes they do not admit, and compare numbers wherever an argument is one.</summary>
    private static bool EveryPositionIsNumeric(IntrinsicFunction function) =>
        Enumerable.Range(0, PastEveryDeclaredPosition).All(i => IntrinsicCatalog.Of(function).Schema?.At(i) is not { } rule
            || IntrinsicArgumentRules.Admissible(rule.Class) is null or [Table2Class.Numeric]);

    /// <summary>Compile one <c>--permissive</c> program that references <paramref name="reference"/> in the
    /// numeric channel with a <c>FLOAT-LONG</c> operand. <c>--permissive</c> is deliberate: the §2023:15.3 type-6
    /// screen REJECTS a floating-point item at an integer position under strict conformance (COBOL1627), so
    /// strict alone cannot reach the renderer at all and a strict-only probe would be green for the wrong
    /// reason.</summary>
    private CompilerDriver.Result CompileWithAFloatArgument(string programId, string reference)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. {programId}.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 WS-HAY PIC X(20) VALUE "ABCABCABC".
                   01 WS-NDL PIC X(3)  VALUE "ABC".
                   01 FL USAGE FLOAT-LONG.
                   01 R PIC S9(9)V9(4).
                   PROCEDURE DIVISION.
                   MAIN.
                       COMPUTE FL = 2.0E0
                       COMPUTE R = {reference}
                       STOP RUN.
            """;
        string srcPath = Path.Combine(TempDir, programId + ".cob");
        File.WriteAllText(srcPath, source);
        return CompilerDriver.Compile(new CompilerDriver.Options(srcPath, EditionInfo.Of(2023, true), SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
    }
}
