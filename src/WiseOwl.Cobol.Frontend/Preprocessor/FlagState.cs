// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// ⛔ THE ONE ON/OFF FOLD of the migration-flagging directives (ISO §2023:7.3.14 FLAG-02, §2023:7.3.15 FLAG-14, §2002:7.2.11
/// FLAG-85, §2002:7.2.12 FLAG-NATIVE-ARITHMETIC; kb/Work PB2737): whether an option is flagging at a site. The most recent
/// toggle AFFECTING the option (<see cref="FlagEvent.Affects"/>: its own directive, naming it or selecting <c>ALL</c> — an
/// <c>ALL … OFF</c> is the GR2 "turns off all flagging options" reset) that precedes the site and is still in effect there
/// wins; with none, the option is OFF, every option's default (§2023:7.3.14.4 GR5 / §2023:7.3.15.4 GR5). A POP-revoked toggle
/// is not in effect (§2023:7.3.20.4 GR1/GR3; kb/Work PB941).
/// <para>Two readers ask it, through the one fold (<see cref="IsOn(DirectiveTimeline{FlagEvent}, int, FlagOption)"/>): the
/// compiler's <c>FlagConformancePass</c> at a construct's line of the final preprocessed text (<see cref="Build"/>,
/// <see cref="IsOnAt"/>: the toggles are strictly BEFORE the site, because a directive occupies its own line and applies to the
/// text that FOLLOWS it, the <c>&gt;&gt;TURN</c> GR2 discipline), and the conditional-compilation stage at the directive line
/// it is reading (<see cref="Scan"/>), for the frontend-inline FLAG-14 options b and c whose constructs never reach the parse
/// tree.</para>
/// </summary>
public sealed class FlagState
{
    private readonly DirectiveTimeline<FlagEvent> _events;

    /// <summary>The empty state — no directive; every option is OFF (the GR5 default) at every line.</summary>
    public static readonly FlagState Empty = new(DirectiveTimeline<FlagEvent>.Empty);

    private FlagState(DirectiveTimeline<FlagEvent> events) => _events = events;

    /// <summary>Build the state from the frontend's directive events (already syntax-checked by
    /// <see cref="FlagDirectiveProcessor"/>). Null/empty ⇒ the OFF default everywhere. A
    /// <see cref="DirectiveTimeline{T}"/> carries the PUSH/POP history: a POP-revoked toggle is skipped
    /// (§2023:7.3.20.4 GR1/GR3; kb/Work PB941).</summary>
    public static FlagState Build(IReadOnlyList<FlagEvent>? events)
        => events is null || events.Count == 0 ? Empty : new FlagState(DirectiveTimeline<FlagEvent>.Of(events));

    /// <summary>Whether <paramref name="option"/> is flagging (ON) at a construct on <paramref name="siteLine"/> of the final
    /// preprocessed text.</summary>
    public bool IsOnAt(int siteLine, FlagOption option) => IsOn(_events, siteLine, option);

    /// <summary>Whether ANY option is (or could be) flagging anywhere — lets the pass skip the whole parse-tree
    /// walk when no FLAG directive is present (the zero-overhead invariant: a source with no FLAG directive is
    /// never walked).</summary>
    public bool Any => _events.Count > 0;

    /// <summary>THE fold: the last toggle in effect before <paramref name="siteLine"/> that affects <paramref name="option"/>
    /// decides; none ⇒ OFF (§2023:7.3.14.4 GR5 / §2023:7.3.15.4 GR5).</summary>
    private static bool IsOn(DirectiveTimeline<FlagEvent> events, int siteLine, FlagOption option) =>
        events.TryLastInEffectBefore(siteLine, e => e.Line, out var last, e => e.Affects(option)) && last.On;

    /// <summary>
    /// The state as the conditional-compilation stage builds it: the toggles it has read so far, in encounter order, asked at
    /// the directive line it is reading — every toggle read is before it. A PUSH saves, and a POP restores, each directive's
    /// toggles through <see cref="CarrierFor"/> on the stage's own <see cref="DirectiveStateStack"/> (§2023:7.3.22.4 GR1 /
    /// §2023:7.3.20.4 GR1): restoring drops the toggles read since the save, exactly what the compile-time timeline's
    /// revocation does. A toggle's <see cref="FlagEvent.Line"/> here is its encounter ordinal, the order the fold reads.
    /// </summary>
    public sealed class Scan
    {
        private readonly List<FlagEvent> _live = [];
        private int _ordinal;

        /// <summary>Record one parsed <c>&gt;&gt;FLAG-02</c>/<c>&gt;&gt;FLAG-14</c> toggle (<see cref="FlagDirectiveLine.TryParse"/>'s
        /// result).</summary>
        public void Apply(FlagDirective which, IReadOnlyList<FlagOption> options, bool on) =>
            _live.Add(new FlagEvent(++_ordinal, which, on, options));

        /// <summary>Whether <paramref name="option"/> is flagging at the directive line being read.</summary>
        public bool IsOn(FlagOption option) => FlagState.IsOn(DirectiveTimeline<FlagEvent>.Of(_live), int.MaxValue, option);

        /// <summary>The PUSH/POP carrier of one directive's toggles (§2023:7.3.22.4 GR1 / §2023:7.3.20.4 GR1; kb/Work PB941) —
        /// FLAG-02 and FLAG-14 are two directives, saved and restored independently. Its state is how many of the directive's
        /// toggles are live; restoring keeps that many and drops the later ones. A toggle of one directive never affects an
        /// option of another, so their interleaving is immaterial to the fold.</summary>
        public IDirectiveStateCarrier CarrierFor(FlagDirective which) =>
            new DirectiveValueCarrier<int>(() => _live.Count(e => e.Which == which), keep => Restore(which, keep));

        private void Restore(FlagDirective which, int keep)
        {
            int seen = 0;
            for (int k = 0; k < _live.Count; k++)
            {
                if (_live[k].Which != which || ++seen <= keep) continue;
                _live.RemoveAt(k--);
            }
        }
    }
}
