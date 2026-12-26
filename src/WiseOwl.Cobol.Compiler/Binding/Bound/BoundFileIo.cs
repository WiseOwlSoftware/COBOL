// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>COMMIT / ROLLBACK (ISO §2023:14.9.7 / §2023:14.9.36). The statement acts on every active APPLY
/// COMMIT clause of the run unit (§2023:14.9.7.1), so its effect is the runtime's; the node carries its IDENTITY, so
/// §2023:14.9.7.3/§2023:14.9.36.3 SR2's SORT/MERGE procedure ban is enforceable in the cross-pass, and <paramref name="Files"/>:
/// the files of THIS element's clause, every one under commit control (<see cref="ApplyCommitModel.Files"/>).
/// A COMMIT or ROLLBACK the medium refuses raises EC-I-O-PERMANENT-ERROR for the refused file (docs/CONFORMANCE.md §5,
/// A.4.3 (a)), so these are the statement's I-O files: <c>StatementRaiseDeclarations.IoFilesOf</c> gives each its (EC-I-O, file) pairs,
/// and checking enabled for one of them reaches the statement's exception processing (with no entry there the mask would always be 0).
/// <para><paramref name="ForeignFiles"/>: the files of ANOTHER element's clause that this element can name — the
/// GLOBAL file-names of its containers (§2023:13.18.27.4 GR1, <c>FileNames.VisibleFiles</c>) under commit control there. Their refusal
/// is told by the describing element, but a TURN directive of THIS element that names one enables checking "only for
/// exception conditions associated with that file-name" (§2023:7.3.25.4 GR6, GR8), so each is an I-O file of the statement
/// for <c>StatementRaiseDeclarations.IoFilesOf</c> too.</para></summary>
public sealed record BoundCommitRollback(bool IsCommit, IReadOnlyList<FileModel> Files, IReadOnlyList<FileModel> ForeignFiles)
    : BoundStatement;

// ── File I/O (ISO §2023:14.9; DESIGN §8) ───────────────────────────────────────────────────────────────────

/// <summary>How a file is opened (ISO §2023:14.9.27). Maps 1:1 to the runtime <c>FileOpenMode</c>.</summary>
public enum BoundOpenMode { Input, Output, Extend, IO }

/// <summary>The written form of a CLOSE statement (ISO §2023:14.9.6) — the four rows of Table 14 (§2023:14.9.6.4 GR3)
/// plus <c>WITH LOCK</c>, which is not a Table 14 row but the plain form with a reopen prohibition. The runtime
/// looks the effect up in <c>Table14</c> from the form and the file's §2023:14.9.6.4 GR2 category; nothing here
/// decides behaviour.</summary>
public enum BoundCloseKind
{
    Normal,
    WithLock,
    /// <summary>REEL/UNIT — Table 14's <c>CLOSE UNIT</c> row (§2023:14.9.6.3 SR2: "The words REEL and UNIT are
    /// equivalent"). On the Non-unit medium the cell is symbol e, the '07' that leaves the file open.</summary>
    ReelUnit,
    /// <summary>REEL/UNIT FOR REMOVAL — Table 14's own <c>CLOSE UNIT FOR REMOVAL</c> row. Its Non-unit cell
    /// equals ReelUnit's, but the (b)/(c) cells add symbol d (unit removal), so the two forms stay separate
    /// members: folding them would leave <c>opt.REMOVAL()</c> with no consumer.</summary>
    ReelUnitForRemoval,
    /// <summary>WITH NO REWIND — Table 14's Non-unit cell is c,g: the file IS closed AND the status is '07'
    /// (§2023:9.1.13.2 GR6). It is not folded into Normal, which would report '00'.</summary>
    NoRewind,
}

/// <summary>The LOCK-RETENTION phrase on a READ/WRITE/REWRITE — the printed `[ WITH LOCK | WITH NO LOCK ]`
/// bracket of ISO §2023:14.9.30.2 / §2023:14.9.51.2 / §2023:14.9.35.2: explicit WITH LOCK, WITH NO LOCK (never lock), or None
/// = the file's effective LOCK MODE governs (AUTOMATIC locks on READ, MANUAL does not — §2023:14.9.30.4 GR11c/d).
/// <para>⛔ IGNORING LOCK IS NOT A MEMBER, AND MUST NOT BECOME ONE. It is an alternative of the
/// OTHER, INDEPENDENT bracket — see <c>CobolIO.g4#readLockContentionPhrase</c> and
/// <c>BoundRead.IgnoringLock</c> — and §2023:5.2.6.1 lets a READ select from both brackets at once, so
/// `IGNORING LOCK WITH NO LOCK` is one legal statement that a single enum cannot represent. Folding contention
/// and retention back together is what made that spelling a syntax error.</para></summary>
public enum BoundRecordLock { None, WithLock, WithNoLock }

/// <summary>A RETRY phrase (ISO §2023:14.7.9): retry a locked operation N TIMES (§2023:14.7.9.3 GR1), FOR N SECONDS
/// (GR2), or FOREVER (GR3). ⛔ THE THREE FORMS ARE NOT INTERCHANGEABLE AND THIS ENUM MUST STAY THREE-VALUED —
/// GR1's count is a bounded loop over the connector registry, GR2's timeout period is clamped to this
/// implementation's maximum meaningful value of ZERO (Annex A.1 item 166) so it makes no further attempt, and
/// GR3's unbounded wait is the ONE form whose failure this implementation reports as the §2023:9.1.13.8 GR2
/// deadlock. Which of them is which is decided in exactly one place, <c>FileRegistry.RetryLoop</c>
/// (docs/FILES_DESIGN.md "D8"); nothing upstream may restate the outcome, because a comment that does
/// is what drifted when the SECONDS/FOREVER arms were split. GR4 a) — "the result of the
/// evaluation of arithmetic-expression-1 or arithmetic-expression-2 is negative or zero" — is screened there
/// too, which is why <see cref="RetrySpec.Amount"/> travels for SECONDS as well as for TIMES.</summary>
public enum RetryKind { Times, Seconds, Forever }
public sealed record RetrySpec(RetryKind Kind, BoundExpr? Amount);

/// <summary><c>UNLOCK file [RECORD[S]]</c> (ISO §2023:14.9.47): release all record locks this connector holds on the
/// file; always succeeds when the file is open (else I-O status 42).</summary>
public sealed record BoundUnlock(FileModel File, bool Records) : BoundStatement;

/// <summary>ONE file-name of an OPEN statement, carrying the mode and phrases of the repeated group it was
/// written in AND the phrase the general format writes per file-name (ISO §2023:14.9.27.2). The general format's
/// OUTER braces enclose <c>{open-mode} [sharing-phrase] [retry-phrase] {file-name-1 [WITH NO REWIND]} …</c> and
/// carry the trailing ellipsis — verified against the printed page — so the two phrases are scoped to their
/// group beside the mode, never to the statement, while the REWIND phrase is the FILE-NAME's own. This record
/// IS §2023:14.9.27.4 GR20's own normal form: "If more than one file-name is specified in an OPEN statement, the
/// result of executing this OPEN statement is the same as if a separate OPEN statement had been written for
/// each file-name in the same order as specified in the OPEN statement. These separate OPEN statements would
/// each have the same open mode specification, the sharing-phrase, retry-phrase, and REWIND phrase as specified
/// in the OPEN statement." — the binder flattens the groups into exactly the separate OPENs the rule names, so
/// no consumer can re-broaden a phrase's scope.
/// <para><see cref="Sharing"/> is this group's OPEN SHARING phrase or null; null means §2023:14.9.27.4 GR23's other
/// arm — "If there is no SHARING phrase on the OPEN statement, then file sharing is completely specified in the
/// file control entry" — so a null here shall reach the runtime as the file-control clause, NOT as a sibling
/// group's phrase. <see cref="Retry"/> is this group's RETRY phrase (§2023:14.7.9) or null.</para>
/// <para><see cref="Tape"/> = the ONE per-file-name TAPE PHRASE written for THIS file-name — §2023:14.9.27.2's
/// <c>{ file-name-1 [ WITH NO REWIND ] } …</c> group, which at COBOL-85 printed <c>[ REVERSED | WITH NO REWIND ]</c>
/// (VERSION_CHANGE_REFERENCE row 7.12 records REVERSED's deletion at 2002) and which the superset grammar still
/// parses as one alternation, <c>openFileSpec : dataReference (REVERSED | WITH? NO REWIND)?</c>. It is an ENUM and
/// not one bool per phrase because the grammar makes the two MUTUALLY EXCLUSIVE, and a second bool is a second
/// place for the next tape phrase to be forgotten: this record carries every tape phrase, so none can parse and then be dropped.
/// <see cref="BoundClose"/>'s per-file <see cref="BoundCloseKind"/> is the same shape for the CLOSE half.</para>
/// <para>An unsupported organization carries a loud <see cref="Unsupported"/> reason so the file opens to a
/// runtime not-implemented guard.</para>
/// <para>A <c>readonly record struct</c>, not a class: it is the per-file-name PAYLOAD of one statement node,
/// never a polymorphic bound node, and it replaced a <c>ValueTuple</c> in the same list — so the value shape
/// keeps the binder's allocation profile at one list rather than one object per opened file-name.</para></summary>
public readonly record struct BoundOpenFile(FileModel File, BoundOpenMode Mode, SharingMode? Sharing,
    RetrySpec? Retry, BoundOpenTapePhrase Tape, string? Unsupported);

/// <summary>The per-file-name TAPE PHRASE of one OPEN group — the alternation
/// <c>[ REVERSED | WITH NO REWIND ]</c> that COBOL-85's OPEN general format printed beside each file-name and
/// that the superset grammar still parses as <c>openFileSpec : dataReference (REVERSED | WITH? NO REWIND)?</c>.
/// ⛔ ONE enum, never one bool per phrase: the grammar makes the alternatives mutually exclusive, and the
/// per-phrase syntax screens and the per-phrase run-time effect are then a TABLE over these members rather than
/// a chain of independent tests each of which can be forgotten.
/// <para><see cref="NoRewind"/> survives into COBOL-2023 (§2023:14.9.27.2, §2023:14.9.27.4 GR11/GR12);
/// <see cref="Reversed"/> was deleted by ISO 2002 and is legal source only at <c>--std 85</c>, where
/// <c>VersionConformancePass</c>'s <c>open-reversed-removed-2002</c> gate admits it
/// (VERSION_CHANGE_REFERENCE row 7.12).</para></summary>
public enum BoundOpenTapePhrase { None, NoRewind, Reversed }

/// <summary><c>OPEN {INPUT|OUTPUT|I-O|EXTEND} [sharing] [retry] {file [WITH NO REWIND]} … …</c> (ISO §2023:14.9.27) —
/// the statement's repeated groups flattened to §2023:14.9.27.4 GR20's per-file-name normal form. The statement
/// itself carries NO phrase state: every phrase lives on the <see cref="BoundOpenFile"/> whose group wrote it,
/// and the REWIND phrase on the entry for the file-name that wrote it.</summary>
public sealed record BoundOpen(IReadOnlyList<BoundOpenFile> Files) : BoundStatement;

/// <summary><c>CLOSE file [WITH LOCK | REEL/UNIT] …</c> (ISO §2023:14.9.6).</summary>
public sealed record BoundClose(IReadOnlyList<(FileModel File, BoundCloseKind Kind)> Files) : BoundStatement;

/// <summary>The ONE <c>[BEFORE] [AFTER] ADVANCING {n LINES | PAGE}</c> phrase of a WRITE (ISO §2023:14.9.51.2
/// Format 1): print-control output. <paramref name="Page"/> = ADVANCING PAGE (a form feed); otherwise
/// <paramref name="Lines"/> is the line count (a literal or data-name, default 1) — ONE amount, because the
/// printed format carries ONE operand however many of the two words precede it.
/// <para><paramref name="Before"/> is the §2023:14.9.51.4 GR25 e)/f) PLACEMENT of that one advance: true = the record
/// is presented and the medium then advances (the BEFORE phrase, alone or together with AFTER — GR25 f) puts the
/// combined form's advance "after the line was presented as specified in General rule 25e"); false = the medium
/// advances and the record is then presented (a lone AFTER). The binder decides it once, from the source words,
/// so no backend re-derives it.</para></summary>
public sealed record BoundAdvancing(bool Before, bool Page, BoundOperand? Lines);

/// <summary><c>WRITE record [FROM x] [ADVANCING …]</c> (ISO §2023:14.9.51): <paramref name="Record"/> is the record area
/// place (its image is written); <paramref name="FromMove"/> is the BOUND implicit MOVE of the FROM phrase
/// (§2023:14.9.51.4 GR5a) — built by <c>MoveBinder.BindFromPhrase</c> under the MOVE statement's own syntax rules
/// (§2023:14.9.51.3 SR6), null when no FROM phrase is written. <paramref name="Advancing"/> null = a
/// plain (data) WRITE. <paramref name="Unsupported"/> set (loud) when the owning file's organization is unsupported.
/// <paramref name="AtEop"/>/<paramref name="NotAtEop"/> are the END-OF-PAGE / NOT END-OF-PAGE imperatives (ISO
/// §2023:14.9.51.4 GR27b/GR28 — run after the SUCCESSFUL write, branching on the end-of-page condition; SR19 requires
/// the file to have a LINAGE clause).</summary>
public sealed record BoundWrite(FileModel File, Place Record, BoundMove? FromMove, BoundAdvancing? Advancing,
    string? Unsupported, IReadOnlyList<BoundStatement>? AtEop = null, IReadOnlyList<BoundStatement>? NotAtEop = null) : BoundStatement
{
    /// <summary>The explicit record-lock phrase (ISO §2023:14.9.51 Format 1 — WITH LOCK / WITH NO LOCK), or None;
    /// on a sharing-active file WITH LOCK locks the record written (GR11), single locking releases the
    /// connector's prior lock (GR10).</summary>
    public BoundRecordLock Lock { get; init; } = BoundRecordLock.None;
    /// <summary>Whether the statement is the <c>FILE file-name-1</c> alternative (Annex A.4.13): its record is the FROM operand's, not a record
    /// description entry of the file, and a SELECT WHEN clause selects the entry it is formatted by (§2023:13.18.51.4 GR2).</summary>
    public bool FilePhrase { get; init; }
    /// <summary>For a file with a FORMAT clause and no record description entry, the index in <see cref="FileModel.StatementFormatEntries"/> of the data
    /// description entry of the FROM operand that the record is formatted by (§2002:13.16.22.3 GR2c), or, with a CODE-SET clause alone, converted by
    /// (§2023:13.18.13.4 GR4); null otherwise.</summary>
    public int? FormatEntry { get; init; }
    /// <summary>The RETRY phrase (§2023:14.7.9 / §2023:14.9.51.4 GR16), or null.</summary>
    public RetrySpec? Retry { get; init; }
    // ⛔ There is deliberately no `AfterAdvancing` field. It would hold the SECOND ADVANCING phrase of a
    // `WRITE … BEFORE ADVANCING n AFTER ADVANCING m`, a spelling §2023:14.9.51.2 Format 1 never prints: the printed
    // phrase's choice indicators enclose the two WORDS and there is ONE `ADVANCING` with ONE operand. The pair of
    // words is a placement, not a second amount (§2023:14.9.51.4 GR25 e)/f)), and `Advancing.Before` carries it.
    /// <summary>The <c>INVALID KEY</c> / <c>NOT INVALID KEY</c> pair, which ISO §2023:14.9.51.3 SR2 FORBIDS on a
    /// sequential-organization WRITE ("If the organization of the write file is sequential, format 1 shall be
    /// specified", and Format 1 of §2023:14.9.51.2 carries no INVALID KEY bracket) — so it is non-null ONLY under
    /// <c>--permissive</c>, where the COBOL1720 screen warns and the bind stands. It is
    /// carried rather than dropped because §2023:9.1.14's final rule item 2 gives the NOT INVALID KEY imperative a
    /// LIVE meaning here — it runs on a successful completion — while the INVALID arm is provably dead: every
    /// invalid-key status (§2023:9.1.13.5, '21'–'24') names a relative or indexed file. Null = the legal Format-1
    /// WRITE, which is every WRITE the strict compiler accepts on this organization.</summary>
    public KeyedInvalidKey? InvalidKey { get; init; }
}

/// <summary><c>READ file [NEXT|PREVIOUS] [INTO x] [AT END …][NOT AT END …]</c> on a SEQUENTIAL or LINE
/// SEQUENTIAL file (ISO §2023:14.9.30 Format 1): a sequential read that distributes the record image into the FD
/// record (and, with INTO, MOVEs it to the receiver through <paramref name="IntoMove"/> — the BOUND implicit
/// MOVE of §2023:14.9.30.4 GR4b, whose sender is the §2023:13.18.43.4 GR16 slice of the record area). The AT END /
/// NOT AT END imperatives branch on the at-end condition.
/// <para>⛔ EVERY PHRASE <c>readStatement</c> CAN PRODUCE HAS A MEMBER HERE. A phrase with no member is never
/// seen by the binder: with no direction member <c>READ … PREVIOUS</c> would be a forward read at every edition AND skip
/// its 2002 gate, with no KEY member §2023:14.9.30.3 SR10 would be enforced on the keyed arm only, and with no INVALID KEY
/// member a <c>NOT INVALID KEY</c> block would be compiled away. A drift test keeps this true for the next phrase.</para></summary>
public sealed record BoundRead(
    FileModel File, BoundMove? IntoMove, IReadOnlyList<BoundStatement>? AtEnd, IReadOnlyList<BoundStatement>? NotAtEnd, string? Unsupported) : BoundStatement, IBoundImplicitOperands, IBoundIntoPhrase
{
    /// <summary>The record area the implicit INTO move sends is the verb's own, not an operand the program wrote (X3.23-1985 USE FOR
    /// DEBUGGING general rule 5: "explicitly references"); the INTO identifier is written.</summary>
    public IEnumerable<object> ImplicitOperands => IntoMove is null ? [] : [IntoMove.Source];

    /// <summary>The §2023:14.9.30.4 GR19 read kind — <see cref="ReadKind.Next"/> (written or implied by §2023:14.9.30.3
    /// SR8) or <see cref="ReadKind.Previous"/>. <see cref="ReadKind.Random"/> cannot occur here: §2023:12.4.5.5.2 SR2
    /// bars ACCESS MODE RANDOM/DYNAMIC on a sequential file, so SR8 always implies NEXT when no direction is
    /// written, and GR19 therefore always yields a Format-1 read on this arm.</summary>
    public ReadKind Kind { get; init; } = ReadKind.Next;
    /// <summary>The INVALID KEY / NOT INVALID KEY phrase, or null. ⛔ Format 1 HAS NO SUCH PHRASE
    /// (§2023:14.9.30.2), so on this arm it is never conforming source and <c>SequentialIoBinder.BindRead</c>
    /// reports COBOL1720 for it; the carrier exists because that report routes through
    /// <c>EditionContext.Removed</c>, which under <c>--permissive</c> WARNS and leaves the bind in place. The
    /// phrase then has to MEAN something, and §2023:14.9.30.4 GR13c is what it means — a successful READ transfers
    /// control to the NOT INVALID KEY imperative. The INVALID arm stays unrendered: a sequential-organization
    /// READ raises no '2x' status (§2023:9.1.13.5), so the invalid key condition cannot exist for it.</summary>
    public KeyedInvalidKey? InvalidKey { get; init; }
    /// <summary>The two lock brackets of §2023:14.9.30.2, bound once for both READ arms (<c>ReadPhraseBinder</c>); the GR7–GR12
    /// lock rules are ALL-FORMATS rules, so they bind on the sequential organization too.</summary>
    public ReadLockBrackets Locks { get; init; } = ReadLockBrackets.None;
    /// <summary>For a file with a FORMAT clause and no record description entry, the index in <see cref="FileModel.StatementFormatEntries"/> of the data
    /// description entry of the INTO operand that the record is translated by (§2002:13.16.22.3 GR2 c1); null otherwise.</summary>
    public int? FormatEntry { get; init; }
}

/// <summary><c>REWRITE record [FROM x]</c> (ISO §2023:14.9.35): replace the last-read record with the record area's
/// image. <paramref name="FromMove"/> is the BOUND implicit MOVE of the FROM phrase, screened under the MOVE
/// statement's own syntax rules (§2023:14.9.35.3 SR6) by <c>MoveBinder.BindFromPhrase</c>; null with no FROM.</summary>
public sealed record BoundRewrite(FileModel File, Place Record, BoundMove? FromMove, string? Unsupported) : BoundStatement
{
    /// <summary>The explicit record-lock phrase (ISO §2023:14.9.35 — WITH LOCK / WITH NO LOCK; the GR11/GR12 lock
    /// rules are ALL-FORMATS rules), or None.</summary>
    public BoundRecordLock Lock { get; init; } = BoundRecordLock.None;
    /// <summary>Whether the statement is the <c>FILE file-name-1</c> alternative (Annex A.4.13), as <see cref="BoundWrite.FilePhrase"/>.</summary>
    public bool FilePhrase { get; init; }
    /// <summary>As <see cref="BoundWrite.FormatEntry"/>.</summary>
    public int? FormatEntry { get; init; }
    /// <summary>The RETRY phrase (§2023:14.7.9 / §2023:14.9.35.4 GR11), or null.</summary>
    public RetrySpec? Retry { get; init; }
    /// <summary>The <c>INVALID KEY</c> / <c>NOT INVALID KEY</c> pair, which ISO §2023:14.9.35.3 SR2's FIRST arm
    /// forbids on a sequential-organization REWRITE — so it is non-null ONLY under <c>--permissive</c>, where
    /// the COBOL1720 screen warns and the bind stands. The phrase is carried rather than dropped: a sequential REWRITE has no '2x' condition for the
    /// INVALID arm to carry, but the NOT INVALID arm runs on a SUCCESSFUL completion (§2023:9.1.14's final rule item 2).
    /// <see cref="BoundWrite"/> carries the pair the same way.</summary>
    public KeyedInvalidKey? InvalidKey { get; init; }
}
