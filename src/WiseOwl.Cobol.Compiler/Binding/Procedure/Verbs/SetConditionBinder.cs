// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.StatementRules;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The SET Format 4, condition-names TO TRUE or FALSE (ISO §2023:14.9.39.2): one binder of the SET format families <see cref="SetBinder"/> dispatches to (DESIGN-architecture-review §8.3).
/// <see cref="SetFormatSelection"/> chose the format before this binder runs.</summary>
internal sealed class SetConditionBinder(BinderContext ctx, StatementBindContext host)
{
    private readonly SetConditionRules _rules = new(ctx.Data);

    /// <summary><c>SET condition-name+ TO TRUE | FALSE</c> (ISO §2023:14.9.39 Format 4).
    /// <para>⛔ ONE ARM, NOT TWO. §2023:14.9.39.4 GR6 and GR7 are the SAME sentence with one word changed — "<i>the
    /// literal in the VALUE clause</i>" against "<i>the literal in the FALSE phrase of the VALUE clause</i>",
    /// both "<i>placed in the conditional variable according to the rules for the VALUE clause</i>", both with
    /// the same group-length and zero-length provisos — so the binder resolves the operands once and carries
    /// WHICH literal as a flag; the emitter has one store path. The FALSE arm does not return
    /// <c>BoundUnsupported</c> because <c>Condition88</c> has a literal-4 to store, so
    /// the only thing left to check is §2023:14.9.39.3 SR7 — the phrase has to be there.</para></summary>
    internal BoundStatement BindSetCondition(Core.SetBooleanStatementContext b)
    {
        var sets = new List<(Place, Condition88, bool)>();
        // ⛔ ONE LOOP OVER THE PRINTED GROUPS. §2023:14.9.39.2 Format 4 wraps the whole
        // `{ condition-name-1 } … TO { TRUE | FALSE }` unit in an outer brace with a trailing `…`, so a
        // statement may write several groups and they need not agree on TRUE/FALSE; the grammar's
        // `setConditionPhrase` IS that unit, so the grouping is READ rather than re-derived from token
        // positions. §2023:14.9.39.4 GR8 makes the flattening exact: "If multiple condition-names are specified,
        // the results are the same as if a separate SET statement had been written for each condition-name-1."
        foreach (var phrase in b.setConditionPhrase())
        {
            bool toTrue = phrase.TRUE_() is not null;
            foreach (var dref in phrase.dataReference())
            {
                using var atName = ctx.Edition.At(dref);
                // ⛔ SR6 IS DECIDED HERE, SO IT IS REPORTED HERE. "Condition-name-1 shall be
                // associated with a conditional variable" (ISO §2023:14.9.39.3 SR6) — and the operand that
                // DISCRIMINATES the rule is a SPECIAL-NAMES switch-status condition-name (§2023:8.4.4.1's second
                // kind), which the old message denied was a condition-name at all while staging the verdict to
                // a run-time abort.
                if (host.Cond.ConditionOf(dref) is not { } cond)
                {
                    // A DECLARED level-88 the qualifiers do not reach is misqualified, not "not a condition-name"
                    // (§2023:13.16.3 SR23's negative side, one wording for every site).
                    if (!host.Cond.ReportMisqualifiedCondition(dref))
                        _rules.RejectSetConditionName(WrittenSource.Of(dref), toTrue, host.Alter.SwitchNameOf(dref),
                            ReferenceResolver.WrittenWordOf(dref), ReferenceResolver.WrittenWordOf(dref) is { } word
                                ? CobolWordRule.WrittenSpelling(dref.cobolWord(), word) : null,
                            ReferenceResolver.ReadWritten(dref).Qualifiers, NamesProcedure(dref));
                    return BoundRejected.Reported(ctx.Edition);
                }
                // The reference's subscripts identify the CONDITIONAL VARIABLE's occurrence (§2023:8.4.2.3 Format 2).
                // GR8's separate SET statement of this condition-name identifies it when that statement begins, after the ones before it stored.
                RefResolution? parentAnswer = null;
                if (host.Receiving.IdentifiedAtStore(() => (parentAnswer = ctx.Refs.ResolveForItem(dref, cond.Parent)).Place) is not { } parent)
                    return parentAnswer!.Refusal(ctx.Edition);   // the resolver's answer
                // §2023:14.9.39.3 SR7 — "If the FALSE phrase is specified, the FALSE phrase shall be specified in the
                // VALUE clause of the data description entry for condition-name-1." The TRUE arm needs no twin
                // screen: §2023:13.18.63.3 SR24 already makes a VALUE clause mandatory on a level-88 entry, so
                // `cond.Values` is never empty where a condition-name exists.
                if (!toTrue && cond.FalseValue is null)
                {
                    // ⛔ BELOW COBOL-2002 THE EDITION GATE IS THE ONE REFUSAL. SET condition-name TO FALSE, and the WHEN SET
                    // TO FALSE phrase SR7 asks for, are 2002 constructs (the `set-condition-false-2002` row, which VersionConformancePass
                    // checks on every FALSE phrase). Where that gate refuses the statement as an error, SR7's screen stands down: a second
                    // refusal for the same construct, from a rule that edition does not have, is noise beside it, and the gate's error already
                    // fails the compile, so the statement is bound as written (the screen of the ENTER statement). The gate
                    // is an error on both axes (strict and --permissive: NotYetIntroduced), so no COBOL-85 compile reaches the SR7 text below,
                    // which is asked for the editions that have the phrase.
                    if (!ctx.Edition.GateRefuses(Constructs.SetConditionFalse2002))
                        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.SetFalseWithoutFalsePhrase, $"SET '{cond.DisplayName}' TO FALSE: "
                            + $"the VALUE clause of condition-name '{cond.DisplayName}' writes no WHEN SET TO FALSE phrase, "
                            + "so there is no literal-4 to place in the conditional variable ("
                            + ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.35.2 SR7", "§2023:14.9.39.3 SR7", "§2014:14.9.35.2 SR7") + ")");
                }
                sets.Add((parent, cond, toTrue));
            }
        }
        return new BoundSetConditions(sets);
    }

    /// <summary>Does the operand's word name a paragraph or a section? Asked of the procedure table without recording a use, for the
    /// refusal of an operand that is no condition-name: a procedure-name is a resource of the wrong category, not a name that identifies
    /// none.</summary>
    private bool NamesProcedure(Core.DataReferenceContext dref) =>
        ctx.Table.Identified(dref, ctx.CurrentSection, report: false) is { Procedure: not null } or { Ambiguity: not null };
}
