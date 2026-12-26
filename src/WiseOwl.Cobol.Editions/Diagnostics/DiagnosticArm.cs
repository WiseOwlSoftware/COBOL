// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;

namespace WiseOwl.Cobol.Editions.Diagnostics;

/// <summary>
/// ⛔ ONE MESSAGE OF A DIAGNOSTIC, STATED ONCE: the text of one rule a descriptor reports, with a hole for each name or value that only
/// the reporting site has and a hole for each citation. A site reports the arm with its values
/// (<c>EditionContext.Error</c> and <c>EditionContext.Warning</c>), so it writes no rule text and no citation of its own. The arms are
/// data (<c>Diagnostics/Rows/</c>, column <c>arms</c>), and <c>DiagnosticArms</c> is generated from them, a class for each descriptor.
/// </summary>
/// <param name="descriptor">The diagnostic the arm belongs to. The arm holds its descriptor and the descriptor does not list its arms, so
/// a descriptor stays a value and reporting an arm needs nothing beside it.</param>
/// <param name="template">The message. <c>{0}</c>, <c>{1}</c> ... are the site's values in the order it passes them. <c>{cite0}</c> is the
/// first citation as <see cref="EditionInfo.Cite"/> gives it, and <c>{rule0}</c> the same citation as <see cref="EditionInfo.CiteRule"/>
/// prints it, the standard named. A brace of the text is doubled. The generator holds each hole to a value or a citation.</param>
/// <param name="citations">The rules the message cites.</param>
public sealed class DiagnosticArm(DiagnosticDescriptor descriptor, string template, params ArmCitation[] citations)
{
    /// <summary>The diagnostic the arm belongs to.</summary>
    public DiagnosticDescriptor Descriptor => descriptor;

    /// <summary>The message at <paramref name="edition"/>, each citation the clause of that edition. A count of
    /// <paramref name="values"/> other than the template's is a defect of the site and throws: a message with a hole in it, or one that
    /// drops a value, would reach the user as if it were whole.</summary>
    public string Render(EditionInfo edition, params ReadOnlySpan<object?> values)
    {
        var message = new StringBuilder(template.Length);
        int taken = 0;
        for (int at = 0; at < template.Length; at++)
        {
            char c = template[at];
            if (c is not ('{' or '}'))
            {
                message.Append(c);
                continue;
            }
            if (at + 1 < template.Length && template[at + 1] == c)
            {
                message.Append(c);
                at++;
                continue;
            }
            int end = c == '{' ? template.IndexOf('}', at) : -1;
            if (end < 0) throw Defect($"an unpaired brace at {at}");
            var hole = template.AsSpan(at + 1, end - at - 1);
            if (hole.StartsWith("rule"))
                message.Append(EditionInfo.Designated(citations[Index(hole[4..], citations.Length)].At(edition)));
            else if (hole.StartsWith("cite"))
                message.Append(citations[Index(hole[4..], citations.Length)].At(edition));
            else
            {
                int index = Index(hole, values.Length);
                message.Append(Convert.ToString(values[index], CultureInfo.InvariantCulture));
                taken = Math.Max(taken, index + 1);
            }
            at = end;
        }
        return taken == values.Length ? message.ToString() : throw Defect($"{values.Length} values for {taken} holes");
    }

    private int Index(ReadOnlySpan<char> digits, int count) =>
        int.TryParse(digits, NumberStyles.None, CultureInfo.InvariantCulture, out int index) && index < count
            ? index
            : throw Defect($"the hole '{digits}' of {count}");

    private InvalidOperationException Defect(string what) => new($"{descriptor.Code} {descriptor.Id}: {what} in the message '{template}'");
}

/// <summary>A rule an arm cites, by the four editions <see cref="EditionInfo.Cite"/> chooses from.</summary>
/// <param name="Y1985">The citation at COBOL-85; <see langword="null"/> for the one the rule lineage derives from
/// <paramref name="Later"/>, as <see cref="EditionInfo.CiteByChain"/> reads it.</param>
/// <param name="Later">The citation at COBOL-2023.</param>
/// <param name="Y2002">The citation at COBOL-2002; <see langword="null"/> where its text is <paramref name="Later"/>'s.</param>
/// <param name="Y2014">The citation at COBOL-2014; <see langword="null"/> where its text is <paramref name="Y2002"/>'s.</param>
public sealed record ArmCitation(string? Y1985, string Later, string? Y2002, string? Y2014)
{
    /// <summary>The citation of the edition in force.</summary>
    public string At(EditionInfo edition) => edition.Cite(Y1985 ?? RuleChains.At1985(Later), Later, Y2002, Y2014);
}
