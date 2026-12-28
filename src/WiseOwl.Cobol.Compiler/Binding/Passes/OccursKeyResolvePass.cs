// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The OccursKeyResolve pass of the per-unit resolve pipeline (OccursResolved to OccursResolved).
/// </summary>
/// <remarks>
/// <para><b>Placement in the pipeline.</b>
/// The OCCURS KEY phrase (§2023:13.18.38.3 SR3) resolved once through the §2023:8.4.2.2 resolver, qualifiers and all, after the forest and every TYPEDEF clone exist, before SEARCH ALL / the table SORT read it.
/// </para>
/// </remarks>
internal sealed class OccursKeyResolvePass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "OccursKeyResolve";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.OccursResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.OccursResolved;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.OccursKeys;

    /// <summary>Post-build OCCURS KEY pass: resolve every data-name-2 of every table's KEY phrase
    /// once, into <see cref="OccursSpec.ResolvedKeys"/>, which SEARCH ALL and the table SORT then read.
    /// <para>From 2002 the candidates are the table's own subtree (<see cref="NameTables.SymbolTable.IdentifyRegionOperand"/>);
    /// below 2002 they are the whole scope's, and the survivor is then required to lie in the table (ISO
    /// §2023:13.18.38.3 SR3, "The first specification of
    /// data-name-2 shall be the name of either the entry containing the OCCURS clause or an entry subordinate to
    /// the entry containing the OCCURS clause. Subsequent specification of data-name-2 shall be subordinate to the
    /// entry containing the OCCURS clause"). They are narrowed by the written qualifiers through the one §2023:8.4.2.2
    /// matcher and counted by the one ambiguity verdict (§2023:8.4.2.2.3 SR1). A key that identifies nothing there is SR3's error,
    /// COBOL2353, without it an unknown key would compile clean and the table SORT would
    /// quietly do nothing. The subtree walk, not the name index, because a TYPEDEF clone's members are off the
    /// index and each clone must bind its own key (§2023:13.18.58.4 GR1), exactly as its DEPENDING ON does.</para></summary>
    public void Run(DataBinder binder)
    {
        foreach (var table in binder.Forests.ClauseResolutionForest())
        {
            if (table.OccursSpec is not { Keys.Count: > 0 } spec) continue;
            using var _ = binder.Edition.At(table, DataClauseKind.Occurs);
            string subject = table.DisplayName;
            spec.ResolvedKeys.Clear();
            spec.NamedKeys.Clear();
            var names = new RegionNames(table);
            for (int i = 0; i < spec.Keys.Count; i++)
            {
                var key = spec.Keys[i];
                string written = key.Written;
                // The phrase as the program wrote it: ASCENDING or DESCENDING names the KEY phrase of ISO
                // §2023:13.18.38.2, so a diagnostic about the key never opens with an elided OCCURS.
                string keyPhrase = $"OCCURS {(key.Descending ? "DESCENDING" : "ASCENDING")} KEY IS";
                var within = binder.Symbols.IdentifyRegionOperand(names, key.Operand);
                DataItem? item = binder.Uniqueness.UniqueOrReportAmbiguous(within, $"{keyPhrase} data-name-2 of '{subject}'", written,
                    out bool ambiguous);
                // Below 2002 the candidates are the whole scope's, and the one that survives may lie outside the table.
                if (item is not null && !DataForests.IsWithinRegion(item, table)) item = null;
                if (item is null && !ambiguous)
                    binder.Edition.Error(DiagnosticArms.OccursKeyNotWithinTable.NoDataItemNamedItselfSubordinate, keyPhrase, written,
                        subject, key.Operand.Qualifiers.Count > 0 ? "under the written qualifiers " : "");
                else if (i > 0 && ReferenceEquals(item, table))
                {
                    binder.Edition.Error(DiagnosticArms.OccursKeyNotWithinTable.OnlyFirstKeyDataNameMay, keyPhrase, written, subject);
                    item = null;
                }
                spec.NamedKeys.Add(item);
                if (item is not null && OccursKeyItemFault(table, item, binder.Edition.Edition) is { } fault)
                {
                    binder.Edition.Error(DiagnosticArms.OccursKeyItemNotAdmitted.Message2, keyPhrase, written, subject, fault);
                    item = null;
                }
                spec.ResolvedKeys.Add(item);
            }
        }
    }

    /// <summary>What a resolved KEY data-name-2 may be: §2023:13.18.38.3's four constraints on the item,
    /// asked once the name has resolved within the table (SR3, above). Null when the key is admitted; otherwise the
    /// broken rule, quoted. Each one exists because a key must have exactly one ordered value per table element for
    /// SEARCH ALL and the table SORT to mean anything:
    /// <list type="bullet">
    /// <item>SR4, "If data-name-2 is subordinate to an alphanumeric group item, bit group item, national group item,
    /// or strongly-typed group item that is subordinate to the entry containing the OCCURS clause, that group item
    /// shall not contain an OCCURS clause": no table may sit between the table and its key. The rule's own list of
    /// group kinds is asked (<see cref="ItemCategory.GroupKindsOf"/>), so a group that is only a variable-length
    /// group is not named by it.</item>
    /// <item>SR6, "The data item identified by data-name-2 shall not contain an OCCURS clause except when
    /// data-name-2 is the subject of the entry".</item>
    /// <item>SR8, "The KEY phrase shall not be specified for a data item of class boolean, message-tag, object, or
    /// pointer" (<see cref="ItemCategory.IsBooleanMessageTagObjectOrPointer"/>).</item>
    /// <item>SR9, "Data-name-2 shall not reference a variable-length group", §2023:8.5.1.12.1's "group item whose data
    /// description has at least one dynamic-length elementary item or dynamic-capacity table as a subordinate
    /// item".</item>
    /// </list>
    /// <para>below 2002 SR4 is wider. §1985:VI.5.8.3 SR12, "There must not be any entry that
    /// contains an OCCURS clause between the descriptions of the data items identified by the data-names in the KEY IS
    /// phrase and the subject of the entry", bars ANY entry with an OCCURS clause written between the subject and a
    /// key's entry, whether or not the key lies under it; the narrowing to a group in the key's own hierarchy
    /// (the walk below) is ISO/IEC 1989:2002's change (§2002:F.2, item 84). So at 85 the entries are asked in source order
    /// (<see cref="OccursEntryBetween"/>) and that walk replaces the hierarchy one, which it contains.</para></summary>
    private static string? OccursKeyItemFault(DataItem table, DataItem key, EditionInfo edition)
    {
        if (edition.OccursKeyBarsInterveningTable && OccursEntryBetween(table, key) is { } between)
            return $"'{between.DisplayName}', an entry that contains an OCCURS clause, is written between the "
                + $"table entry and the key's entry '{key.DisplayName}' — \"There must not be any entry that contains "
                + "an OCCURS clause between the descriptions of the data items identified by the data-names in the KEY IS "
                + "phrase and the subject of the entry\" (§1985:VI.5.8.3 SR12)";
        const GroupKinds Sr4Kinds = GroupKinds.Alphanumeric | GroupKinds.Bit | GroupKinds.National | GroupKinds.StronglyTyped;
        // SR4 asks about a group between the table entry and its key. When the key is the table (SR6 admits that), no group
        // lies between them: key.Parent is already above the table, so the walk below would never meet it and would
        // charge the key with any OCCURS group that merely encloses the table (a table inside outer OCCURS 2).
        for (DataItem? g = ReferenceEquals(key, table) || edition.OccursKeyBarsInterveningTable ? null : key.Parent;
             g is not null && !ReferenceEquals(g, table); g = g.Parent)
            if (g.IsTable && (ItemCategory.GroupKindsOf(g) & Sr4Kinds) != 0)
                return $"the key is subordinate to '{g.DisplayName}', a group within the table that contains an "
                    + "OCCURS clause — \"If data-name-2 is subordinate to an alphanumeric group item, bit group item, "
                    + "national group item, or strongly-typed group item that is subordinate to the entry containing the "
                    + "OCCURS clause, that group item shall not contain an OCCURS clause\" "
                    + $"({edition.CiteRuleFrom2002("§2002:13.16.36.2 SR4", "§2023:13.18.38.3 SR4", y2014: "§2014:13.18.38.2 SR4")})";
        if (!ReferenceEquals(key, table) && key.IsTable)
            return "the key's own entry contains an OCCURS clause — \"The data item identified by data-name-2 "
                + edition.Cite("must not contain an OCCURS clause except when data-name-2 is the subject of the entry\" (§1985:VI.5.8.3 SR11)",
                    "shall not contain an OCCURS clause except when data-name-2 is the subject of the entry\" (ISO §2023:13.18.38.3 SR6)",
                    y2002: "shall not contain an OCCURS clause except when data-name-2 is the subject of the entry\" (ISO §2002:13.16.36.2 SR6)",
                    y2014: "shall not contain an OCCURS clause except when data-name-2 is the subject of the entry\" (ISO §2014:13.18.38.2 SR6)");
        if (ItemCategory.IsBooleanMessageTagObjectOrPointer(key))
        {
            // The message-tag class is COBOL-2023's; the earlier editions' rule does not name it.
            string classes = edition.Choose("boolean, object, or pointer", "boolean, message-tag, object, or pointer",
                y2002: "boolean, object, or pointer", y2014: "boolean, object, or pointer");
            return $"the key is a data item of class {classes} — \"The KEY phrase shall not be specified for a data item of "
                + $"class {classes}\" ({edition.CiteRuleFrom2002("§2002:13.16.36.2 SR8", "§2023:13.18.38.3 SR8", y2014: "§2014:13.18.38.2 SR8")})";
        }
        if (ItemCategory.GroupKindsOf(key).HasFlag(GroupKinds.VariableLength))
            return $"the key is a variable-length group ({edition.CiteRuleFrom2014("§2014:8.5.1.9", "§2023:8.5.1.12.1")}) — \"Data-name-2 shall not reference a "
                + $"variable-length group\" ({edition.CiteRuleFrom2014("§2014:13.18.38.2 SR9", "§2023:13.18.38.3 SR9")})";
        return null;
    }

    /// <summary>The first entry that contains an OCCURS clause and is written between <paramref name="table"/> (the subject)
    /// and <paramref name="key"/>'s entry, in source order (a pre-order walk of the table's subtree that stops when it
    /// reaches the key) or null when the key is the table itself, is never reached, or nothing between has one.
    /// The table's and the key's own entries are not "between" (the key's own OCCURS is SR11's, §2023:13.18.38.3 SR6's).</summary>
    private static DataItem? OccursEntryBetween(DataItem table, DataItem key)
    {
        if (ReferenceEquals(key, table)) return null;
        DataItem? firstWithOccurs = null;
        bool Walk(DataItem parent)
        {
            foreach (var child in parent.Children)
            {
                if (ReferenceEquals(child, key)) return true;
                if (firstWithOccurs is null && child.IsTable) firstWithOccurs = child;
                if (Walk(child)) return true;
            }
            return false;
        }
        return Walk(table) ? firstWithOccurs : null;
    }
}
