// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>A program, function, class or interface that declares a word in its identification division, in the compilation group or in the
/// external repository: its <paramref name="ExternalizedName"/>, which says which unit it is (§2023:8.3.2.2: "when two or more source
/// elements identify something with the same externalized name, they refer to the same instance"), and how a diagnostic names it.</summary>
internal readonly record struct NamedUnit(string ExternalizedName, string Description);

/// <summary>What a REPOSITORY specifier names (<see cref="RepositoryNameRule.Select"/>): the unit's externalized name, null when it names none, and
/// the <paramref name="Others"/> that declare its word: beside a name, the different units D-R3 step 3 warns of; without one, the units
/// among which the word does not decide.</summary>
internal sealed record SpecifiedUnit(string? ExternalizedName, IReadOnlyList<NamedUnit> Others)
{
    /// <summary>Nothing answers the specifier.</summary>
    public static readonly SpecifiedUnit None = new(null, []);
}

/// <summary>
/// ⛔ DETERMINATION D-R3, WRITTEN ONCE (docs/conformance/3/D-R3.md; DESIGN-external-repository §8.3): which unit a REPOSITORY
/// specifier <c>{PROGRAM | FUNCTION | CLASS | INTERFACE} word [AS literal]</c> names, over the compilation group and the external
/// repository. The four kinds state one rule in one shape — "Literal-n, if specified, or …-name-1, if literal-n is not specified"
/// names a unit (§2023:12.3.8.3 SR14, SR10, SR6 and SR9; §2014:12.3.7.2 and §2002:12.2.7.2, the same rules) — so they take one
/// answer, an EXTERNALIZED name, by which the details are then taken (§2023:12.3.8.4 GR10 and GR11):
/// <list type="number">
/// <item>the literal, or the word when no literal is written, when a unit of the group or of the repository has that externalized name
/// (GR10 and GR11 with their NOTEs, GR2);</item>
/// <item>when none has it and the specifier writes no literal, the externalized name of the unit that DECLARES the word: a program
/// prototype or definition is one that the word is "the name of" (SR14), whatever its own AS phrase says. Units of one externalized
/// name are one unit (a prototype and its definition). When units of DIFFERENT externalized names declare the word, no rule says which
/// is meant, so none is taken and the specifier is refused (COBOL1508). Beside a literal the word names nothing;</item>
/// <item>when step 1 answered and a different unit of the kind declares the word, the answer stands and the compilation warns
/// (<see cref="ReportShadowed"/>), unless a literal picked one of the units that declare the word.</item>
/// </list>
/// A specifier that names the definition it is written in, or a containing one, is ignored (SR5, SR8, SR11, SR15) and is never asked.
/// A property has no second name: no format gives an accessor an AS phrase (§2023:11.7.2), so SR16 is step 1 alone.
/// <para>Each caller supplies its searches: <see cref="RepositoryResolver"/> for programs and functions, and
/// <see cref="NameTables.ExpansionNames.Specified"/> for classes and interfaces, the parameterized ones with the others.</para>
/// </summary>
internal static class RepositoryNameRule
{
    /// <summary>Steps 1 to 3 for the specifier of <paramref name="word"/> that writes the literal <paramref name="literal"/>, or none (null).
    /// <paramref name="exists"/> says whether a unit has an externalized name; <paramref name="declaring"/> lists the units that declare the
    /// word, those of the group first.</summary>
    public static SpecifiedUnit Select(string word, string? literal, Func<string, bool> exists, Func<IEnumerable<NamedUnit>> declaring)
    {
        string stated = literal ?? word;
        bool named = exists(stated);
        if (!named && literal is not null) return SpecifiedUnit.None;
        var units = declaring().DistinctBy(static u => u.ExternalizedName, ExternalizedNames.Comparer).ToList();
        if (!named) return units is [var only] ? new SpecifiedUnit(only.ExternalizedName, []) : new SpecifiedUnit(null, units);
        int selected = units.RemoveAll(u => ExternalizedNames.Same(u.ExternalizedName, stated));
        return new SpecifiedUnit(stated, literal is not null && selected > 0 ? [] : units);
    }

    /// <summary>Step 3's report, COBOL2969, at the edition's current position (the caller places it on the specifier), when the specifier of
    /// <paramref name="word"/> names <paramref name="unit"/> while others declare the word too.</summary>
    public static void ReportShadowed(RepositoryFamily family, string word, SpecifiedUnit unit, EditionContext edition)
    {
        if (unit.Others.Count == 0) return;
        string kind = RepositoryIndexCache.KindWord(family);
        bool one = unit.Others.Count == 1;
        string specifiers = Specifiers(family, word, unit);
        edition.Warning(DiagnosticCatalog.RepositoryWordNamesAnotherUnit,
            $"REPOSITORY {kind.ToUpperInvariant()} {word} names the {kind} externalized \"{unit.ExternalizedName}\" ({GeneralRule(family, edition.Edition)}: the externalized "
            + $"name is taken first), but {Descriptions(unit)} also {(one ? "has" : "have")} the name {word}: "
            + (specifiers.Length == 0 ? "" : $"{(one ? "it is" : "each is")} reachable only through a REPOSITORY entry {specifiers} ({SyntaxRule(family, edition.Edition)})")
            + Unselectable(unit, edition.Edition, specifiers.Length == 0 ? "" : ", except that "));
    }

    /// <summary>The refusal of a specifier that names no unit, at the edition's current position: COBOL1508 when units of different externalized
    /// names declare its word, else REPO-1, whose sentence says what the group lacks and what <paramref name="searched"/> says of the
    /// external repository. <paramref name="externalizedName"/> is the literal when <paramref name="byLiteral"/>, else the word.</summary>
    public static void ReportUnanswered(RepositoryFamily family, string word, string externalizedName, bool byLiteral, SpecifiedUnit unit,
        Func<string> searched, EditionContext edition)
    {
        string kind = RepositoryIndexCache.KindWord(family);
        if (unit.Others.Count > 0)
        {
            edition.Error(DiagnosticCatalog.RepositoryWordNamesSeveralUnits,
                $"REPOSITORY {kind.ToUpperInvariant()} {word} does not say which {kind} is meant: {Descriptions(unit)} have the name {word}, and no "
                + $"{kind} is externalized \"{word}\" ({SyntaxRule(family, edition.Edition)}; {edition.Edition.Quoted()}); "
                + $"write {Specifiers(family, word, unit)}{Unselectable(unit, edition.Edition, "; ")}");
            return;
        }
        string group = family is RepositoryFamily.Program or RepositoryFamily.Function
            ? $"no {kind} prototype of this compilation group and no {kind} definition specified before this paragraph"
            : $"no {kind} definition of this compilation group";
        edition.Error(DiagnosticCatalog.RepositorySpecifierUnanswered,
            $"REPOSITORY {kind.ToUpperInvariant()} {word}{(byLiteral ? $" AS \"{externalizedName}\"" : "")} names no {kind}: {group} is "
            + $"externalized \"{externalizedName}\"{(byLiteral ? "" : $" or has the name {word}")}, and no information exists for it in the "
            + $"external repository ({searched()}) — {SyntaxRule(family, edition.Edition)}");
    }

    private static string Descriptions(SpecifiedUnit unit) => string.Join(" and ", unit.Others.Select(static u => u.Description));

    /// <summary>The specifiers that select each of the others: none for a class externalized as the zero-length name (§2023:11.3.3 SR1), which
    /// a specifier's literal cannot be (<see cref="Unselectable"/>).</summary>
    private static string Specifiers(RepositoryFamily family, string word, SpecifiedUnit unit) => string.Join(" or ",
        unit.Others.Where(static u => u.ExternalizedName.Length > 0).Select(u => $"{RepositoryIndexCache.KindWord(family).ToUpperInvariant()} {word} AS \"{u.ExternalizedName}\""));

    /// <summary>What a report says, after <paramref name="lead"/>, when one of the others is externalized as the zero-length name; else nothing.</summary>
    private static string Unselectable(SpecifiedUnit unit, EditionInfo edition, string lead) =>
        unit.Others.Any(static u => u.ExternalizedName.Length == 0)
            ? $"{lead}no REPOSITORY entry selects the one externalized \"\", since the literal of an entry shall not be zero-length ("
                + $"{edition.CiteRuleFrom2002("§2002:8.3.1.2.1.2 SR1", "§2023:12.3.8.3 SR2", y2014: "§2014:12.3.7.2 SR2")})"
            : "";

    /// <summary>The syntax rule that says what a specifier of <paramref name="family"/> names.</summary>
    private static string SyntaxRule(RepositoryFamily family, EditionInfo edition) => family switch
    {
        RepositoryFamily.Program => edition.CiteRuleFrom2002("§2002:12.2.7.2 SR14", "§2023:12.3.8.3 SR14", y2014: "§2014:12.3.7.2 SR14"),
        RepositoryFamily.Function => edition.CiteRuleFrom2002("§2002:12.2.7.2 SR10", "§2023:12.3.8.3 SR10", y2014: "§2014:12.3.7.2 SR10"),
        RepositoryFamily.Class => edition.CiteRuleFrom2002("§2002:12.2.7.2 SR6", "§2023:12.3.8.3 SR6", y2014: "§2014:12.3.7.2 SR6"),
        RepositoryFamily.Interface => edition.CiteRuleFrom2002("§2002:12.2.7.2 SR9", "§2023:12.3.8.3 SR9", y2014: "§2014:12.3.7.2 SR9"),
        _ => throw new ArgumentOutOfRangeException(nameof(family), family, "no specifier without EXPANDS names one"),
    };

    /// <summary>The general rule that says which unit's details a specifier of <paramref name="family"/> takes.</summary>
    private static string GeneralRule(RepositoryFamily family, EditionInfo edition) => family switch
    {
        RepositoryFamily.Program => edition.CiteRuleFrom2002("§2002:12.2.7.3 GR10", "§2023:12.3.8.4 GR10", y2014: "§2014:12.3.7.3 GR10"),
        RepositoryFamily.Function => edition.CiteRuleFrom2002("§2002:12.2.7.3 GR11", "§2023:12.3.8.4 GR11", y2014: "§2014:12.3.7.3 GR11"),
        RepositoryFamily.Class => edition.CiteRuleFrom2002("§2002:12.2.7.3 GR6", "§2023:12.3.8.4 GR6", y2014: "§2014:12.3.7.3 GR6"),
        RepositoryFamily.Interface => edition.CiteRuleFrom2002("§2002:12.2.7.3 GR9", "§2023:12.3.8.4 GR9", y2014: "§2014:12.3.7.3 GR9"),
        _ => throw new ArgumentOutOfRangeException(nameof(family), family, "no specifier without EXPANDS names one"),
    };
}
