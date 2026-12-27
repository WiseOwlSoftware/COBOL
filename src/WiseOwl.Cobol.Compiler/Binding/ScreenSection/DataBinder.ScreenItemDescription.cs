// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.ScreenSection;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The description of an elementary screen item, read through the readers every data description entry uses: the PICTURE clause and
/// its EDITING and LOCALE phrases, USAGE, SIGN, BLANK WHEN ZERO and the VALUE literal (ISO §2023:13.17.2 format 2). A screen item has
/// no rule of its own for any of them, so none is written here a second time.
/// </summary>
public sealed partial class DataBinder
{
    /// <summary>The screen records this element declares (<see cref="ScreenSectionBinder"/>).</summary>
    internal ScreenSectionBinder ScreenSection => field ??= new(this, State.Screens);

    /// <summary>Bind the SCREEN SECTION (ISO §2023:13.9; §2002:13.8): its entries become the unit's screen records
    /// (<see cref="ScreenSectionBinder"/>). At an edition without screen handling the section's gate is the one report (screen-section-2002,
    /// VersionConformancePass): no entry is bound there and only the screen-names are declared (§2023:8.3.2.2), on the refusal ledger, so a
    /// reference to one is that report's consequence and no §2023:8.4.2.1 undefined report of its own.</summary>
    private void BindScreenSection(Core.ScreenSectionContext scr)
    {
        if (Edition.GateRefuses(Constructs.ScreenSection2002)) DeclareRefusedScreenSection(scr);
        else
        {
            List<string> screenNames = [];
            List<Core.ScreenDescriptionEntryContext> refusedEntries = [];
            ScreenSection.BindSection(scr, screenNames, refusedEntries);
            foreach (var sn in Symbols.DataNames.DeclareScreenNames(null, screenNames)) Words.DeclareUserWord(sn, UserWordKind.ScreenName);
            foreach (var entry in State.ScreenEntries.All)
                if (entry.Model.Name is { } name && entry.Syntax.dataName() is { } word)
                    Symbols.Entries.Enter(NameClass.ScreenName, name, NameKeys.PositionOf(word.Start), entry.Model, CobolWordRule.WrittenSpelling(word, name));
            foreach (var refused in refusedEntries)
                if (refused.dataName()?.cobolWord()?.GetText() is { } refusedName) DeclareRefusedScreenNames(refused, [refusedName]);
        }
        // A constant entry among the screen entries (§2023:13.9.2) is a constant of this source element
        // like any other (§2023:13.10), bound as the report section binds its own (BindReportSectionEntries).
        foreach (var constant in scr.constantEntry())
        {
            using var _ = Edition.At(constant);
            Constants.BindConstantEntry(constant, constant.levelNumber(), constant.dataName(), constant.constantEntryBody());
        }
    }

    /// <summary>The usage a USAGE clause of a screen description entry names, its optional phrases screened as a data description
    /// entry's are.</summary>
    internal (Usage Usage, string Keyword) ScreenUsageOf(Core.UsageClauseContext usage, string where)
    {
        string keyword = UsageClauseRules.UsageKeyword(usage);
        var resolved = UsageKeywords.ParseUsage(keyword, Edition, where);
        UsageClauses.ScreenUsagePhrases(usage, resolved, keyword, where);
        return (resolved, keyword);
    }

    /// <summary>The SIGN clause as written.</summary>
    internal static SignSpec ScreenSignOf(Core.SignClauseContext sign) => EntryClauseReader.SignSpecOf(sign);

    /// <summary>Whether the PICTURE clause writes the LOCALE phrase (§2023:13.17.3 SR9 asks).</summary>
    internal bool ScreenPictureHasLocale(Core.PictureClauseContext picture, string where) => PictureClauses.PictureLocaleOf(picture, where) is not null;

    /// <summary>A SCREEN SECTION that was refused where it stands, by the edition's gate (screen-section-2002) or in a method
    /// definition (§2023:13.9.3 SR1, COBOL1519): no entry of it is bound, and its screen-names are declared on the refusal
    /// ledger (§2023:8.3.2.2), so a reference to one is that report's consequence and draws no report of its own.</summary>
    internal void DeclareRefusedScreenSection(Core.ScreenSectionContext section)
    {
        List<string> names = [];
        foreach (var entry in section.screenDescriptionEntry())
            if (entry.dataName()?.cobolWord()?.GetText() is { } name) names.Add(name);
        DeclareRefusedScreenNames(section, names);
    }

    /// <summary>Declare the screen-names of a refused declaration (a section, or one entry refused by its level-number,
    /// §2023:13.18.33.3 SR6) on the refusal ledger: the report of the declaration is the one diagnostic, and a statement or a
    /// condition that references one of the names reports nothing more.</summary>
    internal void DeclareRefusedScreenNames(Antlr4.Runtime.ParserRuleContext refused, IEnumerable<string> names)
    {
        Edition.NoteEntryRefusalReported(refused);
        foreach (var name in Symbols.DataNames.DeclareScreenNames(refused, names)) Words.DeclareUserWord(name, UserWordKind.ScreenName);
    }

    /// <summary>The literal operands of a VALUE clause as written, or null when the clause is not a list of literals.</summary>
    internal List<string>? ScreenValueLiterals(Core.ValueClauseContext value, string where) => ValueClauses.ExtractValueOperandList(value, where);

    /// <summary>The word of a VALUE operand written as one bare word (a constant-name), or null.</summary>
    internal WrittenReference? ScreenValueWord(Core.ValueClauseOperandContext operand) => ValueOperandReader.BareValueOperandWord(operand);

    /// <summary>The PICTURE of an elementary screen item: the written one, analyzed under the item's usage, sign, editing and locale,
    /// or the one its VALUE literal implies (§2023:13.17.3 SR10, by the classifier of §2023:13.16.3 SR9); null when it has neither.</summary>
    internal PicInfo? ScreenItemPicture(Core.PictureClauseContext? picture, Usage usage, bool explicitUsage, SignSpec? ownSign,
        SignSpec? inheritedSign, bool blankWhenZero, string? valueRaw, string where)
    {
        PicInfo? pic = null;
        string? written = null;
        if (picture?.PIC_STRING() is { } text)
        {
            bool pictureRefused = false;
            string picText = written = Symbols.Constants.UnitHasConstants
                ? IntegerOperands.ExpandPicConstants(text.Symbol, where, out pictureRefused) : text.GetText();
            if (pictureRefused) return PicInfo.Recovery();
            pic = PictureAnalyzer.Analyze(picText, usage, Edition, where, ownSign, currencies: State.Configuration.CurrencySigns,
                blankWhenZero: blankWhenZero, explicitUsage: explicitUsage, editing: PictureClauses.BuildEditingSpecs(picture, where),
                localeFormat2: PictureClauses.PictureLocaleOf(picture, where), decimalPointIsComma: State.Configuration.DecimalPointIsComma);
        }
        else if (valueRaw is not null && Sr9ImpliedFor(valueRaw, usage) is { } implied)
            pic = PictureAnalyzer.Analyze(implied.Text, usage, Edition, where, ownSign, currencies: State.Configuration.CurrencySigns,
                explicitUsage: explicitUsage, decimalPointIsComma: State.Configuration.DecimalPointIsComma);
        // §2023:13.18.52.3 SR1 and SR2, the one test of the data and the report group description entry: "a numeric data or screen
        // description entry whose picture character-string contains the symbol 'S'", of usage display or national. The clause
        // and the PICTURE contradict each other, so the description is a refused one. Beside the LOCALE phrase of the PICTURE
        // the clause is refused by the entry's own rule (§2023:13.17.3 SR9, ScreenSectionBinder), and that is the one report.
        if (ownSign is not null && pic is not { LocaleEdit: not null }
            && ClauseSubjectRules.SignClauseElementaryDefect(where, pic, written, "screen description entry", Edition.Edition, reportGroup: false) is { } defect)
        {
            Edition.Error(defect);
            return PicInfo.Recovery(pic!.Length);
        }
        return pic is not null && ownSign is null && inheritedSign is { } inherited ? DescriptionInheritance.WithInheritedSign(pic, inherited) : pic;
    }
}
