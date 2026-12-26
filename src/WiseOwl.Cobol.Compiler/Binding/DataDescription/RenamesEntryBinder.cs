// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// The level-66 entry (ISO §2023:13.18.45, the RENAMES clause): the alias item it declares on its record, and where the entry may stand (SR2).
/// What its operands may be and where its window may lie (SR3 to SR6, SR8, SR10, SR11) is asked beside their resolution
/// (<see cref="Passes.ResolveRedefinesPass"/>).
/// </summary>
internal sealed class RenamesEntryBinder(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>Bind a level-66 RENAMES entry (ISO §2023:13.18.45): a re-grouping alias <c>RENAMES from [THRU thru]</c>
    /// over a contiguous sibling run of the owning record. It adds no storage (SR2/SR3) — it is attached to the
    /// owning record's <see cref="DataItem.Renames66"/> list (not <see cref="DataItem.Children"/>) and registered for
    /// reference resolution; the FROM/THRU operands are resolved by the post-build pass.
    /// <para>Returns the alias item, or null when the entry is too malformed to build one. The RETURN is what
    /// <c>BindEntries</c> hands a following level-88 entry as "the entry describing the item" (ISO §2023:13.16.3
    /// SR24), so the alias reaches exclusion b) instead of being stepped over.</para></summary>
    internal DataItem? BindRenames(Core.DataDescriptionEntryContext entry, DataItem? owner)
    {
        var rc = entry.dataDescriptionBody().renamesClause();
        if (rc is null || entry.dataName()?.GetText() is not { } name || owner is null) return null;
        bool thru = rc.THRU() is not null || rc.THROUGH() is not null;
        // data-name-2 / data-name-3 through the ONE screened data-name-n capture: §2023:13.18.45.3 SR7 — "Data-name-2 and
        // data-name-3 shall not be subscripted" — which a bare-word capture would satisfy only by dropping the
        // subscript in silence.
        var fromOperand = _d.DataNameOperands.ClauseDataName(rc.dataReference(0), $"'{name}' RENAMES", _d.DataNameOperands.OperandSubscriptRule("", "\"Neither data-name-2 nor data-name-3 may have an OCCURS clause in its data description entry nor be subordinate to an item that has an OCCURS clause\" (ISO §2002:13.16.43.2 SR3)", "\"Data-name-2 and data-name-3 shall not be subscripted\" (ISO §2014:13.18.45.2 SR7)", "\"Data-name-2 and data-name-3 shall not be subscripted\" (ISO §2023:13.18.45.3 SR7)"));
        WrittenDataName? thruOperand = thru && rc.dataReference().Length > 1
            ? _d.DataNameOperands.ClauseDataName(rc.dataReference(1), $"'{name}' RENAMES … THRU", _d.DataNameOperands.OperandSubscriptRule("", "\"Neither data-name-2 nor data-name-3 may have an OCCURS clause in its data description entry nor be subordinate to an item that has an OCCURS clause\" (ISO §2002:13.16.43.2 SR3)", "\"Data-name-2 and data-name-3 shall not be subscripted\" (ISO §2014:13.18.45.2 SR7)", "\"Data-name-2 and data-name-3 shall not be subscripted\" (ISO §2023:13.18.45.3 SR7)"))
            : null;
        var item = new DataItem
        {
            Level = 66,
            DeclaredAt = Edition.Cursor,
            CobolName = name,
            WrittenName = CobolWordRule.WrittenSpelling(entry.dataName(), name),
            ClrName = DataItem.Sanitize(name),
            Renames = new RenamesInfo
            {
                // The base word AND its IN/OF qualifiers (`SUB-GRP-1 OF GRP` — NC252A RENAMES-TEST-2). The
                // qualifiers are kept, not dropped as "redundant inside the owning record", which they are only
                // when the base word is unique there; with two same-named items in the record they are what
                // §2023:8.4.2.2.3 SR1 requires, and dropping them would bind the first-declared.
                FromOperand = fromOperand,
                ThruOperand = thruOperand,
            },
        };
        item.Uid = _d.TakeUid();
        item.Parent = owner;        // owning record — an alias sibling, NOT a storage child
        owner.Renames66.Add(item);
        Symbols.DataNames.EnterDataItem(item);
        _d.Words.DeclareUserWord(name, UserWordKind.DataName);   // §2023:8.3.2.2 — the one declaration funnel
        // A TYPEDEF template's alias is NOT globally referenceable (§2023:13.18.58.4 GR1 — its name "may be referenced only
        // as [a] subordinate item of groups defined using the type-name"); the clone on each such group is.
        if (!owner.IsTypedef) _d.RegisterName(item);
        return item;
    }

    /// <summary>§2023:13.18.45.3 SR2 — "All RENAMES entries referring to data items within a given record shall immediately
    /// follow the last data description entry of the associated record description entry." Asked by <c>BindEntries</c>,
    /// the only place the entry ORDER exists. A level-66 entry needs an open associated record in this section (a
    /// level-77 item is no record description entry, and a constant entry ends the record before it),
    /// and once a record's RENAMES entries have begun no level 02-49 entry may follow before the next record.</summary>
    internal void ScreenRenamesPlacement(DataItem? associatedRecord, string aliasName)
    {
        if (associatedRecord is { Level: not 77 }) return;
        Edition.Error(DiagnosticCatalog.RenamesEntryRule,
            $"'{aliasName}': the RENAMES entry follows "
            + (associatedRecord is null
                ? "no record description entry it can belong to (none precedes it in this section, or a constant entry ended it)"
                : "a level-77 item, which is not a record description entry")
            + " " + Edition.Edition.Cite(
                "(§1985:VI.5.11.3 SR2: \"All RENAMES entries referring to data items within a given logical record must immediately follow the last data description entry of the associated record description entry.\")",
                "(ISO §2023:13.18.45.3 SR2: \"All RENAMES entries referring to data items within a given record shall "
                + "immediately follow the last data description entry of the associated record description entry.\")",
                y2002: "(ISO §2002:13.16.43.2 SR2: \"All RENAMES entries referring to data items within a given record shall "
                + "immediately follow the last data description entry of the associated record description entry.\")",
                y2014: "(ISO §2014:13.18.45.2 SR2: \"All RENAMES entries referring to data items within a given record shall "
                + "immediately follow the last data description entry of the associated record description entry.\")"));
    }

    /// <summary>SR2's other half: an entry that continues a record whose RENAMES entries have already begun.</summary>
    internal void ScreenEntryAfterRenames(string? entryName)
    {
        Edition.Error(DiagnosticCatalog.RenamesEntryRule,
            $"'{entryName ?? "FILLER"}': a data description entry follows the RENAMES entries of its record "
            + Edition.Edition.Cite(
                "(§1985:VI.5.11.3 SR2: \"All RENAMES entries referring to data items within a given logical record must immediately follow the last data description entry of the associated record description entry.\")",
                "(ISO §2023:13.18.45.3 SR2: \"All RENAMES entries referring to data items within a given record shall immediately "
                + "follow the last data description entry of the associated record description entry.\")",
                y2002: "(ISO §2002:13.16.43.2 SR2: \"All RENAMES entries referring to data items within a given record shall immediately "
                + "follow the last data description entry of the associated record description entry.\")",
                y2014: "(ISO §2014:13.18.45.2 SR2: \"All RENAMES entries referring to data items within a given record shall immediately "
                + "follow the last data description entry of the associated record description entry.\")"));
    }
}
