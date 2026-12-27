// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The TextMate engine Visual Studio Code runs a grammar with, reduced to what the grammar of editors/vscode/ uses: match rules,
/// begin and end, begin and while, captures with a scope or with rules of their own, and includes of the repository. Of the rules
/// that match, the one that matches earliest applies, and of several there the first one written; a region's end is asked before
/// the rules inside it.
/// </summary>
internal sealed class TextMateTokenizer
{
    private readonly Dictionary<string, List<Rule>> _repository = [];
    private readonly List<Rule> _root;
    private readonly List<Region> _open = [];

    private abstract record Rule;

    private sealed record Include(string Name) : Rule;

    private sealed record Group(List<Rule> Rules) : Rule;

    private sealed record Match(Regex Expression, string? Scope, List<Capture> Captures) : Rule;

    private sealed record Region(Regex Begin, string? Scope, List<Capture> Captures, Regex? End, List<Capture> EndCaptures, Regex? While, List<Rule> Rules) : Rule;

    private sealed record Capture(int Number, string? Scope, List<Rule>? Rules);

    public TextMateTokenizer(string grammar)
    {
        using var document = JsonDocument.Parse(grammar);
        _root = Rules(document.RootElement);
        foreach (var entry in document.RootElement.GetProperty("repository").EnumerateObject()) _repository[entry.Name] = [Read(entry.Value)];
    }

    private static List<Rule> Rules(JsonElement holder) =>
        holder.TryGetProperty("patterns", out var patterns) ? [.. patterns.EnumerateArray().Select(Read)] : [];

    private static Rule Read(JsonElement rule)
    {
        if (Text("include") is { } include)
            return new Include(include.StartsWith('#') ? include[1..] : throw new NotSupportedException($"an include of {include}"));
        if (Text("match") is { } match) return new Match(Expression(match), Text("name"), Captures("captures"));
        if (Text("begin") is { } begin)
            return new Region(Expression(begin), Text("name"), Captures("beginCaptures"), Text("end") is { } end ? Expression(end) : null,
                Captures("endCaptures"), Text("while") is { } goesOn ? Expression(goesOn) : null, Rules(rule));
        return new Group(Rules(rule));

        string? Text(string property) => rule.TryGetProperty(property, out var value) ? value.GetString() : null;

        List<Capture> Captures(string property) => !rule.TryGetProperty(property, out var captures) ? []
            : [.. captures.EnumerateObject().Select(c => new Capture(int.Parse(c.Name, System.Globalization.CultureInfo.InvariantCulture),
                c.Value.TryGetProperty("name", out var name) ? name.GetString() : null,
                c.Value.TryGetProperty("patterns", out _) ? Rules(c.Value) : null))];
    }

    private static Regex Expression(string pattern) => new(pattern, RegexOptions.CultureInvariant);

    /// <summary>The scopes of each character of the next line of the text, the outermost first.</summary>
    public List<string>[] Line(string text)
    {
        var scopes = new List<string>[text.Length];
        for (int i = 0; i < scopes.Length; i++) scopes[i] = [];
        int ended = _open.FindIndex(r => r.While is { } goesOn && !goesOn.IsMatch(text));
        if (ended >= 0) _open.RemoveRange(ended, _open.Count - ended);
        Scan(text, 0, text.Length, _root, scopes, _open);
        return scopes;
    }

    /// <summary>Apply the rules to <paramref name="line"/> from <paramref name="at"/> to <paramref name="end"/>, which ends the text the
    /// expressions see. <paramref name="open"/> is the open regions, null inside a capture, where none can open.</summary>
    private void Scan(string line, int at, int end, List<Rule> rules, List<string>[] scopes, List<Region>? open)
    {
        string text = line[..end];
        foreach (var region in open ?? []) Mark(scopes, at, end, region.Scope);
        for (int steps = 0; at <= end; steps++)
        {
            if (steps > 10 * (end + 1)) throw new InvalidOperationException($"the grammar does not get on in: {line}");
            var inside = open is { Count: > 0 } ? open[^1] : null;
            var closing = inside?.End?.Match(text, at) is { Success: true } closes ? closes : null;
            var (rule, match) = First(inside?.Rules ?? rules, text, at);
            if (closing is not null && (match is null || closing.Index <= match.Index))
            {
                for (int i = closing.Index + closing.Length; i < end; i++) scopes[i].Remove(inside!.Scope!);
                Captured(closing, inside!.EndCaptures);
                open!.RemoveAt(open.Count - 1);
                at = closing.Index + closing.Length;
                continue;
            }
            if (match is null) return;
            int past = match.Index + match.Length;
            switch (rule)
            {
                case Match m:
                    Mark(scopes, match.Index, past, m.Scope);
                    Captured(match, m.Captures);
                    if (match.Length == 0) return;
                    break;
                case Region r:
                    (open ?? throw new NotSupportedException("a region inside a capture")).Add(r);
                    Mark(scopes, match.Index, end, r.Scope);
                    Captured(match, r.Captures);
                    break;
            }
            at = past;
        }

        void Captured(System.Text.RegularExpressions.Match match, List<Capture> captures)
        {
            foreach (var capture in captures)
            {
                var group = match.Groups[capture.Number];
                if (!group.Success || group.Length == 0) continue;
                Mark(scopes, group.Index, group.Index + group.Length, capture.Scope);
                if (capture.Rules is { } own) Scan(line, group.Index, group.Index + group.Length, own, scopes, open: null);
            }
        }
    }

    private (Rule? Rule, System.Text.RegularExpressions.Match? Match) First(List<Rule> rules, string text, int at)
    {
        Rule? first = null;
        System.Text.RegularExpressions.Match? earliest = null;
        foreach (var rule in Flat(rules))
        {
            var match = (rule is Match m ? m.Expression : ((Region)rule).Begin).Match(text, at);
            if (match.Success && (earliest is null || match.Index < earliest.Index)) (first, earliest) = (rule, match);
            if (earliest?.Index == at) break;
        }
        return (first, earliest);
    }

    private IEnumerable<Rule> Flat(List<Rule> rules) => rules.SelectMany(rule => rule switch
    {
        Include include => Flat(_repository[include.Name]),
        Group group => Flat(group.Rules),
        _ => [rule],
    });

    private static void Mark(List<string>[] scopes, int from, int to, string? scope)
    {
        if (scope is null) return;
        for (int i = from; i < to; i++) scopes[i].Add(scope);
    }
}
