// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.CodeGen.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ TWO CARRIERS IMPLEMENT ONE RULE, SO THE RULE MUST BE ASSERTED ON BOTH (fix-queue PB32).
/// </summary>
/// <remarks>
/// <para>
/// <c>IntrinsicRenderer.RenderNum</c> routes on <c>AnyRealArgument</c>, so every exact-family function with a §2023:15.3
/// type-10 (numeric) position has an exact <see cref="Int128"/> body AND a binary64 one (a type-6 position takes its
/// integer before the lane is chosen, kb/Work PB651). Its sibling <c>IntrinsicRealArgDriftTests</c> asserts the
/// second body EXISTS; nothing asserted that the two AGREE, and they did not. MOD's §2023:15.64.3 AR2 zero-divisor rule
/// was written into both bodies and then corrected in only one: <c>ModReal</c> read <c>b == 0 ? 0 : …</c>, a
/// second independent guard that returned the §2023:15.3 default without ever SETTING EC-ARGUMENT-FUNCTION. Under
/// <c>&gt;&gt;TURN EC-ARGUMENT-FUNCTION CHECKING ON</c> the run unit sailed past a condition Table 13
/// (§2023:14.6.13.1.1) makes FATAL.
/// </para>
/// <para>
/// ⚠ A GUARD THAT ONLY KNOWS ABOUT MOD AND REM WOULD BE THE SIXTH INDIVIDUAL FIX. The second test below is the
/// general one: it reads <c>CobolIntrinsics.RealArgs.cs</c> and fails on ANY real body that answers a domain
/// guard with a literal instead of routing to a shared raise site. That is the shape — an exact body raising
/// where its float twin silently returns — rather than the two instances of it that happen to exist today.
/// </para>
/// </remarks>
public sealed class IntrinsicCarrierAgreementDriftTests
{
    /// <summary>Run <paramref name="body"/> with EC-ARGUMENT-FUNCTION checking forced on, restoring it after —
    /// the flag is process-global ambient state, so a leak would silently arm every later test in the class.</summary>
    private static void UnderChecking(Action body)
    {
        bool saved = ExceptionState.ArgumentFunctionChecking;
        ExceptionState.ArgumentFunctionChecking = true;
        try { body(); }
        finally { ExceptionState.ArgumentFunctionChecking = saved; }
    }

    /// <summary>
    /// §2023:15.64.3 AR2 / §2023:15.77.3 AR2: a zero divisor sets EC-ARGUMENT-FUNCTION — from EVERY carrier the function has:
    /// the exact <see cref="Int128"/> lane, the SDIDI decimal carrier (an arithmetic-expression argument under
    /// ARITHMETIC IS STANDARD-DECIMAL) and, for REM, binary64. MOD has no binary64 carrier: both its positions are
    /// §2023:15.3 type 6, so the renderer takes their integers before any lane is chosen (kb/Work PB651). The binary64 arm
    /// once returned 0.0 and raised nothing, and the test was named "BothCarriers" while three bodies existed, the
    /// third — <c>RemDec</c> — raising under MOD's name and MOD's clause (kb/Work PB304).
    /// </summary>
    [Theory]
    [InlineData("MOD")]
    [InlineData("REM")]
    public void ZeroDivisor_RaisesFromEveryCarrier(string fn)
    {
        UnderChecking(() =>
        {
            // The EXACT (Int128) carrier — this arm was already correct.
            var exact = Assert.Throws<CobolFatalException>(() =>
                fn == "MOD" ? CobolIntrinsics.ModScaled(11, 0) : CobolIntrinsics.RemScaled(11, 0));

            // The SDIDI (CobolDec) carrier — this arm named the WRONG function's rule (kb/Work PB304).
            var dec = Assert.Throws<CobolFatalException>(() => fn == "MOD"
                ? CobolIntrinsics.ModDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), CobolDec.From(11, 0), CobolDec.From(0, 0))
                : CobolIntrinsics.RemDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), CobolDec.From(11, 0), CobolDec.From(0, 0)));

            // The native SDIDI lane's exact-argument body (kb/Work PB4568) and the exact wide body (kb/Work PB3953).
            var exactValue = Assert.Throws<CobolFatalException>(() => fn == "MOD"
                ? CobolIntrinsics.ModExact(CobolRounding.NearestAwayFromZero, CobolExact.From(11, 0), CobolExact.From(0, 0))
                : CobolIntrinsics.RemExact(CobolRounding.NearestAwayFromZero, CobolExact.From(11, 0), CobolExact.From(0, 0)));
            var wide = Assert.Throws<CobolFatalException>(() =>
                fn == "MOD" ? CobolIntrinsics.ModWide(CobolWide.From(11), CobolWide.From(0)) : CobolIntrinsics.RemWide(CobolWide.From(11), CobolWide.From(0)));

            var carriers = new List<CobolFatalException> { exact, dec, exactValue, wide };
            // The BINARY64 carrier, reached whenever a type-10 argument renders as a double — this arm was silent.
            if (fn == "REM") carriers.Add(Assert.Throws<CobolFatalException>(() => CobolIntrinsics.RemReal(11d, 0d)));

            foreach (var e in carriers)
            {
                Assert.Equal("EC-ARGUMENT-FUNCTION", e.EcName);
                // One raise site per RULE means one message per rule: the citation cannot drift between carriers.
                Assert.Equal(exact.Message, e.Message);
                Assert.Contains(fn + " with a zero divisor", e.Message);   // the raise site names its OWN function
            }
            Assert.Contains(fn == "MOD" ? "15.64.3" : "15.77.3", exact.Message);
        });
    }

    /// <summary>With checking DISABLED, §2023:15.3's closing paragraph makes the returned value implementor-defined —
    /// but it must be the SAME implementor-defined value from both carriers, for the same reason §2023:15.4 forbids a
    /// result that depends on its receiver's shape.</summary>
    [Fact]
    public void ZeroDivisor_UncheckedDefault_AgreesAcrossCarriers()
    {
        bool saved = ExceptionState.ArgumentFunctionChecking;
        ExceptionState.ArgumentFunctionChecking = false;
        try
        {
            Assert.Equal(0, (double)CobolIntrinsics.ModScaled(11, 0));
            Assert.Equal(0, CobolIntrinsics.ModDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), CobolDec.From(11, 0), CobolDec.From(0, 0)).ToDouble());
            Assert.Equal(0, CobolIntrinsics.ModExact(CobolRounding.NearestAwayFromZero, CobolExact.From(11, 0), CobolExact.From(0, 0)).ToDouble());
            Assert.Equal(0, CobolIntrinsics.RemExact(CobolRounding.NearestAwayFromZero, CobolExact.From(11, 0), CobolExact.From(0, 0)).ToDouble());
            Assert.Equal(0, (double)CobolIntrinsics.RemScaled(11, 0));
            Assert.Equal(0, CobolIntrinsics.RemReal(11d, 0d));
        }
        finally { ExceptionState.ArgumentFunctionChecking = saved; }
    }

    /// <summary>
    /// §2023:15.17.3's two VALUE rules hold from ALL THREE carriers COMBINED-DATETIME has (kb/Work PB620): the exact
    /// <see cref="Int128"/> lane, the SDIDI, and binary64. The third had NO argument rule at all — measured,
    /// <c>FUNCTION COMBINED-DATETIME(1, F)</c> with a COMP-2 F holding 86400 computed 1.8639999999999 and set no
    /// exception condition, while the identical value in a <c>PIC 9(5)V9(8)</c> item terminated the run unit in
    /// the same program. §2023:15.17.3 AR2 constrains the argument's VALUE ("in standard numeric time form", which
    /// §2023:15.5.5 defines by magnitude), so the USAGE of the item holding it cannot decide whether §2023:15.3's
    /// "incorrect value for that argument" applies. One rule ⇒ one raise site ⇒ one message, asserted.
    /// </summary>
    [Fact]
    public void CombinedDatetime_ScreensItsArguments_FromEveryCarrier()
    {
        UnderChecking(() =>
        {
            // §2023:15.17.3 AR2 — 86 400 seconds is outside standard numeric time form (§2023:7.3.17.4 GR5, the implied OFF).
            var exact = Assert.Throws<CobolFatalException>(() => CobolDate.CombinedDatetime(1, 86400, 0));
            var dec = Assert.Throws<CobolFatalException>(() => CobolDate.CombinedDatetimeDec(
                CobolRounding.NearestAwayFromZero, 1, CobolDec.From(86400, 0)));
            var real = Assert.Throws<CobolFatalException>(() => CobolIntrinsics.CombinedDatetimeReal(1, 86400));
            foreach (var e in new[] { exact, dec, real })
            {
                Assert.Equal("EC-ARGUMENT-FUNCTION", e.EcName);
                Assert.Equal(exact.Message, e.Message);
            }
            // §2023:15.17.3 AR1 — and the §2023:15.5.2 integer date form's ceiling, from each carrier, with its own message.
            var d1 = Assert.Throws<CobolFatalException>(() => CobolDate.CombinedDatetime(3067672, 0, 0));
            var d2 = Assert.Throws<CobolFatalException>(() => CobolDate.CombinedDatetimeDec(
                CobolRounding.NearestAwayFromZero, 3067672, CobolDec.From(0, 0)));
            var d3 = Assert.Throws<CobolFatalException>(() => CobolIntrinsics.CombinedDatetimeReal(3067672, 0));
            Assert.Equal(d1.Message, d2.Message);
            Assert.Equal(d1.Message, d3.Message);
            Assert.Contains("15.5.2", d1.Message);
        });
        // ⛔ AND THE FAILURE BRANCH MUST BE REACHABLE ONLY AT THE BOUND. One step inside it every carrier answers
        // §2023:15.17.4 RV1's expression — a guard that raised early would be as wrong as one that never raised.
        // Each expected value is §2023:15.17.4 RV1's expression evaluated by hand at the argument's OWN scale,
        // never a measurement: argument-1 + (argument-2 / 100000).
        //   exact   86 399.999 99       / 100000 = 0.863 999 999 9       + 1 = 1.863 999 999 9
        //                                             read at scale 5+5 = 10 -> the unscaled 18 639 999 999
        //   SDIDI   86 399.999 999 99   / 100000 = 0.863 999 999 999 9   + 1 = 1.863 999 999 999 9
        //   binary64 86 399.999 9       / 100000 = 0.863 999 999         + 1 = 1.863 999 999
        Assert.Equal((Int128)18639999999, CobolDate.CombinedDatetime(1, 8639999999, 5));
        // ↳ compared as a VALUE, not as a (Sig, Exp) pair: §2023:15.4.1 r1 says the returned value shall EQUAL the
        //   expression's, and a carrier is free to keep trailing zeros that record equality would reject.
        Assert.Equal(0, CobolDec.Compare(
            CobolDec.From(18639999999999, 13),
            CobolDate.CombinedDatetimeDec(CobolRounding.NearestAwayFromZero, 1, new CobolDec(8639999999999, -8))));
        Assert.Equal(1.863999999, CobolIntrinsics.CombinedDatetimeReal(1, 86399.9999), 9);
    }

    /// <summary>The detector, so that both the guard below and its self-test use the SAME one — a self-test
    /// against a re-typed copy of the pattern proves nothing about the pattern actually shipped.</summary>
    private static List<string> DomainGuardOffenders(string source)
    {
        // Strip block and line comments (including `///` doc comments) — see the remark on the guard below.
        string src = Regex.Replace(Regex.Replace(source, @"/\*.*?\*/", "", RegexOptions.Singleline), @"//[^\n]*", "");
        // A ternary whose CONDITION tests an argument against zero and whose TRUE arm is a bare numeric literal.
        return [.. Regex.Matches(src, @"(?<cond>\b[A-Za-z_][A-Za-z0-9_]*\s*==\s*0)\s*\?\s*(?<then>-?\d+(?:\.\d+)?)\s*:")
            .Select(m => new { Cond = m.Groups["cond"].Value, Line = src[..m.Index].Count(c => c == '\n') + 1 })
            // `xs.Length == 0` is the unreachable-variadic guard, not a domain rule.
            .Where(o => !o.Cond.Contains("Length", StringComparison.Ordinal))
            .Select(o => $"line {o.Line}: `{o.Cond} ? …`")];
    }

    /// <summary>⛔ THE GUARD MUST FAIL ON THE DEFECT IT EXISTS FOR — asserted, not assumed
    /// (feedback_green_gates_arent_evidence). The first input is <c>ModReal</c> exactly as it was written before
    /// PB32; the second is the fixed form; the third is the excluded variadic guard; the fourth is a COMMENT
    /// describing the defect, which is what made the guard fail on its own first run.</summary>
    [Fact]
    public void TheDomainGuardDetector_CatchesTheDefectAndNothingElse()
    {
        Assert.Single(DomainGuardOffenders(
            "public static double ModReal(double a, double b) => b == 0 ? 0 : a - (b * Math.Floor(a / b));"));
        Assert.Empty(DomainGuardOffenders(
            "public static double ModReal(double a, double b) => b == 0 ? ModZeroDivisor() : a - b;"));
        Assert.Empty(DomainGuardOffenders(
            "public static double MaxReal(params double[] xs) => xs.Length == 0 ? 0 : xs.Max();"));
        Assert.Empty(DomainGuardOffenders("/// this body used to answer <c>b == 0 ? 0 : …</c>"));
    }

    /// <summary>
    /// ⛔ EACH ZERO-DIVISOR RAISE SITE NAMES ITS OWN FUNCTION'S RULE, IN EVERY CARRIER FILE (kb/Work PB304).
    /// §2023:15.64.3 AR2 and §2023:15.77.3 AR2 are word-for-word identical ("The value of argument-2 shall not be zero.") and
    /// belong to different functions, so a copy-pasted body that calls the other function's raise site reads as
    /// correct. This scans every <c>CobolIntrinsics*.cs</c> for a <c>Mod…</c>/<c>Rem…</c> body and fails when one
    /// calls the other's <c>…ZeroDivisor()</c> — a rule over ALL carriers, so a fourth carrier cannot repeat it
    /// without this test seeing it (a hand-added parametrisation above would not).
    /// </summary>
    [Fact]
    public void EveryModRemBody_RaisesItsOwnFunctionsZeroDivisorRule()
    {
        string dir = TestRepo.Src("WiseOwl.Cobol.Runtime", "Intrinsics");
        var header = new Regex(@"^\s*(?:public|internal|private)\s+static\s+[\w<>\[\]?]+\s+(Mod|Rem)\w*\s*\(",
            RegexOptions.Multiline);
        var nextMember = new Regex(@"^\s*(?:public|internal|private)\s+(?:static\s+)?[\w<>\[\]?]+\s+\w+\s*[\(=]",
            RegexOptions.Multiline);
        var raise = new Regex(@"\b(Mod|Rem)ZeroDivisor\(\)");
        var offenders = new List<string>();
        int bodies = 0;
        foreach (string file in Directory.GetFiles(dir, "CobolIntrinsics*.cs"))
        {
            string text = File.ReadAllText(file);
            foreach (Match h in header.Matches(text))
            {
                int start = h.Index + h.Length;
                Match next = nextMember.Match(text, start);
                string body = text[start..(next.Success ? next.Index : text.Length)];
                string fn = h.Groups[1].Value;
                foreach (Match r in raise.Matches(body))
                {
                    bodies++;
                    if (r.Groups[1].Value != fn)
                        offenders.Add($"{Path.GetFileName(file)}: a {fn} body calls {r.Value}");
                }
            }
        }
        // Five: MOD on the exact and SDIDI carriers, REM on those and binary64 — MOD has no binary64 body since kb/Work
        // PB651 (both its positions are §2023:15.3 type 6, so a float argument arrives an integer).
        Assert.True(bodies >= 5, $"the scan found only {bodies} zero-divisor raise calls — it no longer sees the carriers");
        Assert.True(offenders.Count == 0, "a MOD/REM body raises the OTHER function's §15 zero-divisor rule: "
            + string.Join("; ", offenders));
    }

    /// <summary>
    /// ⛔ THE GENERAL GUARD: no <c>…Real</c> body may answer a domain guard with a bare literal.
    /// </summary>
    /// <remarks>
    /// Every legitimately-guarded real body routes to a shared raise site — <c>RemZeroDivisor</c> for the
    /// REM division rule (a §2023:15.3 type-6 position has no real body at all: its operand is taken as its integer
    /// before any lane is chosen, and <c>IntrinsicRealArgDriftTests.NoRealBody_ServesAFunctionWhoseEveryPositionIsType6</c> forbids one;
    /// MOD's divisor guard is <c>ModZeroDivisor</c>, shared by its exact twin). A body
    /// that instead writes <c>x == 0 ? 0 : …</c> has silently re-implemented an exception condition as a default
    /// value, which is precisely how MOD and REM drifted from their exact twins. The empty-argument
    /// <c>xs.Length == 0 ? 0</c> forms are NOT this defect and are excluded by name: a zero-argument variadic
    /// call cannot be written in COBOL (the general formats require at least one argument), so those are
    /// unreachable defensive returns rather than a rule being defaulted.
    /// <para>⚠ IT SCANS CODE ONLY, AND IT PROVED IT NEEDED TO BY FAILING ON ITS OWN FIRST RUN. The prose above
    /// and the remarks on <c>ModZeroDivisor</c> both QUOTE the defective form <c>b == 0 ? 0 : …</c> so a later reader
    /// knows what was wrong; scanning raw file text therefore reported the fixed code as an offender. Comments
    /// are stripped before matching. A guard that cannot tell a defect from a description of a defect would have
    /// had to be silenced, and a silenced guard is the dead lookup this project keeps finding.</para>
    /// </remarks>
    [Fact]
    public void NoRealBody_AnswersADomainGuardWithALiteral()
    {
        var offenders = DomainGuardOffenders(
            File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Runtime", "Intrinsics", "CobolIntrinsics.RealArgs.cs")));

        Assert.True(offenders.Count == 0,
            "A …Real body answers a domain guard with a literal instead of a shared raise site — its exact twin "
            + "raises an exception condition for the same input, so the two carriers disagree (fix-queue PB32). "
            + "Route it through the rule's ONE raise site, as ModZeroDivisor/RemZeroDivisor do. Offenders: "
            + string.Join(", ", offenders));
    }

    // ── THE INTAKE WIDTH IS THE RUNTIME BODY'S DECLARED CARRIER (kb/Work PB254) ────────────────────────────────
    //
    // PB22 landed ONE narrowing — CobolIntrinsics.IntegerArg — in front of every §15 integer argument, and it is
    // right for a PARTIAL function: §2023:15.5.2's date forms and FACTORIAL's unrepresentable results genuinely make
    // an out-of-range argument "an incorrect value … according to the rules specified in the function
    // definition" (§2023:15.3), so raising EC-ARGUMENT-FUNCTION there is the standard's own answer. It swept up the
    // TOTAL functions too. §2023:15.90.3 AR1 / §2023:15.91.3 AR1 say only "Argument-1 shall be an integer" and §2023:15.90.4 RV1a
    // / §2023:15.91.4 RV1a are CATCH-ALLS; §2023:15.37.3 AR3 says only "argument-3 shall be an integer data item or integer
    // literal" and §2023:15.37.4 RV2/r3 answer for every integer. For those three the landing MANUFACTURED an
    // exception condition — fatal under checking, and with checking off it substituted 0, which reported
    // TEST-DATE-YYYYMMDD(1.0E19) as a VALID DATE and FIND-STRING(… START AFTER 9999999999999999999) as a match
    // at position 1 where rule 3 requires zero.
    //
    // ⚠ THE PAIRING IS NOT A LIST KEPT HERE. Totality is declared ONCE, by the runtime body's parameter type —
    // Int128 for a total argument, long for one the argument rules bound — and this guard re-derives the pairing
    // from the shipped signatures and fails when an arm disagrees with its body. Widening a body is therefore
    // enough to force its arm wide; forgetting the arm is red, not silent.

    /// <summary>Every runtime intrinsic body whose signature makes the argument↔parameter correspondence
    /// UNAMBIGUOUS — exactly one <c>long</c>/<c>Int128</c> parameter, agreed across every overload — mapped to
    /// whether that carrier is the WIDE one. A body with two or more integer carriers (BOOLEAN-OF-INTEGER's
    /// value+length, the windowing trio's date+offset+base-year, MOD/REM's numeric pair) is deliberately not
    /// checked: the renderer's emitted argument list is not this test's to parse position by position, and a
    /// guard that guessed the correspondence would be the dead lookup this project keeps finding.</summary>
    private static Dictionary<string, bool> SingleCarrierIntrinsicBodies()
    {
        var byName = new Dictionary<string, List<Type>>(StringComparer.Ordinal);
        var ambiguous = new HashSet<string>(StringComparer.Ordinal);
        foreach (Type t in typeof(CobolIntrinsics).Assembly.GetExportedTypes())
            foreach (var m in t.GetMethods(BindingFlags.Public | BindingFlags.Static | BindingFlags.DeclaredOnly))
            {
                var carriers = m.GetParameters().Select(p => p.ParameterType)
                    .Where(p => p == typeof(long) || p == typeof(Int128)).ToList();
                if (carriers.Count == 0) continue;                          // no integer carrier — nothing to pair
                // The SDIDI twin of an arm's body is named <c>{Arm}Dec</c> (AnnuityDec, FactorialDec): it is the same
                // function on the other carrier, so it joins the arm's own entry and must agree with it (kb/Work PB637 —
                // the guard was blind to ANNUITY's SDIDI body, whose narrow intake went unseen for a whole wave).
                string arm = m.Name.Length > 3 && m.Name.EndsWith("Dec", StringComparison.Ordinal) ? m.Name[..^3] : m.Name;
                if (carriers.Count > 1) { ambiguous.Add(arm); continue; }    // correspondence not derivable here
                if (!byName.TryGetValue(arm, out var seen)) byName[arm] = seen = [];
                seen.Add(carriers[0]);
            }
        return byName
            .Where(kv => !ambiguous.Contains(kv.Key) && kv.Value.Distinct().Count() == 1)
            .ToDictionary(kv => kv.Key, kv => kv.Value[0] == typeof(Int128), StringComparer.Ordinal);
    }

    /// <summary>An arm head in either switch shape the renderer uses — the statement form
    /// <c>case "A" or "B":</c> and the expression form <c>"A" or "B" =&gt;</c>, with or without a
    /// <c>when</c> clause. Anchoring on the head (rather than on the intake call) is what lets the guard say
    /// WHICH function is mis-rendered.</summary>
    /// <remarks>⛔ A HEAD STARTS ITS LINE. Unanchored, the pattern also matched the C# conditional
    /// <c>{(ic.FindLast ? "true" : "false")}</c> inside FIND-STRING's arm as an arm named <c>true</c>, so the intake that
    /// follows it was attributed to <c>true</c> and the FIND-STRING arm was never examined at all (found by the PB651
    /// review finisher; <see cref="EveryTotalIntegerArgument_TakesTheWideIntake"/> now asserts which arms it examined).
    /// <para>⛔ AN ARM IS NAMED BY THE BODIES IT EMITS (kb/Work PB2627). The renderer's arms are labelled with the FUNCTION
    /// (<c>case "TEST-DATE-YYYYMMDD" or "TEST-DAY-YYYYDDD":</c>) and name each runtime body through a <c>RuntimeApi</c> constant (<c>RuntimeApi.IntrinsicBody.TestNumval</c>), so the body an
    /// arm pairs with is read off the arm itself (<see cref="BodyName"/>), never guessed from its label; a label may itself be a
    /// body's constant (the binary64 lane's <c>RuntimeApi.IntrinsicBody.Random =&gt;</c>).</para></remarks>
    private static readonly Regex ArmHead = new(
        """^[ \t]*(?:case\s+)?(?:"[A-Z][A-Z0-9-]*"|RuntimeApi\.\w+Body\.\w+)(?:\s+or\s+(?:"[A-Z][A-Z0-9-]*"|RuntimeApi\.\w+Body\.\w+))*\s*(?:when\b[^\n]*?)?(?::|=>)""",
        RegexOptions.Compiled | RegexOptions.Multiline);

    /// <summary>A runtime body an arm names, its <c>Dec</c> or <c>Exact</c> carrier suffix dropped so the SDIDI and exact twins of a
    /// body join its entry (<c>AnnuityDec</c> and <c>AnnuityExact</c> are ANNUITY's, as <see cref="SingleCarrierIntrinsicBodies"/> pairs them).</summary>
    private static readonly Regex BodyName = new(
        @"RuntimeApi\.(?:IntrinsicBody|DateBody|LocaleBody)\.(?<b>\w+?)(?:Dec|Exact)?\b", RegexOptions.Compiled);

    /// <summary>The start of a class member (four-space indent), where the arm before it ends.</summary>
    private static readonly Regex MemberStart = new(@"^    (?:private|internal|public|protected)\b", RegexOptions.Compiled | RegexOptions.Multiline);

    private static readonly Regex NarrowIntake = new(@"\b(?:IntArg|ArgInt)\(", RegexOptions.Compiled);
    private static readonly Regex WideIntake = new(@"\b(?:IntArgWide|IntArgWideSaturating|ArgIntWide)\(", RegexOptions.Compiled);

    /// <summary>The renderer's dispatch arms — every runtime body an arm names, with the arm's text from its head to the
    /// next head. Comments are stripped for the same reason the PB32 guard strips them: the remarks on IntArg and
    /// AsIntWide NAME both helpers, so raw text would report the documentation as the defect.</summary>
    private static IEnumerable<(string Name, string Arm)> Arms(string rendererSource)
    {
        string src = Regex.Replace(Regex.Replace(rendererSource, @"/\*.*?\*/", "", RegexOptions.Singleline), @"//[^\n]*", "");
        var heads = ArmHead.Matches(src).ToList();
        for (int k = 0; k < heads.Count; k++)
        {
            int end = k + 1 < heads.Count ? heads[k + 1].Index : src.Length;
            // The last arm of a switch ends with its member: the members after it are not its text (kb/Work PB2627: they name bodies too).
            Match member = MemberStart.Match(src, heads[k].Index);
            if (member.Success && member.Index < end) end = member.Index;
            string arm = src[heads[k].Index..end];
            foreach (string body in BodyName.Matches(arm).Select(b => b.Groups["b"].Value).Distinct(StringComparer.Ordinal))
                yield return (body, arm);
        }
        // ⛔ THE SDIDI BODIES ARE ROWS OF A TABLE, THEIR ARGUMENT LISTS ARMS OF THE RENDERER (kb/Work PB6267): a function's SDIDI body
        // is named in IntrinsicCarrierBodies.Rows with its intake, and the text that renders that intake is the renderer's
        // `IntrinsicCarrierBodies.SdidiIntake.X =>` arm. Each body is paired with the arm of its intake, read from this source.
        var intakeArms = SdidiIntakeArms(src);
        foreach (var row in IntrinsicCarrierBodies.Rows.Values)
            foreach (var body in new[] { row.SdidiFor(standard: false), row.SdidiFor(standard: true) }.OfType<IntrinsicCarrierBodies.SdidiBody>().Distinct())
                if (intakeArms.TryGetValue(body.Intake.ToString(), out string? arm))
                    yield return (TableBodyName.Match(body.Body).Groups["b"].Value, arm);
    }

    /// <summary>A table body's name, its <c>Dec</c> or <c>Exact</c> carrier suffix dropped as <see cref="BodyName"/> drops it.</summary>
    private static readonly Regex TableBodyName = new(@"^(?<b>\w+?)(?:Dec|Exact)?$", RegexOptions.Compiled);

    /// <summary>The renderer's arms over an SDIDI intake (<c>IntrinsicCarrierBodies.SdidiIntake.X =&gt;</c>), each intake with the text of
    /// its arms (a <c>when</c> arm and its plain twin joined), read from the comment-stripped source up to the switch's discard arm.</summary>
    private static Dictionary<string, string> SdidiIntakeArms(string src)
    {
        var arms = new Dictionary<string, string>(StringComparer.Ordinal);
        var heads = Regex.Matches(src, @"^[ \t]*IntrinsicCarrierBodies\.SdidiIntake\.(?<i>\w+)\b[^\n]*?=>", RegexOptions.Multiline).ToList();
        for (int k = 0; k < heads.Count; k++)
        {
            int end = k + 1 < heads.Count ? heads[k + 1].Index : src.IndexOf("_ =>", heads[k].Index, StringComparison.Ordinal);
            string i = heads[k].Groups["i"].Value;
            arms[i] = arms.GetValueOrDefault(i, "") + src[heads[k].Index..end];
        }
        return arms;
    }

    /// <summary>The detector, shared by the guard and its self-test; an arm that renders no integer intake at all is
    /// not this rule's business. <paramref name="examined"/> collects every paired arm it judged.</summary>
    private static List<string> IntakeWidthOffenders(string rendererSource, IReadOnlyDictionary<string, bool> wide,
        ICollection<string>? examined = null)
    {
        var offenders = new List<string>();
        foreach (var (name, arm) in Arms(rendererSource))
        {
            bool narrow = NarrowIntake.IsMatch(arm), broad = WideIntake.IsMatch(arm);
            if (!narrow && !broad) continue;                                // renders no integer argument
            if (!wide.TryGetValue(name, out bool wantWide)) continue;        // no unambiguous body to pair with
            examined?.Add(name);
            if (wantWide && (!broad || narrow))
                offenders.Add($"{name}: body declares Int128 (a TOTAL §15 integer argument) but the arm narrows");
            else if (!wantWide && broad)
                offenders.Add($"{name}: body declares long (a BOUNDED argument) but the arm takes the wide intake");
        }
        return offenders;
    }

    /// <summary>⛔ THE GUARD MUST FAIL ON THE DEFECT IT EXISTS FOR (feedback_green_gates_arent_evidence). Input
    /// one is the PB254 arm exactly as it was written — both TEST- validators narrowed — and the guard has to
    /// name BOTH functions, because a multi-name arm head is how the pair hid behind one line. Input two is the
    /// landed form. Input three is the opposite drift: a wide intake in front of a bounded body. Input four is a
    /// COMMENT naming the narrow helper, which is what made the sibling PB32 guard fail on its own first run.</summary>
    [Fact]
    public void TheIntakeWidthDetector_CatchesTheDefectAndNothingElse()
    {
        var wide = new Dictionary<string, bool>(StringComparer.Ordinal)
        {
            ["TestDateYyyymmdd"] = true, ["TestDayYyyyddd"] = true, ["Factorial"] = false,
        };
        const string both = """sig.Name is "TEST-DATE-YYYYMMDD" ? RuntimeApi.DateBody.TestDateYyyymmdd : RuntimeApi.DateBody.TestDayYyyyddd""";
        Assert.Equal(2, IntakeWidthOffenders(
            $$"""case "TEST-DATE-YYYYMMDD" or "TEST-DAY-YYYYDDD": return DateFn({{both}}, IntArg(ic, 0));""", wide).Count);
        Assert.Empty(IntakeWidthOffenders(
            $$"""case "TEST-DATE-YYYYMMDD" or "TEST-DAY-YYYYDDD": return DateFn({{both}}, IntArgWide(ic, 0));""", wide));
        Assert.Single(IntakeWidthOffenders("""case "FACTORIAL": return Intrinsic(RuntimeApi.IntrinsicBody.Factorial, IntArgWide(ic, 0));""", wide));
        Assert.Empty(IntakeWidthOffenders(
            """/// this arm used to read case "TEST-DATE-YYYYMMDD": RuntimeApi.DateBody.TestDateYyyymmdd … IntArg(ic, 0)""", wide));
    }

    /// <summary>The guard proper, over the shipped renderer and the shipped runtime signatures.</summary>
    [Fact]
    public void EveryTotalIntegerArgument_TakesTheWideIntake()
    {
        var wide = SingleCarrierIntrinsicBodies();
        // The guard is worthless if it pairs nothing: assert the population it actually examined (PB254's own
        // three functions are the ones that must be in it).
        Assert.True(wide.GetValueOrDefault("TestDateYyyymmdd"), "TestDateYyyymmdd is not paired as a wide body");
        Assert.True(wide.GetValueOrDefault("TestDayYyyyddd"), "TestDayYyyyddd is not paired as a wide body");
        Assert.True(wide.GetValueOrDefault("FindString"), "FindString is not paired as a wide body");
        // kb/Work PB636 — RANDOM's seed joined the set: §2023:15.75.3 AR2 constrains the sign alone and §2023:15.75.4 RV3
        // makes the distinct-sequence subset a floor, so the body declares Int128 and the arm must go wide.
        Assert.True(wide.GetValueOrDefault("Random"), "Random is not paired as a wide body");
        Assert.False(wide.GetValueOrDefault("Factorial", true), "Factorial is not paired as a narrow body");

        var examined = new HashSet<string>(StringComparer.Ordinal);
        var offenders = IntakeWidthOffenders(
            File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "CodeGen", "Emit", "IntrinsicRenderer.cs")), wide, examined);
        // ... and the guard is worthless for an arm it never JUDGED: the four total arms must each have been examined
        // (FIND-STRING's was not, while a mid-line "true" : "false" passed for an arm head).
        foreach (string arm in new[] { "TestDateYyyymmdd", "TestDayYyyyddd", "FindString", "Random" })
            Assert.True(examined.Contains(arm), $"the {arm} arm was not examined — the arm splitter lost it");

        Assert.True(offenders.Count == 0,
            "A renderer arm's integer intake disagrees with the runtime body's declared carrier (kb/Work PB254). "
            + "The carrier IS the totality claim: Int128 means the function's argument rules place no constraint "
            + "on the VALUE, so §2023:15.3 has no incorrect argument to raise on and the arm must use IntArgWide / "
            + "ArgIntWide; long means the argument rules bound it, so the arm must use IntArg / ArgInt and keep "
            + "the §2023:15.3 landing. Offenders: " + string.Join("; ", offenders));
    }

    /// <summary>⛔ THE ONE LIST OF BINDINGS THAT READ A RAW ARGUMENT'S <c>.Expr</c> (kb/Work PB6266). <c>RawArg</c> and
    /// <c>RawWideArg</c> return the argument on ITS OWN carrier, and the unsigned-wide carrier (<c>NumX.U</c>, a 16-byte unsigned
    /// COMP-5 read, <c>UInt128</c>) converts to no <c>Int128</c> runtime parameter, so an arm that binds the raw operand and
    /// writes its <c>Expr</c> into a call is a Roslyn CS1503 on a conforming program unless the operand first enters the one
    /// funnel, <c>NumericRenderer.DeU</c> (kb/Work PB2698 fixed five arms one at a time; COMBINED-DATETIME was the sixth).
    /// A binding in this list hands the operand to a helper that takes every carrier itself: the exact family's
    /// <c>ExactArg</c> / <c>DomainArg</c> and the exact wide lane. Anything else binds through <c>DeU</c>.</summary>
    private static readonly string[] RawArgBindingsThatTakeEveryCarrier =
        ["NumX x = RawArg(ic, 0);", "NumX x = RawWideArg(ic, 0);"];

    /// <summary>The detector, shared by the guard and its self-test: every <c>NumX v = RawArg(…)</c> / <c>RawWideArg(…)</c>
    /// binding in the renderer (comments stripped, as <see cref="Arms"/> strips them) that neither funnels through
    /// <c>NumericRenderer.DeU</c> nor sits in <see cref="RawArgBindingsThatTakeEveryCarrier"/>.</summary>
    private static List<string> UnfunnelledRawArgBindings(string rendererSource)
    {
        string src = Regex.Replace(Regex.Replace(rendererSource, @"/\*.*?\*/", "", RegexOptions.Singleline), @"//[^\n]*", "");
        return Regex.Matches(src, @"NumX\s+\w+\s*=\s*(?!NumericRenderer\.DeU\()Raw(?:Wide)?Arg\([^;]*;")
            .Select(m => m.Value)
            .Where(b => !RawArgBindingsThatTakeEveryCarrier.Contains(b, StringComparer.Ordinal))
            .ToList();
    }

    /// <summary>The detector fails on the shape that was the defect (the COMBINED-DATETIME arm as it was written), passes the
    /// funnelled form, and reads no comment that names the shape.</summary>
    [Fact]
    public void TheRawArgBindingDetector_CatchesTheUnfunnelledBindingAndNothingElse()
    {
        Assert.Single(UnfunnelledRawArgBindings("NumX t = RawArg(ic, 1);\nreturn Date(t.Expr);"));
        Assert.Single(UnfunnelledRawArgBindings("NumX t = RawWideArg(ic, 2);"));
        Assert.Empty(UnfunnelledRawArgBindings("NumX t = NumericRenderer.DeU(RawArg(ic, 1));"));
        Assert.Empty(UnfunnelledRawArgBindings("NumX x = RawArg(ic, 0);"));
        Assert.Empty(UnfunnelledRawArgBindings("// NumX t = RawArg(ic, 1);\n/* NumX u = RawArg(ic, 1); */"));
    }

    /// <summary>The guard proper, over the shipped renderer: no intrinsic arm reads an unfunnelled raw argument's
    /// <c>Expr</c>, so the next function that takes a numeric argument is covered without a seventh one-arm fix. The generated-C#
    /// half is the unsigned-wide carrier's own compile, in <c>conformance:cases/15.17.3-Argument-rules/pb6266_combined_datetime_unsigned_wide_comp5</c>
    /// and <c>conformance:cases/15.84.4-Returned-value-rules/pb6266_unsigned_wide_scaled_float_arguments</c>.</summary>
    [Fact]
    public void EveryRawArgBinding_EntersTheUnsignedWideFunnel_OrTakesEveryCarrier()
    {
        string source = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "CodeGen", "Emit", "IntrinsicRenderer.cs"));
        Assert.Contains("NumericRenderer.DeU(RawArg(ic, 1))", source);   // the arm this guard exists for is in the file it reads
        var offenders = UnfunnelledRawArgBindings(source);
        Assert.True(offenders.Count == 0,
            "An intrinsic arm binds a raw argument without the unsigned-wide funnel (kb/Work PB6266): an unsigned 16-byte COMP-5 "
            + "item is a UInt128 and converts to no Int128 parameter (CS1503). Wrap the binding in NumericRenderer.DeU, or take the "
            + "operand through a helper that handles every NumX carrier. Offenders: " + string.Join("; ", offenders));
    }

    /// <summary>A TOTAL integer argument whose value rides the SDIDI — kb/Work PB637. An SDIDI integer holds 34 significant
    /// digits at ANY exponent, so it reaches past <c>Int128</c> as well as past <c>long</c>: ANNUITY's argument-2
    /// (§2023:15.9.3 AR3 "a positive integer", no magnitude) is an SDIDI integer the equivalent expression evaluates, and a
    /// native integer carrier ANYWHERE between the position intake and the body (<c>IntArg</c>, <c>IntArgWide</c>, an
    /// <c>Int128</c> / <c>long</c> parameter) lands it on a width that ends the run unit
    /// (<c>ANNUITY(0, 10 ** 40)</c> through <c>IntegerArgWideDec</c> was a fatal EC-SIZE-OVERFLOW). The arm keeps the
    /// operand on the SDIDI (<c>DecArg</c> over <c>RawArg</c>) and the body takes it as a <c>CobolDec</c>.</summary>
    private static readonly string[] SdidiIntegerArms = ["Annuity"];

    /// <summary>The arms of <see cref="SdidiIntegerArms"/> that render a native integer intake, by name.</summary>
    private static List<string> SdidiIntegerOffenders(string rendererSource, ICollection<string>? examined = null)
    {
        var offenders = new List<string>();
        foreach (var (name, arm) in Arms(rendererSource))
        {
            if (!SdidiIntegerArms.Contains(name)) continue;
            examined?.Add(name);
            if (NarrowIntake.IsMatch(arm) || WideIntake.IsMatch(arm))
                offenders.Add($"{name}: its integer argument rides the SDIDI past Int128, but the arm lands it on a native carrier");
        }
        return offenders;
    }

    [Fact]
    public void TheSdidiIntegerDetector_CatchesTheNativeIntakeAndNothingElse()
    {
        // kb/Work PB637 — ANNUITY's SDIDI arm as it was written (long), as the first fix wrote it (Int128), and as it stands.
        Assert.Single(SdidiIntegerOffenders(
            """"
            "ANNUITY" => Dec(RuntimeApi.Intrinsic(RuntimeApi.IntrinsicBody.AnnuityDec, $"{mode}, {DecArg(ic, 0)}, {IntArg(ic, 1)}")),
            """"));
        Assert.Single(SdidiIntegerOffenders(
            """"
            "ANNUITY" => Dec(RuntimeApi.Intrinsic(RuntimeApi.IntrinsicBody.AnnuityDec, $"{mode}, {DecArg(ic, 0)}, {IntArgWide(ic, 1)}")),
            """"));
        Assert.Empty(SdidiIntegerOffenders(
            """"
            "ANNUITY" => Dec(RuntimeApi.Intrinsic(RuntimeApi.IntrinsicBody.AnnuityDec, $"{arithmetic}, {DecArg(ic, 0)}, {DecArg(ic, 1)}")),
            """"));
        Assert.Empty(SdidiIntegerOffenders("""// the Annuity arm once read "ANNUITY" => RuntimeApi.IntrinsicBody.AnnuityDec … IntArg(ic, 1)"""));
    }

    [Fact]
    public void IntegerArgumentsThatRideTheSdidi_TakeNoNativeIntake()
    {
        var examined = new HashSet<string>(StringComparer.Ordinal);
        var offenders = SdidiIntegerOffenders(
            File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "CodeGen", "Emit", "IntrinsicRenderer.cs")), examined);
        foreach (string arm in SdidiIntegerArms)
            Assert.True(examined.Contains(arm), $"the {arm} arm was not examined — the arm splitter lost it");
        Assert.True(offenders.Count == 0, "kb/Work PB637: " + string.Join("; ", offenders));

        // The body's half: its integer parameter is a CobolDec and no native integer parameter exists beside it.
        foreach (string arm in SdidiIntegerArms)
        {
            var body = typeof(CobolIntrinsics).GetMethod(arm + "Dec", BindingFlags.Public | BindingFlags.Static)
                ?? throw new InvalidOperationException($"{arm}Dec is gone");
            Assert.DoesNotContain(body.GetParameters(), p => p.ParameterType == typeof(long) || p.ParameterType == typeof(Int128));
        }
    }

    /// <summary>
    /// ⛔ ONLY AN ARGUMENT WHOSE FUNCTION ANSWERS THE SAME PAST A BOUND MAY CLAMP A BINARY64 PAST THE <c>Int128</c> CARRIER
    /// (kb/Work PB651 review R1-2). The clamp answers for a DIFFERENT integer: when the type-6 position intake clamped
    /// every float, <c>FUNCTION MOD(F 7)</c> over a COMP-2 holding 1.0E39 answered 1 (the remainder of
    /// <see cref="Int128.MaxValue"/>) where the operand's integer answers 5, with no exception condition. The members
    /// are exactly the arms whose runtime witness
    /// (<see cref="TheTotalArguments_AnswerPastLong_AndRaiseNothingUnderChecking"/>) proves the clamped extremes answer
    /// as every integer past the bound does; a new arm joins only with such a witness, and the RawArg intake itself
    /// must never clamp.
    /// </summary>
    [Fact]
    public void OnlyAnArgumentWhoseAnswerIsConstantPastABound_Saturates()
    {
        string raw = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "CodeGen", "Emit", "IntrinsicRenderer.cs"));
        // A CALL passes the bound call (`ic`); the member's own declaration does not, so it is never counted as an arm's.
        var clamping = new SortedSet<string>(
            Arms(raw).Where(a => a.Arm.Contains("IntArgWideSaturating(ic", StringComparison.Ordinal)).Select(a => a.Name),
            StringComparer.Ordinal);
        Assert.Equal(new[] { "FindString", "TestDateYyyymmdd", "TestDayYyyyddd" }, clamping);

        // The clamping runtime intake is emitted from ONE renderer member, and the type-6 position intake is not it.
        string src = Regex.Replace(Regex.Replace(raw, @"/\*.*?\*/", "", RegexOptions.Singleline), @"//[^\n]*", "");
        Assert.Single(Regex.Matches(src, @"RuntimeApi\.IntegerArgSaturatingReal\("));
        Assert.Single(Regex.Matches(src, @"RuntimeApi\.IntegerArgSaturatingDec\("));
        // The position intake is RawWideArg; RawArg only lowers what it returns (kb/Work PB3953).
        var rawArg = Regex.Match(src, @"private NumX RawWideArg\(BoundIntrinsicCall ic, int i\)\s*\{(?<body>.*?)\n    \}",
            RegexOptions.Singleline);
        Assert.True(rawArg.Success, "IntrinsicRenderer.RawWideArg was not found — the guard is reading the wrong file");
        Assert.DoesNotContain("Saturat", rawArg.Groups["body"].Value, StringComparison.Ordinal);

        // ... and the intake every other type-6 operand takes keeps the value or raises: never a clamp.
        UnderChecking(() =>
        {
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgWideReal(1e39));
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgWideReal(-1e39));
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgWideReal(double.PositiveInfinity));
        });
        Assert.Equal((Int128)1e30, CobolIntrinsics.IntegerArgWideReal(1e30));   // inside the carrier: the exact integer
    }

    /// <summary>
    /// ⛔ THE INTEGER INTAKE IS TOTAL OVER EVERY CARRIER A NumX CAN BE (kb/Work PB638 + PB1526). The bounded and the
    /// total landing were two hand-copied dispatches; the narrow one had no unsigned-wide arm, so a COMP-5 item over
    /// a 19+-digit unsigned PICTURE at INTEGER-OF-DATE / CHAR / BASE-CONVERT reached Roslyn as a CS1503. The carrier
    /// list is NOT kept here: <see cref="WiseOwl.Cobol.Compiler.CodeGen.Emit.NumXCarrier"/> is the compiler's own enumeration, so a
    /// fifth carrier fails THIS test (the intake throws on a carrier it does not map) before it can reach a user.
    /// Every (carrier × width) pair must render a call onto the runtime's integrality-checked intake family.
    /// </summary>
    [Fact]
    public void EveryIntegerIntake_IsTotalOverTheNumXCarriers()
    {
        foreach (var carrier in Enum.GetValues<WiseOwl.Cobol.Compiler.CodeGen.Emit.NumXCarrier>())
        foreach (bool wide in new[] { false, true })
        {
            var x = carrier switch
            {
                WiseOwl.Cobol.Compiler.CodeGen.Emit.NumXCarrier.Scaled => new WiseOwl.Cobol.Compiler.CodeGen.Emit.NumX("e", 2),
                WiseOwl.Cobol.Compiler.CodeGen.Emit.NumXCarrier.UnsignedWide => new WiseOwl.Cobol.Compiler.CodeGen.Emit.NumX("u", 2, U: true),
                WiseOwl.Cobol.Compiler.CodeGen.Emit.NumXCarrier.Sdidi => new WiseOwl.Cobol.Compiler.CodeGen.Emit.NumX("d", 0, Dec: true),
                WiseOwl.Cobol.Compiler.CodeGen.Emit.NumXCarrier.Binary64 => new WiseOwl.Cobol.Compiler.CodeGen.Emit.NumX("r", 0, Real: true),
                _ => throw new InvalidOperationException($"the test builds no operand for the new carrier {carrier}"),
            };
            Assert.Equal(carrier, x.Carrier);
            string call = WiseOwl.Cobol.Compiler.CodeGen.Emit.IntrinsicRenderer.IntegerIntake(x, wide);
            Assert.StartsWith("CobolIntrinsics.IntegerArg", call);
            // A scaled operand (scale != 0) and every non-scaled carrier go through the integrality-checked family; a
            // scale-0 operand is integral by construction and is the only shape that is not routed through it.
            Assert.Contains(carrier == WiseOwl.Cobol.Compiler.CodeGen.Emit.NumXCarrier.Scaled || carrier == WiseOwl.Cobol.Compiler.CodeGen.Emit.NumXCarrier.UnsignedWide
                ? "Scaled" : carrier == WiseOwl.Cobol.Compiler.CodeGen.Emit.NumXCarrier.Sdidi ? "Dec" : "Real", call);
        }
    }

    /// <summary>⛔ THE §2023:15.3 TYPE-6 INTEGRALITY RULE, ASSERTED ON THE RUNTIME BODIES ON EVERY CARRIER (kb/Work PB1526):
    /// a value with a nonzero fraction is an incorrect argument — EC-ARGUMENT-FUNCTION is raised under enabled
    /// checking — while an integral value of the same carrier (a scale-1 <c>2.0</c>, a COMP-2 <c>3.0</c>, the SDIDI
    /// <c>10 × 10⁻¹</c>) is accepted and is the integer it names; with checking off the truncated integer continues.</summary>
    [Fact]
    public void TheIntegerIntake_RaisesOnAFractionOnEveryCarrier_AndAcceptsAnIntegralValue()
    {
        // Integral values are integers on every carrier, narrow and wide.
        Assert.Equal(2, CobolIntrinsics.IntegerArgScaled(20, 1));
        Assert.Equal(3, CobolIntrinsics.IntegerArgReal(3.0));
        Assert.Equal(1, CobolIntrinsics.IntegerArgDec(new CobolDec(10, -1)));
        Assert.Equal((Int128)2, CobolIntrinsics.IntegerArgWideScaled(20, 1));
        Assert.Equal((Int128)3, CobolIntrinsics.IntegerArgWideReal(3.0));
        Assert.Equal((Int128)1, CobolIntrinsics.IntegerArgWideDec(new CobolDec(10, -1)));
        // A trailing-P item (negative scale) is the stored digits times 10^|scale|.
        Assert.Equal(200, CobolIntrinsics.IntegerArgScaled(2, -2));

        // A fraction raises EC-ARGUMENT-FUNCTION when its checking is enabled (fatal, Table 13) ...
        UnderChecking(() =>
        {
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgScaled(35, 1));
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgReal(2.5));
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgDec(new CobolDec(35, -1)));
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgWideScaled(35, 1));
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgWideReal(2.5));
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgWideDec(new CobolDec(35, -1)));
            // ... a digit PAST the ninth fraction digit is still a fraction (the exact value, never a truncated copy).
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgScaled(Int128.Parse("20000000000000001"), 16));
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgDec(new CobolDec(1, -50)));
            Assert.Throws<CobolFatalException>(() => CobolIntrinsics.IntegerArgUnboundedDec(new CobolDec(35, -1)));
            // The SDIDI integer the position keeps ON the SDIDI (IntrinsicRenderer.RawArg) is past Int128 and raises
            // nothing even under checking: 10^40 is an integer (kb/Work PB2630's MOD(10 ** 40, 3)).
            Assert.Equal(new CobolDec(1, 40), CobolIntrinsics.IntegerArgUnboundedDec(new CobolDec(1, 40)));
        });
        // ... and with checking off the truncated integer is the result the implementor defines.
        Assert.Equal(3, CobolIntrinsics.IntegerArgScaled(35, 1));
        Assert.Equal(2, CobolIntrinsics.IntegerArgReal(2.5));
        Assert.Equal(-3, CobolIntrinsics.IntegerArgScaled(-35, 1));
        Assert.Equal(new CobolDec(-3, 0), CobolIntrinsics.IntegerArgUnboundedDec(new CobolDec(-35, -1)));
    }

    /// <summary>The behaviour the carrier exists for, asserted end to end on the runtime bodies: the three total
    /// arguments answer their spec verdict past <c>long</c>, from BOTH carriers, and raise nothing even with
    /// EC-ARGUMENT-FUNCTION checking ENABLED — the leg that used to abort the run unit on conforming source.</summary>
    [Fact]
    public void TheTotalArguments_AnswerPastLong_AndRaiseNothingUnderChecking()
    {
        Int128 past = Int128.Parse("12345678901234567890");                 // 20 digits — beyond long.MaxValue
        UnderChecking(() =>
        {
            Assert.Equal(1, CobolDate.TestDateYyyymmdd(past));               // §2023:15.90.4 RV1a — > 99 999 999
            Assert.Equal(1, CobolDate.TestDayYyyyddd(past));                 // §2023:15.91.4 RV1a — > 9 999 999
            Assert.Equal(1, CobolDate.TestDateYyyymmdd(-past));              // r1a's LOWER half
            Assert.Equal(1, CobolDate.TestDayYyyyddd(-past));
            // A binary64 argument reaches the ONE body through the clamping intake (IntrinsicRenderer.IntArgWideSaturating,
            // kb/Work PB651), which clamps past the carrier rather than raising — once 0, "valid", on its own binary64
            // body (PB254). These asserts are the witness that the clamp cannot change the answer for its members.
            Assert.Equal(1, CobolDate.TestDateYyyymmdd(CobolIntrinsics.IntegerArgSaturatingReal(1e19)));
            Assert.Equal(1, CobolDate.TestDayYyyyddd(CobolIntrinsics.IntegerArgSaturatingReal(1e19)));
            Assert.Equal(1, CobolDate.TestDateYyyymmdd(CobolIntrinsics.IntegerArgSaturatingReal(1e40)));
            Assert.Equal(1, CobolDate.TestDateYyyymmdd(CobolIntrinsics.IntegerArgSaturatingReal(double.PositiveInfinity)));
            Assert.Equal(1, CobolDate.TestDayYyyyddd(CobolIntrinsics.IntegerArgSaturatingReal(double.NegativeInfinity)));
            // The SDIDI twin: 10^40 under STANDARD-DECIMAL was a fatal EC-SIZE-OVERFLOW through the wide landing.
            Assert.Equal(1, CobolDate.TestDateYyyymmdd(CobolIntrinsics.IntegerArgSaturatingDec(new CobolDec(1, 40))));
            Assert.Equal(1, CobolDate.TestDayYyyyddd(CobolIntrinsics.IntegerArgSaturatingDec(new CobolDec(-1, 40))));
            Assert.Equal(20240229, CobolIntrinsics.IntegerArgSaturatingDec(new CobolDec(20240229, 0)));
            Assert.Equal(0, CobolIntrinsics.FindString("abcabc", "abc", false, CobolIntrinsics.IntegerArgSaturatingDec(new CobolDec(1, 40)), false));
            Assert.Equal(1, CobolIntrinsics.FindString("abcabc", "abc", false, CobolIntrinsics.IntegerArgSaturatingDec(new CobolDec(-1, 40)), false));
            // §2023:15.37.4 RV3 — argument-3 ignores every match, so none is left and the answer is 0, not a position.
            Assert.Equal(0, CobolIntrinsics.FindString("abcabc", "abc", false, past, false));
            Assert.Equal(0, CobolIntrinsics.FindString("abcabc", "abc", true, past, false));
            // ... and the clamped extremes answer as every count past the matches (0) and every negative count (the
            // first match) does.
            Assert.Equal(0, CobolIntrinsics.FindString("abcabc", "abc", false, CobolIntrinsics.IntegerArgSaturatingReal(1e39), false));
            Assert.Equal(1, CobolIntrinsics.FindString("abcabc", "abc", false, CobolIntrinsics.IntegerArgSaturatingReal(-1e39), false));
            Assert.Equal(1, CobolIntrinsics.FindString("abcabc", "abc", false, -1, false));
        });
        // The in-window verdicts are unchanged by the widening (the r1a guard makes the int narrowing exact).
        Assert.Equal(0, CobolDate.TestDateYyyymmdd(20240229));
        Assert.Equal(3, CobolDate.TestDateYyyymmdd(20230229));
        Assert.Equal(0, CobolDate.TestDayYyyyddd(2024366));
        Assert.Equal(2, CobolDate.TestDayYyyyddd(2023366));
        Assert.Equal(4, CobolIntrinsics.FindString("abcabc", "abc", false, 1, false));
    }
}
