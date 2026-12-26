// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

/// <summary>The syntax rules of the INITIALIZE statement (§2023:14.9.20.3).</summary>
internal sealed class InitializeRules(EditionContext edition)
{
    /// <summary>§2023:14.9.20.3 SR6 ("the same category shall not be repeated in a REPLACING phrase") AND §2023:5.2.6.4
    /// ("any single alternative shall be specified only once") — ONE check, because a category-name is a SET of
    /// category words and the two rules are the same ban at two scopes: SR6 across the phrase's items, §2023:5.2.6.4
    /// within one item's category-name. <paramref name="namedSoFar"/> is the caller's running union.</summary>
    public bool CheckInitializeCategoryUnique(InitializeCategorySet namedSoFar, InitializeCategory cat)
    {
        if (!namedSoFar.Contains(cat)) return true;
        edition.Error(DiagnosticCatalog.InitializeCategoryRepeated,
            $"INITIALIZE REPLACING repeats the category-name {InitializeCategories.Spelling(cat)} "
            + edition.Edition.Cite(
                "(§1985:VI.6.17.3 SR3 — \"The same category cannot be repeated in a REPLACING phrase\")",
                "(ISO §2023:14.9.20.3 SR6 — each category at most once in the phrase; §2023:5.2.6.4 — each alternative at "
                + "most once within one category-name)",
                "(ISO §2002:14.8.19.2 SR5 — each category at most once in the phrase; §2002:5.1.5.3 — each alternative at "
                + "most once within one category-name)",
                "(ISO §2014:14.9.19.2 SR5 — each category at most once in the phrase; §2014:5.2.5.3 — each alternative at "
                + "most once within one category-name)"));
        return false;
    }

    /// <summary>ISO §2023:14.9.20.2 + §2023:5.2.6.3 — the VALUE phrase's <c>{ ALL | category-name }</c> is a BRACE, and
    /// "one of the alternatives contained within the braces shall be explicitly specified or is implicitly
    /// selected": neither is implicitly selected here, so a bare <c>TO VALUE</c> is not conforming source: the clause
    /// carries no "note 2" that admits it. The binder recovers as ALL after this diagnostic, so one statement yields one message.</summary>
    public void CheckInitializeValueChoicePresent() =>
        edition.Error(DiagnosticCatalog.InitializeValueChoiceMissing,
            "INITIALIZE TO VALUE requires ALL or a category-name before VALUE ("
            // The VALUE phrase is COBOL-2002's: COBOL-85 names the edition that introduced it (P2.3a(a)).
            + edition.Edition.CiteFrom2002("ISO §2002:14.8.19.1 — the braced choice is mandatory, §2002:5.1.5.2",
                "ISO §2023:14.9.20.2 — the braced choice is mandatory, §2023:5.2.6.3",
                "ISO §2014:14.9.19.1 — the braced choice is mandatory, §2014:5.2.5.2")
            + ")");

    /// <summary>ISO §2023:14.9.20.3 SR3 — "for each DATA-POINTER, FUNCTION-POINTER, MESSAGE-TAG, OBJECT-REFERENCE, or
    /// PROGRAM-POINTER phrase specified as the category-name in the REPLACING phrase, identifier-2 shall be
    /// specified". literal-1 is what the rule excludes, because §2023:14.9.20.4 GR4 makes the implicit statement a SET
    /// for exactly those five categories and no SET format (§2023:14.9.39) admits a literal sending operand.</summary>
    public void CheckInitializeReplacingSetCategoryIdentifier(InitializeCategorySet cats, string literalText)
    {
        foreach (var cat in InitializeCategories.All)
            if (cats.Contains(cat) && InitializeCategories.IsSetForm(cat))
            {
                edition.Error(DiagnosticCatalog.InitializeReplacingPointerNeedsIdentifier,
                    $"INITIALIZE REPLACING {InitializeCategories.Spelling(cat)} DATA BY the literal {literalText}: "
                    + $"identifier-2 shall be specified ({edition.Edition.CiteRuleFrom2002("§2002:14.8.19.2 SR2", "§2023:14.9.20.3 SR3", y2014: "§2014:14.9.19.2 SR2")} — the implicit statement for this "
                    + $"category is a SET, {edition.Edition.CiteFrom2002("§2002:14.8.19.3 GR4", "§2023:14.9.20.4 GR4", y2014: "§2014:14.9.19.3 GR4")}, and no SET format admits a literal sending operand)");
                return;   // one message per REPLACING item, naming the first offending category
            }
    }

    /// <summary>ISO §2023:14.9.20.3 SR4 for the SET-form categories — "a SET statement with identifier-2 as the sending
    /// operand and an item of the specified category as the receiving operand shall be valid". §2023:14.9.39's pointer
    /// and object-reference formats admit only a sending operand of the receiver's own category, so category
    /// agreement is the necessary condition; an object-reference pair's §2023:9.3.8.2 class conformance is the OO
    /// lane's rule and is not re-stated here.</summary>
    public void CheckInitializeReplacingSetCategoryAgrees(
        InitializeCategory cat, InitializeCategory? senderCat, string senderText)
    {
        string spelled = InitializeCategories.Spelling(cat);
        edition.Error(DiagnosticCatalog.InitializeReplacingSetCategoryMismatch,
            $"INITIALIZE REPLACING {spelled} DATA BY {senderText}, which is "
            + (senderCat is { } sc ? $"an item of category {InitializeCategories.Spelling(sc)}" : "not a data item")
            + $": {edition.Edition.CiteRuleFrom2002("§2002:14.8.19.2 SR3", "§2023:14.9.20.3 SR4", y2014: "§2014:14.9.19.2 SR3")} requires that `SET <a {spelled} item> TO identifier-2` be valid, and "
            + $"{edition.Edition.CiteFrom2002("§2002:14.8.35", "§2023:14.9.39", y2014: "§2014:14.9.35")} admits only a sending operand of the receiver's own category");
    }

    /// <summary>ISO §2023:14.9.20.3 SR5 — "The data description entry for the data item referenced by identifier-1
    /// shall not contain a RENAMES clause" (a level-66 entry).
    /// <para>⛔ IT TAKES THE <b>RESOLVED</b> ITEM, not the candidate list a NAME
    /// lookup returns: a level-66 entry resolves perfectly well, so it never reaches the arm where the reference does NOT
    /// resolve. Asking the resolved item is also what makes the rule
    /// QUALIFICATION-correct: `INITIALIZE R66 IN REC-2` names one entry, and a name lookup that returns every
    /// same-named candidate answers about the wrong one as readily as the right one.</para>
    /// <para>⛔ AND IT ASKS THE ENTRY THE NAME DENOTES, NOT THE ONE WHOSE STORAGE IS USED. The
    /// non-THROUGH alias resolves to data-name-2's own place (§2023:13.18.45.4 GR1), whose <see cref="Place.Item"/> is
    /// data-name-2 — so `INITIALIZE GALIAS` over `66 GALIAS RENAMES SG` compiled and initialized SG, measured,
    /// while its THROUGH sibling was refused. <see cref="Place.DenotedItem"/> answers the level-66 entry for both
    /// forms; a reference-modified operand (whose DenotedItem is null — there is no declared item) is asked
    /// through its inner reference, as before.</para></summary>
    public bool CheckInitializeTargetRenames(string refText, Place place)
    {
        using var atOperand = edition.On(place);
        if (place.NamedItem.Renames is null) return true;   // the entry the name denotes, under any decoration (Place.NamedItem)
        edition.Error(DiagnosticCatalog.InitializeRenamesItem,
            $"INITIALIZE '{refText}' — the data description entry for identifier-1 shall not contain a RENAMES "
            + "clause (" + edition.Edition.CiteRuleByChain("§2023:14.9.20.3 SR5", y2002: "§2002:14.8.19.2 SR4", y2014: "§2014:14.9.19.2 SR4") + ")");
        return false;
    }
}
