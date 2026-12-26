// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The DISPLAY directive (ISO §2023:7.3.12) — the one directive of the text-manipulation stage that
/// PRODUCES output. Its operands are the compile-time operands every other directive reads (§2023:7.3.12.3 SR2/SR3 point at
/// §2023:7.3.6 and §2023:7.3.7), so they are parsed by the one directive-expression grammar and evaluated by the one shared
/// evaluator; what is specific to DISPLAY — the PARAMETER phrase, the UPON phrase's choice indicators, the image each
/// value is transferred as — lives here and nowhere else.
/// </summary>
internal sealed class DisplayDirective(DirectiveEvaluator evaluator, DirectiveFragmentScreen screen, DirectiveDiagnostics diag,
    CompilationInputs inputs, DiagnosticBag? bag, TextStageTrace trace)
{
    /// <summary>Process one <c>&gt;&gt;DISPLAY</c> line's operand text: parse it (§2023:7.3.12.2), evaluate each operand in
    /// order (§2023:7.3.12.4 GR4), resolve the destinations (GR5, GR6), and — when nothing is wrong and every PARAMETER value
    /// is available (GR3) — transfer ONE line per destination. A violation is reported and nothing is transferred: a
    /// half-evaluated line is not what the author wrote.
    /// <para>⛔ WHERE THE LISTING DESTINATION GOES is decided here, once: with a listing (the trace records),
    /// "data is transferred to the same device as that used for source listings" (GR5 a) — the listing itself, at the
    /// directive at <paramref name="at"/> (DESIGN-listing.md section 6.10), "irrespective of whether it is suppressed by the
    /// LISTING directive" (GR2); with none, "the result of the DISPLAY directive is defined by the implementor" (GR2): the line
    /// is a <see cref="CompileOutputStream.Listing"/> transfer, which the command line writes to standard output (DOC-A.1-53,
    /// DOC-A.1-54).</para></summary>
    public void ApplyDisplay(string rest, bool compiled, SourceOrigin at)
    {
        if (rest.Length == 0) return;   // §2023:7.3.12.2 writes at least one operand: that PRESENCE is the central check's (COBOL1911)
        // An omitted directive is asked the rules a compiled one is, reads no environment and transfers nothing.
        if (screen.ParseDisplayFragment(rest, ">>DISPLAY", compiled) is not { } fragment || !(compiled || diag.JudgesOmittedText)) return;

        var images = new List<string>();
        bool valid = true, available = true;
        foreach (var operand in fragment.displayDirectiveOperand())
        {
            if (operand.compileTimeOperand() is { } compileTime)
            {
                if (evaluator.EvaluateOperand(compileTime, ">>DISPLAY", compiled) is not { } value) valid = false;   // already reported by the shared evaluator
                else if (value.HasValue) images.Add(DisplayImage(value));
                continue;
            }
            // PARAMETER compilation-variable-name-1 — §2023:7.3.12.4 GR3: the value comes from the operating environment by the
            // implementor-defined method of DOC-A.1-55 (the DEFINE PARAMETER lookup, one rule); "If no value is made
            // available from the operating environment no transfer shall take place".
            if (!compiled) continue;
            if (DefineParameterValue.ParameterText(operand.cobolWord(1).GetText(), inputs) is { } text) images.Add(text);
            else available = false;
        }
        var destinations = DisplayDestinations(fragment.displayUponPhrase());
        if (!compiled || !valid || !available || destinations is null || bag is null) return;

        // GR1 / GR4: the operands, in the order written, as one line; DOC-A.1-53 joins the images with one space.
        string line = string.Join(' ', images);
        foreach (var destination in destinations)
            if (destination == CompileOutputStream.Listing && trace.Records) trace.Display(at, line);
            else bag.Transfer(destination, line);
    }

    /// <summary>The streams an UPON phrase names, in the order written, or null (reported) when it breaks its format.
    /// §2023:7.3.12.4 GR6: no UPON phrase is as if UPON LISTING; GR5 a): LISTING is "the same device as that used for source
    /// listings", <see cref="CompileOutputStream.Listing"/> (<see cref="ApplyDisplay"/> sends it into the listing when one is
    /// produced); GR5 b): compile-time-device-1
    /// is "the device defined by the implementor" — an OUTPUT-capable device-name of the ONE implementor-name table
    /// (<see cref="ImplementorNames"/>, DOC-A.1-54), so the directive and a SPECIAL-NAMES entry cannot disagree about
    /// what a device-name means. §2023:7.3.12.2's braces carry §2023:5.2.6.4 CHOICE INDICATORS: one or more of the device group
    /// (<c>compile-time-device-1 …</c>, itself repeatable) and LISTING, EACH AT MOST ONCE, in any order — so LISTING
    /// twice, or two separate runs of devices, is refused.</summary>
    private List<CompileOutputStream>? DisplayDestinations(CobolParserCore.DisplayUponPhraseContext? upon)
    {
        if (upon is null) return [CompileOutputStream.Listing];
        var destinations = new List<CompileOutputStream>();
        bool listing = false, devices = false, inDeviceRun = false, valid = true;
        foreach (var wordNode in upon.cobolWord())
        {
            string word = wordNode.GetText();
            if (CobolKeywords.Same(word, "LISTING"))
            {
                if (listing) { diag.DisplayUpon("LISTING is written twice — the choice indicators of §2023:5.2.6.4 admit each alternative at most once"); valid = false; }
                listing = true;
                inDeviceRun = false;
                destinations.Add(CompileOutputStream.Listing);
                continue;
            }
            if (ImplementorNames.Lookup(word) is not { Kind: SystemNameKind.Device } row || !row.Device.HasFlag(DeviceCapability.Output))
            {
                diag.DisplayUpon($"'{word}' is not an output device this implementation makes available as compile-time-device-1 "
                    + $"(ISO §2023:7.3.12.4 GR5b); the device-names are {ImplementorNames.DescribeDevices()}, and LISTING names the listing");
                valid = false;
                continue;
            }
            if (!inDeviceRun)
            {
                if (devices) { diag.DisplayUpon($"a second group of devices begins at '{word}' — the choice indicators of §2023:5.2.6.4 admit each alternative at most once"); valid = false; }
                devices = true;
                inDeviceRun = true;
            }
            destinations.Add(row.Device.HasFlag(DeviceCapability.StandardError) ? CompileOutputStream.Error : CompileOutputStream.Standard);
        }
        return valid ? destinations : null;
    }

    /// <summary>The image a value is transferred as (DOC-A.1-53, §2023:7.3.12.4 GR1 — "any conversion of data required is
    /// defined by the implementor"): an alphanumeric or national value as its characters, a boolean value as its
    /// <c>0</c> and <c>1</c> characters, a numeric value in the shortest decimal form — a leading <c>-</c> only when
    /// negative, at least one integer digit, a <c>.</c> and the fraction digits only when the value is not an integer,
    /// no trailing zeros.</summary>
    private static string DisplayImage(CtValue value) => value.Category switch
    {
        CtCategory.Numeric => DecimalImage(value.Number),
        CtCategory.Boolean => value.Bits!.Bits,
        _ => value.Text,
    };

    private static string DecimalImage(CobolDec value)
    {
        if (value.Sig == 0) return "0";
        bool negative = value.Sig < 0;
        string digits = (negative ? -value.Sig : value.Sig).ToString(CultureInfo.InvariantCulture);
        int exponent = value.Exp;
        while (exponent < 0 && digits[^1] == '0') { digits = digits[..^1]; exponent++; }   // 1.50 is 1.5
        string body = exponent >= 0 ? digits + new string('0', exponent)
            : digits.Length > -exponent ? digits[..^-exponent] + "." + digits[^-exponent..]
            : "0." + new string('0', -exponent - digits.Length) + digits;
        return negative ? "-" + body : body;
    }
}
