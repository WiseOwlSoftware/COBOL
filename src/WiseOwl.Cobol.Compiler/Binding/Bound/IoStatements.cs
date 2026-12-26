// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>The files an input-output statement operates on, and the one input-output operation a statement is (ISO §2023:9.1.13.1).</summary>
internal static class IoStatements
{
    // ── Source 1: the statement SHAPE ────────────────────────────────────────────────────────────────────────

    /// <summary>The files an I-O statement touches (§2023:9.1.13.1 — every I-O verb is an I-O operation, including UNLOCK
    /// (§2023:14.9.47) and the DELETE statement's FILE format (§2023:14.9.10 Format 2)). The SORT and
    /// MERGE statements' USING / GIVING transfers perform as-if OPEN / READ / WRITE / CLOSE "such that any applicable USE
    /// procedures are executed" (§2023:14.9.40.4 GR12 / GR15, §2023:14.9.24.4 GR7 / GR12), each rendering
    /// <c>SequentialIoEmitter.EmitUseHook</c>, whose EC-I-O raise reads THIS statement's per-file mask — with no entry
    /// here the mask is always 0 and `&gt;&gt;TURN EC-I-O CHECKING ON` over a SORT USING a missing file runs no declarative.
    /// A bound statement that carries a FileModel belongs here.</summary>
    internal static IEnumerable<FileModel> IoFilesOf(BoundStatement s) => s switch
    {
        BoundOpen o => o.Files.Select(f => f.File),
        BoundClose c => c.Files.Select(f => f.File),
        BoundUnlock ul => [ul.File],
        BoundRead rd => [rd.File],
        BoundWrite wr => [wr.File],
        BoundRewrite rw => [rw.File],
        BoundKeyedRead k => [k.File],
        BoundKeyedWrite k => [k.File],
        BoundKeyedRewrite k => [k.File],
        BoundKeyedDelete k => [k.File],
        BoundKeyedDeleteFile k => [k.File],
        BoundKeyedStart k => [k.File],
        BoundSort so => so.Using.Concat(so.Giving),
        BoundMerge mg => mg.Using.Concat(mg.Giving),
        // A COMMIT or ROLLBACK the medium refuses raises EC-I-O-PERMANENT-ERROR for the refused file (docs/CONFORMANCE.md
        // §5, A.4.3 (a)): this element's files under commit control, and the
        // GLOBAL files of its containers it can name, whose checking a directive naming one decides.
        BoundCommitRollback cr => cr.Files.Concat(cr.ForeignFiles),
        _ => [],
    };

    /// <summary>The input-output statement that <paramref name="s"/> is, or carries behind the steps that evaluate its operands, with its file; null for a
    /// statement that is not one of the eight whose execution sets an I-O status ("a CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or WRITE
    /// statement", §2023:9.1.13.1). A SORT or MERGE sets the status of the as-if statement it is executing and no other, and a COMMIT or ROLLBACK that of
    /// a file it is refused for, so neither is one. An OPEN or CLOSE of several files is one statement for each (§2023:14.9.27.4 GR20,
    /// §2023:14.9.6.4 GR10), and the binder gives each its own node.</summary>
    public static (BoundStatement Statement, FileModel File)? IoOperation(BoundStatement s) => s switch
    {
        BoundEcChecked ec => IoOperation(ec.Inner),
        BoundActivationSite site => IoOperation(site.Inner),
        BoundReceiverBrackets brackets => IoOperation(brackets.Inner),
        BoundSequence { Steps: [.., var last] } => IoOperation(last),
        BoundSort or BoundMerge or BoundCommitRollback => null,
        _ => IoFilesOf(s).ToList() is [var file] ? (s, file) : null,
    };
}
