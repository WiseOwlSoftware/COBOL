// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The control hierarchy of one report (ISO §2023:13.18.16 CONTROL clause): its control data items major → minor, each
/// with its prior control (GR3), the break test (GR3), the save-current / store-prior exchange of a control break and of
/// TERMINATE (GR4a; §2023:14.9.46.4 GR3a, GR3d), and the control values a page group sees while a break's control
/// footings print. An owned collaborator of <see cref="CobolReport"/>, which runs the break's footings
/// and headings (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class ReportControlBreaks(CobolReport report, ReportState state)
{
    /// <summary>The report the controls belong to: its edition for a dialect question.</summary>
    private readonly CobolReport _report = report;

    /// <summary>Where the prior controls are: they outlive the activation this description belongs to.</summary>
    private readonly ReportState _state = state;

    /// <summary>One CONTROL operand (ISO §2023:13.18.16): FINAL or a data item reached through generated get/set
    /// delegates over the program's typed storage. The character image is what §2023:13.18.16.4 GR3's prior control
    /// SAVES and RESTORES (representation-faithful for every category); whether two images are EQUAL is the
    /// program's own comparison, <see cref="Equal"/>.</summary>
    private sealed class ControlEntry(PriorControl prior, bool isFinal, Func<string> get, Action<string> set, Func<string, string, bool>? equal)
    {
        public bool IsFinal { get; } = isFinal;
        public Func<string> Get { get; } = get;
        public Action<string> Set { get; } = set;

        /// <summary>⛔ THE BREAK TEST IS THE PROGRAM'S RELATION CONDITION, NOT AN ORDINAL IMAGE COMPARE.
        /// §2023:13.18.16.4 GR3 tests each control data item "for equality with the corresponding prior
        /// control", and §2023:12.3.6.4 GR11c names that comparison — "Implicitly specified by the presence of a
        /// CONTROL clause in a report description entry" — among those whose truth value the alphanumeric and
        /// national PROGRAM COLLATING SEQUENCES determine. The compiler supplies the comparison the item's category
        /// takes under the program's sequence (the collated <c>CobolString.Compare</c> a relation condition over
        /// the same item renders); for an image-carried numeric item the comparison of two numeric operands
        /// (<see cref="CobolReport.NumericControlEqual"/>: §2023:8.8.4.2.4 "Zero is considered a unique value
        /// regardless of the sign"; §1985:XIII.3.7.4 GR3a, since -0 and +0 are two images of one value); null where
        /// that comparison IS code-unit equality of the two equal-length images — no program collating sequence in
        /// effect, or a boolean item (§2023:8.8.4.2.8 collates neither) or a numeric one that is not image-carried,
        /// whose image is a function of its value.</summary>
        public Func<string, string, bool>? Equal { get; } = equal;

        /// <summary>The saved image of the prior control, null until the first GENERATE saves one (§2023:13.18.16.4 GR3).</summary>
        public string? Prior { get => _prior.Image; set => _prior.Image = value; }
        private readonly PriorControl _prior = prior;

        /// <summary>§2023:13.18.16.4 GR3 — has this control data item changed from its prior control?</summary>
        public bool ChangedFrom(string prior)
        {
            string current = Get();
            return !(Equal?.Invoke(current, prior) ?? string.Equals(current, prior, StringComparison.Ordinal));
        }
    }

    private readonly List<ControlEntry> _controls = [];   // major→minor (FINAL, if present, is index 0 — GR2)

    /// <summary>Register the next CONTROL operand, major → minor (<see cref="CobolReport.AddControl"/>).</summary>
    internal void Add(bool isFinal, Func<string> get, Action<string> set, Func<string, string, bool>? equal) =>
        _controls.Add(new ControlEntry(_state.Prior(_controls.Count), isFinal, get, set, equal));

    /// <summary>The number of CONTROL operands, FINAL included.</summary>
    internal int Count => _controls.Count;

    /// <summary>The priors exist: the first GENERATE since INITIATE has saved them (<see cref="SavePriors"/>).</summary>
    internal bool HasPriors => _controls.Count > 0 && _controls[0].Prior is not null;

    /// <summary>INITIATE: no prior control exists until the first GENERATE saves one (§2023:13.18.16.4 GR3).</summary>
    internal void ClearPriors()
    {
        foreach (var c in _controls) c.Prior = null;
    }

    /// <summary>§2023:13.18.16.4 GR3: the first GENERATE saves each control item in its prior control.</summary>
    internal void SavePriors()
    {
        foreach (var c in _controls) c.Prior = c.Get();
    }

    /// <summary>§2023:13.18.16.4 GR4a's tail: the values saved at the break go back into the control items and become
    /// the new priors.</summary>
    internal void AdoptCurrent(string[] current)
    {
        for (int i = 0; i < _controls.Count; i++)
        {
            _controls[i].Set(current[i]);
            _controls[i].Prior = current[i];
        }
    }

    /// <summary>§2023:14.9.46.4 GR3d: the control items get back the values they had at the start of the TERMINATE.</summary>
    internal void RestoreCurrent(string[] current)
    {
        for (int i = 0; i < _controls.Count; i++) _controls[i].Set(current[i]);
    }

    /// <summary>Run <paramref name="footings"/> as the footing phase of a break whose saved values are
    /// <paramref name="current"/> (<see cref="_footingPhaseCurrent"/>).</summary>
    internal void InFootingPhase(string[] current, Action footings)
    {
        _footingPhaseCurrent = current;
        try { footings(); }
        finally { _footingPhaseCurrent = null; }
    }

    /// <summary>⛔ THE ONE SAVE-CURRENT / STORE-PRIOR STEP — a control break's (§2023:13.18.16.4 GR4a: "the current contents of
    /// control data items are saved and the corresponding prior controls are stored in the control data items before any
    /// control footing is printed") and TERMINATE's GR3a (§2023:14.9.46.4). It is TWO PASSES: every control's current value is
    /// saved FIRST, then every prior is stored. Two controls may "refer to the same physical data item or to overlapping
    /// data items" (§2023:13.18.16.3 SR6), so a prior stored into the shared bytes before the next control's current is read
    /// would corrupt that control's saved value and, at the restore, the program's own item. Returns the
    /// saved current values, major → minor, for the restore.</summary>
    internal string[] SaveCurrentRestorePriors()
    {
        var current = new string[_controls.Count];
        for (int i = 0; i < _controls.Count; i++) current[i] = _controls[i].Get();
        for (int i = 0; i < _controls.Count; i++)
            if (_controls[i].Prior is { } prior) _controls[i].Set(prior);
        return current;
    }

    /// <summary>The most-major control level whose CURRENT value differs from its prior (§2023:13.18.16.4 GR3 —
    /// tested major→minor, the first change wins; FINAL never breaks mid-report, GR2), by the program's own
    /// comparison (<see cref="ControlEntry.ChangedFrom"/>). Null when no break.</summary>
    internal int? DetectBreakLevel()
    {
        for (int i = 0; i < _controls.Count; i++)
        {
            if (_controls[i].IsFinal) continue;
            if (_controls[i].Prior is { } prior && _controls[i].ChangedFrom(prior))
                return i;
        }
        return null;
    }

    /// <summary>⛔ WHICH CONTROL VALUES A PAGE GROUP SEES WHILE A CONTROL FOOTING'S PHASE HAS THE PRIORS IN PLACE
    /// (<see cref="DialectBehavior.ControlFootingPageGroupsSeePriorControlValues"/>). §2023:13.18.16.4 GR4a, and
    /// the 2002 text it carries forward, give "any reference to a control data item" while the footings print the PRIOR
    /// value, and say so of a page heading or page footing a footing's page advance reaches. §1985:XIII.3.20.4 GR13a
    /// and b) give the prior values ONLY to a control footing's own USE procedure and SOURCE clauses (and, at TERMINATE,
    /// the report footing's); GR13 c): "All other data item references within report groups and their USE procedures
    /// access the current values that are contained within the data items at the time the report group is processed".
    /// So at --std 85 the page footing, the page heading and the OR PAGE control headings that page advance (or the
    /// TERMINATE page footing) processes see <paramref name="current"/> — the values saved at the break — and the priors
    /// are put back for the footing's own lines. <paramref name="current"/> is null outside a footing phase (and with
    /// no CONTROL clause): nothing to exchange. Two passes, as <see cref="SaveCurrentRestorePriors"/>: controls may
    /// share bytes (§2023:13.18.16.3 SR6).</summary>
    internal void WithPageGroupControlValues(string[]? current, Action present)
    {
        if (current is null || DialectBehaviors.IsActive(DialectBehavior.ControlFootingPageGroupsSeePriorControlValues, _report.Edition))
        {
            present();
            return;
        }
        var priors = new string[_controls.Count];
        for (int i = 0; i < _controls.Count; i++) priors[i] = _controls[i].Get();
        for (int i = 0; i < _controls.Count; i++) _controls[i].Set(current[i]);
        try { present(); }
        finally { for (int i = 0; i < _controls.Count; i++) _controls[i].Set(priors[i]); }
    }

    /// <summary>The control values saved at a control break (or at TERMINATE's GR3a), non-null exactly while that break's
    /// control footings are being processed — the footing phase during which the control items hold their PRIORS
    /// (§2023:13.18.16.4 GR4a). Read by a page advance through <see cref="WithFootingPhasePageGroupValues"/>.</summary>
    private string[]? _footingPhaseCurrent;

    /// <summary><see cref="WithPageGroupControlValues"/> for the page groups a page advance presents: the values of the
    /// footing phase in progress, if any (<see cref="ReportGroupPresentation.AdvancePage"/>).</summary>
    internal void WithFootingPhasePageGroupValues(Action present) => WithPageGroupControlValues(_footingPhaseCurrent, present);
}
