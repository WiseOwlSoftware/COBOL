// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// The reader of a data description entry's clause list: <see cref="Read"/> takes the entry's parse tree to its <see cref="EntryClauses"/>,
/// clause by clause, through the one reader each clause has. What a clause may stand beside, and on which entry, is decided by the rules that
/// read the result, but for the reference-composition screen, whose recovery drops clauses before they are read. A clause's introduction gate
/// is <c>VersionConformancePass</c>'s, asked of the parse tree, because a rule may clear the clause before a gate over the bound item sees it.
/// </summary>
internal sealed class EntryClauseReader(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>The clauses of <paramref name="entry"/>, which stands at <paramref name="level"/> (<see cref="EntryClauses.Level"/>).</summary>
    internal EntryClauses Read(Core.DataDescriptionEntryContext entry, int level, bool levelRefused, EntrySection section)
    {
        string? cobolName = entry.Name();
        bool isFiller = cobolName is null || CobolNames.Same(cobolName, "FILLER");
        string entryName = isFiller ? "FILLER" : CobolWordRule.WrittenSpelling(entry.dataName(), cobolName!);
        string csName = isFiller ? $"_filler{_d.TakeFillerOrdinal()}" : CsNames.Sanitize(cobolName!);
        string entryWhere = $"data item '{entryName}'";
        DataClauseKind written = entry.WrittenClauses();
        if ((written & (DataClauseKind.Redefines | DataClauseKind.Typedef)) != 0)
            _d.EntryPlacement.ScreenLeadingClausePosition(entry, entryName);   // §2023:13.18.44.3 SR1 / §2023:13.16.3 SR4
        var clauses = new EntryClauses(entry, level, levelRefused, section)
        {
            CobolName = cobolName,
            IsFiller = isFiller,
            Name = entryName,
            Where = entryWhere,
            ClrName = csName,
            Written = written,
            // ⛔ THE REFERENCE-COMPOSITION SCREEN (§2023:13.16.3 SR12 / SR14) runs BEFORE any clause is read, because its recovery is to
            // DROP the refused clauses and keep the reference.
            CompositionRefused = _d.EntryPlacement.ScreenReferenceComposition(written, entryWhere),
        };
        foreach (var clause in entry.Clauses())
        {
            using var atClause = Edition.At(clause);   // a rule of a clause stands at the clause, not at the entry
            if (clauses.CompositionRefused != DataClauseKind.None && (clause.Kind() & clauses.CompositionRefused) != 0)
                continue;   // a clause SR12 / SR14 refused is dropped, never decoded (the PlacementRefused discipline)
            ReadClause(clause, clauses);
        }
        return clauses;
    }

    /// <summary>Read one clause; a clause node holds exactly one, so the arms are exclusive.
    /// <para>⛔ THE CLOSED §2023:13.16.2 FORMAT-1 CLAUSE LIST has NO arm for its residue. <c>unrecognizedDataClause</c> is an ERROR PRODUCTION,
    /// not a clause, and it is refused, by name, COBOL1941, from <c>Validation/ClosedFormatPass.cs</c>, the ONE place every closed general
    /// format's residue is reported: this reader is NOT reached for every written entry (a level-66 or level-88 entry has none), so an
    /// unrecognized word on <c>88 CN WIBBLE VALUE 1.</c> would be dropped in silence here. The <c>DataClauseKind.Unrecognized</c> BIT is still in
    /// <see cref="EntryClauses.Written"/>: an entry whose only defect is an unrecognized word draws COBOL1941 alone, and one that ALSO violates
    /// a §2023:13.16.3 permitted-set rule draws both.</para>
    /// <para>GLOBAL (§2023:13.18.27) has no arm either: it binds post-build in <c>CallBindExternalAndGlobal</c>, and the §2023:13.16.3 co-clause
    /// rules read it off <see cref="EntryClauses.Written"/>.</para></summary>
    private void ReadClause(Core.DataDescriptionClauseContext clause, EntryClauses clauses)
    {
        if (clause.PictureText() is { } picText) ReadPicture(clause.pictureClause(), picText, clauses);
        else if (clause.basedClause() is not null) clauses.IsBased = true;
        else if (clause.anyLengthClause() is not null) clauses.IsAnyLength = true;
        else if (clause.dynamicLengthClause() is { } dynamicLength) ReadDynamicLength(dynamicLength, clauses);
        else if (clause.externalClause() is { } external) clauses.External = external;
        else if (clause.propertyClause() is { } property)
            // §2023:13.18.42 (OO) — recorded ON THE ITEM, so every later rule asks the entry that
            // carries the clause (the OO pass does not find its subject by FIRST NAME MATCH).
            clauses.Property = new PropertyClauseSpec(
                NoGet: property.NO() is not null && property.GET() is not null,
                NoSet: property.NO() is not null && property.SET() is not null,
                IsFinal: property.FINAL() is not null);
        else if (clause.typedefClause() is { } typedef)
        {
            clauses.IsTypedef = true;
            clauses.TypedefStrong = typedef.STRONG() is not null;
        }
        else if (clause.TypeRefName() is { } typeName)
        {
            clauses.TypeRefName = typeName;
            clauses.ValidationBeforeType = clauses.Validation?.Count ?? 0;
        }
        else if (clause.SameAsTarget() is { } sameAs) ReadSameAs(sameAs, clauses);
        else if (clause.justifiedClause() is not null) clauses.Justified = true;           // JUSTIFIED [RIGHT] (ISO §2023:13.18.32)
        else if (clause.blankWhenZeroClause() is not null) clauses.BlankWhenZero = true;   // BLANK [WHEN] ZERO (ISO §2023:13.18.8)
        else if (clause.syncClause() is { } sync)
            // SYNCHRONIZED/SYNC [LEFT | RIGHT] (ISO §2023:13.18.55.2) — the phrase is kept, never collapsed: §2023:8.5.3.1
            // compares the clause (SynchronizedPhrase).
            clauses.Synchronized = sync.LEFT() is not null ? SynchronizedPhrase.Left
                : sync.RIGHT() is not null ? SynchronizedPhrase.Right
                : SynchronizedPhrase.Unqualified;
        else if (clause.constantRecordClause() is not null) clauses.IsConstantRecord = true;
        else if (clause.selectWhenClause() is { } selectWhen) clauses.SelectWhen = CaptureSelectWhen(selectWhen);
        else if (clause.validationClause() is { } validation)
            // The validation-clauses group (docs/rearchitecture/DESIGN-validate-facility.md), captured as written, the operands resolved in
            // the procedure phase (ValidationClauseScreen.ScreenClauses). A validationClause is an alternation of the group's clauses, so its
            // one child is the clause. PRESENT WHEN and VARYING are the VALIDATE formats: a report group description entry's are the
            // report writer's own rules (reportPresentWhenClause, reportVaryingClause).
            (clauses.Validation ??= []).Add((Antlr4.Runtime.ParserRuleContext)validation.GetChild(0));
        else if (clause.alignedClause() is not null) clauses.IsAligned = true;
        else if (clause.groupUsageClause() is { } groupUsage)
            clauses.GroupUsage = groupUsage.BIT() is not null ? GroupUsage.Bit : GroupUsage.National;
        else if (clause.usageClause() is { } usage)
        {
            // ⛔ EVERY usage clause of the entry is KEPT, not just the last one. The
            // §2023:13.16.2 Format 1 general format prints `[ usage-clause ]` ONCE, so a repeated USAGE
            // clause is non-conforming — and the rule that says so BY NAME for one of them is
            // §2023:13.18.60.3 SR21 (UsageClauseRules.CheckMessageTagExclusivity). Which clause the entry binds is
            // BoundUsageClause's, once all of them are read.
            if (clauses.FirstUsage is null) clauses.FirstUsage = usage;
            else (clauses.ExtraUsages ??= []).Add(usage);
        }
        else if (clause.RedefinesTarget() is { } redefined)
        {
            // Capture the target name only; resolution waits until the forest is built (the target is a
            // prior sibling, but a chain A REDEFINES B REDEFINES C resolves in the post-build pass).
            clauses.RedefinesTargetName = _d.DataNameOperands.RedefinesDataName2(redefined, clauses.Name);
            clauses.RedefinesWritten = redefined;
        }
        else if (clause.valueClause() is { } value) _d.ValueClauses.ReadEntryValue(value, clauses);
        else if (clause.signClause() is { } sign) clauses.OwnSign = SignSpecOf(sign);
        else if (clause.occursClause() is { } occurs)
        {
            // The bounds are evaluated once the entry's item exists and is linked (BindTableBounds):
            // a bound may be a constant-name measuring an entry subordinate to this one.
            clauses.Occurs = occurs;
            if (occurs.INDEXED() is not null)
            {
                clauses.IndexNames.AddRange(clause.IndexNames());
                clauses.IndexNamesWritten.AddRange(clause.IndexNamesWritten());
            }
        }
    }

    private void ReadPicture(Core.PictureClauseContext picture, string text, EntryClauses clauses)
    {
        clauses.PictureText = text;
        clauses.PictureToken = picture.PIC_STRING().Symbol;
        clauses.EditingSpecs = _d.PictureClauses.BuildEditingSpecs(picture, clauses.Where);
        clauses.PictureLocale = _d.PictureClauses.PictureLocaleOf(picture, clauses.Where);
    }

    /// <summary>DYNAMIC LENGTH (§2023:8.5.1.10 / §2023:13.18.19): the structure name and the LIMIT phrase, judged by
    /// <see cref="LengthClauseRules"/>.</summary>
    private void ReadDynamicLength(Core.DynamicLengthClauseContext clause, EntryClauses clauses)
    {
        clauses.IsDynamicLength = true;
        clauses.LengthStructureName = clause.cobolWord()?.GetText();
        clauses.LengthStructureAt = clause.cobolWord();
        // ⛔ integer-1 is read WIDE and bounded LATER, by CobolDynString.MaxSizeOf: §2023:8.5.1.10.1 makes
        // the item's maximum size the smallest of this phrase and the implementor maximum, so a
        // literal past `int` is not "unparseable", it is simply larger than the maximum. Narrowing it
        // HERE would let such a LIMIT fall through to "no bound at all". A literal too wide even for
        // Int128 is larger still; Int128.MaxValue carries it to the same clamp.
        // integer-1 is an integer-n, so an integer constant-name may stand for it (§2023:13.10.3 SR2): the
        // ONE full-width reader returns the digits as the literal wrote them or as the constant holds them.
        // A refused constant is reported there and leaves the LIMIT unread, so the item
        // is not also judged against an invented bound.
        if (clause.integerOperand() is not { } limit
            || _d.IntegerOperands.IntegerOperandText(limit, $"{clauses.Where} DYNAMIC LENGTH LIMIT") is not { } text) return;
        clauses.LengthLimitText = text;
        clauses.LengthLimit = Int128.TryParse(text, out Int128 value) ? value : Int128.MaxValue;
    }

    /// <summary>SAME AS data-name-1 (ISO §2023:13.18.49): the subject copies data-name-1's description via the ONE ExpandTypes/CloneItem
    /// machinery (ExpandSameAs, GR1/GR2). Data-name-1 is read through the ONE data-name-n capture: its qualifiers kept, a special register, a
    /// reference-modifier and a subscript its edition's own rule refuses reported there (§2002:13.16.47.2 SR1; §2014:13.18.49.2 SR1).</summary>
    private void ReadSameAs(Core.DataReferenceContext target, EntryClauses clauses)
    {
        clauses.SameAsWritten = target;
        clauses.SameAs = _d.DataNameOperands.ClauseDataNameSubscripted(target, $"'{clauses.CobolName ?? "FILLER"}' SAME AS", SubscriptedClauseOperand.SameAs,
            _d.DataNameOperands.OperandSubscriptRule("", "", "\"Data-name-1 shall not be subscripted\" (ISO §2014:13.18.49.2 SR1)",
                "\"Data-name-1 shall not be subject to any OCCURS clauses\" (ISO §2023:13.18.49.3 SR1)")).Name;
    }

    /// <summary>The SELECT WHEN clause as written: OTHER, or condition-name-1 with its qualifiers and its integer-literal subscripts
    /// (§2023:5.2.4), captured and screened as every data-name-n clause operand is (<see cref="DataNameOperands.ClauseDataNameSubscripted"/>).</summary>
    private SelectWhenSpec CaptureSelectWhen(Core.SelectWhenClauseContext clause)
    {
        if (clause.dataReference() is not { } reference) return new SelectWhenSpec { At = Edition.Cursor };
        var (name, subscripts) = _d.DataNameOperands.ClauseDataNameSubscripted(reference, "SELECT WHEN", SubscriptedClauseOperand.SelectWhen, "");
        return new SelectWhenSpec { Operand = name, Subscripts = subscripts, At = Edition.Cursor };
    }

    /// <summary>The SIGN clause as written (§2023:13.18.52.1: it "specifies the position and the mode of representation of the operational
    /// sign": LEADING or TRAILING, SEPARATE CHARACTER or not), decoded ONCE for a data
    /// description entry and a report group entry, which write the one general format.</summary>
    internal static SignSpec SignSpecOf(Core.SignClauseContext sign) => new(sign.LEADING() is not null, sign.SEPARATE() is not null);
}
