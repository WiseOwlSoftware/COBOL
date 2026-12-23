// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The CheckValuePlacement pass (TypesExpanded to TypesExpanded): the rules of the VALUE clause that ask where in the record
/// the clause stands, for every format that has such a rule.
/// </summary>
/// <remarks>
/// <para><b>The rules.</b> §2023:13.18.63.3 SR12 (format 1): "The VALUE clause shall not be specified in a data
/// description entry that contains a REDEFINES clause or in an entry that is subordinate to an entry containing a
/// REDEFINES clause." SR16 carries it, unqualified, into format 2: "Syntax rules 10, 11,12,13,14,and 15 above
/// apply." SR25 is the condition-name twin over a different ancestor: "A format 3, 4, or 5 VALUE clause shall not
/// be specified in any data description entry that contains the CONSTANT RECORD clause, or in any data description
/// entry subordinate to a data description entry that contains the CONSTANT RECORD clause." All ask one question, whether
/// the entry or an entry it is subordinate to carries clause K, of one ancestor chain.</para>
///
/// <para><b>Which formats reach which rule.</b> SR12 governs formats 1 and 2 only
/// (SR24 imports SRs 10 and 17 into format 3, never SR12), so a level-88 under a REDEFINES entry is legal and is
/// not screened here. SR25's format-4 leg is vacuous: a report group description entry admits
/// no CONSTANT RECORD clause; its format-5 leg is screened with format 3's, a content-validation entry being a level-88 entry
/// too. The format 1 VALUEs of a CONSTANT RECORD's own entries are the record's content (the CONSTANT RECORD clause,
/// §2023:13.18.15) and stay legal.</para>
///
/// <para>⛔ <b>SR12 bars the redefining entry, never the redefined one.</b> The entry a REDEFINES clause names keeps
/// its VALUE, so the predicate is the written clause on the subject or an ancestor (<see cref="DataItem.RedefinesTargetName"/>),
/// never the storage fact <see cref="DataItem.RedefinesTarget"/>: the file section's implicit redefinitions
/// (§2023:13.18.33.4 GR3) and a SAME RECORD AREA record (§2023:12.4.6.4.4 GR2) write no clause and are not SR12's subject,
/// and a clause whose operand did not resolve is still a clause.</para>
///
/// <para><b>Asked of the composed entry.</b> A TYPE clause (§2023:13.18.57.4 GR1) and a SAME AS clause (§2023:13.18.49.4 GR1) act
/// "as though" the description they name "had been coded in place", so a VALUE or a level-88 entry they bring in stands under
/// the ancestors of the entry that wrote the clause. A violation wholly inside a type declaration is reported there
/// once, not again at each entry of the type (<see cref="DataItem.IsCopiedUnder"/>).</para>
/// </remarks>
internal sealed class CheckValuePlacementPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "CheckValuePlacement";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.TypesExpanded;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.TypesExpanded;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <inheritdoc/>
    public void Run(DataBinder binder)
    {
        foreach (var item in binder.CompositionForest())
        {
            if (item.RawValue is not null || item.TableValues is not null) ScreenItemValue(binder, item);
            ScreenConditions(binder, item);
        }
    }

    /// <summary>§2023:13.18.63.3 SR12/SR16: a format 1 or format 2 VALUE clause of <paramref name="item"/>.</summary>
    private static void ScreenItemValue(DataBinder binder, DataItem item)
    {
        if (EntryWithClause(item, static n => n.RedefinesTargetName is not null) is not { } redefining
            || redefining.IsCopiedUnder(item.ReferenceSite)) return;
        var sink = binder.Edition;
        using var _ = sink.At(item.ReferenceSite);
        sink.Error(DiagnosticCatalog.ValueClausePlacement, $"data item '{item.DisplayName}': the VALUE clause shall not be specified "
            + (ReferenceEquals(redefining, item)
                ? "in a data description entry that contains a REDEFINES clause"
                : $"in an entry subordinate to '{redefining.DisplayName}', which contains a REDEFINES clause")
            + " (" + sink.Edition.CiteRule("§1985:VI.5.10.3 SR9",
                $"§2023:13.18.63.3 SR12{(item.TableValues is not null ? ", applied to format 2 by SR16" : "")}",
                // 2002 and 2014 state the rule once for formats 1 and 2.
                y2002: "§2002:13.16.61.2 SR10", y2014: "§2014:13.18.63.2 SR11") + ") — the redefined entry "
            + $"'{redefining.RedefinesTargetDisplayName}' is the one that may carry an initial value{Via(item, item.ValueCopiedFrom is not null)}");
    }

    /// <summary>§2023:13.18.63.3 SR25: the format 3 (condition-name) and format 5 (content-validation) VALUE clauses of the
    /// level-88 entries of <paramref name="variable"/>.</summary>
    private static void ScreenConditions(DataBinder binder, DataItem variable)
    {
        var contentEntries = variable.Validation?.ContentEntries;
        if (variable.Own88s.Count == 0 && contentEntries is not { Count: > 0 }) return;
        if (EntryWithClause(variable, static n => n.IsConstantRecord) is not { } constantRecord
            || constantRecord.IsCopiedUnder(variable.ReferenceSite)) return;

        // A content-validation entry that writes a condition-name is in both lists.
        foreach (var condition in variable.Own88s)
            Refuse(condition, contentEntries is not null && contentEntries.Any(e => ReferenceEquals(e.Values, condition)));
        foreach (var entry in contentEntries ?? [])
            if (entry.Values.Name.Length == 0) Refuse(entry.Values, format5: true);

        void Refuse(Condition88 condition, bool format5)
        {
            var sink = binder.Edition;
            bool copied = condition.ClonedFrom is not null;
            using var _ = copied ? sink.At(variable.ReferenceSite) : sink.At(condition.DeclaredAt);
            string subject = condition.Name.Length == 0 ? $"the content-validation entry of '{variable.DisplayName}'"
                : $"condition-name '{condition.Name}'";
            sink.Error(DiagnosticCatalog.ValueClausePlacement, $"{subject}: a format {(format5 ? 5 : 3)} VALUE "
                + "clause shall not be specified in any data description entry subordinate to '"
                + $"{constantRecord.DisplayName}', which contains the CONSTANT RECORD clause ("
                + sink.Edition.CiteRuleFrom2014("§2014:13.18.63.2 SR9", "§2023:13.18.63.3 SR25") + $"){Via(variable, copied)}");
        }
    }

    /// <summary>The clause that tells the user which entry to edit when <paramref name="item"/> or, for the subject of a TYPE or
    /// SAME AS clause itself, the clause at fault (<paramref name="clauseCopied"/>) was copied in.</summary>
    private static string Via(DataItem item, bool clauseCopied) =>
        item.ViaReference is { Length: > 0 } via ? via
        : clauseCopied ? $" — part of the description '{item.DisplayName}' copies in through its TYPE or SAME AS clause"
        : "";

    /// <summary>The subject itself or the nearest entry it is subordinate to that satisfies
    /// <paramref name="carries"/>.</summary>
    private static DataItem? EntryWithClause(DataItem subject, Func<DataItem, bool> carries)
    {
        for (DataItem? n = subject; n is not null; n = n.Parent)
            if (carries(n)) return n;
        return null;
    }
}
