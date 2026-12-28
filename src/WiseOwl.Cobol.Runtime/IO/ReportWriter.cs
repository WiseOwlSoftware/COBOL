// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Verbs;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The run unit's USE BEFORE REPORTING RANGE (ISO/IEC 1989:2023 §2023:14.9.49.4 GR10): "If a GENERATE, INITIATE,
/// or TERMINATE statement is executed within the range of a declarative procedure whose USE statement contains
/// the BEFORE REPORTING phrase, the EC-FLOW-REPORT exception condition is set to exist, the result of the
/// execution of the GENERATE, INITIATE, or TERMINATE statement is unsuccessful, and the state of the report is
/// unchanged."
///
/// <para>The range is the run unit's, not one report's, and not one program's. It is dynamic (the standard's
/// other flow rules read the same way: §2023:14.9.32.4 GR1 makes a RELEASE legal only "within the range of an input
/// procedure being executed by a SORT statement"), and GR10 attaches no element qualifier where its nearest
/// neighbour §2023:14.9.18.4 GR6 attaches one explicitly for EC-FLOW-GLOBAL-GOBACK ("… and that USE statement is
/// specified in the same program as the GOBACK statement"). The standard says "the same program" when it means
/// it; GR10 does not. So a declarative on report R-1 that reaches a GENERATE of a second report (or, through a
/// CALL, a report of another runtime element) is still inside the range, which a per-<see cref="CobolReport"/>
/// flag would miss.</para>
///
/// <para>A depth rather than a bool: §2023:14.9.49.4 GR2's re-entrancy guard blocks re-invocation of an active use
/// procedure, but two different groups' declaratives nest routinely (a control footing presented from inside a
/// detail group's presentation), and only a counter survives that.</para>
/// </summary>
public sealed class ReportFlowState
{
    private int _depth;

    /// <summary>True while control is anywhere inside a USE BEFORE REPORTING declarative procedure.</summary>
    public bool InBeforeReporting => _depth > 0;

    /// <summary>Enter a USE BEFORE REPORTING declarative (§2023:14.9.49.4 GR8, just before the group is produced).</summary>
    public void Enter() => _depth++;

    /// <summary>Leave a USE BEFORE REPORTING declarative. Called from a <c>finally</c>, so a fatal EC thrown out
    /// of the declarative cannot leave the run unit permanently inside the range.</summary>
    public void Exit()
    {
        if (_depth > 0) _depth--;
    }
}

/// <summary>The seven report group types (ISO/IEC 1989:2023 §2023:13.18.57 TYPE clause Format 2). DETAIL,
/// CONTROL HEADING and CONTROL FOOTING are the body groups (§2023:13.18.57.3 SR15): the page-fit machinery applies
/// to them; the heading/footing groups are presented by the RWCS at fixed logical points.</summary>
public enum ReportGroupKind { ReportHeading, PageHeading, ControlHeading, Detail, ControlFooting, PageFooting, ReportFooting }

/// <summary>A report line's LINE clause form (ISO §2023:13.18.35): absolute (<c>LINE n</c>), relative
/// (<c>LINE PLUS n</c>), or (for a repetition of a VERTICALLY repeating entry whose line is relative) the
/// STEP placement of §2023:13.18.38.4 GR12c/GR12d. The <c>NEXT PAGE</c> phrase is not a kind: it is
/// <see cref="ReportGroupLine.NextPage"/> on an absolute (<c>integer-1 ON NEXT PAGE</c>) or relative (the bare
/// <c>ON NEXT PAGE</c> operand) first line.</summary>
public enum ReportLineKind
{
    /// <summary>LINE NUMBER integer-1: the line stands at that page line number (ISO §2023:13.18.35.4 GR5a/GR7a).</summary>
    Absolute,
    /// <summary>LINE PLUS integer-2: integer-2 lines below LINE-COUNTER (GR5b/GR5c/GR7b).</summary>
    Relative,
    /// <summary>A later occurrence of a STEP'd vertically repeating entry: "report lines in successive
    /// occurrences are positioned integer-3 lines vertically beneath the line they occupy in the preceding
    /// occurrence" (ISO §2023:13.18.38.4 GR12d, and GR12c for the one-line form). The datum is the line's anchor
    /// (the page line the FIRST occurrence of this same line landed on) not LINE-COUNTER, because the lines
    /// between them belong to the intervening occurrences. An absolute line needs no kind of its own: its
    /// displaced position is integer-1 + Σ ordinal × integer-3, a compile-time constant.</summary>
    Step,
}

/// <summary>One report line of a report group: its LINE clause and the generated compose method that renders the
/// line's printable items against the program's live state. Composition runs at presentation time, after
/// LINE-COUNTER is set to the line's number (ISO §2023:13.18.35.4 GR6), which is what makes <c>SOURCE IS
/// LINE-COUNTER</c> print the line's own number and every SOURCE an implicit MOVE executed "when the line is
/// printed" (§2023:13.18.53.4 GR1/GR3).</summary>
/// <param name="kind">The form of the LINE clause.</param>
/// <param name="value">The integer of the clause: a line number, a number of lines, or the displacement from the
/// anchor.</param>
/// <param name="compose">Renders the line's printable items.</param>
/// <param name="present">The slot of the line in its group's presence snapshot, or -1 for a line that is always
/// present.</param>
/// <param name="anchor">The number of the line's anchor, or 0 for a line that has none.</param>
/// <param name="relativeBase">The integer-2 a line takes that steps from an anchor nothing has set.</param>
/// <param name="nextPage">Whether the LINE clause has the NEXT PAGE phrase.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed class ReportGroupLine(ReportLineKind kind, int value, Func<string> compose, int present = -1,
    int anchor = 0, int relativeBase = 0, bool nextPage = false)
{
    /// <summary>The line's LINE clause carries the NEXT PAGE phrase (ISO §2023:13.18.35.2 Format 1). The binder sets it
    /// only on a group's first report line (§2023:13.18.35.3 SR7), and the engine reads it only on the group's first
    /// PRESENT line, "Which LINE clause is taken to be the first may depend on the current values of conditions in
    /// PRESENT WHEN clauses" (§2023:13.18.35.4 GR4/GR5): a body group then declares its page fit unsuccessful without a
    /// test (GR4a), and a report footing begins on a new page (GR5a).</summary>
    public bool NextPage { get; } = nextPage;

    /// <summary>Absolute, relative, or a repeating entry's STEP placement (ISO §2023:13.18.35 / §2023:13.18.38.4 GR12).</summary>
    public ReportLineKind Kind { get; } = kind;

    /// <summary>integer-1 (absolute) or integer-2 (relative) of the LINE clause, or, for
    /// <see cref="ReportLineKind.Step"/>, the vertical displacement Σ ordinal × integer-3 from the anchor.</summary>
    public int Value { get; } = value;

    /// <summary>The line's step-anchor slot, 0 for a line that neither seeds nor steps from one (ISO
    /// §2023:13.18.38.4 GR12c/GR12d). A non-Step line with an anchor seeds it with the page line it lands on; a
    /// <see cref="ReportLineKind.Step"/> line reads it. One slot per (report line × undisplaced enclosing
    /// ordinals), so nested repeating entries cannot share a datum.</summary>
    public int Anchor { get; } = anchor;

    /// <summary>A Step line's own written integer-2: used only when its anchor was never seeded because the
    /// first occurrence of this line was absent under a PRESENT WHEN clause (§2023:13.18.41.4 GR2b). There is then no
    /// "preceding occurrence" to measure from, so the first PRESENT occurrence places relatively and becomes the
    /// anchor instead.</summary>
    public int RelativeBase { get; } = relativeBase;

    /// <summary>The generated compose method: the §2023:13.18.53.4 GR1 implicit MOVEs into one line image.</summary>
    public Func<string> Compose { get; } = compose;

    /// <summary>The line's slot in its group's presence snapshot (<see cref="ReportGroup.SetPresence"/>): the
    /// line's PRESENT WHEN chain (ISO §2023:13.18.41 Format 1) AND its enclosing OCCURS … DEPENDING counts (§2023:13.18.38.4
    /// GR13), as the snapshot recorded them before any LINE clause was processed (§2023:13.18.41.4 GR2); −1 =
    /// unconditional. An absent line is processed as though its entry were omitted (GR2b).</summary>
    public int PresentSlot { get; } = present;
}

/// <summary>The three forms of the NEXT GROUP clause (ISO §2023:13.18.37.2): <c>integer-1</c>, <c>{PLUS|+} integer-2</c>
/// and <c>NEXT PAGE [WITH RESET]</c>, "exactly one alternative shall be selected".</summary>
public enum ReportNextGroupKind
{
    /// <summary>NEXT GROUP integer-1: an absolute line number (§2023:13.18.37.3 SR1).</summary>
    Absolute,
    /// <summary>NEXT GROUP PLUS integer-2, a relative vertical distance (SR1; SR2, PLUS and + are synonyms).</summary>
    Relative,
    /// <summary>NEXT GROUP NEXT PAGE: the next group begins a new page.</summary>
    NextPage,
}

/// <summary>A report group's NEXT GROUP clause (ISO §2023:13.18.37): its form, integer-1 / integer-2 (0 for NEXT PAGE),
/// and whether the NEXT PAGE form carries WITH RESET (GR6, PAGE-COUNTER is set to 1 at the next page advance).
/// The engine applies it after the group's last line is printed (GR2), per the group's type (GR3-GR5).</summary>
/// <param name="Kind">The form of the clause.</param>
/// <param name="Value">The line number or the number of lines, 0 for NEXT PAGE.</param>
/// <param name="Reset">Whether the clause has the WITH RESET phrase.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed record ReportNextGroup(ReportNextGroupKind Kind, int Value, bool Reset = false);

/// <summary>One report group (ISO §2023:13.15 report group description entry): its TYPE, name (referenced by GENERATE
/// for a detail, §2023:14.9.16.3 SR1), control level (CH/CF, index into the report's control hierarchy, −1 otherwise),
/// and its report lines in declaration order.</summary>
/// <param name="kind">The type of the group.</param>
/// <param name="name">The name of the group; empty without one.</param>
/// <param name="controlLevel">The 0-based index of the group's control, the most major first, or -1 for a group that belongs
/// to none.</param>
/// <param name="lines">The lines of the group in the order they are written.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed class ReportGroup(ReportGroupKind kind, string name, int controlLevel, ReportGroupLine[] lines)
{
    public ReportGroupKind Kind { get; } = kind;
    public string Name { get; } = name;

    /// <summary>The CH/CF control level: the index into the report's major→minor control list; −1 for
    /// non-control groups (ISO §2023:13.18.16.4 GR1).</summary>
    public int ControlLevel { get; } = controlLevel;

    public ReportGroupLine[] Lines { get; } = lines;

    /// <summary>The lowest line number at which the group can print a line above one it has printed
    /// (<see cref="ReportLinePlacement.LowestReturn"/>).</summary>
    internal long LowestReturn { get; } = ReportLinePlacement.LowestReturn(lines);

    /// <summary>The group can print its first line on the last line of the group before it
    /// (<see cref="ReportLinePlacement.OverwritesPrecedingGroup"/>).</summary>
    internal bool OverwritesPrecedingGroup { get; } = ReportLinePlacement.OverwritesPrecedingGroup(lines);

    /// <summary>The group's ordinal within its report, in report-description order: assigned by
    /// <see cref="CobolReport.AddGroup"/>, which the generated construction calls in that order. It is the key a
    /// statement's USE BEFORE REPORTING selector is asked with (ISO §2023:14.9.49.4 GR4/GR8).
    /// <para>There is no per-group hook. Which declarative runs before a group is produced is not a property of
    /// the group: §2023:14.9.49.4 GR4 ("FORMATS 1 AND 2") selects it from the source element that contains the
    /// statement that caused the group to be produced, and then from the GLOBAL declaratives of its containers,
    /// so one group of a GLOBAL report (§2023:13.18.27) runs different declaratives for a GENERATE written in the
    /// declaring program and for one written in a contained program. The selector therefore travels with the
    /// GENERATE / TERMINATE call.</para></summary>
    public int Index { get; internal set; } = -1;

    /// <summary>ISO §2023:13.18.28.4 GR1: the GROUP INDICATE condition of this detail group: true from an INITIATE
    /// (a), a page advance (b) or a control break (c) until the next GENERATE issued for this group has been
    /// processed. It is per group because the rule is per group ("true only on the first occasion that a
    /// GENERATE is issued for the current detail group after any of the following events") so a GENERATE of
    /// another detail group neither reads nor consumes it. Only <see cref="CobolReport"/> writes
    /// it (through <see cref="ReportGroupPresentation"/>); a non-detail group never holds it, since §2023:13.18.28.3 SR1 admits the clause only in a detail group.</summary>
    internal bool GroupIndicatePending { get => Indicated.Pending; set => Indicated.Pending = value; }

    /// <summary>Where <see cref="GroupIndicatePending"/> is kept: the report's, which <see cref="CobolReport.AddGroup"/> gives the group.</summary>
    internal GroupIndicateCondition Indicated { get; set; } = new();

    /// <summary>The additions this group's processing performs: rolled totals (ISO §2023:13.18.54.4 GR7 a)/b)).
    /// A SUM clause whose addend is data-name-1, an entry of this group, is added into its sum counter "when
    /// the report group description containing data-name-1 is processed" (a), or "during the processing of the current
    /// report group before any of the report group's lines are printed" (b): one event, the start of the group's
    /// processing. The counter belongs to another engine when the SUM entry is in a different report description
    /// (SR4 g)), so each addition carries its target engine; <see cref="CobolReport.AddRolled"/> registers it here and
    /// the group's processing prologue (<see cref="ReportGroupPresentation"/>) performs it.</summary>
    internal List<RolledAddition> Rolled { get; } = [];

    /// <summary>One registration of rolled additions: perform <paramref name="Additions"/> into counter <paramref name="SumId"/> of
    /// <paramref name="Target"/> when the group is processed, unless the addend entry is absent in this
    /// presentation's snapshot at <paramref name="PresentSlot"/> (§2023:13.18.54.4 GR11; −1 = always present).
    /// <paramref name="CrossFoot"/> marks the additions that are the group's own sum-counter arithmetic, the addend is a
    /// sum counter of this group (roll forward) or the counter added into is defined in this group (crossfoot), which
    /// precede the group's USE BEFORE REPORTING declarative (§1985:XIII.3.20.4 GR10 a)/b); §2023:14.9.49.4 GR9b). Any
    /// other addition is a data entry's contribution into another group's counter (a detail's SOURCE added into its
    /// control footing's total): it follows the declarative, which may compute the entry's source.</summary>
    internal readonly record struct RolledAddition(SumCounters Target, int SumId, int PresentSlot, Func<Int128, Int128>[] Additions, bool CrossFoot);

    /// <summary>The group's NEXT GROUP clause (ISO §2023:13.18.37; §2023:13.15.3 SR6, level 1 only), null when none.</summary>
    [GeneratedCodeCallable]
    public ReportNextGroup? NextGroup { get; set; }

    /// <summary>A control heading written with the OR PAGE phrase (ISO §2023:13.18.57.2): "The OR PAGE phrase causes the
    /// associated control heading to be printed in addition after each page advance, following any page heading"
    /// (§2023:13.18.57.4 GR6c). Read by the page advance (<see cref="ReportGroupPresentation.AdvancePage"/>) only; false for every other group.</summary>
    [GeneratedCodeCallable]
    public bool OrPage { get; set; }

    /// <summary>One presence snapshot per group presentation. ISO §2023:13.18.41.4 GR2: "condition-1
    /// of each PRESENT WHEN clause is evaluated before the processing of any LINE clauses for the report group",
    /// and §2023:13.18.38.4 GR13 evaluates an OCCURS … DEPENDING data-name-1 "just before the processing for the first
    /// LINE clause of the report group". Every such test of the group (a line's, a printable item's, a SUM
    /// entry's) is therefore one answer per presentation, recorded here by the generated probe before the page-fit
    /// test and read by the placement, the compose and the sum reset alike. A test that is not
    /// snapshotted would give two answers where GR3 g) has one: a printable item's chain, run inside its compose AFTER the page advance its own group's fit
    /// test causes, would let a page heading's USE BEFORE REPORTING declarative change what the item's already-
    /// evaluated condition says; and a SUM entry's chain, run again at the end of the group, would let the counter
    /// be printed yet not reset, or reset yet not printed.</summary>
    private Action<bool[]>? _presenceProbe;
    private bool[] _presence = [];

    /// <summary>Install the group's generated presence probe and its slot count (see <see cref="_presenceProbe"/>).</summary>
    /// <param name="slots">The number of slots.</param>
    /// <param name="probe">Evaluates the conditions into the slots, true for present.</param>
    [GeneratedCodeCallable]
    public void SetPresence(int slots, Action<bool[]> probe)
    {
        _presence = new bool[slots];
        _presenceProbe = probe;
    }

    /// <summary>Take this presentation's snapshot (ISO §2023:13.18.41.4 GR2 / §2023:13.18.38.4 GR13).</summary>
    internal void SnapshotPresence() => _presenceProbe?.Invoke(_presence);

    /// <summary>Which slots belong to an entry a GROUP INDICATE clause gates, null when the group has none.</summary>
    private bool[]? _indicated;

    /// <summary>Mark the slots whose entries carry a GROUP INDICATE clause: the clause "has the same effect as a PRESENT WHEN clause"
    /// (ISO §2023:13.18.28.4 GR1), and its condition is this group's <see cref="GroupIndicatePending"/>, which the generated probe does not
    /// know. Called after <see cref="SetPresence"/>.</summary>
    /// <param name="slots">The 0-based indexes of the slots.</param>
    [GeneratedCodeCallable]
    public void SetGroupIndicated(int[] slots)
    {
        _indicated = new bool[_presence.Length];
        foreach (int slot in slots) _indicated[slot] = true;
    }

    /// <summary>Whether the entry of slot <paramref name="slot"/> is present as the group stands; −1 is the unconditional slot. The snapshot
    /// holds for the whole presentation. The GROUP INDICATE condition is read as it stands, because a page advance the group's own page-fit test takes
    /// makes it true (§2023:13.18.28.4 GR1 b).</summary>
    internal bool IsPresent(int slot) => IsPresent(slot, GroupIndicatePending);

    /// <summary>The same with the GROUP INDICATE condition the caller gives (<see cref="ReportGroupPresentation.IndicatedWhenPrinted"/>).</summary>
    internal bool IsPresent(int slot, bool indicated) => slot < 0 || _presence[slot] && (indicated || _indicated is not { } marked || !marked[slot]);

    /// <summary>The index of the first line present as the group stands, −1 when there is none.</summary>
    internal int FirstPresentLine()
    {
        for (int i = 0; i < Lines.Length; i++)
            if (IsPresent(Lines[i].PresentSlot)) return i;
        return -1;
    }
}

/// <summary>
/// The per-report Report Writer Control System engine (ISO/IEC 1989:2023 §2023:14.9.16 GENERATE / §2023:14.9.21 INITIATE /
/// §2023:14.9.46 TERMINATE over the §2023:13.18 report description clauses): the entries the
/// emitted code calls (registration, the three statements, SUPPRESS, the counters, the SUM counter images and line
/// composition) over four owned collaborators:
/// <see cref="ReportControlBreaks"/> (the CONTROL hierarchy and its priors), <see cref="PageAdvance"/> (the page model and
/// the print device), <see cref="ReportGroupPresentation"/> (each group's processing and placement) and
/// <see cref="SumCounters"/> (the SUM counters and every addition into them). What the report keeps between statements is its
/// <see cref="ReportState"/>, one for the report however many activations describe it. The statements' order of events
/// (§2023:14.9.21.4, §2023:14.9.16.4 GR4-GR5, §2023:14.9.46.4 GR3) is written here, once; each step is a collaborator's.
/// </summary>
[GeneratedCodeCallable]
public sealed class CobolReport
{
    /// <summary>Build the engine of one report description (the compiler emits one per RD, in <c>__Activate</c>) over the report's
    /// <paramref name="state"/>, which every engine of the report shares (<see cref="ReportState"/>):
    /// <paramref name="pageLimit"/>, <paramref name="heading"/>, <paramref name="firstDetail"/>,
    /// <paramref name="lastControlHeading"/>, <paramref name="lastDetail"/> and <paramref name="footing"/> are the PAGE
    /// clause's regions (§2023:13.18.39.4 GR2, binder-supplied GR3 defaults); <paramref name="paged"/> is whether the
    /// clause is present (GR2a, absent ⇒ one page of indefinite length).</summary>
    /// <param name="state">The state of the report, shared by the elements that describe it.</param>
    /// <param name="name">The report-name.</param>
    /// <param name="fileName">The key of the report file's connector.</param>
    /// <param name="lineWidth">The width of a line of the file, in characters.</param>
    /// <param name="pageWidth">The width of the page, in columns, or <see cref="NoPageWidth"/>.</param>
    /// <param name="paged">Whether the report has a PAGE clause.</param>
    /// <param name="pageLimit">The number of lines of a page.</param>
    /// <param name="heading">The line number of the HEADING phrase.</param>
    /// <param name="firstDetail">The line number of the FIRST DETAIL phrase.</param>
    /// <param name="lastControlHeading">The line number of the LAST CONTROL HEADING phrase.</param>
    /// <param name="lastDetail">The line number of the LAST DETAIL phrase.</param>
    /// <param name="footing">The line number of the FOOTING phrase.</param>
    [GeneratedCodeCallable]
    public CobolReport(ReportState state, string name, string fileName, int lineWidth, int pageWidth, bool paged,
        int pageLimit, int heading, int firstDetail, int lastControlHeading, int lastDetail, int footing)
    {
        _state = state;
        Name = name;
        _lineWidth = lineWidth;
        _pageWidth = pageWidth;
        _fileName = fileName;
        _page = state.Page(fileName, paged, pageLimit, heading, firstDetail, footing);
        _sums = new SumCounters(this, state);
        _controls = new ReportControlBreaks(this, state);
        _presentation = new ReportGroupPresentation(this, state, _page, _sums, _controls, lastControlHeading, lastDetail);
    }

    /// <summary>The report-name (the RD entry's name).</summary>
    public string Name { get; }

    private readonly string _fileName;   // the emit-qualified connector name ("PROG::FILE")
    private readonly int _lineWidth;

    /// <summary>The page width (ISO §2023:13.18.39.4 GR2b/GR5, the PAGE clause's integer-2, else 999), supplied by the
    /// binder: the width §2023:13.18.14.4 GR5 measures a printable item against, in one place. <see cref="NoPageWidth"/> for a
    /// report that has none (COBOL-85).</summary>
    private readonly int _pageWidth;

    /// <summary>The page width of a report that has none: ANSI X3.23-1985 gives a report no page width (§1985:XIII.3.8.2 prints no
    /// width phrase; §1985:XIII.3.2.4 GR2 leaves the line's record to the implementor; DialectBehavior.ReportPageWidth),
    /// so no item ends past it and only the report file's record cuts the line.</summary>
    public const int NoPageWidth = int.MaxValue;

    /// <summary>What the report keeps from one statement to the next. Everything else here is its description over the data of one activation.</summary>
    private readonly ReportState _state;

    // The four collaborators (see the type's summary). The page model is the state's.
    private readonly PageAdvance _page;
    private readonly SumCounters _sums;
    private readonly ReportControlBreaks _controls;

    /// <summary>The identification of the control data items whose subscripts are read at run time (<see cref="SetControlIdentification"/>);
    /// null when every control operand names one data item.</summary>
    private Action? _identifyControls;
    private readonly ReportGroupPresentation _presentation;

    /// <summary>The report's LINE-COUNTER (ISO §2023:8.4.3.15): <see cref="PageAdvance.LineCounter"/>.</summary>
    [GeneratedCodeCallable]
    public long LineCounter => _page.LineCounter;

    /// <summary>The report's PAGE-COUNTER (ISO §2023:8.4.3.15): <see cref="PageAdvance.PageCounter"/>; also set by the
    /// procedure division (<see cref="SetPageCounter"/>).</summary>
    [GeneratedCodeCallable]
    public long PageCounter => _page.PageCounter;

    /// <summary>Assign PAGE-COUNTER from the procedure division (ISO §2023:8.4.3.15.3 SR1, "In the procedure
    /// division, PAGE-COUNTER and LINE-COUNTER may be referenced in any context where an integer data item may
    /// appear", and SR3 subtracts only LINE-COUNTER from the receiving side; §2023:13.18.37.4 GR6's parenthetical
    /// "(unless procedurally altered)" is the standard saying a program assigning page numbers is the intended
    /// use). §2023:8.4.3.15.4 GR1 makes the counter an UNSIGNED integer, so the binder's receiving place carries an
    /// unsigned profile and the value reaching here is already the stored one.</summary>
    /// <param name="value">The new page number.</param>
    [GeneratedCodeCallable]
    public void SetPageCounter(long value) => _page.PageCounter = value;

    /// <summary>The report is in the active state: INITIATEd and not yet TERMINATEd (§2023:14.9.21.4 GR4). Read
    /// by the emitted CLOSE of the report's file: §2023:14.9.6.4 GR5 completes the CLOSE and sets
    /// EC-REPORT-NOT-TERMINATED to exist when any associated report is still active.</summary>
    [GeneratedCodeCallable]
    public bool IsActive => _state.IsActive;

    /// <summary>Register the report's CODE clause (§2023:13.18.12.2): <see cref="ReportGroupPresentation.SetCode"/>.</summary>
    /// <param name="read">Reads the value of the CODE clause's operand.</param>
    [GeneratedCodeCallable]
    public void SetCode(Func<string> read) => _presentation.SetCode(read);

    /// <inheritdoc cref="ReportGroupPresentation.CodeInForce"/>
    [GeneratedCodeCallable]
    public string CodeInForce(int positions) => _presentation.CodeInForce(positions);

    /// <summary>Slot <paramref name="slot"/> of group <paramref name="group"/>'s current presence snapshot: what a
    /// generated compose asks for a conditioned printable item (ISO §2023:13.18.41.4 GR2;
    /// <see cref="ReportGroupPresentation.IsPresent"/>).</summary>
    /// <param name="group">The index of the group in the report.</param>
    /// <param name="slot">The 0-based index of the slot.</param>
    [GeneratedCodeCallable]
    public bool IsPresent(int group, int slot) => _presentation.IsPresent(group, slot);

    /// <summary>The SUPPRESS statement (ISO §2023:14.9.45) of the USE BEFORE REPORTING procedure for the group whose
    /// <see cref="ReportGroup.Index"/> is <paramref name="groupIndex"/>: <see cref="ReportGroupPresentation.SuppressPrinting"/>.</summary>
    /// <param name="groupIndex">The index of the group in the report.</param>
    [GeneratedCodeCallable]
    public void SuppressPrinting(int groupIndex) => _presentation.SuppressPrinting(groupIndex);
    // ── The floating-point prior-control channel (ISO §2023:13.18.16.4 GR3/GR4) ────────────────────
    // GR3 defines a prior control "having the same data description as the corresponding data item", and GR4 a)
    // stores the priors INTO the control items before the control footings print and restores the new current
    // values afterwards: a same-usage copy each way, which §2023:14.9.25.4 GR6c makes a transfer "without change".
    // A CONTROL entry saves its item as a string key, so a floating-point item's key is its bit pattern: the
    // character (DISPLAY) image is a rounded rendering, and restoring through it would hand the program back a
    // value an ulp away from the one it held. The break test compares VALUES (−0 equals +0, as the program's own
    // relation condition answers) and treats an identical bit pattern as equal (a NaN control item that has not
    // changed has not broken).

    /// <summary>The prior-control key of a binary32 control item: its exact bit pattern (8 hex digits).</summary>
    /// <param name="value">The value of the control item.</param>
    [GeneratedCodeCallable]
    public static string FloatControlKey(float value) => BitConverter.SingleToInt32Bits(value).ToString("X8");

    /// <summary>The prior-control key of a binary64 control item: its exact bit pattern (16 hex digits).</summary>
    /// <param name="value">The value of the control item.</param>
    [GeneratedCodeCallable]
    public static string FloatControlKey(double value) => BitConverter.DoubleToInt64Bits(value).ToString("X16");

    /// <summary>The binary32 value a <see cref="FloatControlKey(float)"/> key holds: the restore half.</summary>
    /// <param name="key">The key, as <c>FloatControlKey</c> wrote it.</param>
    [GeneratedCodeCallable]
    public static float FloatControlSingle(string key) =>
        BitConverter.Int32BitsToSingle(int.Parse(key, System.Globalization.NumberStyles.HexNumber));

    /// <summary>The binary64 value a <see cref="FloatControlKey(double)"/> key holds: the restore half.</summary>
    /// <param name="key">The key, as <c>FloatControlKey</c> wrote it.</param>
    [GeneratedCodeCallable]
    public static double FloatControlDouble(string key) =>
        BitConverter.Int64BitsToDouble(long.Parse(key, System.Globalization.NumberStyles.HexNumber));

    /// <summary>The break test of an image-carried NUMERIC control item (§1985:XIII.3.7.4 GR3 a: "the relation test is
    /// for the comparison of two numeric operands"; §2023:8.8.4.2.4): the two saved character images are decoded through
    /// the item's profile and compared by value, so a signed zero equals zero.</summary>
    /// <param name="a">One image.</param>
    /// <param name="b">The other image.</param>
    /// <param name="item">The description of the control item.</param>
    [GeneratedCodeCallable]
    public static bool NumericControlEqual(string a, string b, in NumProfile item) =>
        NumericImage.ParseImage(a, item) == NumericImage.ParseImage(b, item);

    /// <summary>§2023:13.18.16.4 GR3's "equality with the corresponding prior control" for two keys of one floating-
    /// point control item (both from the same <c>FloatControlKey</c> overload, so of one width): equal bit
    /// patterns, or equal values.</summary>
    /// <param name="a">One key.</param>
    /// <param name="b">The other key.</param>
    [GeneratedCodeCallable]
    public static bool FloatControlEqual(string a, string b) =>
        a == b || (a.Length == 8 ? FloatControlSingle(a) == FloatControlSingle(b) : FloatControlDouble(a) == FloatControlDouble(b));

    // ── Registration (generated by the compiler in __Activate, once per program instance) ─────────────────────

    /// <summary>Register a report group into its slot (TYPE-driven; §2023:13.18.57.3 SR13/SR14 cap each slot at one,
    /// diagnosed at bind).</summary>
    /// <param name="g">The group.</param>
    [GeneratedCodeCallable]
    public void AddGroup(ReportGroup g) => _presentation.Add(g);

    /// <summary>Register one CONTROL operand, major→minor order (ISO §2023:13.18.16.4 GR1/GR2; FINAL first).
    /// <paramref name="equal"/> is the program's equality comparison for the item (§2023:12.3.6.4 GR11c; the
    /// control entry's <c>Equal</c>), null when that comparison is code-unit equality.</summary>
    /// <param name="isFinal">Whether the control is FINAL.</param>
    /// <param name="get">Reads the control item, as a string to compare.</param>
    /// <param name="set">Writes a value that <paramref name="get"/> answered back into the item.</param>
    /// <param name="equal">Whether two such values are equal; null compares them character by character.</param>
    [GeneratedCodeCallable]
    public void AddControl(bool isFinal, Func<string> get, Action<string> set, Func<string, string, bool>? equal = null) =>
        _controls.Add(isFinal, get, set, equal);

    /// <summary>Register the identification of the control data items a subscript read at run time selects (COBOL-2002 admits any subscript
    /// on a CONTROL operand, §2002:13.16.15.2 SR3): <paramref name="identify"/> evaluates the subscripts into the variables the control's
    /// get and set delegates read. Each GENERATE and TERMINATE that processes the report runs it as its first act, so its save, test, swap
    /// and restore address one data item (§2002:13.16.15.3 GR3, GR4a; §2002:14.8.42.3 GR3a/GR3d).</summary>
    /// <param name="identify">Evaluates the subscripts.</param>
    [GeneratedCodeCallable]
    public void SetControlIdentification(Action identify) => _identifyControls = identify;

    /// <summary>Register a SUM counter (ISO §2023:13.18.54.4 GR1, one per ENTRY containing a SUM clause).
    /// <paramref name="resetLevel"/> is the RESET control level (GR2; −1 = reset at the end of the group it
    /// prints in); <paramref name="presentSlot"/> is the entry's slot in <paramref name="printedIn"/>'s presence
    /// snapshot (§2023:13.18.41.4 GR3g, absent suppresses the end-of-group reset; −1 = unconditional). The counter's
    /// capacity (GR1's digit count of the entry's PICTURE, past which an addition is the GR3 size error)
    /// is enforced by the store each term's addition ends in, through the counter's own profile.
    /// The addends arrive through <see cref="AddSumTerm"/>, one call per <c>SUM … [UPON …]</c> group.
    /// <para><paramref name="id"/> is the ENTRY occurrence's id within its report description (GR1, the counter's
    /// identity is the entry, never its data-name, a repeating entry has one counter per occurrence
    /// in one contiguous block, see <see cref="SumCounters.SumOccurrence"/>). The compiler emits the registrations in
    /// ordinal order, so the call appends; a gap would mean the emitter and the model disagree about which
    /// entry a counter belongs to, which is exactly the confusion this keying exists to prevent.</para></summary>
    /// <param name="id">The number of the counter in the report.</param>
    /// <param name="resetLevel">The 0-based index of the control at which the counter is set to zero, or -1 for the end of
    /// its group.</param>
    /// <param name="printedIn">The group whose line shows the counter.</param>
    /// <param name="presentSlot">The slot of the entry in that group's presence snapshot, or -1 for one that is always
    /// present.</param>
    [GeneratedCodeCallable]
    public void AddSum(int id, int resetLevel, ReportGroup printedIn, int presentSlot = -1) =>
        _sums.Add(id, resetLevel, printedIn, presentSlot);

    /// <summary>Register one <c>SUM … [UPON …]</c> group of the counter <paramref name="id"/> (ISO §2023:13.18.54.3
    /// SR1, "the SUM keyword may appear more than once"). <paramref name="additions"/> are the additions of that group's addends, one
    /// for each (GR9: "the result is the same as when all the addends were summed separately"), each consistent with the ADD
    /// statement (GR3); <paramref name="uponDetails"/> restricts the accumulation to the named details (GR7 c) 2); null =
    /// every GENERATE for this report, GR7 c) 1).</summary>
    /// <param name="id">The number of the counter in the report.</param>
    /// <param name="additions">The additions, in the order the addends are written: the counter's content before each in, the content after it out.</param>
    /// <param name="uponDetails">The names of the detail groups in the UPON phrase, or null without one.</param>
    [GeneratedCodeCallable]
    public void AddSumTerm(int id, Func<Int128, Int128>[] additions, string[]? uponDetails) =>
        _sums.AddTerm(id, additions, uponDetails);

    /// <summary>A rolled total (ISO §2023:13.18.54.3 SR4, §2023:13.18.54.4 GR6/GR7 a)/b)): register, on the
    /// report <paramref name="source"/> group that contains data-name-1, the addition of its value into counter
    /// <paramref name="sumId"/> of this report, "adding takes place when the report group description containing
    /// data-name-1 is processed" (a), "during the processing of the current report group before any of the report
    /// group's lines are printed" (b). <paramref name="additions"/> is the ADD-consistent addition of the addend's CURRENT
    /// value into the counter's content (GR3), exactly as <see cref="AddSumTerm"/>'s are (several only for the crossfoot of
    /// §1985:XIII.3.19.4 GR9a, whose addends are all read before the counter changes); <paramref name="presentSlot"/>
    /// is the addend entry's slot in <paramref name="source"/>'s presence snapshot: an entry "declared to be absent as
    /// a result of a PRESENT WHEN clause or an OCCURS clause with the DEPENDING phrase … is not added into the sum
    /// counter during the processing of that instance of the report group" (GR11); −1 = unconditional. The source group
    /// may belong to another report's engine (SR4 g)): the group carries its target.</summary>
    /// <param name="source">The group that contains the addend.</param>
    /// <param name="sumId">The number of the counter in this report.</param>
    /// <param name="presentSlot">The slot of the addend's entry in that group's presence snapshot, or -1 for one that is
    /// always present.</param>
    /// <param name="additions">The additions: the counter's content before each in, the content after it out.</param>
    /// <param name="crossFoot">Whether the addend and the counter are in the same group.</param>
    [GeneratedCodeCallable]
    public void AddRolled(ReportGroup source, int sumId, int presentSlot, Func<Int128, Int128>[] additions, bool crossFoot) =>
        source.Rolled.Add(new ReportGroup.RolledAddition(_sums, sumId, presentSlot, additions, crossFoot));

    /// <summary>One SUM group's UPON on a detail of another report (ISO §2023:13.18.54.4 GR7c.2), "whenever any GENERATE
    /// statement is executed for a detail referenced by the UPON phrase", the detail being of a different report
    /// description, SR7 permits only the report-name qualifier to say so): register, on this report's engine, whose
    /// GENERATE of <paramref name="detailName"/> is the event, the additions into counter <paramref name="sumId"/> of
    /// <paramref name="target"/>. A detail named n times in the phrase registers n times: "the adding takes place as
    /// many times as data-name-2 appears" (GR7).</summary>
    /// <param name="detailName">The name of the detail group.</param>
    /// <param name="target">The report that has the counter.</param>
    /// <param name="sumId">The number of the counter in that report.</param>
    /// <param name="additions">The additions, as <see cref="AddSumTerm"/> takes them.</param>
    [GeneratedCodeCallable]
    public void AddGenerateTrigger(string detailName, CobolReport target, int sumId, Func<Int128, Int128>[] additions) =>
        _sums.AddGenerateTrigger(detailName, target._sums, sumId, additions);

    /// <summary>A SUM counter's content as its character image under its GR1 <paramref name="profile"/>: the counter is
    /// a signed USAGE DISPLAY item carried as its image (docs/conformance A.4.11), read by the
    /// generated compose of the printable item the counter is the source of (ISO §2023:13.18.54.4 GR4), by a rolled total,
    /// and by a procedure division statement that names the counter (GR5 + GR12), each through the ordinary
    /// image-carried numeric read (§2023:14.6.13.2 GR2's checked decode included).</summary>
    /// <param name="id">The number of the counter in the report.</param>
    /// <param name="profile">The description of the counter.</param>
    [GeneratedCodeCallable]
    public string SumImage(int id, in NumProfile profile) => _sums.Image(id, profile);

    /// <summary>The image of one occurrence of a repeating SUM entry's counter, selected by a procedure division
    /// subscript (see <see cref="SumCounters.SumOccurrence"/>). An out-of-range subscript reads zero once the
    /// EC-BOUND-SUBSCRIPT condition has been raised, the counter twin of an ordinary table's scratch occurrence
    /// (<c>CobolTable.At</c>).</summary>
    /// <param name="baseId">The number of the counter for the first occurrence.</param>
    /// <param name="extents">The number of occurrences at each level, the outermost first.</param>
    /// <param name="subscripts">The 1-based occurrence numbers, the outermost level first.</param>
    /// <param name="profile">The description of the counter.</param>
    [GeneratedCodeCallable]
    public string SumImage(int baseId, ReadOnlySpan<int> extents, ReadOnlySpan<Occurrence> subscripts, in NumProfile profile) =>
        _sums.Image(baseId, extents, subscripts, profile);

    /// <summary>Alter a SUM counter's content from the procedure division (ISO §2023:13.18.54.4 GR12, "It is
    /// permissible for procedure division statements to alter the content of sum counters"): the image the writing
    /// statement stored through the counter's GR1 profile, kept as stored (<see cref="SumCounter.Store"/>).</summary>
    /// <param name="id">The number of the counter in the report.</param>
    /// <param name="image">The characters stored into the counter.</param>
    /// <param name="profile">The description of the counter.</param>
    [GeneratedCodeCallable]
    public void SetSumImage(int id, string image, in NumProfile profile) => _sums.SetImage(id, image, profile);

    /// <summary>Alter one occurrence of a repeating SUM entry's counter (GR12 over <see cref="SumCounters.SumOccurrence"/>); a
    /// store through an out-of-range subscript is discarded once EC-BOUND-SUBSCRIPT has been raised.</summary>
    /// <param name="baseId">The number of the counter for the first occurrence.</param>
    /// <param name="extents">The number of occurrences at each level, the outermost first.</param>
    /// <param name="subscripts">The 1-based occurrence numbers, the outermost level first.</param>
    /// <param name="image">The characters stored into the counter.</param>
    /// <param name="profile">The description of the counter.</param>
    [GeneratedCodeCallable]
    public void SetSumImage(int baseId, ReadOnlySpan<int> extents, ReadOnlySpan<Occurrence> subscripts, string image,
                            in NumProfile profile) =>
        _sums.SetImage(baseId, extents, subscripts, image, profile);

    /// <summary>ISO §2023:13.18.54.4 GR4: may sum counter <paramref name="id"/> be moved to its printable item? The
    /// generated compose places spaces when it may not (<see cref="SumCounters.Presentable"/>).</summary>
    /// <param name="id">The number of the counter in the report.</param>
    [GeneratedCodeCallable]
    public bool SumPresentable(int id) => _sums.Presentable(id);

    /// <summary>The repetition count of a report writer OCCURS … DEPENDING entry (ISO §2023:13.18.38.4 GR13): "If the
    /// value of data-name-1 is not in the range integer-1 to (integer-2 - 1), the report group is processed as though
    /// the OCCURS clause had been written without the TO and DEPENDING phrases. If the value of data-name-1 is in the
    /// range integer-1 to (integer-2 - 1), the OCCURS clause has the same effect as an OCCURS clause with no TO or
    /// DEPENDING phrases and with an integer-2 equal to the current value of data-name-1." The one evaluation of that
    /// sentence: the per-repetition presence test and a table(ALL) argument over a repeating sum counter both call
    /// it.</summary>
    /// <param name="value">The value of data-name-1.</param>
    /// <param name="minOccurs">The integer-1 of the clause.</param>
    /// <param name="maxOccurs">The integer-2 of the clause.</param>
    [GeneratedCodeCallable]
    public static int DependingCount(int value, int minOccurs, int maxOccurs) =>
        value >= minOccurs && value <= maxOccurs - 1 ? value : maxOccurs;

    // ── VARYING (ISO §2023:13.18.64.4) ──────────────────────────────────────────────────────────────────────────────

    /// <summary>A VARYING FROM or BY value (ISO §2023:13.18.64.4 GR3 a)/b)) as the INTEGER GR1 makes the counter:
    /// "an independent temporary integer data item that shall be large enough to contain the maximum expected
    /// value", so the carrier is <see cref="Int128"/>, the widest native fixed-point carrier. A
    /// fixed-point value arrives unscaled at <paramref name="scale"/>. When it has a nonzero fraction, GR5 applies:
    /// "the EC-REPORT-VARYING exception condition is set to exist, the execution of the INITIATE, GENERATE, or
    /// TERMINATE statement is unsuccessful, and the content of the print line is undefined", raised here (fatal,
    /// >>TURN-gated); with checking off the value's integer part is returned, one of the contents GR5 leaves
    /// undefined.</summary>
    /// <param name="unscaled">The value's digits as an integer.</param>
    /// <param name="scale">How many of those digits are fraction digits.</param>
    /// <param name="detail">The item and the statement, with the rule; the text of the message.</param>
    [GeneratedCodeCallable]
    public static Int128 VaryingInteger(Int128 unscaled, int scale, string detail)
    {
        Int128 whole = VaryingCounters.Integer(unscaled, scale, out bool integral);
        if (!integral) RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportVarying, detail);
        return whole;
    }

    /// <summary>The <see cref="VaryingInteger(Int128, int, string)"/> arm for a floating-point value (a VARYING
    /// expression over a float operand, or a transcendental function): GR5's noninteger test is on the value
    /// itself, and a non-finite value is not an integer either.</summary>
    /// <param name="value">The value.</param>
    /// <param name="detail">The item and the statement, with the rule; the text of the message.</param>
    [GeneratedCodeCallable]
    public static Int128 VaryingInteger(double value, string detail)
    {
        Int128 whole = VaryingCounters.Integer(value, out bool integral);
        if (!integral) RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportVarying, detail);
        return whole;
    }

    /// <summary>The <see cref="VaryingInteger(Int128, int, string)"/> arm for a standard-decimal intermediate
    /// (ARITHMETIC IS STANDARD-DECIMAL, §2023:11.9.5.2 GR3): the value is an integer exactly when truncating it and
    /// rounding it away from zero land on the same integer.</summary>
    /// <param name="value">The value.</param>
    /// <param name="detail">The item and the statement, with the rule; the text of the message.</param>
    [GeneratedCodeCallable]
    public static Int128 VaryingInteger(CobolDec value, string detail)
    {
        Int128 whole = VaryingCounters.Integer(value, out bool integral);
        if (!integral) RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportVarying, detail);
        return whole;
    }

    // ── INITIATE (ISO §2023:14.9.21.4) ──────────────────────────────────────────────────────────────────────────────

    /// <summary>INITIATE this report (ISO §2023:14.9.21.4 GR1): sum counters ← 0 and their size error indicators
    /// unset (GR1a), LINE-COUNTER ← 0 (GR1b),
    /// PAGE-COUNTER ← 1 (GR1c); the report becomes active (GR4). GR2: an INITIATE of an active report raises
    /// EC-REPORT-ACTIVE and has no other effect. GR3: the file is not opened here, it must already be open in the
    /// output or the extend mode, and when it is not, EC-REPORT-FILE-MODE is raised and no action is taken on the
    /// report. §2023:14.9.49.4 GR10 outranks both: inside a USE BEFORE REPORTING range the statement is unsuccessful
    /// (EC-FLOW-REPORT) and the report's state is unchanged. All three raises are >>TURN-gated; all three returns
    /// are unconditional, because the standard states each lenient outcome outright.</summary>
    [GeneratedCodeCallable]
    public void Initiate()
    {
        // §2023:14.9.49.4 GR10: inside a USE BEFORE REPORTING range the statement is unsuccessful and the state of
        // the report is unchanged. The RETURN is unconditional: GR10 states that outcome outright, so it holds
        // whether or not EC-FLOW-REPORT checking is enabled; only the RAISE is gated (§2023:14.6.13.1.1).
        if (RunUnit.Current.ReportFlow.InBeforeReporting)
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.FlowReport, $"INITIATE {Name}: executed within the range of a USE BEFORE "
                + "REPORTING declarative procedure (ISO §2023:14.9.49.4 GR10)");
            return;
        }
        if (_state.IsActive)   // §2023:14.9.21.4 GR2: "the execution of the INITIATE statement has no other effect"
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportActive, $"INITIATE {Name}: the report is already in the active state "
                + "(ISO §2023:14.9.21.4 GR2)");
            return;
        }
        // §2023:14.9.21.4 GR3, "the INITIATE statement may be executed only if the corresponding file connector is
        // open in the extend mode or the output mode. If the file connector is not open in the output or extend
        // mode, the EC-REPORT-FILE-MODE exception condition is set to exist and no action is taken on the
        // report." This is the detection half of §2023:14.9.27.4 GR7 ("The OPEN statement for a report file connector
        // shall be executed before the execution of an INITIATE statement that references a report-name that is
        // associated with file-name-1"); the other half, that nothing opens a report file connector implicitly,
        // holds by construction. OpenModeIfOpen, NOT OpenModeOf: the §2023:14.9.49.4 GR6b view also answers with the
        // mode an OPEN now executing is attempting, and an INITIATE in the USE procedure of an unsuccessful OPEN OUTPUT must not proceed.
        if (CobolFile.OpenModeIfOpen(_fileName) is not (FileOpenMode.Output or FileOpenMode.Extend))
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportFileMode, $"INITIATE {Name}: the report's file connector is not open in "
                + "the output or the extend mode (ISO §2023:14.9.21.4 GR3 / §2023:14.9.27.4 GR7)");
            return;   // "no action is taken on the report" - no counter resets, no activation
        }
        _sums.ResetAll();                              // GR1a: "All sum counters and all size error indicators are set to zero"
        _page.Initiate();                              // GR1b, GR1c: LINE-COUNTER 0, PAGE-COUNTER 1, an empty page
        _state.IsActive = true;                          // GR4
        _state.Started = false;
        _presentation.ArmGroupIndicate();              // §2023:13.18.28.4 GR1a: every detail's next GENERATE indicates
        _controls.ClearPriors();                       // priors are saved by the first GENERATE (§2023:13.18.16.4 GR3)
    }

    // ── GENERATE (ISO §2023:14.9.16.4) ─────────────────────────────────────────────────────────────────────────────

    /// <summary>GENERATE one detail (<paramref name="detailName"/>) (summary reporting is <see cref="GenerateSummary"/>, §2023:14.9.16.4 GR2,
    /// the same processing with no detail printed). First GENERATE (GR4): RH once → PH → CHs major→minor → detail.
    /// Subsequent (GR5): on a control break, CFs minor→break then CHs break→minor (GR5a / §2023:13.18.16.4 GR4), then
    /// the detail. Body groups page-fit per §2023:13.18.35.4 GR4 (the chronologically first since INITIATE exempt);
    /// an unsuccessful fit page-advances per GR6 (PF → physical advance → PAGE-COUNTER → LINE-COUNTER ← 0 → PH).
    /// GR7: a GENERATE for an inactive report raises EC-REPORT-INACTIVE and does nothing; §2023:14.9.49.4 GR10: one
    /// executed inside a USE BEFORE REPORTING range raises EC-FLOW-REPORT, is unsuccessful, and leaves the state
    /// of the report unchanged.</summary>
    /// <param name="detailName">The name of the detail group, or null for none.</param>
    /// <param name="beforeReporting">Runs the USE BEFORE REPORTING procedure for the report group whose index it receives,
    /// and answers how it ended (<see cref="DispatchResult"/>); null when the report has no such procedure.</param>
    [GeneratedCodeCallable]
    public void Generate(string? detailName, Func<int, int>? beforeReporting = null) =>
        GenerateWith(detailName, printDetail: true, beforeReporting);

    /// <summary>GENERATE report-name: summary reporting (§2023:14.9.16.4 GR2: "the same processing as for a GENERATE
    /// data-name statement for the same report, except that no detail is printed"). <paramref name="detailName"/> is the
    /// detail group the report has when it has exactly one (§1985:XIII.3.20.4 GR11, "as though a GENERATE data-name
    /// statement were being executed"): its SUM ... UPON subtotalling is performed and the detail is
    /// processed, its USE BEFORE REPORTING procedure runs (§1985:XIII.3.20.4 GR11b), but its
    /// presentation is not. Null for a report with no single named detail.</summary>
    /// <param name="detailName">The name of the detail group, or null for none.</param>
    /// <param name="beforeReporting">Runs the USE BEFORE REPORTING procedure for the report group whose index it receives,
    /// and answers how it ended (<see cref="DispatchResult"/>); null when the report has no such procedure.</param>
    [GeneratedCodeCallable]
    public void GenerateSummary(string? detailName, Func<int, int>? beforeReporting = null) =>
        GenerateWith(detailName, printDetail: false, beforeReporting);

    private void GenerateWith(string? detailName, bool printDetail, Func<int, int>? beforeReporting)
    {
        var saved = _presentation.BeginStatement(beforeReporting);
        try { GenerateCore(detailName, printDetail); }
        finally { _presentation.EndStatement(saved); }
    }

    private void GenerateCore(string? detailName, bool printDetail)
    {
        // §2023:14.9.49.4 GR10: see Initiate: unsuccessful, report state unchanged, the raise gated by checking.
        if (RunUnit.Current.ReportFlow.InBeforeReporting)
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.FlowReport, $"GENERATE for report {Name}: executed within the range of a USE "
                + "BEFORE REPORTING declarative procedure (ISO §2023:14.9.49.4 GR10)");
            return;
        }
        // §2023:14.9.16.4 GR7: "shall be in the active state. If it is not, the EC-REPORT-INACTIVE exception
        // condition is set to exist, if it is enabled."
        if (!_state.IsActive)
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportInactive, $"GENERATE for report {Name}: the report is not in the active "
                + "state (ISO §2023:14.9.16.4 GR7)");
            return;
        }
        // §2002:13.16.15.3 GR3/GR4a: the save, the test, the swap and the restore address the control data items identified once, here.
        _identifyControls?.Invoke();
        if (!_state.Started)
        {
            _state.Started = true;
            _presentation.EvaluateCode();   // §2023:13.18.12.4 GR3: for the first body group; the headings that precede it carry the value
            // GR4a: the report heading, exactly once; GR4b / GR6: the page heading precedes the chronologically first body group.
            _presentation.PresentOpeningHeadings();
            // §2023:13.18.16.4 GR3: the first GENERATE saves each control item in its prior control.
            _controls.SavePriors();
            // GR4c: control headings, major → minor.
            _presentation.PresentControlHeadings(0);
        }
        else if (_controls.Count > 0 && _controls.DetectBreakLevel() is { } breakLevel)
        {
            // §2023:14.9.16.4 GR5a / §2023:13.18.16.4 GR4a: save current values, restore the prior values so the ending
            // groups' CFs (and any reference to a control item while they print) see the pre-break contents,
            // print CFs minor→break, then restore the new current values and print CHs break→minor.
            _presentation.ArmGroupIndicate();   // §2023:13.18.28.4 GR1c: a control break re-arms every detail group
            var current = _controls.SaveCurrentRestorePriors();
            bool adopted = false;
            try
            {
                _controls.InFootingPhase(current, () => ProcessControlFootings(breakLevel));
                _controls.AdoptCurrent(current);   // GR4a tail: new current values become the priors
                adopted = true;
            }
            finally
            {
                // A RESUME in a declarative a footing performed ended the GENERATE (ReportGroupPresentation.RunBeforeReporting),
                // or a fatal condition left it: the program's control items get their own values back and keep the old priors
                // (docs/conformance/3/D-RESUME-BEFORE-REPORTING.md).
                if (!adopted) _controls.RestoreCurrent(current);
            }
            _presentation.PresentControlHeadings(breakLevel);
        }

        // SUM accumulation (§2023:13.18.54.4 GR7c): on every GENERATE for the report (GR7c1) or, with UPON, on a
        // GENERATE of a named detail (GR7c2), AFTER the control-break processing, so a control footing printed
        // above showed the ended group's total (its reset happened at the end of its printing, GR2).
        _sums.AccumulateOnGenerate(detailName);

        if (detailName is null || !_presentation.TryDetail(detailName, out var detail)) return;
        if (!printDetail)
        {
            // GR2, summary reporting is "the same processing as for a GENERATE data-name statement for the same report,
            // except that no detail is printed": the sole detail is processed (§2023:14.9.49.4 GR9 runs its USE BEFORE
            // REPORTING procedure "on each occasion that the named report group is processed"; §1985:XIII.3.20.4 GR11b
            // runs it, and GR11 d) ends the processing there), so it takes the one group prologue, its own sum
            // additions, the declarative, its end-of-group reset, and no presentation.
            _presentation.ProcessWithoutPrinting(detail);
        }
        // GR4d / GR5b: the specified detail.
        bool presented = printDetail && _presentation.PresentBody(detail);
        // §2023:13.18.28.4 GR1: this GENERATE was the "first occasion that a GENERATE is issued for the current
        // detail group" since the last event, whether or not the group printed: a SUPPRESS (§2023:14.9.45) or an
        // all-absent PRESENT WHEN leaves the GENERATE issued all the same, and so does the report-name form, whose processing is the
        // data-name form's (§2023:14.9.16.4 GR2), so that a sum of indicated items has one value in both. Consumed only AFTER the
        // presentation, because the page advance of this group's own page-fit test (§2023:13.18.35.4 GR4) is an
        // event b) that precedes its lines and must re-arm the condition they read. §1985:XIII.3.13.4 GR1 keys it to the
        // first presentation of the group, so at --std 85 a group that did not present leaves it owed
        // (DialectBehavior.GroupIndicateConsumedByIssuedGenerate).
        if (presented || DialectBehaviors.IsActive(DialectBehavior.GroupIndicateConsumedByIssuedGenerate, Edition))
            detail.GroupIndicatePending = false;
    }

    /// <summary>The one CONTROL-FOOTING SEQUENCE: a control break at <paramref name="breakLevel"/> (§2023:14.9.16.4
    /// GR5 a)) and TERMINATE's "as though a control break has been sensed in the most major control data item"
    /// (§2023:14.9.46.4 GR3b, <paramref name="breakLevel"/> 0) both process the footings minor → break level. Each
    /// level is processed whether or not a control footing is declared for it, because §2023:13.18.54.4 GR2 resets a
    /// RESET ON counter "at the end of the processing of the control footing for the specified level of control.
    /// If no such control footing is defined, it is assumed to be present and to consist of a 01-level entry
    /// alone": the reset belongs to the level, and is not keyed on a presented CF group, which would leave a
    /// level with no CF never resetting its counters. §2023:13.18.37.4 GR1, only the footing AT the break level applies
    /// its NEXT GROUP clause ("no effect when it is specified in a control footing that is at a level other than
    /// the highest level at which the control break is detected").</summary>
    private void ProcessControlFootings(int breakLevel)
    {
        for (int i = _controls.Count - 1; i >= breakLevel; i--)
        {
            _presentation.PresentControlFooting(i, applyNextGroup: i == breakLevel);
            // GR2: the end of the processing of level i's control footing, declared or assumed. The RESET ON
            // entry's own PRESENT WHEN is not asked here: GR10's "not reset to zero for the current instance of the
            // report group" speaks of the group the entry is IN, and §2023:13.18.54.3 SR8 keeps that group from being
            // this footing (an entry in a control footing: "its level of control shall be a lower level than that
            // of data-name-3").
            _sums.ResetLevel(i);
        }
    }

    // ── TERMINATE (ISO §2023:14.9.46.4) ────────────────────────────────────────────────────────────────────────────

    /// <summary>TERMINATE this report (ISO §2023:14.9.46.4). GR1: inactive → EC-REPORT-INACTIVE, the statement is
    /// unsuccessful. §2023:14.9.49.4 GR10: inside a USE BEFORE REPORTING range → EC-FLOW-REPORT, unsuccessful, the
    /// state of the report unchanged.
    /// GR2: with NO GENERATE since INITIATE, no report group is processed at all, the sole effect is
    /// active→inactive. GR3: otherwise the control items revert to their prior values (GR3a), each control
    /// footing prints minor→major as though a most-major break occurred (GR3b), the page footing of the last
    /// page prints (§2023:13.18.57.4 GR6, every page's last group; "immediately followed by the report footing"),
    /// the report footing prints (GR3c), and the control items are restored (GR3d). GR6: the file is not closed.</summary>
    /// <param name="beforeReporting">Runs the USE BEFORE REPORTING procedure for the report group whose index it receives,
    /// and answers how it ended (<see cref="DispatchResult"/>); null when the report has no such procedure.</param>
    [GeneratedCodeCallable]
    public void Terminate(Func<int, int>? beforeReporting = null)
    {
        var saved = _presentation.BeginStatement(beforeReporting);   // see GenerateWith
        try { TerminateCore(); }
        finally { _presentation.EndStatement(saved); }
    }

    private void TerminateCore()
    {
        // §2023:14.9.49.4 GR10: see Initiate: unsuccessful, report state unchanged, the raise gated by checking.
        if (RunUnit.Current.ReportFlow.InBeforeReporting)
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.FlowReport, $"TERMINATE {Name}: executed within the range of a USE BEFORE "
                + "REPORTING declarative procedure (ISO §2023:14.9.49.4 GR10)");
            return;
        }
        if (!_state.IsActive)   // GR1: "the execution of the statement is unsuccessful"
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportInactive, $"TERMINATE {Name}: the report is not in the active state "
                + "(ISO §2023:14.9.46.4 GR1)");
            return;
        }
        if (_state.Started)       // GR2: no GENERATE ⇒ no group processing of any kind
        {
            // §2002:14.8.42.3 GR3a/GR3d: the prior values go into, and the values at the start of the statement come back to, the control
            // data items identified once, here.
            _identifyControls?.Invoke();
            // §2023:13.18.37.4 GR4a: an absolute NEXT GROUP whose integer-1 went into the save location "will have no
            // effect at all if a TERMINATE is next executed for the report": the save location is discarded and
            // LINE-COUNTER is what the group's own last line left it, so the control footings below neither take
            // the forced page advance nor the save-location placement.
            // §1985:XIII.3.10.8 GR3 / §1985:XIII.4.7.4 GR1 have no such rule: the control footings TERMINATE produces are body
            // groups, and the first of them meets the saved integer in its fit test (PresentBody, PlaceAfterSavedNextGroup),
            // so at --std 85 the save location stays (DialectBehavior.TerminateDiscardsSavedNextGroup).
            if (_page.NextGroupSave != 0 && DialectBehaviors.IsActive(DialectBehavior.TerminateDiscardsSavedNextGroup, Edition))
            {
                _page.NextGroupSave = 0;
                _page.LineCounter = _page.LineCounterBeforeSave;
            }
            // GR3 a) … d) is one bracket, and c) is inside it. "a) The contents of any control
            // data items are changed to their prior values. b) Each control footing is printed … c) The report
            // footing is printed, if defined. d) The contents of any control data items are restored to the values
            // they had at the start of execution of the TERMINATE statement." The restore is the LAST action, so
            // the report footing (and the final page footing, which §2023:13.18.57.4 GR6f prints immediately before it)
            // are composed while the control items still hold their prior values. A restore placed right after the
            // control footings would make an RF / last PF that SOURCEs a control item print the value the program
            // had moved in after its last GENERATE.
            string[]? current = null;
            try
            {
                if (_controls.HasPriors)
                {
                    current = _controls.SaveCurrentRestorePriors();   // GR3a
                    // GR3b: minor → major, "as though a control break has been sensed in the most major control data item", so the
                    // most major footing is the one §2023:13.18.37.4 GR1 lets apply its NEXT GROUP clause.
                    _controls.InFootingPhase(current, () => ProcessControlFootings(0));
                }
                // §2023:13.18.57.4 GR6f: the page footing prints as the last report group on each page, including the
                // final page (exception GR6f 2: a last page occupied only by an RF on a page by itself, the RF's LINE
                // NEXT PAGE form, whose own page feed PresentHeadingFooting takes after this PF). When an RF not on a
                // page by itself follows, the PF is "immediately followed by" it. At --std 85 it is not a control footing
                // or the report footing, so its references see the CURRENT control values (§1985:XIII.3.20.4 GR13 b/c).
                _presentation.PresentClosingFootings(current);   // the last page footing, then the report footing (GR3c)
            }
            finally
            {
                // GR3d: LAST, and on every way out: a RESUME in a declarative a closing group performed ends the TERMINATE
                // (ReportGroupPresentation.RunBeforeReporting) with the report still active
                // (docs/conformance/3/D-RESUME-BEFORE-REPORTING.md), and the control items still get their values back.
                if (current is not null) _controls.RestoreCurrent(current);
            }
            _page.FlushHeldLines();   // the last page is complete
        }
        _state.IsActive = false;   // GR6: the associated file stays open
        _state.Started = false;
    }

    /// <summary>The ISO edition the program was compiled for (the CLI's <c>--std</c>: 85 / 2002 / 2014 / 2023), baked in
    /// by the generated construction like <see cref="FileConnector.Edition"/>; the argument every
    /// <see cref="DialectBehaviors.IsActive"/> question of this engine is asked with.</summary>
    [GeneratedCodeCallable]
    public int Edition { get; init; } = 2023;

    // ── Line-composition helpers (used by the generated compose methods) ──────────────────────────────────────

    /// <summary>A fresh, empty report line of the report's width, for one line's generated compose.</summary>
    [GeneratedCodeCallable]
    public ReportLineImage NewLine() => new(_lineWidth);

    /// <summary>Place a printable item's image at COLUMN (1-based, ISO §2023:13.18.14): the image is already
    /// width-exact (the §2023:13.18.53.4 GR1 implicit-MOVE result). The two COLUMN rules that constrain a printed line
    /// are tested here, where the item is placed:
    /// <list type="bullet">
    /// <item>§2023:13.18.14.4 GR4, "any given column position is used for only one printable item when the line is
    /// printed. If this rule is violated the EC-REPORT-COLUMN-OVERLAP exception condition is set to exist and the
    /// results are undefined." When it is raised, §2023:14.9.16.4 GR8 / §2023:14.9.46.4 GR5 resume "at the next report
    /// item": this item is not placed. With checking off it overwrites. An absent item never
    /// reaches here (its compose guard), which is §2023:13.18.41.4 GR3e, the rule "not applied to items associated
    /// with absent data items".</item>
    /// <item>§2023:13.18.14.4 GR5, an item whose final column exceeds the page width sets EC-REPORT-PAGE-WIDTH, and
    /// "the report line is truncated, and the report line is printed", that outcome is stated, so it holds
    /// whether or not the condition is raised.</item>
    /// </list>
    /// The line itself is also bounded by the report file's record (its width), where the image is cut.</summary>
    /// <param name="line">The line being composed.</param>
    /// <param name="column">The 1-based column of the item's first character.</param>
    /// <param name="image">The characters of the item.</param>
    [GeneratedCodeCallable]
    public void Place(ReportLineImage line, int column, string image)
    {
        int start = column >= 1 ? column - 1 : 0;
        if (line.Overlaps(start, image.Length)
            && RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportColumnOverlap, $"report {Name}: the printable item at column {column} uses a "
                + "column position another printable item of the line already uses (ISO §2023:13.18.14.4 GR4)"))
            return;                               // §2023:14.9.16.4 GR8 / §2023:14.9.46.4 GR5: resume at the next report item
        if (start + image.Length > _pageWidth)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportPageWidth, $"report {Name}: the printable item at column {column} ends at column "
                + $"{start + image.Length}, past the page width {_pageWidth} (ISO §2023:13.18.14.4 GR5)");
        line.Write(start, image, _pageWidth);
    }
}

/// <summary>One report line under composition (ISO §2023:13.18.14): its characters and, per column position, whether a
/// printable item already uses it, the occupancy §2023:13.18.14.4 GR4 is stated over ("any given column position is
/// used for only one printable item when the line is printed"). Built by <see cref="CobolReport.NewLine"/>, written
/// only by <see cref="CobolReport.Place"/>, and read once by the compose as its text.</summary>
public sealed class ReportLineImage
{
    private readonly char[] _chars;
    private bool[] _used;

    internal ReportLineImage(int width)
    {
        _chars = new char[width];
        Array.Fill(_chars, ' ');
        _used = new bool[width];
    }

    /// <summary>Does any column in [<paramref name="start"/>, <paramref name="start"/> + <paramref name="length"/>)
    /// already belong to a printable item? The occupancy reaches as far as the page width lets an item go
    /// (<see cref="Write"/>), not as far as the record: GR4 is stated over the report line's column positions, so two
    /// items overlapping past the record's cut overlap all the same.</summary>
    internal bool Overlaps(int start, int length)
    {
        int end = Math.Min(start + length, _used.Length);
        for (int i = start; i < end; i++)
            if (_used[i]) return true;
        return false;
    }

    /// <summary>Write <paramref name="image"/> from column index <paramref name="start"/>. Each column up to
    /// <paramref name="limit"/> (the page width, §2023:13.18.14.4 GR5) is marked used, because the line a printable item
    /// belongs to is bounded by the page width and not by the record (GR4's occupancy); only the TEXT is cut at the
    /// line's width, the record the report writes (§2023:13.18.43.4 GR6/GR7/GR18; Annex A.1 159, docs/conformance).</summary>
    internal void Write(int start, string image, int limit)
    {
        int reach = Math.Min(start + image.Length, limit);
        if (reach > _used.Length) Array.Resize(ref _used, reach);
        int cut = Math.Min(reach, _chars.Length);
        for (int i = start; i < reach; i++)
        {
            if (i < cut) _chars[i] = image[i - start];
            _used[i] = true;
        }
    }

    /// <summary>The composed line.</summary>
    public override string ToString() => new(_chars);
}
