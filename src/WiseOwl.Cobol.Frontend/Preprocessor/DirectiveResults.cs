// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The frontend's ISO §2023:7.3 directive outputs for one compilation group, as one record the binder consumes
/// (<c>CompilationGroupBinder.Bind</c>): the <c>&gt;&gt;TURN</c> events (§2023:7.3.25, the group's
/// compile-time TurnState), the <c>&gt;&gt;REF-MOD-ZERO-LENGTH</c> events (§2023:7.3.23), the <c>&gt;&gt;FLAG-02</c> /
/// <c>&gt;&gt;FLAG-14</c> events (§2023:7.3.14 / §2023:7.3.15), the <c>&gt;&gt;PROPAGATE</c> events (§2023:7.3.21, folded per
/// source element for automatic propagation), the <c>&gt;&gt;COBOL-WORDS</c> map (§2023:7.3.10) and the
/// <c>&gt;&gt;LEAP-SECOND</c> events (§2023:7.3.17, folded per compilation unit), the
/// <c>&gt;&gt;DEFINE</c> compilation-variable timeline (§2023:7.3.11.4 GR1, read by <c>CONSTANT … FROM</c> at the
/// entry's own line), and the
/// position-ruled directive sites (§2023:7.3.20.3 SR4 / §2023:7.3.22.3 SR4 / §2023:7.3.25.3 SR5, where a TURN / PUSH / POP was
/// written, for the one predicate that tests lexical containment, and the sites of every directive
/// whose row carries a placement rule). A directive that gains behavior adds a member here, never a new
/// positional parameter on Bind.
/// <para>The event lists are <see cref="DirectiveTimeline{T}"/>s: each event carries the line of the
/// <c>&gt;&gt;POP</c> that revoked it (§2023:7.3.20 / §2023:7.3.22), and the CobolWordsMap value already has
/// the PUSH/POP history applied. A new member is directive state and must be claimed by a
/// <see cref="DirectiveStateRegistry"/> entry, <c>DirectiveStateStackTests</c> fails until it is, so PUSH/POP
/// cannot silently miss it.</para>
/// <para>Three members have one type, <see cref="OnOffDirectiveEvent"/>'s timeline, so every member is set by its name: a
/// positional construction could give one directive's events to another's consumer, and it does not compile.</para>
/// </summary>
public sealed record DirectiveResults
{
    /// <summary>The <c>&gt;&gt;TURN</c> events (§2023:7.3.25).</summary>
    public required DirectiveTimeline<TurnEvent> TurnEvents { get; init; }

    /// <summary>The <c>&gt;&gt;REF-MOD-ZERO-LENGTH</c> toggles (§2023:7.3.23).</summary>
    public required DirectiveTimeline<OnOffDirectiveEvent> RefModZeroLengthEvents { get; init; }

    /// <summary>The events of the flag directives (§2023:7.3.14, §2023:7.3.15).</summary>
    public required DirectiveTimeline<FlagEvent> FlagEvents { get; init; }

    /// <summary>The <c>&gt;&gt;PROPAGATE</c> toggles (§2023:7.3.21).</summary>
    public required DirectiveTimeline<OnOffDirectiveEvent> PropagateEvents { get; init; }

    /// <summary>The <c>&gt;&gt;COBOL-WORDS</c> map of the compilation group (§2023:7.3.10).</summary>
    public required CobolWordsMap CobolWordsMap { get; init; }

    /// <summary>The <c>&gt;&gt;LEAP-SECOND</c> toggles (§2023:7.3.17).</summary>
    public required DirectiveTimeline<OnOffDirectiveEvent> LeapSecondEvents { get; init; }

    /// <summary>The <c>&gt;&gt;DEFINE</c> compilation-variable timeline (§2023:7.3.11.4 GR1).</summary>
    public required DirectiveTimeline<CompilationVariableEvent> CompilationVariables { get; init; }

    /// <summary>Where each position-ruled directive was written.</summary>
    public required IReadOnlyList<DirectiveSite> DirectiveSites { get; init; }

    /// <summary>No directives at all: the OFF/empty default for every member.</summary>
    public static readonly DirectiveResults None = new()
    {
        TurnEvents = DirectiveTimeline<TurnEvent>.Empty,
        RefModZeroLengthEvents = DirectiveTimeline<OnOffDirectiveEvent>.Empty,
        FlagEvents = DirectiveTimeline<FlagEvent>.Empty,
        PropagateEvents = DirectiveTimeline<OnOffDirectiveEvent>.Empty,
        CobolWordsMap = CobolWordsMap.Empty,
        LeapSecondEvents = DirectiveTimeline<OnOffDirectiveEvent>.Empty,
        CompilationVariables = DirectiveTimeline<CompilationVariableEvent>.Empty,
        DirectiveSites = [],
    };

    /// <summary>These results with <paramref name="ops"/> (PUSH/POP ops only a later phase can place) replayed
    /// into every event timeline together with the written ones (<see cref="DirectiveTimeline{T}.WithStackOps"/>).
    /// The one caller is the front end's §2023:14.9.28.4 GR14 implicit PUSH ALL / POP ALL around an exception-checking
    /// PERFORM's handlers (<c>ImplicitOpFixedPoint</c>). A new timeline member joins this method:
    /// <c>ExceptionPerformDirectiveScopeTests</c> fails for a <see cref="DirectiveTimeline{T}"/> member it does not
    /// replay. The group-prefix value needs nothing: COBOL-WORDS cannot be written inside a compilation unit
    /// (§2023:7.3.10.3 SR1), so no PERFORM can bracket it.</summary>
    public DirectiveResults WithStackOps(IReadOnlyList<DirectiveStackOp> ops) =>
        ops.Count == 0 || !HasLineScopedEvents() ? this : this with
    {
        TurnEvents = TurnEvents.WithStackOps(ops),
        RefModZeroLengthEvents = RefModZeroLengthEvents.WithStackOps(ops),
        FlagEvents = FlagEvents.WithStackOps(ops),
        PropagateEvents = PropagateEvents.WithStackOps(ops),
        LeapSecondEvents = LeapSecondEvents.WithStackOps(ops),
        CompilationVariables = CompilationVariables.WithStackOps(ops),
    };

    /// <summary>True when any event timeline holds an event, with the conditional-compilation driver's own
    /// state changes, the front end's test for whether the GR14 implicit ops are worth a parse-tree walk.
    /// It names the same members as <see cref="WithStackOps"/>, and
    /// a new timeline member joins both.</summary>
    public bool HasLineScopedEvents() =>
        TurnEvents.Count + RefModZeroLengthEvents.Count + FlagEvents.Count + PropagateEvents.Count
        + LeapSecondEvents.Count + CompilationVariables.Count > 0;

    /// <summary>The directive results of several sources as those of their joined text (<c>SourceJoin</c>): each source's events and sites
    /// at their lines of it, in force within the source alone. <c>&gt;&gt;COBOL-WORDS</c> governs the whole compilation group
    /// (§2023:7.3.10), so the sources state one map, which the join asks before it comes here. A new member joins this method:
    /// <c>SeveralSourcesTests</c> fails for a member it does not carry.</summary>
    /// <param name="parts">Each source's results, the lines before the source and the first line after it.</param>
    internal static DirectiveResults Join(IReadOnlyList<(DirectiveResults Results, int Before, int End)> parts)
    {
        DirectiveTimeline<T> Timeline<T>(Func<DirectiveResults, DirectiveTimeline<T>> of, Func<T, int, T> moved) =>
            DirectiveTimeline<T>.Join(parts.Select(p => (of(p.Results), p.Before, p.End)), moved);
        static OnOffDirectiveEvent Moved(OnOffDirectiveEvent e, int by) => e with { Line = e.Line + by };
        return new DirectiveResults
        {
            TurnEvents = Timeline(static r => r.TurnEvents, static (e, by) => e with { Line = e.Line + by }),
            RefModZeroLengthEvents = Timeline(static r => r.RefModZeroLengthEvents, Moved),
            FlagEvents = Timeline(static r => r.FlagEvents, static (e, by) => e with { Line = e.Line + by }),
            PropagateEvents = Timeline(static r => r.PropagateEvents, Moved),
            CobolWordsMap = parts[0].Results.CobolWordsMap,
            LeapSecondEvents = Timeline(static r => r.LeapSecondEvents, Moved),
            CompilationVariables = Timeline(static r => r.CompilationVariables, static (e, by) => e with { Line = e.Line + by }),
            DirectiveSites = [.. parts.SelectMany(p => p.Results.DirectiveSites.Select(s => s with { Line = s.Line + p.Before }))],
        };
    }
}
