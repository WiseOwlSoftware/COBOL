// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>The definition kinds of an object-oriented compilation group that may carry an ENVIRONMENT DIVISION.</summary>
internal enum OoDefinition { Class, Factory, Instance, Interface, Method }

/// <summary>
/// ⛔ THE ONE HOME OF THE OO ENVIRONMENT-DIVISION PLACEMENT RULES. Which parts of an
/// environment division each kind of OO definition may carry is one table, keyed by (definition kind × element),
/// judged once per definition — never a per-site check that covers one arm (before this, only the METHOD arm was
/// screened, and it tested the whole division instead of the sections the standard forbids):
/// <list type="bullet">
/// <item><b>§2023:12.3.3 SR2</b> — a method definition carries no CONFIGURATION SECTION (a bare ENVIRONMENT DIVISION
/// header is legal: §2023:10.6.1 prints <c>[ environment-division ]</c> and §2023:12.2.1 makes both sections optional).</item>
/// <item><b>§2023:12.3.3 SR3</b> — a factory or instance definition carries no SOURCE-COMPUTER, OBJECT-COMPUTER or
/// REPOSITORY paragraph (an accepted one was silently inert).</item>
/// <item><b>§2023:12.4.3 SR1</b> — the INPUT-OUTPUT SECTION belongs to a factory or instance definition only: not a
/// method, not the class definition's own environment division, not an interface.</item>
/// <item><b>§2023:12.3.7.3 SR1</b> — the class definition's outer level writes neither the CURSOR nor the CRT STATUS clause.</item>
/// <item><b>§2023:12.3.7.3 SR2 / SR3</b> — SPECIAL-NAMES in a factory or instance definition admits only CURSOR and
/// CRT STATUS; in an interface definition only ALPHABET, CURRENCY, DECIMAL-POINT and LOCALE.</item>
/// </list>
/// The prototype twin (§2023:10.6.2 SR4) is <see cref="PrototypeUnitRules"/>.
/// </summary>
internal static class OoEnvironmentRules
{
    /// <summary>Screen <paramref name="environment"/> (null = none written) of a <paramref name="kind"/> definition.
    /// <paramref name="what"/> names it in the message (<c>method 'M'</c>, <c>class 'C' OBJECT paragraph</c>).</summary>
    internal static void Screen(OoDefinition kind, string what, Core.EnvironmentDivisionContext? environment,
        EditionContext edition)
    {
        if (environment is null) return;

        void Refuse(ParserRuleContext at, string requirement, string rule)
        {
            using var _ = edition.At(at);
            edition.Error(DiagnosticCatalog.OoEnvironmentPlacement, $"{what}: {requirement} ({EditionInfo.Designated(rule)})");
        }

        if (kind == OoDefinition.Method && environment.configurationSection() is { } configuration)
            Refuse(configuration, "a method definition shall not contain a CONFIGURATION SECTION", "§2023:12.3.3 SR2");

        if (kind != OoDefinition.Factory && kind != OoDefinition.Instance
            && environment.inputOutputSection() is { } io)
            Refuse(io, kind switch
            {
                OoDefinition.Method => "a method definition shall not contain an INPUT-OUTPUT SECTION",
                OoDefinition.Interface => "an interface definition shall not contain an INPUT-OUTPUT SECTION",
                _ => "the INPUT-OUTPUT SECTION may be specified only in a factory definition or an instance "
                    + "definition, not in the class definition's own environment division",
            }, "§2023:12.4.3 SR1");

        // §2023:12.4.6.3.3 SR6 (and §2023:9.1.18.6: "APPLY COMMIT clauses … are not permitted in factory and object classes") —
        // a factory or instance definition may carry an I-O-CONTROL paragraph, which no program binder reads, so the
        // clause is refused here; a program's own is FileControlBinder.BindApplyCommitClause's.
        if (kind is OoDefinition.Factory or OoDefinition.Instance)
            foreach (var clause in environment.inputOutputSection()?.ioControlParagraph()?.ioControlClause() ?? [])
                if (clause.applyCommitClause() is { } apply)
                {
                    using var _ = edition.At(apply);
                    edition.Error(DiagnosticCatalog.ApplyCommitClauseRule, $"APPLY COMMIT: {what} writes the clause — "
                        + "ISO §2023:12.4.6.3.3 SR6: \"This clause shall not be specified in a class, factory, or interface "
                        + "definition.\"");
                }

        // §2023:12.3.7.3 SR1: the two clauses name data items, and the class definition's outer level describes none; each of its
        // factory and instance definitions writes its own (SR2). While the screen module is refused, its funnel names the clause.
        if (kind == OoDefinition.Class && ScreenFacility.Constructing(edition))
            foreach (var paragraph in environment.configurationSection()?.configurationParagraph() ?? [])
                foreach (var entry in paragraph.specialNamesParagraph()?.specialNameEntry() ?? [])
                    if (((ParserRuleContext?)entry.cursorClause() ?? entry.crtStatusClause()) is { } clause)
                        Refuse(clause, "at the outer level of a source unit that defines a class, the CURSOR and CRT STATUS clauses "
                            + "shall not be specified; write them in the factory definition or the instance definition",
                            "§2023:12.3.7.3 SR1");

        if (kind is not (OoDefinition.Factory or OoDefinition.Instance or OoDefinition.Interface)) return;
        foreach (var paragraph in environment.configurationSection()?.configurationParagraph() ?? [])
        {
            if (kind != OoDefinition.Interface)
            {
                // §2023:12.3.3 SR3 — names the paragraph, whichever of the three it is.
                ParserRuleContext? forbidden = (ParserRuleContext?)paragraph.sourceComputerParagraph()
                    ?? (ParserRuleContext?)paragraph.objectComputerParagraph()
                    ?? paragraph.repositoryParagraph();
                if (forbidden is not null)
                    Refuse(forbidden, "a factory or instance definition shall not contain a SOURCE-COMPUTER, "
                        + "OBJECT-COMPUTER or REPOSITORY paragraph (the class definition's own environment "
                        + "division declares them)", "§2023:12.3.3 SR3");
            }
            foreach (var entry in paragraph.specialNamesParagraph()?.specialNameEntry() ?? [])
                if (!AdmittedInSpecialNames(kind, entry))
                    Refuse(entry, kind == OoDefinition.Interface
                        ? "the only SPECIAL-NAMES clauses an interface definition may specify are ALPHABET, "
                            + "CURRENCY, DECIMAL-POINT and LOCALE"
                        : "the only SPECIAL-NAMES clauses a factory or instance definition may specify are "
                            + "CURSOR and CRT STATUS", "§2023:12.3.7.3 " + (kind == OoDefinition.Interface ? "SR3" : "SR2"));
        }
    }

    /// <summary>An unrecognized clause is refused BY NAME elsewhere (ClosedFormatPass, COBOL1970), so it is not
    /// reported twice here.</summary>
    private static bool AdmittedInSpecialNames(OoDefinition kind, Core.SpecialNameEntryContext e) =>
        e.unrecognizedClause() is not null
        || (kind == OoDefinition.Interface
            ? e.alphabetClause() is not null || e.currencySignClause() is not null
                || e.decimalPointClause() is not null || e.localeClause() is not null
            : e.cursorClause() is not null || e.crtStatusClause() is not null);
}
