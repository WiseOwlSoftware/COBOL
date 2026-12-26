// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Runtime;
namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

/// <summary>
/// ⛔ THE CONTEXT EVERY INSTANCE PART OF THE REPORT SECTION'S BINDER DERIVES FROM (DESIGN-architecture-review.md
/// §8.3 (12)): the data binder that owns the section's binding (<see cref="_d"/>, its shared helpers), the report scope the parts
/// write (<see cref="_scope"/>), the edition in force and the edition words every concern shares. A member moved into a part keeps
/// its text, because the part has the same names the binder had (the decomposition's rule: a member moves with its text
/// unchanged or is edited where it stands, never both in one step).
/// </summary>
internal abstract class ReportSectionPart(DataBinder host, ReportScope scope)
{
    private protected readonly DataBinder _d = host;
    private protected readonly ReportScope _scope = scope;
    private protected readonly EditionContext Edition = host.Edition;

    /// <summary>Syntax rule <paramref name="rule"/> of the VARYING clause, as a message prints it: the target edition's own section.</summary>
    private protected string VaryingRule(int rule) =>
        Edition.Edition.CiteRuleFrom2002($"§2002:13.16.62.2 SR{rule}", $"§2023:13.18.64.3 SR{rule}", y2014: $"§2014:13.18.64.2 SR{rule}") + Since2002;

    /// <summary>What a message of a clause COBOL-2002 introduced (PRESENT WHEN, VARYING) adds below 2002: the clause has no COBOL-85
    /// rule, so it names the edition where it begins and the edition in force, the words of an edition gate.</summary>
    private protected string Since2002 => Edition.Edition.Cite("; the clause requires COBOL-2002 (targeting COBOL-85)", "", y2002: "", y2014: "");

    /// <summary>⛔ THE COBOL-85 DIGIT LIMIT OF THE REPORT SECTION'S VERTICAL INTEGERS, ASKED BY EVERY CLAUSE THAT HAS IT:
    /// "must not exceed three significant digits in length" — the PAGE clause's integer-1
    /// (§1985:XIII.3.8.3 SR2), the LINE NUMBER clause's integer-1 and integer-2 (§1985:XIII.3.15.3 SR1) and the NEXT GROUP
    /// clause's (§1985:XIII.3.16.3 SR2). A leading zero is not a significant digit, so the value is what is bounded: 999.
    /// COBOL-2002 replaced the digit count with the page limit, or 9999 (<see cref="ReportModel.VerticalLimit"/>), so the
    /// test is true only below 2002.</summary>
    private protected bool ExceedsThreeSignificantDigits85(int value) =>
        !DialectBehaviors.IsActive(DialectBehavior.ReportVerticalIntegerLimit, Edition.DialectLevel) && value > MaxThreeSignificantDigits85;

    /// <summary>999, the largest integer of three significant digits.</summary>
    private const int MaxThreeSignificantDigits85 = 999;

    /// <summary>The words that tell a COBOL-85 compile that the rule it just broke belongs to a construct COBOL-2002 introduced (a
    /// page width, a multiple COLUMN clause): "; <paramref name="construct"/> is not in COBOL-85, so this rule requires COBOL-2002
    /// (targeting COBOL-85)", the edition gate's own phrase, and nothing at the editions that have the construct.</summary>
    private protected string NotInCobol85(string construct) => Edition.Edition.Cite(
        $"; {construct} is not in COBOL-85, so this rule requires COBOL-2002 (targeting COBOL-{Edition.DialectLevel})", "", y2002: "", y2014: "");
}
