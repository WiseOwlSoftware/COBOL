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

    /// <summary>This message reported as the diagnostic <paramref name="other"/>: a screen that several diagnostics share states its message
    /// once, in the row of one of them, and reports it as the one its caller names.</summary>
    public DiagnosticArm For(DiagnosticDescriptor other) => other == descriptor ? this : new(other, template, citations);

    /// <summary>The message with the site's values, for a rule that answers what is wrong and leaves the report to its caller.</summary>
    public DiagnosticMessage With(params ReadOnlySpan<object?> values) => new(this, values.ToArray());

    /// <summary>The message at <paramref name="edition"/>, each citation the clause of that edition. A count of
    /// <paramref name="values"/> other than the template's is a defect of the site and throws: a message with a hole in it, or one that
    /// drops a value, would reach the user as if it were whole.</summary>
    public string Render(EditionInfo edition, params ReadOnlySpan<object?> values)
    {
        int asked = ValuesOf(template);
        foreach (var c in citations)
            foreach (string? slot in (ReadOnlySpan<string?>)[c.Y1985, c.Later, c.Y2002, c.Y2014])
                asked = Math.Max(asked, slot is null ? 0 : ValuesOf(slot));
        return asked == values.Length ? Write(template, edition, values) : throw Defect($"{values.Length} values for {asked} holes");
    }

    private string Write(string text, EditionInfo edition, ReadOnlySpan<object?> values)
    {
        var message = new StringBuilder(text.Length);
        for (int at = 0; at < text.Length; at++)
        {
            char c = text[at];
            if (c is not ('{' or '}'))
            {
                message.Append(c);
                continue;
            }
            if (at + 1 < text.Length && text[at + 1] == c)
            {
                message.Append(c);
                at++;
                continue;
            }
            int end = c == '{' ? text.IndexOf('}', at) : -1;
            if (end < 0) throw Defect($"an unpaired brace at {at}");
            var hole = text.AsSpan(at + 1, end - at - 1);
            if (hole.StartsWith("rule"))
                message.Append(EditionInfo.Designated(Write(citations[Index(hole[4..], citations.Length)].At(edition), edition, values)));
            else if (hole.StartsWith("cite"))
                message.Append(Write(citations[Index(hole[4..], citations.Length)].At(edition), edition, values));
            else
                message.Append(Convert.ToString(values[Index(hole, values.Length)], CultureInfo.InvariantCulture));
            at = end;
        }
        return message.ToString();
    }

    /// <summary>The count of the values <paramref name="text"/> has a hole for: they are numbered from 0.</summary>
    private static int ValuesOf(string text)
    {
        int count = 0;
        for (int at = text.IndexOf('{'); at >= 0 && at + 1 < text.Length; at = text.IndexOf('{', at + 1))
        {
            if (text[at + 1] == '{') at++;
            else if (text.IndexOf('}', at) is var end and > 0
                && int.TryParse(text.AsSpan(at + 1, end - at - 1), NumberStyles.None, CultureInfo.InvariantCulture, out int index))
                count = Math.Max(count, index + 1);
        }
        return count;
    }

    private int Index(ReadOnlySpan<char> digits, int count) =>
        int.TryParse(digits, NumberStyles.None, CultureInfo.InvariantCulture, out int index) && index < count
            ? index
            : throw Defect($"the hole '{digits}' of {count}");

    private InvalidOperationException Defect(string what) => new($"{descriptor.Code} {descriptor.Id}: {what} in the message '{template}'");
}

/// <summary>What a rule says is wrong: a message and its values, which the caller reports or renders.</summary>
public sealed class DiagnosticMessage(DiagnosticArm arm, object?[] values)
{
    /// <summary>The diagnostic it reports.</summary>
    public DiagnosticDescriptor Descriptor => arm.Descriptor;

    /// <summary>This message reported as <paramref name="other"/> (<see cref="DiagnosticArm.For"/>).</summary>
    public DiagnosticMessage For(DiagnosticDescriptor other) => new(arm.For(other), values);

    /// <summary>The text at <paramref name="edition"/>.</summary>
    public string In(EditionInfo edition) => arm.Render(edition, values);
}

/// <summary>A rule an arm cites, or the words of each edition where they differ, by the four editions <see cref="EditionInfo.Cite"/>
/// chooses from. A slot is text as the arm's template is: it may have a hole for a value of the site (<c>§2023:14.9.37.3 SR{1}</c>), and it
/// is empty where the edition's message has nothing there.</summary>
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
