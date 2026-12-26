// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Globalization;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>
/// ⛔ HOW A DIAGNOSTIC ABOUT AN INTRINSIC FUNCTION'S ARGUMENT CITES THE RULE OF THE EDITION IN FORCE (kb/Work PB4950: "a diagnostic
/// cite the rule of the edition the program was compiled under"; likewise for 2002 and 2014). The argument rules are written once, as
/// §2023:15.n.3 clauses on the schema rows of <see cref="IntrinsicArgumentRules"/>; a program compiled at <c>--std 85</c> has the functions
/// only through the 1989 amendment's Intrinsic Function module (ANSI X3.23a-1989 Section A), whose paragraph for a function states the
/// function's argument rules under <c>A.2.n.3</c> ("Arguments") and whose paragraph A.2.2 states the argument types; a program compiled at
/// <c>--std 2002</c> or <c>--std 2014</c> has them under the function's own <c>15.n.2</c> clause of that edition. This class is the
/// ONE place the choice is made, so a message asks it instead of spelling its own edition comparison.
/// <para>A function the edition does not define (every one a later edition introduced) has no rule to cite there, so its message
/// keeps the 2023 clause and says so with the edition gate's own phrase, "(targeting COBOL-85)": the construct is not
/// in the edition, and the gate (COBOL1502) already refused the function.</para>
/// </summary>
internal static partial class IntrinsicCitations
{
    /// <summary>The clause that states <paramref name="function"/>'s argument rule, as the edition in force numbers it: the 2023 clause
    /// <paramref name="clause2023"/> (<c>§2023:15.84.3 AR1</c>) at COBOL-2023, the same rule under the function's own clause of ISO/IEC 1989:2002
    /// or 1989:2014 at those editions (<c>§2002:15.68.2 AR1</c>; <see cref="Edition2002"/> and <see cref="Edition2014"/>), and at COBOL-85
    /// the "Arguments" subclause of the function's own paragraph in the 1989 module (<c>§1989:A.2.40.3</c>).</summary>
    public static string Clause(EditionInfo edition, IntrinsicFunction function, string clause2023) =>
        edition.Cite(Clause1985(edition, function, clause2023), clause2023,
            OfEdition(edition, 2002, function, clause2023), OfEdition(edition, 2014, function, clause2023));

    /// <summary>The clause of an argument rule the 1989 module lacks (a zero-length-literal rule, NUMVAL-C's currency-string content
    /// rule): <see cref="Clause"/> at COBOL-2002 and later, and at COBOL-85, which has no such rule to cite, the 2023 clause unchanged.</summary>
    public static string ClauseSince2002(EditionInfo edition, IntrinsicFunction function, string clause2023) =>
        edition.Cite(clause2023, clause2023, OfEdition(edition, 2002, function, clause2023), OfEdition(edition, 2014, function, clause2023));

    /// <summary>The argument-domain rule of a catalog row (<see cref="IntrinsicSig.Domain"/>) as the run-time screen's message prints it:
    /// through <see cref="EditionInfo.CiteRule"/>, the 1989 amendment's rule at COBOL-85 — the paragraph
    /// <see cref="IntrinsicCatalog.Paragraph1989"/> derives, with the row's rule number (<c>§1989:A.2.40.3 AR2</c>), the same rule under
    /// the function's own clause of ISO/IEC 1989:2002 and 1989:2014 at those editions (<see cref="OfEdition"/>, as <see cref="Clause"/>
    /// derives it: <c>§2002:15.68.2 AR2</c>), and the row's COBOL-2023 rule (<see cref="IntrinsicSig.DomainRule"/>) at COBOL-2023. Every
    /// edition's citation is derived here, so no row writes one a second time.</summary>
    public static string DomainRule(EditionInfo edition, IntrinsicSig sig)
    {
        string rule2023 = sig.DomainRule ?? throw new InvalidOperationException($"FUNCTION {sig.Name} has no argument-domain rule");
        string rule1985 = IntrinsicCatalog.Paragraph1989(sig.Id) is { } paragraph && sig.DomainRule1989 is { } number
            ? $"§1989:A.2.{paragraph}.3 AR{number}"
            : NotInEdition(edition, sig.Id, rule2023);
        return edition.CiteRule(rule1985, rule2023, OfEdition(edition, 2002, sig.Id, rule2023), OfEdition(edition, 2014, sig.Id, rule2023));
    }

    /// <summary>The clause that prints <paramref name="function"/>'s general format in the edition in force: §2023:15.n.2, §2002:15.m.1, §2014:15.m.1, and at
    /// COBOL-85 the "Format" subclause of the function's paragraph in the 1989 module (<c>§1989:A.2.n.2</c>).</summary>
    public static string GeneralFormat(EditionInfo edition, IntrinsicFunction function)
    {
        string format2023 = $"§2023:15.{IntrinsicCatalog.Paragraph(2023, function)}.2";
        string format1989 = IntrinsicCatalog.Paragraph1989(function) is { } paragraph ? $"§1989:A.2.{paragraph}.2" : NotInEdition(edition, function, format2023);
        return edition.Cite(format1989, format2023, OfEdition(edition, 2002, function, format2023), OfEdition(edition, 2014, function, format2023));
    }

    private static string Clause1985(EditionInfo edition, IntrinsicFunction function, string clause2023) =>
        IntrinsicCatalog.Paragraph1989(function) is { } paragraph ? $"§1989:A.2.{paragraph}.3" : NotInEdition(edition, function, clause2023);

    /// <summary>The clause of a function the edition lacks: the clause of the edition that introduces the function (§2014:15.36.2 for
    /// FORMATTED-DATETIME at COBOL-2002), with the edition gate's own phrase.</summary>
    private static string NotInEdition(EditionInfo edition, IntrinsicFunction function, string clause2023)
    {
        int introduced = IntrinsicFunctionNames.WindowOf(function).IntroducedIn;
        // OfEdition answers for the edition it is given alone, and null for COBOL-2023, whose clause is the one in hand.
        string clause = Citation2023().IsMatch(clause2023) && IntrinsicCatalog.Paragraph(introduced, function) is not null
            ? OfEdition(EditionInfo.Of(introduced), introduced, function, clause2023) ?? clause2023
            : clause2023;
        return $"{clause}; FUNCTION {IntrinsicFunctionNames.NameOf(function)} begins in COBOL-{introduced} (targeting COBOL-{edition.Year})";
    }

    /// <summary>A 2023 argument-rule citation inside a clause: the function's clause, the subclause (<c>.2</c> general format, <c>.3</c> argument
    /// rules) and the rules written as <c>AR n</c>, <c>rule n</c> or <c>r n</c> (<c>AR1/AR3</c> for several), with an optional sub-item letter.</summary>
    [GeneratedRegex(@"§2023:15\.(?<clause>\d+)\.(?<sub>[23])(?<rules> (?:AR|rule |r)\s*\d+[a-z]*(?:/(?:AR)?\d+[a-z]*)*)?",
        RegexOptions.CultureInvariant)]
    private static partial Regex Citation2023();

    [GeneratedRegex(@"\d+", RegexOptions.CultureInvariant)]
    private static partial Regex RuleOrdinal();

    /// <summary>The clause <paramref name="clause2023"/> names, as ISO/IEC 1989:<paramref name="year"/> (2002 or 2014) numbers it when the program
    /// compiles at that edition, else null. Every §2023:15.n.2 / §2023:15.n.3 citation in the text is read: n names the function
    /// (<see cref="IntrinsicCatalog.FunctionAt"/>), the edition prints its general format as <c>15.m.1</c> and its arguments as <c>15.m.2</c>
    /// (<see cref="IntrinsicCatalog.Paragraph"/> numbers m), and an argument rule is the same rule under another ordinal where
    /// <see cref="Edition2002"/> or <see cref="Edition2014"/> say so; where the edition has no such rule the citation is the whole arguments
    /// subclause. A sub-item letter is dropped: 2002 prints a rule's sub-items as dashes. A function the edition lacks gives the clause
    /// with the edition gate's phrase (<see cref="NotInEdition"/>). A text with no such citation throws, so a rule written in a form this does
    /// not read fails the drift test at once instead of citing 2023 at 2002.</summary>
    private static string? OfEdition(EditionInfo edition, int year, IntrinsicFunction function, string clause2023)
    {
        var numbering = edition.Choose(Unnumbered, Unnumbered, y2002: Numbering2002, y2014: Numbering2014);
        if (numbering.Year != year) return null;   // the edition in force is another: its own argument of the Cite answers
        if (!Citation2023().IsMatch(clause2023)) throw new ArgumentException($"'{clause2023}' cites no §2023:15.n.2 or §2023:15.n.3 clause", nameof(clause2023));
        if (numbering == Numbering2002 && function == IntrinsicFunction.TestNumvalC) return OwnRuleOfTestNumvalC(clause2023);
        bool lacksAFunction = false;
        string clause = Citation2023().Replace(clause2023, m =>
        {
            var named = IntrinsicCatalog.FunctionAt(2023, int.Parse(m.Groups["clause"].Value, CultureInfo.InvariantCulture));
            if (named is not { } cited || IntrinsicCatalog.Paragraph(year, cited) is not { } number) { lacksAFunction = true; return m.Value; }
            string subclause = $"§{year}:15.{number}.{(m.Groups["sub"].Value == "2" ? 1 : 2)}";
            if (!m.Groups["rules"].Success) return subclause;
            var rules = RuleOrdinal().Matches(m.Groups["rules"].Value).Select(o => int.Parse(o.Value, CultureInfo.InvariantCulture))
                .Select(o => numbering.Counterparts.TryGetValue((cited, o), out var other) ? other : o)
                .Where(o => o is not null).Select(o => o!.Value).ToArray();
            return rules.Length == 0 ? subclause : $"{subclause} AR{string.Join("/AR", rules)}";
        });
        return lacksAFunction ? NotInEdition(edition, function, clause2023) : clause;
    }

    /// <summary>The 2023 rules of NUMVAL-C (§2023:15.68.3) that COBOL-2002 states for TEST-NUMVAL-C itself: AR1 the class of argument-1,
    /// AR2 the class of argument-2, AR5a locale-name-1, which are §2002:15.76.2 AR1, AR2 and AR3.</summary>
    private static readonly FrozenDictionary<int, int> TestNumvalC2002 = new Dictionary<int, int> { [1] = 1, [2] = 2, [5] = 3 }.ToFrozenDictionary();

    /// <summary>TEST-NUMVAL-C's argument rule at COBOL-2002. §2023:15.94.3 AR1 and §2014:15.87.2 AR1 import NUMVAL-C's argument rules, so
    /// a 2023 citation names the import and the imported rule; §2002:15.76.2 imports nothing and gives the function rules of its own, so
    /// the 2002 citation names those alone (<c>§2002:15.76.2 AR1/AR2</c>). A rule of NUMVAL-C it does not restate (the one currency
    /// string of the compilation unit) reaches the function through §2002:15.76.3 RV1a, "the argument rules for the NUMVAL-C
    /// function".</summary>
    private static string OwnRuleOfTestNumvalC(string clause2023)
    {
        var imported = Citation2023().Matches(clause2023)
            .Where(m => IntrinsicCatalog.FunctionAt(2023, int.Parse(m.Groups["clause"].Value, CultureInfo.InvariantCulture)) == IntrinsicFunction.NumvalC && m.Groups["sub"].Value == "3")
            .SelectMany(m => RuleOrdinal().Matches(m.Groups["rules"].Value)).Select(o => int.Parse(o.Value, CultureInfo.InvariantCulture)).ToArray();
        string own = $"§2002:15.{IntrinsicCatalog.Paragraph(2002, IntrinsicFunction.TestNumvalC)}";
        if (imported.Length == 0) return own + ".2";
        if (imported.All(TestNumvalC2002.ContainsKey)) return $"{own}.2 AR{string.Join("/AR", imported.Select(o => TestNumvalC2002[o]))}";
        var numvalC = imported.Select(o => Edition2002.TryGetValue((IntrinsicFunction.NumvalC, o), out var other) ? other : o).Where(o => o is not null);
        return $"{own}.3 RV1a → §2002:15.{IntrinsicCatalog.Paragraph(2002, IntrinsicFunction.NumvalC)}.2 AR{string.Join("/AR", numvalC)}";
    }

    /// <summary>The argument rules COBOL-2002 numbers differently from COBOL-2023 or lacks: (function, 2023's rule) to the
    /// ordinal in <c>§2002:15.n.2</c>, null where 2002 has no such rule. A rule absent here is the same rule under the same ordinal. Each pair
    /// was found by matching the 2023 rule's text against the 2002 clause's rules and read; <c>IntrinsicEditionClausesDriftTests</c> holds every
    /// ordinal to the rules the 2002 text prints.</summary>
    internal static readonly IReadOnlyDictionary<(IntrinsicFunction Function, int Rule), int?> Edition2002 = new Dictionary<(IntrinsicFunction, int), int?>
    {
        [(IntrinsicFunction.ExceptionFile, 1)] = null, [(IntrinsicFunction.ExceptionFileN, 1)] = null,   // 2023 added the optional file-connector argument
        [(IntrinsicFunction.HighestAlgebraic, 2)] = null, [(IntrinsicFunction.HighestAlgebraic, 3)] = null, [(IntrinsicFunction.LowestAlgebraic, 2)] = null, [(IntrinsicFunction.LowestAlgebraic, 3)] = null,
        [(IntrinsicFunction.Max, 3)] = null, [(IntrinsicFunction.Min, 3)] = null, [(IntrinsicFunction.NationalOf, 3)] = null,   // the zero-length literal rule is 2023's
        [(IntrinsicFunction.Numval, 2)] = null, [(IntrinsicFunction.Numval, 3)] = 2, [(IntrinsicFunction.Numval, 4)] = null, [(IntrinsicFunction.Numval, 5)] = 3,
        [(IntrinsicFunction.NumvalC, 3)] = 4, [(IntrinsicFunction.NumvalC, 4)] = 5, [(IntrinsicFunction.NumvalC, 5)] = 6, [(IntrinsicFunction.NumvalC, 6)] = 7, [(IntrinsicFunction.NumvalC, 7)] = null,
        [(IntrinsicFunction.NumvalF, 3)] = null, [(IntrinsicFunction.NumvalF, 4)] = 3, [(IntrinsicFunction.NumvalF, 5)] = null,
        [(IntrinsicFunction.OrdMax, 2)] = null, [(IntrinsicFunction.OrdMax, 3)] = 2, [(IntrinsicFunction.OrdMin, 2)] = null, [(IntrinsicFunction.OrdMin, 3)] = 2,
        [(IntrinsicFunction.StandardCompare, 4)] = null, [(IntrinsicFunction.StandardCompare, 5)] = 4, [(IntrinsicFunction.StandardCompare, 6)] = 5,
        [(IntrinsicFunction.TestNumvalC, 1)] = null,   // 2023 refers to NUMVAL-C's rules; 2002 states its own
    };

    /// <summary>The argument rules COBOL-2014 numbers differently from COBOL-2023 or lacks: as <see cref="Edition2002"/>, for <c>§2014:15.n.2</c>.</summary>
    internal static readonly IReadOnlyDictionary<(IntrinsicFunction Function, int Rule), int?> Edition2014 = new Dictionary<(IntrinsicFunction, int), int?>
    {
        [(IntrinsicFunction.ExceptionFile, 1)] = null, [(IntrinsicFunction.ExceptionFileN, 1)] = null,
        [(IntrinsicFunction.HighestAlgebraic, 2)] = 3, [(IntrinsicFunction.HighestAlgebraic, 3)] = 4, [(IntrinsicFunction.LowestAlgebraic, 2)] = 3, [(IntrinsicFunction.LowestAlgebraic, 3)] = 4,
        [(IntrinsicFunction.NumvalC, 3)] = 4, [(IntrinsicFunction.NumvalC, 4)] = 5, [(IntrinsicFunction.NumvalC, 5)] = 6, [(IntrinsicFunction.NumvalC, 6)] = 7, [(IntrinsicFunction.NumvalC, 7)] = 8,
        [(IntrinsicFunction.Trim, 2)] = null, [(IntrinsicFunction.Trim, 3)] = null,   // 2014's TRIM has no argument-2
    };

    /// <summary>How an edition numbers the argument rules of COBOL-2023: its year and the rules it numbers differently or lacks.</summary>
    private sealed record RuleNumbering(int Year, IReadOnlyDictionary<(IntrinsicFunction Function, int Rule), int?> Counterparts);

    private static readonly RuleNumbering Numbering2002 = new(2002, Edition2002), Numbering2014 = new(2014, Edition2014);

    /// <summary>COBOL-85, whose rules the 1989 module's paragraph numbers, and COBOL-2023, whose citation is the given one.</summary>
    private static readonly RuleNumbering Unnumbered = new(0, FrozenDictionary<(IntrinsicFunction Function, int Rule), int?>.Empty);

    /// <summary>⛔ A §2023:15 CITATION A MESSAGE SPELLS, AS THE EDITION IN FORCE PRINTS IT (kb/Work PB4950): the citation
    /// <paramref name="cite2023"/> (one, <c>§2023:15.19.3 AR3</c>; the legacy spellings <c>r3</c> and <c>rule 3</c> are read as the
    /// rule) as the standard of the program's edition numbers it, its standard named (<see cref="EditionInfo.Designated"/>).
    /// COBOL-2023 prints it unchanged; COBOL-2002 and COBOL-2014 the rule of the same function in their own text (an argument
    /// rule through <see cref="Edition2002"/> and <see cref="Edition2014"/>, a subclause or clause through
    /// <see cref="IntrinsicCitationConcordance"/>); COBOL-85 the function's paragraph of the 1989 module. A function or clause the
    /// edition lacks prints the 2023 citation and says which edition begins it (the construct gate's own phrase,
    /// <c>(targeting COBOL-2002)</c>), never a rule of an edition without it.</summary>
    public static string Rule(EditionInfo edition, string cite2023) => EditionInfo.Designated(BareRule(edition, cite2023));

    /// <summary><see cref="Rule"/> where the message names no standard beside the citation (one written bare, <c>(§2023:15.37.2)</c>, stays bare).</summary>
    public static string BareRule(EditionInfo edition, string cite2023) =>
        Cite2023().Match(cite2023) is { Success: true } m
            ? ForEdition(edition, m)
            : throw new ArgumentException($"'{cite2023}' is no §2023:15 citation", nameof(cite2023));

    /// <summary>One matched citation as <paramref name="edition"/> prints it. An argument rule (<c>15.n.3 ARk</c>) of COBOL-2002 and
    /// COBOL-2014 is <see cref="OfEdition"/>'s, the one table of verified ordinals; every other citation is its row of the concordance.</summary>
    private static string ForEdition(EditionInfo edition, Match m)
    {
        var row = RowOf(m);
        string key = CanonicalKey(m);
        bool argumentRule = m.Groups[2].Value == ".3" && key.Contains(" AR", StringComparison.Ordinal);
        string canonical = "§2023:" + key;
        string Of(int year, string? counterpart) => argumentRule && row.Function is { } function
            ? OfEdition(edition, year, function, canonical) ?? canonical
            : counterpart ?? Absent(edition, canonical, row);
        return edition.Cite(
            row.In1985 ?? (row.Function is { } f && IntrinsicCatalog.Paragraph1989(f) is { } paragraph
                ? $"§1989:A.2.{paragraph}.3"
                : Absent(edition, canonical, row)),
            canonical,
            Of(2002, row.In2002),
            Of(2014, row.In2014));
    }

    /// <summary>The row of a matched citation (a rule's own row is its clause's, <c>15.19.3</c>), or a loud failure naming the generator
    /// that writes the table: an unresolvable citation never prints a guess.</summary>
    private static IntrinsicCitationConcordance.Row RowOf(Match m)
    {
        string clause = $"15.{m.Groups[1].Value}{m.Groups[2].Value}";
        return IntrinsicCitationConcordance.IndexOf(clause) is >= 0 and var at
            ? IntrinsicCitationConcordance.Rows[at]
            : throw new InvalidOperationException(
                $"IntrinsicCitationConcordance has no row for '{m.Value}': run scripts/spec/gen_intrinsic_citation_concordance.py");
    }

    /// <summary>The text of a citation of a function or clause the edition does not have: the citation of the edition that begins it, and
    /// that edition.</summary>
    private static string Absent(EditionInfo edition, string cite2023, IntrinsicCitationConcordance.Row row)
    {
        if (row.Function is { } function) return NotInEdition(edition, function, cite2023);
        int begins = row.In2002 is not null ? 2002 : row.In2014 is not null ? 2014 : 2023;
        return $"{row.In2002 ?? row.In2014 ?? cite2023}; this clause begins in COBOL-{begins} (targeting COBOL-{edition.Year})";
    }

    /// <summary>The one reading of a §2023:15 citation: clause <c>15.n</c>, its subclauses, and an optional rule written <c>AR3</c>,
    /// <c>RV2</c>, <c>r1</c>, <c>rule 1</c> or <c>argument rule 1</c> (a trailing sub-item letter is read at its rule), several chained
    /// <c>AR1/AR3</c>. <c>scripts/spec/gen_intrinsic_citation_concordance.py</c> spells the same pattern.</summary>
    [GeneratedRegex(@"§2023:15\.(\d+)((?:\.\d+)*)(?: (AR|RV|r|rule|argument rule) ?(\d+)(?:[a-z]\d?)?((?:/(?:AR|RV)\d+)*))?(?!\w)(?!\.\d)",
        RegexOptions.CultureInvariant)]
    internal static partial Regex Cite2023();

    /// <summary>The canonical form of a matched citation, <c>15.19.3 AR3</c>: the rule's kind is taken from its subclause when
    /// written <c>r</c> or <c>rule</c> (a returned-value rule, <c>.4</c>, is <c>RV</c>).</summary>
    internal static string CanonicalKey(Match m)
    {
        string key = $"15.{m.Groups[1].Value}{m.Groups[2].Value}";
        if (!m.Groups[3].Success) return key;
        string kind = m.Groups[3].Value is "AR" or "RV" ? m.Groups[3].Value : m.Groups[2].Value == ".4" ? "RV" : "AR";
        return $"{key} {kind}{m.Groups[4].Value}{m.Groups[5].Value}";
    }

    /// <summary>The clause that states the TYPES of argument a function takes — §2023:15.3 at COBOL-2023, §2014:15.3 and §2002:15.2 at those
    /// editions, paragraph A.2.2 of the 1989 module at COBOL-85.</summary>
    public static string ArgumentTypes(EditionInfo edition) => edition.Cite("§1989:A.2.2", "§2023:15.3", "§2002:15.2", "§2014:15.3");

    /// <summary>The rule that states argument type 6, INTEGER — §2023:15.3 AR6, the fifth type of §2014:15.3 and §2002:15.2 (AR5); at COBOL-85
    /// the fourth type of paragraph A.2.2 ("An arithmetic expression which will always result in an integer value must be specified").</summary>
    public static string IntegerType(EditionInfo edition) => edition.Cite("§1989:A.2.2 AR4", "§2023:15.3 AR6", "§2002:15.2 AR5", "§2014:15.3 AR5");

    /// <summary>What <see cref="IntegerType"/> admits, as a message says it: from COBOL-2002 on "an integer data item or an
    /// always-integral arithmetic expression" (§2023:15.3 AR6, §2014:15.3 AR5 and §2002:15.2 AR5: "An arithmetic expression that will always
    /// result in an integer value or an integer data item shall be specified"); at COBOL-85 the expression alone (§1989:A.2.2 AR4: "An
    /// arithmetic expression which will always result in an integer value must be specified", which names no integer data item).</summary>
    public static string IntegerTypeAdmits(EditionInfo edition) => edition.Choose(
        "an arithmetic expression that always results in an integer value",
        "an integer data item or an always-integral arithmetic expression");

    /// <summary>Where a floating-point numeric data item is defined, as a message names it: §2023:14.6.8.3 at COBOL-2023, and at COBOL-2002 and
    /// COBOL-2014 the USAGE clause rule that defines the FLOAT-SHORT, FLOAT-LONG and FLOAT-EXTENDED usages; at COBOL-85 nowhere, because the
    /// USAGE clause's general format (§1985:VI.5.14.2) has no floating-point usage, so COMP-1 and COMP-2 are this implementation's extension there.</summary>
    public static string FloatingPointItem(EditionInfo edition) => edition.Cite(
        "USAGE COMP-1 or COMP-2, an extension at COBOL-85, whose USAGE clause (§1985:VI.5.14.2) has no floating-point usage",
        EditionInfo.Designated("§2023:14.6.8.3"),
        EditionInfo.Designated("§2002:13.16.58.3 GR12"), EditionInfo.Designated("§2014:13.18.60.3 GR12"));

    /// <summary>The rule that bars a numeric function from a position that needs an integer — §2023:8.4.3.2.3 SR11, §2014:8.4.2.2.2 SR11 and
    /// §2002:8.4.2.2.2 SR9; at COBOL-85 paragraph A.2.3 of the 1989 module ("A numeric function may not be referenced where an integer operand
    /// is required").</summary>
    public static string NumericFunctionAsInteger(EditionInfo edition) =>
        edition.Cite("§1989:A.2.3", "§2023:8.4.3.2.3 SR11", "§2002:8.4.2.2.2 SR9", "§2014:8.4.2.2.2 SR11");

    /// <summary>The rule that bars an integer function (all but the integer form of ABS) from a position that needs an unsigned integer —
    /// §2023:8.4.3.2.3 SR12, §2014:8.4.2.2.2 SR12 and §2002:8.4.2.2.2 SR10; the 1989 module (paragraph A.2.3) states no rule for
    /// an unsigned-integer position, and says so at COBOL-85.</summary>
    public static string IntegerFunctionAsUnsigned(EditionInfo edition) =>
        edition.Cite("§1989:A.2.3, which states no rule for a position that requires an unsigned integer", "§2023:8.4.3.2.3 SR12", "§2002:8.4.2.2.2 SR10", "§2014:8.4.2.2.2 SR12");
}
