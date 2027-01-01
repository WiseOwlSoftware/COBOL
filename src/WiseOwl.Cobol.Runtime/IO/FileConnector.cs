// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The shared control logic of every file-organization connector: the ISO §2023:9.1.13
/// FILE STATUS register, the §2023:14.9.30.4 GR21 / §2023:14.9.35.4 GR5 read-position guard pair, the OPEN/CLOSE preamble with
/// its open-mode bookkeeping (§2023:14.9.49.4 GR6b-e USE-declarative mode scoping), the OPTIONAL-file absence flag,
/// the RECORD IS VARYING bounds (§2023:13.18.43.4 GR9/GR10), and the record-area fit/store shaping. Organization-
/// specific record selection and the org-specific verb surfaces stay on the subclasses
/// (<see cref="SequentialConnector"/> · <see cref="RelativeConnector"/> · <see cref="IndexedConnector"/>):
/// the base is the true common denominator only; anything the organizations do differently remains theirs.
/// </summary>
internal abstract class FileConnector
{
    protected FileConnector(string hostPath, int recordWidth, int varyMin, int varyMax)
    {
        NamedPath = HostPath = hostPath;
        Area = new RecordArea(recordWidth, varyMin, varyMax);
    }

    /// <summary>The path of the physical file this connector is associated with, with no symbolic link and no link to a directory in it (<see cref="HostLinks"/>; until the first OPEN or DELETE
    /// FILE it is the one that the ASSIGN clause names): the connector's half of ISO §2023:12.4.5.3 GR3 ("The ASSIGN clause specifies the association of the file connector referenced by
    /// file-name-1 to a physical file identified by device-name-1, literal-1, or the content of the data item
    /// referenced by data-name-1"). Empty = not yet associated, which only a bare <c>ASSIGN USING data-name-1</c>
    /// file can be: it carries no device-name/literal, so nothing identifies a physical file until the first
    /// OPEN/SORT/MERGE runs <see cref="Associate"/>. The setter is private: GR3's "the association occurs at the time of execution of an OPEN, SORT, or MERGE statement".</summary>
    public string HostPath
    {
        get;
        private set
        {
            if (value == field) return;
            field = value;
            RunUnitChanges.NoteAssociation();
        }
    } = "";

    /// <summary>
    /// ISO §2023:12.4.5.3 GR3, reached from §2023:14.9.27.4 GR26: establish the connector-to-physical-file association.
    /// <para>GR3's lead sentence fixes the timing: <i>"The association occurs at the time of execution of an OPEN,
    /// SORT, or MERGE statement that referenced file-name-1"</i>, and GR3 b) fixes the VALUE: <i>"When the USING
    /// phrase of the ASSIGN clause is specified, the file connector referenced by file-name-1 is associated with a
    /// physical file identified by the content of the data item referenced by data-name-1 in the runtime element
    /// that executes the OPEN, SORT, or MERGE statement."</i> So this runs at every OPEN/SORT/MERGE, never once at
    /// registration, §2023:9.1.21 exists to let one connector reach different physical files during a run unit, and the
    /// standard's own concepts annex states the consequence (D.19.9.2 NOTE: <i>"The MOVE statements only have an
    /// effect on the dynamic assignment when a subsequent OPEN statement for the file connector is executed."</i>).</para>
    /// <para>The association value is an argument of the statement, never state on this object.
    /// Both arms of GR3 name the element that runs the statement, not the one that registered the connector,
    /// a) <i>"identified by the specification of device-name-1 or the value of literal-1 <b>in the source unit that
    /// specifies</b> the OPEN, SORT, or MERGE statement"</i>, b) <i>"identified by the content of the data item
    /// referenced by data-name-1 <b>in the runtime element that executes</b> the OPEN, SORT, or MERGE
    /// statement"</i>, and one file connector may be described by many such elements: an EXTERNAL file connector
    /// is one object per run unit shared by every describing element (§2023:13.18.22.4 GR4a), whose file control
    /// entries §2023:12.4.5.3 GR1 b requires only to be consistent (unlike GR1 i's FILE STATUS, which must name the
    /// same external item). So the emitter renders the executing element's own ASSIGN specification at the
    /// OPEN/SORT/MERGE site and passes it here; a source held on the connector would answer with the last installer's.</para>
    /// <para>One entry point for both arms, never a second mechanism: <paramref name="dynamic"/> selects GR3 b's
    /// content rules (the implementor's §2023:12.4.5.3 GR4 determination, below) over GR3 a's plain literal.</para>
    /// <para>An OPEN of an ALREADY-OPEN connector is unsuccessful at §2023:14.9.27.4 GR2's '41' and GR25's "the file is
    /// not affected", so the association is left standing: re-pointing an open connector would strand its streams
    /// and its physical-file-table registration on the old path.</para>
    /// <para>Returns null when the association stands, or the I-O status of a failed one. The allowable CONTENT of
    /// data-name-1 and the consistency rules are the implementor's (§2023:12.4.5.3 GR4; Annex A.1 items 10 and 73),
    /// Wise Owl COBOL's determination is in docs/conformance/7 (DOC-A.1-73): the content with leading and trailing
    /// SPACES removed is the assign target and is then mapped to a host path exactly as literal-1 would be; content
    /// that is empty after that removal, or that carries a control character, names no physical file, so the
    /// association cannot be made and §2023:9.1.13.6 GR2's '31' is the status the standard reserves for exactly this
    /// ("A permanent error exists during execution of an OPEN statement because the content of the data item
    /// referenced by the data-name specified in the USING phrase of the file control entry is not consistent with
    /// the specification for the device-name or literal in the ASSIGN clause of that file control entry").</para>
    /// </summary>
    /// <param name="spec">The executing element's ASSIGN specification: the content of data-name-1 when
    /// <paramref name="dynamic"/> (GR3 b), else the value of literal-1 / device-name-1 (GR3 a).</param>
    /// <param name="dynamic">True when the file control entry in the executing element writes the USING phrase.</param>
    public string? Associate(string spec, bool dynamic)
    {
        if (Modes.IsOpen) return null;                           // §2023:14.9.27.4 GR2/GR25: an already-open connector is untouched
        if (AssociationFailure(spec, dynamic, out string? hostPath) is { } failed) return failed;
        if (hostPath is not null) NamedPath = hostPath;
        return Follow();
    }

    /// <summary>The absolute path that the ASSIGN specification of the last association names, which may lead to <see cref="HostPath"/> by links.</summary>
    internal string NamedPath { get; private set; }

    /// <summary>The symbolic link by which the connector came to <see cref="HostPath"/>, when the name of the file itself is one: a DELETE FILE removes the link and not the file it leads to. Null when
    /// it is none.</summary>
    internal string? Link { get; private set; }

    /// <summary>Associate the connector with the file that its name leads to now: every link on the way can have another target than before. Returns null, or '30' (§2023:9.1.13.6 GR1) for links in a
    /// circle, which lead to no file that could be there or be made.</summary>
    internal string? Follow()
    {
        try { (HostPath, Link) = (HostLinks.Follow(NamedPath, out string? link), link); }
        catch (IOException)
        {
            (HostPath, Link) = (NamedPath, null);
            return FileStatusCode.PermanentError;
        }
        return null;
    }

    /// <summary>Whether the name leads to another file than <see cref="HostPath"/> now, because what a dead run unit left to do was done, the removal of a link, or because another program changed a
    /// link meanwhile. One that leads in a circle now does too: the OPEN begins again, and <see cref="Follow"/> says so.</summary>
    private bool LeadsElsewhere
    {
        get
        {
            if (Link is null) return false;
            try { return HostLinks.Follow(NamedPath, out _) != HostPath; }
            catch (IOException) { return true; }
        }
    }

    /// <summary>The one rule for whether an ASSIGN specification can be associated (§2023:12.4.5.3 GR3 / GR4; Annex A.1
    /// items 10 and 73, docs/conformance DOC-A.1-73), a pure function of the specification, so the OPEN
    /// (<see cref="Associate"/>, which then records the host path on its connector) and the SORT/MERGE statement's
    /// association of its own sort-merge file (<see cref="CobolSort.AssociationMade"/>, which has no connector to
    /// record it on, a sort-merge file is the statement's sort work, never a host connector, §2023:13.4.6) ask the same question
    /// and cannot answer it differently. Returns null when the association can be made, else the I-O status of the
    /// failure ('31'); <paramref name="hostPath"/> is the physical file the specification identifies, or null when
    /// it identifies none and the registration's stands (the bare <c>ASSIGN USING</c> placeholder).</summary>
    internal static string? AssociationFailure(string spec, bool dynamic, out string? hostPath)
    {
        hostPath = null;
        if (!dynamic)
        {
            // GR3 a): literal-1/device-name-1 identify the physical file directly. The value is a source-text
            // constant, so re-resolving it at every OPEN is idempotent for the single-describer case and is what
            // makes the MULTI-describer case right: an EXTERNAL connector registered by one element must still be
            // associated with the file the executing element's own entry names. §2023:12.4.5.2 SR4 already bars a
            // zero-length literal, so an empty spec here can only be the bare `ASSIGN USING` shape's placeholder,
            // it identifies nothing and leaves the registration's unassociated (empty) host path standing.
            if (spec.Length != 0) hostPath = CobolFile.ResolveHostPath(spec);
            return null;
        }
        string target = spec.Trim(' ');
        foreach (char ch in target)
            if (ch < ' ') return FileStatusCode.AssignNotConsistent;   // '31' §2023:9.1.13.6 GR2
        if (target.Length == 0) return FileStatusCode.AssignNotConsistent;
        hostPath = CobolFile.ResolveHostPath(target);
        return null;
    }

    /// <summary>The RECORD AREA: the record description's measures and category, the current record a
    /// READ made available, and the one shaping of a record image to the area (<see cref="RecordArea"/>).</summary>
    internal RecordArea Area { get; }

    /// <summary>The latest I-O status (ISO §2023:9.1.13). "00" until the first operation. The setter is the one
    /// I-O-STATUS assignment path, and it records that the connector was accessed (RV-15.28.4-2):
    /// §2023:9.1.13.1 names CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK and WRITE as the statements that set the
    /// I-O status, and §2023:15.28.4 RV2a's "never been opened, attempted to be opened, or otherwise attempted to be
    /// accessed" is exactly "no statement has set it", so a CLOSE or READ on a never-opened connector (status 42 /
    /// 47) IS an attempted access. <see cref="EverAccessed"/> is derived from the status setter, not a flag written at two hand-picked sites
    /// (OPEN and DELETE FILE), which would leave every other verb wrong by default.</summary>
    public string Status
    {
        get => _status;
        protected set
        {
            _status = value;
            StatusUpdates++;
            IoConditionName = null;   // a fresh operation: §2023:9.1.13.1's correspondence answers unless one is named
            EverAccessed = true;
            HasRunSinceTheCommit = true;
            // §2023:9.1.13.7 GR3: the '43' DELETE/REWRITE gate holds only when the IMMEDIATELY-previous operation on
            // this connector was a successful READ. Every status assignment is an operation's outcome
            // (§2023:9.1.13.1's closed statement set, CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK, WRITE), so
            // the gate drops here, at the one chokepoint, and the READ terminals re-arm it after their own
            // assignment.
            PrevOpWasSuccessfulRead = false;
            // §2023:9.1.13.1: a permanent error (an I-O status beginning '3', §2023:9.1.13.6) "remains in effect for all
            // subsequent input-output operations on the file", recorded here, at the one chokepoint every
            // operation's outcome passes, so no producer (a host failure '30', a boundary '34', the ODO READ's
            // '34') can forget to start it. Only an OPEN connector keeps one: a failed OPEN leaves the connector
            // closed, which already is the corrected state (docs/conformance DOC-A.1-105).
            if (value.Length > 0 && value[0] == '3' && Modes.IsOpen) _permanentError = value;
            if (!_outsideTheProgram) IoStatusTrace.Status(this);   // the implementor's I-O status trace, off unless WISEOWL_COBOL_IO_TRACE names a file
        }
    }
    private string _status = FileStatusCode.Success;

    /// <summary>How often the I-O status has been SET, which tells one statement's status from another's: a guard that finds the count
    /// changed since its input-output statement began knows that the statement set the status, whatever its value; one that finds
    /// it unchanged knows that the I-O status is still an earlier statement's (<see cref="EndAtCondition"/>).</summary>
    internal int StatusUpdates { get; private set; }

    /// <summary>The I-O status of a statement that an exception condition left, told to its guard before the condition is processed
    /// (docs/conformance/3/D-IO-EVALUATED-CONDITION.md). §2023:9.1.13.1 (§2002:9.1.12; §2014:9.1.12) sets the status "during the
    /// execution of" the statement and before any applicable exception processing. A status set since the count was
    /// <paramref name="before"/> is that status. With none set, the condition ended the statement before the connector was called, and the
    /// statement is unsuccessful with <see cref="FileStatusCode.OperandCondition"/>; one that <paramref name="positions"/> the file
    /// (a READ or START) then leaves no valid record position, as every unsuccessful one does.
    /// Returns false, and does nothing, when the operation had not begun (<paramref name="before"/> negative): the condition is that of the MOVE
    /// statement a FROM phrase stands for, which precedes the WRITE or REWRITE (§2023:14.9.51.4 GR5, §2023:14.9.35.4 GR7).</summary>
    internal bool EndAtCondition(int before, bool positions)
    {
        if (before < 0) return false;
        if (StatusUpdates != before) return true;
        Status = FileStatusCode.OperandCondition;
        if (positions) InvalidateFilePosition();
        return true;
    }

    /// <summary>The I-O status the PROGRAM is told: <see cref="Status"/> is the
    /// runtime's condition, in its one vocabulary, and every rule inside the runtime reads it; this is what the FILE STATUS
    /// item, the AT END and INVALID KEY hooks and the USE selection receive, through <c>FileRegistry.Status</c>. From COBOL-2023
    /// it is the condition itself; at COBOL-85, whose modules list their own values (§1985:VII.1.3.5, §1985:VIII.1.3.4,
    /// §1985:IX.1.3.4), it is the 1985 value that names the condition or the condition's documented 9x
    /// (<see cref="IoStatus1985.Report"/>, <see cref="DialectBehavior.IoStatusValuesOutside1985Lists"/>); at COBOL-2002 and
    /// COBOL-2014, whose I-O status clause lists all but the four values 2023 adds (§2002:9.1.12), it is the condition with
    /// those four reported as at COBOL-85 (<see cref="IoStatus2002.Report"/>, <see cref="DialectBehavior.IoStatusValuesOutside2002List"/>).</summary>
    public string ProgramStatus =>
        !DialectBehaviors.IsActive(DialectBehavior.IoStatusValuesOutside1985Lists, Edition) ? IoStatus1985.Report(_status, DeclaredOrganization)
            : !DialectBehaviors.IsActive(DialectBehavior.IoStatusValuesOutside2002List, Edition) ? IoStatus2002.Report(_status)
            : _status;

    /// <summary>The permanent error in effect (ISO §2023:9.1.13.1: <i>"The permanent error condition
    /// remains in effect for all subsequent input-output operations on the file unless an implementor-defined
    /// technique is invoked to correct the permanent error condition"</i>; Annex A.1 item 105, which is optional and
    /// documented when provided, <c>docs/conformance</c> DOC-A.1-105): the status that began it, or
    /// <see langword="null"/> when none is. The technique this processor provides is <b>CLOSE</b>: a completed CLOSE
    /// ends the condition (<see cref="Close"/>), so the next OPEN starts clean. Set only by the
    /// <see cref="Status"/> setter; read by <see cref="PermanentErrorReplay"/>.</summary>
    public string? PermanentErrorInEffect => _permanentError;
    private string? _permanentError;

    /// <summary>The one replay of a permanent error in effect: every input-output statement except CLOSE starts
    /// by asking it, through the preconditions each verb family already shares (<see cref="ReadOpenModeGuard"/>,
    /// <see cref="StartOpenModeGuard"/>, <see cref="MutationOpenModeGuard"/>, the WRITE entries' own first line,
    /// <see cref="Open"/>, and the registry's UNLOCK and DELETE FILE). The statement is unsuccessful, touches
    /// nothing, and sets the same I-O status again, which §2023:9.1.13.1 also makes raise that status's exception
    /// condition again. Returns the status, or <see langword="null"/> when no permanent error is in effect. Assigns
    /// nothing: the caller owns the single <see cref="Status"/> assignment (the '43' gate drops exactly once).
    /// <para>A COMMIT over the physical file that did not end refuses every statement in the same place (<see cref="RunUnitChanges.CannotBeUsed"/>).</para></summary>
    protected string? PermanentErrorReplay() => _permanentError ?? (RunUnitChanges.CannotBeUsed(HostPath) ? FileStatusCode.PermanentError : null);

    /// <summary>The last check of a WRITE or REWRITE, asked by the organization itself. The
    /// registry sets it for the statement when the statement requests a NEW record lock
    /// (<c>GovernedStatement.Write</c> / <c>GovernedStatement.Rewrite</c>); it answers the failing status
    /// (§2023:12.4.5.9.4 GR7's '54' / '53', <i>"Any I-O statement that attempts to obtain a record lock that would exceed
    /// either limit is unsuccessful"</i>) or null. The lock is the statement's effect on success (§2023:14.9.51.4 GR11, the
    /// WRITE's: the record lock <i>"is set when the execution of the WRITE statement is successful"</i>; §2023:14.9.35.4 GR12
    /// the REWRITE's), so the ceiling is judged only on a statement that has passed every rule of its own, and the
    /// statement must still be
    /// unsuccessful with the file untouched (GR15 / GR14): <see cref="RefusedAtCommit"/> is therefore asked once, by
    /// each organization's WRITE and REWRITE, at the instant before it first changes the physical file or its
    /// store. The registry does not test the ceiling before calling the organization: testing first would make a record that breaks GR14's
    /// size rule, '91' or a key rule answer '54' (DOC-A.1-104 (2): among unsuccessful values the statement's own
    /// rules come first). Cleared by the registry when the statement ends.</summary>
    internal Func<string?>? CommitGate { get; set; }

    /// <summary>The record description entry the WRITE or REWRITE now executing names, or <see cref="RecordFormat.BySelectWhen"/>: a file's SELECT WHEN clauses
    /// are evaluated for the statements the edition says (§2023:13.18.51.4 GR2, READ, REWRITE and WRITE with the FILE phrase; §2002:13.16.49.3 GR1, every
    /// READ, REWRITE and WRITE), so a record-name-1 statement of 2014 and after is formatted by the entry it names. Set by the registry around the
    /// statement and cleared when it ends, like <see cref="CommitGate"/>.</summary>
    internal int NamedRecordEntry { get; set; } = RecordFormat.BySelectWhen;

    /// <summary>The FILE phrase's implicit RECORD, as the program sent it: identifier-1 or the runtime representation of literal-1
    /// (ISO §2023:14.9.51.4 GR8, §2023:14.9.35.4 GR9), or null when the statement about to execute names a record of the file. Two sizes
    /// rule a statement with the FILE phrase, each by its own rule. The number of bytes in the record written is the content of
    /// the DEPENDING ON item when the file has one (§2023:13.18.43.4 GR13 a)), and GR14 bounds that number. The size rules of the
    /// statements measure the operand: §2023:14.9.51.4 GR14 and §2023:14.9.35.4 GR20 keep "the number of bytes in the runtime
    /// representation of literal-1, the data item referenced by identifier-1" within the RECORD IS VARYING range, §2023:14.9.35.4
    /// GR16 requires it equal to that of the record being replaced, GR17 b) not greater. No RECORD rule changes the size of
    /// identifier-1 or of a literal, so a DEPENDING ON item that holds a legal size does not make an operand of another size legal:
    /// a statement judged by the item alone would cut a longer operand to it with status '00'. The same rules stand at
    /// §2002:14.8.47.3 GR14, §2002:14.8.33.3 GR16 and GR19, §2014:14.9.47.3 GR15 and §2014:14.9.33.3 GR16 and GR19. Set by the
    /// registry around the statement and cleared when it ends, like <see cref="CommitGate"/>.</summary>
    internal string? ImplicitRecord { get; set; }

    /// <summary>Is a record of <paramref name="length"/> bytes, or the implicit record it is sent from (<see cref="ImplicitRecord"/>), outside
    /// the RECORD clause's range in <paramref name="area"/>: the '44' of §2023:14.9.51.4 GR14, §2023:14.9.35.4 GR20 and
    /// §2023:13.18.43.4 GR14 a) (§2023:9.1.13.7 item 4 a))?</summary>
    private protected bool RecordOutsideRange(RecordArea area, int length) =>
        area.OutsideRange(length) || ImplicitRecord is { } sent && area.OutsideRange(sent.Length);

    /// <summary>The key of the operand entry the READ, WRITE or REWRITE about to execute names (<see cref="FileRegistry.NameOperandEntry"/>), for a file with
    /// a FORMAT clause (ISO/IEC 1989:2002 §2002:13.16.22.3 GR2c) or a CODE-SET clause (§2023:13.18.13.4 GR4) and no record description entry, or null. The program names it just before the statement,
    /// and the governed statement clears it when it ends, whatever its outcome.</summary>
    internal string? NamedOperandEntry { get; set; }

    /// <summary>The failing status of <see cref="CommitGate"/>, or null: the call every organization's WRITE and
    /// REWRITE makes once its own rules have passed and before it changes anything.</summary>
    private protected string? RefusedAtCommit() => CommitGate?.Invoke();

    /// <summary>The hold on the RECORD the statement changes (<see cref="IRecordHold"/>), taken by each organization after
    /// <see cref="CommitGate"/> and before it changes the file. Null when no other file connector can come between the statement's
    /// lock test and its change and the statement sets no lock. Set and cleared by the registry around the statement.</summary>
    internal IRecordHold? RecordHold { get; set; }

    /// <summary>The record no other file connector has locked and, until the governed statement now executing waits or ends, none can lock
    /// (<see cref="IsAloneInStatement"/>), or <see cref="EveryRecord"/>; null when that is not known. The statement changes such a record without a hold of its own.</summary>
    internal string? FoundUnlocked { get; set; }

    /// <summary>The statement ends, or it waited and others may have changed the file meanwhile: what it found so far says nothing any more.</summary>
    internal virtual void ForgetFound() => FoundUnlocked = null;

    /// <summary><see cref="FoundUnlocked"/> when no record of the file is locked. No record's identity is empty.</summary>
    internal const string EveryRecord = "";

    /// <summary>Whether no statement of another run unit is executed on the physical file while this connector's is, so that no other run unit can lock a record meanwhile. False for
    /// every organization without a store.</summary>
    internal virtual bool IsAloneInStatement => false;

    /// <summary>The status that refuses the statement the hold on <paramref name="recordId"/> once its RETRY phrase is spent, or null
    /// when the record is held or needs no hold. <paramref name="waited"/>: the statement waited for another run unit, so what it
    /// read of the file before may be stale.</summary>
    private protected string? RecordHoldRefusal(string recordId, out bool waited)
    {
        waited = false;
        if (RecordHold is not { } hold) return null;
        int attempts = 0;
        string status = RetryDiscipline.RetryLoop(() => { attempts++; return hold.Attempt(recordId); }, StatementRetry.Kind, StatementRetry.Amount, waiter: this);
        waited = attempts > 1;
        return status == FileStatusCode.Success ? null : status;
    }

    /// <summary>The RETRY phrase of the governed statement now executing (§2023:14.7.9; none outside one), which the keyed
    /// organizations' holdings test applies to a transaction's lock (§2023:14.9.51.4 GR16).
    /// Set and cleared by the registry around the statement, as <see cref="CommitGate"/> is.</summary>
    internal (FileRetryKind Kind, long Amount) StatementRetry { get; set; }

    /// <summary>Whether a transaction may hold a record of this connector's physical file in the FILE (a keyed store's
    /// HOLDINGS tree is not empty), so a READ's lock question cannot be answered from
    /// the region alone. False for every organization without a store.</summary>
    internal virtual bool HoldingsMayExist => false;

    /// <summary>Set the I-O status directly (facade-level conditions: a locked-file OPEN, a REEL/UNIT CLOSE), an
    /// attempted access like any other status assignment.</summary>
    public void SetStatus(string status) => Status = status;

    /// <summary>The EC-I-O LEVEL-3 exception-name a rule named for the last I-O operation on this connector,
    /// when one did; <see langword="null"/> when ISO §2023:9.1.13.1's status→EC correspondence is the answer.
    /// <para><b>Why a connector needs this at all.</b> §2023:9.1.13.1 maps an I-O status's first digit to an
    /// exception-name, and that map covers every EC-I-O condition the standard reaches through a status. It does
    /// not cover EC-I-O-LINAGE: §2023:13.18.34.4 GR6b 2 sets that condition to exist by NAME, and no status value
    /// corresponds to it, so an operation stopped by it has to report a status (§2023:9.1.13.1: the value <i>"is set
    /// during the execution of a … WRITE statement"</i>, and §2023:14.6.13.1.3 #3 routes a fatal EC-I-O through
    /// §2023:9.1.13's rules, which are rules about the status) AND the name, because the status alone would raise the
    /// wrong condition. §2023:14.6.13.1.1 licenses the override: <i>"Unless otherwise specified, if more than one
    /// exception is detected during the execution of a statement, the one that is set to exist is undefined"</i>,
    /// GR6 b) 2 is the "otherwise specified".</para>
    /// <para>it is per-operation, not per-connector state: the <see cref="Status"/> setter, the one I-O-status
    /// assignment path, clears it, so a named condition cannot outlive the operation that named it and be read
    /// by the next verb's hook. Set it with <see cref="SetIoCondition"/>, never by assigning the two
    /// separately.</para></summary>
    public string? IoConditionName { get; private set; }

    /// <summary>The rule a fatal I-O status that no FILE STATUS clause and no USE procedure covers cites, in the executing element's
    /// edition (<see cref="ExceptionEngine.EditionRule"/>): at COBOL-85 the I-O status paragraph of the
    /// file's own module (<see cref="IoStatus1985.CriticalStatusRule"/>), from COBOL-2002 on §2023:9.1.13.1.</summary>
    internal string UncoveredFatalStatusRule =>
        RunUnit.Current.Exceptions.EditionRule(IoStatus1985.CriticalStatusRule(DeclaredOrganization), "§2023:9.1.13.1");

    /// <summary>Report an operation whose exception condition a rule names rather than leaving to §2023:9.1.13.1's
    /// status→EC correspondence, an unsuccessful one (§2023:13.18.34.4 GR6b 2's EC-I-O-LINAGE) or a successful one
    /// (§2023:14.9.51.4 GR27a)'s EC-I-O-EOP / EC-I-O-EOP-OVERFLOW, which the correspondence cannot reach because a
    /// clean '00' corresponds to no condition at all): the status and the name are set together and returned, so the two
    /// cannot be assigned out of order (the <see cref="Status"/> setter clears the name).</summary>
    protected string SetIoCondition(string status, string ecName)
    {
        Status = status;
        IoConditionName = ecName;
        return status;
    }

    /// <summary>Put back the I-O status, and the exception-name with it, of the operation that preceded a CLOSE no statement of the program is
    /// told of (<see cref="FileRegistry.CloseLeftOpen"/>). It is no operation's outcome, so it is not an assignment of <see cref="Status"/>.</summary>
    internal void KeepStatus(string status, string? ecName) => (_status, IoConditionName) = (status, ecName);

    /// <summary>The connector has been opened, attempted to be opened, or otherwise attempted to be accessed (ISO
    /// §2023:15.28.4 RV2a / §2023:15.29.4 RV2a): FUNCTION EXCEPTION-FILE(connector) returns two spaces until this is true.
    /// Set by the <see cref="Status"/> setter, i.e. by every statement that assigns an I-O status; a never-touched
    /// SELECTed connector stays false.</summary>
    public bool EverAccessed { get; private set; }

    /// <summary>The file-name exactly as spelled in the SELECT clause (ISO §2023:15.28.4 RV1c/r2b, §2023:15.29.4 RV1c/r2b,
    /// "the file-name exactly as specified in the SELECT clause"), carried from the compiler's FileModel at
    /// registration; the registry KEY is an emit-side namespace and is never displayed.</summary>
    public string SelectName { get; set; } = "";

    /// <summary>True for a SELECT OPTIONAL file (ISO §2023:14.9.27.4 GR13/GR17).</summary>
    public bool IsOptional { get; set; }

    /// <summary>The ISO edition the PROGRAM that selected this FILE was compiled for (85 / 2002 / 2014 /
    /// 2023, the CLI's <c>--std</c>), carried from the compiler at registration exactly as
    /// <see cref="SelectName"/> and <see cref="IsOptional"/> are. It is the argument every
    /// runtime-side per-edition behaviour gate passes to
    /// <see cref="DialectBehaviors.IsActive(DialectBehavior, int)"/>: the one place a rule that the standard
    /// changed is written down.
    /// <para>Per connector, not per process and not per registry: a run unit may link programs from separate
    /// compilations, and the rule that governs a file's records is the one the source element that described
    /// the file was compiled under, the same reasoning that makes <c>SignEncoding</c> a property of the
    /// compiled program. It defaults to the newest edition, which is also the CLI's default target, so a
    /// connector constructed outside a registration (a focused runtime unit test) behaves as
    /// <c>--std 2023</c>.</para></summary>
    public int Edition { get; set; } = 2023;

    /// <summary>Is the FILE SHARING facility in effect for this connector's PROGRAM? It is a COBOL-2002
    /// module (<see cref="DialectBehavior.FileSharingFacility"/>; Annex A.4.7, optional), so at <c>--std 85</c> it is not:
    /// the Table 19 arbitration of the OPEN (§2023:14.9.27.4) is not asked, no file lock is established against other run units
    /// (§2023:9.1.15) and the file sharing conflict status '61' (§2023:9.1.13.9 GR1) is never produced; in its place 1985's own
    /// rule answers an OPEN of a physical file another connector of the run unit holds open with '41' (§1985:VII.1.3.5,
    /// §1985:II.2). The one READ of the behaviour for the connector and the registry: the arbitration and the
    /// default mode (<c>OpenStatement.Attempt</c>), the cross-run-unit lock and a host refusal's status
    /// (<see cref="Open"/>) all ask this and never an inline edition comparison.</summary>
    internal bool SharingFacilityInEffect => DialectBehaviors.IsActive(DialectBehavior.FileSharingFacility, Edition);

    /// <summary>Must this connector's releases and reads account for another FILE connector?
    /// Where the file sharing facility is in effect, the sharing mode's file lock is the answer and it is
    /// fixed at OPEN (<see cref="HostFile.AdmitsAnotherRunUnit"/>: every mode but <c>NO OTHER</c> may meet a
    /// sibling at any moment, in this run unit or another, so every WRITE is released to the medium). At COBOL-85 no other
    /// connector of the run unit can be open on the physical file while this one is (an OPEN of an open physical file answers
    /// '41', §1985:VII.1.3.5), and no run unit is promised another's records (§2023:A.4.1: the facility's rules are optional
    /// with it), so a lone writer buffers its OUTPUT until the area fills or the file closes, as the 2002 program with no
    /// sharing clause does.</summary>
    internal bool OtherConnectorsMayShare => SharingFacilityInEffect && HostFile.AdmitsAnotherRunUnit(HostShare);

    /// <summary>The registry's per-physical-file record-store table (§2023:14.9.10.4 GR5's "removed
    /// from the physical file"): the keyed connectors attach their record images through it so every connector
    /// over one host path sees one store. Null (a connector constructed outside a registry, e.g. a focused
    /// unit test) keeps the private-store behavior.</summary>
    internal StoreTable? SharedStores { get; set; }

    /// <summary>The live state of the physical file this connector is associated with: the one object that
    /// stands for the medium, held by every connector opened through a registry, whatever its SELECT declared.
    /// <para>Every connector, because the questions answered off it are not all record-locking questions.
    /// Table 19 arbitrates every open over this state already (<c>st.Open[name]</c> records
    /// every successful one), and two clause-less connectors may share one
    /// physical file, so "this SELECT wrote a SHARING or LOCK MODE clause" cannot gate a rule about what the
    /// medium holds. <see cref="PhysicalFileTable.State.ReleaseGeneration"/> is such a rule: §2023:14.9.30.4 GR21c
    /// selects <i>"the first existing record in the physical file"</i> regardless of any clause.</para></summary>
    internal PhysicalFileTable.State? Physical { get; private set; }

    /// <summary>The §2023:9.1.16 record-locking view of <see cref="Physical"/>, non-null only for a connector whose
    /// current OPEN can SET record locks: a LOCK MODE clause under a sharing mode other than NO OTHER
    /// (<c>ConnectorShare.RecordLocksSetUnder</c>, §2023:12.4.5.9.4 GR1 and GR3). A SHARING clause alone, a SHARING or RETRY
    /// phrase on the OPEN and the NO OTHER mode confer none. It is
    /// what the release-ordinal mint a shared <c>OPEN EXTEND</c> numbers its appended records from reads,
    /// and the gate is the record-locking one because the ordinal is the lock identity:
    /// §2023:12.4.5.9.4 GR1b.2 leaves a clause-less connector's record locking to the implementor and this
    /// compiler's determination is <see cref="FileLockMode.None"/>, so there is no identity to
    /// mint and no whole-file measurement to pay for.
    /// <para>One fact, one field, one derivation. Participation is not a separate <c>bool</c>
    /// beside the registry's own posture map, which is two independently maintained answers to one question
    /// (that would be a second writer); it is a computed view of <see cref="Physical"/> and the flag
    /// <see cref="AssociatePhysical"/> sets alongside it, so a connector that "participates" but holds no
    /// shared state still cannot be expressed.</para></summary>
    internal PhysicalFileTable.State? SharedPhysical => _locksRecords ? Physical : null;

    private bool _locksRecords;

    /// <summary>The one writer of both facts above, so they cannot fall out of step: the registry calls it
    /// in exactly one place, immediately before the connector's OPEN body runs (the ordering,
    /// <c>OpenCore</c> reads them, so assigning afterwards would open every stream on the previous open's
    /// answer).</summary>
    /// <param name="physical">The physical file's shared state, every connector gets it.</param>
    /// <param name="lockOwner">The connector's registry name, which the physical file's record-lock table holds its locks under (<see cref="LockOwner"/>).</param>
    /// <param name="locksRecords">Whether this open's connector sets record locks (<c>ConnectorShare.RecordLocksSetUnder</c>: a LOCK MODE clause under a mode other than NO OTHER). A registered SHARING posture alone is not participation.</param>
    internal void AssociatePhysical(PhysicalFileTable.State physical, string lockOwner, bool locksRecords)
    {
        Physical = physical;
        LockOwner = lockOwner;
        _locksRecords = locksRecords;
    }

    /// <summary>The name the run unit's record-lock table holds this connector's locks under (<see cref="PhysicalFileTable"/>
    /// keys an owner by the connector's registry name): the connector does not know it from its own construction, and what a
    /// CLOSE under commit control keeps must be able to give its record locks back without the registry, so the
    /// registry hands it down with the physical file's state at every OPEN (<see cref="AssociatePhysical"/>).</summary>
    internal string LockOwner { get; private set; } = "";

    /// <summary>The ISO §2023:9.1.15 <b>file lock</b> this connector's own host handles carry: <i>"The successful
    /// opening of a file establishes a file lock for the applicable sharing rules, thereby preventing other run
    /// units from opening that file with incompatible sharing rules."</i> derived, in one place, by
    /// <see cref="FileLockPosture.OfSharingMode"/> from the connector's arbitrated sharing mode; the registry
    /// assigns it immediately before the OPEN body runs and nothing re-assigns it while the connector is open
    /// (Table 19 admits a pair only when each side's posture already admits the other's access).
    /// <para>The posture follows the sharing mode, never whether the SELECT wrote a SHARING or LOCK MODE clause:
    /// <c>SHARING WITH NO OTHER</c>, which §2023:9.1.15 GR1) calls <i>exclusive access</i>, excludes every other opener,
    /// and two clause-less connectors that Table 19 permits to share one file are both admitted.</para></summary>
    internal FileShare HostShare => _ownedWritesAdmitted
        ? FileLockPosture.WhenOwedWritesAreAdmitted(HostSharing)
        : FileLockPosture.OfSharingMode(HostSharing);

    /// <summary>Whether this OPEN is the second attempt, made after the host's share mode refused the first although
    /// Table 19 admitted it, so the connector's handle takes <see cref="FileLockPosture.WhenOwedWritesAreAdmitted"/> instead
    /// of the sharing mode's own file lock (<see cref="Open"/>). Written only by the OPEN, before its body.</summary>
    private bool _ownedWritesAdmitted;

    /// <summary>The sharing mode this connector's current OPEN is arbitrated under (§2023:9.1.15: the OPEN's SHARING
    /// phrase, else the file control entry's clause, else the implementor default of the open mode), the one
    /// fact both halves of the file lock derive from: the host share mode of the connector's own handle
    /// (<see cref="HostShare"/>) and the cross-run-unit region lock (<see cref="RunUnitFileLock"/>). The registry
    /// assigns it immediately before the OPEN body runs; outside a registry nothing has arbitrated, so it is the
    /// READ ONLY posture.</summary>
    internal FileSharing HostSharing { get; set; } = FileSharing.ReadOnly;

    /// <summary>The §2023:9.1.15 file lock this connector holds against other run units while it is open: the part
    /// of the lock a host's <see cref="FileShare"/> cannot say (<see cref="RunUnitFileLock"/>);
    /// null where the host cannot hold it and the share mode of the connector's own handle is all there is.</summary>
    private RunUnitFileLock? _runUnitLock;

    /// <summary>Establish the cross-run-unit file lock of the OPEN in <paramref name="mode"/>. Returns the
    /// failing I-O status (§2023:9.1.13.9 GR1's '61', <i>"that physical file is already open by another file
    /// connector in a manner that conflicts with this request"</i>) or null when the lock is held or the host
    /// cannot hold one.
    /// <para>OUTPUT asks a host whose share modes are the lock first (<see cref="HostFile.ShareModesAreMandatory"/>).
    /// Table 19's OUTPUT rows are unsuccessful against every column (§2023:9.1.13.9 GR1e), but an OUTPUT open
    /// <i>creates</i> the file (it truncates what is there) and a host share mode only refuses an open whose ACCESS
    /// it excludes, so a handle that admits a writer admits the truncation: on Windows, an <c>OPEN
    /// OUTPUT</c> in a second run unit would answer '00' against a file the first held open <c>SHARING WITH ALL
    /// OTHER</c>, and empty it. A <see cref="FileShare.None"/> request (<see cref="HostFile.IsHeldByAnother"/>)
    /// is refused by every outstanding handle there is, which is exactly the OUTPUT rows' meaning, and it is made
    /// before anything is created (§2023:14.9.27.4 GR25, <i>"If the execution of the OPEN statement is unsuccessful, the
    /// file is not affected"</i>). Every host also has the column lock (<see cref="RunUnitFileLock"/>, Windows too),
    /// which refuses an OUTPUT like every other cell of the table; a host without mandatory share modes
    /// has only it, and asks a regular file only: the probe is a read open, which on a FIFO waits for a writer that is
    /// this program's own next statement.</para></summary>
    /// <param name="mode">The open mode being established.</param>
    /// <param name="existedBeforeBody">True before <see cref="OpenCore"/> on a file that is present; false after
    /// the body created it, when the connector's own handle would make the OUTPUT question answer yes.</param>
    private string? TakeRunUnitFileLock(FileOpenMode mode, bool existedBeforeBody)
    {
        // §2023:9.1.15's file lock belongs to the file sharing facility, which COBOL-85 does not have (A.4.1: the facility's
        // rules and I-O status values are optional with it): no lock, no column, no '61'.
        if (!SharingFacilityInEffect) return null;
        if (existedBeforeBody && mode == FileOpenMode.Output && HostFile.ShareModesAreMandatory && HeldByAnotherHandle())
            return FileStatusCode.FileSharingConflict;
        // A kept handle that excludes every other OPEN (a CLOSE under SHARING WITH NO OTHER, KeptHandleExcludesEveryOpen)
        // is Table 19's NO OTHER column itself: no other run unit can hold the file beside it, and the column holder of a
        // host whose holder is a handle of its own (HandleColumnLockHost) would be refused by it, '61' for the
        // connector's own re-OPEN. The lock is taken after the body, through the handle that replaced the kept one.
        if (existedBeforeBody && HostFile.ShareModesAreMandatory && KeptHandleExcludesEveryOpen) return null;
        // A FILE lock the CLOSE kept (KeepRunUnitFileLock) is replaced by this OPEN's, never given back first: the kept
        // column refuses this OPEN's as another holder's, and releasing it to get out of its way would leave the file unlocked for
        // an instant, and again when the OPEN was unsuccessful. A refusal leaves it exactly as the CLOSE left
        // it (§2023:14.9.27.4 GR25).
        bool owesWrites = OwesWrites(mode, existedBeforeBody);
        if (KeptFileLock is { } kept)
            switch (kept.Amend(HostSharing, mode, owesWrites))
            {
                case RunUnitFileLock.Outcome.Refused: return FileStatusCode.FileSharingConflict;
                case RunUnitFileLock.Outcome.Held:
                    (_runUnitLock, _runUnitLockWasKept) = (kept, true);
                    TakeKeptFileLockOver();
                    return null;
                default: return null;   // this host cannot hold the lock now: the kept one stands, and ends with the success
            }
        return RunUnitFileLock.Take(StoredAt, HostSharing, mode, out _runUnitLock, owesWrites) == RunUnitFileLock.Outcome.Refused
            ? FileStatusCode.FileSharingConflict
            : null;
    }

    /// <summary>Whether <see cref="_runUnitLock"/> is the lock the CLOSE kept, amended by this OPEN
    /// (<see cref="TakeRunUnitFileLock"/>).</summary>
    private bool _runUnitLockWasKept;

    /// <summary>Give the OPEN connector's Table 19 column back, the ROLLBACK being about to remove the file under it
    /// (<see cref="KeyedConnector.LeaveTheRemovedFile"/>): on a host that publishes it through a handle on the file, that handle
    /// refuses the removal (<see cref="RunUnitFileLock.Suspend"/>). The CLOSE gives the lock itself back.</summary>
    private protected void SuspendRunUnitFileLock() => _runUnitLock?.Suspend();

    /// <summary>The unsuccessful OPEN gives its file lock back (§2023:9.1.15: only a successful opening establishes one), or, when
    /// it is the kept lock this OPEN amended, returns it to the organization's kept state as the CLOSE left it
    /// (<see cref="TryRestoreKeptFileLock"/>).</summary>
    private void ReleaseRunUnitFileLock()
    {
        var (held, wasKept) = (_runUnitLock, _runUnitLockWasKept);
        (_runUnitLock, _runUnitLockWasKept) = (null, false);
        if (held is null) return;
        if (!wasKept || !TryRestoreKeptFileLock(held)) held.Dispose();
    }

    /// <summary>The cross-run-unit file lock handed to the organization by a CLOSE that keeps it (§2023:14.9.7.4 GR4: <i>"For
    /// files specified in active APPLY COMMIT clauses that have been closed and not reopened prior to the COMMIT statement,
    /// the file locks are released."</i>, so until that COMMIT they are not): the connector does not hold it, so the
    /// CLOSE's own release passes it by, and the organization gives it back at the COMMIT or ROLLBACK.</summary>
    private protected RunUnitFileLock? KeepRunUnitFileLock()
    {
        var kept = _runUnitLock;
        _runUnitLock = null;
        KeptOpenColumn = Table19.Column(HostSharing, Modes.Mode);
        return kept;
    }

    /// <summary>The Table 19 column of the OPEN whose state the last CLOSE under commit control kept
    /// (<see cref="KeepRunUnitFileLock"/>): what the kept state holds the file in where the host publishes no file lock of its own
    /// (a NO OTHER handle's share mode is its lock, <see cref="TakeRunUnitFileLock"/>).</summary>
    private protected ExistingSharingColumn? KeptOpenColumn { get; private set; }

    /// <summary>Is the (present) physical file held open by a handle that is not this connector's own
    /// (<see cref="HostFile.IsHeldByAnother"/>)? A handle the connector's CLOSE kept (<see cref="HoldsKeptHandle"/>) is its
    /// own: §2023:9.1.13.9 GR1e speaks of <i>"another file connector"</i>, so a re-OPEN OUTPUT is not refused by it.
    /// <para>One rule for every organization that keeps a handle: the kept handle's own share mode refuses the probe,
    /// so it is given back for the instant of the question (<see cref="KeptHandleGiveBack.GiveHandleBack"/>) and, when another
    /// handle does hold the file, taken again before the OPEN answers '61' (§2023:14.9.27.4 GR25); when none does, it stays away and
    /// the OPEN takes its own, its end taking the kept one again or letting it go as the organization's OPEN does for any handle it
    /// replaced.</para></summary>
    private bool HeldByAnotherHandle()
    {
        if (!HoldsKeptHandle || KeptGiveBack() is not { } givenBack) return ProbeHeldByAnother();
        givenBack.GiveHandleBack(forTheOpen: true);
        if (!ProbeHeldByAnother()) return false;
        givenBack.TakeBackAfterTheProbe();
        return true;
    }

    /// <summary>The host's probe behind <see cref="HeldByAnotherHandle"/>, beside what the connector's CLOSE kept of the
    /// column lock. A kept FILE lock that is itself a handle on the FILE (the Windows column holder,
    /// <see cref="HandleColumnLockHost"/>) is the connector's own too, and it stays held through the
    /// question (<see cref="RunUnitFileLock.Amend"/> replaces it after the probe, with no instant in which the file is
    /// unlocked), so the probe is the one that admits it (<see cref="HostFile.IsWrittenOrExcludedByAnother"/>);
    /// every other run unit's connector is refused by the OUTPUT row's columns, which refuse every column.</summary>
    private protected bool ProbeHeldByAnother() => KeptFileLock is { HoldsAHandle: true }
        ? HostFile.IsWrittenOrExcludedByAnother(StoredAt)
        : HostFile.IsHeldByAnother(StoredAt);

    /// <summary>The file lock this connector's CLOSE kept (<see cref="KeepRunUnitFileLock"/>) and its re-OPEN has not yet
    /// replaced, or null. It ends when the connector is reopened (§2023:14.9.7.4 GR4, <i>"closed and not reopened"</i>): the OPEN
    /// replaces it by its own (<see cref="TakeRunUnitFileLock"/>), which the kept one would otherwise refuse as another
    /// holder's.</summary>
    private RunUnitFileLock? KeptFileLock => KeptFileLockSlot?.Lock;

    /// <summary>The one slot the organization keeps its CLOSE's FILE lock in, while it keeps state from a CLOSE
    /// under commit control, else null: every organization's kept file lock lives through the same protocol
    /// (<see cref="IO.KeptFileLockSlot"/>), and only where the slot lives is the organization's.</summary>
    private protected virtual KeptFileLockSlot? KeptFileLockSlot => null;

    /// <summary>What this closed connector's CLOSE under COMMIT control kept, as Table 19 sees it (§2023:14.9.7.4 GR4: its file lock
    /// stands until the COMMIT or ROLLBACK): whether it still holds the file against another opener (a kept handle, or a
    /// published kept file lock), and the column it holds it in, the kept file lock's, or, the host publishing none, the column
    /// of the OPEN whose handle it kept. The registry reads them to tell a sharing conflict of the run unit's own from another
    /// run unit's (<c>SharingPolicy.RunUnitHoldsAgainst</c>).</summary>
    internal bool KeepsTheFile => HoldsKeptHandle || KeptFileLock?.Column is not null;

    /// <inheritdoc cref="KeepsTheFile"/>
    internal ExistingSharingColumn? KeptColumn => KeptFileLock?.Column ?? (HoldsKeptHandle ? KeptOpenColumn : null);

    /// <summary>Whether this (closed) connector still holds a kept handle (<see cref="HoldsKeptHandle"/>) whose share mode
    /// refuses every other open of the file (<see cref="FileShare.None"/>: a CLOSE under SHARING WITH NO OTHER), so that no
    /// other run unit can hold the file while it stands (<see cref="TakeRunUnitFileLock"/>).</summary>
    private bool KeptHandleExcludesEveryOpen => KeptHandleShare is { } share && !HostFile.AdmitsAnotherRunUnit(share);

    /// <summary>Does the handle this OPEN in <paramref name="mode"/> holds stand OPEN for writing though the mode is INPUT?
    /// That is an INPUT opener that still owes its transaction's writes:
    /// the one connector Table 19 admits beside a READ ONLY request while a
    /// share mode cannot (<see cref="FileLockPosture.WhenOwedWritesAreAdmitted"/>). It is published with the connector's column
    /// (<see cref="RunUnitFileLock.Take(string, FileSharing, FileOpenMode, out RunUnitFileLock?, bool)"/>,
    /// <see cref="RunUnitFileLock.Amend"/>), so another run unit's second attempt yields to this handle and to no other writer
    /// (<see cref="RunUnitFileLock.AnotherOwesWrites"/>). The column is taken before the body, so a lock a kept column is
    /// replaced by is published with the fact at once, never an instant after (the handle a CLOSE under commit control kept is
    /// already open for writing): <see cref="WillTakeWritableHandle"/> says what the body will take, and after the body
    /// <see cref="FileLock"/> says what it took.</summary>
    private bool OwesWrites(FileOpenMode mode, bool existedBeforeBody) =>
        mode is FileOpenMode.Input && (existedBeforeBody ? WillTakeWritableHandle(mode) : FileLock is { CanWrite: true });

    /// <summary>Will the OPEN body of this organization take a handle open for writing in <paramref name="mode"/>, when it
    /// takes the access its own mode implies (<see cref="HostAccess"/>) except for what a CLOSE under commit control kept
    /// (<see cref="OwesWrites"/>)? Only a keyed connector keeps a handle; false for every other.</summary>
    private protected virtual bool WillTakeWritableHandle(FileOpenMode mode) => false;

    /// <summary>The OPEN replaced <see cref="KeptFileLock"/> by its own: the connector holds that lock now, and the
    /// organization's kept state does not.
    /// <para>The kept column lock is never free while its owner lives: the re-OPEN's own column replaces it on the same
    /// hold (<see cref="RunUnitFileLock.Amend"/>, which publishes the new column before it gives the old one back), and an
    /// unsuccessful OPEN puts the old one back (<see cref="TryRestoreKeptFileLock"/>), so no other run unit's OPEN against the
    /// kept column is admitted in an instant between.</para></summary>
    private void TakeKeptFileLockOver() => KeptFileLockSlot!.TakeOver();

    /// <summary>The OPEN that replaced a kept file lock (<see cref="TakeKeptFileLockOver"/>) was unsuccessful: the
    /// organization puts the lock back on the column the CLOSE kept (<see cref="RunUnitFileLock.Revert"/>) and into its kept
    /// state, because an unsuccessful OPEN leaves the file as it was (§2023:14.9.27.4 GR25, <i>"If the execution of the OPEN
    /// statement is unsuccessful, the file is not affected"</i>) and the file stays closed and not reopened until the COMMIT
    /// (§2023:14.9.7.4 GR4). False when it keeps nothing any more (an OPEN OUTPUT whose creation landed ended the kept state; one
    /// that was refused leaves it in place) or the host will not publish the column again; the caller then
    /// ends the lock.</summary>
    private bool TryRestoreKeptFileLock(RunUnitFileLock held) => KeptFileLockSlot is { } slot && slot.TryRestore(held);

    /// <summary>Whether this connector's CLOSE keeps its RECORD locks (and its file lock): §2023:14.9.6.4 GR9, <i>"Except when the
    /// file is specified in an APPLY COMMIT clause, the file lock and any record locks associated with the file connector
    /// referenced by file-name-1 are released by the execution of the CLOSE statement"</i>; §2023:9.1.16 releases a
    /// commit-controlled file's only at a COMMIT or a ROLLBACK. Asked by the registry's CLOSE (<c>SharedClose</c>) before the
    /// connector's own close runs, and by the connector's close itself (<c>KeyedConnector.CloseCore</c>), so the lock release
    /// and the handle that carries the locks are one decision. False for a connector no APPLY COMMIT clause names.</summary>
    internal virtual bool CloseKeepsLocks => false;

    /// <summary>Whether this (closed) connector still holds the host handle its CLOSE under commit control kept, the
    /// §2023:9.1.15 file lock until the COMMIT.</summary>
    private protected bool HoldsKeptHandle => KeptHandleShare is not null;

    /// <summary>The share mode of the host handle this (closed) connector's CLOSE under COMMIT control kept, or null while it holds
    /// none: the one fact each organization states about its kept handle, from which every question the OPEN asks
    /// of it is answered here (<see cref="HoldsKeptHandle"/>, <see cref="KeptHandleExcludesEveryOpen"/>). A handle the OPEN in
    /// progress adopted as its own is still the kept one until the OPEN ends.</summary>
    private protected virtual FileShare? KeptHandleShare => null;

    /// <summary>The organization's give-back of what its CLOSE under COMMIT control kept, built but not yet given
    /// (<see cref="KeptHandleGiveBack"/>): the kept handle as it stands now and the slot of the kept file lock. Null when
    /// the connector keeps nothing a give-back reaches. The two questions that give the handle back are asked here, for every
    /// organization (<see cref="HeldByAnotherHandle"/>, <see cref="GiveBackForRemoval"/>).</summary>
    private protected virtual KeptHandleGiveBack? KeptGiveBack() => null;

    /// <summary>The OPEN has probed <see cref="HostPath"/> and found it <paramref name="presence"/> Present or Absent
    /// (<see cref="OpenOnce"/>, before the file lock and the organization's body): what this connector's CLOSE under commit control
    /// kept, if it was kept on another physical file than the one the path names now (the kept one removed or renamed away
    /// outside the run unit, and another made at the path or none) is handed to the registry, which keeps it
    /// for the COMMIT, the ROLLBACK and the run unit's end as it keeps the state of a connector associated with another file.
    /// A keyed connector's kept state carries its transaction; a sequential one's kept handle
    /// carries none, its changes being the run unit's (<see cref="Sharing.RunUnitChanges"/>), so it is given back.</summary>
    private protected virtual void RetireWhatWasKeptOfAnotherFile(FilePresence presence) { }

    /// <summary>The ACCESS this connector's own long-lived host handle takes of the physical file in
    /// <paramref name="mode"/>: what a sibling connector's §2023:9.1.15 file lock has to admit for this connector to
    /// open at all (FileLockPostureDriftTests measures that every Table-19-admitted pair does).
    /// <para>The default is the open mode's floor (<see cref="FileLockPosture.AccessOf"/>): INPUT reads, OUTPUT
    /// and EXTEND write, I-O does both. An organization that needs more of the physical FILE than its OPEN
    /// mode implies says so here, because the host cannot guess it: a format that is
    /// rewritten whole (the keyed organizations' framed store) must read the existing records in every
    /// writable mode before it can write them back, so its EXTEND handle asks for
    /// <see cref="FileAccess.ReadWrite"/>. A handle opened with the mode-derived guess would admit only the
    /// write and the host would refuse the read, which is a '30' arriving by another route.</para>
    /// <para>it is stated, not assumed, of the handle itself: every organization opens its
    /// long-lived handle with this value and spells no access of its own (the one narrowing is the sequential
    /// OUTPUT writer's, to the mode's floor, when the host refuses the read half), and
    /// <c>FileLockPostureDriftTests.EveryOrganisationsLiveHandleTakesItsHostAccess</c> reads the access the host
    /// granted off <see cref="FileLock"/> for every (organization × open mode × posture), so a handle spelled with
    /// its own access fails there even while the value here stays inside the band.</para>
    /// </summary>
    internal virtual FileAccess HostAccess(FileOpenMode mode) => FileLockPosture.AccessOf(mode);

    /// <summary>The host stream that is this connector's §2023:9.1.15 file lock while it is open: the long-lived handle
    /// carrying <see cref="HostShare"/> and opened with <see cref="HostAccess"/>, through which the connector's
    /// records travel and its §2023:9.1.16 record locks are published (<see cref="RecordLocks"/>). Null while no handle is
    /// held: before the OPEN body takes one, after the CLOSE (§2023:9.1.15, <i>"The file lock is removed by an explicit or
    /// implicit CLOSE statement executed for that file connector"</i>), and for an arm with no physical file to hold
    /// (an absent OPTIONAL file opened INPUT).
    /// <para>Its <see cref="FileStream.CanRead"/>/<see cref="FileStream.CanWrite"/> are what the host granted, the one
    /// answer to what the handle takes: the region-lock endpoint's writability is read off it, never re-derived from
    /// the open mode. Abstract, so a new organization states its handle rather than inheriting a
    /// null that would leave the drift measurement nothing to measure.</para></summary>
    internal abstract FileStream? FileLock { get; }


    /// <summary>Release whatever host handle this connector's <see cref="OpenCore"/> took before the OPEN turned
    /// out to be unsuccessful: §2023:9.1.15 establishes a file lock on <i>"The SUCCESSFUL opening of a file"</i> and
    /// §2023:14.9.27.4 GR25 leaves an unsuccessful one with <i>"the file … not affected"</i>, so an unsuccessful OPEN
    /// shall leave no handle behind at all.
    /// <para>The CLOSE cannot do it, which is why this hook exists rather than a comment asking each
    /// organization to be careful: <see cref="Close"/> answers '42' and never reaches <see cref="CloseCore"/>
    /// for a connector that is not open (§2023:9.1.13.7 GR2), so a handle taken by a body that then failed or
    /// threw would be held until the process ended, a file lock against other run units that no COBOL
    /// statement could remove. The base does nothing because a connector that takes no handle has nothing to
    /// release; every organization that takes one overrides it, and the override is the same code its
    /// <see cref="CloseCore"/> already runs.</para></summary>
    protected virtual void AbandonOpen() { }

    /// <summary>Freeze the collating sequences this connector's keys are ordered by, for the OPEN about to run and the
    /// file it opens (ISO §2023:12.4.5.7.4 GR1: <i>"Each collating sequence is a fixed file attribute"</i>). Called first in
    /// <see cref="Open"/>, before §2023:14.9.27.4 GR10 compares the declared attributes with the file's, so the comparison,
    /// the attributes a creating OPEN records and every key comparison while the file is open use one sequence: a SET
    /// LOCALE issued while the file is open cannot reorder it. The base does nothing: only an indexed file has keys
    /// ordered by a collating sequence.</summary>
    private protected virtual void FreezeOpenSequences() { }

    /// <summary>The OPEN is the operation that requires the locale of a KEY's collating sequence (ISO §2023:8.2.1: <i>"If the
    /// locale is not found during an operation requiring a locale, the EC-LOCALE-MISSING exception condition is set to
    /// exist and the operation is unsuccessful"</i>): the sequence is a fixed file attribute (§2023:12.4.5.7.4 GR1) that a creating
    /// OPEN sets and every other OPEN of a present file compares (§2023:14.9.27.4 GR10). Resolves every frozen sequence, asked
    /// before either happens; the condition it throws makes the OPEN unsuccessful with I-O status '30' and its own name
    /// (<see cref="SetIoCondition"/>), and later statements use the collators it settled, so none of them can raise it.
    /// An OPEN that neither creates a file nor finds one ('35', or an absent OPTIONAL file opened INPUT) requires no locale.
    /// The base does nothing: only an indexed file has key sequences.</summary>
    private protected virtual void RequireOpenSequences() { }

    /// <summary>Is <paramref name="condition"/> one that the use of a key's collating sequence sets to exist
    /// (<see cref="Exceptions.ExceptionCatalog.KeySequenceMaskNames"/>)? It then belongs to the input-output statement, which answers
    /// it with an unsuccessful I-O status and the condition's name before any procedure runs (ISO §2023:9.1.13.1).</summary>
    private protected static bool IsKeySequenceCondition(Exceptions.CobolFatalException condition) =>
        !condition.Dispatched && Exceptions.ExceptionCatalog.IsKeySequenceName(condition.EcName);

    /// <summary>The OPEN MODE (ISO §2023:9.1.4) (whether the connector is open, the mode it is open in or an OPEN
    /// attempts, the USE-declarative statement mode) and the §2023:9.1.13.7 logic-error table every verb's open-mode
    /// precondition asks (<see cref="OpenModeMachine.Transition"/>). <see cref="Open"/> and
    /// <see cref="Close"/> are its only movers.</summary>
    internal OpenModeMachine Modes { get; } = new();

    /// <summary>OPEN INPUT/I-O of an absent OPTIONAL file: the connector is open but no physical store exists
    /// (positioned at EOF / "not present", ISO §2023:14.9.27.4 GR13; §2023:9.1.13.2 GR5).</summary>
    protected bool OptionalAbsent;

    // Read-position state (ISO §2023:14.9.30.4 GR21 / §2023:14.9.35.4 GR5): a sequential READ after an unsuccessful READ with
    // no reposition is itself unsuccessful ('46'); a sequential-access REWRITE/DELETE requires the immediately-
    // previous op be a successful READ (else '43'). The '43' gate drops in the Status setter (every outcome is
    // an operation; the READ terminals re-arm it after assigning): the one chokepoint. The '46' poison
    // is not setter-managed: only a reposition (OPEN / START / a successful READ) clears it, a successful
    // intervening WRITE establishes no next record, so it must survive other verbs' status assignments.

    /// <summary>True after an unsuccessful READ/START with no reposition since: the next sequential READ is '46'.</summary>
    protected bool LastReadUnsuccessful;

    /// <summary>True when the immediately-previous operation was a successful READ (the '43' gate).</summary>
    protected bool PrevOpWasSuccessfulRead;

    /// <summary>A successful READ's terminal: assign the status (the setter drops the '43' gate like every
    /// other outcome) and then RE-ARM it, the one place a read outcome may do so (§2023:9.1.13.7 GR3). A successful
    /// READ is also a reposition, so the '46' poison clears (§2023:14.9.30.4 GR21).</summary>
    protected string ReadSucceeded(string status)
    {
        Status = status;
        PrevOpWasSuccessfulRead = true;
        LastReadUnsuccessful = false;
        return RecordProcessed(status);
    }

    /// <summary>The file position indicator's "optional file not present" state (ISO §2023:9.1.13.2 GR5 /
    /// §2023:14.9.6.4 GR6): exposed for the registry's REEL/UNIT surface, which must perform no unit processing
    /// for an absent optional file.</summary>
    internal bool OptionalNotPresent => OptionalAbsent;

    // ── READ preconditions (ISO §2023:14.9.30.4) ─────────────────────────────────────────────────────────────────
    //
    // One copy of each READ precondition, for all five READ entries. The open-mode guard,
    // the '46' poison and the absent-OPTIONAL arm are ALL-FORMATS rules of the READ statement, so they belong
    // to the connector base and not to each organization.
    // Order here is the rules' own order: testing the absent-OPTIONAL arm before GR21's '46' would re-report '10' on
    // every sequential READ after the first on an absent optional file, although the arm itself arms the '46' the next READ owes.
    //
    // And every unsuccessful READ or START ends in one terminal, Unsuccessful. §2023:14.9.30.4 GR18
    // ("Unless otherwise specified, at the completion of any unsuccessful execution of a READ statement, … the
    // file position indicator is set to indicate that no valid record position has been established") and its
    // START twin §2023:14.9.41.4 GR7 are unconditional on the KIND of failure, and the keyed connectors' FPI is a key
    // value plus a validity bit that only the InvalidateFilePosition virtual clears. So the guards below are pure (they answer a status and change
    // nothing) and a READ or START entry never assigns Status itself: its failing exits return through
    // Unsuccessful, its successful ones through ReadSucceeded or the START epilogue.

    /// <summary>The one terminal of an unsuccessful READ or START: the twin of <see cref="ReadSucceeded"/>.
    /// ISO §2023:14.9.30.4 GR18 (READ) and §2023:14.9.41.4 GR7 (START) set the file position indicator to
    /// "no valid record position" on every unsuccessful execution, whatever the status, so the invalidation and
    /// the status assignment are one step here and never two steps at an exit that could drop the first.
    /// Assigns <see cref="Status"/> (its setter drops the '43' gate exactly once) and returns
    /// <paramref name="status"/>.</summary>
    protected string Unsuccessful(string status)
    {
        InvalidateFilePosition();   // §2023:14.9.30.4 GR18 / §2023:14.9.41.4 GR7
        return Status = status;
    }

    /// <summary>A successful START's terminal, after the organization has set its file position indicator: a
    /// successful START is a reposition, so §2023:14.9.30.4 GR21's '46' poison clears, and the status is '00'. With
    /// <see cref="ReadSucceeded"/> and <see cref="Unsuccessful"/> it is how every READ and START entry assigns
    /// <see cref="Status"/>.</summary>
    protected string StartPositioned()
    {
        LastReadUnsuccessful = false;
        return Status = FileStatusCode.Success;
    }

    /// <summary>The open-mode precondition every READ shares (ISO §2023:14.9.30.4 GR2: "The open mode of the file
    /// connector referenced by file-name-1 shall be input or I-O. If it is any other value, the execution of the
    /// READ statement is unsuccessful and the I-O status value for file-name-1 is set to '47'."; §2023:9.1.13.7 item
    /// 7). Returns the failing status, or <see langword="null"/> when the READ may proceed. Pure: a READ entry
    /// returns the failing status through <see cref="Unsuccessful"/>, which applies §2023:14.9.30.4 GR18.</summary>
    protected string? ReadOpenModeGuard() =>
        PermanentErrorReplay()   // §2023:9.1.13.1: a permanent error in effect answers first
        ?? Modes.Transition(FileOperation.Read);

    /// <summary>The preconditions of a SEQUENTIAL READ, in the standard's own order: GR2's open mode ('47');
    /// then ISO §2023:14.9.30.4 GR21's first sentence, "For a sequential READ statement, if the previous READ or
    /// START statement for the file connector was unsuccessful, then the READ statement is unsuccessful and the
    /// I-O status is set to '46'" (§2023:9.1.13.7 GR6), then the absent-OPTIONAL arm, which §2023:9.1.13.4 item 1 c)
    /// scopes to "a sequential READ statement … attempted FOR THE FIRST TIME on a file described as optional and
    /// the physical file is not present" ('10'). GR21 shall be tested FIRST: it is what makes '10' first-time-
    /// only, because the '10' arm is itself an unsuccessful READ and arms the poison for its successor.
    /// Returns the failing status, or <see langword="null"/> when the READ may proceed. Pure: every failing arm
    /// is an unsuccessful READ, and the READ entry returns it through <see cref="Unsuccessful"/>, which applies
    /// §2023:14.9.30.4 GR18.</summary>
    protected string? SequentialReadGuard()
    {
        if (ReadOpenModeGuard() is { } notOpen) return notOpen;                     // '47' GR2
        if (LastReadUnsuccessful) return FileStatusCode.NoValidNextRecord;          // '46' GR21 / §2023:9.1.13.7 6)
        // This READ is itself unsuccessful, so its GR18 invalidation (Unsuccessful) arms GR21 for its successor,
        // that is what makes '10' first-time-only, and why the two arms shall be written in this order.
        if (OptionalAbsent) return FileStatusCode.AtEnd;                            // '10' §2023:9.1.13.4 1) c)
        return null;
    }

    /// <summary>Whether a sequential READ executed now would pass <see cref="SequentialReadGuard"/> and reach the
    /// physical-retrieval stage. It is what a <see cref="PeekSequentialRecordId"/> shall consult, so that a
    /// mode/position failure keeps its own status ('47'/'46'/'10') instead of being pre-empted by a '51' the
    /// governed read would otherwise report for a record the failing READ was never going to touch. Each
    /// organization ANDs its own remaining precondition (a live stream; a valid file position indicator).</summary>
    protected bool SequentialReadReachesRetrieval => SequentialReadGuard() is null;

    // ── The record verbs, dispatched once on the organization ─────────────────────────────────────────────────────
    //
    // Each RECORD verb reaches its organization through one member here, never a type switch in the registry. The
    // governed statements (FileRegistry.WriteShared, RewriteShared, ReadShared, ReadKeyedShared, DeleteShared) own the
    // §2023:9.1.16 lock protocol and call the organization's operation once, inside the statement BeginStatement opened; a
    // fourth organization or a new verb argument is one override per organization.

    /// <summary>The organization's WRITE (§2023:14.9.51): the operation half of the governed WRITE. <paramref name="page"/>
    /// and <paramref name="advance"/> reach the sequential organization alone (§2023:14.9.51.3 SR2/SR3 put the ADVANCING phrase
    /// in Format 1, which SR3 restricts to a sequential file, and the binder screens a keyed WRITE that carries one);
    /// <paramref name="nationalRecord"/>, the category of record-name-1 (§2023:14.9.51.4 GR21/GR22), likewise.
    /// <paramref name="extents"/> is the record's extent TABLE (D-FRA (v)). Returns the I-O status.</summary>
    internal abstract string WriteOperation(string image, int length, Func<LinagePage>? page, WriteAdvance advance,
        RecordExtents? extents, bool nationalRecord);

    /// <summary>The organization's REWRITE (§2023:14.9.35): the operation half of the governed REWRITE. Returns the I-O status.</summary>
    internal abstract string RewriteOperation(string image, int length, RecordExtents? extents, bool nationalRecord);

    /// <summary>One physical Format-1 (sequential-access) retrieval step (§2023:14.9.30 Format 1): the step §2023:14.9.30.4 GR22's
    /// skip-scan repeats, and the commit half of the peek-then-commit split <see cref="PeekSequentialRecordId"/> is the other
    /// half of. <paramref name="previous"/> is Format 1's direction phrase on every organization. Returns the I-O status.</summary>
    internal abstract string ReadStep(bool previous, out string image);

    /// <summary>The organization's Format-2 random READ (§2023:14.9.30 Format 2), the operation half of the governed
    /// <see cref="FileRegistry.ReadKeyedShared"/>: an indexed file slices the key of reference from
    /// <paramref name="keyedRecordImage"/> (§2023:14.9.30.4 GR30-GR32), a relative file uses its staged relative key (GR29), and
    /// a sequential file has none. Returns the I-O status.</summary>
    internal abstract string ReadRandomOperation(int keyIndex, string keyedRecordImage, out string image,
        RecordExtents? areaExtents);

    /// <summary>The organization's DELETE RECORD (§2023:14.9.10 Format 1): an indexed file slices the prime key from
    /// <paramref name="keyedRecordImage"/> (GR3), a relative file uses its staged relative key (GR4). Returns the I-O status.</summary>
    internal abstract string DeleteOperation(string keyedRecordImage, RecordExtents? areaExtents);

    /// <summary>START FIRST/LAST (COBOL-2002+) on this organization: §2023:14.9.41.4 GR11/GR12 (relative), GR18/GR19 (indexed),
    /// GR20/GR21 (sequential, where §2023:14.9.41.3 SR2 makes FIRST or LAST the required phrase).</summary>
    public abstract string StartFirstLast(bool last);

    // ── The pre-read record identity (ISO §2023:14.9.30.4 GR9/GR10 a)) ───────────────────────────────────────────
    //
    // Every organization can NAME the RECORD its next READ would make available, before the READ commits.
    // GR9's record-operation-conflict check is asked of "the record identified for access",
    // and GR10 a), "The file position indicator is unchanged", can only hold if that check runs before the
    // position moves. §2023:14.9.30.4 GR13a says the same thing from the other side: the I-O status is updated
    // "and, IF the record operation conflict condition did not occur, the file position indicator is set."
    // These two virtuals are how the registry asks each organization, so the governed read's ordering is
    // structural instead of a per-arm convention. Both answer "" for "no record is identified", which is
    // every case where the read would fail before it could touch one; the governed entry then skips the
    // conflict check and lets the physical step report its own status.

    /// <summary>The lock identity (§2023:9.1.16) of the record a FORMAT-1 sequential READ in this direction would
    /// make available: computed by running the organization's own §2023:14.9.30.4 GR21 selection without committing
    /// the file position indicator. "" when no record is identified.</summary>
    public virtual string PeekSequentialRecordId(bool previous) { _ = previous; return ""; }

    /// <summary>The lock identity (§2023:9.1.16) of the record a FORMAT-2 random READ would make available
    /// (§2023:14.9.30.4 GR29's relative record number, or GR32's first record matching the key of reference)
    /// computed without establishing the key of reference (GR10 d): <i>"The key of reference for indexed files
    /// is unchanged"</i>. "" when no such record exists, which is the invalid-key condition and carries no lock.
    /// <paramref name="recordImage"/> supplies the key slice for an indexed read (GR32);
    /// <paramref name="recordExtents"/> is that record area's extent TABLE when it is a variable-length group
    /// (determination D-FRA (v)): what locates a key its variable-length members precede.</summary>
    public virtual string PeekRandomReadRecordId(int keyIndex, string recordImage, RecordExtents? recordExtents)
    { _ = keyIndex; _ = recordImage; _ = recordExtents; return ""; }

    /// <summary>ISO §2023:14.9.30.4 GR18, <i>"Unless otherwise specified, at the completion of any unsuccessful
    /// execution of a READ statement, the content of the associated record area is undefined, the key of
    /// reference is undefined for indexed files, and the file position indicator is set to indicate that no
    /// valid record position has been established."</i> The registry applies it to the one unsuccessful READ it
    /// decides itself and the connector never sees, the §2023:12.4.5.9.4 GR7 record-lock-limit denial ('53'/'54'),
    /// which is refused before the physical retrieval and so leaves a position no connector step invalidated.
    /// <para>Not the record operation conflict condition: GR10 a)/d) are GR18's "otherwise specified" and
    /// require the indicator and the key of reference to be unchanged, which under the pre-read ordering costs
    /// no action at all.</para></summary>
    internal void ApplyUnsuccessfulReadPosition() => InvalidateFilePosition();

    // ── START preconditions (ISO §2023:14.9.41.4) ────────────────────────────────────────────────────────────────
    //
    // One copy, for all three organizations, as for the READ preconditions above. GR1's open-mode test is not written out per connector, a copy in each keyed
    // connector and in the sequential arm would each be free to omit the same step: returning
    // '47' without invalidating the file position indicator, although §2023:14.9.41.4 GR7 applies to every
    // unsuccessful START and a '47' START is unsuccessful.

    /// <summary>ISO §2023:14.9.41.4 GR7: <i>"Following the unsuccessful execution of a START statement, the file
    /// position indicator is set to indicate that no valid record position has been established."</i> On this
    /// base that state is the '46' poison §2023:9.1.13.7 item 6 a) reads back on the next sequential READ; a keyed
    /// connector, whose FPI is a key VALUE plus a validity bit, overrides to clear the bit as well. The same state
    /// is §2023:14.9.30.4 GR18's for an unsuccessful READ, so every unsuccessful READ and START sets it through here and
    /// this is the one writer of <see cref="LastReadUnsuccessful"/>'s <see langword="true"/>.</summary>
    protected virtual void InvalidateFilePosition() => LastReadUnsuccessful = true;

    /// <summary>The START statement's open-mode precondition (ISO §2023:14.9.41.4 GR1: <i>"The open mode of the file
    /// connector referenced by file-name-1 shall be input or I-O."</i>; §2023:9.1.13.7 GR7, <i>"The execution of a
    /// READ or START statement is attempted referencing a file connector that is not open in the input or I-O
    /// mode"</i> → '47'; Table 20's blank Output/Extend cells). Returns the failing status, or
    /// <see langword="null"/> when the START may proceed. Pure: the refused START is an unsuccessful one, and the
    /// START entry returns the status through <see cref="Unsuccessful"/>, which applies GR7.</summary>
    protected string? StartOpenModeGuard() =>
        PermanentErrorReplay()   // §2023:9.1.13.1: still an unsuccessful START
        ?? Modes.Transition(FileOperation.Start);

    /// <summary>The absent-OPTIONAL arm of a RANDOM (format-2) READ: ISO §2023:9.1.13.5 item 3 b), "a START or
    /// random READ statement is attempted on a file described as optional and the physical file is not present"
    /// → '23'. Two deliberate differences from <see cref="SequentialReadGuard"/>, both read off the rule texts:
    /// §2023:14.9.30.4 GR21 opens "For a sequential READ statement", so a random READ never yields '46'; and 3 b)
    /// carries no "first time" qualifier, so an absent optional file answers '23' to every random READ. The
    /// unsuccessful read still arms the poison (the READ entry returns it through <see cref="Unsuccessful"/>):
    /// §2023:9.1.13.7 item 6 b) ("The preceding READ statement referencing that file connector was unsuccessful") is
    /// not restricted to sequential reads, so the next SEQUENTIAL READ on a dynamic-access connector is GR21's
    /// '46'. Kept separate from <see cref="ReadOpenModeGuard"/> because the indexed connector establishes its key
    /// of reference (GR30/GR31) between the two. Pure.</summary>
    protected string? RandomReadAbsentOptionalGuard() =>
        OptionalAbsent ? FileStatusCode.RecordNotFound : null;   // '23' 3 b)

    // ── Record-lock identity (ISO §2023:9.1.16, record locking applies to every organization; the READ/REWRITE/
    //    WRITE/DELETE lock rules §2023:14.9.30.4 GR7-GR12 / §2023:14.9.35.4 GR11-GR12 / §2023:14.9.51.4 GR10-GR11 / §2023:14.9.10.4 GR6-GR7
    //    are ALL-FORMATS rules). Each organization names its records for the PhysicalFileTable: the RRN for
    //    relative, the prime record key for indexed, the record's 1-based ordinal position for sequential (the
    //    natural analogue, a relative store's frames are ordinals). Empty string = no identified record.

    /// <summary>The lock identity of the record most recently made available by a READ (§2023:9.1.16, the record a
    /// post-read lock acquisition targets; §2023:14.9.30.4 GR11c/d).</summary>
    public virtual string LastReadRecordId => "";

    /// <summary>Whether the record with <paramref name="recordId"/> is one that no other run unit can come to, so a lock on it is this run unit's table alone.</summary>
    internal virtual bool IsOfTheRunUnitAlone(string recordId) => false;

    /// <summary>The endpoint through which this connector's record locks are published to other run units
    /// (<see cref="RegionLocks"/>): §2023:9.1.16, <i>"While locked by a given file connector, a
    /// record is not accessible to another file connector in the same or a different run unit"</i>. Made by the host of
    /// the process for the connector's own handle when the handle is taken, and disposed (every byte it holds given
    /// back) when the handle is given up. Null for a connector whose locks only its own run unit can see;
    /// <see cref="PhysicalFileTable"/> then keeps them in its table alone.</summary>
    internal virtual RegionLocks? RecordLocks => null;

    /// <summary>Enter one record statement's hold on the connector's store, see <see cref="StoreStatement"/>.
    /// Inert for every organization but the keyed ones.</summary>
    internal virtual StoreStatement BeginStatement() => default;

    /// <summary>Run a RETRY phrase's wait for a holder in another run unit (§2023:14.7.9.3) outside this connector's
    /// store statement, so that run unit can execute the statement that gives the lock back.</summary>
    internal virtual void WaitOutsideStatement(Action wait) => wait();

    /// <summary>Whether this connector already held a record lock on <see cref="LastReadRecordId"/> when the governed READ
    /// that made it available began its own §2023:14.9.30.4 GR11 lock actions: null when that READ ran none (no record
    /// locking governs the file, or the record has no identity). A READ whose record then proves unsuccessful AFTER
    /// the lock actions (§2023:9.1.13.6 item 4 b)'s '34', <c>GovernedStatement.ReadExceedsRecordMaximum</c>) puts the record's
    /// lock back exactly as it was: GR11 b)/c)/d) speak of the successful execution, and an earlier READ WITH LOCK's lock
    /// under multiple record locking is not this READ's to give up.</summary>
    internal bool? RecordLockHeldBeforeRead { get; set; }

    /// <summary>The lock identity of the record a REWRITE/DELETE executed now would target (§2023:14.9.35.4 GR11 /
    /// §2023:14.9.10.4 GR6, the pre-operation conflict check; <paramref name="recordImage"/> supplies the key slice
    /// for an indexed random/dynamic target, §2023:14.9.35.4 GR23 / §2023:14.9.10.4 GR3, and <paramref name="recordExtents"/> the
    /// record area's extent TABLE, D-FRA (v)). "" when no record is identified.
    /// <para>A connector not OPEN in the I-O mode identifies no RECORD, the same contract the two
    /// READ peeks keep. §2023:14.9.35.4 GR3 (<i>"If the open mode is some other value or the file is not open, the I-O
    /// status in the rewrite file connector is set to '49'"</i>) and §2023:14.9.10.4 GR1 settle the statement before any
    /// record is reached, so the registry's §2023:9.1.16 conflict check has nothing to ask. The keyed arms do not name
    /// the record from the key area unless the connector is open in the I-O mode: otherwise a REWRITE through a closed connector of a record
    /// another connector holds locked would answer '51' where '49' is the only applicable status. With no open mode no
    /// sharing mode is in effect, and the lock rule presupposes one (§2023:9.1.15).</para></summary>
    public string MutationTargetRecordId(string recordImage, RecordExtents? recordExtents) =>
        MutationOpenModeGuard() is null ? MutationTargetRecordIdCore(recordImage, recordExtents) : "";

    /// <summary>The record a sequential-ACCESS REWRITE or DELETE RECORD identifies, or "" when none is: §2023:14.9.35.4 GR5 and
    /// §2023:14.9.10.4 GR2 name the record the immediately previous statement's READ made current, and only a statement that follows
    /// a successfully executed READ has one. After any other statement (an unsuccessful REWRITE, a WRITE, a START) the
    /// statement is the '43' of <see cref="PrevOpWasSuccessfulRead"/>'s gate, tested in the general rules' order before the
    /// record lock GR11 / GR6 would have met (docs/conformance DOC-A.1-104 (2)): the registry's conflict check, which runs
    /// ahead of the connector's own body, must therefore have no target to conflict on.</summary>
    private protected string SequentialMutationTarget => PrevOpWasSuccessfulRead ? LastReadRecordId : "";

    /// <summary>The organization's answer to <see cref="MutationTargetRecordId"/> for a connector open in the I-O
    /// mode.</summary>
    protected virtual string MutationTargetRecordIdCore(string recordImage, RecordExtents? recordExtents) => "";

    /// <summary>The open-mode precondition REWRITE and DELETE RECORD share: ISO §2023:14.9.35.4 GR3, <i>"The rewrite file
    /// connector shall have an open mode of I-O. If the open mode is some other value or the file is not open, the
    /// I-O status in the rewrite file connector is set to '49'"</i>, and §2023:14.9.10.4 GR1, <i>"The open mode of the
    /// file connector referenced by file-name-1 shall be I-O"</i>, whose status is §2023:9.1.13.7 GR9's '49'. Returns
    /// the failing status, or <see langword="null"/> when the statement may proceed. Assigns nothing, like
    /// <see cref="ReadOpenModeGuard"/>: the caller owns the single status assignment. Written once here for
    /// every organization's REWRITE and DELETE body and for <see cref="MutationTargetRecordId"/>.</summary>
    protected string? MutationOpenModeGuard() =>
        PermanentErrorReplay()   // §2023:9.1.13.1: a permanent error in effect answers first
        ?? Modes.Transition(FileOperation.Rewrite);   // item 9: REWRITE and DELETE RECORD state the one rule

    /// <summary>The open-mode precondition of every organization's WRITE, ISO §2023:14.9.51.4 GR3 and §2023:9.1.13.7 GR8:
    /// '48' when the connector is not open in the extend or output mode under the sequential access mode (8 a), or in the I-O
    /// or output mode under the dynamic or random access mode (8 b). <paramref name="sequentialAccess"/> is the connector's
    /// ACCESS MODE, never its open mode. A permanent error in effect answers first (§2023:9.1.13.1).
    /// Returns the failing status, or <see langword="null"/> when the WRITE may proceed; assigns nothing.</summary>
    private protected string? WriteOpenModeGuard(bool sequentialAccess) =>
        PermanentErrorReplay()
        ?? Modes.Transition(sequentialAccess ? FileOperation.WriteSequentialAccess : FileOperation.WriteRandomOrDynamicAccess);

    /// <summary>The lock identity of the record released by the most recent successful WRITE (§2023:14.9.51.4 GR11,
    /// the WITH LOCK acquisition target).</summary>
    public virtual string LastWrittenRecordId => "";

    // ── OPEN / CLOSE (the shared preamble; ISO §2023:14.9.27 / §2023:14.9.6) ───────────────────────────────────────────

    /// <summary>OPEN the file in <paramref name="mode"/> (ISO §2023:14.9.27 / §2023:9.1.13.4): the already-open guard
    /// ('41', §2023:9.1.13.7 GR1), the attempted-mode bookkeeping (GR6b), the read-position reset, the one
    /// presence probe, the GR3 authority answer ('37'), the GR10 attribute comparison ('39') and the GR16 write
    /// capability answer ('37'), then the organization's <see cref="OpenCore"/> under the shared permission/I-O
    /// failure mapping ('37'/'30'). Sets and returns the status.
    /// <para>At most two attempts, and the second only when the host refused what TABLE 19 admitted. The
    /// first takes the sharing mode's own file lock (<see cref="FileLockPosture.OfSharingMode"/>). If the host's share mode
    /// refuses its handle (<see cref="HostFaultClassifier.IsSharingRefusal"/>) although the Table 19 column was held (the lock between
    /// run units is Table 19 itself, and it admitted the request) then the refusal is the share mode over-restricting
    /// (<see cref="FileLockPosture.WhenOwedWritesAreAdmitted"/>: an INPUT opener that still owes its transaction's writes
    /// holds a handle open for writing, which <see cref="FileShare.Read"/> refuses), and the OPEN is made again, from the
    /// start, with the share mode that admits it. A refusal the column also made is '61' on the first attempt.</para>
    /// <para>and again when the FILE the OPEN decided to create was made by another run unit meanwhile. An OPEN
    /// that creates the file (<c>OPEN OUTPUT</c> of an absent file, <c>OPEN I-O</c> or <c>EXTEND</c> of an absent OPTIONAL one,
    /// §2023:14.9.27.4 GR17, GR18) decides on the one presence probe and then takes a handle opened <see cref="FileMode.CreateNew"/>, which
    /// refuses a file made since (<see cref="HostFile.IsAlreadyExists"/>): a creation never replaces, adopts or takes back as its own
    /// the file of another run unit. The refused attempt is an unsuccessful OPEN (§2023:14.9.27.4 GR25: the file
    /// is not affected, the log it began removed) and the OPEN is made again from its entry step, so its probe finds the file
    /// that stands and it is the OPEN of an existing file, the order in which the two run units' OPENs would have run one after the
    /// other. At most <see cref="MaxPathChangedRetries"/> times, so a path that is created and removed over and over answers the
    /// last attempt's '30' (§2023:9.1.13.6 GR1).</para>
    /// <para>and again when the FILE the OPEN decided to USE was removed meanwhile (the opposite direction). An OPEN
    /// that found the file PRESENT takes a handle opened <see cref="FileMode.Open"/> (<c>OpenOrCreate</c> would create the file empty and
    /// adopt it, an OPEN INPUT / I-O / EXTEND of a file that was never there, and a covered OPEN would take it for one that was there), which
    /// refuses a file removed since the probe (<see cref="HostFaultClassifier.IsRemoved"/>). The refused attempt is an unsuccessful OPEN (GR25) and
    /// the OPEN is made again from its entry step, so its probe finds the file gone and the answer is the one the removal, run first,
    /// would have given: '35' for a non-optional INPUT / I-O / EXTEND (§2023:9.1.13.6 GR5), the OPTIONAL file's '05' (§2023:14.9.27.4 GR13, GR17), the
    /// creation of an OUTPUT (GR18). The two directions share one bound: a path whose answer goes stale at every attempt is the same
    /// race, and the last attempt's '30' stands.</para>
    /// <para>and again when the path came to lead to ANOTHER FILE meanwhile. The association with the physical file, its file lock (§2023:9.1.15) and the connector's handle are each had by the
    /// path, one after the other; an OPEN that has all three asks whether they are of one file and the path still leads to it (<see cref="IsOfOneFile"/>). Otherwise the file lock would keep
    /// nobody from the file that the connector is open on.</para></summary>
    /// <param name="mode">The open mode of the statement.</param>
    /// <param name="associateAgain">Associates the connector with the physical file the path leads to now, before the OPEN is made again because that changed, and gives the I-O status
    /// when the run unit's other connectors refuse the OPEN of that one, or null. Null for a connector that no registry knows.</param>
    public string Open(FileOpenMode mode, Func<string?>? associateAgain = null)
    {
        bool wasOpen = Modes.IsOpen;   // an OPEN of an open file is unsuccessful ('41') and leaves it as it was (§2023:14.9.27.4 GR25)
        bool ownedWritesAdmitted = false;
        int pathChangedMeanwhile = 0;
        while (true)
        {
            string status = OpenOnce(mode, ownedWritesAdmitted, out var again);
            switch (again)
            {
                case OpenAgain.WithOwnedWritesAdmitted when !ownedWritesAdmitted:
                    ownedWritesAdmitted = true;
                    break;
                case OpenAgain.FileMadeMeanwhile or OpenAgain.FileRemovedMeanwhile or OpenAgain.AnotherFileMeanwhile when pathChangedMeanwhile < MaxPathChangedRetries:
                    pathChangedMeanwhile++;
                    if (associateAgain?.Invoke() is { } refused) return Status = refused;
                    break;
                default:
                    if (Modes.IsOpen && !wasOpen) _recordsSinceOpen = 0;   // the integer-1 RECORDS count is of the records processed since the file's OPEN
                    return status;
            }
        }
    }

    /// <summary>The most times one <see cref="Open"/> is made again for <see cref="OpenAgain.FileMadeMeanwhile"/>,
    /// <see cref="OpenAgain.FileRemovedMeanwhile"/> or <see cref="OpenAgain.AnotherFileMeanwhile"/>, counted apart from
    /// the one <see cref="OpenAgain.WithOwnedWritesAdmitted"/> asks for: the two reasons are independent, so a bound shared between
    /// them would answer '61' to a share-mode refusal only because a file was made twice before it. At most
    /// 1 + <see cref="MaxPathChangedRetries"/> + 1 attempts in all.</summary>
    private const int MaxPathChangedRetries = 2;

    /// <summary>Why an unsuccessful <see cref="OpenOnce"/> asks to be made again.</summary>
    private enum OpenAgain
    {
        /// <summary>It answers its own status.</summary>
        No,
        /// <summary>The host's share mode refused what Table 19 admitted.</summary>
        WithOwnedWritesAdmitted,
        /// <summary>The creating handle met a file another run unit made since the presence probe.</summary>
        FileMadeMeanwhile,
        /// <summary>The handle of an OPEN that found the file present met a path that names none now.</summary>
        FileRemovedMeanwhile,
        /// <summary>What the OPEN took by the path is not all of one file, or the path leads to another now.</summary>
        AnotherFileMeanwhile,
    }

    /// <summary>Whether <paramref name="own"/>, the handle of the OPEN in progress, is on the file that its file lock is on and that the connector is associated with, and the path leads to it.</summary>
    private bool IsOfOneFile(FileStream own) =>
        (Physical?.Identity is not { } associated || HostFile.IdentityOf(own.SafeFileHandle) is not { } open || open == associated)
        && _runUnitLock?.IsOnTheFileOf(own.SafeFileHandle) is not false
        && HostFile.LeadsTo(StoredAt, own.SafeFileHandle);

    /// <summary>For an OPEN that is about to take the records out of the file it has <paramref name="own"/> on: throws <see cref="AnotherFileMeanwhileException"/> when that is not the file it
    /// has locked, so the file of another program loses nothing.</summary>
    private protected void RequireOneFile(FileStream own)
    {
        if (!IsOfOneFile(own)) throw new AnotherFileMeanwhileException(HostPath);
    }

    /// <summary>The path leads to another file than it did when the OPEN in progress began.</summary>
    private protected sealed class AnotherFileMeanwhileException(string hostPath) : IOException($"'{hostPath}' names another file than before");

    /// <summary>One attempt of <see cref="Open"/>. <paramref name="again"/> is <see cref="OpenAgain.WithOwnedWritesAdmitted"/> when the
    /// attempt answered '61' from the host's share mode with the Table 19 column held and a posture that yields
    /// (<see cref="FileLockPosture.WhenOwedWritesAreAdmitted"/>) still to try, <see cref="OpenAgain.FileMadeMeanwhile"/> when its
    /// creating handle met a file made since the probe, and <see cref="OpenAgain.FileRemovedMeanwhile"/> when the handle of an OPEN that found
    /// the file present met a path that names none now; the connector is then exactly as an
    /// unsuccessful OPEN leaves it, a file lock its CLOSE under commit control kept back on the kept column
    /// (<see cref="RunUnitFileLock.Revert"/>), which the second attempt replaces again (<see cref="RunUnitFileLock.Amend"/>).</summary>
    private string OpenOnce(FileOpenMode mode, bool ownedWritesAdmitted, out OpenAgain again)
    {
        again = OpenAgain.No;
        if (Modes.Transition(FileOperation.Open) is { } alreadyOpen) return Status = PermanentErrorReplay() ?? alreadyOpen;   // §2023:9.1.13.1 before '41'
        if (EnterPhysicalFile() is { } refused) return Status = refused;
        if (LeadsElsewhere)
        {
            again = OpenAgain.AnotherFileMeanwhile;
            return Status = FileStatusCode.PermanentError;
        }
        bool mayCreate = mode is FileOpenMode.Output || (mode is not FileOpenMode.Input && IsOptional);
        if (!mayCreate || Changes is not { Changes: { Removed: not null, NewFile: null } } removing) return OpenOnceHeld(mode, ownedWritesAdmitted, out again);
        // The transaction holds the file that it removes. This OPEN creates one in its place, and has the file itself.
        removing.LetGo();
        try { return OpenOnceHeld(mode, ownedWritesAdmitted, out again); }
        finally
        {
            if (removing.Changes.Removed is not null)
                try { removing.HoldAlone(Medium); }
                catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // another program opened it meanwhile
        }
    }

    private string OpenOnceHeld(FileOpenMode mode, bool ownedWritesAdmitted, out OpenAgain again)
    {
        try { return OpenOnceEntered(mode, ownedWritesAdmitted, out again); }
        finally { OpenEnded(); }
    }

    /// <summary>The entry step (<see cref="PendingCommits"/>), before the presence probe: what a run unit that died left to do can create, fill or remove the physical file, so the presence
    /// that every rule reads is the presence after it. One question for a file no transaction has been on. Null to go on; '61' (§2023:9.1.13.9 GR1), or '30' where the edition has no
    /// sharing facility, while another program holds what is needed for it; '30' (§2023:9.1.13.6 GR1) when this process cannot finish a COMMIT that was decided. The file is unaffected
    /// (§2023:14.9.27.4 GR25).</summary>
    private string? EnterPhysicalFile() => HostPath.Length == 0 ? null : RunUnitChanges.CannotBeUsed(HostPath) ? FileStatusCode.PermanentError : PendingCommits.Enter(Medium, HostPath) switch
    {
        PendingCommit.None => null,
        PendingCommit.Held when SharingFacilityInEffect => FileStatusCode.FileSharingConflict,
        _ => FileStatusCode.PermanentError,
    };

    /// <summary>The OPEN has ended, successfully or not.</summary>
    private protected virtual void OpenEnded() { }

    // ── Commit control ──

    /// <summary>Whether an active APPLY COMMIT clause names this connector (§2023:12.4.6.3.4; set by
    /// <c>TransactionCoordinator.RegisterCommitControl</c>, cleared by <c>ReleaseCommitControl</c>). A relative or indexed file keeps the changes of a WRITE, REWRITE and
    /// DELETE in its own pages. The changes to a plain file, and those that replace, create or remove a file of any organization, wait in <see cref="Changes"/>.</summary>
    internal bool CommitControlled { get; set; }

    /// <summary>The run unit's changes to its files (<see cref="FileRegistry"/>'s, given at registration).</summary>
    internal RunUnitChanges RunUnitChanges { get; init; } = RunUnitChanges.Standalone();

    /// <summary>The run unit's host medium (<see cref="IHostMedium"/>).</summary>
    private protected IHostMedium Medium => RunUnitChanges.Medium;

    // ── The open state a ROLLBACK restores ──

    /// <summary>Which OPEN of the run unit put the connector in its open mode, in the order they were executed (the registry's
    /// count); it stays after the CLOSE.</summary>
    internal long OpenNumber { get; set; }

    /// <summary>The connector's state at the last COMMIT, while it is under commit control (<see cref="CommittedState"/>).</summary>
    internal CommittedState? Committed { get; private set; }

    /// <summary>Note the state a ROLLBACK restores: the connector's own now, at a COMMIT or when an APPLY COMMIT clause puts it
    /// under commit control. <paramref name="closedWithLock"/> is the registry's (<c>CloseStatement.ExecuteWithLock</c>).</summary>
    internal void NoteCommitted(bool closedWithLock) => Committed = new CommittedState(closedWithLock, Modes.IsOpen
        ? new CommittedOpen(OpenNumber, NamedPath, HostPath, Modes.Mode, HostSharing, OptionalAbsent, LastReadUnsuccessful, SaveOrganizationState())
        : null);

    /// <summary>An input-output statement has been executed for the connector since the last COMMIT, so its state may be another than <see cref="Committed"/>, and it may hold locks. Recorded with the I-O
    /// status, which every such statement sets; a COMMIT has nothing to do for a connector without one, and its cost does not grow with the files that are only open.</summary>
    internal bool HasRunSinceTheCommit { get; set; }

    /// <summary>The connector is no longer under commit control: no ROLLBACK restores it.</summary>
    internal void ForgetCommitted() => Committed = null;

    /// <summary>The file is open by an OPEN the last COMMIT did not see, so a ROLLBACK closes it: it was not open then, or was closed
    /// and opened again since.</summary>
    internal bool OpenedSinceTheCommit => CommitControlled && Modes.IsOpen && Committed?.Open?.Number != OpenNumber;

    /// <summary>The OPEN that stood at the last COMMIT when the file is not open now, which a ROLLBACK opens again.</summary>
    internal CommittedOpen? ClosedSinceTheCommit => CommitControlled && !Modes.IsOpen ? Committed?.Open : null;

    /// <summary>Whether what the last CLOSE under commit control kept is what the OPEN that stood at the last COMMIT held: the
    /// ROLLBACK's OPEN takes it over, so the file lock never leaves the run unit.</summary>
    internal bool KeptIsTheCommitsOwn => ClosedSinceTheCommit is { } open && open.Number == OpenNumber;

    /// <summary>Associate the connector with the physical file of the OPEN a ROLLBACK makes again.</summary>
    internal void AssociateAsCommitted(CommittedOpen open) => (NamedPath, HostPath, Link) = (open.Named, open.HostPath, null);

    /// <summary>The OPEN a ROLLBACK made again is the one that stood at the COMMIT: its mode (an OUTPUT file is opened as EXTEND opens
    /// it, which keeps the committed records), whether the file was there, and the organization's position and WRITE anchor. The
    /// position is the COMMIT's (§2023:14.9.36.4 GR3): the CLOSE ended the later one, and no OPEN statement was executed to set another
    /// (§2023:9.1.11). The '43' gate stays down: the last statement on the file was no READ.</summary>
    internal void ResumeAsCommitted(CommittedOpen open)
    {
        Modes.Attempt(open.Mode);
        (OpenNumber, OptionalAbsent, LastReadUnsuccessful) = (open.Number, open.NotPresent, open.LastReadUnsuccessful);
        RestoreOrganizationState(open.Organization);
    }

    /// <summary>The connector stayed open across the ROLLBACK: the records it released since the COMMIT are gone, so where its next
    /// WRITE goes is where it went then. Its file position indicator is untouched (§2023:9.1.11, <i>"affected only by the CLOSE, OPEN,
    /// READ, and START statements"</i>).</summary>
    internal void RestoreWriteAnchor()
    {
        if (CommitControlled && Modes.IsOpen && Committed?.Open is { } open && open.Number == OpenNumber) RestoreWriteAnchor(open.Organization);
    }

    /// <summary>The organization's half of <see cref="NoteCommitted"/>.</summary>
    private protected abstract OrganizationState SaveOrganizationState();

    /// <summary>The organization's half of <see cref="ResumeAsCommitted"/>: the position and the WRITE anchor.</summary>
    private protected abstract void RestoreOrganizationState(OrganizationState state);

    /// <summary>The organization's half of <see cref="RestoreWriteAnchor()"/>.</summary>
    private protected abstract void RestoreWriteAnchor(OrganizationState state);

    /// <summary>A CLOSE or OPEN the ROLLBACK makes is no statement of the PROGRAM (§2023:14.9.36.4 GR3 restores a state): the connector's
    /// I-O status, the condition it names and the I-O status trace stay the last statement's. Returns the status
    /// <paramref name="statement"/> left.</summary>
    internal string OutsideTheProgram(Action statement)
    {
        var (status, condition, updates) = (_status, IoConditionName, StatusUpdates);
        _outsideTheProgram = true;
        try
        {
            statement();
            return _status;
        }
        finally
        {
            _outsideTheProgram = false;
            (_status, IoConditionName, StatusUpdates) = (status, condition, updates);
        }
    }

    private bool _outsideTheProgram;

    /// <summary>What the run unit's transaction has changed on this connector's physical file, while it is under commit control; null when nothing.</summary>
    private protected FileChanges? Changes => CommitControlled ? RunUnitChanges.Of(HostPath) : null;

    /// <summary>Where the physical file of <see cref="HostPath"/> is for this connector: there, or, until the COMMIT, where its transaction has put another one in the place of the one it removes
    /// (<see cref="FileChanges.NewFilePath"/>). Whatever asks the host about the file asks at this path; the run unit's own tables know the file by <see cref="HostPath"/>.</summary>
    internal string StoredAt => Changes?.NewFilePath ?? HostPath;

    /// <summary>An OPEN in <paramref name="mode"/> under commit control that creates the file where the path has one of another kind, and <paramref name="presence"/> says what the run unit finds: whether a
    /// new file was made for it (<see cref="StoredAt"/>), which it finds absent.</summary>
    private protected virtual bool PutsAnotherFileInPlace(FileOpenMode mode, FilePresence presence) => false;

    /// <summary>The last APPLY COMMIT clause that names the connector is deactivated (<c>TransactionCoordinator.ReleaseCommitControl</c>), at the end of a COMMIT or ROLLBACK.</summary>
    internal virtual void LeaveCommitControl() => CommitControlled = false;

    /// <summary>A DELETE FILE's GR15 question under commit control (<c>DeleteFileStatement.DeleteCovered</c>): is the file held by another
    /// handle than this connector's own? Asked once the kept handle is given back for the removal (<see cref="GiveBackForRemoval"/>),
    /// because its own share mode refuses the host's probe; the kept file lock stays held through the question, which the probe
    /// admits as the connector's own (<see cref="ProbeHeldByAnother"/>).</summary>
    internal bool HeldByAnotherAtDelete() => ProbeHeldByAnother();

    /// <summary>A DELETE FILE under COMMIT control gives back the handle its CLOSE kept before the FILE is removed, and takes it
    /// back unless the removal lands: a Windows handle not opened for
    /// deletion blocks the removal, and its share mode the host's probe (<see cref="HeldByAnotherAtDelete"/>). What it gave back is
    /// the returned <see cref="KeptHandleGiveBack"/>'s to put back, the handle and, for a keyed file, the transaction's liveness byte
    /// with it, and the Table 19 file lock once suspended, whenever the DELETE FILE does not remove the file: GR15's
    /// '62', GR14's '05', a refused log or removal ('30', '37'). An unsuccessful DELETE FILE leaves the file and the transaction
    /// on it as they were, so its COMMIT promotes the transaction and no other run unit's dead-owner step reads it as a dead
    /// one's. Null when the connector kept nothing to give back. A give-back the host refuses puts back what it gave before the
    /// refusal leaves.</summary>
    internal KeptHandleGiveBack? GiveBackForRemoval()
    {
        if (KeptGiveBack() is not { } givenBack) return null;
        try { givenBack.GiveHandleBack(forTheOpen: false); }
        catch
        {
            givenBack.Dispose();
            throw;
        }
        return givenBack;
    }

    /// <summary>The OPEN attempt after its entry step (<see cref="OpenOnce"/>).</summary>
    private string OpenOnceEntered(FileOpenMode mode, bool ownedWritesAdmitted, out OpenAgain again)
    {
        again = OpenAgain.No;
        _ownedWritesAdmitted = ownedWritesAdmitted;
        Modes.Attempt(mode);
        OptionalAbsent = false;
        LastReadUnsuccessful = false;   // OPEN is a reposition; the '43' gate drops in the Status setter
        FreezeOpenSequences();          // before GR10's comparison reads them (§2023:12.4.5.7.4 GR1)
        // one presence probe per OPEN, taken here and handed down to OpenCore. Two things
        // hang on it (GR3's authority answer and GR10's "the file exists" precondition) and every
        // organization's OpenCore needs it again for Table 18, so asking the host once and passing the answer
        // is both the single rule site and the only way the two questions cannot disagree across a racing
        // filesystem. It is HostFile.Probe, not File.Exists: see FilePresence for why two states are not enough.
        // Absent is the pre-probe default only to satisfy definite assignment on the throwing path, where
        // the connector is not open and nothing below reads it.
        var presence = FilePresence.Absent;
        string s;
        string? named = null;   // the condition a rule names for this OPEN's outcome (RequireOpenSequences)
        try
        {
            presence = HostFile.Probe(StoredAt);
            // The file that the connector is associated with is gone: another program removed it, or the entry step did for a run unit that died. The OPEN is made again before it creates
            // one, which the next attempt would find present ('00' for §2023:9.1.13.2's '05').
            // A directory at the path is no file either, but it is what the association found there.
            if (presence is FilePresence.Absent && Physical?.Identity is { } associated && HostFile.IdentityAt(StoredAt) != associated)
            {
                again = OpenAgain.AnotherFileMeanwhile;
                return Status = FileStatusCode.PermanentError;
            }
            bool isThere = presence is FilePresence.Present;
            if (isThere && Changes is { Changes: { Removed: not null, NewFile: null } }) presence = FilePresence.Absent;   // for this run unit, whose transaction has removed it
            if (isThere && PutsAnotherFileInPlace(mode, presence)) presence = FilePresence.Absent;
            // §2023:14.9.27.4 GR3: "If the file associated with file-name-1 is present and insufficient authority
            // exists to open the file, the execution of the OPEN statement is unsuccessful, and the I-O status
            // value in the file connector referenced by file-name-1 is set to '37'." (§2023:9.1.13.6 item 6 b)
            // restates it for OPEN and DELETE FILE and adds "The ability to detect this is processor
            // dependent".) The rule lives here, once, above the organizations: a refusal is not evidence of
            // absence, so it must never reach OpenCore's Table-18 arms, which would read it as '35', or, for
            // an OPTIONAL file, as GR13's successful open over a file that is not there.
            // OUTPUT is excluded, and that exclusion is REQUIRED, not a convenience: GR18 makes OUTPUT a
            // creation that never consults presence, §2023:9.1.13.6 GR5's '35' is defined only "for an OPEN
            // statement with the INPUT, I-O, or EXTEND phrase", and a directory the process may write but not
            // list legitimately accepts a new file, probing it answers Unauthorized while the OPEN OUTPUT
            // genuinely succeeds. When an OUTPUT target is present-and-refused, the creating stream itself
            // raises UnauthorizedAccessException and the catch below returns the same '37'.
            if (presence is FilePresence.Unauthorized && mode is not FileOpenMode.Output)
                return Status = FileStatusCode.PermissionDenied;   // '37' §2023:14.9.27.4 GR3 / §2023:9.1.13.6 item 6 b)
            // §2023:9.1.13.6 item 6 a) 3. and §2023:14.9.27.4 GR16: a file that will not support read operations is not opened INPUT or I-O, whether or
            // not it is present (an absent OPTIONAL file opened I-O would be created as the same file). Before every other question,
            // so the file is unaffected (§2023:14.9.27.4 GR25a) and no file lock is taken.
            if (mode is FileOpenMode.Input or FileOpenMode.IO && !SupportsReadOperations)
                return Status = FileStatusCode.PermissionDenied;   // '37' §2023:9.1.13.6 item 6 a) 3. / §2023:14.9.27.4 GR16
            // what a CLOSE kept of a FILE the path does not NAME leaves this connector here, before anything of this OPEN reads
            // it: the write probe, the file lock the CLOSE kept and the organization's kept handle and
            // store all belong to the physical file the CLOSE was on, and the path now names another file (made after the kept one
            // was removed or renamed away outside the run unit) or none. The kept state is not ended with it: the physical file
            // still exists unless it was removed, and the COMMIT still reaches what the run unit changed in it.
            if (presence is FilePresence.Present or FilePresence.Absent) RetireWhatWasKeptOfAnotherFile(presence);
            if (presence is FilePresence.Present || mode is FileOpenMode.Output || mode is not FileOpenMode.Input && IsOptional)
                RequireOpenSequences();
            // §2023:14.9.27.4 GR10: the fixed-file-attribute comparison, before any organization work: "During the
            // execution of the OPEN statement when the file connector is matched with the file and the file
            // exists, the attributes of the file connector as specified in the file control paragraph and the
            // file description entry are compared with the fixed file attributes of the file. If the attributes
            // don't match, a file attribute conflict condition occurs, the execution of the OPEN statement is
            // unsuccessful, and the I-O status associated with file-name-1 is set to '39'." An unsuccessful
            // OPEN leaves the file unaffected (GR25), so the check has to precede OpenCore, whose
            // OUTPUT/creation arms truncate. OUTPUT is excluded because GR18 makes it a creation ("If the OUTPUT
            // phrase is specified, the successful execution of the OPEN statement creates the file"), and §2023:9.1.6
            // fixes a file's attributes at creation, so an OPEN OUTPUT establishes them (in the store the
            // organization writes) rather than being judged against the previous file's. GR10's own precondition
            // is "the file EXISTS", which is Present and nothing else.
            if (mode is not FileOpenMode.Output && presence is FilePresence.Present && FixedAttributeConflict())
                return Status = FileStatusCode.FixedAttributeConflict;   // '39' §2023:9.1.13.6 GR7
            // §2023:14.9.27.4 GR16, "If the I-O phrase is specified, the file shall support the input and output
            // statements that are permitted for the organization of that file when opened in the I-O mode. If
            // the file does not support those statements, the I-O status value for file-name-1 is set to '37'
            // and the execution of the OPEN statement is unsuccessful." §2023:9.1.13.6 item 6 a) prices the other
            // write mode the same way: 1. "the EXTEND or OUTPUT phrase is specified but the file will not
            // support write operations", 2. the I-O restatement of GR16.
            // The write capability is an OPEN-contract question, asked here, once, for every organization,
            // never inside whichever arm happens to touch a stream. GR16 names no organization, and Table 20
            // makes it organization-independent: REWRITE sits under the I-O column for sequential, random AND
            // dynamic access, so "supports the statements permitted in the I-O mode" entails write capability
            // for every organization there is. Asking it in the arms would let the sequential
            // arm ask it by accident (its I-O and EXTEND streams are write opens, so the shared catch below
            // turns a refusal into '37'), while the relative and indexed arms only read their store, so the
            // same read-only file would answer '37' sequentially and '00' keyed, and the loss would surface as a '30' at
            // CLOSE on a byte-identical file after READ and REWRITE have both reported success. Asked here, an
            // organization added later inherits the answer instead of re-earning it.
            // INPUT is excluded and the exclusion is REQUIRED, not an optimization: a read-only file supports
            // every statement Table 20 permits in the input mode, so probing write for it would refuse an OPEN
            // the operating environment carries out perfectly. §2023:9.1.13.6 item 6 a) 3. ("the INPUT phrase is
            // specified but the file will not support read operations") is the input mode's own question, and
            // it is already answered eagerly by every organization: the sequential reader and the keyed
            // Attach both open/read the store, and their UnauthorizedAccessException reaches the same '37'
            // through the catch below.
            // The Present guard is likewise required: an absent target has no capability to probe, and the two
            // modes that reach OpenCore absent both create (GR17's optional I-O/EXTEND, GR18's OUTPUT), where
            // the creating stream's own refusal is the authority answer.
            // A connector that still holds the handle its CLOSE under commit control kept (§2023:9.1.15's file lock, until the
            // COMMIT) is not probed either: that handle's own share mode would refuse the probe ('61' for the
            // connector's own re-OPEN) and the handle the re-OPEN takes writable asks the same
            // question, its UnauthorizedAccessException reaching the same '37' through the catch below.
            if (presence is FilePresence.Present && mode is not FileOpenMode.Input && !HoldsKeptHandle
                && !HostFile.PermitsWrite(StoredAt))
                return Status = FileStatusCode.PermissionDenied;   // '37' §2023:14.9.27.4 GR16 / §2023:9.1.13.6 item 6 a)
            // §2023:9.1.15, "The successful opening of a file establishes a file lock for the applicable sharing
            // rules, thereby preventing other run units from opening that file with incompatible sharing rules":
            // the lock is taken here, once, above the organizations, and before OpenCore on a file that exists,
            // because an OPEN that is going to be unsuccessful leaves the file unaffected (GR25) and OUTPUT's
            // body truncates it. A file that does not exist yet is locked after the body has
            // created it, below: nothing can hold what is not there.
            // The refusal is '61' (§2023:9.1.13.9 GR1), and the OPEN ends as every unsuccessful one does, below: what a CLOSE kept
            // and the OUTPUT's question gave back (HeldByAnotherHandle) is taken again (AbandonOpen).
            s = presence is FilePresence.Present && TakeRunUnitFileLock(mode, existedBeforeBody: true) is { } refusal ? refusal : OpenCore(mode, presence);
            // An OPTIONAL file that is not there has no physical file to lock.
            if (s[0] == '0' && !OptionalAbsent && _runUnitLock is null && TakeRunUnitFileLock(mode, existedBeforeBody: false) is { } lateRefusal) s = lateRefusal;
            if (s[0] == '0' && FileLock is { } own && !IsOfOneFile(own)) (s, again) = (FileStatusCode.PermanentError, OpenAgain.AnotherFileMeanwhile);
        }
        catch (AnotherFileMeanwhileException) { (s, again) = (FileStatusCode.PermanentError, OpenAgain.AnotherFileMeanwhile); }
        catch (UnauthorizedAccessException) { s = FileStatusCode.PermissionDenied; }
        // §2023:9.1.13.9 GR1: "A file sharing conflict condition exists because an OPEN statement is attempted on a
        // physical file and that physical file is already open by another file connector in a manner that
        // conflicts with this request". A connector of this run unit is refused by the Table 19 arbiter before
        // the body runs (FileRegistry's '61'); a connector of another run unit is visible only as the host's own
        // refusal, and the host says which refusal it is.
        // Where the facility is not in effect (COBOL-85) '61' is a status the edition does not define, so a process outside
        // the run unit that holds the file is the operating environment's refusal and nothing more: §2023:9.1.13.6 GR1's '30'.
        catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e))
        {
            s = SharingFacilityInEffect ? FileStatusCode.FileSharingConflict : FileStatusCode.PermanentError;
        }
        // A creating arm's CreateNew handle met a file another run unit made since the probe: the OPEN is made
        // again over it (Open). Only a creating arm takes such a handle, so no other refusal reads as this one; if the attempts
        // run out the status stands, §2023:9.1.13.6 GR1's '30'.
        catch (IOException e) when (HostFile.IsAlreadyExists(e, HostPath))
        {
            (s, again) = (FileStatusCode.PermanentError, OpenAgain.FileMadeMeanwhile);
        }
        // A directory has the path's name (the probe answers Absent for one, HostFile.Probe): Unix refuses the creating handle with
        // EEXIST where Windows throws UnauthorizedAccessException, and both are §2023:14.9.27.4 GR3's '37'.
        catch (IOException e) when (HostFile.IsDirectoryInTheWay(e, HostPath)) { s = FileStatusCode.PermissionDenied; }
        // The probe found the file PRESENT and the handle (FileMode.Open) found no file: another run unit removed it meanwhile.
        // The OPEN is made again, its probe now finding what the removal left; if the attempts run out the status
        // stands, §2023:9.1.13.6 GR1's '30'. A creating arm's handle is never refused as missing (CreateNew, OpenOrCreate), and an
        // OPEN that found the file absent or unobservable is not this race.
        catch (IOException e) when (presence is FilePresence.Present && HostFaultClassifier.IsRemoved(e))
        {
            (s, again) = (FileStatusCode.PermanentError, OpenAgain.FileRemovedMeanwhile);
        }
        catch (IOException) { s = FileStatusCode.PermanentError; }
        // §2023:9.1.13.6 GR1's '30': "a permanent error exists and no further information is available". Since
        // §2023:12.4.5.3 GR3b made the host path a runtime VALUE (the content of data-name-1), an arbitrary string can
        // now reach the .NET path APIs, and the shapes they reject outside the IOException family (an embedded
        // separator the platform forbids, a form the platform does not support) must be an I-O status like every
        // other open failure, never an escaping exception. Associate already screens the empty and control-
        // character content ('31'); this is the residue only the operating environment can judge.
        catch (ArgumentException) { s = FileStatusCode.PermanentError; }
        catch (NotSupportedException) { s = FileStatusCode.PermanentError; }
        // The connector's input-output areas are allocated here, by the OPEN that takes its streams (ISO §2023:12.4.5.14.3
        // GR1; IoAreaSizing.InputOutputAreaBuffer). RESERVE integer-1 may ask for more memory than the run
        // unit has, that is "current resource availability", not a compile-time limit (§2023:4.2.15's limit,
        // IoAreaSizing.MaxInputOutputAreas, only bounds the count's arithmetic), and an OPEN has only I-O statuses as
        // outcomes, so an allocation the runtime cannot make is §2023:9.1.13.6 GR1's '30' like any other permanent
        // failure, never an OutOfMemoryException killing the run unit (the CobolDynTable precedent).
        catch (OutOfMemoryException) { s = FileStatusCode.PermanentError; }
        // §2023:9.1.13.6 GR1's '30' with the condition §2023:8.2.1 names (EC-LOCALE-MISSING), before any file was touched.
        catch (Exceptions.CobolFatalException e) when (IsKeySequenceCondition(e)) { (s, named) = (FileStatusCode.PermanentError, e.EcName); }
        Modes.Settle(s[0] == '0');   // a success-family OPEN ('00'/'05'/'07') puts the connector in its open mode; a failed one leaves it in none
        // §2023:9.1.15, "The SUCCESSFUL opening of a file establishes a file lock": an unsuccessful one establishes
        // none, and §2023:14.9.27.4 GR25 leaves the file unaffected. Any handle the body took on its way to failing
        // goes back here, because Close answers '42' for a connector that is not open and never reaches
        // CloseCore.
        // The release is outside the try above, so a host refusal during it would escape the OPEN as an unhandled
        // IOException (an INDEXED OPEN OUTPUT on a full device throws from
        // KeyedConnector.AbandonOpen). The OPEN's outcome is already decided and stored (`s` is its I-O status)
        // and the disposal that refuses a final flush has still closed the host handle, so the refusal adds no
        // outcome of its own: it is not allowed to REPLACE the status with a crash (SharedExtendOpenDriftTests:
        // an OPEN has only I-O statuses as outcomes).
        if (!Modes.IsOpen)
        {
            // The column is read before it is given back: held means Table 19 admitted this request against every other run
            // unit's connector, so a '61' that the host's share mode alone made is the posture over-restricting only when the
            // writer that refused it is a connector's that owes writes (an INPUT opener whose transaction stands, which it
            // published with its column), and not a reader beside the request or a program outside the protocol.
            if (s == FileStatusCode.FileSharingConflict && _runUnitLock is { } column
                && !ownedWritesAdmitted && HostFile.ShareModesAreMandatory
                && FileLockPosture.WhenOwedWritesAreAdmitted(HostSharing) != FileLockPosture.OfSharingMode(HostSharing)
                && column.AnotherOwesWrites())
                again = OpenAgain.WithOwnedWritesAdmitted;
            try { AbandonOpen(); }
            catch (IOException) { }   // the status above stands (§2023:14.9.27.4 GR25, the unsuccessful OPEN's own)
            // §2023:9.1.15, only a successful opening establishes the lock; §2023:14.9.27.4 GR25, what a CLOSE under commit
            // control kept stands as it was, so a kept lock this OPEN amended goes back to the kept state (a second attempt
            // amends it again, with no instant in which the file is unlocked: RunUnitFileLock.Amend, Revert).
            ReleaseRunUnitFileLock();
        }
        _runUnitLockWasKept = false;   // a successful OPEN's lock is the connector's own; the kept one it replaced is gone
        // Nothing is recorded here, and the absence is the design. §2023:9.1.6's fixed file
        // attributes "apply to the file at the time it is created", and the two moments the OPEN statement
        // creates a file (GR18's OUTPUT, GR17's absent OPTIONAL I-O/EXTEND) are exactly the moments each
        // organization's OpenCore writes its own store: the RELATIVE and INDEXED arms create the keyed store
        // (KeyedConnector.OpenCore, PagedFile.Create), whose meta pages carry those attributes (MetaPage),
        // and the sequential arms write a format
        // that records none. So the establishment rides the format instead of a second step beside it: there is
        // no sidecar of any type, and no catalog whose failed write could leave the previous file's attributes in force.
        return named is null ? Status = s : SetIoCondition(s, named);
    }

    /// <summary>§2023:14.9.27.4 GR10's PER-ORGANIZATION answer: does this organization's physical format record a
    /// §2023:9.1.6 fixed file attribute that contradicts <see cref="DeclaredAttributes"/>? Asked once per OPEN by
    /// <see cref="Open"/>, on a file that exists and in a mode other than OUTPUT; true is the file attribute
    /// conflict condition and I-O status '39' (§2023:9.1.13.6 GR7).
    /// <para>This virtual is the annex A.1 item 129 validated SET, and the set is stated as a rule rather
    /// than a table: <b>exactly what each organization's format encodes</b>. GR10 grants precisely that latitude,
    /// "The implementor defines which of the fixed-file attributes are validated during the execution of the
    /// OPEN statement. The validation of fixed-file attributes may vary depending on the organization or storage
    /// medium of the file.", so the variation lives in the overrides, each beside the format it reads, and an
    /// organization added later brings its own answer instead of needing a row in a switch; the
    /// file's own bytes carry the layout. The determination is
    /// documented at <c>docs/conformance</c> row <c>DOC-A.1-129</c>.</para>
    /// <para>The base answer is "no", and it is the honest one for a format that records nothing: a
    /// fixed-length record sequential file is plain bytes and a line sequential file is plain text, so no
    /// §2023:9.1.6 attribute of either can be read back to be contradicted. §2023:9.1.7.2 says so, and §2023:9.1.13.2 items 3,
    /// 5 and 7 answer the resulting disagreements with the successful '04', '06' and '09' rather than a refused
    /// OPEN. It must never become a guess: a validated set may not MANUFACTURE a '39' from an attribute the
    /// file never stated.</para></summary>
    protected virtual bool FixedAttributeConflict() => false;

    /// <summary>What the paged store at <paramref name="path"/> says it is (<see cref="Store.MetaPage.Describes"/>), read through a
    /// short-lived auxiliary handle this connector layer opens: the page layer names no host. It is
    /// <see cref="KeyedConnector"/>'s GR10 validation and <see cref="SequentialConnector"/>'s "is this a store" question alike.
    /// <para>An I/O failure answers <see cref="Store.StoreFormat.Empty"/>, never a conflict: this bounded read is bookkeeping,
    /// and the authority questions (§2023:14.9.27.4 GR3's '37', §2023:9.1.13.6 GR1's '30') are answered in one place each (by
    /// the connector's own handle, <see cref="HostFile.Probe"/> and <see cref="Open"/>'s catch) never by guessing
    /// here.</para></summary>
    private protected static Store.StoreFormat StoreFormatAt(string path, out FixedFileAttributes? attributes)
    {
        attributes = null;
        try
        {
            using var fs = HostFile.OpenAuxiliary(path, FileMode.Open, FileAccess.Read);
            return Store.MetaPage.Describes(fs, out attributes);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArgumentException or NotSupportedException)
        {
            attributes = null;
            return Store.StoreFormat.Empty;
        }
    }

    /// <summary>Does this connector's FILE support READ operations? Asked by <see cref="Open"/> for the INPUT
    /// and I-O modes, once, above the organizations: §2023:9.1.13.6 item 6 a) 3. ("the INPUT phrase is specified but the file will
    /// not support read operations") and §2023:14.9.27.4 GR16 for I-O are '37' (§1985:VII.1.3.5 the same at COBOL-85). It is a
    /// property of the file as its description makes it, not of the host's authority (<see cref="FileStatusCode.PermissionDenied"/>
    /// is the same status for both). True for every organization whose format a READ can parse; the sequential connector's print
    /// file is the one that cannot (<c>SequentialConnector.IsRecordSequentialPrintFile</c>).</summary>
    private protected virtual bool SupportsReadOperations => true;

    // ── The connector's declared fixed file attributes (ISO §2023:9.1.6) ──────────────────────────────────────────

    /// <summary>This connector's fixed file attributes as declared: §2023:14.9.27.4 GR10's "the attributes of the
    /// file connector as specified in the file control paragraph and the file description entry". Assembled
    /// here, once, for every organization: the record type and the minimum/maximum logical record size are the
    /// RECORD clause's (§2023:13.18.43.4 GR9/GR10 for a varying file; a fixed file's single record width for both
    /// bounds). Organizations contribute only what is theirs: <see cref="DeclaredOrganization"/> and, for an
    /// indexed file, <see cref="DeclaredKeys"/>.</summary>
    public FixedFileAttributes DeclaredAttributes => new(
        DeclaredOrganization,
        Area.IsVarying,
        Area.IsVarying ? Area.VaryMin : Area.Width,
        Area.IsVarying ? Area.VaryMax : Area.Width,
        DeclaredKeys);

    /// <summary>This organization's name in the persisted catalog, §2023:9.1.6's primary attribute and nothing
    /// else, so one of the three values §2023:9.1.6 names ("There are three organizations: sequential, relative, and
    /// indexed"): <see cref="FixedFileAttributes.Sequential"/>, <see cref="FixedFileAttributes.Relative"/> or
    /// <see cref="FixedFileAttributes.Indexed"/>. §2023:9.1.7.2's record-sequential / line-sequential distinction is
    /// §2023:9.1.6's separately listed <i>record delimiter</i>, not a fourth organization, and it is outside the
    /// §2023:14.9.27.4 GR10 validated set (<see cref="FixedFileAttributes.Conflicts"/>).</summary>
    protected abstract string DeclaredOrganization { get; }

    /// <summary>Which of §2023:14.9.6.4 GR2's four categories this connector's PHYSICAL FILE falls in: the index
    /// Table 14 (§2023:14.9.6.4 GR3) is read by, and the one place Wise Owl COBOL's medium determination is stated in
    /// code. GR2 requires every supported physical file to be in exactly one category; making it an abstract
    /// property makes that total by construction, where it would otherwise be a sentence in a doc comment on one CLOSE
    /// method. See <see cref="PhysicalFileCategory"/> for why the answers are (a) and (d).</summary>
    public abstract PhysicalFileCategory Category { get; }

    /// <summary>This connector's record keys for the catalog (§2023:9.1.6, prime key, alternate keys, SUPPRESS WHEN,
    /// key collating sequence): index 0 the prime key, 1.. the alternates in declaration order. Only an indexed
    /// file has any; sequential and relative files answer the shared empty list.</summary>
    protected virtual IReadOnlyList<FixedFileAttributes.KeyDescriptor> DeclaredKeys => [];

    /// <summary>The reports that print to this connector (§2023:13.18.46.4 GR1: "more than one report may be written to the file"),
    /// each of which can hold back printed lines that a later line of its own can still change
    /// (<see cref="PageAdvance"/>).</summary>
    private readonly List<IPrintLineHolder> _printLineHolders = [];

    /// <summary>The report that wrote the last print line, null when none has since the OPEN.</summary>
    internal IPrintLineHolder? OpenLineHolder { get; set; }

    /// <summary><paramref name="holder"/> is about to print: every other report of the file writes the lines it has printed and no
    /// longer needs to hold, so the file has the lines in the order they were printed.</summary>
    internal void ClaimPrintDevice(IPrintLineHolder holder)
    {
        bool known = false;
        foreach (var other in _printLineHolders)
        {
            if (ReferenceEquals(other, holder)) known = true;
            else other.Yield();
        }
        if (!known) _printLineHolders.Add(holder);
    }

    /// <summary>CLOSE the file (ISO §2023:14.9.6): the not-open guard ('42', §2023:9.1.13.7 GR2), then the
    /// organization's <see cref="CloseCore"/> under the OPEN twin's exception mapping, an OS-level close
    /// failure (a flush that cannot complete, a store that cannot persist) is the §2023:9.1.13.6 GR1 permanent
    /// error '30', never an exception that escapes the emitted statement and aborts the run unit.
    /// Successful or not, a completed CLOSE takes the connector out of its open mode (§2023:14.9.6.4 GR8;
    /// a failure never leaves it both associated and open). Sets and returns the status.
    /// <para>The closing operations run whatever else fails. A failure no I-O status describes
    /// (an exception outside the '30' family: a runtime defect, which still propagates to the caller) must not
    /// leave the connector open, its host handle held or its §2023:9.1.15 file lock standing. §2023:14.6.11 GR2 runs the run
    /// unit's implicit CLOSE <i>"for all open files in the run unit, even when an error occurs during the execution
    /// of one or more of the CLOSE statements"</i>, and a lock that outlived its run unit would refuse the next run
    /// unit's OPEN with a spurious '61'. So the organization's <see cref="CloseCore"/>, whose own <c>finally</c>
    /// disposes the handle, runs even when the held-line drain before it throws, and the file lock and the open
    /// mode end even when either of them throws.</para></summary>
    public string Close()
    {
        if (Modes.Transition(FileOperation.Close) is { } notOpen) return Status = notOpen;
        string s;
        try
        {
            try { DrainPrintLines(); }
            finally { s = MappedCloseCore(); }
        }
        finally
        {
            ReleaseRunUnitFileLock();   // §2023:9.1.15: "The file lock is removed by an explicit or implicit CLOSE statement"
            Modes.Closed();   // §2023:9.1.4 / §2023:14.9.6.4 GR8, a completed CLOSE leaves no open mode, failed ('30') or not
            // §2023:9.1.13.1 / Annex A.1 item 105, the correction technique: a completed CLOSE ends a permanent error in
            // effect, successful or not (an unsuccessful CLOSE also leaves the connector closed), so the next OPEN
            // starts clean (docs/conformance DOC-A.1-105). A CLOSE that itself fails '30' does not
            // restart the condition: the connector is already closed, which the Status setter's Modes.IsOpen test reads.
            _permanentError = null;
            RunUnitChanges.Release(HostPath);
        }
        return Status = s;
    }

    /// <summary>Every report that prints to the file writes the lines it still holds, on every close path (the CLOSE
    /// statement, the run unit's implicit CloseAll, a CANCEL), because they all funnel through <see cref="Close"/>.
    /// One-shot: the next OPEN starts with none.</summary>
    private void DrainPrintLines()
    {
        IPrintLineHolder[] holders = [.. _printLineHolders];
        _printLineHolders.Clear();
        // The held line is a WRITE the program already issued; a CLOSE is the correction technique of a permanent
        // error in effect (DOC-A.1-105), so the condition is lifted first or the drain's write would be refused
        // and the line silently lost.
        if (holders.Length > 0) _permanentError = null;
        foreach (var holder in holders) holder.Drain();
        OpenLineHolder = null;
    }

    /// <summary>The organization's <see cref="CloseCore"/> under the OPEN twin's exception mapping: an OS-level
    /// close failure is §2023:9.1.13.6 GR1's permanent error '30'.</summary>
    private string MappedCloseCore()
    {
        try { return CloseCore(); }
        catch (UnauthorizedAccessException) { return FileStatusCode.PermanentError; }
        catch (IOException) { return FileStatusCode.PermanentError; }
    }

    /// <summary>The organization-specific OPEN body: reset org state, create/load the physical store, and
    /// return the resulting status. Runs under the base's '37'/'30' exception mapping; the base has already
    /// reset the shared position state, and answered §2023:14.9.27.4 GR3 and GR10.
    /// <para><paramref name="presence"/> is the base's one <see cref="HostFile.Probe"/> answer: an
    /// implementation must never re-ask the host, and must never call <c>File.Exists</c>, whose two-valued
    /// answer conflates an absent file with a refused one. For every mode but OUTPUT it is <see cref="FilePresence.Present"/> or
    /// <see cref="FilePresence.Absent"/> only: GR3 has already turned <see cref="FilePresence.Unauthorized"/>
    /// into '37' above, so a Table-18 arm may read it as a plain two-state answer. OUTPUT can still see
    /// Unauthorized, and ignores it: GR18 makes OUTPUT a creation that does not consult presence.</para></summary>
    protected abstract string OpenCore(FileOpenMode mode, FilePresence presence);

    /// <summary>The organization-specific CLOSE body (flush/persist/dispose); returns the resulting status.
    /// <see cref="Close"/> clears <see cref="OpenModeMachine.IsOpen"/> after it, whatever its outcome (§2023:9.1.4), so no body does.</summary>
    protected abstract string CloseCore();

    /// <summary>ISO §2023:12.4.5.14.3 GR1: the number of input-output areas this connector allocates: the RESERVE
    /// clause's integer-1, set by the emitter right after registration for exactly the files whose file control entry
    /// writes the clause (the <see cref="RecordArea.National"/> pattern), else
    /// <see cref="IoAreaSizing.ImplementorInputOutputAreas"/>. Each organization spends it through
    /// <see cref="IoAreaSizing.InputOutputAreaBuffer"/> when its OPEN takes its streams, so it is read at every OPEN
    /// and never cached.</summary>
    public int InputOutputAreas { get; internal set; } = IoAreaSizing.ImplementorInputOutputAreas;

    /// <summary>The X3.23-1985 RERUN clause's integer-1 RECORDS form for this file (§1985:VII.2.12.4 GR2d), set by the
    /// emitter right after registration for exactly the files an I-O-CONTROL RERUN clause names with that phrase
    /// (the <see cref="InputOutputAreas"/> pattern), else null.</summary>
    internal RerunRecordsPoint? RerunRecords { get; set; }

    private long _recordsSinceOpen;

    /// <summary>The one count of a processed RECORD, asked at the terminal of every READ, WRITE, REWRITE and DELETE of
    /// every organization (the READ terminals through <see cref="ReadSucceeded"/>, the others at their public entry
    /// or their one success return), and the one writer of rerun information (§1985:VII.2.12.4 GR1 b, GR2 d: "the rerun
    /// information is written on the device specified by implementor-name-1 … whenever integer-1 records of file-name-2
    /// have been processed"). A statement that completed successfully (an I-O status of class '0', §2023:9.1.13.1) is a
    /// record processed; the count is per OPEN. A device the host refuses to write (an I-O failure or an insufficient
    /// authority) is the file's own I-O status '30', as a record the medium refuses is (§2023:9.1.13.6 GR1: "A permanent
    /// error exists and no further information is available concerning the input-output operation"; item 6 b's '37' is
    /// stated of OPEN and DELETE FILE alone): the rerun information that was promised is not on the device, and the program
    /// is told. <paramref name="records"/> is how many records the operation processed: one, but for a report line and the
    /// blank lines above it. Returns <paramref name="status"/>, or the refusal.</summary>
    private protected string RecordProcessed(string status, int records = 1)
    {
        for (; records > 1; records--)
            if (RecordProcessed(status) is var each && each != status) return each;
        if (RerunRecords is not { } point || status.Length == 0 || status[0] != '0') return status;
        if (++_recordsSinceOpen % point.Every != 0) return status;
        try
        {
            using var device = Medium.OpenRerunDevice(CobolFile.ResolveHostPath(point.Device));
            device.Write(System.Text.Encoding.UTF8.GetBytes(point.Information(_recordsSinceOpen)));
            device.Flush();
            return status;
        }
        catch (Exception refused) when (refused is IOException or UnauthorizedAccessException) { return Status = FileStatusCode.PermanentError; }
    }

    // ── The medium's coded character set (§2023:13.18.13) ───────────────────────────────────────────────────

    /// <summary>The FILE'S §2023:13.18.13 CODE-SET conversion, or null for the native character set: §2023:13.18.13.4
    /// GR7, "<i>If the CODE-SET clause is not specified, the native character set is assumed for data on the
    /// external media</i>". Set by the emitter right after registration for exactly the files whose CODE-SET
    /// clause names a coded character set that is not the whole native one-byte channel under the identity, a
    /// translated code (EBCDIC) or a smaller set (ISO/IEC 646: STANDARD-1, STANDARD-2, ASCII), the
    /// <see cref="RecordArea.National"/> pattern. GR2 makes it a property established at OPEN and constant for
    /// the connector, so it is declared once rather than re-derived per record.</summary>
    public CodeSetConversion? CodeSet { get; internal set; }

    /// <summary>The conversion of a file whose CODE-SET clause names a national alphabet that is UCS-4 or UTF-8 (§2023:13.18.13.4 GR6), or null.
    /// Its records are longer on the medium than in the record area (<see cref="NationalCodeSetConversion.MediumLength"/>), so every rule about the
    /// size of a record is asked of the record area's form and only the codec and the emitters know the medium's.</summary>
    internal NationalCodeSetConversion? NationalCodeSet { get; set; }

    /// <summary>The bytes one record of a fixed-length file occupies on the medium.</summary>
    private protected int FixedRecordLength => NationalCodeSet?.MediumLength(Area.Width) ?? Area.Width;

    /// <summary>True for a LINE SEQUENTIAL file: a TEXT file, whose default encoding is UTF-8 (<see cref="MediumEncoding"/>).</summary>
    protected virtual bool LineSequential => false;

    /// <summary>The FILE'S encoding, an attribute of the FILE, carried by its connector:
    /// a CODE-SET clause selects its alphabet's
    /// coded character set (§2023:13.18.13.4 GR6); otherwise a LINE SEQUENTIAL file is UTF-8 text and every other file is
    /// one byte per character position under the storage-byte law (ISO/IEC 8859-1, HIGH-VALUE the byte 0xFF,
    /// DOC-A.1-31). Derived, never stored, so it cannot disagree with the two facts it is made of.</summary>
    public MediumEncoding MediumEncoding =>
        NationalCodeSet is not null ? MediumEncoding.NationalCodeSet
        : CodeSet is not null ? MediumEncoding.CodeSet : LineSequential && !RecordsAreMediumBytes ? MediumEncoding.Utf8 : MediumEncoding.SingleByte;

    /// <summary>True for a file whose records reach this boundary already in the coded character set of its CODE-SET clause, one character for each byte: the
    /// clause converted them item by item (§2023:13.18.13.4 GR4; <see cref="RecordFormat"/>), so no other encoding applies to them.</summary>
    private protected virtual bool RecordsAreMediumBytes => false;

    /// <summary>GR6 a: the NATIVE form of a record image just taken off the storage medium, decoded by the file's
    /// <see cref="MediumEncoding"/>. Every physical read of record data passes through here; see
    /// <see cref="CodeSetConversion"/> for why the framing around the record does not.</summary>
    protected string FromMedium(string mediumImage) =>
        NationalCodeSet is { } national ? national.FromMedium(mediumImage, Area.IsVarying || Area.Width % NationalImage.BytesPerNational != 0)
        : MediumEncoding is MediumEncoding.Utf8 ? LineSequentialEncoding.FromChannel(mediumImage, Area.National)
        : FileCharacterSet.FromChannel(mediumImage, CodeSet);

    /// <summary>The form a record image or the text of a print line has on the medium, the inverse of <see cref="FromMedium"/>. <paramref name="fill"/> gives a record of a <see cref="NationalCodeSet"/> file its size on the medium; it is false for the text of a
    /// print line.</summary>
    private protected string ToMedium(string nativeImage, bool national, bool fill) =>
        NationalCodeSet is { } converts ? converts.ToMedium(nativeImage, fill)
        : MediumEncoding is MediumEncoding.Utf8 ? LineSequentialEncoding.ToChannel(nativeImage, national)
        : FileCharacterSet.ToChannel(nativeImage, CodeSet);

    /// <summary>The bytes a RECORD image occupies on the medium: <see cref="ToMedium"/>'s length, but TOTAL, so a
    /// size rule that is stated before a character-set rule can be tested before it (§2023:14.9.35.4 GR17b before d).
    /// A UTF-8 file counts through <see cref="LineSequentialEncoding.ChannelLength"/> and a file with a national alphabet
    /// through <see cref="NationalCodeSetConversion.MediumLength"/>; every other
    /// encoding is one channel unit per character (<see cref="FileCharacterSet.ToChannel"/> maps character for
    /// character), so a character the file's coded character set has no image for still takes the one byte any
    /// image of it would.</summary>
    private protected int MediumLength(string nativeImage, bool national) =>
        NationalCodeSet is { } converts ? converts.MediumLength(nativeImage.Length)
        : MediumEncoding is MediumEncoding.Utf8 ? LineSequentialEncoding.ChannelLength(nativeImage, national)
        : nativeImage.Length;

    /// <summary>The one answer to "can this record be written in the file's coded character set?" for every
    /// organization's WRITE and REWRITE (Annex A.1 item 31):
    /// true when the record holds a character with no image in the FILE'S coded character set, with no
    /// <see cref="CodeSet"/>, the ISO/IEC 8859-1 file character set
    /// (<see cref="FileCharacterSet.HasCharacterWithoutByteImage"/>); with one, the CODE-SET alphabet's own set,
    /// because §2023:13.18.13.4 GR6 b replaces "<i>each native coded character in the record … with its associated coded
    /// character as defined in the alphabet being used</i>" and a character with no associated coded character
    /// cannot be replaced (<see cref="CodeSetConversion.HasCharacterWithoutImage"/>). The statement is then
    /// unsuccessful before anything reaches the medium: '91' (<see cref="FileStatusCode.CharacterWithoutByteImage"/>)
    /// for a record sequential, report, relative or indexed file, decided here, at the output statement, even for
    /// an indexed or relative store that reaches the medium only at CLOSE, so the persist can never meet a record
    /// it cannot encode; a line sequential file reaches '71' first, through its own character set, which excludes
    /// the same characters (<c>SequentialConnector.RecordAreaOutsideLineCharacterSet</c>).</summary>
    protected bool RecordHasCharacterWithoutByteImage(ReadOnlySpan<char> record) =>
        NationalCodeSet?.HasCharacterWithoutImage(record) ?? CodeSet?.HasCharacterWithoutImage(record) ?? FileCharacterSet.HasCharacterWithoutByteImage(record);
}
