// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE SENDING OPERAND <c>{identifier-n | literal-n}</c> IS <c>sendingOperand</c>, AND A RECEIVING OPERAND IS NEITHER
/// COMPUTED IDENTIFIER FORMAT.
/// <para>A general format that writes an operand as <c>identifier-n | literal-n</c> in a SENDING role admits five grammar
/// shapes: a literal, a data reference, a function-identifier (ISO §2023:8.4.3.1.2 Format 1), an inline method
/// invocation (§2023:8.4.3.1.2 Format 4), and an identifier of class object or pointer (SELF and SUPER, Format 6; an
/// address-identifier, Format 9), which the statement's own class rule admits or refuses. A RECEIVING operand admits neither the function-identifier (§2023:8.4.3.2.3 SR1)
/// nor the inline method invocation (§2023:8.4.3.4.3 SR1), so a grammar that offered either would accept illegal
/// source.</para>
/// <para>⚠ It reads the GRAMMAR SOURCE, not the generated parser.</para>
/// </summary>
public sealed class SendingOperandDriftTests
{
    private const string SendingRule = "sendingOperand";

    private static readonly string[] SendingShapes = ["literal", "functionCall", "inlineMethodInvocation", "classObjectOrPointerIdentifier", "dataReference"];

    /// <summary>rule-name → body, over every grammar file, comments stripped.</summary>
    private static Dictionary<string, string> GrammarRules()
    {
        var rules = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (string path in Directory.EnumerateFiles(TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar"), "*.g4",
                     SearchOption.AllDirectories).Order(StringComparer.Ordinal))
            foreach (var (name, body) in Rules(GrammarSource.Read(path)))
                rules.TryAdd(name, body);
        return rules;
    }

    private static IEnumerable<(string Name, string Body)> Rules(string g4)
    {
        g4 = Regex.Replace(g4, @"/\*.*?\*/", " ", RegexOptions.Singleline);
        g4 = Regex.Replace(g4, @"//[^\n]*", " ");
        foreach (Match m in Regex.Matches(g4, @"^(?<name>[a-z][A-Za-z0-9_]*)\s*\r?\n?\s*:(?<body>.*?);",
                     RegexOptions.Multiline | RegexOptions.Singleline))
            yield return (m.Groups["name"].Value, m.Groups["body"].Value);
    }

    /// <summary>The alternative lists of <paramref name="body"/>: its top level and every parenthesized group, each
    /// split on <c>|</c> at its own depth, semantic predicates (<c>{…}?</c>) removed.</summary>
    private static IEnumerable<List<string>> AlternativeLists(string body)
    {
        body = Regex.Replace(body, @"\{[^{}]*\}\??", " ");
        var stack = new Stack<List<System.Text.StringBuilder>>();
        stack.Push([new()]);
        foreach (char c in body)
        {
            switch (c)
            {
                case '(':
                    stack.Peek()[^1].Append(' ');
                    stack.Push([new()]);
                    break;
                case ')' when stack.Count > 1:
                    yield return Close(stack.Pop());
                    break;
                case '|':
                    stack.Peek().Add(new());
                    break;
                default:
                    stack.Peek()[^1].Append(c);
                    break;
            }
        }
        while (stack.Count > 0) yield return Close(stack.Pop());

        static List<string> Close(List<System.Text.StringBuilder> alts) =>
            alts.Select(a => Regex.Replace(a.ToString(), @"\s+", " ").Trim()).ToList();
    }

    [Fact]
    public void TheSendingOperandRule_OffersExactlyItsShapes()
    {
        var rules = GrammarRules();
        Assert.True(rules.TryGetValue(SendingRule, out string? body), $"the {SendingRule} rule is gone");
        var alts = AlternativeLists(body!).First();
        Assert.Equal(SendingShapes.Order(StringComparer.Ordinal), alts.Order(StringComparer.Ordinal));
    }

    /// <summary>The receiving side admits neither identifier format — ISO §2023:8.4.3.2.3 SR1, "A function-identifier
    /// shall not be specified as a receiving operand", and §2023:8.4.3.4.3 SR1, "Inline method invocation shall not be
    /// specified as a receiving operand".</summary>
    [Fact]
    public void ReceivingOperandRules_AdmitNoComputedIdentifier()
    {
        var rules = GrammarRules();
        foreach (string rule in new[] { "receivingArithmeticOperand", "receivingIdentifier" })
        {
            Assert.True(rules.TryGetValue(rule, out string? body), $"the receiving rule '{rule}' is gone");
            Assert.DoesNotMatch(@"\bfunctionCall\b", body!);
            Assert.DoesNotMatch(@"\binlineMethodInvocation\b", body!);
        }
    }
}
