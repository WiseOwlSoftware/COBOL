// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The MERGE statement (ISO §2023:14.9.24). The phrases and screens it shares with a file SORT are
/// <see cref="SortMergePhraseBinder"/>'s.</summary>
internal sealed class MergeBinder(BinderContext ctx, StatementBindContext host)
{
    private readonly SortMergePhraseBinder _phrases = new(ctx, host);

    /// <summary>Bind MERGE (ISO §2023:14.9.24): SD operand (SR — file-name-1 shall be described in an SD), keys
    /// (GR3 — required; transitive ASC/DESC, statement-order significance), COLLATING (GR5 ≡ SORT GR5), the
    /// REQUIRED ≥2-file USING (the general format), and GIVING / OUTPUT PROCEDURE (GR8/GR12). INPUT PROCEDURE
    /// does not exist for MERGE (general format — the grammar has no such phrase).</summary>
    public BoundStatement BindMerge(Core.MergeStatementContext m)
    {
        var operand = m.mergeFileName().dataReference();
        using var atSubject = ctx.Edition.At(operand);
        _phrases.ScreenDeclarativePlacement(merge: true);   // §2023:14.9.24.3 SR1, the declarative leg
        // TWO verdicts, not one: "no such file-name" is §2023:8.4.2.1, "declared but under an FD"
        // is §2023:14.9.24.3 — and neither is answered by a run-time loud.
        if (!ctx.Validation.ResolveFile(operand, "MERGE", out var file)) return BoundRejected.Reported(ctx.Edition);
        if (!file.IsSortMerge)
        {
            ctx.Validation.RejectStatementOperand($"MERGE file '{file.DisplayName}' is not described in a sort-merge "
                + $"description entry ({ctx.Edition.Edition.CiteRule("§1985:XI.4.1.3 SR2", "§2023:14.9.24.3 SR2", y2002: "§2002:14.8.23.2 SR2", y2014: "§2014:14.9.23.2 SR2")} — file-name-1 shall be described in an SD)");
            return BoundRejected.Reported(ctx.Edition);
        }
        if (SortMergePhraseBinder.RecordLessSd(file)) return new BoundNop();
        return _phrases.MarkRefusedSortMerge(BindMergeOf(m, file), file, null, m.mergeOutputProcedurePhrase()?.procedureName());
    }

    /// <summary>The rest of <see cref="BindMerge"/>, once the SD is resolved.</summary>
    private BoundStatement BindMergeOf(Core.MergeStatementContext m, FileModel file)
    {
        var keys = new List<BoundSortMergeKey>();
        foreach (var phrase in m.mergeKeyPhrase())
            if (!_phrases.SortAddFileKeys(phrase.DESCENDING() is not null, phrase.dataReferenceList(), file, keys, SortKeyRules.Merge))
                return BoundRejected.Reported(ctx.Edition);   // reported by SortAddFileKeys
        if (SortMergePhraseBinder.SortRecordOf(file) is null)   // after the keys, for the reason BindSort gives
            return new BoundUnsupported($"MERGE '{file.DisplayName}' without a usable SD record (Tier-C byte island, deferred)");

        var (collating, collErr) = _phrases.SortBindCollating(m.sortCollatingPhrase(), merge: true);
        if (collErr is { } ce) return ce;

        var usingFiles = new List<NamedFile>();
        if (!_phrases.SortMapIoFiles(m.mergeUsingPhrase().dataReferenceList(), usingFiles, merge: true, giving: false))
            return BoundRejected.Reported(ctx.Edition);   // SortMapIoFiles REPORTED
        if (usingFiles.Count < 2)
        {
            ctx.Validation.RejectStatementOperand("MERGE requires at least two USING files ("
                + $"{EditionInfo.Designated(ctx.Edition.Edition.Cite("§1985:XI.4.1.2", "§2023:14.9.24.2", y2002: "§2002:14.8.23.1", y2014: "§2014:14.9.23.1"))} general format — USING file-name-2 {{file-name-3}}…)");   
            return BoundRejected.Reported(ctx.Edition);
        }

        var givingFiles = new List<NamedFile>();
        if (m.mergeGivingPhrase() is { } gp && !_phrases.SortMapIoFiles(gp.dataReferenceList(), givingFiles, merge: true, giving: true))
            return BoundRejected.Reported(ctx.Edition);   // SortMapIoFiles REPORTED
        PcRange? outputProc = null;
        if (m.mergeOutputProcedurePhrase() is { } opp)
        {
            if (_phrases.SortRange(opp.procedureName(), "MERGE OUTPUT PROCEDURE", "§2023:14.9.24.2") is not { } opr)
                return BoundRejected.Reported(ctx.Edition);   // reported by the ONE procedure-name resolution
            outputProc = opr;
            _phrases.CheckSegmentation(opp, opr, "MERGE", "§1985:XVI.3.3.3");
        }
        if (givingFiles.Count == 0 && outputProc is null)
        {
            ctx.Validation.RejectStatementOperand("MERGE requires {OUTPUT PROCEDURE | GIVING} "
                + $"({ctx.Edition.Edition.CiteRule("§1985:XI.4.1.2", "§2023:14.9.24.2", y2002: "§2002:14.8.23.1", y2014: "§2014:14.9.23.1")} general format)");   
            return BoundRejected.Reported(ctx.Edition);
        }
        // SR7 — "File-names shall not be repeated within the MERGE statement": over file-name-1 (an SD,
        // which SortMapIoFiles has already barred from USING / GIVING), file-name-2/3 and file-name-4 together, by FILE
        // — `USING F1 F1`, `USING F1 F2 GIVING F1` and `GIVING F3 F3` are each one name written twice.
        var written = new HashSet<FileModel>(ReferenceEqualityComparer.Instance);
        foreach (var f in usingFiles.Concat(givingFiles))
            if (!written.Add(f.File))
            {
                using var atRepeated = ctx.Edition.At(f.Written);
                ctx.Validation.RejectStatementOperand($"MERGE file '{f.File.DisplayName}' is repeated: "
                    + ctx.Edition.Edition.Cite("\"File-names must not be repeated within the MERGE statement\" (§1985:XI.4.1.3 SR7)",
                        "\"File-names shall not be repeated within the MERGE statement\" (ISO §2023:14.9.24.3 SR7)",
                        y2002: "\"File-names shall not be repeated within the MERGE statement\" (ISO §2002:14.8.23.2 SR7)",
                        y2014: "\"File-names shall not be repeated within the MERGE statement\" (ISO §2014:14.9.23.2 SR7)"));
                return BoundRejected.Reported(ctx.Edition);
            }
        if (!_phrases.ScreenSameClauses(file, usingFiles, givingFiles, merge: true)) return BoundRejected.Reported(ctx.Edition);   // SR11
        if (!_phrases.ScreenMultipleFileReels(file, usingFiles, givingFiles)) return BoundRejected.Reported(ctx.Edition);         // §1985:XI.4.1.3 SR6
        if (!_phrases.ScreenIndexedGivingKey(keys, givingFiles, merge: true)) return BoundRejected.Reported(ctx.Edition);         // SR10
        if (!_phrases.ScreenTransferRecordSizes(file, usingFiles, givingFiles, merge: true)) return BoundRejected.Reported(ctx.Edition);   // SR3, SR12
        // VCR 27 (2014→2023): a MERGE newly PROHIBITED inside another MERGE's output procedure / a file-SORT's input
        // or output procedure (§2023:14.9.24; Annex E.2 item 20) is the ≥2023 static diagnostic COBOL1572 — a
        // procedure-range cross-pass in VersionConformancePass.GateSortMergeProcedures (the paragraph-pc ranges are
        // available on this BoundMerge/BoundSort). Below 2023 the runtime EC-SORT-MERGE-ACTIVE raise in
        // CobolSort.Init covers the dynamic case when checking is enabled.
        return new BoundMerge(file, keys, collating, [.. usingFiles.Select(f => f.File)], [.. givingFiles.Select(f => f.File)], outputProc, _phrases.SortVaryingOf(file), ctx.SourceLine(m));
    }
}
