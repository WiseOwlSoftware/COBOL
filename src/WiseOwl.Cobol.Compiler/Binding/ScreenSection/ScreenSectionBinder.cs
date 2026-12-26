// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Compiler.Binding.ScreenSection;

using Core = CobolParserCore;

/// <summary>
/// The data phase of the SCREEN SECTION (ISO §2023:13.9, §2023:13.17; docs/rearchitecture/DESIGN-screen-facility.md sections 2.2 to
/// 2.6 and 3.2): the entry tree of each screen record, the syntax rules that need no data reference, the clause hierarchy
/// (§2023:13.17.4 GR1) resolved into each entry's <see cref="ScreenFieldSpec"/>, and each elementary item's PICTURE through the one
/// picture analysis. The operands that are data references (LINE, COLUMN, the colors, FROM, TO, USING) and the transfers are bound by
/// <see cref="ScreenTransferBinder"/> in the procedure phase, where every data item of the element is known.
/// Each diagnostic cites the rule of the edition in force: 2002 numbers the entry §2002:13.15 and its clauses §2002:13.16.n, 2014 and
/// 2023 §13.17 and §13.18.n, and 2002 and 2014 number the syntax rules of a clause .2 where 2023 numbers them .3.
/// </summary>
internal sealed class ScreenSectionBinder(DataBinder host, ScreenScope scope)
{
    private EditionContext Edition => host.Edition;

    /// <summary>The rule of the edition in force, of the three texts that have the module.</summary>
    private string Rule(string y2002, string y2014, string y2023) => Edition.Edition.CiteRuleFrom2002(y2002, y2023, y2014);

    /// <summary>A syntax rule of the entry: the same number in §2002:13.15.2, §2014:13.17.2 and §2023:13.17.3.</summary>
    private string EntryRule(int rule) => Rule($"§2002:13.15.2 SR{rule}", $"§2014:13.17.2 SR{rule}", $"§2023:13.17.3 SR{rule}");

    /// <summary>The general format of the entry.</summary>
    private string EntryFormat => Rule("§2002:13.15.1", "§2014:13.17.1", "§2023:13.17.2");

    /// <summary>The clauses one entry writes, each once.</summary>
    private sealed class Written
    {
        public required Core.ScreenDescriptionEntryContext Syntax;
        public int Level;
        public string? Name;
        public int Parent = -1;
        public bool IsGroup;
        public readonly Dictionary<int, ParserRuleContext> Clauses = [];
        public T? Clause<T>(int rule) where T : ParserRuleContext => Clauses.TryGetValue(rule, out var c) ? (T)c : null;
        public bool Has(int rule) => Clauses.ContainsKey(rule);
        public string Display => Name ?? "FILLER";
    }

    /// <summary>The level-number of an entry the section binds. A level-number outside 1 through 49 is refused by the level-number
    /// clause (§2023:13.18.33.3 SR6, COBOL1746), and that is the one report of the entry: it has no place in the hierarchy and is
    /// not bound (null).</summary>
    private static int? BoundLevelOf(Core.ScreenDescriptionEntryContext entry) =>
        entry.levelNumber().Value() is { } level and >= 1 and <= 49 ? level : null;

    /// <summary>Bind every screen record of the section, list the screen-names in source order, and list the entries the
    /// level-number clause refuses, whose names the caller declares on the refusal ledger.</summary>
    public void BindSection(Core.ScreenSectionContext section, ICollection<string> screenNames,
        ICollection<Core.ScreenDescriptionEntryContext> refusedEntries)
    {
        var entries = section.screenDescriptionEntry();
        foreach (var entry in entries)
            if (BoundLevelOf(entry) is null) refusedEntries.Add(entry);
        for (int i = 0; i < entries.Length;)
        {
            int j = i + 1;
            while (j < entries.Length && entries[j].levelNumber().Value() != 1) j++;
            BindRecord(entries.AsSpan(i, j - i), scope.Declared.Count);
            i = j;
        }
        foreach (var entry in host.State.ScreenEntries.All)
            if (entry.Model.Name is { } name) screenNames.Add(name);
    }

    private void BindRecord(ReadOnlySpan<Core.ScreenDescriptionEntryContext> entries, int ordinal)
    {
        // The errors of the record's entries, counted from here; an entry that is not bound is refused by its level-number.
        int errorsBefore = Edition.ErrorsRecorded;
        bool refused = false;
        // The entry tree: an entry is subordinate to the nearest earlier entry of a lower level-number, and is a group when
        // the next entry is subordinate to it (§2023:13.17.3 SR4, SR6).
        var written = new List<Written>(entries.Length);
        foreach (var syntax in entries)
        {
            // The entry before a refused one stays what it was written as: an elementary item when it has a clause of one, else
            // the group its subordinate would make it.
            if (BoundLevelOf(syntax) is not { } level)
            {
                refused = true;
                if (written.Count > 0 && !ElementaryOnly.Any(written[^1].Has)) written[^1].IsGroup = true;
                continue;
            }
            var w = new Written { Syntax = syntax, Level = level, Name = syntax.dataName().NameOrNull() };
            for (int p = written.Count - 1; p >= 0; p = written[p].Parent)
                if (written[p].Level < w.Level) { w.Parent = p; break; }
            if (written.Count > 0 && w.Parent == written.Count - 1) written[^1].IsGroup = true;
            ReadClauses(w);
            written.Add(w);
        }

        if (written.Count == 0) return;
        var first = written[0];
        bool global = first.Has(Core.RULE_globalClause) && first.Level == 1 && first.Name is not null;
        var record = new ScreenModel { Name = first.Name, Ordinal = ordinal, IsGlobal = global };
        int firstElementary = written.FindIndex(w => !w.IsGroup);
        for (int i = 0; i < written.Count; i++)
        {
            var w = written[i];
            using var at = Edition.At(w.Syntax);
            ScreenEntryRules(written, i);
            var entry = w.IsGroup ? BindGroup(record, written, i) : BindElementary(record, written, i, i == firstElementary);
            record.Items.Add(entry.Model);
            host.State.ScreenEntries.Add(entry);
        }
        // A record with a refused entry has no layout the program wrote: what it lacks or recovers with (one occurrence for a refused
        // OCCURS clause, no size for a refused PICTURE) decides its positions, so a statement on it is asked nothing about them. An integer that
        // IntegerOperandPass refused before the bind notes the record where it is read (Finish, Operand).
        if (refused || Edition.ErrorsRecorded != errorsBefore) Edition.NoteEntryRefusalReported(record);
        scope.Add(record);
    }

    /// <summary>Read the clauses of one entry; a clause written twice is reported once (the general format has each clause once).</summary>
    private void ReadClauses(Written w)
    {
        foreach (var clause in w.Syntax.screenDescriptionBody()?.screenClause() ?? [])
        {
            if (clause.GetChild(0) is not ParserRuleContext inner) continue;
            if (w.Clauses.TryAdd(inner.RuleIndex, inner)) continue;
            using var at = Edition.At(inner);
            Edition.Error(DiagnosticCatalog.ScreenClauseRepeated, $"screen description entry '{w.Display}': the "
                + $"{ClauseName(inner.RuleIndex)} clause is written more than once; the general format has it once ({EntryFormat})");
        }
    }

    private static string ClauseName(int rule) => rule switch
    {
        Core.RULE_screenLineClause => "LINE", Core.RULE_screenColumnClause => "COLUMN", Core.RULE_screenBlankClause => "BLANK",
        Core.RULE_screenEraseClause => "ERASE", Core.RULE_screenBellClause => "BELL", Core.RULE_screenBlinkClause => "BLINK",
        Core.RULE_screenHighlightClause => "HIGHLIGHT", Core.RULE_screenLowlightClause => "LOWLIGHT",
        Core.RULE_screenReverseVideoClause => "REVERSE-VIDEO", Core.RULE_screenUnderlineClause => "UNDERLINE",
        Core.RULE_screenForegroundColorClause => "FOREGROUND-COLOR", Core.RULE_screenBackgroundColorClause => "BACKGROUND-COLOR",
        Core.RULE_screenAutoClause => "AUTO", Core.RULE_screenSecureClause => "SECURE", Core.RULE_screenFullClause => "FULL",
        Core.RULE_screenRequiredClause => "REQUIRED", Core.RULE_pictureClause => "PICTURE", Core.RULE_screenFromClause => "FROM",
        Core.RULE_screenToClause => "TO", Core.RULE_screenUsingClause => "USING", Core.RULE_valueClause => "VALUE",
        Core.RULE_blankWhenZeroClause => "BLANK WHEN ZERO", Core.RULE_justifiedClause => "JUSTIFIED", Core.RULE_signClause => "SIGN",
        Core.RULE_occursClause => "OCCURS", Core.RULE_usageClause => "USAGE", Core.RULE_globalClause => "GLOBAL",
        _ => Core.ruleNames[rule],
    };

    /// <summary>The clauses format 1 (a group) does not have (§2023:13.17.2). BLANK is here for its LINE form alone.</summary>
    private static readonly int[] ElementaryOnly =
    [
        Core.RULE_screenEraseClause, Core.RULE_pictureClause, Core.RULE_screenFromClause, Core.RULE_screenToClause,
        Core.RULE_screenUsingClause, Core.RULE_valueClause, Core.RULE_blankWhenZeroClause, Core.RULE_justifiedClause,
    ];

    /// <summary>The rules of the entry that read its own clauses and its place in the record.</summary>
    private void ScreenEntryRules(List<Written> written, int index)
    {
        var w = written[index];
        string where = $"screen description entry '{w.Display}'";
        // The place of the level-number in the hierarchy is the rule of every level-number hierarchy (COBOL2771; the set of
        // level-numbers the section admits is LevelNumberPass's, §2023:13.18.33.3 SR6). "Since records are the most inclusive data
        // items, level-numbers for records start at 1", and "all items that are immediately subordinate to a given group item
        // shall be described using numerically equal level-numbers" (§2023:8.5.1.3.2).
        if (index == 0 && w.Level != 1)
            Edition.Error(DiagnosticCatalog.LevelNumberHierarchy, $"{where}: level-number {w.Level} opens no screen record; level-numbers "
                + $"for records start at 1 ({Rule("§2002:8.5.1.2.1", "§2014:8.5.1.2.1", "§2023:8.5.1.3.2")}), so a level-number 2 through 49 "
                + "entry shall follow an entry it can be subordinate to");
        else if (w.Parent >= 0)
            host.EntryLevels.ScreenImmediateMemberLevel(written.Find(other => other.Parent == w.Parent)!.Level, w.Level, where,
                $"the group screen item '{written[w.Parent].Display}'");
        // §2023:13.17.3 SR2.
        if (w.Clause<Core.GlobalClauseContext>(Core.RULE_globalClause) is { } global && (w.Level != 1 || w.Name is null))
        {
            using var at = Edition.At(global);
            Edition.Error(DiagnosticCatalog.ScreenGlobalPlacement, $"{where}: the GLOBAL clause is written on "
                + (w.Level != 1 ? $"a level {w.Level} entry" : "an entry without a screen-name")
                + $"; it belongs to a level 1 entry with a screen-name ({EntryRule(2)})");
        }
        // HIGHLIGHT and LOWLIGHT are alternatives of one position of the format.
        if (w.Has(Core.RULE_screenHighlightClause) && w.Clause<ParserRuleContext>(Core.RULE_screenLowlightClause) is { } low)
        {
            using var at = Edition.At(low);
            Edition.Error(DiagnosticCatalog.ScreenClauseRepeated, $"{where}: the HIGHLIGHT clause and the LOWLIGHT clause are both "
                + $"written; the general format has one of the two ({EntryFormat})");
        }
        // §2023:13.17.3 SR8.
        if (w.Has(Core.RULE_screenFullClause) && w.Clause<ParserRuleContext>(Core.RULE_justifiedClause) is { } justified)
        {
            using var at = Edition.At(justified);
            Edition.Error(DiagnosticCatalog.ScreenFullJustified, $"{where}: the FULL clause and the JUSTIFIED clause are both written "
                + $"({EntryRule(8)})");
        }
        // §2023:13.17.3 SR9.
        if (w.Clause<Core.PictureClauseContext>(Core.RULE_pictureClause) is { } picture && w.Clause<ParserRuleContext>(Core.RULE_signClause) is { } sign
            && host.ScreenPictureHasLocale(picture, where))
        {
            using var at = Edition.At(sign);
            Edition.Error(DiagnosticCatalog.ScreenLocaleSign, $"{where}: the SIGN clause is written beside the LOCALE phrase of the "
                + $"PICTURE clause ({EntryRule(9)})");
        }
        // Format 1 has no clause of the list, and of BLANK only BLANK SCREEN.
        if (w.IsGroup)
        {
            foreach (int rule in ElementaryOnly)
                if (w.Clause<ParserRuleContext>(rule) is { } clause) GroupClause(w, clause, ClauseName(rule));
            if (w.Clause<Core.ScreenBlankClauseContext>(Core.RULE_screenBlankClause) is { } blank && blank.LINE() is not null)
                GroupClause(w, blank, "BLANK LINE");
        }
        // The source and destination are one of three alternatives: FROM and/or TO, USING, VALUE.
        else
        {
            int choices = (w.Has(Core.RULE_screenFromClause) || w.Has(Core.RULE_screenToClause) ? 1 : 0)
                + (w.Has(Core.RULE_screenUsingClause) ? 1 : 0) + (w.Has(Core.RULE_valueClause) ? 1 : 0);
            if (choices > 1)
                Edition.Error(DiagnosticCatalog.ScreenSourceChoice, $"{where}: the entry writes more than one of FROM and TO, USING, "
                    + $"and VALUE; format 2 has them as alternatives ({EntryFormat})");
        }
        ScreenOccursRules(w, where);
    }

    private void GroupClause(Written w, ParserRuleContext clause, string name)
    {
        using var at = Edition.At(clause);
        Edition.Error(DiagnosticCatalog.ScreenClauseOnGroup, $"screen description entry '{w.Display}' is a group screen item and "
            + $"writes the {name} clause, which only an elementary screen item has ({EntryFormat}, format 1)");
    }

    /// <summary>§2023:13.18.38.3 SR11, SR14 and SR15 (2002: SR10, SR13, SR14), which read the entry's own clauses.</summary>
    private void ScreenOccursRules(Written w, string where)
    {
        if (w.Clause<Core.OccursClauseContext>(Core.RULE_occursClause) is not { } occurs) return;
        using var at = Edition.At(occurs);
        if (!IsOccursFormat1(occurs))
            Edition.Error(DiagnosticCatalog.ScreenOccursFormat, $"{where}: the OCCURS clause of a screen description entry is "
                + $"'OCCURS integer TIMES' alone, format 1 without any optional phrase ("
                + Rule("§2002:13.16.36.2 SR10", "§2014:13.18.38.2 SR11", "§2023:13.18.38.3 SR11") + ")");
        var line = PositionOf(w.Clause<Core.ScreenLineClauseContext>(Core.RULE_screenLineClause));
        var column = PositionOf(w.Clause<Core.ScreenColumnClauseContext>(Core.RULE_screenColumnClause));
        bool Relative(ScreenPositionKind kind) => kind is ScreenPositionKind.Plus or ScreenPositionKind.Minus;
        if (column == ScreenPositionKind.Absolute && !Relative(line))
            Edition.Error(DiagnosticCatalog.ScreenOccursPosition, $"{where}: the entry has the OCCURS clause, so its COLUMN clause "
                + "shall write PLUS or MINUS unless its LINE clause does ("
                + Rule("§2002:13.16.36.2 SR13", "§2014:13.18.38.2 SR14", "§2023:13.18.38.3 SR14") + ")");
        if (line == ScreenPositionKind.Absolute && !Relative(column))
            Edition.Error(DiagnosticCatalog.ScreenOccursPosition, $"{where}: the entry has the OCCURS clause, so its LINE clause "
                + "shall write PLUS or MINUS unless its COLUMN clause does ("
                + Rule("§2002:13.16.36.2 SR14", "§2014:13.18.38.2 SR15", "§2023:13.18.38.3 SR15") + ")");
    }

    /// <summary>Whether an OCCURS clause is format 1 without any optional phrase, <c>OCCURS integer TIMES</c>.</summary>
    private static bool IsOccursFormat1(Core.OccursClauseContext occurs) =>
        occurs.DYNAMIC() is null && occurs.TO() is null && occurs.DEPENDING() is null && occurs.occursStepPhrase() is null
        && occurs.occursKeyClause().Length == 0 && occurs.INDEXED() is null && occurs.integerOperand(0) is not null;

    /// <summary>The integer of an OCCURS clause that is format 1 without any optional phrase; null for any other form, and for an
    /// integer that is refused where it is written: the entry's number of occurrences is then not known. The integer is read once for each clause by the binder's one integer reader (<c>IntegerOperandValue</c>): the literal, or the value
    /// of an integer constant-name.</summary>
    private int? OccursInteger(Core.OccursClauseContext occurs)
    {
        if (_occursIntegers.TryGetValue(occurs, out int? known)) return known;
        int? integer = IsOccursFormat1(occurs)
            ? host.IntegerOperands.IntegerOperandValue(occurs.integerOperand(0), "the OCCURS clause of a screen description entry") : null;
        return _occursIntegers[occurs] = integer is > 0 ? integer : null;
    }

    private readonly Dictionary<Core.OccursClauseContext, int?> _occursIntegers = [];

    /// <summary>The kind of a LINE or COLUMN clause as written: the word or sign before the operand.</summary>
    private static ScreenPositionKind PositionOf(ParserRuleContext? clause)
    {
        if (clause is null) return ScreenPositionKind.Absent;
        for (int i = 0; i < clause.ChildCount; i++)
            if (clause.GetChild(i) is ITerminalNode { Symbol.Type: var type } word)
            {
                if (type is Core.PLUS or Core.PLUSWORD) return ScreenPositionKind.Plus;
                // The one word the clause itself has as an IDENTIFIER token is MINUS (CobolScreen.g4, screenLineClause).
                if (type is Core.MINUS or Core.IDENTIFIER) return ScreenPositionKind.Minus;
            }
        return ScreenPositionKind.Absolute;
    }

    private ScreenEntry BindGroup(ScreenModel record, List<Written> written, int index)
    {
        var w = written[index];
        string where = $"screen description entry '{w.Display}'";
        var entry = NewEntry(record, written, index, picture: null, justified: false, blankWhenZero: false, value: null, dimensions: DimensionsOf(written, index, where),
            out var operands);
        ScreenBehavior behavior = InheritedInput(written, index);
        if (w.Clause<Core.ScreenBlankClauseContext>(Core.RULE_screenBlankClause) is { } blank && blank.SCREEN() is not null) behavior |= ScreenBehavior.BlankScreen;
        if (w.Clause<Core.UsageClauseContext>(Core.RULE_usageClause) is { } usage) UsageOf(usage, where);
        return Finish(entry, written, index, operands, size: 0, fullDigits: 0, ScreenFieldCategory.Alphanumeric, behavior, where);
    }

    private ScreenEntry BindElementary(ScreenModel record, List<Written> written, int index, bool firstElementary)
    {
        var w = written[index];
        string where = $"screen description entry '{w.Display}'";

        // USAGE and SIGN: the entry's own clause, else the nearest group's (§2023:13.17.4 GR1; §2023:13.18.60.4 GR1, §2023:13.18.52.4 GR1).
        // With no USAGE clause in the hierarchy the PICTURE decides, below.
        Usage usage = Usage.Display;
        bool explicitUsage = false;
        SignSpec? ownSign = w.Clause<Core.SignClauseContext>(Core.RULE_signClause) is { } s ? DataBinder.ScreenSignOf(s) : null, inheritedSign = null;
        for (int p = index; p >= 0; p = written[p].Parent)
        {
            if (!explicitUsage && written[p].Clause<Core.UsageClauseContext>(Core.RULE_usageClause) is { } u)
            {
                // A group's clause is screened where the group is bound; the item's own here.
                usage = p == index ? UsageOf(u, where) : QuietUsage(u);
                explicitUsage = true;
            }
            if (p != index && inheritedSign is null && written[p].Clause<Core.SignClauseContext>(Core.RULE_signClause) is { } gs)
                inheritedSign = DataBinder.ScreenSignOf(gs);
        }

        // VALUE: its one literal, the one written or the one a constant-name stands for (§2023:13.10.4 GR1).
        var valueClause = w.Clause<Core.ValueClauseContext>(Core.RULE_valueClause);
        string? valueRaw = null;
        Core.ValueClauseOperandContext? valueOperand = null;
        bool valueIsFigurative = false;
        if (valueClause is not null)
        {
            using var at = Edition.At(valueClause);
            if (!IsFormat1(valueClause))
                Edition.Error(DiagnosticCatalog.ScreenValueLiteral, $"{where}: the VALUE clause of a screen description entry has one "
                    + $"literal and no other phrase ({Rule("§2002:13.16.61.1", "§2014:13.18.63.1", "§2023:13.18.63.2")}, format 1)");
            else if (host.ScreenValueLiterals(valueClause, where) is [var raw])
            {
                valueRaw = raw;
                valueOperand = valueClause.valueItem()[0].valueClauseOperand()[0];
                var classified = FigurativeConstants.Classify(valueRaw, includeNull: true);
                valueIsFigurative = classified.Kind is not null || classified.AllLiteral is not null;
            }
        }

        // §2023:13.18.63.3 SR15 (2002 SR13, 2014 SR14): "literal-1 shall be an alphanumeric literal if usage display is specified
        // or a national literal if usage national is specified. Literal-1 shall not be a figurative constant." A usage is
        // specified by the USAGE clause of the entry or of a group above it; §2023:13.18.60.3 SR13 says "implied" of the usage of an
        // item with neither. The rule names the one class of literal the specified usage takes, so it refuses a boolean and a
        // numeric literal as it refuses the character literal of the other usage. An item without a USAGE clause takes the literal
        // of its category (SR2, SR4, SR5, SR10), by the screen of every VALUE clause below. A refused literal implies no PICTURE
        // and is no source of a transfer, so the rules of the PICTURE and of the MOVE are not asked of it as well.
        LiteralClass? valueClass = valueRaw is null || valueIsFigurative ? null : CobolLiteral.ClassOf(valueRaw);
        bool valueIsNumeric = valueRaw is not null && !valueIsFigurative && valueClass is null;
        bool otherClass = explicitUsage && valueRaw is not null && !valueIsFigurative
            && valueClass != (usage == Usage.National ? LiteralClass.National : LiteralClass.Alphanumeric);
        bool valueRefused = valueClause is not null && valueRaw is null || valueIsFigurative || otherClass && !valueIsNumeric;

        var pictureClause = w.Clause<Core.PictureClauseContext>(Core.RULE_pictureClause);
        bool blankWhenZero = w.Has(Core.RULE_blankWhenZeroClause), justified = w.Has(Core.RULE_justifiedClause);
        // The PICTURE a VALUE literal implies: a syntax rule from 2014 (§2014:13.17.2 SR10), a general rule in 2002 (§2002:13.15.3 GR3).
        PicInfo? picture = host.ScreenItemPicture(pictureClause, usage, explicitUsage, ownSign, inheritedSign, blankWhenZero,
            pictureClause is null && valueClass is not null && !valueRefused ? valueRaw : null, where);
        // The one numeric literal the rule admits is that of a numeric-edited item: "after conversion it is treated as though it
        // were an alphanumeric or national literal according to the specified usage" (NOTE 4). It is COBOL-2023's; the screen below
        // has the edition's answer. A PICTURE that was refused tells no category, and the literal is not judged by one.
        valueRefused |= otherClass && picture is not ({ IsRecovery: true } or { Category: PicCategory.NumericEdited });
        if (valueClause is not null && valueRaw is not null)
        {
            using var at = Edition.At(valueClause);
            string valueRule = Rule("§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15");
            if (valueIsFigurative)
                Edition.Error(DiagnosticCatalog.ScreenValueLiteral, $"{where}: the VALUE clause writes the figurative constant "
                    + $"{valueRaw}; literal-1 shall not be a figurative constant ({valueRule})");
            else if (valueRefused)
                Edition.Error(DiagnosticCatalog.ScreenValueLiteral, $"{where}: the VALUE clause writes "
                    + valueClass switch
                    {
                        LiteralClass.Alphanumeric => "an alphanumeric literal",
                        LiteralClass.National => "a national literal",
                        LiteralClass.Boolean => "a boolean literal",
                        _ => "a numeric literal",
                    }
                    + $" for an item with USAGE {(usage == Usage.National ? "NATIONAL" : "DISPLAY")} specified; literal-1 shall be an "
                    + $"alphanumeric literal if usage display is specified or a national literal if usage national is specified ({valueRule})");
            else if (picture is not null)
            {
                // The rules of every VALUE clause: the literal's class, range and size (§2023:13.18.63.3 SR2 to SR7 and SR10).
                var findings = Edition.Gather(() => host.ValueLiterals.ScreenValueLiteral(picture, valueRaw, where,
                    ValueSubject.ForScreenEntry(picture, implicitPicture: pictureClause is null)));
                foreach (var finding in findings) Edition.Report(finding);
                valueRefused = findings.Any(finding => finding.IsError);
            }
        }
        if (valueRefused) valueOperand = null;

        // §2023:13.17.3 SR7: what an elementary entry holds at the least.
        bool source = w.Has(Core.RULE_screenFromClause) || w.Has(Core.RULE_screenToClause) || w.Has(Core.RULE_screenUsingClause);
        bool complete = pictureClause is not null && (source || valueIsNumeric) || valueClass is not null || valueRefused
            || w.Has(Core.RULE_screenBlankClause) || w.Has(Core.RULE_screenEraseClause) || w.Has(Core.RULE_screenBellClause);
        if (!complete)
            Edition.Error(DiagnosticCatalog.ScreenElementaryIncomplete, $"{where}: an elementary screen item has a PICTURE clause with "
                + "a FROM, TO or USING clause, a PICTURE clause with a VALUE clause of a numeric literal, a VALUE clause of an "
                + $"alphanumeric, boolean or national literal, a BLANK clause, an ERASE clause or a BELL clause ({EntryRule(7)})");
        // §2023:13.17.3 SR10 (2014 SR10, 2002 GR3): an item with content has a PICTURE clause, written or implied by a literal that is
        // not numeric and, from 2014, not of zero length. A BLANK, ERASE or BELL clause is enough for SR7 and describes no content.
        // In 2002 the gate of the zero-length literal is its one refusal.
        else if (pictureClause is null && picture is null && !valueRefused && (source || valueRaw is not null)
            && !(valueClass is not null && Edition.GateRefuses(Constructs.ZeroLengthLiteral2014)))
            Edition.Error(DiagnosticCatalog.ScreenPictureOmitted, $"{where}: the entry has "
                + (w.Has(Core.RULE_screenFromClause) ? "a FROM clause" : w.Has(Core.RULE_screenUsingClause) ? "a USING clause"
                    : w.Has(Core.RULE_screenToClause) ? "a TO clause" : $"a VALUE clause with a {(valueIsNumeric ? "numeric" : "zero-length")} literal")
                + " and no PICTURE clause; the PICTURE clause may be omitted when an alphanumeric, boolean, or national literal "
                + $"is specified in the VALUE clause ({Rule("§2002:13.15.3 GR3", "§2014:13.17.2 SR10", "§2023:13.17.3 SR10")})");

        // The behavior, resolved through the hierarchy (§2023:13.17.4 GR1; the rule of each clause names the items it reaches).
        ScreenBehavior behavior = ScreenBehavior.None;
        if (w.Has(Core.RULE_screenFromClause) || w.Has(Core.RULE_screenUsingClause) || valueClause is not null) behavior |= ScreenBehavior.Output;
        if (w.Has(Core.RULE_screenToClause) || w.Has(Core.RULE_screenUsingClause)) behavior |= ScreenBehavior.Input;
        if ((behavior & ScreenBehavior.Input) != 0)
        {
            behavior |= InheritedInput(written, index);
            // §2023:13.18.26.3 GR1: a group's FULL reaches each input item "that does not have the JUSTIFIED clause specified".
            if (justified) behavior &= ~ScreenBehavior.Full;
        }
        if (w.Clause<Core.ScreenBlankClauseContext>(Core.RULE_screenBlankClause) is { } blank)
            behavior |= blank.SCREEN() is not null ? ScreenBehavior.BlankScreen : ScreenBehavior.BlankLine;
        if (w.Clause<Core.ScreenEraseClauseContext>(Core.RULE_screenEraseClause) is { } erase)
            behavior |= erase.EOS() is not null || erase.SCREEN() is not null ? ScreenBehavior.EraseScreen : ScreenBehavior.EraseLine;

        // §2023:13.18.35.3 SR13 and §2023:13.18.14.3 SR13: the first elementary item of the record has no item before it.
        if (firstElementary)
            foreach (var clause in new ParserRuleContext?[] { w.Clause<ParserRuleContext>(Core.RULE_screenLineClause), w.Clause<ParserRuleContext>(Core.RULE_screenColumnClause) })
                if (clause is not null && PositionOf(clause) is ScreenPositionKind.Plus or ScreenPositionKind.Minus)
                {
                    using var at = Edition.At(clause);
                    bool isLine = clause is Core.ScreenLineClauseContext;
                    Edition.Error(DiagnosticCatalog.ScreenRelativeFirstItem, $"{where}: the {(isLine ? "LINE" : "COLUMN")} clause of the "
                        + "first elementary item of a screen record writes PLUS or MINUS ("
                        + (isLine ? Rule("§2002:13.16.33.2 SR13", "§2014:13.18.35.2 SR13", "§2023:13.18.35.3 SR13")
                                  : Rule("§2002:13.16.14.2 SR13", "§2014:13.18.14.2 SR13", "§2023:13.18.14.3 SR13")) + ")");
                }

        var category = picture switch
        {
            { Category: PicCategory.Numeric } => ScreenFieldCategory.Numeric,
            { Category: PicCategory.NumericEdited } => ScreenFieldCategory.NumericEdited,
            { Category: PicCategory.National } => ScreenFieldCategory.National,
            { Category: PicCategory.Boolean } => ScreenFieldCategory.Boolean,
            { IsAlphabetic: true } => ScreenFieldCategory.Alphabetic,
            _ => ScreenFieldCategory.Alphanumeric,
        };
        if (picture is { IsRecovery: false } && (behavior & (ScreenBehavior.Input | ScreenBehavior.Output)) != 0) NumericFieldWarning(w, picture, where);
        var entry = NewEntry(record, written, index, picture is { IsRecovery: false } ? picture : null, justified, blankWhenZero, valueOperand,
            DimensionsOf(written, index, where), out var operands);
        return Finish(entry, written, index, operands, picture is { IsRecovery: false } ? CharacterPositions(picture) : 0,
            picture is { IsRecovery: false } ? picture.DigitCharacterPositions : 0, category, behavior, where);
    }

    /// <summary>Whether the clause is format 1 of the VALUE clause, <c>VALUE IS literal-1</c>, the one format a screen description entry
    /// has (§2023:13.17.2): one operand, and no phrase of the table, condition-name and content-validation formats.</summary>
    private static bool IsFormat1(Core.ValueClauseContext value) =>
        value.valueItem() is [var item] && item.valueClauseOperand().Length == 1 && item.valueClauseRange() is null
        && ReferenceEquals(value.children[^1], item);

    /// <summary>The character positions of a screen item: one position is one column, for usage display and national alike
    /// (docs/rearchitecture/DESIGN-screen-facility.md row I11). They are the positions the item has as text
    /// (<see cref="DataItemLayout.DisplayTextWidthOf"/>), so a separate sign has its own.</summary>
    private static int CharacterPositions(PicInfo picture) => DataItemLayout.DisplayTextWidthOf(picture);

    /// <summary>docs/rearchitecture/DESIGN-screen-facility.md section 2.13: a numeric item whose device form (row I4) needs a
    /// character position the PICTURE does not have, so some of its values appear as asterisks.</summary>
    private void NumericFieldWarning(Written w, PicInfo picture, string where)
    {
        if (picture.Category is not PicCategory.Numeric) return;
        string? why = picture.Scale > picture.Digits || picture.Scale < 0 ? "its PICTURE scales the value with P"
            : picture.Scale > 0 ? "its PICTURE has decimal places after an assumed decimal point, and the field shows the decimal separator"
            : picture.Signed && !picture.HasSeparateSign ? "its PICTURE has a sign and no SIGN SEPARATE clause, and the field shows a minus sign"
            : null;
        if (why is null) return;
        Edition.Warning(DiagnosticCatalog.ScreenNumericFieldNarrow, $"{where}: {why}, so the field of {picture.Length} character "
            + "positions shows some values as asterisks; a numeric-edited PICTURE, the SIGN SEPARATE clause or more integer positions "
            + "give every value a place (the item appears as an argument of NUMVAL, "
            + Rule("§2002:14.8.1.3 GR22", "§2014:14.9.1.3 GR22", "§2023:14.9.1.4 GR22") + ")");
    }

    /// <summary>AUTO, FULL, REQUIRED and SECURE as the entry or a group above it writes them (§2023:13.18.3.3 GR1,
    /// §2023:13.18.26.3 GR1, §2023:13.18.47.3 GR7, §2023:13.18.50.3 GR1).</summary>
    private static ScreenBehavior InheritedInput(List<Written> written, int index)
    {
        ScreenBehavior behavior = ScreenBehavior.None;
        for (int p = index; p >= 0; p = written[p].Parent)
        {
            if (written[p].Has(Core.RULE_screenAutoClause)) behavior |= ScreenBehavior.Auto;
            if (written[p].Has(Core.RULE_screenFullClause)) behavior |= ScreenBehavior.Full;
            if (written[p].Has(Core.RULE_screenRequiredClause)) behavior |= ScreenBehavior.Required;
            if (written[p].Has(Core.RULE_screenSecureClause)) behavior |= ScreenBehavior.Secure;
        }
        return behavior;
    }

    /// <summary>The OCCURS integers of the entry's hierarchy, outermost first, null for one whose clause is refused; more than two is §2023:13.18.38.3 SR12 (2002: SR11),
    /// reported at the entry that adds the third.</summary>
    private List<int?> DimensionsOf(List<Written> written, int index, string where)
    {
        List<int?> dimensions = [];
        for (int p = index; p >= 0; p = written[p].Parent)
            if (written[p].Clause<Core.OccursClauseContext>(Core.RULE_occursClause) is { } occurs)
                dimensions.Insert(0, OccursInteger(occurs));
        if (dimensions.Count > 2 && written[index].Clause<Core.OccursClauseContext>(Core.RULE_occursClause) is { } own)
        {
            using var at = Edition.At(own);
            Edition.Error(DiagnosticCatalog.ScreenOccursDimensions, $"{where}: the entry is in a table of {dimensions.Count} dimensions; "
                + "a table described in a screen description entry has at most two ("
                + Rule("§2002:13.16.36.2 SR11", "§2014:13.18.38.2 SR12", "§2023:13.18.38.3 SR12") + ")");
        }
        return dimensions;
    }

    /// <summary>§2023:13.18.60.3 SR17 (2002: SR16).</summary>
    private Usage UsageOf(Core.UsageClauseContext clause, string where)
    {
        using var at = Edition.At(clause);
        var (usage, keyword) = host.ScreenUsageOf(clause, where);
        if (usage is Usage.Display or Usage.National) return usage;
        Edition.Error(DiagnosticCatalog.ScreenUsage, $"{where}: USAGE {keyword}; in a screen description entry only DISPLAY or NATIONAL "
            + $"may be specified ({Rule("§2002:13.16.58.2 SR16", "§2014:13.18.60.2 SR17", "§2023:13.18.60.3 SR17")})");
        return Usage.Display;
    }

    /// <summary>The usage of a group's clause, which the group's own binding has screened.</summary>
    private static Usage QuietUsage(Core.UsageClauseContext clause) =>
        clause.GetText().Contains("NATIONAL", StringComparison.OrdinalIgnoreCase) ? Usage.National : Usage.Display;

    private ScreenEntry NewEntry(ScreenModel record, List<Written> written, int index, PicInfo? picture, bool justified, bool blankWhenZero,
        Core.ValueClauseOperandContext? value, List<int?> dimensions, out List<(Core.DataReferenceContext, ParserRuleContext)> operands)
    {
        operands = [];
        _pending = (record, written[index], operands);
        return new ScreenEntry
        {
            Model = null!, Syntax = written[index].Syntax, Level = written[index].Level, Picture = picture, Justified = justified,
            BlankWhenZero = blankWhenZero, Value = value, Dimensions = dimensions,
            From = written[index].Clause<Core.ScreenFromClauseContext>(Core.RULE_screenFromClause),
            To = written[index].Clause<Core.ScreenToClauseContext>(Core.RULE_screenToClause),
            Using = written[index].Clause<Core.ScreenUsingClauseContext>(Core.RULE_screenUsingClause),
        };
    }

    private (ScreenModel Record, Written Entry, List<(Core.DataReferenceContext, ParserRuleContext)> Operands) _pending;

    /// <summary>Build the entry's layout row and its model.</summary>
    private ScreenEntry Finish(ScreenEntry entry, List<Written> written, int index, List<(Core.DataReferenceContext, ParserRuleContext)> operands,
        int size, int fullDigits, ScreenFieldCategory category, ScreenBehavior behavior, string where)
    {
        var w = written[index];
        var record = _pending.Record;
        ScreenAttributes attributes = ScreenAttributes.None;
        if (w.Has(Core.RULE_screenBellClause)) attributes |= ScreenAttributes.Bell;
        if (w.Has(Core.RULE_screenBlinkClause)) attributes |= ScreenAttributes.Blink;
        if (w.Has(Core.RULE_screenHighlightClause)) attributes |= ScreenAttributes.Highlight;
        if (w.Has(Core.RULE_screenLowlightClause)) attributes |= ScreenAttributes.Lowlight;
        if (w.Has(Core.RULE_screenReverseVideoClause)) attributes |= ScreenAttributes.ReverseVideo;
        if (w.Has(Core.RULE_screenUnderlineClause)) attributes |= ScreenAttributes.Underline;

        var lineClause = w.Clause<Core.ScreenLineClauseContext>(Core.RULE_screenLineClause);
        var columnClause = w.Clause<Core.ScreenColumnClauseContext>(Core.RULE_screenColumnClause);
        var line = Operand(lineClause, lineClause?.dataReference(), lineClause?.integerLiteral(), PositionOf(lineClause), where, color: false);
        var column = Operand(columnClause, columnClause?.dataReference(), columnClause?.integerLiteral(), PositionOf(columnClause), where, color: false);
        var foregroundClause = w.Clause<Core.ScreenForegroundColorClauseContext>(Core.RULE_screenForegroundColorClause);
        var backgroundClause = w.Clause<Core.ScreenBackgroundColorClauseContext>(Core.RULE_screenBackgroundColorClause);
        var foreground = Operand(foregroundClause, foregroundClause?.dataReference(), foregroundClause?.integerLiteral(),
            foregroundClause is null ? ScreenPositionKind.Absent : ScreenPositionKind.Absolute, where, color: true);
        var background = Operand(backgroundClause, backgroundClause?.dataReference(), backgroundClause?.integerLiteral(),
            backgroundClause is null ? ScreenPositionKind.Absent : ScreenPositionKind.Absolute, where, color: true);

        int occurs = 0;
        if (w.Clause<Core.OccursClauseContext>(Core.RULE_occursClause) is { } occursClause)
        {
            occurs = OccursInteger(occursClause) ?? 1;
            if (OccursInteger(occursClause) is null) Edition.NoteEntryRefusalReported(record);
        }
        var spec = new ScreenFieldSpec(w.Parent, w.IsGroup, size, category, attributes, behavior, line, column, foreground, background, occurs, fullDigits);
        var model = new ScreenItemModel { Record = record, Index = index, Name = w.Name, Spec = spec };
        var finished = new ScreenEntry
        {
            Model = model, Syntax = entry.Syntax, Level = entry.Level, Picture = entry.Picture, Justified = entry.Justified,
            BlankWhenZero = entry.BlankWhenZero, Value = entry.Value, Dimensions = entry.Dimensions, From = entry.From, To = entry.To,
            Using = entry.Using,
        };
        finished.Operands.AddRange(operands);
        return finished;
    }

    /// <summary>One LINE, COLUMN or color clause as the layout holds it: its integer, or the index its identifier gets among the
    /// record's operands (<see cref="ScreenModel.Operands"/>, filled in the same order by <see cref="ScreenTransferBinder"/>).</summary>
    private ScreenOperand Operand(ParserRuleContext? clause, Core.DataReferenceContext? reference, Core.IntegerLiteralContext? integer,
        ScreenPositionKind kind, string where, bool color)
    {
        if (clause is null) return default;
        using var at = Edition.At(clause);
        // A constant-name stands where the format has integer-1 (§2023:13.10.3 SR2): the word parses as the identifier, and the
        // one reader of an integer constant-name gives the integer it stands for, held to the rules of the literal.
        bool constant = reference is not null && host.Constants.ConstantOf(reference) is not null;
        if (reference is not null && !constant)
        {
            int index = _pending.Record.Items.Sum(i => host.State.ScreenEntries.Of(i).Operands.Count) + _pending.Operands.Count;
            _pending.Operands.Add((reference, clause));
            return new ScreenOperand(kind, 0, index);
        }
        if (integer is not null && IntegerOperandRules.ValueRefused(integer, Edition.DialectLevel))
            Edition.NoteEntryRefusalReported(_pending.Record);
        long value = constant ? host.IntegerOperands.ConstantOperandValue(reference!, where) ?? (color ? 0 : IntegerOperandConstants.RecoveredIntegerOperand)
            : integer is null ? 0 : IntegerOperandRules.HostValue(integer);
        if (color && value is < 0 or > 7)
        {
            bool foreground = clause is Core.ScreenForegroundColorClauseContext;
            Edition.Error(DiagnosticCatalog.ScreenColorRange, $"{where}: the {(foreground ? "FOREGROUND-COLOR" : "BACKGROUND-COLOR")} "
                + $"clause writes {(constant ? $"{WrittenSource.Of(reference!)}, the integer {value}" : integer?.GetText())}; integer-1 shall have a value in the range of 0 to 7 ("
                + (foreground ? Rule("§2002:13.16.21.2 SR2", "§2014:13.18.23.2 SR2", "§2023:13.18.23.3 SR2")
                              : Rule("§2002:13.16.4.2 SR2", "§2014:13.18.4.2 SR2", "§2023:13.18.4.3 SR2")) + ")");
        }
        return new ScreenOperand(kind, value, -1);
    }
}
