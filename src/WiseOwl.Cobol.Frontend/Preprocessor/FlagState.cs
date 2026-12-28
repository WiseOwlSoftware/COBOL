// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The one on/off fold of the migration-flagging directives (ISO §2023:7.3.14 FLAG-02, §2023:7.3.15 FLAG-14, §2002:7.2.11
/// FLAG-85, §2002:7.2.12 FLAG-NATIVE-ARITHMETIC): whether an option is flagging at a site. The most recent
/// toggle affecting the option (<see cref="FlagEvent.Affects"/>: its own directive, naming it or selecting <c>ALL</c>, an
/// <c>ALL … OFF</c> is the GR2 "turns off all flagging options" reset) that precedes the site and is still in effect there
/// wins; with none, the option is OFF, every option's default (§2023:7.3.14.4 GR5 / §2023:7.3.15.4 GR5). A POP-revoked toggle
/// is not in effect (§2023:7.3.20.4 GR1/GR3).
/// <para>Two readers ask it, through the one reading of a toggle (<see cref="FlagEvent.Affects"/>): the
/// compiler's <c>FlagConformancePass</c> at a construct's line of the final preprocessed text (<see cref="Build"/>,
/// <see cref="IsOnAt"/>: the toggles are strictly before the site, because a directive occupies its own line and applies to the
/// text that follows it, the <c>&gt;&gt;TURN</c> GR2 discipline), and the conditional-compilation stage at the directive line
/// it is reading (<see cref="Scan"/>), for the frontend-inline FLAG-14 options b and c whose constructs never reach the parse
/// tree.</para>
/// </summary>
public sealed class FlagState
{
    private readonly DirectiveTimeline<FlagEvent> _events;
    private readonly Dictionary<FlagOption, DirectiveTimeline<FlagEvent>> _byOption;

    /// <summary>The empty state: no directive; every option is OFF (the GR5 default) at every line.</summary>
    public static readonly FlagState Empty = new(DirectiveTimeline<FlagEvent>.Empty);

    private FlagState(DirectiveTimeline<FlagEvent> events)
    {
        _events = events;
        _byOption = events.By(e => Enum.GetValues<FlagOption>().Where(e.Affects));
    }

    /// <summary>Build the state from the frontend's directive events (already syntax-checked by
    /// <see cref="FlagDirectiveProcessor"/>). Null/empty ⇒ the OFF default everywhere. A
    /// <see cref="DirectiveTimeline{T}"/> carries the PUSH/POP history: a POP-revoked toggle is skipped
    /// (§2023:7.3.20.4 GR1/GR3).</summary>
    public static FlagState Build(IReadOnlyList<FlagEvent>? events)
        => events is null || events.Count == 0 ? Empty : new FlagState(DirectiveTimeline<FlagEvent>.Of(events));

    /// <summary>Whether <paramref name="option"/> is flagging (ON) at a construct on <paramref name="siteLine"/> of the final
    /// preprocessed text.</summary>
    public bool IsOnAt(int siteLine, FlagOption option) =>
        _byOption.TryGetValue(option, out var events) && events.TryLastInEffectBefore(siteLine, e => e.Line, out var last) && last.On;

    /// <summary>Whether any option is (or could be) flagging anywhere, lets the pass skip the whole parse-tree
    /// walk when no flag directive is present (the zero-overhead invariant: a source with no flag directive is
    /// never walked).</summary>
    public bool Any => _events.Count > 0;

    /// <summary>
    /// The state as the conditional-compilation stage builds it: the options each directive has turned on so far, asked at
    /// the directive line it is reading, every toggle read is before it. A PUSH saves, and a POP restores, each directive's
    /// options through <see cref="CarrierFor"/> on the stage's own <see cref="DirectiveStateStack"/> (§2023:7.3.22.4 GR1 /
    /// §2023:7.3.20.4 GR1), exactly what the compile-time timeline's revocation does.
    /// </summary>
    public sealed class Scan
    {
        private readonly Dictionary<FlagDirective, ImmutableHashSet<FlagOption>> _on = [];

        /// <summary>Record one parsed flag-directive toggle (<see cref="FlagDirectiveLine.TryParse"/>'s
        /// result).</summary>
        public void Apply(FlagDirective which, IReadOnlyList<FlagOption> options, bool on)
        {
            var toggled = Enum.GetValues<FlagOption>().Where(new FlagEvent(0, which, on, options).Affects);
            _on[which] = on ? OptionsOn(which).Union(toggled) : OptionsOn(which).Except(toggled);
        }

        private ImmutableHashSet<FlagOption> OptionsOn(FlagDirective which) => _on.GetValueOrDefault(which, []);

        /// <summary>Whether <paramref name="option"/> is flagging at the directive line being read.</summary>
        public bool IsOn(FlagOption option) => OptionsOn(FlagOptions.Info(option).Directive).Contains(option);

        /// <summary>The PUSH/POP carrier of one directive's options (§2023:7.3.22.4 GR1 / §2023:7.3.20.4 GR1):
        /// FLAG-02 and FLAG-14 are two directives, saved and restored independently.</summary>
        public IDirectiveStateCarrier CarrierFor(FlagDirective which) =>
            new DirectiveValueCarrier<ImmutableHashSet<FlagOption>>(() => OptionsOn(which), saved => _on[which] = saved);
    }
}
