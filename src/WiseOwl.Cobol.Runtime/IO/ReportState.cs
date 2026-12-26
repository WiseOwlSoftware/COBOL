// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// What a report keeps from one statement to the next: whether it is active (ISO §2023:14.9.21.4 GR4, §2023:14.9.46.4 GR6) and a GENERATE
/// has been executed, its page model and the printed lines not yet written, its sum counters and size error indicators (§2023:13.18.54.4 GR1), its
/// prior controls (§2023:13.18.16.4 GR3), its GROUP INDICATE conditions (§2023:13.18.28.4 GR1) and the CODE characters in force (§2023:13.18.12.4 GR3).
/// <para>A report belongs to its report file, and the file connector of a source element that is not initial is a static item (§2023:8.6.4): there is one
/// in the run unit, and it stays in its last-used state from one activation to the next (§2023:14.6.2.3.3). A <see cref="CobolReport"/> is the
/// description of the report over the data of ONE activation: a SOURCE, SUM, CONTROL, CODE or PRESENT WHEN operand may be a local-storage or
/// linkage item. So the state is an object of its own. A unit whose activations each have an instance keeps it in its static storage and
/// constructs every activation's engine over it; any other unit makes one with the engine.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class ReportState
{
    /// <summary>A report in its initial state: not active, nothing printed.</summary>
    [GeneratedCodeCallable]
    public ReportState()
    {
    }

    /// <summary>The report is active: INITIATE has been executed and TERMINATE has not (§2023:14.9.21.4 GR4).</summary>
    [GeneratedCodeCallable]
    public bool IsActive { get; internal set; }

    /// <summary>A GENERATE has been executed since the INITIATE (§2023:14.9.46.4 GR2, GR3).</summary>
    internal bool Started { get; set; }

    /// <summary>The CODE characters in force, "used until the next evaluation" (§2023:13.18.12.4 GR3).</summary>
    internal string Code { get; set; } = "";

    /// <summary>The line the last OR PAGE heading reprinted on this page ended on, before its NEXT GROUP clause moved LINE-COUNTER; null
    /// when none was, and once the body group they were reprinted for has been presented (<see cref="ReportGroupPresentation.PresentBody"/>).</summary>
    internal long? ReprintedHeadingEnd { get; set; }

    private PageAdvance? _page;
    private readonly List<GroupIndicateCondition> _indicated = [];
    private readonly List<PriorControl> _priors = [];
    private readonly List<SumCounter> _sums = [];

    /// <summary>The report's page model and print device, made by the first engine over this state from the PAGE clause's regions
    /// (<see cref="PageAdvance"/>).</summary>
    internal PageAdvance Page(string fileName, bool paged, int pageLimit, int heading, int firstDetail, int footing) =>
        _page ??= new PageAdvance(fileName, paged, pageLimit, heading, firstDetail, footing);

    /// <summary>The GROUP INDICATE condition of the group whose <see cref="ReportGroup.Index"/> is <paramref name="index"/>.</summary>
    internal GroupIndicateCondition Indicated(int index) => Entry(_indicated, index);

    /// <summary>The prior control of the CONTROL operand numbered <paramref name="index"/>, major to minor.</summary>
    internal PriorControl Prior(int index) => Entry(_priors, index);

    /// <summary>The sum counter of the SUM entry occurrence <paramref name="id"/> (§2023:13.18.54.4 GR1).</summary>
    internal SumCounter Sum(int id) => Entry(_sums, id);

    /// <summary>Every engine registers its description in the same order, so an entry has one number in all of them and the first
    /// registration makes its state.</summary>
    private static T Entry<T>(List<T> entries, int index) where T : new()
    {
        if (index == entries.Count) entries.Add(new T());
        return entries[index];
    }
}

/// <summary>The GROUP INDICATE condition of one detail group (ISO §2023:13.18.28.4 GR1).</summary>
internal sealed class GroupIndicateCondition
{
    /// <summary>The next GENERATE of the group is its first since an INITIATE, a page advance or a control break.</summary>
    internal bool Pending { get; set; }
}

/// <summary>The prior control of one control data item (ISO §2023:13.18.16.4 GR3).</summary>
internal sealed class PriorControl
{
    /// <summary>The saved image, null until the first GENERATE since INITIATE saves one.</summary>
    internal string? Image { get; set; }
}
