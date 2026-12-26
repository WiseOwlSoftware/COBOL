// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY IDENTIFIER FORM THAT IS NEVER A RECEIVING OPERAND IS PARSED IN EVERY RECEIVING POSITION AND REFUSED BY ITS OWN
/// RULE FROM ONE TABLE. ISO §2023:8.4.3 writes the exclusion into each identifier format —
/// §2023:8.4.3.5.3 SR2 (object-view), §2023:8.4.3.6.3 SR1 (EXCEPTION-OBJECT), §2023:8.4.3.7.3 SR1 (NULL), §2023:8.4.3.8.3 SR2 (SELF and
/// SUPER), §2023:8.4.3.11.3 SR5 / §2023:8.4.3.12.3 SR3 / §2023:8.4.3.13.3 SR4 (the address-identifiers) — so a receiving slot that took
/// only a data reference refused them as a parse error re-coded to §2023:8.9 (COBOL0901 "is a reserved word … cannot be
/// used as a user-defined word"): a rule the program had not broken, which would become SILENT ACCEPTANCE the moment the
/// identifier tier is widened.
/// <para>The facts held here: <see cref="NonReceivableForm"/> has one row per member in
/// <see cref="ReceivingOperandForms.Rules"/> (a form cannot be added without deciding its rule), each row's message cites
/// its §2023:8.4.3 clause, and closes every parenthesis it opens at every edition.</para>
/// </summary>
public sealed class ReceivingOperandFormDriftTests
{
    [Fact]
    public void EveryNonReceivableForm_HasItsRule_NamingItsClause()
    {
        foreach (NonReceivableForm form in Enum.GetValues<NonReceivableForm>())
        {
            Assert.True(ReceivingOperandForms.Rules.TryGetValue(form, out var rule),
                $"NonReceivableForm.{form} has no row in ReceivingOperandForms.Rules — decide the rule that forbids it as a "
                + "receiving operand before adding the form");
            var bar = rule("X");
            string message = bar.In(EditionInfo.Latest);
            Assert.Matches(@"ISO §2023:8\.4\.3\.\d+\.3 SR\d", message);
            Assert.StartsWith("ISO §2023:8.4.3.", bar.Descriptor.IsoSection, StringComparison.Ordinal);
        }
    }

    /// <summary>Every row's message closes each parenthesis it opens, at every edition: the LINAGE-COUNTER row
    /// carried its closing parenthesis inside the 1985 arm of a two-arm citation, so at 2023 the message ended "(ISO
    /// §2023:13.18.34.4 GR7b", unclosed; at 85 it balanced only because the 1985 arm's own text held the parenthesis.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void EveryNonReceivableFormMessage_BalancesItsParentheses(int edition)
    {
        foreach (var (form, rule) in ReceivingOperandForms.Rules)
        {
            string message = rule("X").In(EditionInfo.Of(edition));
            int depth = 0;
            foreach (char c in message)
            {
                depth += c switch { '(' => 1, ')' => -1, _ => 0 };
                Assert.True(depth >= 0, $"NonReceivableForm.{form} at {edition} closes a parenthesis it never opened: {message}");
            }
            Assert.True(depth == 0, $"NonReceivableForm.{form} at {edition} leaves {depth} parenthesis open: {message}");
        }
    }
}
