// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The compile-time resolution of an <c>{ ON | OFF }</c> toggle directive (kb/Work PB6668): the source-ordered
/// <see cref="OnOffDirectiveEvent"/>s of one directive, folded at a line to decide whether ON is in effect there. One
/// fold serves every such directive, each read at its own site:
/// <list type="bullet">
/// <item><c>&gt;&gt;PROPAGATE</c> (ISO/IEC 1989:2023 §2023:7.3.21; kb/Work PB1119), folded at a source element's first line:
/// §2023:7.3.21.4 GR1 enables automatic propagation for "functions, methods, and programs that follow in the compilation
/// group", GR3 disables it the same way for OFF, and GR4 makes PROPAGATE OFF the group's default. What an enabled element
/// DOES with it is the emitter's (<c>EcEmitter.EmitSelection</c>, §2023:14.6.13.1.3 GR6).</item>
/// <item><c>&gt;&gt;REF-MOD-ZERO-LENGTH</c> (§2023:7.3.23), folded per reference-modification site to decide whether a
/// zero-length result is ALLOWED there (§2023:8.4.3.3.4 GR5c); absent or OFF, a zero-length result raises
/// EC-BOUND-REF-MOD (§2023:7.3.23.3 GR1). Its FLAG-14 option also asks <see cref="IsUnspecifiedAt"/>.</item>
/// <item><c>&gt;&gt;LEAP-SECOND</c> (§2023:7.3.17; kb/Work PB65, PB1378), folded at a compilation unit's first line to decide
/// whether a formatted-time argument's seconds subfield may be 60 (§2023:15.3.3.3) and whether standard numeric time
/// form is bounded at 86,401 (§2023:7.3.17.4 GR4) for that unit; absent, OFF is implied (GR1). A directive written
/// between two sibling units (outside both, §2023:7.3.17.3 SR1) governs the units after it and not the one before.</item>
/// </list>
/// The fold is over events with <c>Line &lt; siteLine</c>, strict, because a compiler directive "applies to all of the
/// source text and library text that follows" (§2023:7.3.4 GR5) and occupies its own line; the LAST live event wins,
/// and OFF is every one of the three directives' default.
/// </summary>
public sealed class OnOffDirectiveState
{
    private readonly DirectiveTimeline<OnOffDirectiveEvent> _events;

    /// <summary>The empty state: no directive, so every site is OFF (each directive's default).</summary>
    public static readonly OnOffDirectiveState Empty = new(DirectiveTimeline<OnOffDirectiveEvent>.Empty);

    private OnOffDirectiveState(DirectiveTimeline<OnOffDirectiveEvent> events) => _events = events;

    /// <summary>Build the state from the frontend's directive events (introduction-gated and operand-checked at the
    /// directive-recognition point, collected by <c>OnOffDirectiveStage</c>). Null or empty is the OFF default
    /// everywhere. A <see cref="DirectiveTimeline{T}"/> carries the PUSH/POP history: a POP-revoked toggle is skipped
    /// (§2023:7.3.20.4 GR1/GR3; kb/Work PB941).</summary>
    public static OnOffDirectiveState Build(IReadOnlyList<OnOffDirectiveEvent>? events)
        => events is null || events.Count == 0 ? Empty : new OnOffDirectiveState(DirectiveTimeline<OnOffDirectiveEvent>.Of(events));

    /// <summary>Is ON in effect at <paramref name="siteLine"/>? The most recent live toggle strictly BEFORE the site
    /// wins; OFF when none precedes it. The fold is the timeline's one
    /// <see cref="DirectiveTimeline{T}.TryLastInEffectBefore"/>.</summary>
    public bool IsOnAt(int siteLine) => _events.TryLastInEffectBefore(siteLine, ev => ev.Line, out var last) && last.On;

    /// <summary>Whether the directive is NOT explicitly specified (neither ON nor OFF) at <paramref name="siteLine"/>:
    /// no live toggle precedes the site (none, or every one was revoked by a POP back to the unspecified state, kb/Work
    /// PB941). This is the tri-state distinction <see cref="IsOnAt"/> cannot make (it folds absence to OFF): the FLAG-14
    /// REF-MOD-ZERO-LENGTH option (§2023:7.3.15.4 GR4i) flags a reference modification ONLY when the
    /// <c>&gt;&gt;REF-MOD-ZERO-LENGTH</c> directive is in this unspecified state (and EC-BOUND-REF-MOD checking is on).</summary>
    public bool IsUnspecifiedAt(int siteLine) => !_events.TryLastInEffectBefore(siteLine, ev => ev.Line, out _);
}
