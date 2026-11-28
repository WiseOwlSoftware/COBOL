// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ THE OPEN MODE OF ONE FILE CONNECTOR AND THE LOGIC-ERROR STATUSES IT DECIDES (ISO §2023:9.1.4, §2023:9.1.13.7; kb/Work
/// PB2335; docs/rearchitecture/DESIGN-architecture-review.md §8.3, the <c>FileConnector</c> row). Every organization's
/// connector owns one (<see cref="FileConnector.Modes"/>). It holds the three facts the open mode is made of: whether the
/// connector IS in an open mode, the mode it is in (or that an OPEN now executing attempts), and the mode the OPEN or CLOSE
/// statement now executing is scoped to for USE-declarative selection; and it answers <see cref="Transition"/>, the one
/// table of §2023:9.1.13.7 GR1, GR2, GR7, GR8 and GR9: whether an operation may proceed in the current open mode, else the I-O
/// status the statement is unsuccessful with.
/// <para>It sets no I-O status and reaches no medium: the connector assigns the status the machine answers (its one
/// assignment path, <see cref="FileConnector.Status"/>), and a permanent error in effect (§2023:9.1.13.1), which answers
/// before the open mode, is the connector's (<c>PermanentErrorReplay</c>). <c>OpenModeMachineBoundaryDriftTests</c> keeps
/// both true, and keeps the connector free of an open-mode field of its own.</para>
/// </summary>
internal sealed class OpenModeMachine
{
    /// <summary>True while the connector is in an open mode (ISO §2023:9.1.4): set by a success-family OPEN, cleared by ANY
    /// completed CLOSE (§2023:14.9.6.4 GR8; an unsuccessful close does not keep the open mode either, docs/CONFORMANCE.md
    /// DOC-A.1-105). A FAILED OPEN never sets it.
    /// ⛔ ONE bit with ONE job (kb/Work PB140): the file position indicator's "optional file not present" state is the
    /// connector's <c>OptionalAbsent</c> and is NOT part of openness.</summary>
    public bool IsOpen { get; private set; }

    /// <summary>The open mode: the mode the connector is open in while <see cref="IsOpen"/>, and, while an OPEN executes,
    /// the mode it attempts (<see cref="Attempt"/>), which the organization's OPEN body reads for the host access it
    /// takes. Meaningless while the connector is not open and no OPEN executes.</summary>
    public FileOpenMode Mode { get; private set; }

    /// <summary>⛔ THE MODE THE OPEN OR CLOSE STATEMENT NOW EXECUTING IS SCOPED TO (§1985:VII.4.6.4 GR5b–e, §2023:14.9.49.4
    /// GR6b–e: a USE ON INPUT / OUTPUT / I-O / EXTEND procedure is applicable to a file open in that mode "or in the process of being
    /// opened" in it). For an OPEN it is the mode attempted (<see cref="BeginOpen"/>), for a CLOSE the mode the file was open in
    /// when the statement began (<see cref="BeginClose"/>). It is a property of the STATEMENT'S EXECUTION, held apart from the
    /// file's open mode: set before the statement does anything (so an OPEN refused for '41' or '38', and a CLOSE that answers '30',
    /// have it too), kept through the statement's own USE procedure and cleared when the statement ends
    /// (<see cref="EndModeScope"/>), so no later statement finds a mode a failed OPEN or CLOSE left behind (kb/Work PB5200,
    /// PB5261).</summary>
    private FileOpenMode? _statementMode;

    /// <summary>The OPEN statement begins: the mode it attempts is the file's statement mode until <see cref="EndModeScope"/>.</summary>
    internal void BeginOpen(FileOpenMode mode) => _statementMode = mode;

    /// <summary>The CLOSE statement begins: the mode the file is open in (none, for a CLOSE of a file that is not open, which
    /// answers '42') is the statement mode until <see cref="EndModeScope"/>.</summary>
    internal void BeginClose() => _statementMode = IsOpen ? Mode : null;

    /// <summary>The OPEN or CLOSE statement ends, with its USE procedure (if any) run: the file has no statement mode.</summary>
    internal void EndModeScope() => _statementMode = null;

    /// <summary>The OPEN body begins in <paramref name="mode"/>: the mode the organization's OPEN body takes its host access
    /// for. The connector is not open yet; <see cref="Settle"/> decides whether it becomes so.</summary>
    internal void Attempt(FileOpenMode mode) => Mode = mode;

    /// <summary>The OPEN body ended with <paramref name="opened"/> (a success-family status, '00'/'05'/'07'): the connector
    /// is in the attempted open mode, or (a failed OPEN) in no mode at all; the attempt itself stays the statement mode's,
    /// ended with the statement.</summary>
    internal void Settle(bool opened) => IsOpen = opened;

    /// <summary>A completed CLOSE, failed ('30') or not, leaves the connector in no open mode (§2023:9.1.4, §2023:14.9.6.4
    /// GR8; kb/Work PB5261).</summary>
    internal void Closed() => IsOpen = false;

    /// <summary>The open-mode view for USE-declarative mode scoping (§2023:14.9.49.4 GR6b–e): <c>(int)</c> of the mode an
    /// OPEN or CLOSE now executing is scoped to, else of the mode the file is open in; −1 when the file is in neither (before any
    /// OPEN, after a failed OPEN's or any CLOSE's statement has ended).</summary>
    public int OpenModeView => _statementMode is { } scoped ? (int)scoped : IsOpen ? (int)Mode : -1;

    /// <summary>The mode the file IS open in, as an ordinal for USE-declarative mode scoping, −1 when it is not open: the second
    /// view of the open-mode tier. A file "open in the output mode" (§1985:XIII.4.8.4 GR5b, §2023:14.9.49.4 GR6c) is in the
    /// mode of the USE ON OUTPUT procedure even while an OPEN attempts another mode and fails '41' (§2023:14.9.27.4 GR2), so the
    /// tier consults this view when the attempted mode (<see cref="OpenModeView"/>) selects no declarative (kb/Work PB5825).</summary>
    public int OpenedModeView => IsOpen ? (int)Mode : -1;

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
    public FileOpenMode? OpenModeIfOpen => IsOpen ? Mode : null;

    /// <summary>⛔ THE ONE TABLE OF THE OPEN-MODE LOGIC ERRORS (ISO §2023:9.1.13.7): null when <paramref name="operation"/> may
    /// proceed in the current open mode, else the I-O status the statement is unsuccessful with. PURE: it answers and changes
    /// nothing; the caller owns the single status assignment, and a permanent error in effect answers before it
    /// (§2023:9.1.13.1, the connector's).
    /// <list type="bullet">
    /// <item>'41', item 1: "An OPEN statement or a DELETE FILE statement that is attempted for a file connector in an open mode".</item>
    /// <item>'42', item 2: "A CLOSE or UNLOCK statement is attempted for a file connector that is not in an open mode".</item>
    /// <item>'47', item 7: "The execution of a READ or START statement is attempted referencing a file connector that is not open
    /// in the input or I-O mode" (§2023:14.9.30.4 GR2, §2023:14.9.41.4 GR1).</item>
    /// <item>'48', item 8: a WRITE "referencing a file connector that is not open in the correct open mode": a) the extend or
    /// output mode under the sequential access mode, b) the I-O or output mode under the dynamic or random access mode. The
    /// ACCESS MODE alone selects the arm (kb/Work PB325): a random- or dynamic-access connector open in the extend mode is
    /// illegal source (§2023:14.9.27.3 SR2) but a reachable runtime state, and Table 20 leaves its WRITE cell blank.</item>
    /// <item>'49', item 9: "The execution of a DELETE RECORD or REWRITE statement is attempted referencing a file connector that
    /// is not open in the I-O mode" (§2023:14.9.35.4 GR3, §2023:14.9.10.4 GR1).</item>
    /// </list></summary>
    public string? Transition(FileOperation operation) => operation switch
    {
        FileOperation.Open or FileOperation.DeleteFile => IsOpen ? FileStatusCode.FileAlreadyOpen : null,
        FileOperation.Close or FileOperation.Unlock => IsOpen ? null : FileStatusCode.FileNotOpen,
        FileOperation.Read or FileOperation.Start =>
            IsOpen && Mode is FileOpenMode.Input or FileOpenMode.IO ? null : FileStatusCode.ReadNotOpenForInput,
        FileOperation.WriteSequentialAccess =>
            IsOpen && Mode is FileOpenMode.Output or FileOpenMode.Extend ? null : FileStatusCode.WriteNotOpenForOutput,
        FileOperation.WriteRandomOrDynamicAccess =>
            IsOpen && Mode is FileOpenMode.IO or FileOpenMode.Output ? null : FileStatusCode.WriteNotOpenForOutput,
        FileOperation.Rewrite or FileOperation.DeleteRecord =>
            IsOpen && Mode is FileOpenMode.IO ? null : FileStatusCode.DeleteRewriteNotOpenForIO,
        _ => throw new System.Diagnostics.UnreachableException($"no open-mode rule for {operation}"),
    };
}

/// <summary>The input-output operations whose open-mode precondition ISO §2023:9.1.13.7 states
/// (<see cref="OpenModeMachine.Transition"/>). WRITE is two operations because item 8 states its precondition by access mode.</summary>
internal enum FileOperation
{
    /// <summary>An OPEN statement (item 1, '41').</summary>
    Open,
    /// <summary>A DELETE FILE statement (item 1, '41').</summary>
    DeleteFile,
    /// <summary>A CLOSE statement (item 2, '42').</summary>
    Close,
    /// <summary>An UNLOCK statement (item 2, '42').</summary>
    Unlock,
    /// <summary>A READ statement (item 7, '47').</summary>
    Read,
    /// <summary>A START statement (item 7, '47').</summary>
    Start,
    /// <summary>A WRITE statement through a connector of the sequential access mode (item 8 a), '48').</summary>
    WriteSequentialAccess,
    /// <summary>A WRITE statement through a connector of the dynamic or random access mode (item 8 b), '48').</summary>
    WriteRandomOrDynamicAccess,
    /// <summary>A REWRITE statement (item 9, '49').</summary>
    Rewrite,
    /// <summary>A DELETE RECORD statement (item 9, '49').</summary>
    DeleteRecord,
}
