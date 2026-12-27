// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>A message that cites 2023's rules, restated in the numbers of COBOL-2002 or COBOL-2014.
/// One algorithm, <see cref="Restate"/>, over two generated tables: the compiler's covers
/// every rule of the standard (<c>RuleChains.Iso.g.cs</c>, asked by <c>EditionInfo.CitingInForce</c> for every diagnostic), the run
/// time's the rules its own messages cite (<c>IsoCitations.g.cs</c>, asked by <see cref="InForce"/> for every exception a program ends
/// with). Both are written by <c>scripts/spec/iso_rule_chains.py</c> from the transcriptions.</summary>
public static partial class IsoCitations
{
    /// <summary>A citation in the edition form, its locator and its rule (canonical or spaced: <c>SR 5</c>), as
    /// <c>scripts/spec/citation.py</c>'s <c>PATTERN</c> and <c>RULE</c> read it.</summary>
    [GeneratedRegex(@"§(?<edition>\d{4}):(?<locator>[A-Z0-9]+(?:\.[A-Z0-9]+)*)(?![a-z])"
        + @"(?: (?<rule>(?<kind>SR|GR|AR|RV) ?(?:L\d+\.\d+|\d+)(?:\.?(?:[a-z]|\d+))*(?![a-z])|Format \d+|p\d+|Table (?:[A-Z]\.)?\d+(?: row \d+)?|item \S+))?", RegexOptions.CultureInvariant)]
    private static partial Regex Citation { get; }

    /// <summary>A further designator of the same clause written in the one breath (<c>SR3, SR5</c>, <c>GR6/GR7</c>, <c>SR1 and SR2</c>):
    /// <c>citation.py</c>'s <c>_CHAIN</c>.</summary>
    [GeneratedRegex(@"\G\s*(?:[/,;&–—-]|\band\b|\bor\b)\s*(?<rule>(?<kind>SR|GR|AR|RV) ?\d{1,3}(?:[a-z](?![a-z]))?)(?!\d|\.\d)", RegexOptions.CultureInvariant)]
    private static partial Regex Chained { get; }

    /// <summary>What a message can say in 2023's numbering outside a citation: a designator, a format or table number, an annex
    /// item, or the edition's prose name. A message that says one is left in 2023's words whole: rewriting its citations alone
    /// would point its bare numbers at another edition's rules.</summary>
    [GeneratedRegex(@"\b(?:SR|GR|AR|RV) ?\d|\b[Ff]ormats? \d|\bTables? (?:[A-Z]\.)?\d|\bAnnex [A-Z]\.\d|ISO/IEC 1989:2023|\bitems? \d", RegexOptions.CultureInvariant)]
    private static partial Regex NumberedOutsideACitation { get; }

    /// <summary>The 1985 rule at COBOL-85, else <paramref name="later"/> (<see cref="ExceptionEngine.EditionRule"/>).</summary>
    internal static string Choose(int edition, string rule1985, string later) => edition == 85 ? rule1985 : later;

    /// <summary>The citations of COBOL-2002, of COBOL-2014, or <paramref name="later"/>: COBOL-2023's, which an element of an edition with no
    /// text of its own for the rule reads too.</summary>
    internal static T OfEdition<T>(int edition, T y2002, T y2014, T later) => edition switch { 2002 => y2002, 2014 => y2014, _ => later };

    /// <summary>A run-time message in the edition of the element that is running (<see cref="ExceptionEngine.Edition"/>): at COBOL-2002
    /// and COBOL-2014 each 2023 citation of it is restated from the run time's own table; at COBOL-85, whose texts a site chooses with
    /// <see cref="ExceptionEngine.EditionRule"/>, and at COBOL-2023 it is <paramref name="message"/>.</summary>
    internal static string InForce(int edition, string message) => edition switch
    {
        2002 => Restate(message, RunTime2002, RunTime2002),
        2014 => Restate(message, RunTime2014, RunTime2014),
        _ => message,
    };

    /// <summary><paramref name="message"/> with every §2023 citation restated as <paramref name="rules"/> and <paramref name="clauses"/>
    /// give it, when every one of them has a counterpart (the rule there, the clause there) and the message numbers nothing else in
    /// 2023's terms; otherwise the message unchanged, for its site to choose its words by edition.</summary>
    /// <param name="message">The message as its site writes it.</param>
    /// <param name="rules">The counterpart of each 2023 rule, by citation.</param>
    /// <param name="clauses">The counterpart of each 2023 clause, by number.</param>
    public static string Restate(string message, IReadOnlyDictionary<string, string> rules, IReadOnlyDictionary<string, string> clauses)
    {
        if (!message.Contains("§2023:", StringComparison.Ordinal)) return message;
        var rewritten = new StringBuilder(message.Length);
        var rest = new StringBuilder(message.Length);
        int at = 0;
        for (var m = Citation.Match(message); m.Success; m = Citation.Match(message, at))
        {
            rewritten.Append(message, at, m.Index - at);
            rest.Append(message, at, m.Index - at).Append(' ');
            int end = m.Index + m.Length;
            bool is2023 = m.Groups["edition"].Value == "2023";
            var chain = new List<Group>();
            if (m.Groups["kind"].Success)
                for (var c = Chained.Match(message, end); c.Success && c.Groups["kind"].Value == m.Groups["kind"].Value; c = Chained.Match(message, end))
                {
                    chain.Add(c.Groups["rule"]);
                    end = c.Index + c.Length;
                }
            if (!is2023)
            {
                rewritten.Append(message, m.Index, end - m.Index);
                at = end;
                continue;
            }
            // A sub-item path glued to the clause number (§2023:13.18.35.4.5b) is no citation this reads.
            if (end + 1 < message.Length && message[end] == '.' && char.IsAsciiDigit(message[end + 1])) return message;
            string locator = m.Groups["locator"].Value;
            if (!m.Groups["rule"].Success)
            {
                if (!clauses.TryGetValue("§2023:" + locator, out var clause)) return message;
                rewritten.Append(clause);
                at = end;
                continue;
            }
            if (!m.Groups["kind"].Success) return message;   // a Format, Table, paragraph or item number: 2023's own numbering
            string? target = null, last = null;
            int written = m.Groups["rule"].Index;
            foreach (var rule in (IEnumerable<Group>)[m.Groups["rule"], .. chain])
            {
                if (!rules.TryGetValue($"§2023:{locator} {Canonical(rule.Value)}", out var mapped)) return message;
                int space = mapped.IndexOf(' ', StringComparison.Ordinal);
                string clause = mapped[..space];
                if (target is null)
                {
                    target = clause;
                    rewritten.Append(clause).Append(' ');
                }
                else if (target != clause) return message;   // the chain's rules lie in different clauses there
                else if (mapped == last)   // two of 2023's rules are one rule there (an argument's 31 and 35 digits)
                {
                    written = rule.Index + rule.Length;
                    continue;
                }
                else rewritten.Append(message, written, rule.Index - written);
                rewritten.Append(mapped[(space + 1)..]);
                written = rule.Index + rule.Length;
                last = mapped;
            }
            at = end;
        }
        rewritten.Append(message, at, message.Length - at);
        rest.Append(message, at, message.Length - at);
        return NumberedOutsideACitation.IsMatch(rest.ToString()) ? message : rewritten.ToString();
    }

    /// <summary>A designator in its canonical spelling: no space between its kind and its number (<c>SR 5</c> is <c>SR5</c>).</summary>
    private static string Canonical(string designator) =>
        designator.Length > 2 && designator[2] == ' ' ? designator.Remove(2, 1) : designator;
}
