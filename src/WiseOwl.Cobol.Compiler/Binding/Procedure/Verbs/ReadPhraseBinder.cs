// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>THE READ PHRASES THAT APPLY TO EVERY ORGANIZATION, BOUND ONCE (ISO §2023:14.9.30). A READ is one
/// statement whose general rules (GR4b INTO, GR7–GR12 locks, GR19 the format decision) hold for sequential, relative and indexed
/// files alike; only the format decision and the KEY phrase depend on the organization. <see cref="SequentialIoBinder"/> and
/// <see cref="KeyedIoBinder"/> keep those two and ask this binder for the rest, so a new phrase or a changed lock rule is one edit
/// and cannot reach one organization only (the two-arm hazard).
/// <para>The steps are separate because the two arms run their own checks between them and the order in which a statement's
/// diagnostics are reported is part of the compiler's output: <see cref="BindInto"/> and the AT END blocks first,
/// <see cref="BindRetention"/> where the arm reads bracket 2, <see cref="BindBrackets"/> last.</para></summary>
internal sealed class ReadPhraseBinder(BinderContext ctx, StatementBindContext host, FileLockBinder fileLock)
{
    /// <summary>READ … INTO is an IMPLICIT MOVE and is bound as one (§2023:14.9.30.4 GR4b): the sender is the record area sliced to its
    /// §2023:13.18.43.4 GR16 byte count, resolved through the LARGEST record's view (<c>PlaceTable.RecordArea</c>,
    /// §2023:13.18.33.4 GR3) exactly as the emitter's splice is. A file with no usable record area leaves the move null and the phrase
    /// inert. identifier-1 is identified after the record has been read (GR4b): <c>ResolveReceivingAtStore</c>.</summary>
    public BoundMove? BindInto(Core.ReadStatementContext r, FileModel file) =>
        r.readInto()?.receivingIdentifier() is { } d && host.Receiving.ResolveReceivingAtStore(d) is { } recv
            && ctx.Refs.Places.RecordArea(file) is { } readArea
            ? host.Move.BindIntoPhrase(file, readArea, recv, IntoPhraseRules.Read)
            : null;

    /// <summary>The AT END and NOT AT END imperatives (§2023:14.9.30.2).</summary>
    public (List<BoundStatement>? AtEnd, List<BoundStatement>? NotAtEnd) BindAtEnd(Core.ReadStatementContext r) =>
        PhraseBlocks.Bind(r.conditionalPhrases(), ConditionalPhraseFamily.AtEnd, b => host.Statements.BindBlocks([b]));

    /// <summary>Bracket 2 of §2023:14.9.30.2, the retention phrase (§2023:14.9.30.3 SR4 → COBOL1512). The two brackets are
    /// INDEPENDENT (§2023:5.2.6.1) and SR3 tests bracket 1's IGNORING LOCK against this one, so it is bound before
    /// <see cref="BindBrackets"/>.</summary>
    public FileRecordLock BindRetention(Core.ReadStatementContext r, FileModel file) =>
        fileLock.CheckRecordLockPhrase(file, r.recordLockPhrase(), "READ");

    /// <summary>Both brackets as the node carries them: bracket 1 (RETRY §2023:14.9.30.4 GR9, ADVANCING ON LOCK GR22, IGNORING LOCK GR12
    /// with SR3 → COBOL1818) beside the <paramref name="retention"/> bound by <see cref="BindRetention"/>.</summary>
    public ReadLockBrackets BindBrackets(Core.ReadStatementContext r, FileModel file, FileRecordLock retention)
    {
        var contention = r.readLockContentionPhrase();
        return new ReadLockBrackets(retention, fileLock.BindVerbRetry(contention?.retryPhrase()),
            contention?.readAdvancingOnLock() is not null, fileLock.CheckIgnoringLock(file, contention, retention));
    }

    /// <summary>The INVALID KEY / NOT INVALID KEY bracket is printed in Format 2 only (§2023:14.9.30.2), and a READ whose format
    /// GR19 decides is Format 1 never conforms with it. The screen routes through <c>EditionContext.Removed</c>, so under
    /// <c>--permissive</c> it WARNS and the bind stands: the phrase is bound rather than dropped because §2023:14.9.30.4 GR13c gives it
    /// its only possible meaning (the NOT INVALID KEY imperative runs on a successful read), and the INVALID arm is never rendered,
    /// since a sequential READ raises no '2x' status (§2023:9.1.13.5). <paramref name="why"/> says which reading made the READ Format 1.
    /// The rule is cited as the file's own organization states it at COBOL-85 (§1985:VII.4.4.2, §1985:VIII.4.5.2 and §1985:IX.4.5.2).</summary>
    public void ScreenInvalidKeyOnFormat1(FileModel file, Core.ConditionalPhrasesContext phrases, string why)
    {
        if (ConditionalPhrases.FirstOf(phrases, ConditionalPhraseFamily.InvalidKey) is not { } phrase) return;
        ctx.Phrases.ScreenForbiddenPhrase(true, ConditionalPhrases.KindOf(phrase).Words, "READ", why,
            ctx.Phrases.IoRule(file, "§1985:VII.4.4.2", "§1985:VIII.4.5.2 Format 1 · §1985:VIII.4.5.3 SR2",
                "§1985:IX.4.5.2 Format 1 · §1985:IX.4.5.3 SR4", "§2023:14.9.30.2 Format 1 · §2023:14.9.30.4 GR19",
            "§2002:14.8.29.1 Format 1 · §2002:14.8.29.3 GR16", "§2014:14.9.29.1 Format 1 · §2014:14.9.29.3 GR17"));
    }
}
