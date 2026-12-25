// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

namespace WiseOwl.Cobol.Compiler.Binding;

public sealed partial class DataBinder
{
    /// <summary>The SELECT WHEN clause as written: OTHER, or condition-name-1 with its qualifiers and its integer-literal subscripts
    /// (§2023:5.2.4), captured and screened as every data-name-n clause operand is (<see cref="ClauseDataNameSubscripted"/>).</summary>
    private SelectWhenSpec CaptureSelectWhen(Core.SelectWhenClauseContext clause)
    {
        if (clause.dataReference() is not { } reference) return new SelectWhenSpec { At = Edition.Cursor };
        var (name, subscripts) = ClauseDataNameSubscripted(reference, "SELECT WHEN", SubscriptedClauseOperand.SelectWhen, "");
        return new SelectWhenSpec { Operand = name, Subscripts = subscripts, At = Edition.Cursor };
    }

    /// <summary>Record the SELECT WHEN clause of one data description entry (ISO §2023:13.18.51; ISO/IEC 1989:2002 §13.16.49) on the item.
    /// SR1 — <i>"A SELECT WHEN clause may be specified only at the 01 level of a record description entry in the file, linkage,
    /// local-storage, or working-storage section."</i> — is the only rule an entry can answer alone; a clause that breaks it, by its level or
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
        Edition.Error(DiagnosticCatalog.SelectWhenClauseViolation,
            $"SELECT WHEN is written in data description entry '{item.DisplayName}', "
            + (item.Level == 1 ? "which is not in the file, linkage, local-storage or working-storage section" : $"whose level number is {item.Level:00}")
            + ": a SELECT WHEN clause may be specified only at the 01 level of a record description entry in one of those sections "
            + $"({RecordFormatCitations.SelectWhen(Edition.DialectLevel, "SR1")})");
    }
}
