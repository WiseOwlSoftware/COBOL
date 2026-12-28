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

    /// <summary>The additions of one event, a GENERATE or the processing of a group: consecutive ones into one counter are one adding together of the
    /// separate totals (GR9), so the counter is tested for size error once the last of them has been summed, and before another counter's addition reads it (GR6).</summary>
    private struct AdditionPass
    {
        private SumCounters? _sums;
        private int _id;

        /// <summary>Performs <paramref name="additions"/> into counter <paramref name="id"/> of <paramref name="sums"/>.</summary>
        public void Accumulate(SumCounters sums, int id, SumAddition[] additions)
        {
            if (!ReferenceEquals(sums, _sums) || id != _id) End();
            (_sums, _id) = (sums, id);
            sums.Accumulate(id, additions);
        }

        /// <summary>Adds the separate totals of the last counter together.</summary>
        public readonly void End() => _sums?.AddTotals(_id);
    }

    /// <summary>The adding together of counter <paramref name="sumId"/>'s separate totals (§2023:13.18.54.4 GR9), an addition tested as every other.</summary>
    private void AddTotals(int sumId) => RaiseSizeErrors(sumId, _sums[sumId].Counter.AddTotals(_sums[sumId].Digits) ? 0 : 1);

    /// <summary>The one path into a SUM counter (§2023:13.18.54.4 GR3, "Each addition is tested for size error; if a
    /// size error occurs, the EC-REPORT-SUM-SIZE exception condition is set to exist"): the GENERATE accumulation, a
    /// rolled addition and a GENERATE-driven one from another report all reach <see cref="SumCounter.Add"/> through it, so
    /// they fail identically.</summary>
    private void Accumulate(int sumId, SumAddition[] additions) => RaiseSizeErrors(sumId, _sums[sumId].Counter.Add(additions));

    /// <summary>Raises the exception condition of <paramref name="sizeErrors"/> additions into counter <paramref name="sumId"/> that were size errors.</summary>
    private void RaiseSizeErrors(int sumId, int sizeErrors)
    {
        // The addition always sets the entry's size error indicator (SumCounter.Add). Raising at the addition is the 2014 and
        // later rule; §2002:13.16.52.3 GR3 stops at the indicator and GR4 raises when the item is presented (Presentable;
        // DialectBehavior.SumSizeErrorRaisedAtAddition).
        if (sizeErrors == 0 || !DialectBehaviors.IsActive(DialectBehavior.SumSizeErrorRaisedAtAddition, _report.Edition)) return;
        for (; sizeErrors > 0; sizeErrors--)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.ReportSumSize, $"report {_report.Name}: an addition into sum counter {sumId + 1} is a size "
                + "error (ISO §2023:13.18.54.4 GR3)");
    }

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
    internal string Image(int id, in NumProfile profile) => _sums[id].Counter.ImageOf(profile);

    /// <summary>The image of the occurrence <paramref name="subscripts"/> select (<see cref="SumOccurrence"/>); zero's image
    /// after an out-of-range subscript raised EC-BOUND-SUBSCRIPT.</summary>
    internal string Image(int baseId, ReadOnlySpan<int> extents, ReadOnlySpan<Occurrence> subscripts, in NumProfile profile) =>
        SumOccurrence(baseId, extents, subscripts) is int id and >= 0
            ? _sums[id].Counter.ImageOf(profile)
            : NumericImage.FormatImage(Int128.Zero, profile);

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
    /// while its size error indicator is unset ("the content of the sum counter is moved, according to the general
    /// rules of the MOVE statement, to the printable item"). When it is set, "an EC-REPORT-SUM-SIZE exception
    /// condition is set to exist and the printable item is filled with spaces": the raise happens here (>>TURN-
    /// gated, fatal), and the false answer makes the generated compose place spaces instead of the counter, an
    /// outcome GR4 states unconditionally, checking or not.</summary>
    internal bool Presentable(int id)
    {
        // §1985:XIII.3.19.4 GR4 has no size error indicator: the counter is moved to the printable item by the rules of MOVE,
        // and nothing is raised (DialectBehavior.SumSizeErrorBlanksPrintableItem).
        if (!_sums[id].Counter.SizeError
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

/// <summary>The sum counter of one SUM entry occurrence (ISO §2023:13.18.54.4 GR1): an unscaled integer accumulation at the counter's scale
/// (the digits derived from the entry's PICTURE) and its size error indicator.</summary>
internal sealed class SumCounter
{
    /// <summary>The counter's content, unscaled at its own scale. The carrier is <see cref="Int128"/>, the
    /// widest native fixed-point carrier the compiler uses (the 19-38-digit tier of <c>PicInfo.Carrier</c>),
    /// not a <c>long</c>. GR1 derives the counter's digit count from the
    /// entry's PICTURE, and a numeric PICTURE may describe up to 31 digit positions (§2023:13.18.40.3 SR14), so
    /// a <c>long</c> (18 digits) would wrap a 20-digit total modulo 2^64 or report a false size error.</summary>
    public Int128 Value;

    /// <summary>The counter's character cell, held only while it is not its value's own image.
    /// The counter is a signed USAGE DISPLAY item (docs/conformance A.4.11), so a procedure-division store of
    /// characters, through a reference modifier (§2023:8.4.3.3.4 GR5: "a subset of the data item referenced by
    /// identifier-1"), or a pre-2023 figurative fill, puts those characters in it, a non-digit included, exactly
    /// as it would in a stored item. <see cref="Value"/> alone cannot hold them, so they are kept here, with
    /// <see cref="Value"/> the image's lenient decode, until a numeric store replaces the content. A reference to
    /// the content while they are not a valid numeric image is §2023:14.6.13.2 GR2's incompatible data (<see cref="Current"/>).</summary>
    public string? Image;

    /// <summary>The counter's GR1 profile <see cref="Image"/> was stored under (the decode it is read back with).</summary>
    public NumProfile ImageProfile;

    /// <summary>ISO §2023:13.18.54.4 GR1: "Each entry containing a SUM clause establishes an independent sum
    /// counter AND SIZE ERROR INDICATOR". Set by an addition that is a size error (GR3);
    /// unset with the counter's reset, at INITIATE (§2023:14.9.21.4 GR1a) and at the end of the group that
    /// prints it or of its RESET level's control footing (GR2). While it is set the printable item is filled
    /// with spaces (GR4).</summary>
    public bool SizeError;

    /// <summary>The totals of a clause of more than one addend, one for each at the counter's description: ISO §2023:13.18.54.4 GR9, "the result is the
    /// same as when all the addends were summed separately according to the above rules and the results added together". The counter is the sum of them, and
    /// of what procedure division statements have put in it since (GR12): an addition changes one total, and the counter by as much
    /// (<see cref="AddTotals"/>).</summary>
    private Int128[] _totals = [];

    /// <summary>What the additions since the last <see cref="AddTotals"/> have added to the totals, and the counter does not hold yet.</summary>
    private Int128 _summed;

    /// <summary>ISO §2023:13.18.54.4 GR3: each addition is "consistent with the general rules of the ADD statement with the ON SIZE ERROR phrase" and "is
    /// tested for size error". Each of <paramref name="additions"/> is the compiler's own ADD evaluation of one addend into its total
    /// (<see cref="SumAddition.Total"/>: the addend's own, GR9, or this counter): the total and the addend, summed at the wider of their scales
    /// and stored at the counter's scale with its ROUNDED mode and its GR1 capacity, the digit count of
    /// the entry's PICTURE, enforced by the store through the counter's profile. When
    /// that evaluation or store is a size error, a sum past the capacity, an intermediate past the Int128
    /// carrier, a PROHIBITED-inexact transfer, the addend leaves its total unchanged (§2023:14.7.5 GRL2.1, with the phrase,
    /// "the values of all of the resultant data items remain unchanged from the values they had at the start
    /// of the execution of the arithmetic statement"), the size error indicator is set and the next addend is added.
    /// <para>The counter takes its new content after the last addition made into it: an addend that is the counter itself reads "the initial
    /// value of that sum counter at the time of summation" (§1985:XIII.3.19.4 GR9a).</para></summary>
    /// <returns>The number of additions that were size errors.</returns>
    public int Add(SumAddition[] additions)
    {
        Int128 content = Current();
        int sizeErrors = 0;
        bool stored = false;
        foreach (var (total, add) in additions)
            try
            {
                if (total < 0)
                {
                    content = add(content);
                    stored = true;
                    continue;
                }
                if (total >= _totals.Length) Array.Resize(ref _totals, total + 1);
                Int128 after = add(_totals[total]);
                _summed = checked(_summed + (after - _totals[total]));
                _totals[total] = after;
            }
            catch (Exception e) when (e is CobolSizeError or OverflowException)
            {
                RunUnit.Current.Exceptions.EndArguments(0);   // the size error may have left a function's arguments
                SizeError = true;
                sizeErrors++;
            }
        if (stored) Set(content);   // where nothing was added the characters a store left stay too
        return sizeErrors;
    }

    /// <summary>"The results added together" (ISO §2023:13.18.54.4 GR9): the counter takes what the additions since the last call have added to the separate totals. The totals
    /// are of the counter's scale, so nothing is rounded; a sum past the counter's <paramref name="digits"/> is the size error of an ADD into it, which leaves it unchanged
    /// (§2023:14.7.5) and sets the size error indicator (GR3).</summary>
    /// <returns>False when the addition was a size error.</returns>
    public bool AddTotals(int digits)
    {
        if (_summed == 0) return true;
        Int128 capacity = CobolNum.Pow10Wide(digits), content = Current(), added = _summed;
        _summed = 0;
        // |content| < capacity, so neither difference leaves the carrier.
        if (added > 0 ? added >= capacity - content : added <= -capacity - content)
        {
            SizeError = true;
            return false;
        }
        Set(content + added);
        return true;
    }

    private void Set(Int128 content)
    {
        Value = content;
        Image = null;
    }

    /// <summary>The counter's content as the addition's first operand (GR3: "consistent with the general rules of
    /// the ADD statement"): its value, or (when a store left characters that are not a numeric image) their
    /// decode through the one checked sending read, which sets EC-DATA-INCOMPATIBLE (§2023:14.6.13.2 GR2: "the
    /// content of a numeric sending item … would evaluate to false in a numeric class condition").</summary>
    private Int128 Current() => Image is null ? Value : NumericImage.ParseImageSending(Image, ImageProfile);

    /// <summary>The counter's character image under its GR1 <paramref name="profile"/>: the characters a store left
    /// (<see cref="Image"/>), else its value's DISPLAY image.</summary>
    public string ImageOf(in NumProfile profile) => Image ?? NumericImage.FormatImage(Value, profile);

    /// <summary>A procedure-division store of the counter's character image (GR12): a valid numeric image becomes the
    /// counter's value; the characters are kept as they were stored (<see cref="Image"/>) unless they are the value's
    /// own image, so a valid but non-canonical image (a plain digit in the sign position, a negative zero) reads
    /// back character for character (§2023:8.4.3.3.4 GR5).</summary>
    public void Store(string image, in NumProfile profile)
    {
        Value = NumericImage.ParseImage(image, profile);
        Image = image == NumericImage.FormatImage(Value, profile) ? null : image;
        ImageProfile = profile;
    }

    /// <summary>GR2 / §2023:14.9.21.4 GR1a: the counter set to zero and its size error indicator unset.</summary>
    public void Reset()
    {
        Set(0);
        Array.Clear(_totals);
        SizeError = false;
    }
}
