// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ DETERMINATION D-R3, WRITTEN ONCE (docs/conformance/3/D-R3.md; DESIGN-external-repository §8.3): which unit a REPOSITORY
/// specifier <c>{PROGRAM | FUNCTION | CLASS | INTERFACE} word [AS literal]</c> names, over the compilation group and the external
/// repository. The four kinds state one rule in one shape — "Literal-n, if specified, or …-name-1, if literal-n is not specified"
/// names a unit (§2023:12.3.8.3 SR14, SR10, SR6 and SR9; §2014:12.3.7.2 and §2002:12.2.7.2, the same rules) — so they take one
/// answer:
/// <list type="number">
/// <item>the unit whose EXTERNALIZED name is the literal, or the word when no literal is written (§2023:12.3.8.4 GR10 and GR11 with
/// their NOTEs, GR2), in the group and then in the repository;</item>
/// <item>when none has it and the specifier writes no literal, the unit that DECLARES the word: a program prototype or definition
/// is one that the word is "the name of" (SR14), whatever its own AS phrase says. Beside a literal the word names nothing;</item>
/// <item>when step 1 answered and a different unit of the kind declares the word, the answer stands and the compilation warns
/// (<see cref="ReportShadowed"/>).</item>
/// </list>
/// A specifier that names the definition it is written in, or a containing one, is ignored (SR5, SR8, SR11, SR15) and is never asked.
/// A property has no second name: no format gives an accessor an AS phrase (§2023:11.7.2), so SR16 is step 1 alone.
/// <para>Each caller supplies its searches: <see cref="RepositoryResolver"/> for programs and functions, the class and interface
/// table (<see cref="NameTables.ObjectClassNames"/>) and the parameterized definitions (<see cref="Oo.OoExpansion"/>) for the rest.</para>
/// </summary>
internal static class RepositoryNameRule
{
    /// <summary>Steps 1 and 2: the answer of <paramref name="byExternalizedName"/>, else, for a specifier without a literal
    /// (<paramref name="byLiteral"/> false), that of <paramref name="byWord"/>.</summary>
    public static T? Answer<T>(bool byLiteral, Func<T?> byExternalizedName, Func<T?> byWord) where T : class =>
        byExternalizedName() ?? (byLiteral ? null : byWord());

    /// <summary>Step 3's report, COBOL2969, at the edition's current position (the caller places it on the specifier): the specifier of
    /// <paramref name="word"/> names the unit externalized <paramref name="selected"/>, and <paramref name="other"/>, externalized
    /// <paramref name="otherExternalized"/>, declares the word too.</summary>
    public static void ReportShadowed(RepositoryFamily family, string word, string selected, string other, string otherExternalized, EditionContext edition)
    {
        string kind = RepositoryIndexCache.KindWord(family);
        string keyword = kind.ToUpperInvariant();
        edition.Warning(DiagnosticCatalog.RepositoryWordNamesAnotherUnit,
            $"REPOSITORY {keyword} {word} names the {kind} externalized \"{selected}\" ({GeneralRule(family, edition.Edition)}: the externalized "
            + $"name is taken first), but {other} also has the name {word}: it is reachable only through a REPOSITORY entry "
            + $"{keyword} {word} AS \"{otherExternalized}\" ({SyntaxRule(family, edition.Edition)})");
    }

    /// <summary>REPO-1's sentence for a specifier nothing answers: what the group lacks, and what <paramref name="searched"/> says of the
    /// external repository. <paramref name="externalizedName"/> is the literal when <paramref name="byLiteral"/>, else the word.</summary>
    public static string Unanswered(RepositoryFamily family, string word, string externalizedName, bool byLiteral, string searched, EditionInfo edition)
    {
        string kind = RepositoryIndexCache.KindWord(family);
        string group = family is RepositoryFamily.Program or RepositoryFamily.Function
            ? $"no {kind} prototype of this compilation group and no {kind} definition specified before this paragraph"
            : $"no {kind} definition of this compilation group";
        return $"REPOSITORY {kind.ToUpperInvariant()} {word}{(byLiteral ? $" AS \"{externalizedName}\"" : "")} names no {kind}: {group} is "
            + $"externalized \"{externalizedName}\"{(byLiteral ? "" : $" or has the name {word}")}, and no information exists for it in the "
            + $"external repository ({searched}) — {SyntaxRule(family, edition)}";
    }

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
