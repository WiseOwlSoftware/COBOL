// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Tables;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The SUM counters of one report (ISO §2023:13.18.54) and every addition into them: the GENERATE accumulation
/// (GR7 c)), the rolled totals a group's processing performs (GR7 a)/b)), the additions a GENERATE of another report's
/// detail triggers, the size error indicator (GR1, GR3, GR4), the resets (GR2; §2023:14.9.21.4 GR1a) and the
/// procedure-division reads and stores of a counter's image (GR12). An owned collaborator of <see cref="CobolReport"/>,
/// which keeps the entries the emitted code calls.
/// </summary>
internal sealed class SumCounters(CobolReport report, ReportState state)
{
    /// <summary>The report the counters belong to: its name for a message, its edition for a dialect question.</summary>
    private readonly CobolReport _report = report;

    /// <summary>Where the counters are: they outlive the activation this description belongs to.</summary>
    private readonly ReportState _state = state;

    /// <summary>ONE <c>SUM … [UPON …]</c> group of a SUM clause (ISO §2023:13.18.54.3 SR1, the SUM keyword may appear
    /// more than once, and §2023:13.18.54.4 GR1 still gives the entry one counter): the additions of the group's addends, one for
    /// each (<see cref="SumAddition"/>), "consistent with the general rules of the ADD statement" (GR3), evaluated by the same arithmetic renderer and
    /// store funnel an ADD statement uses (<see cref="SumCounter.Add"/>), and the group's own UPON filter, GR7 c) 2)
    /// accumulates "whenever any GENERATE statement is executed for a detail referenced by the UPON phrase", and
    /// the phrase belongs to its group. Null = no UPON phrase (GR7 c) 1): every GENERATE for this report).</summary>
    private readonly record struct SumTerm(SumAddition[] Additions, string[]? UponDetails)
    {
        /// <summary>How many times this term accumulates on a GENERATE of <paramref name="detailName"/> (GR7 c)):
        /// once with no UPON phrase (GR7 c) 1.), else once per appearance of the detail in the phrase, GR7: "It is
        /// permissible for the UPON phrase to contain two or more instances of data-name-2 that specify the same
        /// detail. When a GENERATE statement for such a detail is executed, the adding takes place as many times as
        /// data-name-2 appears in the UPON phrase". The count is therefore of appearances, not a membership test:
        /// `UPON DET DET` adds twice.</summary>
        public int Fires(string? detailName)
        {
            if (UponDetails is null) return 1;
            if (detailName is null) return 0;
            int n = 0;
            foreach (var d in UponDetails)
                if (CobolNames.Same(d, detailName)) n++;
            return n;
        }
    }

    /// <summary>One entry with a SUM clause (ISO §2023:13.18.54): its counter, the clause's <see cref="Terms"/> over
    /// the program's typed storage, the RESET control level (GR2; −1 = reset where printed), and the group it
    /// prints in.</summary>
    private sealed class SumEntry(SumCounter counter, int digits, int resetLevel, ReportGroup printedIn, int presentSlot)
    {
        public SumCounter Counter { get; } = counter;

        /// <summary>The clause's <c>SUM … [UPON …]</c> groups in written order, each with its own UPON filter.</summary>
        public List<SumTerm> Terms { get; } = [];

        /// <summary>The digits of the counter (GR1), its capacity.</summary>
        public int Digits { get; } = digits;
        public int ResetLevel { get; } = resetLevel;
        public ReportGroup PrintedIn { get; } = printedIn;

        /// <summary>The SUM entry's slot in <see cref="PrintedIn"/>'s presence snapshot: its full PRESENT WHEN
        /// chain (ISO §2023:13.18.41.4 GR3g / §2023:13.18.54.4 GR10); −1 = unconditional. The printable face reads its own
        /// slot of the same snapshot, so the entry is printed exactly when it is reset.</summary>
        public int PresentSlot { get; } = presentSlot;
    }

    /// <summary>The SUM counters, keyed by the entry, never by a spelling. ISO §2023:13.18.54.4
    /// GR1: "Each entry containing a SUM clause establishes an independent sum counter and size error
    /// indicator." The identity is therefore the entry, and the compiler hands it over as that entry's ordinal
    /// within its report description. A data-name cannot be the key: two entries may legally share one (GR5
    /// names the counter, and an unreferenced declaration engages no §2023:8.4.2.2.1 uniqueness requirement), and each
    /// still has its own counter. A list indexed by the ordinal also avoids a case-insensitive string hash on the
    /// per-presentation compose path.</summary>
    private readonly List<SumEntry> _sums = [];

    /// <summary>The additions a GENERATE of one of this report's details performs into another report's counters
    /// (<see cref="CobolReport.AddGenerateTrigger"/>).</summary>
    private readonly List<(string Detail, SumCounters Target, int SumId, SumAddition[] Additions)> _generateTriggers = [];

    /// <summary>Register sum counter <paramref name="id"/> (<see cref="CobolReport.AddSum"/>): the ids are the entries'
    /// ordinals, so they arrive in order (§2023:13.18.54.4 GR1).</summary>
    internal void Add(int id, int resetLevel, ReportGroup printedIn, int digits, int presentSlot)
    {
        if (id != _sums.Count)
            throw new InvalidOperationException(
                $"report '{_report.Name}': sum counter {id} registered out of order (expected {_sums.Count}) — the "
                + "counter's identity is its entry's ordinal (ISO §2023:13.18.54.4 GR1)");
        _sums.Add(new SumEntry(_state.Sum(id), digits, resetLevel, printedIn, presentSlot));
    }

    /// <summary>Register one <c>SUM … [UPON …]</c> group of counter <paramref name="id"/> (<see cref="CobolReport.AddSumTerm"/>).</summary>
    internal void AddTerm(int id, SumAddition[] additions, string[]? uponDetails) =>
        _sums[id].Terms.Add(new SumTerm(additions, uponDetails));

    /// <summary>Register additions into <paramref name="target"/>'s counter that a GENERATE of this report's detail
    /// <paramref name="detailName"/> performs (<see cref="CobolReport.AddGenerateTrigger"/>).</summary>
    internal void AddGenerateTrigger(string detailName, SumCounters target, int sumId, SumAddition[] additions) =>
        _generateTriggers.Add((detailName, target, sumId, additions));

    /// <summary>The SUM accumulation of one GENERATE for the report (§2023:13.18.54.4 GR7c): every term without UPON (GR7c1)
    /// and every term whose UPON names <paramref name="detailName"/> (GR7c2), then the additions this GENERATE triggers
    /// in another report's counters. The caller runs it after the control-break processing, so a control footing
    /// printed by that processing showed the ended group's total (its reset happened at the end of its printing, GR2).</summary>
    internal void AccumulateOnGenerate(string? detailName)
    {
        // Each addition is tested for size error (GR3): a size error leaves the counter as ADD ON SIZE ERROR leaves
        // it, sets the entry's indicator, and raises EC-REPORT-SUM-SIZE. A detail named n times
        // in a term's UPON phrase is added n times, each addition its own GR3 test (GR7).
        var pass = new AdditionPass();
        for (int k = 0; k < _sums.Count; k++)
            foreach (var t in _sums[k].Terms)
                for (int n = t.Fires(detailName); n > 0; n--)   // the addends are evaluated afresh for each
                    pass.Accumulate(this, k, t.Additions);
        // …and for a SUM group whose UPON names this report's detail while its counter belongs to another report
        // (§2023:13.18.54.4 GR7c.2; SR4 g) is the matching cross-report case for rolled totals): the event is this
        // GENERATE, the counter the target's.
        if (detailName is not null)
            foreach (var (triggerDetail, target, sumId, additions) in _generateTriggers)
                if (CobolNames.Same(triggerDetail, detailName))
                    pass.Accumulate(target, sumId, additions);
        pass.End();
    }

    /// <summary>The additions of one event, a GENERATE or the processing of a group. Consecutive ones into one counter are one adding (<see cref="SumCounter.Begin"/>,
    /// <see cref="SumCounter.End"/>): the counter takes the result once the last of them has been summed, and before another counter's addition reads it (GR6).</summary>
    private struct AdditionPass
    {
        private SumCounters? _sums;
        private int _id;

        /// <summary>Performs <paramref name="additions"/> into counter <paramref name="id"/> of <paramref name="sums"/>.</summary>
        public void Accumulate(SumCounters sums, int id, SumAddition[] additions)
        {
            if (!ReferenceEquals(sums, _sums) || id != _id)
            {
                End();
                (_sums, _id) = (sums, id);
                sums._sums[id].Counter.Begin();
            }
            sums.Accumulate(id, additions);
        }

        /// <summary>Gives the last counter its result.</summary>
        public readonly void End()
        {
            if (_sums?._sums[_id] is { } entry) entry.Counter.End(entry.Digits);
        }
    }

    /// <summary>The one path into a SUM counter (§2023:13.18.54.4 GR3, "Each addition is tested for size error; if a
    /// size error occurs, the EC-REPORT-SUM-SIZE exception condition is set to exist"): the GENERATE accumulation, a
    /// rolled addition and a GENERATE-driven one from another report all reach <see cref="SumCounter.Add"/> through it, so
    /// they fail identically.</summary>
    private void Accumulate(int sumId, SumAddition[] additions)
    {
        int sizeErrors = _sums[sumId].Counter.Add(additions);
        for (int k = 0; k < sizeErrors && SizeErrorRaisedAtAddition; k++)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportSumSize, $"report {_report.Name}: an addition into sum counter {sumId + 1} is a size error (ISO §2023:13.18.54.4 GR3)");
    }

    /// <summary>Whether a size error of a counter raises the exception condition outside a presentation: the 2014 and later rule. §2002:13.16.52.3 GR3
    /// stops at the size error indicator, and GR4 raises when the item is presented (<see cref="Presentable"/>).</summary>
    private bool SizeErrorRaisedAtAddition => DialectBehaviors.IsActive(DialectBehavior.SumSizeErrorRaisedAtAddition, _report.Edition);

    /// <summary>Perform the additions <paramref name="group"/> owes when it is processed (its rolled totals) in the
    /// order they were registered, which is the edition's (the emitter's <c>ReportSumEmitter.CrossEngineAdditions</c>): from 2002 a
    /// chain of rolled totals is ordered so a counter's own additions precede its being read, §2023:13.18.54.4 GR6: "The
    /// additions necessary to compute its value are completed before the adding of the operand into the current sum
    /// counter"; at 1985 a group crossfoots counter by counter in the order the counters are defined, then rolls forward
    /// (§1985:XIII.3.19.4 GR9a, §1985:XIII.3.20.4 GR10). An entry absent in this presentation adds nothing (§2023:13.18.54.4 GR11);
    /// <paramref name="indicated"/> is the presentation's GROUP INDICATE condition (§2023:13.18.28.4 GR1).</summary>
    internal static void ApplyRolled(ReportGroup group, bool crossFoot, bool indicated)
    {
        var pass = new AdditionPass();
        foreach (var r in group.Rolled)
            if (r.CrossFoot == crossFoot && group.IsPresent(r.PresentSlot, indicated))
                pass.Accumulate(r.Target, r.SumId, r.Additions);
        pass.End();
    }

    /// <summary>A repeating entry's SUM counter is a table. ISO §2023:13.18.54.4 GR8a adds each
    /// occurrence of a repeating addend "into the corresponding occurrence of the sum counter", so an entry that is
    /// subject to an OCCURS clause, a multiple LINE clause or a multiple COLUMN clause (§2023:13.18.38 Format 3;
    /// §2023:13.18.35.4 GR9 and §2023:13.18.14.4 GR12 make the latter two simple OCCURS levels) has one counter per
    /// occurrence. The compiler registers a family's counters as one contiguous block, row-major over
    /// <paramref name="extents"/> (outermost level first), starting at <paramref name="baseId"/>; this answers the
    /// id of the occurrence the one-based <paramref name="subscripts"/> select, or −1 after raising
    /// EC-BOUND-SUBSCRIPT for a subscript outside 1..its level's extent (§2023:8.4.2.3.4 GR2, "If the value of the
    /// subscript is not a positive integer or is less than one or is greater than the highest permissible
    /// occurrence number, the EC-BOUND-SUBSCRIPT exception condition is set to exist"). Each level is tested on its
    /// own: an out-of-range inner subscript must not wrap into the next outer occurrence.</summary>
    private int SumOccurrence(int baseId, ReadOnlySpan<int> extents, ReadOnlySpan<Occurrence> subscripts)
    {
        int linear = 0;
        for (int k = 0; k < extents.Length; k++)
        {
            Occurrence subscript = subscripts[k];   // the detail names its exact value, even past long
            long s = subscript.Value;
            if (!CobolTable.Permissible(s, extents[k]))
            {
                CobolTable.SubscriptOutOfRange(subscript, extents[k], subject: $"report {_report.Name}: sum counter");
                return -1;
            }
            linear = linear * extents[k] + (int)(s - 1);
        }
        return baseId + linear;
    }

    /// <summary>Counter <paramref name="id"/>'s character image under its GR1 <paramref name="profile"/> (<see cref="CobolReport.SumImage(int, in NumProfile)"/>).</summary>
    internal string Image(int id, in NumProfile profile) => Read(id).ImageOf(profile);

    /// <summary>The image of the occurrence <paramref name="subscripts"/> select (<see cref="SumOccurrence"/>); zero's image
    /// after an out-of-range subscript raised EC-BOUND-SUBSCRIPT.</summary>
    internal string Image(int baseId, ReadOnlySpan<int> extents, ReadOnlySpan<Occurrence> subscripts, in NumProfile profile) =>
        SumOccurrence(baseId, extents, subscripts) is int id and >= 0
            ? Read(id).ImageOf(profile)
            : NumericImage.FormatImage(Int128.Zero, profile);

    /// <summary>Counter <paramref name="id"/> as a reference to its content reads it. The results of the separate addends are added together for the reference
    /// (§2023:13.18.54.4 GR9), so an amount past the counter's digits is the size error of that addition (GR3), at every reference while it is past them.</summary>
    private SumCounter Read(int id)
    {
        if (_sums[id].Counter.ResultTooLarge && SizeErrorRaisedAtAddition)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportSumSize, $"report {_report.Name}: the results of the addends of sum counter {id + 1}, added together, are a size error (ISO §2023:13.18.54.4 GR3, GR9)");
        return _sums[id].Counter;
    }

    /// <summary>A procedure-division store into counter <paramref name="id"/> (GR12; <see cref="SumCounter.Store"/>).</summary>
    internal void SetImage(int id, string image, in NumProfile profile) => _sums[id].Counter.Store(image, profile);

    /// <summary>A store into the occurrence <paramref name="subscripts"/> select; nothing after an out-of-range subscript
    /// raised EC-BOUND-SUBSCRIPT.</summary>
    internal void SetImage(int baseId, ReadOnlySpan<int> extents, ReadOnlySpan<Occurrence> subscripts, string image,
                           in NumProfile profile)
    {
        if (SumOccurrence(baseId, extents, subscripts) is int id and >= 0) _sums[id].Counter.Store(image, profile);
    }

    /// <summary>§2023:14.9.21.4 GR1a: "All sum counters and all size error indicators are set to zero" by an INITIATE.</summary>
    internal void ResetAll()
    {
        foreach (var s in _sums) s.Counter.Reset();
    }

    /// <summary>§2023:13.18.54.4 GR2: the end of the processing of control level <paramref name="level"/>'s control
    /// footing, declared or assumed, resets every counter whose RESET phrase names that level.</summary>
    internal void ResetLevel(int level)
    {
        foreach (var s in _sums)
            if (s.ResetLevel == level) s.Counter.Reset();
    }

    /// <summary>ISO §2023:13.18.54.4 GR4: may sum counter <paramref name="id"/> be moved to its printable item? True
    /// while no addition into it is a size error ("the content of the sum counter is moved, according to the general
    /// rules of the MOVE statement, to the printable item"). When it is set, "an EC-REPORT-SUM-SIZE exception
    /// condition is set to exist and the printable item is filled with spaces": the raise happens here (>>TURN-
    /// gated, fatal), and the false answer makes the generated compose place spaces instead of the counter, an
    /// outcome GR4 states unconditionally, checking or not.</summary>
    internal bool Presentable(int id)
    {
        // §1985:XIII.3.19.4 GR4 has no size error indicator: the counter is moved to the printable item by the rules of MOVE,
        // and nothing is raised (DialectBehavior.SumSizeErrorBlanksPrintableItem).
        if (_sums[id].Counter is { SizeError: false, ResultTooLarge: false }
            || !DialectBehaviors.IsActive(DialectBehavior.SumSizeErrorBlanksPrintableItem, _report.Edition)) return true;
        RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportSumSize, $"report {_report.Name}: sum counter {id + 1} is presented with its size error "
            + "indicator set (ISO §2023:13.18.54.4 GR4)");
        return false;
    }

    /// <summary>Reset the SUM counters with no RESET phrase that <paramref name="group"/> prints: ISO §2023:13.18.54.4
    /// GR2, "reset to zero and the size error indicator is unset at the end of the processing of the report group
    /// in which it is printed". A RESET ON counter resets with its level instead (<see cref="ResetLevel"/>).
    /// An entry absent in this presentation's snapshot is neither printed nor reset (§2023:13.18.41.4 GR3g /
    /// §2023:13.18.54.4 GR10): the compose reads the entry's printable face from the same snapshot, so the two halves
    /// cannot disagree.</summary>
    internal void EndOfGroupSumReset(ReportGroup group)
    {
        foreach (var s in _sums)
            if (s.ResetLevel < 0 && ReferenceEquals(s.PrintedIn, group) && group.IsPresent(s.PresentSlot))
                s.Counter.Reset();
    }
}

/// <summary>The sum counter of one SUM entry occurrence and its size error indicator (ISO §2023:13.18.54.4 GR1).
/// <para>What is kept is what the rules name. (1) The counter's content, which a program reads, prints and alters (GR4, GR5, GR12). (2) The sum of each addend:
/// "If the SUM clause specifies more than one addend, the result is the same as when all the addends were summed separately according to the above rules and the
/// results added together" (GR9). The sum of an addend is the counter that a clause of that addend alone would have in the same program: it starts at the content a
/// reset (GR2) or a store (GR12) set last, and each addition into it is an ADD at the counter's description, tested for size error (GR3). (3) The size error
/// indicator, which a size error of an addend's sum sets until the counter is reset (GR2, GR3).</para>
/// <para>The results are added together for whoever uses the counter, so an amount past its digits is a size error of that use and of no other: nothing is lost, and the
/// counter is good again when later additions bring the amount back (<see cref="ResultTooLarge"/>).</para>
/// <para>A clause of one addend, and at COBOL-85 every clause (§1985:XIII.3.19.4 GR9, "adds each individual addend into the sum counter"), has one sum, which is the counter.</para></summary>
internal sealed class SumCounter
{
    /// <summary>The counter's content, unscaled at the scale of the entry's PICTURE. The carrier is <see cref="Int128"/>, the
    /// widest native fixed-point carrier the compiler uses (the 19-38-digit tier of <c>PicInfo.Carrier</c>),
    /// not a <c>long</c>. GR1 derives the counter's digit count from the
    /// entry's PICTURE, and a numeric PICTURE may describe up to 31 digit positions (§2023:13.18.40.3 SR14), so
    /// a <c>long</c> (18 digits) would wrap a 20-digit total modulo 2^64 or report a false size error.</summary>
    private Int128 _value;

    /// <summary>The counter's character cell, held only while it is not its value's own image.
    /// The counter is a signed USAGE DISPLAY item (docs/conformance A.4.11), so a procedure-division store of
    /// characters, through a reference modifier (§2023:8.4.3.3.4 GR5: "a subset of the data item referenced by
    /// identifier-1"), or a pre-2023 figurative fill, puts those characters in it, a non-digit included, exactly
    /// as it would in a stored item. <see cref="_value"/> alone cannot hold them, so they are kept here, with
    /// <see cref="_value"/> the image's lenient decode, until a numeric store or an addition replaces the content. A reference to
    /// the content while they are not a valid numeric image is §2023:14.6.13.2 GR2's incompatible data (<see cref="Begin"/>).</summary>
    private string? _image;

    /// <summary>The counter's GR1 profile <see cref="_image"/> was stored under (the decode it is read back with).</summary>
    private NumProfile _imageProfile;

    /// <summary>The content a reset or a store set last, from which the sum of each addend starts.</summary>
    private Int128 _set;

    /// <summary>What each addend's additions have changed its sum by since then: the sum of addend <c>n</c> is <c>_set + _changes[n]</c>.
    /// A counter of 38 digits (an alphanumeric printable item) can change by more than the carrier holds; the difference is taken modulo 2^128, which gives the sum back.</summary>
    private Int128[] _changes = [];

    /// <summary>The results added together: <see cref="_set"/> and what each addend's sum has changed by. It is past the counter's digits while the results of several addends are
    /// (<see cref="ResultTooLarge"/>), so its carrier is the wide one.</summary>
    private CobolWide _result;

    /// <summary>An addition of the event in progress has been made.</summary>
    private bool _added;

    /// <summary>ISO §2023:13.18.54.4 GR1: "Each entry containing a SUM clause establishes an independent sum
    /// counter and size error indicator". Set by an addition that is a size error (GR3);
    /// unset with the counter's reset, at INITIATE (§2023:14.9.21.4 GR1a) and at the end of the group that
    /// prints it or of its RESET level's control footing (GR2). While it is set the printable item is filled
    /// with spaces (GR4).</summary>
    public bool SizeError { get; private set; }

    /// <summary>The results of the addends added together (GR9) are now past the counter's digits: that addition is a size error, which leaves the counter as it was
    /// (GR3; §2023:14.7.5), and the printable item is filled with spaces (GR4). It is the state of the results and no event, so it ends when they fit again.</summary>
    public bool ResultTooLarge { get; private set; }

    /// <summary>Begins the additions of one event. They read the counter's content as the first operand of an ADD: its value, or, when a store left characters that
    /// are not a numeric image, their decode through the one checked sending read, which sets EC-DATA-INCOMPATIBLE (§2023:14.6.13.2 GR2: "the
    /// content of a numeric sending item … would evaluate to false in a numeric class condition").</summary>
    public void Begin()
    {
        _added = false;
        if (_image is not null) StartFrom(NumericImage.ParseImageSending(_image, _imageProfile));
    }

    /// <summary>ISO §2023:13.18.54.4 GR3: each addition is "consistent with the general rules of the ADD statement with the ON SIZE ERROR phrase" and "is
    /// tested for size error". Each of <paramref name="additions"/> is the compiler's own ADD evaluation of one addend into its sum
    /// (<see cref="SumAddition.Total"/>): the sum and the addend, added at the wider of their scales
    /// and stored at the counter's scale with its ROUNDED mode and its GR1 capacity, the digit count of
    /// the entry's PICTURE, enforced by the store through the counter's profile. When
    /// that evaluation or store is a size error, a sum past the capacity, an intermediate past the Int128
    /// carrier, a PROHIBITED-inexact transfer, the sum is unchanged (§2023:14.7.5 GRL2.1, with the phrase,
    /// "the values of all of the resultant data items remain unchanged from the values they had at the start
    /// of the execution of the arithmetic statement"), the size error indicator is set and the next addend is added.
    /// <para>The counter takes its new content after the last addition of the event (<see cref="End"/>): an addend that is the counter itself reads "the initial
    /// value of that sum counter at the time of summation" (§1985:XIII.3.19.4 GR9a).</para></summary>
    /// <returns>The number of additions that were size errors.</returns>
    public int Add(SumAddition[] additions)
    {
        int sizeErrors = 0;
        foreach (var (addend, add) in additions)
            try
            {
                if (addend >= _changes.Length) Array.Resize(ref _changes, Math.Max(addend + 1, 2 * _changes.Length));
                Int128 before = unchecked(_set + _changes[addend]), after = add(before);
                _changes[addend] = unchecked(after - _set);
                _result = CobolWide.Add(_result, CobolWide.Sub(CobolWide.From(after), CobolWide.From(before)));
                _added = true;
            }
            catch (Exception e) when (e is CobolSizeError or OverflowException)
            {
                RunUnit.Current.Exceptions.EndArguments(0);   // the size error may have left a function's arguments
                SizeError = true;
                sizeErrors++;
            }
        return sizeErrors;
    }

    /// <summary>Ends the additions of one event: the counter holds the results added together (GR9), which are of its own scale, so nothing is rounded, unless they are past
    /// its <paramref name="digits"/>. Where nothing was added the characters a store left stay.</summary>
    public void End(int digits)
    {
        if (!_added) return;
        Int128 capacity = CobolNum.Pow10Wide(digits);
        ResultTooLarge = !_result.TryToInt128(out Int128 result) || result >= capacity || result <= -capacity;
        if (ResultTooLarge) return;
        _value = result;
        _image = null;
    }

    /// <summary>The counter's character image under its GR1 <paramref name="profile"/>: the characters a store left
    /// (<see cref="_image"/>), else its value's DISPLAY image.</summary>
    public string ImageOf(in NumProfile profile) => _image ?? NumericImage.FormatImage(_value, profile);

    /// <summary>A procedure-division store of the counter's character image (GR12): a valid numeric image becomes the
    /// counter's value, from which the sum of every addend goes on; the characters are kept as they were stored (<see cref="_image"/>) unless they are the value's
    /// own image, so a valid but non-canonical image (a plain digit in the sign position, a negative zero) reads
    /// back character for character (§2023:8.4.3.3.4 GR5). No rule unsets the size error indicator of a counter the program alters (GR2).</summary>
    public void Store(string image, in NumProfile profile)
    {
        StartFrom(NumericImage.ParseImage(image, profile));
        _image = image == NumericImage.FormatImage(_value, profile) ? null : image;
        _imageProfile = profile;
    }

    /// <summary>GR2 / §2023:14.9.21.4 GR1a: the counter set to zero and its size error indicator unset.</summary>
    public void Reset()
    {
        StartFrom(0);
        _image = null;
        SizeError = false;
    }

    /// <summary>The counter's content is <paramref name="content"/>, and the sum of every addend starts from it.</summary>
    private void StartFrom(Int128 content)
    {
        _value = _set = content;
        _result = CobolWide.From(content);
        Array.Clear(_changes);
        ResultTooLarge = false;
    }
}
