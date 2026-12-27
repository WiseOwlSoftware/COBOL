// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// One runtime element's <c>&gt;&gt;TURN</c> checking state at one statement, in a form that can be asked about a
/// name not known until run time (ISO/IEC 1989:2023 §2023:7.3.25.4 GR6/GR8, a directive enables/disables checking
/// "for the procedure division statements … that follow in the compilation group", so the state is a property of
/// a (source element, line), and §2023:14.6.13.1.1, "if checking for an exception that occurs is not enabled, no
/// exception condition is raised").
///
/// <para><b>Why a runtime object at all, when <see cref="ExceptionEngine"/>'s other gates are compile-time.</b>
/// Every ordinary raise site knows its exception-name at compile time, so the binder folds the TURN state there
/// and the emitter simply does not write the guard when checking is off. §2023:14.9.18.4 GR1b asks the same question
/// about a name that is not known at compile time: a callee's <c>GOBACK … RAISING LAST EXCEPTION</c> decides the
/// name at run time, and the rule localises the raise in the ACTIVATING runtime element, "an exception condition
/// is raised in the activating runtime element if checking for that exception condition is enabled in the
/// activating runtime element". So the ACTIVATING statement has to carry its own per-condition checking state
/// into the run, and this is that carrier. (The callee's TURN state at bind time would not do: it
/// is a different element's answer.)</para>
///
/// <para><b>The encoding is the directive stream, not the answer set.</b> A profile is the ordered
/// <c>(exception-name, on)</c> prefix of the element's TURN directives that governs the statement (exactly what
/// <c>TurnState.Fold</c> walks) so <see cref="Enabled"/> reproduces the compile-time fold for ANY name: last
/// matching event wins, with §2023:7.3.25.4 GR2/GR3/GR4's hierarchy expansion supplied by
/// <see cref="ExceptionCatalog.DirectiveCovers"/>, the one place that rule is written. Encoding the answer set
/// instead would mean naming every level-3 name the catalog holds at every activating statement. The profile carries the
/// activating element's EDITION with its directives, because the expansion is the edition's own list of exception-names
/// (§2002:7.2.19.3 GR3): a COBOL-2002 element's <c>&gt;&gt;TURN EC-DATA</c> does not enable an EC-DATA-OVERFLOW that a COBOL-2014
/// callee raises.</para>
///
/// <para>File-scoped directives (<c>&gt;&gt;TURN EC-I-O … FILE F1</c>) are deliberately absent: GR6 scopes those
/// to statements referencing that file, and an activating statement references none, the compile-time query is
/// <c>Enabled(name, file: null, line)</c>, whose fold skips them, so the profile that feeds this must too.</para>
/// </summary>
public sealed class EcCheckingProfile
{
    /// <summary>No directive governs the site: every query is disabled (the §2023:7.3.25.4 GR1 default).</summary>
    public static readonly EcCheckingProfile None = new("", 0, []);

    /// <summary>The profile of an activation written in no statement: a report clause's, or a file or occurs-depending clause's subscript. A TURN directive governs procedure
    /// division statements (§2023:7.3.25.4 GR6), so the state that applies is the one of the statement that evaluates the clause, which it leaves in
    /// <see cref="ExceptionEngine.ClauseChecking"/>. Asked for a name itself it enables none.</summary>
    public static readonly EcCheckingProfile OfEvaluatingStatement = new("*", 0, []);

    private static readonly ConcurrentDictionary<string, EcCheckingProfile> Cache = new(StringComparer.Ordinal);

    private readonly (string Ec, bool On)[] _events;

    /// <summary>The activating element's edition (its <c>--std</c> year), the list of exception-names its hierarchy names expand to.</summary>
    private readonly int _dialectLevel;

    /// <summary>The wire form: see <see cref="Of"/>. Rendered as a C# string literal at the activating site,
    /// so a profile costs one interned literal and no allocation on the call path.</summary>
    public string Encoded { get; }

    private EcCheckingProfile(string encoded, int dialectLevel, (string Ec, bool On)[] events)
    {
        Encoded = encoded;
        _dialectLevel = dialectLevel;
        _events = events;
    }

    /// <summary>Build a profile from its ordered events in the edition <paramref name="dialectLevel"/> (the compiler side,
    /// <c>TurnState.ProfileAt</c>).</summary>
    /// <param name="events">The exception-names of the TURN directives in source order, each with whether it turns checking
    /// on.</param>
    /// <param name="dialectLevel">The edition as its year.</param>
    public static EcCheckingProfile FromEvents(IEnumerable<(string Ec, bool On)> events, int dialectLevel)
    {
        var list = events.Select(e => (Ec: CobolNames.UpperFold(e.Ec), e.On)).ToArray();
        if (list.Length == 0) return None;
        return new EcCheckingProfile(
            dialectLevel.ToString(System.Globalization.CultureInfo.InvariantCulture) + ":"
            + string.Join(";", list.Select(e => (e.On ? "+" : "-") + e.Ec)), dialectLevel, list);
    }

    /// <summary>Parse (once per distinct literal) the wire form emitted at an activating statement:
    /// <c>"2023:+EC-USER;-EC-SIZE-OVERFLOW"</c>, the activating element's edition, then its directives in source order,
    /// <c>+</c> = CHECKING ON, <c>-</c> = CHECKING OFF; the empty string = <see cref="None"/>. Cached because the literal is
    /// interned and the same site is reached many times. A literal with no edition is no profile this compiler writes, and
    /// it fails loudly rather than being read against an edition it does not name.</summary>
    /// <param name="encoded">The literal; null or empty is <see cref="None"/>.</param>
    public static EcCheckingProfile Of(string? encoded)
    {
        if (string.IsNullOrEmpty(encoded)) return None;
        return Cache.GetOrAdd(encoded, static s =>
        {
            int colon = s.IndexOf(':', StringComparison.Ordinal);
            if (colon <= 0 || !int.TryParse(s.AsSpan(0, colon), System.Globalization.NumberStyles.None,
                    System.Globalization.CultureInfo.InvariantCulture, out int dialectLevel))
                throw new FormatException($"checking profile '{s}' does not begin with its edition ('<year>:')");
            var parts = s[(colon + 1)..].Split(';', StringSplitOptions.RemoveEmptyEntries);
            var evs = new (string, bool)[parts.Length];
            for (int i = 0; i < parts.Length; i++)
                evs[i] = (CobolNames.UpperFold(parts[i][1..]), parts[i][0] == '+');
            return new EcCheckingProfile(s, dialectLevel, evs);
        });
    }

    /// <summary>Is checking for level-3 <paramref name="level3"/> enabled at the statement this profile
    /// describes? The last directive covering the name wins (§2023:7.3.25.4 GR6/GR8, enabled/disabled "until" the
    /// next toggle); no covering directive is the GR1 default, disabled.</summary>
    /// <param name="level3">The exception-name; null or empty is not checked.</param>
    public bool Enabled(string? level3)
    {
        if (string.IsNullOrEmpty(level3)) return false;
        bool on = false;
        foreach (var (ec, evOn) in _events)
            if (ExceptionCatalog.DirectiveCovers(ec, level3, _dialectLevel)) on = evOn;
        return on;
    }

    /// <summary>True when no directive governs the site at all: the emitter's zero-scaffolding gate (an
    /// activating statement in an element with no TURN gets no checking scaffolding).</summary>
    public bool IsEmpty => _events.Length == 0;
}
