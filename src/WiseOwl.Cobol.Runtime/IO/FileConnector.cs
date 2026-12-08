// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The shared control logic of every file-organization connector (DESIGN-runtime-library §2.2): the ISO §2023:9.1.13
/// FILE STATUS register, the §2023:14.9.30.4 GR21 / §2023:14.9.35.4 GR5 read-position guard pair, the OPEN/CLOSE preamble with
/// its open-mode bookkeeping (§2023:14.9.49.4 GR6b–e USE-declarative mode scoping), the OPTIONAL-file absence flag,
/// the RECORD IS VARYING bounds (§2023:13.18.43.4 GR9/GR10), and the record-area fit/store shaping. Organization-
/// specific record SELECTION and the org-specific verb surfaces stay on the subclasses
/// (<see cref="SequentialConnector"/> · <see cref="RelativeConnector"/> · <see cref="IndexedConnector"/>) —
/// the base is the TRUE common denominator only; anything the organizations do differently remains theirs.
/// </summary>
public abstract class FileConnector
{
    protected FileConnector(string hostPath, int recordWidth, int varyMin, int varyMax)
    {
        HostPath = hostPath;
        RecordWidth = recordWidth < 1 ? 1 : recordWidth;
        VaryMin = varyMin;
        VaryMax = varyMax;
    }

    /// <summary>The resolved host path of the physical file this connector is ASSOCIATED with — the connector's
    /// half of ISO §2023:12.4.5.3 GR3 ("The ASSIGN clause specifies the association of the file connector referenced by
    /// file-name-1 to a physical file identified by device-name-1, literal-1, or the content of the data item
    /// referenced by data-name-1"). Empty = NOT YET ASSOCIATED, which only a bare <c>ASSIGN USING data-name-1</c>
    /// file can be: it carries no device-name/literal, so nothing identifies a physical file until the first
    /// OPEN/SORT/MERGE runs <see cref="Associate"/>. The setter is private and <see cref="Associate"/> is its ONE
    /// caller — GR3's "the association occurs at the time of execution of an OPEN, SORT, or MERGE statement".</summary>
    public string HostPath { get; private set; }

    /// <summary>
    /// ISO §2023:12.4.5.3 GR3, reached from §2023:14.9.27.4 GR26 — establish the connector-to-physical-file association.
    /// <para>GR3's lead sentence fixes the TIMING: <i>"The association occurs at the time of execution of an OPEN,
    /// SORT, or MERGE statement that referenced file-name-1"</i>, and GR3 b) fixes the VALUE: <i>"When the USING
    /// phrase of the ASSIGN clause is specified, the file connector referenced by file-name-1 is associated with a
    /// physical file identified by the content of the data item referenced by data-name-1 in the runtime element
    /// that executes the OPEN, SORT, or MERGE statement."</i> So this runs at every OPEN/SORT/MERGE, never once at
    /// registration — §2023:9.1.21 exists to let one connector reach different physical files during a run unit, and the
    /// standard's own concepts annex states the consequence (D.19.9.2 NOTE: <i>"The MOVE statements only have an
    /// effect on the dynamic assignment when a subsequent OPEN statement for the file connector is executed."</i>).</para>
    /// <para>⛔ THE ASSOCIATION VALUE IS AN ARGUMENT OF THE STATEMENT, NEVER STATE ON THIS OBJECT (kb/Work PB673).
    /// BOTH arms of GR3 name the element that runs the statement, not the one that registered the connector —
    /// a) <i>"identified by the specification of device-name-1 or the value of literal-1 <b>in the source unit that
    /// specifies</b> the OPEN, SORT, or MERGE statement"</i>, b) <i>"identified by the content of the data item
    /// referenced by data-name-1 <b>in the runtime element that executes</b> the OPEN, SORT, or MERGE
    /// statement"</i> — and one file connector may be described by MANY such elements: an EXTERNAL file connector
    /// is one object per run unit shared by every describing element (§2023:13.18.22.4 GR4a), whose file control
    /// entries §2023:12.4.5.3 GR1 b requires only to be CONSISTENT (unlike GR1 i's FILE STATUS, which must name the
    /// same external item). So the emitter renders the EXECUTING element's own ASSIGN specification at the
    /// OPEN/SORT/MERGE site and passes it here; a connector-held source answered with the LAST installer's.</para>
    /// <para>One entry point for both arms, never a second mechanism: <paramref name="dynamic"/> selects GR3 b's
    /// content rules (the implementor's §2023:12.4.5.3 GR4 determination, below) over GR3 a's plain literal.</para>
    /// <para>An OPEN of an ALREADY-OPEN connector is unsuccessful at §2023:14.9.27.4 GR2's '41' and GR25's "the file is
    /// not affected", so the association is left standing: re-pointing an open connector would strand its streams
    /// and its physical-file-table registration on the old path.</para>
    /// <para>Returns null when the association stands, or the I-O status of a failed one. The allowable CONTENT of
    /// data-name-1 and the consistency rules are the implementor's (§2023:12.4.5.3 GR4; Annex A.1 items 10 and 73) —
    /// WiseOwl COBOL's determination is in docs/CONFORMANCE.md §7 (DOC-A.1-73): the content with leading and trailing
    /// SPACES removed is the assign target and is then mapped to a host path exactly as literal-1 would be; content
    /// that is empty after that removal, or that carries a control character, names no physical file, so the
    /// association cannot be made and §2023:9.1.13.6 GR2's '31' is the status the standard reserves for exactly this
    /// ("A permanent error exists during execution of an OPEN statement because the content of the data item
    /// referenced by the data-name specified in the USING phrase of the file control entry is not consistent with
    /// the specification for the device-name or literal in the ASSIGN clause of that file control entry").</para>
    /// </summary>
    /// <param name="spec">The EXECUTING element's ASSIGN specification: the content of data-name-1 when
    /// <paramref name="dynamic"/> (GR3 b), else the value of literal-1 / device-name-1 (GR3 a).</param>
    /// <param name="dynamic">True when the file control entry in the executing element writes the USING phrase.</param>
    public string? Associate(string spec, bool dynamic)
    {
        if (IsOpen) return null;                           // §2023:14.9.27.4 GR2/GR25 — an already-open connector is untouched
        if (AssociationFailure(spec, dynamic, out string? hostPath) is { } failed) return failed;
        if (hostPath is not null) HostPath = hostPath;
        return null;
    }

    /// <summary>⛔ THE ONE RULE FOR WHETHER AN ASSIGN SPECIFICATION CAN BE ASSOCIATED (§2023:12.4.5.3 GR3 / GR4; Annex A.1
    /// items 10 and 73, docs/CONFORMANCE.md DOC-A.1-73) — a pure function of the specification, so the OPEN
    /// (<see cref="Associate"/>, which then records the host path on its connector) and the SORT/MERGE statement's
    /// association of its OWN sort-merge file (<see cref="CobolSort.AssociationMade"/>, which has no connector to
    /// record it on — a sort-merge file is the statement's sort work, never a host connector, §2023:13.4.6; kb/Work PB1097) ask the same question
    /// and cannot answer it differently. Returns null when the association can be made, else the I-O status of the
    /// failure ('31'); <paramref name="hostPath"/> is the physical file the specification identifies, or null when
    /// it identifies none and the registration's stands (the bare <c>ASSIGN USING</c> placeholder).</summary>
    internal static string? AssociationFailure(string spec, bool dynamic, out string? hostPath)
    {
        hostPath = null;
        if (!dynamic)
        {
            // GR3 a) — literal-1/device-name-1 identify the physical file directly. The value is a source-text
            // constant, so re-resolving it at every OPEN is idempotent for the single-describer case and is what
            // makes the MULTI-describer case right: an EXTERNAL connector registered by one element must still be
            // associated with the file the EXECUTING element's own entry names. §2023:12.4.5.2 SR4 already bars a
            // zero-length literal, so an empty spec here can only be the bare `ASSIGN USING` shape's placeholder —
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

    /// <summary>The record area's width in character positions.</summary>
    protected readonly int RecordWidth;

    /// <summary>The RECORD IS VARYING bounds (ISO §2023:13.18.43.4 GR9/GR10); (-1,-1) = fixed-length records.</summary>
    protected readonly int VaryMin, VaryMax;

    /// <summary>True when the FD declares RECORD IS VARYING (the store then length-frames records).</summary>
    protected bool IsVarying => VaryMin >= 0;

    /// <summary>The latest I-O status (ISO §2023:9.1.13). "00" until the first operation. ⛔ THE SETTER IS THE ONE
    /// I-O-STATUS ASSIGNMENT PATH, and it records that the connector was accessed (kb/Work PB63 / RV-15.28.4-2):
    /// §2023:9.1.13.1 names CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK and WRITE as the statements that set the
    /// I-O status, and §2023:15.28.4 RV2a's "never been opened, attempted to be opened, or otherwise attempted to be
    /// accessed" is exactly "no statement has set it" — so a CLOSE or READ on a never-opened connector (status 42 /
    /// 47) IS an attempted access. <see cref="EverAccessed"/> used to be a flag written at two hand-picked sites
    /// (OPEN and DELETE FILE), which made every other verb wrong by default.</summary>
    public string Status
    {
        get => _status;
        protected set
        {
            _status = value;
            IoConditionName = null;   // a fresh operation: §2023:9.1.13.1's correspondence answers unless one is named
            EverAccessed = true;
            // §2023:9.1.13.7 GR3: the '43' DELETE/REWRITE gate holds only when the IMMEDIATELY-previous operation on
            // this connector was a successful READ. Every status assignment IS an operation's outcome
            // (§2023:9.1.13.1's closed statement set — CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK, WRITE), so
            // the gate drops HERE, at the one chokepoint — and the READ terminals re-arm it AFTER their own
            // assignment. Four verbs leaked the gate when each entry cleared it by hand: UNLOCK, DELETE FILE,
            // the already-open '41' OPEN and the sharing '38'/'61' OPEN arms all reported '00' on a following
            // DELETE where the spec requires '43' (kb/Work PB140).
            PrevOpWasSuccessfulRead = false;
            // §2023:9.1.13.1: a permanent error (an I-O status beginning '3', §2023:9.1.13.6) "remains in effect for all
            // subsequent input-output operations on the file" — recorded HERE, at the one chokepoint every
            // operation's outcome passes, so no producer (a host failure '30', a boundary '34', the ODO READ's
            // '34') can forget to start it. Only an OPEN connector keeps one: a failed OPEN leaves the connector
            // closed, which already is the corrected state (docs/CONFORMANCE.md DOC-A.1-105).
            if (value.Length > 0 && value[0] == '3' && IsOpen) _permanentError = value;
            IoStatusTrace.Status(this);   // the implementor's I-O status trace (PB6883), off unless WISEOWL_COBOL_IO_TRACE names a file
        }
    }
    private string _status = FileStatusCode.Success;

    /// <summary>⛔ THE I-O STATUS THE PROGRAM IS TOLD (kb/Work PB5882; docs/FILES_DESIGN.md D33): <see cref="Status"/> is the
    /// runtime's CONDITION, in its one vocabulary, and every rule inside the runtime reads it; this is what the FILE STATUS
    /// item, the AT END and INVALID KEY hooks and the USE selection receive, through <c>FileRegistry.Status</c>. From COBOL-2023
    /// it is the condition itself; at COBOL-85, whose modules list their own values (§1985:VII.1.3.5, §1985:VIII.1.3.4,
    /// §1985:IX.1.3.4), it is the 1985 value that names the condition or the condition's documented 9x
    /// (<see cref="IoStatus1985.Report"/>, <see cref="DialectBehavior.IoStatusValuesOutside1985Lists"/>); at COBOL-2002 and
    /// COBOL-2014, whose I-O status clause lists all but the four values 2023 adds (§2002:9.1.12), it is the condition with
    /// those four reported as at COBOL-85 (<see cref="IoStatus2002.Report"/>, <see cref="DialectBehavior.IoStatusValuesOutside2002List"/>;
    /// kb/Work PB5900).</summary>
    public string ProgramStatus =>
        !DialectBehaviors.IsActive(DialectBehavior.IoStatusValuesOutside1985Lists, Edition) ? IoStatus1985.Report(_status, DeclaredOrganization)
            : !DialectBehaviors.IsActive(DialectBehavior.IoStatusValuesOutside2002List, Edition) ? IoStatus2002.Report(_status)
            : _status;

    /// <summary>⛔ THE PERMANENT ERROR IN EFFECT (kb/Work PB1541; ISO §2023:9.1.13.1: <i>"The permanent error condition
    /// remains in effect for all subsequent input-output operations on the file unless an implementor-defined
    /// technique is invoked to correct the permanent error condition"</i>; Annex A.1 item 105, which is optional and
    /// documented when provided — <c>docs/CONFORMANCE.md</c> DOC-A.1-105): the status that began it, or
    /// <see langword="null"/> when none is. The technique this processor provides is <b>CLOSE</b>: a completed CLOSE
    /// ends the condition (<see cref="Close"/>), so the next OPEN starts clean. Set only by the
    /// <see cref="Status"/> setter; read by <see cref="PermanentErrorReplay"/>.</summary>
    public string? PermanentErrorInEffect => _permanentError;
    private string? _permanentError;

    /// <summary>⛔ THE ONE REPLAY of a permanent error in effect — every input-output statement except CLOSE starts
    /// by asking it, through the preconditions each verb family already shares (<see cref="ReadOpenModeGuard"/>,
    /// <see cref="StartOpenModeGuard"/>, <see cref="MutationOpenModeGuard"/>, the WRITE entries' own first line,
    /// <see cref="Open"/>, and the registry's UNLOCK and DELETE FILE). The statement is unsuccessful, touches
    /// nothing, and sets the same I-O status again — which §2023:9.1.13.1 also makes raise that status's exception
    /// condition again. Returns the status, or <see langword="null"/> when no permanent error is in effect. Assigns
    /// nothing: the caller owns the single <see cref="Status"/> assignment (the '43' gate drops exactly once).</summary>
    protected string? PermanentErrorReplay() => _permanentError;

    /// <summary>⛔ THE LAST CHECK OF A WRITE OR REWRITE, ASKED BY THE ORGANIZATION ITSELF (kb/Work PB2848). The
    /// registry sets it for the statement when the statement requests a NEW record lock
    /// (<c>FileRegistry.WriteSharedInStatement</c> / <c>RewriteSharedInStatement</c>); it answers the failing status —
    /// §2023:12.4.5.9.4 GR7's '54' / '53', <i>"Any I-O statement that attempts to obtain a record lock that would exceed
    /// either limit is unsuccessful"</i> — or null. The lock is the statement's effect on success (§2023:14.9.51.4 GR11, the
    /// WRITE's: the record lock <i>"is set when the execution of the WRITE statement is successful"</i>; §2023:14.9.35.4 GR12
    /// the REWRITE's), so the ceiling is judged only on a statement that has passed every rule of its own, and the
    /// statement must still be
    /// unsuccessful with the file untouched (GR15 / GR14): <see cref="RefusedAtCommit"/> is therefore asked once, by
    /// each organization's WRITE and REWRITE, at the instant before it first changes the physical file or its
    /// store. The registry used to test the ceiling BEFORE calling the organization, so a record that broke GR14's
    /// size rule, '91' or a key rule answered '54' (DOC-A.1-104 (2): among unsuccessful values the statement's own
    /// rules come first). Cleared by the registry when the statement ends.</summary>
    internal Func<string?>? CommitGate { get; set; }

    /// <summary>The record description entry the WRITE or REWRITE now executing names, or <see cref="RecordFormat.BySelectWhen"/>: a file's SELECT WHEN clauses
    /// are evaluated for the statements the edition says (§2023:13.18.51.4 GR2 — READ, REWRITE and WRITE with the FILE phrase; §2002:13.16.49.3 GR1 — every
    /// READ, REWRITE and WRITE), so a record-name-1 statement of 2014 and after is formatted by the entry it names. Set by the registry around the
    /// statement and cleared when it ends, like <see cref="CommitGate"/>.</summary>
    internal int NamedRecordEntry { get; set; } = RecordFormat.BySelectWhen;

    /// <summary>The failing status of <see cref="CommitGate"/>, or null: the call every organization's WRITE and
    /// REWRITE makes once its own rules have passed and before it changes anything.</summary>
    private protected string? RefusedAtCommit() => CommitGate?.Invoke();

    /// <summary>The RETRY phrase of the governed statement now executing (§2023:14.7.9; none outside one), which the keyed
    /// organizations' holdings test applies to a transaction's lock (DESIGN-runtime-library.md 2.2.1.10; §2023:14.9.51.4 GR16).
    /// Set and cleared by the registry around the statement, as <see cref="CommitGate"/> is.</summary>
    internal (FileRetryKind Kind, long Amount) StatementRetry { get; set; }

    /// <summary>Whether a transaction may hold a record of this connector's physical file in the FILE (a keyed store's
    /// HOLDINGS tree is not empty, DESIGN-runtime-library.md 2.2.1.10), so a READ's lock question cannot be answered from
    /// the region alone. False for every organization without a store.</summary>
    internal virtual bool HoldingsMayExist => false;

    /// <summary>Set the I-O status directly (facade-level conditions: a locked-file OPEN, a REEL/UNIT CLOSE) — an
    /// attempted access like any other status assignment.</summary>
    public void SetStatus(string status) => Status = status;

    /// <summary>⛔ THE EC-I-O LEVEL-3 EXCEPTION-NAME A RULE NAMED FOR THE LAST I-O OPERATION ON THIS CONNECTOR,
    /// when one did; <see langword="null"/> when ISO §2023:9.1.13.1's status→EC correspondence is the answer (kb/Work
    /// PB526).
    /// <para><b>Why a connector needs this at all.</b> §2023:9.1.13.1 maps an I-O status's FIRST DIGIT to an
    /// exception-name, and that map covers every EC-I-O condition the standard reaches through a status. It does
    /// not cover EC-I-O-LINAGE: §2023:13.18.34.4 GR6b 2 sets that condition to exist by NAME, and no status value
    /// corresponds to it — so an operation stopped by it has to report a status (§2023:9.1.13.1: the value <i>"is set
    /// during the execution of a … WRITE statement"</i>, and §2023:14.6.13.1.3 #3 routes a fatal EC-I-O through
    /// §2023:9.1.13's rules, which are rules about the status) AND the name, because the status alone would raise the
    /// wrong condition. §2023:14.6.13.1.1 licenses the override: <i>"Unless otherwise specified, if more than one
    /// exception is detected during the execution of a statement, the one that is set to exist is undefined"</i> —
    /// GR6 b) 2 is the "otherwise specified".</para>
    /// <para>⛔ IT IS PER-OPERATION, NOT PER-CONNECTOR STATE: the <see cref="Status"/> setter — the ONE I-O-status
    /// assignment path — clears it, so a named condition cannot outlive the operation that named it and be read
    /// by the next verb's hook. Set it with <see cref="SetIoCondition"/>, never by assigning the two
    /// separately.</para></summary>
    public string? IoConditionName { get; private set; }

    /// <summary>The rule a fatal I-O status that no FILE STATUS clause and no USE procedure covers cites, in the executing element's
    /// edition (<see cref="Exceptions.ExceptionState.EditionRule"/>; kb/Work PB6712): at COBOL-85 the I-O status paragraph of the
    /// file's own module (<see cref="IoStatus1985.CriticalStatusRule"/>), from COBOL-2002 on §2023:9.1.13.1.</summary>
    internal string UncoveredFatalStatusRule =>
        Exceptions.ExceptionState.EditionRule(IoStatus1985.CriticalStatusRule(DeclaredOrganization), "§2023:9.1.13.1");

    /// <summary>Report an operation whose exception condition a rule NAMES rather than leaving to §2023:9.1.13.1's
    /// status→EC correspondence — an unsuccessful one (§2023:13.18.34.4 GR6b 2's EC-I-O-LINAGE) or a SUCCESSFUL one
    /// (§2023:14.9.51.4 GR27a)'s EC-I-O-EOP / EC-I-O-EOP-OVERFLOW, which the correspondence cannot reach because a
    /// clean '00' corresponds to no condition at all): the status and the name are set together and returned, so the two
    /// cannot be assigned out of order (the <see cref="Status"/> setter clears the name).</summary>
    protected string SetIoCondition(string status, string ecName)
    {
        Status = status;
        IoConditionName = ecName;
        return status;
    }

    /// <summary>The connector has been opened, attempted to be opened, or otherwise attempted to be accessed (ISO
    /// §2023:15.28.4 RV2a / §2023:15.29.4 RV2a) — FUNCTION EXCEPTION-FILE(connector) returns two spaces until this is true.
    /// Set by the <see cref="Status"/> setter, i.e. by EVERY statement that assigns an I-O status; a never-touched
    /// SELECTed connector stays false.</summary>
    public bool EverAccessed { get; private set; }

    /// <summary>The file-name exactly as spelled in the SELECT clause (ISO §2023:15.28.4 RV1c/r2b, §2023:15.29.4 RV1c/r2b —
    /// "the file-name exactly as specified in the SELECT clause"), carried from the compiler's FileModel at
    /// registration (kb/Work PB63); the registry KEY is an emit-side namespace and is never displayed.</summary>
    public string SelectName { get; set; } = "";

    /// <summary>True for a SELECT OPTIONAL file (ISO §2023:14.9.27.4 GR13/GR17).</summary>
    public bool IsOptional { get; set; }

    /// <summary>⛔ THE ISO EDITION THE PROGRAM THAT SELECTED THIS FILE WAS COMPILED FOR (85 / 2002 / 2014 /
    /// 2023 — the CLI's <c>--std</c>), carried from the compiler at registration exactly as
    /// <see cref="SelectName"/> and <see cref="IsOptional"/> are (kb/Work PB344). It is the argument every
    /// runtime-side per-edition behaviour gate passes to
    /// <see cref="DialectBehaviors.IsActive(DialectBehavior, int)"/> — the ONE place a rule that the standard
    /// CHANGED is written down.
    /// <para>PER CONNECTOR, not per process and not per registry: a run unit may link programs from separate
    /// compilations, and the rule that governs a file's records is the one the source element that DESCRIBED
    /// the file was compiled under — the same reasoning that makes <c>SignEncoding</c> a property of the
    /// compiled program. It defaults to the newest edition, which is also the CLI's default target, so a
    /// connector constructed outside a registration (a focused runtime unit test) behaves as
    /// <c>--std 2023</c>.</para></summary>
    public int Edition { get; set; } = 2023;

    /// <summary>⛔ IS THE FILE SHARING FACILITY IN EFFECT FOR THIS CONNECTOR'S PROGRAM (kb/Work PB670)? It is a COBOL-2002
    /// module (<see cref="DialectBehavior.FileSharingFacility"/>; Annex A.4.7, optional), so at <c>--std 85</c> it is not:
    /// the Table 19 arbitration of the OPEN (§2023:14.9.27.4) is not asked, no file lock is established against other run units
    /// (§2023:9.1.15) and the file sharing conflict status '61' (§2023:9.1.13.9 GR1) is never produced; in its place 1985's own
    /// rule answers an OPEN of a physical file another connector of the run unit holds open with '41' (§1985:VII.1.3.5,
    /// §1985:II.2; kb/Work PB6161). THE ONE READ of the behaviour for the connector and the registry: the arbitration and the
    /// default mode (<c>FileRegistry.SharedOpenAttempt</c>), the cross-run-unit lock and a host refusal's status
    /// (<see cref="Open"/>) all ask this and never an inline edition comparison.</summary>
    internal bool SharingFacilityInEffect => DialectBehaviors.IsActive(DialectBehavior.FileSharingFacility, Edition);

    /// <summary>⛔ MUST THIS CONNECTOR'S RELEASES AND READS ACCOUNT FOR ANOTHER FILE CONNECTOR (kb/Work PB670 review R1-1,
    /// kb/Work PB6161)? Where the file sharing facility is in effect, the sharing mode's file lock is the answer and it is
    /// fixed at OPEN (<see cref="FileLockPosture.AdmitsAnotherRunUnit"/>: every mode but <c>NO OTHER</c> may meet a
    /// sibling at any moment, in this run unit or another, so every WRITE is released to the medium). At COBOL-85 no other
    /// connector of the run unit can be open on the physical file while this one is (an OPEN of an open physical file answers
    /// '41', §1985:VII.1.3.5), and no run unit is promised another's records (§2023:A.4.1: the facility's rules are optional
    /// with it), so a lone writer buffers its OUTPUT until the area fills or the file closes, as the 2002 program with no
    /// sharing clause does.</summary>
    internal bool OtherConnectorsMayShare => SharingFacilityInEffect && FileLockPosture.AdmitsAnotherRunUnit(HostShare);

    /// <summary>The registry's per-physical-file record-store table (kb/Work PB143 — §2023:14.9.10.4 GR5's "removed
    /// from the physical file"): the keyed connectors attach their record images through it so every connector
    /// over one host path sees ONE store. Null (a connector constructed outside a registry, e.g. a focused
    /// unit test) keeps the private-store behavior.</summary>
    internal StoreTable? SharedStores { get; set; }

    /// <summary>The live state of the PHYSICAL FILE this connector is associated with — the ONE object that
    /// stands for the medium, held by EVERY connector opened through a registry, whatever its SELECT declared.
    /// <para>⛔ EVERY connector, because the questions answered off it are not all record-locking questions
    /// (kb/Work PB753). Table 19 arbitrates every open over this state already (<c>st.Open[name]</c> records
    /// every successful one, kb/Work PB321), and since kb/Work PB740 two CLAUSE-LESS connectors may share one
    /// physical file — so "this SELECT wrote a SHARING or LOCK MODE clause" cannot gate a rule about what the
    /// medium holds. <see cref="PhysicalFileTable.State.ReleaseGeneration"/> is such a rule: §2023:14.9.30.4 GR21c
    /// selects <i>"the first existing record in the physical file"</i> regardless of any clause.</para></summary>
    internal PhysicalFileTable.State? Physical { get; private set; }

    /// <summary>The §2023:9.1.16 RECORD-LOCKING view of <see cref="Physical"/> — non-null only for a connector whose
    /// current OPEN can SET record locks: a LOCK MODE clause under a sharing mode other than NO OTHER
    /// (<c>FileRegistry.RecordLocksSetUnder</c>, §2023:12.4.5.9.4 GR1 and GR3). A SHARING clause alone, a SHARING or RETRY
    /// phrase on the OPEN and the NO OTHER mode confer none (kb/Work PB3372). It is
    /// what the release-ordinal mint a shared <c>OPEN EXTEND</c> numbers its appended records from reads
    /// (kb/Work PB739), and the gate is the record-locking one because the ordinal IS the lock identity:
    /// §2023:12.4.5.9.4 GR1b.2 leaves a clause-less connector's record locking to the implementor and this
    /// compiler's determination is <see cref="FileLockMode.None"/> (kb/Work PB740), so there is no identity to
    /// mint and no whole-file measurement to pay for.
    /// <para>⛔ ONE FACT, ONE FIELD, AND NOW ONE DERIVATION. Participation used to be a separate <c>bool</c>
    /// beside the registry's own posture map, which is two independently maintained answers to one question
    /// (kb/Work PB713 removed the second writer); it is a computed VIEW of <see cref="Physical"/> and the flag
    /// <see cref="AssociatePhysical"/> sets alongside it, so a connector that "participates" but holds no
    /// shared state still cannot be expressed.</para></summary>
    internal PhysicalFileTable.State? SharedPhysical => _locksRecords ? Physical : null;

    private bool _locksRecords;

    /// <summary>⛔ THE ONE WRITER OF BOTH FACTS ABOVE, so they cannot fall out of step: the registry calls it
    /// in exactly one place, immediately before the connector's OPEN body runs (the kb/Work PB713 ordering —
    /// <c>OpenCore</c> reads them, so assigning afterwards would open every stream on the PREVIOUS open's
    /// answer).</summary>
    /// <param name="physical">The physical file's shared state — every connector gets it.</param>
    /// <param name="lockOwner">The connector's registry name, which the physical file's record-lock table holds its locks under (<see cref="LockOwner"/>).</param>
    /// <param name="locksRecords">Whether this open's connector SETS record locks (<c>FileRegistry.RecordLocksSetUnder</c>: a LOCK MODE clause under a mode other than NO OTHER). A registered SHARING posture alone is NOT participation.</param>
    internal void AssociatePhysical(PhysicalFileTable.State physical, string lockOwner, bool locksRecords)
    {
        Physical = physical;
        LockOwner = lockOwner;
        _locksRecords = locksRecords;
    }

    /// <summary>⛔ THE NAME THE RUN UNIT'S RECORD-LOCK TABLE HOLDS THIS CONNECTOR'S LOCKS UNDER (<see cref="PhysicalFileTable"/>
    /// keys an owner by the connector's registry name): the connector does not know it from its own construction, and what a
    /// CLOSE under commit control keeps must be able to give its record locks back without the registry (kb/Work PB3578), so the
    /// registry hands it down with the physical file's state at every OPEN (<see cref="AssociatePhysical"/>).</summary>
    internal string LockOwner { get; private set; } = "";

    /// <summary>The ISO §2023:9.1.15 <b>file lock</b> this connector's own host handles carry — <i>"The successful
    /// opening of a file establishes a file lock for the applicable sharing rules, thereby preventing other run
    /// units from opening that file with incompatible sharing rules."</i> DERIVED, in one place, by
    /// <see cref="FileLockPosture.OfSharingMode"/> from the connector's arbitrated sharing mode; the registry
    /// assigns it immediately before the OPEN body runs and nothing re-assigns it while the connector is open
    /// (Table 19 admits a pair only when each side's posture already admits the other's access, kb/Work PB322).
    /// <para>⛔ IT REPLACED A BOOLEAN THAT ANSWERED THE WRONG QUESTION (kb/Work PB740). <c>SharedStreams</c> —
    /// "did this SELECT write a SHARING or LOCK MODE clause" — chose between <see cref="FileShare.ReadWrite"/>
    /// and <see cref="FileShare.Read"/>, and got §2023:9.1.15 backwards in both directions: <c>SHARING WITH NO
    /// OTHER</c>, which §2023:9.1.15 GR1) calls <i>exclusive access</i>, took the permissive arm (an external process
    /// appended to a file the program had declared exclusive, measured across processes), while two clause-less
    /// connectors Table 19 PERMITS to share one file took the restrictive one and the second OPEN answered '30'
    /// — a status no Table 19 row and no §2023:9.1.13.9 item produces.</para></summary>
    internal FileShare HostShare => _ownedWritesAdmitted
        ? FileLockPosture.WhenOwedWritesAreAdmitted(HostSharing)
        : FileLockPosture.OfSharingMode(HostSharing);

    /// <summary>Whether this OPEN is the SECOND attempt, made after the host's share mode refused the first although
    /// Table 19 admitted it, so the connector's handle takes <see cref="FileLockPosture.WhenOwedWritesAreAdmitted"/> instead
    /// of the sharing mode's own file lock (<see cref="Open"/>, kb/Work PB3482). Written only by the OPEN, before its body.</summary>
    private bool _ownedWritesAdmitted;

    /// <summary>The sharing mode this connector's current OPEN is arbitrated under (§2023:9.1.15: the OPEN's SHARING
    /// phrase, else the file control entry's clause, else the implementor default of the open mode) — the ONE
    /// fact both halves of the file lock derive from: the host share mode of the connector's own handle
    /// (<see cref="HostShare"/>) and the cross-run-unit region lock (<see cref="RunUnitFileLock"/>). The registry
    /// assigns it immediately before the OPEN body runs; outside a registry nothing has arbitrated, so it is the
    /// READ ONLY posture the .NET path constructors gave.</summary>
    internal FileSharing HostSharing { get; set; } = FileSharing.ReadOnly;

    /// <summary>The §2023:9.1.15 file lock this connector holds against other RUN UNITS while it is open — the part
    /// of the lock a host's <see cref="FileShare"/> cannot say (<see cref="RunUnitFileLock"/>, kb/Work PB833);
    /// null where the host cannot hold it and the share mode of the connector's own handle is all there is.</summary>
    private RunUnitFileLock? _runUnitLock;

    /// <summary>Establish the cross-run-unit file lock of the OPEN in <paramref name="mode"/>. Returns the
    /// failing I-O status — §2023:9.1.13.9 GR1's '61', <i>"that physical file is already open by another file
    /// connector in a manner that conflicts with this request"</i> — or null when the lock is held or the host
    /// cannot hold one.
    /// <para>⛔ OUTPUT ASKS A HOST WHOSE SHARE MODES ARE THE LOCK FIRST (<see cref="HostFile.ShareModesAreMandatory"/>).
    /// Table 19's OUTPUT rows are unsuccessful against every column (§2023:9.1.13.9 GR1e), but an OUTPUT open
    /// <i>creates</i> the file — it truncates what is there — and a host share mode only refuses an open whose ACCESS
    /// it excludes, so a handle that admits a writer admits the truncation: measured on Windows, an <c>OPEN
    /// OUTPUT</c> in a second run unit answered '00' against a file the first held open <c>SHARING WITH ALL
    /// OTHER</c>, and emptied it. A <see cref="FileShare.None"/> request (<see cref="HostFile.IsHeldByAnother"/>)
    /// is refused by every outstanding handle there is, which is exactly the OUTPUT rows' meaning, and it is made
    /// BEFORE anything is created (§2023:14.9.27.4 GR25, <i>"If the execution of the OPEN statement is unsuccessful, the
    /// file is not affected"</i>). Every host also has the column lock (<see cref="RunUnitFileLock"/>, Windows too since
    /// kb/Work PB3482), which refuses an OUTPUT like every other cell of the table; a host without mandatory share modes
    /// has only it, and asks a REGULAR file only — the probe is a read open, which on a FIFO waits for a writer that is
    /// this program's own next statement.</para></summary>
    /// <param name="mode">The open mode being established.</param>
    /// <param name="existedBeforeBody">True before <see cref="OpenCore"/> on a file that is present; false after
    /// the body created it, when the connector's own handle would make the OUTPUT question answer yes.</param>
    private string? TakeRunUnitFileLock(FileOpenMode mode, bool existedBeforeBody)
    {
        // §2023:9.1.15's file lock belongs to the file sharing facility, which COBOL-85 does not have (A.4.1: the facility's
        // rules and I-O status values are optional with it): no lock, no column, no '61' (kb/Work PB670).
        if (!SharingFacilityInEffect) return null;
        if (existedBeforeBody && mode == FileOpenMode.Output && HostFile.ShareModesAreMandatory && HeldByAnotherHandle())
            return FileStatusCode.FileSharingConflict;
        // ⛔ A KEPT HANDLE THAT EXCLUDES EVERY OTHER OPEN (a CLOSE under SHARING WITH NO OTHER, KeptHandleExcludesEveryOpen)
        // is Table 19's NO OTHER column itself: no other run unit can hold the file beside it, and the column holder of a
        // host whose holder is a handle of its own (HandleColumnLockHost, kb/Work PB3482) would be refused by it, '61' for the
        // connector's own re-OPEN. The lock is taken after the body, through the handle that replaced the kept one.
        if (existedBeforeBody && HostFile.ShareModesAreMandatory && KeptHandleExcludesEveryOpen) return null;
        // ⛔ A FILE LOCK THE CLOSE KEPT (KeepRunUnitFileLock) is REPLACED by this OPEN's, never given back first: the kept
        // column refuses this OPEN's as another holder's, and releasing it to get out of its way left the file unlocked for
        // an instant, and again when the OPEN was unsuccessful (kb/Work PB3483). A refusal leaves it exactly as the CLOSE left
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
        return RunUnitFileLock.Take(HostPath, HostSharing, mode, out _runUnitLock, owesWrites) == RunUnitFileLock.Outcome.Refused
            ? FileStatusCode.FileSharingConflict
            : null;
    }

    /// <summary>Whether <see cref="_runUnitLock"/> is the lock the CLOSE kept, amended by this OPEN
    /// (<see cref="TakeRunUnitFileLock"/>).</summary>
    private bool _runUnitLockWasKept;

    /// <summary>⛔ THE RUN UNIT'S ROLLBACK REMOVED THE FILE A CREATION SINCE THE LAST COMMIT MADE, AND THIS CONNECTOR STAYED OPEN
    /// (§2023:14.9.36.4 GR3, <i>"restored to the state they were in at the execution of the last COMMIT statement or the start of the
    /// run unit"</i>, a state with no file; DESIGN-runtime-library.md 2.2.2.14; kb/Work PB3492, review finding R1-2): ONE state for every
    /// organization under commit control (kb/Work PB6525). The connector keeps its open mode on no file; its next WRITE creates the
    /// file again, as its OPEN did, beginning a new transaction with no file at its start (the organization's
    /// <c>CreateTheFileAgain</c>), and what a READ, START, REWRITE or DELETE meets meanwhile is the organization's: an absent
    /// OPTIONAL file's AT END, invalid key and '43'. Set by <see cref="NoteFileRemovedByRollback"/>; cleared by the organization's
    /// OPEN, CLOSE and successful re-creation.</summary>
    private protected bool FileRemovedByRollback { get; set; }

    /// <summary>⛔ THE OPEN CONNECTOR'S FILE LOCK WHILE ITS FILE IS NOT THERE (DESIGN-runtime-library.md 2.2.2.14; kb/Work PB3492, review
    /// finding R1-2): the ROLLBACK is about to remove the file under this connector (<see cref="FileRemovedByRollback"/>), so the column
    /// the OPEN published is given back for the removal (<see cref="RunUnitFileLock.Suspend"/>: on a host that publishes it through a
    /// handle on the file, that handle refuses the removal), and published again when the connector's next WRITE creates the file
    /// again (<see cref="ResumeRunUnitFileLock"/>).</summary>
    private protected void NoteFileRemovedByRollback()
    {
        FileRemovedByRollback = true;
        _runUnitLock?.Suspend();
    }

    /// <summary>Publish again the column <see cref="NoteFileRemovedByRollback"/> gave back, the file being there again; false when the
    /// host cannot.</summary>
    private protected bool ResumeRunUnitFileLock() => _runUnitLock?.Resume() ?? true;

    /// <summary>The unsuccessful OPEN gives its file lock back (§2023:9.1.15: only a SUCCESSFUL opening establishes one) — or, when
    /// it is the kept lock this OPEN amended, returns it to the organization's kept state as the CLOSE left it
    /// (<see cref="TryRestoreKeptFileLock"/>).</summary>
    private void ReleaseRunUnitFileLock()
    {
        var (held, wasKept) = (_runUnitLock, _runUnitLockWasKept);
        (_runUnitLock, _runUnitLockWasKept) = (null, false);
        if (held is null) return;
        if (!wasKept || !TryRestoreKeptFileLock(held)) held.Dispose();
    }

    /// <summary>The cross-run-unit file lock handed to the organization by a CLOSE that KEEPS it (§2023:14.9.7.4 GR4: <i>"For
    /// files specified in active APPLY COMMIT clauses that have been closed and not reopened prior to the COMMIT statement,
    /// the file locks are released."</i> — so until that COMMIT they are not): the connector no longer holds it, so the
    /// CLOSE's own release passes it by, and the organization gives it back at the COMMIT or ROLLBACK.</summary>
    private protected RunUnitFileLock? KeepRunUnitFileLock()
    {
        var kept = _runUnitLock;
        _runUnitLock = null;
        KeptOpenColumn = Table19.Column(HostSharing, Mode);
        return kept;
    }

    /// <summary>The Table 19 column of the OPEN whose state the last CLOSE under commit control kept
    /// (<see cref="KeepRunUnitFileLock"/>): what the kept state holds the file in where the host publishes no file lock of its own
    /// (a NO OTHER handle's share mode is its lock, <see cref="TakeRunUnitFileLock"/>).</summary>
    private protected ExistingSharingColumn? KeptOpenColumn { get; private set; }

    /// <summary>Is the (present) physical file held open by a handle that is not THIS connector's own
    /// (<see cref="HostFile.IsHeldByAnother"/>)? A handle the connector's CLOSE kept (<see cref="HoldsKeptHandle"/>) is its
    /// own: §2023:9.1.13.9 GR1e speaks of <i>"another file connector"</i>, so a re-OPEN OUTPUT is not refused by it (kb/Work PB3483).
    /// <para>⛔ ONE RULE FOR EVERY ORGANIZATION THAT KEEPS A HANDLE (kb/Work PB6525): the kept handle's own share mode refuses the probe,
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
    /// column lock. ⛔ A KEPT FILE LOCK THAT IS ITSELF A HANDLE ON THE FILE (the Windows column holder,
    /// <see cref="HandleColumnLockHost"/>, kb/Work PB3482) is the connector's own too, and it stays held through the
    /// question (<see cref="RunUnitFileLock.Amend"/> replaces it after the probe, with no instant in which the file is
    /// unlocked, kb/Work PB3483), so the probe is the one that admits it (<see cref="HostFile.IsWrittenOrExcludedByAnother"/>);
    /// every other run unit's connector is refused by the OUTPUT row's columns, which refuse every column.</summary>
    private protected bool ProbeHeldByAnother() => KeptFileLock is { HoldsAHandle: true }
        ? HostFile.IsWrittenOrExcludedByAnother(HostPath)
        : HostFile.IsHeldByAnother(HostPath);

    /// <summary>The file lock this connector's CLOSE kept (<see cref="KeepRunUnitFileLock"/>) and its re-OPEN has not yet
    /// replaced, or null. It ends when the connector is REOPENED (§2023:14.9.7.4 GR4, <i>"closed and not reopened"</i>): the OPEN
    /// replaces it by its own (<see cref="TakeRunUnitFileLock"/>), which the kept one would otherwise refuse as another
    /// holder's.</summary>
    private RunUnitFileLock? KeptFileLock => KeptFileLockSlot?.Lock;

    /// <summary>⛔ THE ONE SLOT THE ORGANIZATION KEEPS ITS CLOSE'S FILE LOCK IN (kb/Work PB6529), while it keeps state from a CLOSE
    /// under commit control, else null: every organization's kept file lock lives through the same protocol
    /// (<see cref="IO.KeptFileLockSlot"/>), and only where the slot lives is the organization's.</summary>
    private protected virtual KeptFileLockSlot? KeptFileLockSlot => null;

    /// <summary>⛔ WHAT THIS CLOSED CONNECTOR'S CLOSE UNDER COMMIT CONTROL KEPT, AS TABLE 19 SEES IT (§2023:14.9.7.4 GR4: its file lock
    /// stands until the COMMIT or ROLLBACK): whether it still holds the file against another opener (a kept handle, or a
    /// published kept file lock), and the column it holds it in — the kept file lock's, or, the host publishing none, the column
    /// of the OPEN whose handle it kept. The registry reads them to tell a sharing conflict of the run unit's own from another
    /// run unit's (<c>FileRegistry.RunUnitHoldsAgainst</c>).</summary>
    internal bool KeepsTheFile => HoldsKeptHandle || KeptFileLock?.Column is not null;

    /// <inheritdoc cref="KeepsTheFile"/>
    internal ExistingSharingColumn? KeptColumn => KeptFileLock?.Column ?? (HoldsKeptHandle ? KeptOpenColumn : null);

    /// <summary>Whether this (closed) connector still holds a kept handle (<see cref="HoldsKeptHandle"/>) whose share mode
    /// refuses every other open of the file (<see cref="FileShare.None"/>: a CLOSE under SHARING WITH NO OTHER), so that no
    /// other run unit can hold the file while it stands (<see cref="TakeRunUnitFileLock"/>).</summary>
    private bool KeptHandleExcludesEveryOpen => KeptHandleShare is { } share && !FileLockPosture.AdmitsAnotherRunUnit(share);

    /// <summary>⛔ DOES THE HANDLE THIS OPEN IN <paramref name="mode"/> HOLDS STAND OPEN FOR WRITING THOUGH THE MODE IS INPUT
    /// (kb/Work PB3499)? That is an INPUT opener that still owes its transaction's writes (2.2.1.10 in
    /// docs/rearchitecture/DESIGN-runtime-library.md): the one connector Table 19 admits beside a READ ONLY request while a
    /// share mode cannot (<see cref="FileLockPosture.WhenOwedWritesAreAdmitted"/>). It is published with the connector's column
    /// (<see cref="RunUnitFileLock.Take(string, FileSharing, FileOpenMode, out RunUnitFileLock?, bool)"/>,
    /// <see cref="RunUnitFileLock.Amend"/>), so another run unit's second attempt yields to this handle and to no other writer
    /// (<see cref="RunUnitFileLock.AnotherOwesWrites"/>). The column is taken BEFORE the body, so a lock a kept column is
    /// replaced by is published with the fact at once, never an instant after (the handle a CLOSE under commit control kept is
    /// already open for writing): <see cref="WillTakeWritableHandle"/> says what the body will take, and after the body
    /// <see cref="FileLock"/> says what it took.</summary>
    private bool OwesWrites(FileOpenMode mode, bool existedBeforeBody) =>
        mode is FileOpenMode.Input && (existedBeforeBody ? WillTakeWritableHandle(mode) : FileLock is { CanWrite: true });

    /// <summary>Will the OPEN body of this organization take a handle open for writing in <paramref name="mode"/>, when it
    /// takes the access its own mode implies (<see cref="HostAccess"/>) except for what a CLOSE under commit control kept
    /// (<see cref="OwesWrites"/>)? Only a keyed connector keeps a handle (kb/Work PB3337); false for every other.</summary>
    private protected virtual bool WillTakeWritableHandle(FileOpenMode mode) => false;

    /// <summary>The OPEN replaced <see cref="KeptFileLock"/> by its own: the connector holds that lock now, and the
    /// organization's kept state no longer does.
    /// <para>⛔ THE KEPT COLUMN LOCK IS NEVER FREE WHILE ITS OWNER LIVES: the re-OPEN's own column REPLACES it on the same
    /// hold (<see cref="RunUnitFileLock.Amend"/>, which publishes the new column before it gives the old one back), and an
    /// unsuccessful OPEN puts the old one back (<see cref="TryRestoreKeptFileLock"/>), so no other run unit's OPEN against the
    /// kept column is admitted in an instant between (kb/Work PB3483).</para></summary>
    private void TakeKeptFileLockOver() => KeptFileLockSlot!.TakeOver();

    /// <summary>The OPEN that replaced a kept file lock (<see cref="TakeKeptFileLockOver"/>) was UNSUCCESSFUL: the
    /// organization puts the lock back on the column the CLOSE kept (<see cref="RunUnitFileLock.Revert"/>) and into its kept
    /// state, because an unsuccessful OPEN leaves the file as it was (§2023:14.9.27.4 GR25, <i>"If the execution of the OPEN
    /// statement is unsuccessful, the file is not affected"</i>) and the file stays closed and not reopened until the COMMIT
    /// (§2023:14.9.7.4 GR4). False when it keeps nothing any more — an OPEN OUTPUT whose creation LANDED ended the kept state; one
    /// that was refused leaves it in place (kb/Work PB3493) — or the host will not publish the column again; the caller then
    /// ends the lock.</summary>
    private bool TryRestoreKeptFileLock(RunUnitFileLock held) => KeptFileLockSlot is { } slot && slot.TryRestore(held);

    /// <summary>⛔ WHETHER THIS CONNECTOR'S CLOSE KEEPS ITS RECORD LOCKS (and its file lock): §2023:14.9.6.4 GR9, <i>"Except when the
    /// file is specified in an APPLY COMMIT clause, the file lock and any record locks associated with the file connector
    /// referenced by file-name-1 are released by the execution of the CLOSE statement"</i>; §2023:9.1.16 releases a
    /// commit-controlled file's only at a COMMIT or a ROLLBACK. Asked by the registry's CLOSE (<c>SharedClose</c>) before the
    /// connector's own close runs, and by the connector's close itself (<c>KeyedConnector.CloseCore</c>), so the lock release
    /// and the handle that carries the locks are one decision. False for a connector no APPLY COMMIT clause names.</summary>
    internal virtual bool CloseKeepsLocks => false;

    /// <summary>Whether this (closed) connector still holds the host handle its CLOSE under commit control kept, the
    /// §2023:9.1.15 file lock until the COMMIT (kb/Work PB3337, PB3340).</summary>
    private protected bool HoldsKeptHandle => KeptHandleShare is not null;

    /// <summary>⛔ THE SHARE MODE OF THE HOST HANDLE THIS (closed) CONNECTOR'S CLOSE UNDER COMMIT CONTROL KEPT, or null while it holds
    /// none: the ONE fact each organization states about its kept handle (kb/Work PB6525), from which every question the OPEN asks
    /// of it is answered here (<see cref="HoldsKeptHandle"/>, <see cref="KeptHandleExcludesEveryOpen"/>). A handle the OPEN in
    /// progress adopted as its own is still the kept one until the OPEN ends.</summary>
    private protected virtual FileShare? KeptHandleShare => null;

    /// <summary>⛔ THE ORGANIZATION'S GIVE-BACK OF WHAT ITS CLOSE UNDER COMMIT CONTROL KEPT, built but not yet given
    /// (<see cref="KeptHandleGiveBack"/>, kb/Work PB6525): the kept handle as it stands now and the slot of the kept file lock. Null when
    /// the connector keeps nothing a give-back reaches. The two questions that give the handle back are asked here, for every
    /// organization (<see cref="HeldByAnotherHandle"/>, <see cref="GiveBackForRemoval"/>).</summary>
    private protected virtual KeptHandleGiveBack? KeptGiveBack() => null;

    /// <summary>The OPEN has probed <see cref="HostPath"/> and found it <paramref name="presence"/> Present or Absent
    /// (<see cref="OpenOnce"/>, before the file lock and the organization's body): what this connector's CLOSE under commit control
    /// kept, if it was kept on another physical file than the one the path names now — the kept one removed or renamed away
    /// outside the run unit, and another made at the path or none (kb/Work PB3533) — is handed to the registry, which keeps it
    /// for the COMMIT, the ROLLBACK and the run unit's end as it keeps the state of a connector associated with another file
    /// (kb/Work PB3576). A keyed connector's kept state carries its transaction (kb/Work PB3337); a sequential one's kept handle
    /// carries none, its journal being the registry's (kb/Work PB3340), so it is given back.</summary>
    private protected virtual void RetireWhatWasKeptOfAnotherFile(FilePresence presence) { }

    /// <summary>The ACCESS this connector's own long-lived host handle takes of the physical file in
    /// <paramref name="mode"/> — what a SIBLING connector's §2023:9.1.15 file lock has to admit for this connector to
    /// open at all (FileLockPostureDriftTests measures that every Table-19-admitted pair does).
    /// <para>The default is the open mode's floor (<see cref="FileLockPosture.AccessOf"/>): INPUT reads, OUTPUT
    /// and EXTEND write, I-O does both. ⛔ AN ORGANIZATION THAT NEEDS MORE OF THE PHYSICAL FILE THAN ITS OPEN
    /// MODE IMPLIES SAYS SO HERE (kb/Work PB771), because the host cannot guess it: a format that is
    /// rewritten WHOLE — the keyed organizations' framed store — must read the existing records in every
    /// writable mode before it can write them back, so its EXTEND handle asks for
    /// <see cref="FileAccess.ReadWrite"/>. A handle opened with the mode-derived guess would admit only the
    /// write and the host would refuse the read, which is kb/Work PB713's '30' arriving by another route.</para>
    /// <para>⛔ IT IS STATED, NOT ASSUMED, OF THE HANDLE ITSELF (kb/Work PB2758): every organization opens its
    /// long-lived handle with this value and spells no access of its own (the one narrowing is the sequential
    /// OUTPUT writer's, to the mode's floor, when the host refuses the read half; kb/Work PB2848), and
    /// <c>FileLockPostureDriftTests.EveryOrganisationsLiveHandleTakesItsHostAccess</c> reads the access the host
    /// granted off <see cref="FileLock"/> for every (organization × open mode × posture), so a handle spelled with
    /// its own access fails there even while the value here stays inside the band.</para>
    /// </summary>
    internal virtual FileAccess HostAccess(FileOpenMode mode) => FileLockPosture.AccessOf(mode);

    /// <summary>The host stream that IS this connector's §2023:9.1.15 file lock while it is open — the long-lived handle
    /// carrying <see cref="HostShare"/> and opened with <see cref="HostAccess"/>, through which the connector's
    /// records travel and its §2023:9.1.16 record locks are published (<see cref="RecordLocks"/>). Null while no handle is
    /// held: before the OPEN body takes one, after the CLOSE (§2023:9.1.15, <i>"The file lock is removed by an explicit or
    /// implicit CLOSE statement executed for that file connector"</i>), and for an arm with no physical file to hold
    /// (an absent OPTIONAL file opened INPUT).
    /// <para>Its <see cref="FileStream.CanRead"/>/<see cref="FileStream.CanWrite"/> are what the host GRANTED, the one
    /// answer to what the handle takes: the region-lock endpoint's writability is read off it, never re-derived from
    /// the open mode (kb/Work PB2758). Abstract, so a new organization states its handle rather than inheriting a
    /// null that would leave the drift measurement nothing to measure.</para></summary>
    internal abstract FileStream? FileLock { get; }


    /// <summary>Release whatever host handle this connector's <see cref="OpenCore"/> took before the OPEN turned
    /// out to be UNSUCCESSFUL — §2023:9.1.15 establishes a file lock on <i>"The SUCCESSFUL opening of a file"</i> and
    /// §2023:14.9.27.4 GR25 leaves an unsuccessful one with <i>"the file … not affected"</i>, so an unsuccessful OPEN
    /// shall leave no handle behind at all.
    /// <para>⛔ THE CLOSE CANNOT DO IT, which is why this hook exists rather than a comment asking each
    /// organization to be careful: <see cref="Close"/> answers '42' and never reaches <see cref="CloseCore"/>
    /// for a connector that is not open (§2023:9.1.13.7 GR2), so a handle taken by a body that then failed or
    /// threw would be held until the process ended — a file lock against other run units that no COBOL
    /// statement could remove. The base does nothing because a connector that takes no handle has nothing to
    /// release; every organization that takes one overrides it, and the override is the same code its
    /// <see cref="CloseCore"/> already runs.</para></summary>
    protected virtual void AbandonOpen() { }

    /// <summary>Freeze the collating sequences this connector's keys are ordered by, for the OPEN about to run and the
    /// file it opens (ISO §2023:12.4.5.7.4 GR1: <i>"Each collating sequence is a fixed file attribute"</i>). Called first in
    /// <see cref="Open"/>, before §2023:14.9.27.4 GR10 compares the declared attributes with the file's, so the comparison,
    /// the attributes a creating OPEN records and every key comparison while the file is open use ONE sequence: a SET
    /// LOCALE issued while the file is open cannot reorder it. The base does nothing: only an indexed file has keys
    /// ordered by a collating sequence.</summary>
    private protected virtual void FreezeOpenSequences() { }

    /// <summary>True while the connector is in an open mode (ISO §2023:9.1.4): set by a success-family OPEN, cleared
    /// by ANY completed CLOSE (§2023:14.9.6.4 GR8 — and an unsuccessful close does not keep the open mode either).
    /// ⛔ ONE bit with ONE job (kb/Work PB140): the FPI's "optional file not present" state lives on
    /// <see cref="OptionalAbsent"/> and is NOT part of openness — folding it in forced every CloseCore to
    /// mutate the file position indicator §2023:14.9.6.4 GR6 says a CLOSE leaves unchanged.</summary>
    public bool IsOpen => _openMode;
    private bool _openMode;

    /// <summary>The current open mode (meaningful while <see cref="ModeKnown"/>).</summary>
    protected FileOpenMode Mode;

    /// <summary>True while the file is open; cleared by <see cref="Close"/> whatever its outcome (§2023:14.9.6.4 GR8, and
    /// docs/CONFORMANCE.md DOC-A.1-105 for a failed CLOSE — the file is then in no mode). A FAILED OPEN never sets it. The mode an
    /// OPEN is attempted in, and the mode a CLOSE was issued against, are the executing statement's own
    /// <see cref="_statementMode"/>: kb/Work PB5200 (OPEN) and PB5261 (CLOSE).</summary>
    protected bool ModeKnown;

    /// <summary>⛔ THE MODE THE OPEN OR CLOSE STATEMENT NOW EXECUTING IS SCOPED TO (§1985:VII.4.6.4 GR5 b)–e), §2023:14.9.49.4 GR6
    /// b)–e): a USE ON INPUT / OUTPUT / I-O / EXTEND procedure is applicable to a file open in that mode "or in the process of being
    /// opened" in it). For an OPEN it is the mode attempted (<see cref="BeginOpen"/>), for a CLOSE the mode the file was open in
    /// when the statement began (<see cref="BeginClose"/>). It is a property of the STATEMENT'S EXECUTION, held apart from the
    /// file's open mode: set before the statement does anything (so an OPEN refused for '41' or '38', and a CLOSE that answers '30',
    /// have it too), kept through the statement's own USE procedure and cleared when the statement ends
    /// (<see cref="EndModeScope"/>), so no later statement finds a mode a failed OPEN or CLOSE left behind.</summary>
    private FileOpenMode? _statementMode;

    /// <summary>The OPEN statement begins: the mode it attempts is the file's statement mode until <see cref="EndModeScope"/>.</summary>
    internal void BeginOpen(FileOpenMode mode) => _statementMode = mode;

    /// <summary>The CLOSE statement begins: the mode the file is open in (none, for a CLOSE of a file that is not open, which
    /// answers '42') is the statement mode until <see cref="EndModeScope"/>.</summary>
    internal void BeginClose() => _statementMode = ModeKnown ? Mode : null;

    /// <summary>The OPEN or CLOSE statement ends, with its USE procedure (if any) run: the file has no statement mode.</summary>
    internal void EndModeScope() => _statementMode = null;

    /// <summary>The open-mode view for USE-declarative mode scoping (§2023:14.9.49.4 GR6 b)–e)): <c>(int)</c> of the mode an
    /// OPEN or CLOSE now executing is scoped to, else of the mode the file is open in; −1 when the file is in neither (before any
    /// OPEN, after a failed OPEN's or any CLOSE's statement has ended).</summary>
    public int OpenModeView => _statementMode is { } scoped ? (int)scoped : ModeKnown ? (int)Mode : -1;

    /// <summary>The mode the file IS open in, as an ordinal for USE-declarative mode scoping, −1 when it is not open: the second
    /// view of the open-mode tier. A file "open in the output mode" (§1985:XIII.4.8.4 GR5b, §2023:14.9.49.4 GR6c) is in the
    /// mode of the USE ON OUTPUT procedure even while an OPEN attempts another mode and fails '41' (§2023:14.9.27.4 GR2), so the
    /// tier consults this view when the attempted mode (<see cref="OpenModeView"/>) selects no declarative (kb/Work PB5825).</summary>
    public int OpenedModeView => _openMode ? (int)Mode : -1;

    /// <summary>The mode a USE open-mode switch selects on: the mode the file IS open in (<see cref="OpenedModeView"/>) when the
    /// unit declares a procedure for it, else the statement-scoped mode (<see cref="OpenModeView"/>: the mode an OPEN attempts).
    /// <paramref name="declaredModes"/> is a bit mask of the mode ordinals the unit has a procedure for. The two differ only for an
    /// OPEN that fails '41' on a file open in another mode, which meets both sentences of §1985:XIII.4.8.4 GR5b and GR5c ("for any
    /// file open in the output mode or in the process of being opened in the output mode"; §2023:14.9.49.4 GR6 the same). When
    /// only one of the two modes has a procedure it runs (kb/Work PB5825). When both have one the text names no order, and
    /// CLAUDE.md rule 1's order gives GnuCOBOL's: the procedure of the mode the file is open in (its <c>cob_open</c> answers 41
    /// before it records the attempted mode the error handler selects on; kb/Work PB5878, docs/conformance/3/D-USE-OPEN-MODE-BOTH.md).</summary>
    public int UseModeView(int declaredModes)
    {
        int opened = OpenedModeView;
        return opened >= 0 && (declaredModes >> opened & 1) != 0 ? opened : OpenModeView;
    }

    /// <summary>The open mode while the connector IS OPEN (ISO §2023:9.1.4), null otherwise.
    /// ⛔ DELIBERATELY NOT <see cref="OpenModeView"/>: that view also answers with the mode an OPEN now
    /// executing is ATTEMPTING (§2023:14.9.49.4 GR6b's "in the process of being opened"), which is what USE-declarative mode
    /// scoping needs and is WRONG for any rule that asks whether the connector IS OPEN in a given mode.
    /// §2023:14.9.21.4 GR3 is such a rule -- "the INITIATE statement may be executed only if the corresponding
    /// file connector is open in the extend mode or the output mode" -- and during an UNSUCCESSFUL OPEN OUTPUT's own
    /// USE procedure the GR6b view answers "output", which would let an INITIATE proceed into a connector that is not open.</summary>
    public FileOpenMode? OpenModeIfOpen => _openMode ? Mode : null;

    /// <summary>OPEN INPUT/I-O of an absent OPTIONAL file: the connector is open but no physical store exists
    /// (positioned at EOF / "not present", ISO §2023:14.9.27.4 GR13; §2023:9.1.13.2 GR5).</summary>
    protected bool OptionalAbsent;

    // Read-position state (ISO §2023:14.9.30.4 GR21 / §2023:14.9.35.4 GR5): a sequential READ after an unsuccessful READ with
    // no reposition is itself unsuccessful ('46'); a sequential-access REWRITE/DELETE requires the immediately-
    // previous op be a successful READ (else '43'). The '43' gate drops in the Status SETTER (every outcome is
    // an operation; the READ terminals re-arm it after assigning) — kb/Work PB140's chokepoint. The '46' poison
    // is NOT setter-managed: only a reposition (OPEN / START / a successful READ) clears it — a successful
    // intervening WRITE establishes no next record, so it must survive other verbs' status assignments.

    /// <summary>True after an unsuccessful READ/START with no reposition since — the next sequential READ is '46'.</summary>
    protected bool LastReadUnsuccessful;

    /// <summary>True when the immediately-previous operation was a successful READ (the '43' gate).</summary>
    protected bool PrevOpWasSuccessfulRead;

    /// <summary>A successful READ's terminal: assign the status (the setter drops the '43' gate like every
    /// other outcome) and then RE-ARM it — the ONE place a read outcome may do so (§2023:9.1.13.7 GR3). A successful
    /// READ is also a reposition, so the '46' poison clears (§2023:14.9.30.4 GR21).</summary>
    protected string ReadSucceeded(string status)
    {
        Status = status;
        PrevOpWasSuccessfulRead = true;
        LastReadUnsuccessful = false;
        return RecordProcessed(status);
    }

    /// <summary>The file position indicator's "optional file not present" state (ISO §2023:9.1.13.2 GR5 /
    /// §2023:14.9.6.4 GR6) — exposed for the registry's REEL/UNIT surface, which must perform NO unit processing
    /// for an absent optional file.</summary>
    internal bool OptionalNotPresent => OptionalAbsent;

    // ── READ preconditions (ISO §2023:14.9.30.4) ─────────────────────────────────────────────────────────────────
    //
    // ⛔ ONE COPY OF EACH READ PRECONDITION, FOR ALL FIVE READ ENTRIES (kb/Work PB336). The open-mode guard,
    // the '46' poison and the absent-OPTIONAL arm are ALL-FORMATS rules of the READ statement, so they belong
    // to the connector base and not to each organization. Written out per connector they were three copies of
    // one rule (SequentialConnector.Read · RelativeConnector.ReadSequential · IndexedConnector.ReadSequential),
    // and all three carried the SAME ordering defect: the absent-OPTIONAL arm was tested BEFORE GR21's '46',
    // so every sequential READ after the first on an absent optional file re-reported '10' — although the arm
    // itself had already armed the '46' the next READ owed. Order here is the rules' own order.
    //
    // ⛔ AND EVERY UNSUCCESSFUL READ OR START ENDS IN ONE TERMINAL, Unsuccessful (kb/Work PB359). §2023:14.9.30.4 GR18
    // — "Unless otherwise specified, at the completion of any unsuccessful execution of a READ statement, … the
    // file position indicator is set to indicate that no valid record position has been established" — and its
    // START twin §2023:14.9.41.4 GR7 are unconditional on the KIND of failure, and the keyed connectors' FPI is a key
    // value plus a validity bit that only the InvalidateFilePosition virtual clears. Exits that wrote the base
    // flag by hand, or returned their status with nothing (`return Status = notOpen;`), kept the rule only by an
    // argument about OpenCore's current shape. So the guards below are PURE — they answer a status and change
    // nothing — and a READ or START entry never assigns Status itself: its failing exits return through
    // Unsuccessful, its successful ones through ReadSucceeded or the START epilogue.
    // FilePositionInvalidationDriftTests keeps every READ and START entry free of a direct Status assignment.

    /// <summary>⛔ THE ONE TERMINAL OF AN UNSUCCESSFUL READ OR START — the twin of <see cref="ReadSucceeded"/>
    /// (kb/Work PB359). ISO §2023:14.9.30.4 GR18 (READ) and §2023:14.9.41.4 GR7 (START) set the file position indicator to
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
    /// <see cref="Status"/> (kb/Work PB359).</summary>
    protected string StartPositioned()
    {
        LastReadUnsuccessful = false;
        return Status = FileStatusCode.Success;
    }

    /// <summary>The open-mode precondition every READ shares (ISO §2023:14.9.30.4 GR2: "The open mode of the file
    /// connector referenced by file-name-1 shall be input or I-O. If it is any other value, the execution of the
    /// READ statement is unsuccessful and the I-O status value for file-name-1 is set to '47'."; §2023:9.1.13.7 item
    /// 7). Returns the failing status, or <see langword="null"/> when the READ may proceed. PURE: a READ entry
    /// returns the failing status through <see cref="Unsuccessful"/>, which applies §2023:14.9.30.4 GR18.</summary>
    protected string? ReadOpenModeGuard() =>
        PermanentErrorReplay()   // §2023:9.1.13.1 — a permanent error in effect answers first (kb/Work PB1541)
        ?? (!IsOpen || Mode is FileOpenMode.Output or FileOpenMode.Extend ? FileStatusCode.ReadNotOpenForInput : null);

    /// <summary>The preconditions of a SEQUENTIAL READ, in the standard's own order: GR2's open mode ('47');
    /// then ISO §2023:14.9.30.4 GR21's first sentence — "For a sequential READ statement, if the previous READ or
    /// START statement for the file connector was unsuccessful, then the READ statement is unsuccessful and the
    /// I-O status is set to '46'" (§2023:9.1.13.7 GR6) — then the absent-OPTIONAL arm, which §2023:9.1.13.4 item 1 c)
    /// scopes to "a sequential READ statement … attempted FOR THE FIRST TIME on a file described as optional and
    /// the physical file is not present" ('10'). GR21 shall be tested FIRST: it is what makes '10' first-time-
    /// only, because the '10' arm is itself an unsuccessful READ and arms the poison for its successor.
    /// Returns the failing status, or <see langword="null"/> when the READ may proceed. PURE: every failing arm
    /// is an unsuccessful READ, and the READ entry returns it through <see cref="Unsuccessful"/>, which applies
    /// §2023:14.9.30.4 GR18.</summary>
    protected string? SequentialReadGuard()
    {
        if (ReadOpenModeGuard() is { } notOpen) return notOpen;                     // '47' GR2
        if (LastReadUnsuccessful) return FileStatusCode.NoValidNextRecord;          // '46' GR21 / §2023:9.1.13.7 6
        // This READ is itself unsuccessful, so its GR18 invalidation (Unsuccessful) arms GR21 for its successor —
        // that is what makes '10' first-time-only, and why the two arms shall be written in this order.
        if (OptionalAbsent) return FileStatusCode.AtEnd;                            // '10' §2023:9.1.13.4 1 c)
        return null;
    }

    /// <summary>Whether a sequential READ executed now would pass <see cref="SequentialReadGuard"/> and reach the
    /// physical-retrieval stage. It is what a <see cref="PeekSequentialRecordId"/> shall consult, so that a
    /// mode/position failure keeps its own status ('47'/'46'/'10') instead of being pre-empted by a '51' the
    /// governed read would otherwise report for a record the failing READ was never going to touch. Each
    /// organization ANDs its own remaining precondition (a live stream; a valid file position indicator).</summary>
    protected bool SequentialReadReachesRetrieval => SequentialReadGuard() is null;

    // ── The pre-read record identity (ISO §2023:14.9.30.4 GR9/GR10 a)) ───────────────────────────────────────────
    //
    // ⛔ EVERY ORGANIZATION CAN NAME THE RECORD ITS NEXT READ WOULD MAKE AVAILABLE, BEFORE THE READ COMMITS
    // (kb/Work PB338). GR9's record-operation-conflict check is asked of "the record identified for access",
    // and GR10 a) — "The file position indicator is unchanged" — can only hold if that check runs BEFORE the
    // position moves. §2023:14.9.30.4 GR13a says the same thing from the other side: the I-O status is updated
    // "and, IF the record operation conflict condition did not occur, the file position indicator is set."
    // These two virtuals are how the registry asks each organization, so the governed read's ordering is
    // structural instead of a per-arm convention. Both answer "" for "no record is identified", which is
    // every case where the read would fail before it could touch one; the governed entry then skips the
    // conflict check and lets the physical step report its own status.

    /// <summary>The lock identity (§2023:9.1.16) of the record a FORMAT-1 sequential READ in this direction would
    /// make available — computed by running the organization's own §2023:14.9.30.4 GR21 selection WITHOUT committing
    /// the file position indicator. "" when no record is identified.</summary>
    public virtual string PeekSequentialRecordId(bool previous) { _ = previous; return ""; }

    /// <summary>The lock identity (§2023:9.1.16) of the record a FORMAT-2 random READ would make available —
    /// §2023:14.9.30.4 GR29's relative record number, or GR32's first record matching the key of reference —
    /// computed WITHOUT establishing the key of reference (GR10 d): <i>"The key of reference for indexed files
    /// is unchanged"</i>. "" when no such record exists, which is the invalid-key condition and carries no lock.
    /// <paramref name="recordImage"/> supplies the key slice for an indexed read (GR32);
    /// <paramref name="recordExtents"/> is that record area's EXTENT TABLE when it is a variable-length group
    /// (determination D-FRA (v); kb/Work PB1053) — what locates a key its variable-length members precede.</summary>
    public virtual string PeekRandomReadRecordId(int keyIndex, string recordImage, RecordExtents? recordExtents)
    { _ = keyIndex; _ = recordImage; _ = recordExtents; return ""; }

    /// <summary>ISO §2023:14.9.30.4 GR18 — <i>"Unless otherwise specified, at the completion of any unsuccessful
    /// execution of a READ statement, the content of the associated record area is undefined, the key of
    /// reference is undefined for indexed files, and the file position indicator is set to indicate that no
    /// valid record position has been established."</i> The registry applies it to the ONE unsuccessful READ it
    /// decides itself and the connector never sees — the §2023:12.4.5.9.4 GR7 record-lock-limit denial ('53'/'54'),
    /// which is refused BEFORE the physical retrieval and so leaves a position no connector step invalidated.
    /// <para>⛔ NOT the record operation conflict condition: GR10 a)/d) are GR18's "otherwise specified" and
    /// require the indicator and the key of reference to be UNCHANGED, which under the pre-read ordering costs
    /// no action at all.</para></summary>
    internal void ApplyUnsuccessfulReadPosition() => InvalidateFilePosition();

    // ── START preconditions (ISO §2023:14.9.41.4) ────────────────────────────────────────────────────────────────
    //
    // ⛔ ONE COPY, FOR ALL THREE ORGANIZATIONS, exactly as the READ preconditions above (kb/Work PB336's
    // lesson, applied to START by PB352). GR1's open-mode test was written out five times — twice in each keyed
    // connector and once more when the sequential arm landed — and every copy carried the SAME omission: it
    // returned '47' WITHOUT invalidating the file position indicator, although §2023:14.9.41.4 GR7 applies to EVERY
    // unsuccessful START and a '47' START is unsuccessful.

    /// <summary>ISO §2023:14.9.41.4 GR7 — <i>"Following the unsuccessful execution of a START statement, the file
    /// position indicator is set to indicate that no valid record position has been established."</i> On this
    /// base that state is the '46' poison §2023:9.1.13.7 item 6 a) reads back on the next sequential READ; a keyed
    /// connector, whose FPI is a key VALUE plus a validity bit, overrides to clear the bit as well. The same state
    /// is §2023:14.9.30.4 GR18's for an unsuccessful READ, so every unsuccessful READ and START sets it through here and
    /// this is the one writer of <see cref="LastReadUnsuccessful"/>'s <see langword="true"/>.</summary>
    protected virtual void InvalidateFilePosition() => LastReadUnsuccessful = true;

    /// <summary>The START statement's open-mode precondition (ISO §2023:14.9.41.4 GR1: <i>"The open mode of the file
    /// connector referenced by file-name-1 shall be input or I-O."</i>; §2023:9.1.13.7 GR7 — <i>"The execution of a
    /// READ or START statement is attempted referencing a file connector that is not open in the input or I-O
    /// mode"</i> → '47'; Table 20's blank Output/Extend cells). Returns the failing status, or
    /// <see langword="null"/> when the START may proceed. PURE: the refused START is an unsuccessful one, and the
    /// START entry returns the status through <see cref="Unsuccessful"/>, which applies GR7.</summary>
    protected string? StartOpenModeGuard() =>
        PermanentErrorReplay()   // §2023:9.1.13.1 — still an unsuccessful START (kb/Work PB1541)
        ?? (IsOpen && Mode is not (FileOpenMode.Output or FileOpenMode.Extend) ? null : FileStatusCode.ReadNotOpenForInput);

    /// <summary>The absent-OPTIONAL arm of a RANDOM (format-2) READ — ISO §2023:9.1.13.5 item 3 b), "a START or
    /// random READ statement is attempted on a file described as optional and the physical file is not present"
    /// → '23'. TWO deliberate differences from <see cref="SequentialReadGuard"/>, both read off the rule texts:
    /// §2023:14.9.30.4 GR21 opens "For a sequential READ statement", so a random READ never yields '46'; and 3 b)
    /// carries no "first time" qualifier, so an absent optional file answers '23' to EVERY random READ. The
    /// unsuccessful read still arms the poison (the READ entry returns it through <see cref="Unsuccessful"/>) —
    /// §2023:9.1.13.7 item 6 b) ("The preceding READ statement referencing that file connector was unsuccessful") is
    /// not restricted to sequential reads, so the next SEQUENTIAL READ on a dynamic-access connector is GR21's
    /// '46'. Kept separate from <see cref="ReadOpenModeGuard"/> because the indexed connector establishes its key
    /// of reference (GR30/GR31) between the two. PURE.</summary>
    protected string? RandomReadAbsentOptionalGuard() =>
        OptionalAbsent ? FileStatusCode.RecordNotFound : null;   // '23' 3 b)

    /// <summary>The length of the most recently read record (ISO §2023:13.18.43.4 GR15 — the frame length on a varying
    /// file, the record width on a fixed one; the RECORD VARYING DEPENDING item receives it after a READ).
    /// Written only through <see cref="NoteRecordRead"/>, so it can never disagree with
    /// <see cref="CurrentRecord"/>.</summary>
    public int LastReadLength { get; private set; }

    /// <summary>⛔ THE CURRENT RECORD — the record the most recent successful READ made available, at its OWN
    /// length (never fitted to the record area): §2023:13.18.43.4 GR16's "number of bytes in the current record".
    /// The record area's character image is this record fitted to <see cref="RecordWidth"/>; an OUT-OF-LINE
    /// record of the area (a dynamic-length record or a variable-length group — docs/CONFORMANCE.md §7
    /// determination D-FRA, kb/Work PB981) has no window over that image and receives THIS instead, so its
    /// dynamic members are not truncated to the character area nor padded with the area's filler.</summary>
    public string CurrentRecord { get; private set; } = "";

    /// <summary>The ONE writer of <see cref="LastReadLength"/> and <see cref="CurrentRecord"/>: every
    /// organization's successful READ reports the record it made available here.</summary>
    protected void NoteRecordRead(string record, RecordExtents? extents)
    {
        CurrentRecord = record;
        CurrentRecordExtents = extents;
        // A record longer than the RECORD IS VARYING maximum is delivered truncated on the right to it (§1985:VIII.4.5.4 GR16,
        // §1985:IX.4.5.4 GR18, §1985:VII.4.4.4 GR13), so "the number of character positions in the record just read" that the
        // DEPENDING ON item indicates (§1985:VII.3.8.4 GR11) is the delivered record's, never above the maximum (kb/Work PB5480).
        LastReadLength = IsVarying && record.Length > VaryMax ? VaryMax : record.Length;
    }

    /// <summary>The EXTENT TABLE the current record was sent with (determination D-FRA (v); kb/Work PB1053) —
    /// where each variable-length component of the variable-length group that wrote it ended — or null when the
    /// record carries none (it was written through a record with no variable-length components, or the
    /// organization frames no table — a LINE SEQUENTIAL line, a fixed-length block). An out-of-line
    /// variable-length group record decomposes <see cref="CurrentRecord"/> by it. Written only through
    /// <see cref="NoteRecordRead"/>, beside the record it describes.</summary>
    public RecordExtents? CurrentRecordExtents { get; private set; }

    /// <summary>The maximum size specified by the record description entries, when it EXCEEDS the record area's
    /// character width — ISO §2023:14.9.30.4 GR14/GR15's truncation bound ("the record is truncated on the right to
    /// the maximum size"). Zero (the default) means <see cref="RecordWidth"/>, which is the bound for every file
    /// whose records all have a character window; only a variable-length record (D-FRA, kb/Work PB981) reaches
    /// past it.</summary>
    public int RecordMax { get; init; }

    /// <summary>GR14/GR15's "maximum size specified by the record description entries".</summary>
    protected int MaxRecordSize => RecordMax > RecordWidth ? RecordMax : RecordWidth;

    /// <summary>⛔ THE ONE TEST OF A READ'S RECORD LENGTH CONFLICT, FOR EVERY ORGANIZATION (kb/Work PB5480): true when the
    /// <paramref name="length"/> of the record just read lies outside the minimum and maximum record size of THIS connector's
    /// description — the RECORD IS VARYING bounds (<see cref="VaryMin"/>, <see cref="VaryMax"/>), else the record area's width
    /// and the largest the description's records reach (<see cref="MaxRecordSize"/>). §1985:VIII.4.5.4 GR16 and §1985:IX.4.5.4 GR18:
    /// "the READ statement is successful and an I-O status is set indicating a record length conflict has occurred", which
    /// §1985:IX.1.3.4 GRL2.1 and §1985:VIII.1.3.4 GRL2.1 give as '04'; the same condition is §2023:14.9.30.4 GR14 and GR15
    /// (<see cref="FileStatusCode.RecordLengthShortLong"/>). The size is the reading connector's own — the fixed file attribute
    /// §1985:II.2.1 names, "the minimum and maximum logical record size" — and docs/CONFORMANCE.md DOC-A.1-129 holds that the
    /// relative and indexed OPEN validates it against the physical file's meta; the READ asks it too because a ZERO-BYTE
    /// file has no meta to validate against (<see cref="StoreFormat.Empty"/>), so a record another connector writes
    /// later can be outside it.</summary>
    protected bool RecordLengthConflicts(int length) =>
        IsVarying ? length < VaryMin || length > VaryMax : length < RecordWidth || length > MaxRecordSize;

    // ── Record-lock identity (ISO §2023:9.1.16 — record locking applies to EVERY organization; the READ/REWRITE/
    //    WRITE/DELETE lock rules §2023:14.9.30.4 GR7–GR12 / §2023:14.9.35.4 GR11–GR12 / §2023:14.9.51.4 GR10–GR11 / §2023:14.9.10.4 GR6–GR7
    //    are ALL-FORMATS rules). Each organization names its records for the PhysicalFileTable: the RRN for
    //    relative, the prime record key for indexed, the record's 1-based ordinal position for sequential (the
    //    natural analogue — a relative store's frames ARE ordinals). Empty string = no identified record.

    /// <summary>The lock identity of the record most recently made available by a READ (§2023:9.1.16 — the record a
    /// post-read lock acquisition targets; §2023:14.9.30.4 GR11c/d).</summary>
    public virtual string LastReadRecordId => "";

    /// <summary>The endpoint through which this connector's record locks are PUBLISHED to other run units
    /// (<see cref="RegionLocks"/>, kb/Work PB2660, PB2936) — §2023:9.1.16, <i>"While locked by a given file connector, a
    /// record is not accessible to another file connector in the same or a different run unit"</i>. Made by the host of
    /// the process for the connector's own handle when the handle is taken, and disposed (every byte it holds given
    /// back) when the handle is given up. Null for a connector whose locks only its own run unit can see;
    /// <see cref="PhysicalFileTable"/> then keeps them in its table alone.</summary>
    internal virtual RegionLocks? RecordLocks => null;

    /// <summary>Enter one record statement's hold on the connector's store — see <see cref="StoreStatement"/>.
    /// Inert for every organization but the keyed ones.</summary>
    internal virtual StoreStatement BeginStatement() => default;

    /// <summary>Run a RETRY phrase's wait for a holder in ANOTHER run unit (§2023:14.7.9.3) outside this connector's
    /// store statement, so that run unit can execute the statement that gives the lock back (kb/Work PB2660).</summary>
    internal virtual void WaitOutsideStatement(Action wait) => wait();

    /// <summary>Whether THIS connector already held a record lock on <see cref="LastReadRecordId"/> when the governed READ
    /// that made it available began its own §2023:14.9.30.4 GR11 lock actions — null when that READ ran none (no record
    /// locking governs the file, or the record has no identity). A READ whose record then proves unsuccessful AFTER
    /// the lock actions (§2023:9.1.13.6 item 4 b)'s '34', <c>FileRegistry.ReadExceedsRecordMaximum</c>) puts the record's
    /// lock back exactly as it was: GR11 b)/c)/d) speak of the SUCCESSFUL execution, and an earlier READ WITH LOCK's lock
    /// under multiple record locking is not this READ's to give up.</summary>
    internal bool? RecordLockHeldBeforeRead { get; set; }

    /// <summary>The lock identity of the record a REWRITE/DELETE executed NOW would target (§2023:14.9.35.4 GR11 /
    /// §2023:14.9.10.4 GR6 — the pre-operation conflict check; <paramref name="recordImage"/> supplies the key slice
    /// for an indexed random/dynamic target, §2023:14.9.35.4 GR23 / §2023:14.9.10.4 GR3, and <paramref name="recordExtents"/> the
    /// record area's EXTENT TABLE — D-FRA (v), kb/Work PB1053). "" when no record is identified.
    /// <para>⛔ A CONNECTOR NOT OPEN IN THE I-O MODE IDENTIFIES NO RECORD (kb/Work PB1194), the same contract the two
    /// READ peeks keep. §2023:14.9.35.4 GR3 (<i>"If the open mode is some other value or the file is not open, the I-O
    /// status in the rewrite file connector is set to '49'"</i>) and §2023:14.9.10.4 GR1 settle the statement before any
    /// record is reached, so the registry's §2023:9.1.16 conflict check has nothing to ask. The keyed arms used to name
    /// the record in the key area whatever the open state, so a REWRITE through a CLOSED connector of a record
    /// another connector held locked answered '51' where '49' is the only applicable status: with no open mode no
    /// sharing mode is in effect, and the lock rule presupposes one (§2023:9.1.15).</para></summary>
    public string MutationTargetRecordId(string recordImage, RecordExtents? recordExtents) =>
        MutationOpenModeGuard() is null ? MutationTargetRecordIdCore(recordImage, recordExtents) : "";

    /// <summary>The record a sequential-ACCESS REWRITE or DELETE RECORD identifies, or "" when none is: §2023:14.9.35.4 GR5 and
    /// §2023:14.9.10.4 GR2 name the record the immediately previous statement's READ made current, and only a statement that follows
    /// a successfully executed READ has one. After any other statement (an unsuccessful REWRITE, a WRITE, a START) the
    /// statement is the '43' of <see cref="PrevOpWasSuccessfulRead"/>'s gate, tested in the general rules' order BEFORE the
    /// record lock GR11 / GR6 would have met (docs/CONFORMANCE.md DOC-A.1-104 (2)): the registry's conflict check, which runs
    /// ahead of the connector's own body, must therefore have no target to conflict on (kb/Work PB3416, review R1-1).</summary>
    private protected string SequentialMutationTarget => PrevOpWasSuccessfulRead ? LastReadRecordId : "";

    /// <summary>The organization's answer to <see cref="MutationTargetRecordId"/> for a connector open in the I-O
    /// mode.</summary>
    protected virtual string MutationTargetRecordIdCore(string recordImage, RecordExtents? recordExtents) => "";

    /// <summary>The open-mode precondition REWRITE and DELETE RECORD share — ISO §2023:14.9.35.4 GR3, <i>"The rewrite file
    /// connector shall have an open mode of I-O. If the open mode is some other value or the file is not open, the
    /// I-O status in the rewrite file connector is set to '49'"</i>, and §2023:14.9.10.4 GR1, <i>"The open mode of the
    /// file connector referenced by file-name-1 shall be I-O"</i>, whose status is §2023:9.1.13.7 GR9's '49'. Returns
    /// the failing status, or <see langword="null"/> when the statement may proceed. Assigns nothing, like
    /// <see cref="ReadOpenModeGuard"/>: the caller owns the single status assignment. Written once here for
    /// every organization's REWRITE and DELETE body and for <see cref="MutationTargetRecordId"/>.</summary>
    protected string? MutationOpenModeGuard() =>
        PermanentErrorReplay()   // §2023:9.1.13.1 — a permanent error in effect answers first (kb/Work PB1541)
        ?? (IsOpen && Mode == FileOpenMode.IO ? null : FileStatusCode.DeleteRewriteNotOpenForIO);

    /// <summary>The lock identity of the record released by the most recent successful WRITE (§2023:14.9.51.4 GR11 —
    /// the WITH LOCK acquisition target).</summary>
    public virtual string LastWrittenRecordId => "";

    // ── OPEN / CLOSE (the shared preamble; ISO §2023:14.9.27 / §2023:14.9.6) ───────────────────────────────────────────

    /// <summary>OPEN the file in <paramref name="mode"/> (ISO §2023:14.9.27 / §2023:9.1.13.4): the already-open guard
    /// ('41', §2023:9.1.13.7 GR1), the attempted-mode bookkeeping (GR6b), the read-position reset, the ONE
    /// presence probe, the GR3 authority answer ('37'), the GR10 attribute comparison ('39') and the GR16 write
    /// capability answer ('37'), then the organization's <see cref="OpenCore"/> under the shared permission/I-O
    /// failure mapping ('37'/'30'). Sets and returns the status.
    /// <para>⛔ AT MOST TWO ATTEMPTS, AND THE SECOND ONLY WHEN THE HOST REFUSED WHAT TABLE 19 ADMITTED (kb/Work PB3482). The
    /// first takes the sharing mode's own file lock (<see cref="FileLockPosture.OfSharingMode"/>). If the host's share mode
    /// refuses its handle (<see cref="HostFile.IsSharingRefusal"/>) although the Table 19 column was HELD — the lock between
    /// run units is Table 19 itself, and it admitted the request — then the refusal is the share mode over-restricting
    /// (<see cref="FileLockPosture.WhenOwedWritesAreAdmitted"/>: an INPUT opener that still owes its transaction's writes
    /// holds a handle open for writing, which <see cref="FileShare.Read"/> refuses), and the OPEN is made again, from the
    /// start, with the share mode that admits it. A refusal the column also made is '61' on the first attempt.</para>
    /// <para>⛔ AND AGAIN WHEN THE FILE THE OPEN DECIDED TO CREATE WAS MADE BY ANOTHER RUN UNIT MEANWHILE (kb/Work PB3635). An OPEN
    /// that creates the file (<c>OPEN OUTPUT</c> of an absent file, <c>OPEN I-O</c> or <c>EXTEND</c> of an absent OPTIONAL one,
    /// §2023:14.9.27.4 GR17, GR18) decides on the ONE presence probe and then takes a handle opened <see cref="FileMode.CreateNew"/>, which
    /// refuses a file made since (<see cref="HostFile.IsAlreadyExists"/>): a creation never replaces, adopts or journals as its own
    /// the file of a run unit whose OPEN takes no entry mutex. The refused attempt is an unsuccessful OPEN (§2023:14.9.27.4 GR25: the file
    /// is not affected, the journal it began withdrawn) and the OPEN is made again from its entry step, so its probe finds the file
    /// that stands and it is the OPEN of an EXISTING file — the order in which the two run units' OPENs would have run one after the
    /// other. At most <see cref="MaxPathChangedRetries"/> times, so a path that is created and removed over and over answers the
    /// last attempt's '30' (§2023:9.1.13.6 GR1).</para>
    /// <para>⛔ AND AGAIN WHEN THE FILE THE OPEN DECIDED TO USE WAS REMOVED MEANWHILE (kb/Work PB3946, the opposite direction). An OPEN
    /// that found the file PRESENT takes a handle opened <see cref="FileMode.Open"/> (<c>OpenOrCreate</c> would create the file empty and
    /// adopt it, an OPEN INPUT / I-O / EXTEND of a file that was never there, and a covered OPEN would journal it as present), which
    /// refuses a file removed since the probe (<see cref="HostFile.IsRemoved"/>). The refused attempt is an unsuccessful OPEN (GR25) and
    /// the OPEN is made again from its entry step, so its probe finds the file gone and the answer is the one the removal, run first,
    /// would have given: '35' for a non-optional INPUT / I-O / EXTEND (§2023:9.1.13.6 GR5), the OPTIONAL file's '05' (§2023:14.9.27.4 GR13, GR17), the
    /// creation of an OUTPUT (GR18). The two directions share one bound: a path whose answer goes stale at every attempt is the same
    /// race, and the last attempt's '30' stands.</para></summary>
    public string Open(FileOpenMode mode)
    {
        bool wasOpen = IsOpen;   // an OPEN of an open file is unsuccessful ('41') and leaves it as it was (§2023:14.9.27.4 GR25)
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
                case OpenAgain.FileMadeMeanwhile or OpenAgain.FileRemovedMeanwhile when pathChangedMeanwhile < MaxPathChangedRetries:
                    pathChangedMeanwhile++;
                    break;
                default:
                    if (IsOpen && !wasOpen) _recordsSinceOpen = 0;   // the integer-1 RECORDS count is of the records processed since the file's OPEN
                    return status;
            }
        }
    }

    /// <summary>The most times one <see cref="Open"/> is made again for <see cref="OpenAgain.FileMadeMeanwhile"/> or
    /// <see cref="OpenAgain.FileRemovedMeanwhile"/>, counted apart from
    /// the one <see cref="OpenAgain.WithOwnedWritesAdmitted"/> asks for: the two reasons are independent, so a bound shared between
    /// them would answer '61' to a share-mode refusal only because a file was made twice before it. At most
    /// 1 + <see cref="MaxPathChangedRetries"/> + 1 attempts in all.</summary>
    private const int MaxPathChangedRetries = 2;

    /// <summary>Why an unsuccessful <see cref="OpenOnce"/> asks to be made again.</summary>
    private enum OpenAgain
    {
        /// <summary>It answers its own status.</summary>
        No,
        /// <summary>The host's share mode refused what Table 19 admitted (kb/Work PB3482).</summary>
        WithOwnedWritesAdmitted,
        /// <summary>The creating handle met a file another run unit made since the presence probe (kb/Work PB3635).</summary>
        FileMadeMeanwhile,
        /// <summary>The handle of an OPEN that found the file present met a path that names none now (kb/Work PB3946).</summary>
        FileRemovedMeanwhile,
    }

    /// <summary>One attempt of <see cref="Open"/>. <paramref name="again"/> is <see cref="OpenAgain.WithOwnedWritesAdmitted"/> when the
    /// attempt answered '61' from the host's share mode with the Table 19 column held and a posture that yields
    /// (<see cref="FileLockPosture.WhenOwedWritesAreAdmitted"/>) still to try, and <see cref="OpenAgain.FileMadeMeanwhile"/> when its
    /// creating handle met a file made since the probe; the connector is then exactly as an
    /// unsuccessful OPEN leaves it, a file lock its CLOSE under commit control kept back on the kept column
    /// (<see cref="RunUnitFileLock.Revert"/>), which the second attempt replaces again (<see cref="RunUnitFileLock.Amend"/>).</summary>
    private string OpenOnce(FileOpenMode mode, bool ownedWritesAdmitted, out OpenAgain again)
    {
        again = OpenAgain.No;
        if (IsOpen) return Status = PermanentErrorReplay() ?? FileStatusCode.FileAlreadyOpen;   // §2023:9.1.13.1 (kb/Work PB1541) before '41'
        // ⛔ THE ENTRY STEP RUNS BEFORE THE PRESENCE PROBE (DESIGN-runtime-library.md 2.2.2.8; kb/Work PB3340): settling a dead
        // run unit's transaction can create or remove the physical file (a creation rolled back removes it, a DELETE FILE rolled
        // back restores it), so the presence every rule below reads is the presence AFTER it. An entry refused by a live
        // transaction's holdings is §2023:9.1.13.9 GR1's '61', with the file unaffected (§2023:14.9.27.4 GR25).
        string? entered;
        try { entered = EnterPhysicalFile(mode); }
        // The settle's writable handle (or the lock directory) refused for the authority this process lacks: §2023:9.1.13.6 GR6b's '37',
        // as the OPEN's own host open answers it below and as a keyed reader's settle does (kb/Work PB4097); any other host failure
        // is item 1's '30'.
        catch (UnauthorizedAccessException) { entered = FileStatusCode.PermissionDenied; }
        catch (IOException) { entered = FileStatusCode.PermanentError; }
        if (entered is not null)
        {
            LeaveEntry();
            return Status = entered;
        }
        try { return OpenOnceEntered(mode, ownedWritesAdmitted, out again); }
        finally { LeaveEntry(); }
    }

    // ── Commit control: the run unit's transaction journals (DESIGN-runtime-library.md 2.2.2; kb/Work PB3340, PB3492) ──

    /// <summary>⛔ Whether an active APPLY COMMIT clause names this connector (§2023:12.4.6.3.4; set by
    /// <c>FileRegistry.RegisterCommitControl</c>, cleared by <c>ReleaseCommitControl</c>). A keyed connector's WRITE, REWRITE and
    /// DELETE then keep the record's before-image in the run unit's transaction in the file (2.2.1.10); a sequential connector's
    /// changes are its run unit's transaction journal (2.2.2); and the verbs that replace or remove the WHOLE physical file of
    /// either organization — an OPEN OUTPUT of an existing file, a DELETE FILE — and a creation are journaled there too (2.2.2.2,
    /// 2.2.2.14).</summary>
    internal bool CommitControlled { get; set; }

    /// <summary>The run unit's transaction journals and host medium (<see cref="FileRegistry"/>'s, given at registration).</summary>
    internal SequentialTransactions Transactions { get; init; } = SequentialTransactions.Standalone();

    /// <summary>The run unit's host medium (<see cref="IHostMedium"/>): every handle the journal opens is the medium's.</summary>
    private protected IHostMedium Medium => Transactions.Medium;

    /// <summary>The run unit's open transaction journal on this connector's physical file, while it is under commit control.</summary>
    private protected SequentialJournal? Journal => CommitControlled ? Transactions.Of(HostPath) : null;

    /// <summary>The entry mutex a covered OPEN holds from its entry step to its end (<see cref="EnterPhysicalFile"/>).</summary>
    private protected RegionLocks? EntryMutex { get; private set; }

    /// <summary>The run unit's transaction journal on the file, when THIS OPEN began it (a creation's START <c>A</c>, an OPEN OUTPUT's
    /// capture), until the OPEN ends: an unsuccessful OPEN that did not affect the file withdraws it
    /// (<see cref="WithdrawWhatTheOpenBegan"/>, §2023:14.9.27.4 GR25).</summary>
    private protected SequentialJournal? _begunByOpen;

    /// <summary>Whether this OPEN changed the physical file: its handle created it, or its creation or truncation replaced what it
    /// held. An unsuccessful OPEN that did is not withdrawn: its journal stands, and item 8's ROLLBACK (§2023:14.6.13.1.3 GR8), the
    /// statement's '30' being fatal) restores the file from it.</summary>
    private protected bool _openChangedFile;

    /// <summary>⛔ AN UNSUCCESSFUL OPEN WITHDRAWS THE JOURNAL IT BEGAN WHEN IT DID NOT AFFECT THE FILE (§2023:14.9.27.4 GR25, <i>"If the
    /// execution of the OPEN statement is unsuccessful, the file is not affected"</i>; DESIGN-runtime-library.md 2.2.2.14): no
    /// transaction began on it, and a transaction that stood before the OPEN stands as it was. One rule in one place for both
    /// organizations (kb/Work PB3635). Clears what the OPEN recorded of its journal.</summary>
    private protected void WithdrawWhatTheOpenBegan()
    {
        if (_begunByOpen is { } begun && !_openChangedFile) Transactions.Withdraw(begun);
        (_begunByOpen, _openChangedFile) = (null, false);
    }

    /// <summary>⛔ THE ENTRY STEP AT EVERY OPEN of a file of ANY organization (DESIGN-runtime-library.md 2.2.2.8, 2.2.2.14; kb/Work
    /// PB4097), run before the presence probe (<see cref="OpenOnce"/>): the lock directory is listed for transaction journals — a
    /// live transaction's holdings refuse a writable OPEN ('61' to an OPEN OUTPUT while any lives, to any writable OPEN while a
    /// replaced one lives) and a dead one is settled (rolled back, or retired) first, so a keyed file a dead run unit captured is
    /// restored before the store's own dead-owner step reads it. A covered OPEN takes the entry mutex for it and keeps it through its
    /// host open, creation or capture (<see cref="LeaveEntry"/> gives it back); an uncovered one pays one listing and takes the mutex
    /// only to settle.
    /// <para>⛔ AN OPEN INPUT SETTLES TOO, AND REFUSES NOTHING (§2023:9.1.18.5: <i>"When a run unit terminates abnormally, all file changes
    /// made since the previous commit or, if none, the beginning of the run unit are rolled back"</i>, and only then <i>"all file and
    /// record locks are then released"</i>): once the dead run unit's locks are gone its change is no longer in the file, so a reader
    /// that opens after the death never meets it. The settle writes through its own short-lived writable handle
    /// (<see cref="SequentialJournal.AuxiliaryData"/>), never the reader's, so an INPUT connector can run it; a live transaction's
    /// holdings are not the reader's OPEN to refuse (the Table 19 arbiter answers for the file lock, the READ's lock test for the
    /// record). The keyed engine's own dead owners are <c>KeyedConnector.SettleDeadOwnersBeside</c>'s. A lock directory this process
    /// may not list is the authority the OPEN lacks: '37' (§2023:9.1.13.6 GR6b): <i>"insufficient authority exists to access the
    /// file"</i>), the file unaffected — never the '61' of a sharing conflict no holder is known to cause. Returns the failing I-O
    /// status, or null to proceed.</para></summary>
    private string? EnterPhysicalFile(FileOpenMode mode)
    {
        if (HostPath.Length == 0) return null;
        bool reading = mode is FileOpenMode.Input;
        // A file whose directory is not there has no lock directory beside it: nothing to settle and no one to exclude, and the
        // OPEN's own creation answers for the directory (§2023:9.1.13.6 GR1), after what the CLOSE kept of another file has retired.
        if (!reading && CommitControlled && HostFile.ContainingDirectoryExists(HostPath)) EntryMutex = Transactions.HoldEntryMutex(HostPath);
        var holdings = SequentialJournal.Enter(Medium, HostPath, Journal?.Id, EntryMutex);
        if (holdings.Unlistable) return FileStatusCode.PermissionDenied;
        return reading ? null : holdings.RefusesOpen(exclusive: mode is FileOpenMode.Output);
    }

    /// <summary>The OPEN that <see cref="EnterPhysicalFile"/> entered has ended, successfully or not: the entry mutex given back.</summary>
    private protected virtual void LeaveEntry()
    {
        EntryMutex?.Dispose();
        EntryMutex = null;
    }

    /// <summary>A DELETE FILE's GR15 question under commit control (<c>FileRegistry.DeleteCovered</c>): is the file held by another
    /// handle than this connector's own? Asked once the kept handle is given back for the removal (<see cref="GiveBackForRemoval"/>),
    /// because its own share mode refuses the host's probe; the kept file lock stays held through the question, which the probe
    /// admits as the connector's own (<see cref="ProbeHeldByAnother"/>).</summary>
    internal bool HeldByAnotherAtDelete() => ProbeHeldByAnother();

    /// <summary>⛔ A DELETE FILE UNDER COMMIT CONTROL GIVES BACK THE HANDLE ITS CLOSE KEPT BEFORE THE FILE IS REMOVED, AND TAKES IT
    /// BACK UNLESS THE REMOVAL LANDS (2.2.2.4, 2.2.2.14; kb/Work PB3492, review finding R1-1): a Windows handle not opened for
    /// deletion blocks the removal, and its share mode the host's probe (<see cref="HeldByAnotherAtDelete"/>). What it gave back is
    /// the returned <see cref="KeptHandleGiveBack"/>'s to put back — the handle and, for a keyed file, the transaction's liveness byte
    /// with it (2.2.1.10), and the Table 19 file lock once suspended — whenever the DELETE FILE does not remove the file: GR15's
    /// '62', GR14's '05', a refused capture or removal ('30', '37'). An unsuccessful DELETE FILE leaves the file and the transaction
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
        Mode = mode;
        OptionalAbsent = false;
        LastReadUnsuccessful = false;   // OPEN is a reposition; the '43' gate drops in the Status setter
        FreezeOpenSequences();          // before GR10's comparison reads them (§2023:12.4.5.7.4 GR1)
        // ⛔ ONE presence probe per OPEN, taken HERE and handed down to OpenCore (kb/Work PB323). Two things
        // hang on it — GR3's authority answer and GR10's "the file exists" precondition — and every
        // organization's OpenCore needs it again for Table 18, so asking the host once and passing the answer
        // is both the single rule site and the only way the two questions cannot disagree across a racing
        // filesystem. It is HostFile.Probe, not File.Exists: see FilePresence for why two states are not enough.
        // Absent is the pre-probe default only to satisfy definite assignment on the throwing path, where
        // _openMode is false and nothing below reads it.
        var presence = FilePresence.Absent;
        string s;
        try
        {
            presence = HostFile.Probe(HostPath);
            // §2023:14.9.27.4 GR3 — "If the file associated with file-name-1 is present and insufficient authority
            // exists to open the file, the execution of the OPEN statement is unsuccessful, and the I-O status
            // value in the file connector referenced by file-name-1 is set to '37'." (§2023:9.1.13.6 item 6 b)
            // restates it for OPEN and DELETE FILE and adds "The ability to detect this is processor
            // dependent".) THE RULE LIVES HERE, ONCE, ABOVE THE ORGANIZATIONS: a refusal is not evidence of
            // absence, so it must never reach OpenCore's Table-18 arms, which would read it as '35' — or, for
            // an OPTIONAL file, as GR13's successful open over a file that is not there.
            // OUTPUT is excluded, and that exclusion is REQUIRED, not a convenience: GR18 makes OUTPUT a
            // CREATION that never consults presence, §2023:9.1.13.6 GR5's '35' is defined only "for an OPEN
            // statement with the INPUT, I-O, or EXTEND phrase", and a directory the process may write but not
            // list legitimately accepts a new file — probing it answers Unauthorized while the OPEN OUTPUT
            // genuinely succeeds. When an OUTPUT target IS present-and-refused, the creating stream itself
            // raises UnauthorizedAccessException and the catch below returns the same '37'.
            if (presence is FilePresence.Unauthorized && mode is not FileOpenMode.Output)
                return Status = FileStatusCode.PermissionDenied;   // '37' §2023:14.9.27.4 GR3 / §2023:9.1.13.6 item 6 b)
            // §2023:9.1.13.6 item 6 a) 3. and §2023:14.9.27.4 GR16: a file that will not support read operations is not opened INPUT or I-O, whether or
            // not it is present (an absent OPTIONAL file opened I-O would be created as the same file). Before every other question,
            // so the file is unaffected (§2023:14.9.27.4 GR25a) and no file lock is taken (kb/Work PB5815).
            if (mode is FileOpenMode.Input or FileOpenMode.IO && !SupportsReadOperations)
                return Status = FileStatusCode.PermissionDenied;   // '37' §2023:9.1.13.6 item 6 a) 3. / §2023:14.9.27.4 GR16
            // ⛔ WHAT A CLOSE KEPT OF A FILE THE PATH NO LONGER NAMES LEAVES THIS CONNECTOR HERE, before anything of this OPEN reads
            // it (kb/Work PB3533, PB3576): the write probe, the file lock the CLOSE kept and the organization's kept handle and
            // store all belong to the physical file the CLOSE was on, and the path now names another file (made after the kept one
            // was removed or renamed away outside the run unit) or none. The kept state is not ended with it: the physical file
            // still exists unless it was removed, and the COMMIT still reaches what the run unit changed in it.
            if (presence is FilePresence.Present or FilePresence.Absent) RetireWhatWasKeptOfAnotherFile(presence);
            // §2023:14.9.27.4 GR10 — the fixed-file-attribute comparison, BEFORE any organization work: "During the
            // execution of the OPEN statement when the file connector is matched with the file and the file
            // exists, the attributes of the file connector as specified in the file control paragraph and the
            // file description entry are compared with the fixed file attributes of the file. If the attributes
            // don't match, a file attribute conflict condition occurs, the execution of the OPEN statement is
            // unsuccessful, and the I-O status associated with file-name-1 is set to '39'." An UNSUCCESSFUL
            // OPEN leaves the file unaffected (GR25), so the check has to precede OpenCore, whose
            // OUTPUT/creation arms truncate. OUTPUT is excluded because GR18 makes it a CREATION ("If the OUTPUT
            // phrase is specified, the successful execution of the OPEN statement creates the file"), and §2023:9.1.6
            // fixes a file's attributes at creation — so an OPEN OUTPUT ESTABLISHES them (in the store the
            // organization writes) rather than being judged against the previous file's. GR10's own precondition
            // is "the file EXISTS", which is Present and nothing else.
            if (mode is not FileOpenMode.Output && presence is FilePresence.Present && FixedAttributeConflict())
                return Status = FileStatusCode.FixedAttributeConflict;   // '39' §2023:9.1.13.6 GR7
            // §2023:14.9.27.4 GR16 — "If the I-O phrase is specified, the file shall support the input and output
            // statements that are permitted for the organization of that file when opened in the I-O mode. If
            // the file does not support those statements, the I-O status value for file-name-1 is set to '37'
            // and the execution of the OPEN statement is unsuccessful." §2023:9.1.13.6 item 6 a) prices the other
            // write mode the same way: 1. "the EXTEND or OUTPUT phrase is specified but the file will not
            // support write operations", 2. the I-O restatement of GR16.
            // ⛔ THE WRITE CAPABILITY IS AN OPEN-CONTRACT QUESTION, ASKED HERE, ONCE, FOR EVERY ORGANIZATION —
            // never inside whichever arm happens to touch a stream. GR16 names no organization, and Table 20
            // makes it organization-independent: REWRITE sits under the I-O column for sequential, random AND
            // dynamic access, so "supports the statements permitted in the I-O mode" entails write capability
            // for every organization there is. Asking it in the arms is what kb/Work PB328 was — the sequential
            // arm asked it by accident (its I-O and EXTEND streams ARE write opens, so the shared catch below
            // turned a refusal into '37'), while the relative and indexed arms only read their store, so the
            // SAME read-only file answered '37' sequentially and '00' keyed, and the loss surfaced as a '30' at
            // CLOSE on a byte-identical file after READ and REWRITE had both reported success. Asked here, an
            // organization added later inherits the answer instead of re-earning it.
            // INPUT is excluded and the exclusion is REQUIRED, not an optimization: a read-only file supports
            // every statement Table 20 permits in the input mode, so probing write for it would refuse an OPEN
            // the operating environment carries out perfectly. §2023:9.1.13.6 item 6 a) 3. ("the INPUT phrase is
            // specified but the file will not support read operations") is the input mode's own question, and
            // it is already answered eagerly by every organization — the sequential reader and the keyed
            // Attach() both open/read the store, and their UnauthorizedAccessException reaches the same '37'
            // through the catch below.
            // The Present guard is likewise required: an ABSENT target has no capability to probe, and the two
            // modes that reach OpenCore absent both CREATE (GR17's optional I-O/EXTEND, GR18's OUTPUT), where
            // the creating stream's own refusal is the authority answer.
            // A connector that still holds the handle its CLOSE under commit control kept (§2023:9.1.15's file lock, until the
            // COMMIT) is not probed either: that handle's own share mode would refuse the probe — '61' for the
            // connector's own re-OPEN (review finding R1-1) — and the handle the re-OPEN takes writable asks the same
            // question, its UnauthorizedAccessException reaching the same '37' through the catch below.
            if (presence is FilePresence.Present && mode is not FileOpenMode.Input && !HoldsKeptHandle
                && !HostFile.PermitsWrite(HostPath))
                return Status = FileStatusCode.PermissionDenied;   // '37' §2023:14.9.27.4 GR16 / §2023:9.1.13.6 item 6 a)
            // §2023:9.1.15 — "The successful opening of a file establishes a file lock for the applicable sharing
            // rules, thereby preventing other run units from opening that file with incompatible sharing rules":
            // THE LOCK IS TAKEN HERE, ONCE, ABOVE THE ORGANIZATIONS, and BEFORE OpenCore on a file that exists,
            // because an OPEN that is going to be unsuccessful leaves the file unaffected (GR25) and OUTPUT's
            // body truncates it (kb/Work PB833). A file that does not exist yet is locked after the body has
            // created it, below: nothing can hold what is not there.
            if (presence is FilePresence.Present && TakeRunUnitFileLock(mode, existedBeforeBody: true) is { } refusal)
                return Status = refusal;   // '61' §2023:9.1.13.9 GR1 — a file lock the CLOSE kept stands as the CLOSE left it (GR25)
            s = OpenCore(mode, presence);
            if (s[0] == '0' && _runUnitLock is null && TakeRunUnitFileLock(mode, existedBeforeBody: false) is { } lateRefusal) s = lateRefusal;
        }
        catch (UnauthorizedAccessException) { s = FileStatusCode.PermissionDenied; }
        // §2023:9.1.13.9 GR1 — "A file sharing conflict condition exists because an OPEN statement is attempted on a
        // physical file and that physical file is already open by another file connector in a manner that
        // conflicts with this request". A connector of THIS run unit is refused by the Table 19 arbiter before
        // the body runs (FileRegistry's '61'); a connector of ANOTHER run unit is visible only as the host's own
        // refusal, and the host says which refusal it is (kb/Work PB860 — every organization answered '30').
        // Where the facility is not in effect (COBOL-85) '61' is a status the edition does not define, so a process outside
        // the run unit that holds the file is the operating environment's refusal and nothing more: §2023:9.1.13.6 GR1's '30'.
        catch (IOException e) when (HostFile.IsSharingRefusal(e))
        {
            s = SharingFacilityInEffect ? FileStatusCode.FileSharingConflict : FileStatusCode.PermanentError;
        }
        // A creating arm's CreateNew handle met a file another run unit made since the probe (kb/Work PB3635): the OPEN is made
        // again over it (Open). Only a creating arm takes such a handle, so no other refusal reads as this one; if the attempts
        // run out the status stands, §2023:9.1.13.6 GR1's '30'.
        catch (IOException e) when (HostFile.IsAlreadyExists(e, HostPath))
        {
            (s, again) = (FileStatusCode.PermanentError, OpenAgain.FileMadeMeanwhile);
        }
        // A DIRECTORY has the path's name (the probe answers Absent for one, HostFile.Probe): Unix refuses the creating handle with
        // EEXIST where Windows throws UnauthorizedAccessException, and both are §2023:14.9.27.4 GR3's '37' (review finding R2-1).
        catch (IOException e) when (HostFile.IsDirectoryInTheWay(e, HostPath)) { s = FileStatusCode.PermissionDenied; }
        // The probe found the file PRESENT and the handle (FileMode.Open) found no file: another run unit removed it meanwhile
        // (kb/Work PB3946). The OPEN is made again, its probe now finding what the removal left; if the attempts run out the status
        // stands, §2023:9.1.13.6 GR1's '30'. A creating arm's handle is never refused as missing (CreateNew, OpenOrCreate), and an
        // OPEN that found the file absent or unobservable is not this race.
        catch (IOException e) when (presence is FilePresence.Present && HostFile.IsRemoved(e))
        {
            (s, again) = (FileStatusCode.PermanentError, OpenAgain.FileRemovedMeanwhile);
        }
        catch (IOException) { s = FileStatusCode.PermanentError; }
        // §2023:9.1.13.6 GR1's '30' — "a permanent error exists and no further information is available". Since
        // §2023:12.4.5.3 GR3b made the host path a RUNTIME VALUE (the content of data-name-1), an arbitrary string can
        // now reach the .NET path APIs, and the shapes they reject outside the IOException family — an embedded
        // separator the platform forbids, a form the platform does not support — must be an I-O status like every
        // other open failure, never an escaping exception. Associate() already screens the empty and control-
        // character content ('31'); this is the residue only the operating environment can judge.
        catch (ArgumentException) { s = FileStatusCode.PermanentError; }
        catch (NotSupportedException) { s = FileStatusCode.PermanentError; }
        // The connector's input-output areas are allocated HERE, by the OPEN that takes its streams (ISO §2023:12.4.5.14.3
        // GR1; HostFile.InputOutputAreaBuffer, kb/Work PB643). RESERVE integer-1 may ask for more memory than the run
        // unit has — that is "current resource availability", not a compile-time limit (§2023:4.2.15's limit,
        // HostFile.MaxInputOutputAreas, only bounds the count's arithmetic) — and an OPEN has only I-O statuses as
        // outcomes, so an allocation the runtime cannot make is §2023:9.1.13.6 GR1's '30' like any other permanent
        // failure, never an OutOfMemoryException killing the run unit (the CobolDynTable precedent, kb/Work PB1410).
        catch (OutOfMemoryException) { s = FileStatusCode.PermanentError; }
        _openMode = s[0] == '0';   // a success-family OPEN ('00'/'05'/'07') puts the connector in its open mode
        ModeKnown = _openMode;     // a failed OPEN leaves the file in no mode; its attempt is the statement mode's, ended with the statement
        // §2023:9.1.15 — "The SUCCESSFUL opening of a file establishes a file lock": an unsuccessful one establishes
        // none, and §2023:14.9.27.4 GR25 leaves the file unaffected. Any handle the body took on its way to failing
        // goes back HERE, because Close() answers '42' for a connector that is not open and never reaches
        // CloseCore (kb/Work PB771).
        // ⛔ The release is OUTSIDE the try above, so a host refusal during it escaped the OPEN as an unhandled
        // IOException (kb/Work PB1512's sibling: an INDEXED OPEN OUTPUT on a full device threw from
        // KeyedConnector.AbandonOpen). The OPEN's outcome is already decided and stored — `s` is its I-O status —
        // and the disposal that refuses a final flush has still closed the host handle, so the refusal adds no
        // outcome of its own: it is not allowed to REPLACE the status with a crash (SharedExtendOpenDriftTests:
        // an OPEN has only I-O statuses as outcomes).
        if (!_openMode)
        {
            // The column is read BEFORE it is given back: held means Table 19 admitted this request against every other run
            // unit's connector, so a '61' that the host's share mode alone made is the posture over-restricting only when the
            // writer that refused it is a connector's that owes writes (an INPUT opener whose transaction stands, which it
            // published with its column), and not a reader beside the request or a program outside the protocol (kb/Work PB3499).
            if (s == FileStatusCode.FileSharingConflict && _runUnitLock is { } column
                && !ownedWritesAdmitted && HostFile.ShareModesAreMandatory
                && FileLockPosture.WhenOwedWritesAreAdmitted(HostSharing) != FileLockPosture.OfSharingMode(HostSharing)
                && column.AnotherOwesWrites())
                again = OpenAgain.WithOwnedWritesAdmitted;
            try { AbandonOpen(); }
            catch (IOException) { }   // the status above stands (§2023:14.9.27.4 GR25 — the unsuccessful OPEN's own)
            // §2023:9.1.15 — only a SUCCESSFUL opening establishes the lock; §2023:14.9.27.4 GR25 — what a CLOSE under commit
            // control kept stands as it was, so a kept lock this OPEN amended goes back to the kept state (a second attempt
            // amends it again, with no instant in which the file is unlocked: RunUnitFileLock.Amend, Revert).
            ReleaseRunUnitFileLock();
        }
        _runUnitLockWasKept = false;   // a SUCCESSFUL OPEN's lock is the connector's own; the kept one it replaced is gone
        // ⛔ NOTHING IS RECORDED HERE, AND THE ABSENCE IS THE DESIGN (kb/Work PB802). §2023:9.1.6's fixed file
        // attributes "apply to the file at the time it is created", and the two moments the OPEN statement
        // CREATES a file — GR18's OUTPUT, GR17's absent OPTIONAL I-O/EXTEND — are exactly the moments each
        // organization's OpenCore writes its own store: the RELATIVE and INDEXED arms create the keyed store
        // (KeyedConnector.OpenCore, PagedFile.Create), whose meta pages carry those attributes (MetaPage;
        // DESIGN-runtime-library 2.2.1.4), and the sequential arms write a format
        // that records none. So the establishment rides the format instead of a second step beside it, which is
        // what "no sidecar of any type" means and what removes the failure mode the second step had (kb/Work
        // PB684: a catalog this process could not write left the PREVIOUS file's attributes in force).
        return Status = s;
    }

    /// <summary>⛔ §2023:14.9.27.4 GR10's PER-ORGANIZATION ANSWER: does THIS organization's physical format record a
    /// §2023:9.1.6 fixed file attribute that CONTRADICTS <see cref="DeclaredAttributes"/>? Asked once per OPEN by
    /// <see cref="Open"/>, on a file that exists and in a mode other than OUTPUT; true is the file attribute
    /// conflict condition and I-O status '39' (§2023:9.1.13.6 GR7).
    /// <para>⛔ THIS VIRTUAL IS THE ANNEX A.1 ITEM 129 VALIDATED SET, and the set is stated as a RULE rather
    /// than a table: <b>exactly what each organization's format encodes</b>. GR10 grants precisely that latitude
    /// — "The implementor defines which of the fixed-file attributes are validated during the execution of the
    /// OPEN statement. The validation of fixed-file attributes may vary depending on the organization or storage
    /// medium of the file." — so the variation lives in the OVERRIDES, each beside the format it reads, and an
    /// organization added later brings its own answer instead of needing a row in a switch. (It used to be a
    /// hand-kept <c>MediumFixesRecordLayout</c> classification over one uniform sidecar catalog; owner decision
    /// 2026-09-07, kb/Work PB802, replaced the catalog with the file's own bytes.) The determination is
    /// documented at <c>docs/CONFORMANCE.md</c> row <c>DOC-A.1-129</c> and designed in
    /// <c>docs/FILES_DESIGN.md</c> D10.</para>
    /// <para>THE BASE ANSWER IS "NO", and it is the honest one for a format that records nothing — a
    /// fixed-length record sequential file is plain bytes and a line sequential file is plain text, so no
    /// §2023:9.1.6 attribute of either can be read back to be contradicted. §2023:9.1.7.2 says so, and §2023:9.1.13.2 items 3,
    /// 5 and 7 answer the resulting disagreements with the SUCCESSFUL '04', '06' and '09' rather than a refused
    /// OPEN. It must never become a guess: a validated set may not MANUFACTURE a '39' from an attribute the
    /// file never stated.</para></summary>
    protected virtual bool FixedAttributeConflict() => false;

    /// <summary>What the paged store at <paramref name="path"/> says it is (<see cref="Store.MetaPage.Describes"/>), read through a
    /// short-lived auxiliary handle this connector layer opens: the page layer names no host (kb/Work PB6543). It is
    /// <see cref="KeyedConnector"/>'s GR10 validation and <see cref="SequentialConnector"/>'s "is this a store" question alike.
    /// <para>An I/O failure answers <see cref="Store.StoreFormat.Empty"/>, never a conflict: this bounded read is bookkeeping,
    /// and the authority questions (§2023:14.9.27.4 GR3's '37', §2023:9.1.13.6 GR1's '30') are answered in ONE place each — by
    /// the connector's own handle, <see cref="HostFile.Probe"/> and <see cref="Open"/>'s catch — never by guessing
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

    /// <summary>⛔ DOES THIS CONNECTOR'S FILE SUPPORT READ OPERATIONS (kb/Work PB5815)? Asked by <see cref="Open"/> for the INPUT
    /// and I-O modes, once, above the organizations: §2023:9.1.13.6 item 6 a) 3. ("the INPUT phrase is specified but the file will
    /// not support read operations") and §2023:14.9.27.4 GR16 for I-O are '37' (§1985:VII.1.3.5 the same at COBOL-85). It is a
    /// property of the file as its description makes it, not of the host's authority (<see cref="FileStatusCode.PermissionDenied"/>
    /// is the same status for both). True for every organization whose format a READ can parse; the sequential connector's print
    /// file is the one that cannot (<c>SequentialConnector.IsRecordSequentialPrintFile</c>).</summary>
    private protected virtual bool SupportsReadOperations => true;

    // ── The connector's declared fixed file attributes (ISO §2023:9.1.6) ──────────────────────────────────────────

    /// <summary>This connector's fixed file attributes AS DECLARED — §2023:14.9.27.4 GR10's "the attributes of the
    /// file connector as specified in the file control paragraph and the file description entry". Assembled
    /// HERE, once, for every organization: the record type and the minimum/maximum logical record size are the
    /// RECORD clause's (§2023:13.18.43.4 GR9/GR10 for a varying file; a fixed file's single record width for both
    /// bounds). Organizations contribute only what is theirs — <see cref="DeclaredOrganization"/> and, for an
    /// indexed file, <see cref="DeclaredKeys"/>.</summary>
    public FixedFileAttributes DeclaredAttributes => new(
        DeclaredOrganization,
        IsVarying,
        IsVarying ? VaryMin : RecordWidth,
        IsVarying ? VaryMax : RecordWidth,
        DeclaredKeys);

    /// <summary>This organization's name in the persisted catalog — §2023:9.1.6's primary attribute and nothing
    /// else, so one of the three values §2023:9.1.6 names ("There are three organizations: sequential, relative, and
    /// indexed"): <see cref="FixedFileAttributes.Sequential"/>, <see cref="FixedFileAttributes.Relative"/> or
    /// <see cref="FixedFileAttributes.Indexed"/>. §2023:9.1.7.2's record-sequential / line-sequential distinction is
    /// §2023:9.1.6's separately listed <i>record delimiter</i>, not a fourth organization, and it is outside the
    /// §2023:14.9.27.4 GR10 validated set (<see cref="FixedFileAttributes.Conflicts"/>).</summary>
    protected abstract string DeclaredOrganization { get; }

    /// <summary>Which of §2023:14.9.6.4 GR2's four categories this connector's PHYSICAL FILE falls in — the index
    /// Table 14 (§2023:14.9.6.4 GR3) is read by, and the ONE place WiseOwl COBOL's medium determination is stated in
    /// code. GR2 requires every supported physical file to be in exactly one category; making it an abstract
    /// property makes that total by construction, where it used to be a sentence in a doc comment on one CLOSE
    /// method (kb/Work PB235). See <see cref="PhysicalFileCategory"/> for why the answers are (a) and (d).</summary>
    public abstract PhysicalFileCategory Category { get; }

    /// <summary>This connector's record keys for the catalog (§2023:9.1.6 — prime key, alternate keys, SUPPRESS WHEN,
    /// key collating sequence): index 0 the prime key, 1.. the alternates in declaration order. Only an indexed
    /// file has any; sequential and relative files answer the shared empty list.</summary>
    protected virtual IReadOnlyList<FixedFileAttributes.KeyDescriptor> DeclaredKeys => [];

    /// <summary>The drain of the ONE print line held back on this connector — the report writer's:
    /// <see cref="CobolReport"/> keeps its most recent report line unwritten so that a relative line with an
    /// integer-2 of zero can overwrite it (ISO §2023:13.18.35.4 GR3; kb/Work PB1247). Whoever writes next to the device
    /// claims it first (<see cref="FileRegistry.HoldLine"/>), which writes out a different holder's line, and
    /// <see cref="Close"/> writes out the holder's line before the file closes. Null = nothing held.</summary>
    internal Action? HeldLineDrain { get; set; }

    /// <summary>CLOSE the file (ISO §2023:14.9.6): the not-open guard ('42', §2023:9.1.13.7 GR2), then the
    /// organization's <see cref="CloseCore"/> under the OPEN twin's exception mapping — an OS-level close
    /// failure (a flush that cannot complete, a store that cannot persist) is the §2023:9.1.13.6 GR1 permanent
    /// error '30', where it previously escaped the emitted statement and aborted the run unit (kb/Work
    /// PB140). Successful or not, a completed CLOSE takes the connector out of its open mode (§2023:14.9.6.4 GR8;
    /// the failure left it BOTH associated and open before). Sets and returns the status.
    /// <para>⛔ THE CLOSING OPERATIONS RUN WHATEVER ELSE FAILS (kb/Work PB603). A failure no I-O status describes
    /// (an exception outside the '30' family: a runtime defect, which still propagates to the caller) must not
    /// leave the connector open, its host handle held or its §2023:9.1.15 file lock standing. §2023:14.6.11 GR2 runs the run
    /// unit's implicit CLOSE <i>"for all open files in the run unit, even when an error occurs during the execution
    /// of one or more of the CLOSE statements"</i>, and a lock that outlived its run unit would refuse the next run
    /// unit's OPEN with a spurious '61'. So the organization's <see cref="CloseCore"/>, whose own <c>finally</c>
    /// disposes the handle, runs even when the held-line drain before it throws, and the file lock and the open
    /// mode end even when either of them throws.</para></summary>
    public string Close()
    {
        if (!IsOpen) return Status = FileStatusCode.FileNotOpen;
        string s;
        try
        {
            try { DrainHeldLine(); }
            finally { s = MappedCloseCore(); }
        }
        finally
        {
            ReleaseRunUnitFileLock();   // §2023:9.1.15 — "The file lock is removed by an explicit or implicit CLOSE statement"
            _openMode = false;
            ModeKnown = false;   // §2023:9.1.4 / §2023:14.9.6.4 GR8 — a completed CLOSE leaves no open mode, failed ('30') or not (kb/Work PB5261)
            // §2023:9.1.13.1 / Annex A.1 item 105 — THE CORRECTION TECHNIQUE: a completed CLOSE ends a permanent error in
            // effect, successful or not (an unsuccessful CLOSE also leaves the connector closed), so the next OPEN
            // starts clean (kb/Work PB1541, docs/CONFORMANCE.md DOC-A.1-105). A CLOSE that itself fails '30' does not
            // restart the condition: `_openMode` is already false, which the Status setter's IsOpen test reads.
            _permanentError = null;
        }
        return Status = s;
    }

    /// <summary>A producer that holds its last line back writes it out FIRST, on EVERY close path (the CLOSE
    /// statement, the run unit's implicit CloseAll, a CANCEL), because they all funnel through <see cref="Close"/>.
    /// One-shot: the next OPEN starts with none.</summary>
    private void DrainHeldLine()
    {
        if (HeldLineDrain is not { } drain) return;
        HeldLineDrain = null;
        // The held line is a WRITE the program already issued; a CLOSE is the correction technique of a permanent
        // error in effect (DOC-A.1-105), so the condition is lifted first or the drain's write would be refused
        // and the line silently lost (kb/Work PB1541).
        _permanentError = null;
        drain();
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
    /// <para><paramref name="presence"/> is the base's ONE <see cref="HostFile.Probe"/> answer — an
    /// implementation must never re-ask the host, and must never call <c>File.Exists</c>, whose two-valued
    /// answer is what kb/Work PB323 was. For every mode but OUTPUT it is <see cref="FilePresence.Present"/> or
    /// <see cref="FilePresence.Absent"/> only: GR3 has already turned <see cref="FilePresence.Unauthorized"/>
    /// into '37' above, so a Table-18 arm may read it as a plain two-state answer. OUTPUT can still see
    /// Unauthorized, and ignores it — GR18 makes OUTPUT a creation that does not consult presence.</para></summary>
    protected abstract string OpenCore(FileOpenMode mode, FilePresence presence);

    /// <summary>The organization-specific CLOSE body (flush/persist/dispose); returns the resulting status.
    /// <see cref="Close"/> clears <see cref="ModeKnown"/> after it, whatever its outcome (§2023:9.1.4), so no body does.</summary>
    protected abstract string CloseCore();

    /// <summary>⛔ ISO §2023:12.4.5.14.3 GR1 — the number of input-output areas this connector allocates: the RESERVE
    /// clause's integer-1, set by the emitter right after registration for exactly the files whose file control entry
    /// writes the clause (kb/Work PB643, the <see cref="NationalRecordArea"/> pattern), else
    /// <see cref="HostFile.ImplementorInputOutputAreas"/>. Each organization spends it through
    /// <see cref="HostFile.InputOutputAreaBuffer"/> when its OPEN takes its streams, so it is read at every OPEN
    /// and never cached.</summary>
    public int InputOutputAreas { get; internal set; } = HostFile.ImplementorInputOutputAreas;

    /// <summary>⛔ The X3.23-1985 RERUN clause's integer-1 RECORDS form for this file (§1985:VII.2.12.4 GR2d), set by the
    /// emitter right after registration for exactly the files an I-O-CONTROL RERUN clause names with that phrase
    /// (the <see cref="InputOutputAreas"/> pattern; kb/Work PB5198), else null.</summary>
    internal RerunRecordsPoint? RerunRecords { get; set; }

    private long _recordsSinceOpen;

    /// <summary>⛔ THE ONE COUNT OF A PROCESSED RECORD, asked at the terminal of every READ, WRITE, REWRITE and DELETE of
    /// every organization (the READ terminals through <see cref="ReadSucceeded"/>, the others at their public entry
    /// or their one success return), and the ONE WRITER of rerun information (§1985:VII.2.12.4 GR1 b, GR2 d: "the rerun
    /// information is written on the device specified by implementor-name-1 … whenever integer-1 records of file-name-2
    /// have been processed"). A statement that completed successfully (an I-O status of class '0', §2023:9.1.13.1) is a
    /// record processed; the count is per OPEN. A device the host refuses to write (an I-O failure or an insufficient
    /// authority) is the file's own I-O status '30', as a record the medium refuses is (§2023:9.1.13.6 GR1: "A permanent
    /// error exists and no further information is available concerning the input-output operation"; item 6 b's '37' is
    /// stated of OPEN and DELETE FILE alone): the rerun information that was promised is not on the device, and the program
    /// is told. Returns <paramref name="status"/>, or the refusal.</summary>
    private protected string RecordProcessed(string status)
    {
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

    // ── Record-area shaping ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>⛔ §2023:14.9.30.4 GR15's RECORD-AREA CATEGORY — true when the record area is "specified implicitly or
    /// explicitly as national", set by the emitter right after registration for exactly those files (kb/Work
    /// PB327). It decides which SPACE the short-record pad below uses, and nothing else. It is a property of the
    /// FD's record description, not of the physical file, so it is declared once per connector rather than
    /// re-derived per read.</summary>
    public bool NationalRecordArea { get; internal set; }

    /// <summary>⛔ THE FD's RECORD CLAUSE CARRIES A DEPENDING PHRASE — set by the emitter right after registration for
    /// exactly those files (kb/Work PB1191), the <see cref="NationalRecordArea"/> pattern. §2023:14.9.51.4 GR21 strips a
    /// line sequential record's trailing spaces only for a file description "not containing a RECORD clause with the
    /// DEPENDING phrase"; GR22 says such a record is transferred at data-name-1's length, spaces included. So a
    /// connector with this property never trims (<see cref="TrimRecordEnd"/>).</summary>
    public bool RecordLengthFromDepending { get; internal set; }

    /// <summary>⛔ THE FILE'S §2023:13.18.13 CODE-SET CONVERSION, or null for the native character set — §2023:13.18.13.4
    /// GR7, "<i>If the CODE-SET clause is not specified, the native character set is assumed for data on the
    /// external media</i>". Set by the emitter right after registration for exactly the files whose CODE-SET
    /// clause names a coded character set that is not the whole native one-byte channel under the identity — a
    /// translated code (EBCDIC) or a smaller set (ISO/IEC 646: STANDARD-1, STANDARD-2, ASCII) — the
    /// <see cref="NationalRecordArea"/> pattern. GR2 makes it a property established at OPEN and constant for
    /// the connector, so it is declared once rather than re-derived per record.</summary>
    public CodeSetConversion? CodeSet { get; internal set; }

    /// <summary>True for a LINE SEQUENTIAL file — a TEXT file, whose default encoding is UTF-8 (<see cref="MediumEncoding"/>).</summary>
    protected virtual bool LineSequential => false;

    /// <summary>⛔ THE FILE'S ENCODING — an attribute of the FILE, carried by its connector (owner decision kb/Work R51
    /// item 3; design <c>FILES_DESIGN.md</c> D29; kb/Work PB1760): a CODE-SET clause selects its alphabet's
    /// coded character set (§2023:13.18.13.4 GR6); otherwise a LINE SEQUENTIAL file is UTF-8 text and every other file is
    /// one byte per character position under the storage-byte law (ISO/IEC 8859-1, HIGH-VALUE the byte 0xFF —
    /// DOC-A.1-31). Derived, never stored, so it cannot disagree with the two facts it is made of.</summary>
    public MediumEncoding MediumEncoding =>
        CodeSet is not null ? MediumEncoding.CodeSet : LineSequential ? MediumEncoding.Utf8 : MediumEncoding.SingleByte;

    /// <summary>⛔ GR6 a — the NATIVE form of a record image just taken off the storage medium, decoded by the file's
    /// <see cref="MediumEncoding"/>. Every physical read of record data passes through here; see
    /// <see cref="CodeSetConversion"/> for why the framing around the record does not.</summary>
    protected string FromMedium(string mediumImage) => MediumEncoding is MediumEncoding.Utf8
        ? LineSequentialEncoding.FromChannel(mediumImage, NationalRecordArea)
        : FileCharacterSet.FromChannel(mediumImage, CodeSet);

    /// <summary>⛔ GR6 b — the STORAGE-MEDIUM form of a record image about to be written, encoded by the file's
    /// <see cref="MediumEncoding"/>. Every physical write of record data passes through here.
    /// <para>⛔ <paramref name="national"/> is the category of the record being SENT (§2023:14.9.51.4 GR21 / GR22: "If
    /// record-name-1 is specified implicitly or explicitly as national …"), never the connector's area category —
    /// an FD with a national and an alphanumeric record description writes each as what it is (kb/Work PB1191).</para></summary>
    protected string ToMedium(string nativeImage, bool national) => MediumEncoding is MediumEncoding.Utf8
        ? LineSequentialEncoding.ToChannel(nativeImage, national)
        : FileCharacterSet.ToChannel(nativeImage, CodeSet);

    /// <summary>⛔ THE BYTES A RECORD IMAGE OCCUPIES ON THE MEDIUM — <see cref="ToMedium"/>'s length, but TOTAL, so a
    /// size rule that is stated before a character-set rule can be tested before it (§2023:14.9.35.4 GR17b before d);
    /// kb/Work PB2834). A UTF-8 file counts through <see cref="LineSequentialEncoding.ChannelLength"/>; every other
    /// encoding is one channel unit per character (<see cref="FileCharacterSet.ToChannel"/> maps character for
    /// character), so a character the file's coded character set has no image for still takes the one byte any
    /// image of it would.</summary>
    private protected int MediumLength(string nativeImage, bool national) => MediumEncoding is MediumEncoding.Utf8
        ? LineSequentialEncoding.ChannelLength(nativeImage, national)
        : nativeImage.Length;

    /// <summary>⛔ THE ONE ANSWER TO "can this record be written in the file's coded character set?" for every
    /// organization's WRITE and REWRITE (owner decision kb/Work R47; Annex A.1 item 31; kb/Work PB690, PB1150,
    /// PB1542): true when the record holds a character with no image in the FILE'S coded character set — with no
    /// <see cref="CodeSet"/>, the ISO/IEC 8859-1 file character set
    /// (<see cref="FileCharacterSet.HasCharacterWithoutByteImage"/>); with one, the CODE-SET alphabet's own set,
    /// because §2023:13.18.13.4 GR6 b replaces "<i>each native coded character in the record … with its associated coded
    /// character as defined in the alphabet being used</i>" and a character with no associated coded character
    /// cannot be replaced (<see cref="CodeSetConversion.HasCharacterWithoutImage"/>). The statement is then
    /// unsuccessful before anything reaches the medium: '91' (<see cref="FileStatusCode.CharacterWithoutByteImage"/>)
    /// for a record sequential, report, relative or indexed file — decided HERE, at the output statement, even for
    /// an indexed or relative store that reaches the medium only at CLOSE, so the persist can never meet a record
    /// it cannot encode; a line sequential file reaches '71' first, through its own character set, which excludes
    /// the same characters (<c>SequentialConnector.RecordAreaOutsideLineCharacterSet</c>).</summary>
    protected bool RecordHasCharacterWithoutByteImage(ReadOnlySpan<char> record) =>
        CodeSet?.HasCharacterWithoutImage(record) ?? FileCharacterSet.HasCharacterWithoutByteImage(record);

    /// <summary>Pad/truncate to the record width — the record-AREA image a READ makes available (a shorter
    /// varying record space-fills the area; its true length is <see cref="LastReadLength"/>).
    /// <para>⛔ A NATIONAL RECORD AREA PADS WITH THE NATIONAL SPACE (ISO §2023:14.9.30.4 GR15 — "If the record-area
    /// associated with file-name-1 is specified implicitly or explicitly as national, a trailing space is defined
    /// to be the national space character"; kb/Work PB327). This channel carries one CHARACTER per BYTE, and a
    /// national space is the two bytes 0x00 0x20 (§2023:13.18.60.4 GR8 leaves the size to the implementor — D-N1 pins
    /// two, UTF-16BE), so the pad is written as the pair, aligned to the AREA's own even byte boundary: the
    /// national positions of the area start at even offsets, and an odd short read leaves a half position whose
    /// content §2023:14.9.30.4 GR14/GR15 do not define. Padding the bytes with 0x20 instead would have manufactured
    /// U+2020 characters — the identical trap <c>NationalImage.WriteWindow</c> documents on the write side.</para></summary>
    protected string Fit(string s) => FitRecord(s, RecordWidth, NationalRecordArea);

    /// <summary>⛔ THE ONE RECORD FIT (kb/Work PB327): the alphanumeric fill (§2023:14.9.30.4 GR15: "a trailing space
    /// is defined to be the alphanumeric space character"), or GR15's national one — both
    /// <see cref="RecordFill.Fit"/>, which the SORT/MERGE transfers' own short-record fill shares (kb/Work PB1140).
    /// Every site that pads a record image to a declared span routes through it, so the two fills cannot diverge.
    /// Truncation is identical in both (GR15's over-length arm truncates "on the right to the maximum size", in bytes).
    /// <para>⛔ <paramref name="national"/> says WHICH category the rule being applied keys on, and each caller names
    /// it: the READ side and a record area at rest are the AREA's category (<see cref="NationalRecordArea"/>, GR15
    /// — "the record-area associated with file-name-1"), while a WRITE or REWRITE is keyed on record-name-1
    /// (§2023:14.9.51.4 GR22, §2023:14.9.35.4 GR17c) — its own category, which an FD with both a national and an alphanumeric
    /// record description does not share with the area (kb/Work PB1191).</para></summary>
    protected static string FitRecord(string s, int width, bool national) => RecordFill.Fit(s, width, national);

    /// <summary>⛔ THE RECORD AREA IN ITS ALL-SPACES STATE — what an unsuccessful READ hands back in place of a
    /// record (§2023:14.9.30.4 GR18: its content is then undefined, and the connector offers spaces). It is
    /// <see cref="FitRecord"/> of the empty image, so a NATIONAL record area holds national spaces and never
    /// U+2020 positions a byte-level <c>new string(' ', n)</c> manufactures (kb/Work PB679, the sibling of the key
    /// pad fixed in <see cref="IndexedConnector"/>): ONE pad, ONE trim, keyed on the area's category.
    /// <para>Built once per category and kept (kb/Work PB6530): a string is immutable and the width is fixed for the
    /// connector's life, so every READ that hands back the blank area (and every READ that starts from it) shares
    /// one instance instead of allocating a record-sized string per statement.</para></summary>
    protected string BlankRecordArea()
    {
        bool national = NationalRecordArea;
        if (_blankRecordArea is null || _blankRecordAreaNational != national)
        {
            _blankRecordArea = FitRecord("", RecordWidth, national);
            _blankRecordAreaNational = national;
        }
        return _blankRecordArea;
    }

    /// <summary>The kept <see cref="BlankRecordArea"/> and the area category it was built for.</summary>
    private string? _blankRecordArea;
    private bool _blankRecordAreaNational;

    /// <summary>⛔ THE ONE TRAILING-SPACE TRIM of a record image on the way OUT to a line-oriented stream — the
    /// inverse of <see cref="FitRecord"/>'s pad, and it has to shed the SAME space (kb/Work PB327). A national
    /// record area's trailing space is the national space, the two bytes 0x00 0x20 (§2023:14.9.30.4 GR15;
    /// §2023:13.18.60.4 GR8 / D-N1), so it sheds in PAIRS from the area's own even byte boundary: a plain
    /// <c>TrimEnd()</c> removed only the 0x20 of the last pair and stopped at its 0x00, leaving an odd-length
    /// record with half a national position on disk (measured: `01 L-REC PIC N(5).` holding N"AB" wrote nine
    /// bytes, `00 41 00 42 00 20 00 20 00`).
    /// <para>⛔ <paramref name="national"/> is the category of the record being WRITTEN — §2023:14.9.51.4 GR21: "If
    /// record-name-1 is specified implicitly or explicitly as alphanumeric, a space is defined to be the alphanumeric
    /// space character. If record-name-1 is specified implicitly or explicitly as national, a space is defined to be
    /// the national space character" — and not the connector's area flag: an FD that carries a national record
    /// description AND an alphanumeric one writes each with its own space (kb/Work PB1191).</para></summary>
    protected string TrimRecordEnd(string image, bool national)
    {
        // §2023:14.9.51.4 GR22: a DEPENDING-phrase file keeps the record at data-name-1's length — GR21's strip does not apply.
        if (RecordLengthFromDepending) return image;
        // GR21's "spaces" are the alphanumeric SPACE CHARACTER only — <c>TrimEnd()</c> stripped every Unicode White_Space
        // character too, so a trailing U+00A0 (a member of the line sequential character set, DOC-A.1-115) vanished.
        if (!national) return image.TrimEnd(' ');
        int n = image.Length & ~1;                                  // whole national positions only
        while (n >= 2 && image[n - 2] == '\0' && image[n - 1] == ' ') n -= 2;
        return image[..n];
    }

    /// <summary>⛔ A RECORD SENT TO A FILE OF FIXED-LENGTH RECORDS, in the FIXED FORM those records have (determination
    /// D-FRA (vi); kb/Work PB1562). The sending side of a WRITE / REWRITE hands every connector the same thing — a
    /// variable-length group record's contiguous image with the extent table of its layout. A connector of
    /// VARIABLE-length records frames both (D-FRA (v)); a FIXED connector cannot, because §2023:13.18.43.4 GR6 and §2023:9.1.6
    /// make its records one size and its record type and size fixed attributes that a second program describing
    /// the file with a plain <c>PIC X(n)</c> shares, so it carries the record in the one shape every record of the
    /// file has (<see cref="CobolContiguousLayout.ToFixedForm"/>), and the table, which described the CONTIGUOUS
    /// image, is spent: it is returned null, so nothing downstream frames or keys by it. Asked at the two places a
    /// program's record area enters a connector — the registry's governed WRITE and REWRITE entries, above the
    /// organizations, and <c>IndexedConnector.AreaKey</c> for a key a statement reads from the record area. A record
    /// with no table (a character-window record, a dynamic-length elementary record) comes back as it is — its
    /// <see cref="Fit"/> already is its fixed form — and so does any record sent to a file of variable-length
    /// records.</summary>
    internal (string Image, RecordExtents? Extents) FixedForm(string image, RecordExtents? extents) =>
        !IsVarying && extents?.Layout is { } layout && layout.ToFixedForm(image, extents) is var form
        && !ReferenceEquals(form, image) ? (form, null) : (image, extents);

    /// <summary>The stored image of a record being written: a varying record keeps exactly its declared length
    /// (ISO §2023:13.18.43.4 GR13 — truncate/pad the area image to it); a fixed record fills the record width. Returns
    /// null (→ '44') when a varying length violates the declared bounds (GR14 / §2023:14.9.35.4 GR20).</summary>
    protected string? Stored(string image, int length)
    {
        if (!IsVarying) return Fit(image);
        int len = length >= 0 ? length : image.Length;
        if (len < VaryMin || len > VaryMax) return null;
        return image.Length == len ? image : image.Length > len ? image[..len] : FitRecord(image, len, NationalRecordArea);   // the ONE pad (kb/Work PB679)
    }

    /// <summary>A record about to be stored, with the EXTENT TABLE it was sent with (determination D-FRA (v);
    /// kb/Work PB1053) when <paramref name="stored"/> is still the image that table describes. A record
    /// <see cref="Stored"/> truncated or padded (a RECORD VARYING DEPENDING length, a fixed-length record width)
    /// is no longer the image the variable-length group composed, so it is stored without one — a table that
    /// misdescribed it would place a key, or split the record, at characters that are not there.</summary>
    private protected static StoredFrame Framed(string stored, string image, RecordExtents? extents) =>
        new(stored, stored.Length == image.Length ? extents : null);
}
