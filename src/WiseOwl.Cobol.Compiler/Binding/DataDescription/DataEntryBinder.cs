// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// The binder of data description entries (ISO §2023:13.16): a run of entries becomes <see cref="DataItem"/> trees through
/// <see cref="EntryRunWalk"/>, which places each entry in the level hierarchy, and <see cref="BindEntry"/>, which takes one entry from its
/// clauses to its item. The clauses are read by <see cref="EntryClauseReader"/> into <see cref="EntryClauses"/> and judged, group by group, by
/// <see cref="EntryClausePlacement"/>, <see cref="UsageClauseRules"/>, <see cref="ValueClauseReader"/> and <see cref="LengthClauseRules"/>.
/// </summary>
internal sealed class DataEntryBinder(DataBinder host) : DataDescriptionPart(host)
{
    private readonly EntryClauseReader _reader = new(host);

    /// <summary>Bind a run of data-description entries (a WORKING-STORAGE section or one FD's records) into the
    /// storage forest. Returns the new top-level (01/77) items, in order: the
    /// caller (an FD) needs them to model the shared record area. <paramref name="section"/> names the DATA DIVISION
    /// section the run belongs to: consumed by the section-scoped placement rules (CONSTANT RECORD §2023:13.18.15.3 SR1).</summary>
    internal List<DataItem> BindEntries(IReadOnlyList<Core.DataDescriptionEntryContext> entries, CsNameScope rootNames,
        EntrySection section = EntrySection.WorkingStorage) =>
        new EntryRunWalk(_d, entries, rootNames, section).Walk();

    /// <summary>Bind <paramref name="record"/> now, out of source order (<see cref="DescriptionDemand.BindLaterRecords"/>), in the unit's root
    /// name scope: one record bound ahead of its section's walk because a constant's value needed its length. Its roots are returned but not
    /// yet added to the forest; the section walk places them at their source position (<see cref="DescriptionDemand.TakePreboundRecord"/>).</summary>
    internal List<DataItem> BindRecordOutOfOrder(IReadOnlyList<Core.DataDescriptionEntryContext> record, EntrySection section) =>
        new EntryRunWalk(_d, record, _d.RootNames, section) { OutOfOrder = true }.Walk();

    /// <summary>Bind one entry and its subordinates, of a record whose walk is in progress, ahead of that walk under <paramref name="parent"/>
    /// (<see cref="DescriptionDemand.BindLaterEntriesOfOpenRecord"/>): the run's first item links to that parent, and the walk attaches it at
    /// its source position (<see cref="DescriptionDemand.TakePreboundEntry"/>).</summary>
    internal void BindEntriesAheadOfWalk(IReadOnlyList<Core.DataDescriptionEntryContext> entries, EntrySection section, DataItem parent) =>
        new EntryRunWalk(_d, entries, _d.RootNames, section) { AheadOfWalkParent = parent }.Walk();

    /// <summary>Bind the remaining subordinate entries of a group bound alone ahead of the walk, attached under it
    /// (<see cref="DescriptionDemand.CompletePreboundGroup"/>).</summary>
    internal void BindSubordinatesOfOpenGroup(IReadOnlyList<Core.DataDescriptionEntryContext> entries, EntrySection section, DataItem group) =>
        new EntryRunWalk(_d, entries, _d.RootNames, section) { OpenGroup = group }.Walk();

    /// <summary>Bind one data description entry other than a level-66, a level-88 and a constant entry.
    /// <paramref name="level"/> is the entry's level-number, or, when <paramref name="levelRefused"/> says the number written is none
    /// (<see cref="DataItem.LevelRefused"/>), the place <see cref="EntryRunWalk"/> gives the entry. Such an entry's own description is bound as a
    /// refused one (<see cref="PicInfo.IsPlaceholder"/>): it declares its name, and no rule judges it by a description at a level it does not have.
    /// <paramref name="usageOfGroup"/> is the usage the group it is subordinate to hands down (§2023:13.18.60.4 GR1), or null.
    /// <para>The steps stand in the order their diagnostics are reported in. A step that refuses a clause clears it in the entry's
    /// <see cref="EntryClauses"/>, so every later step sees the entry without it.</para></summary>
    internal DataItem BindEntry(Core.DataDescriptionEntryContext entry, int level, bool levelRefused, EntrySection section, Usage? usageOfGroup)
    {
        var clauses = _reader.Read(entry, level, levelRefused, section);
        _d.UsageClauses.CheckMessageTagExclusivity(clauses.FirstUsage, clauses.ExtraUsages, clauses.Where);
        _d.EntryPlacement.ScreenEntry(clauses);
        var usage = _d.UsageClauses.Resolve(_d.UsageClauses.BoundUsageClause(clauses.FirstUsage, clauses.ExtraUsages), clauses.Where);
        _d.ValueClauses.RefuseLiteralList(clauses);

        // An integer constant-name may specify repetition in a PICTURE character-string (ISO §2023:13.10.3 SR2 second
        // sentence → §2023:13.18.40): expand `PIC X(K)` to `PIC X(5)` BEFORE Analyze reads the string. Guarded on the
        // unit actually defining constants, so a constant-free program's PICTURE pipeline is untouched.
        bool pictureRefused = false;
        if (clauses.PictureText is not null && Symbols.Constants.UnitHasConstants)
            clauses.PictureText = _d.IntegerOperands.ExpandPicConstants(clauses.PictureToken!, clauses.Where, out pictureRefused);
        usage = _d.UsageClauses.SizeCompX(clauses, usage);
        // The written character-string, kept for the rules that cannot run until the forest is complete
        // (§2023:13.18.60.4 GR1's inherited usage, DataItem.PictureText), before the SR8 recovery clears it.
        string? writtenPicture = clauses.PictureText;
        bool descriptionRefused = _d.UsageClauses.ScreenPictureless(clauses, usage);

        // The §2023:13.18.60.2 description, adjudicated once: which alternative was written, whether the name
        // resolves to a class or an interface, in the referring source element's scope (§2023:8.4.6.4), through
        // the one funnel OoNameResolution.Resolve, whether FACTORY/ONLY are admissible on that
        // alternative, and §2023:13.18.60.3 SR16's placement of ACTIVE-CLASS. Every consumer downstream asks this
        // descriptor.
        if (usage.Usage is Usage.ObjectReference)
            usage.ObjectReference = _d.Oo.BindObjectRefDescriptor(usage.Clause?.usageKeyword()?.objectReferenceUsage(), clauses.Where, section);
        _d.UsageClauses.RefuseValueOnUsage(clauses, usage);
        _d.UsageClauses.ReadRestriction(clauses, usage);
        usage.Phrases = _d.UsageClauses.ScreenUsagePhrases(usage.Clause, usage.Usage, usage.Keyword, clauses.Where);

        var pic = clauses.PictureText is null ? _d.UsageClauses.PictureOfUsage(usage)
            : pictureRefused ? PicInfo.Recovery() : AnalyzePicture(clauses, usage, usageOfGroup);
        _d.UsageClauses.CompXDigits(clauses, usage, pic);
        if (pic is not null && UsageKeywords.IsNonstandard(usage.Keyword)) pic = pic with { NonstandardUsage = true };
        if (pic is not null && level is not (1 or 77) && usage.Usage is Usage.Pointer or Usage.ProgramPointer or Usage.FunctionPointer
            && Edition.Edition.Relaxes(RelaxedRules.PointerInGroup)) pic = pic with { PointerOfAnyGroup = true };
        var pending = _d.UsageClauses.PendingOf(clauses, usage, pic);
        pic = ScreenPicture(clauses, usage, pic);
        // The VALUE clause literal screen: one funnel, every format (see ScreenValueLiteral). The format-2
        // (table) literals ride the same call from ScreenTableValueLiterals, per occurrence, and the
        // subject the SR4/SR5/SR10 sentences are written against travels with the literal,
        // here an elementary item, whose size is null for a DYNAMIC LENGTH / ANY LENGTH subject (its PICTURE
        // indicates a class and no size).
        if (clauses.RawValue is { } raw && pic is not null)
            clauses.RawValue = _d.ValueLiterals.ScreenValueLiteral(pic, raw, clauses.Where,
                ValueSubject.ForElementary(pic, clauses.IsDynamicLength, clauses.IsAnyLength, implicitPicture: false));
        _d.EntryPlacement.ScreenConstantRecord(clauses);
        // The EXTERNAL clause's `AS literal-1` (ISO §2023:13.18.22.2): read by the one reading the file
        // description entry shares (ExternalizedName.AsLiteralOf), screened by §2023:13.18.22.3 SR3. A
        // violation clears the name rather than failing the entry: §2023:13.18.22.4 GR5's second sentence then
        // externalizes the record under its own data-name.
        string? externalizedAs = clauses.External is null ? null
            : ExternalizedName.AsLiteralOf(clauses.External, clauses.Where, _d.ReadConstant, Edition, _d.LiteralEnv);
        if (levelRefused)
        {
            if (pic is not null || EntryLevelRules.DescribesElementaryItem(entry) || entry.dataDescriptionBody().renamesClause() is not null) pic = PicInfo.Recovery(pic?.Length ?? 1);
            (clauses.TypeRefName, clauses.SameAs, clauses.RedefinesTargetName) = (null, null, null);
            clauses.IsTypedef = clauses.IsConstantRecord = false;
        }

        var item = BuildItem(clauses, usage, pic, pending, writtenPicture, descriptionRefused, externalizedAs);
        CompleteItem(item, clauses);
        return item;
    }

    private PicInfo AnalyzePicture(EntryClauses clauses, EntryUsage usage, Usage? usageOfGroup) =>
        PictureAnalyzer.Analyze(clauses.PictureText!, usage.Usage, Edition, clauses.Where, clauses.OwnSign,
            currencies: _d.State.Configuration.CurrencySigns, blankWhenZero: clauses.BlankWhenZero, explicitUsage: usage.Keyword is not null,
            editing: clauses.EditingSpecs, localeFormat2: clauses.PictureLocale,
            decimalPointIsComma: _d.State.Configuration.DecimalPointIsComma, groupUsage: usageOfGroup);

    /// <summary>The rules of the entry's description once it is known: the digit positions of the PICTURE, the edition of the usage, and the
    /// SIGN clause beside a LOCALE phrase. Returns the description the entry keeps.
    /// <para>USAGE … WITH NO SIGN is not asked here: its effect and its §2023:13.18.40.3 SR31 screen are written against the item the phrase
    /// applies to, and §2023:13.18.60.4 GR1 makes that "each elementary item in the group" whenever the clause is written at a
    /// group level, which is known once the forest is complete (UsageInheritancePass → ApplyEffectiveNoSign; the phrase travels there on
    /// <see cref="DataItem.OwnNoSign"/>). The SIGN clause's subject (§2023:13.18.52.3 SR1/SR2) is CheckSignClauses', post-forest.</para></summary>
    private PicInfo? ScreenPicture(EntryClauses clauses, EntryUsage usage, PicInfo? pic)
    {
        // §2023:13.18.40.3 SR14: the 1-31 (18 at COBOL-85) cap is measured against digit positions, not just the '9' count,
        // a numeric-edited Z(11)9(8) is 19 positions and Z(35) is 35 (Digits=0).
        // SR14 reaches category numeric and FIXED-POINT numeric-edited items; the floating-point form's
        // capacity is SR15's 1..36 significand digits, checked by the analyzer (DigitPositions is 0 there).
        // A refused count leaves the entry a recovery profile, so no later rule refuses the same mistake again.
        if (clauses.PictureText is not null && pic is not null
            && _d.ValueLiterals.ScreenPictureDigitCapacity(pic, $"data item '{clauses.Name}' (PICTURE {clauses.PictureText})"))
            pic = PicInfo.Recovery(pic.Length);
        // A picture-less usage the edition lacks binds as a refused description, as Analyze binds a PICTURE the edition lacks.
        if (pic is not null)
            pic = DataDescriptionGates.RefuseIfUnavailable(pic, usage.Keyword is not null ? usage.Usage : null, Edition);
        // §2023:13.16.3 SR19: the SIGN clause shall not be specified with a format-2 (LOCALE) PICTURE: the sign
        // representation is the LOCALE's (§2023:13.18.40.5 GR13). The SCREEN description twin (§2023:13.17.3 SR9) rides the
        // screen arm; a REPORT GROUP entry carries no such rule (§2023:13.15.3) and the pair is legal there.
        if (pic is { LocaleEdit: not null } && clauses.OwnSign is not null)
            Edition.Error(DiagnosticArms.SignClauseWithLocalePicture.SignClauseNotSpecifiedWhenLocale, clauses.Where);
        return pic;
    }

    private DataItem BuildItem(EntryClauses clauses, EntryUsage usage, PicInfo? pic, PicPending pending, string? writtenPicture,
        bool descriptionRefused, string? externalizedAs) =>
        new()
        {
            Level = clauses.Level,
            LevelRefused = clauses.LevelRefused,
            OccursRefused = (clauses.PlacementRefused & DataClauseKind.Occurs) != 0,
            DescriptionRefused = descriptionRefused,
            CobolName = clauses.IsFiller ? null : clauses.CobolName,
            WrittenName = clauses.IsFiller ? null : clauses.Name,
            ClrName = clauses.ClrName,
            Pic = pic,
            // The profile above came from the USAGE, not from a PICTURE character-string: §2023:13.18.60.4 GR1 gives
            // it to the elementary items under this entry rather than to the entry itself when the entry turns
            // out to be a group, which UsageInheritancePass decides once the forest is complete.
            PicIsUsageSynthesized = clauses.PictureText is null && pic is not null,
            PictureText = writtenPicture,
            Pending = pending,
            OwnSign = clauses.OwnSign,
            OwnUsage = usage.Keyword is not null ? usage.Usage : null,
            // The WITH NO SIGN phrase of that clause (§2023:13.18.60.2) rides WITH it: §2023:13.18.60.4 GR1 applies the
            // clause, phrase included, to each elementary item in the group. ScreenUsagePhrases
            // keeps it only when the usage admits it, so a refused phrase never goes on to change a width.
            OwnNoSign = usage.Phrases.NoSign,
            RawValue = clauses.RawValue,
            TableValues = clauses.TableValues,
            RedefinesTargetName = clauses.RedefinesTargetName,
            RedefinesTargetWritten = clauses.RedefinesTargetName is not null && clauses.RedefinesWritten?.cobolWord() is { } targetWord
                ? CobolWordRule.WrittenSpelling(targetWord, clauses.RedefinesTargetName)
                : null,
            GroupUsage = pic is null ? clauses.GroupUsage : GroupUsage.None,   // §2023:13.18.29; never on an elementary item
            DeclaredAt = Edition.Cursor,   // the entry cursor: where post-build passes report
            Justified = clauses.Justified,
            BlankWhenZero = clauses.BlankWhenZero,
            Synchronized = clauses.Synchronized,
            IsTypedef = clauses.IsTypedef,
            TypedefStrong = clauses.TypedefStrong,
            IsExternalTypedef = clauses.IsTypedef && clauses.External is not null,   // §2023:13.18.22.3 SR1 / §2023:13.18.58.3 SR3
            ExternalizedAs = externalizedAs,                // §2023:13.18.22.4 GR5's literal-1
            IsConstantRecord = clauses.IsConstantRecord,
            TypeRefName = clauses.TypeRefName,
            SameAs = clauses.SameAs,
            Written = WrittenEntryOf(clauses.Entry, clauses.CompositionRefused | clauses.PlacementRefused, usage.Clause, usage.Usage),
        };

    /// <summary>What an entry gives its item once the item exists: its table bounds, deferred, and the clauses whose rules ask the item.</summary>
    private void CompleteItem(DataItem item, EntryClauses clauses)
    {
        if (clauses.Occurs is { } occurs)
        {
            item.DeferTableBounds();
            _d.Demand.DeferTableBounds(item, occurs);
        }
        // The Format 2 (table) VALUE's all-formats literal screen (§2023:13.18.63.3 SR2/SR3 + SR16's pull-in). The
        // clause's geometry (SR18-SR23) and its §2023:13.18.63.4 GR12-GR16 resolution are the post-forest
        // ResolveTableValues pass: they read the entry's OCCURS ancestors, which do not exist yet here.
        _d.ValueLiterals.ScreenTableValueLiterals(item, clauses.Where);
        if (clauses.RedefinesTargetName is not null && clauses.RedefinesWritten is { } redefined) Symbols.NoteRedefinesWritten(item, redefined);
        _d.EntryPlacement.ScreenBasedRedefines(clauses);
        if (clauses.SameAs is not null) _d.ClauseSyntax.SameAsOperands.Add(item, clauses.SameAsWritten!);
        item.IsBased = clauses.IsBased;
        item.Property = clauses.Property;
        // ALIGNED (ISO §2023:13.18.1). Recorded here, adjudicated in CheckAlignedClauses: §2023:13.18.1.3
        // SR1's subject test asks whether this is "a bit group item or an elementary bit data item", and a group
        // becomes a bit group by inheritance too (§2023:13.16.4 GR1), which is not settled until UsageInheritancePass
        // has run.
        item.IsAligned = clauses.IsAligned;
        if (clauses.SelectWhen is not null) BindSelectWhen(item, clauses.SelectWhen, clauses.Section);
        if (clauses.Validation is not null)
            _d.ClauseSyntax.SetValidation(item, new ValidationClauses(item, clauses.Validation) { BeforeTypeClause = clauses.ValidationBeforeType });
        _d.LengthClauses.ApplyAnyLength(item, clauses);
        _d.LengthClauses.ApplyDynamicLength(item, clauses);

        // The INDEXED BY index-names ride the entry; each is declared (with its own cell, in the scope being
        // bound) when the item is registered (RegisterIndexes), never here: a TYPEDEF template's
        // entries are never registered, and each of its clones declares its own.
        foreach (var (idxName, idxWord) in clauses.IndexNames.Zip(clauses.Occurs?.indexNameList()?.cobolWord() ?? []))
        {
            _d.Words.DeclareUserWord(idxWord, UserWordKind.IndexName);   // §2023:8.3.2.2: the one declaration funnel
            item.IndexNames.Add(idxName);
        }
        item.IndexNamesWritten.AddRange(clauses.IndexNamesWritten);
    }

    /// <summary>Record the SELECT WHEN clause of one data description entry (ISO §2023:13.18.51; ISO/IEC 1989:2002 §13.16.49) on the item.
    /// SR1 (<i>"A SELECT WHEN clause may be specified only at the 01 level of a record description entry in the file, linkage,
    /// local-storage, or working-storage section."</i>) is the only rule an entry can answer alone; a clause that breaks it, by its level or
    /// by its section, is refused and dropped, so the entry binds as though it had not been written under an already-failed compile.
    /// SR2 - SR6 ask about the file's other records and the level-88 entries beneath them (<c>ResolveRecordFormatPass</c>). The report and
    /// screen sections have entries of their own, whose formats have no such clause.</summary>
    private void BindSelectWhen(DataItem item, SelectWhenSpec clause, EntrySection section)
    {
        bool sectionAdmits = section is EntrySection.File or EntrySection.Linkage or EntrySection.LocalStorage or EntrySection.WorkingStorage;
        if (item.Level == 1 && sectionAdmits)
        {
            item.SelectWhen = clause;
            return;
        }
        using var _ = Edition.At(clause.At);
        Edition.Error(DiagnosticArms.SelectWhenClauseViolation.SelectWhenClauseMaySpecifiedOnly, item.DisplayName,
            item.Level == 1 ? "which is not in the file, linkage, local-storage or working-storage section" : $"whose level number is {item.Level:00}",
            RecordFormatCitations.SelectWhen(Edition.DialectLevel, "SR1"));
    }

    /// <summary>Where the TO phrase of a restricted pointer writes its name.</summary>
    private static Editions.DiagnosticCursor RestrictionAt(Core.UsageKeywordContext? usage) => ExpansionToken.CursorOf(
        (usage?.dataPointerUsage()?.cobolWord() ?? usage?.programPointerUsage()?.cobolWord() ?? usage?.functionPointerUsage()?.cobolWord())?.Start);

    /// <summary>The clauses <paramref name="entry"/> writes, less the <paramref name="refused"/> ones, as its item keeps them
    /// (<see cref="WrittenEntry"/>). <paramref name="usage"/> is the USAGE clause the entry binds (<see cref="UsageClauseRules.BoundUsageClause"/>) and
    /// <paramref name="boundUsage"/> its usage; of any other clause the entry repeats the last one binds. An unrecognized word is no
    /// clause.</summary>
    private static WrittenEntry WrittenEntryOf(Core.DataDescriptionEntryContext entry, DataClauseKind refused,
        Core.UsageClauseContext? usage, Usage boundUsage)
    {
        var clauses = new List<WrittenClause>();
        foreach (var clause in entry.Clauses())
        {
            var kind = clause.Kind();
            if ((kind & (refused | DataClauseKind.Unrecognized)) != DataClauseKind.None) continue;
            if (kind is DataClauseKind.Usage && !ReferenceEquals(clause.usageClause(), usage)) continue;
            if (kind is not DataClauseKind.Validation) clauses.RemoveAll(c => c.Kind == kind);
            var at = ExpansionToken.CursorOf(clause.Start);
            clauses.Add(kind switch
            {
                DataClauseKind.Usage => new WrittenUsageClause(boundUsage,
                    RestrictionAt(clause.usageClause()?.usageKeyword()), at),
                DataClauseKind.Type => new WrittenTypeClause(clause.TypeRefName()!, ExpansionToken.CursorOf(clause.typeClause()?.cobolWord()?.Start), at),
                DataClauseKind.Redefines => new WrittenRedefinesClause(ExpansionToken.CursorOf(clause.RedefinesTarget()?.Start), at),
                _ => new WrittenClause(kind, at),
            });
        }
        return new WrittenEntry([.. clauses]);
    }
}
