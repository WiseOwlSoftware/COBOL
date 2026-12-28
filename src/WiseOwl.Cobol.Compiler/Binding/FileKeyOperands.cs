// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The operands of a file control entry: one <see cref="FileKeyOperand"/> per operand each <see cref="FileKeyRole"/>
/// contributes, which <see cref="FileControlKeyScreen.Screen"/> asks its rows of.</summary>
internal static class FileKeyOperands
{
    /// <summary>One operand per data-name-2 of a SOURCE phrase, in the order specified; the
    /// SUPPRESS WHEN operand rides the first only, so SR7 is asked once per clause.</summary>
    private static IEnumerable<FileKeyOperand> SourceOperands(FileKeyRole role, string face, RecordKeySource source,
                                                              SuppressWhenOperand? suppressWhen, int ordinal, EditionInfo edition, FileKeyPositions placed)
    {
        for (int k = 0; k < source.Operands.Count; k++)
        {
            var op = source.Operands[k];
            yield return new FileKeyOperand(role, face, op.Operand.Name, op.Item, op.At, edition,
                SuppressWhen: k == 0 ? suppressWhen : null, Ordinal: ordinal, Source: source, SourceIndex: k, Subscripts: op.Subscripts,
                Refused: op.Refused, Placed: placed);
        }
    }

    /// <summary>The operands a role contributes to the entry. A RECORD KEY or ALTERNATE RECORD KEY clause written
    /// with a SOURCE phrase contributes one operand per data-name-2 (<see cref="SourceOperands"/>), so a rule about
    /// the clause rather than the operand tests <see cref="FileKeyOperand.IsClauseHead"/> or it reports once per
    /// data-name-2. Otherwise the prime and relative roles contribute exactly one operand, with a null name when the
    /// clause is absent, which is what lets an absence rule and an operand rule be the same kind of row.</summary>
    internal static IEnumerable<FileKeyOperand> Operands(FileModel file, FileKeyRole role, EditionInfo edition)
    {
        var placed = new FileKeyPositions(file);
        switch (role)
        {
            case FileKeyRole.PrimeRecordKey:
                // A SOURCE-phrase clause contributes its data-name-2 operands; an absent clause, one operand with a
                // null name (which every prime-key row of FileControlKeyRules tests; the clause's absence is RequiredClauses' subject).
                if (file.RecordKeySource is { } pks)
                    foreach (var op in SourceOperands(role, "RECORD KEY", pks, null, 0, edition, placed)) yield return op;
                else
                    yield return new FileKeyOperand(role, "RECORD KEY", file.RecordKeyOperand?.Name, file.PrimeKey?.Item,
                        file.RecordKeyAt, edition, Subscripts: file.RecordKeySubscripts, Refused: file.RecordKeyRefused, Placed: placed);
                break;
            case FileKeyRole.AlternateRecordKey:
                // The clauses as written, not FileModel.AlternateKeys: a clause whose data-name-1 resolved to
                // nothing is absent from the resolved list, and that is precisely the case SR2 speaks about.
                for (int i = 0; i < file.AlternateKeyNames.Count; i++)
                {
                    var alt = file.AlternateKeyNames[i];
                    if (alt.Source is { } aks)
                        foreach (var op in SourceOperands(role, "ALTERNATE RECORD KEY", aks, alt.SuppressWhen, i, edition, placed)) yield return op;
                    else
                        yield return new FileKeyOperand(role, "ALTERNATE RECORD KEY", alt.Operand.Name, alt.Item, alt.At, edition,
                            SuppressWhen: alt.SuppressWhen, Ordinal: i, Subscripts: alt.Subscripts, Refused: alt.Refused, Placed: placed);
                }
                break;
            case FileKeyRole.RelativeKey:
                yield return new FileKeyOperand(role, "RELATIVE KEY", file.RelativeKeyOperand?.Name, file.RelativeKeyItem,
                    file.RelativeKeyAt, edition, Refused: file.RelativeKeyRefused);
                break;
            case FileKeyRole.Entry:
                // Exactly one, with no name and no item: the entry is the subject, and the rows on this role
                // read the FileModel. The cursor is the entry's own, which is where a rule about the entry's
                // format has to report: no single clause is the violation.
                yield return new FileKeyOperand(role, "file control entry", null, null, file.EntryAt, edition);
                break;
            case FileKeyRole.ClauseBeyondAssign:
                // One per clause the entry writes besides SELECT and ASSIGN, as written and where: the
                // name is the clause's own text, and there is no item.
                foreach (var clause in file.BeyondAssign)
                    yield return new FileKeyOperand(role, "file control entry", clause.Written, null, clause.At, edition);
                break;
        }
    }
}
