// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The CheckValueLiteralClasses pass of the per-unit resolve pipeline (OccursResolved to OccursResolved).
/// </summary>
/// <remarks>
/// <para><b>Placement in the pipeline.</b>
/// The §2023:13.18.63.3 SR7 VALUE-literal class screen, and SR26 and SR27, which weigh the values of a condition-name against each other (<see cref="DataDescription.ConditionValueRules"/>). SR7 reads §2023:8.5.2.1 Table 2's class of a numeric-edited item, which is its usage
/// ("Numeric-edited (if usage is display)" / "(if usage is national)"), so UsageInheritancePass must have settled §2023:13.18.60.4 GR1: an
/// inherited usage has to give the same verdict as a written one, in both directions. The rule reaches format 2 as well, and the pass runs after
/// ResolveTableValues, which drops a table VALUE clause that has no OCCURS to fill. Nothing later is needed: it reads declared shape only.
/// </para>
/// </remarks>
internal sealed class CheckValueLiteralClassesPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "CheckValueLiteralClasses";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.OccursResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.OccursResolved;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <summary>The literals of a condition-name whose conditional variable is an alphanumeric group.
    /// An alphanumeric group item has class and category alphanumeric (§2023:8.5.2.1), and a condition-name takes its conditional
    /// variable's characteristics (§2023:13.18.63.4 GR19; §1985:VI.5.15.5 GR1), so its literals are those of an
    /// alphanumeric item: §2023:13.18.63.3 SR4 sentence 1 "literals in the VALUE clause shall be alphanumeric literals"
    /// and, at COBOL-85, §1985:VI.5.15.3 SR2 "A signed numeric literal must have associated with it a signed numeric
    /// PICTURE character-string", which a group has none of. <c>BindCondition</c> screens a literal only through
    /// the conditional variable's operand PICTURE, and an ordinary group has none, so <c>88 G-N VALUE -1.</c> under
    /// <c>01 G.</c> would otherwise compile and store the characters "-1" while the same literal in the group's own VALUE clause is
    /// COBOL1657. It is a pass-level check because a group is known to be one only once its subordinates are
    /// attached, after the 88 was read. It asks the same funnel the item VALUE does (<c>ValidateValueCategory</c>) with
    /// the same descriptor the group VALUE builds its picture from (<see cref="CheckGroupValueDeclarationsPass.GroupSubjectPic"/>);
    /// a national or bit group has an as-if PICTURE and was already screened at bind.</summary>
    private static void ScreenGroupConditionName(DataBinder binder, DataItem group, Condition88 cond)
    {
        var pic = CheckGroupValueDeclarationsPass.GroupSubjectPic(group);
        var subject = ValueSubject.ForConditionName(pic, binder.Edition.Edition);
        string where = cond.Name.Length == 0 ? $"the content-validation entry of the alphanumeric group item '{group.DisplayName}'"
            : $"{cond.Subject} (of the alphanumeric group item '{group.DisplayName}')";
        foreach (var (literal, isFalseValue) in cond.WrittenLiterals)
            binder.ValueLiterals.ValidateValueCategory(pic, literal, isFalseValue ? where + Condition88.FalsePhraseSubject : where, subject);
    }

    /// <summary>The §2023:13.18.63.3 SR7 pass: every VALUE literal of a data description entry, over the resolved usage.
    /// The verdict is <see cref="ValueLiteralScreen.ScreenNumericEditedLiteralClass"/>'s; this pass brings the literals to it.
    /// Format 1's item literal and format 2's per-occurrence literals hang off the item; formats
    /// 3 and 5's hang off the condition-names, literal-4 of the FALSE phrase with them, whose "item" SR7 speaks of is the
    /// conditional variable (the same reading <c>ValidateValueCategory</c>'s condition-name call site already uses).
    /// Format 4's stand in no data description entry: the report section's literals ask the same screen from the funnel they
    /// pass (<see cref="ValueLiteralScreen.ScreenValueLiteral"/>).
    /// <para>It is a pass and not an entry-bind check because the rule reads §2023:8.5.2.1 Table 2's class, which
    /// for a numeric-edited item is its usage, and §2023:13.18.60.4 GR1 lets a group's USAGE clause supply that
    /// usage after the entry has bound. Asking at entry bind would give the GR1 spelling the opposite verdict from its
    /// written-clause twin in both directions, which is exactly what the inheritance pass's invariant forbids
    /// ("same syntax-rule verdicts, same diagnostics").</para>
    /// <para>one verdict per written literal, at the entry that wrote it. It walks
    /// <see cref="DataForests.DeclaredForest"/>, the roots AND the TYPEDEF templates (ISO §2023:13.18.58.4 GR1 makes the
    /// entries subordinate to a type declaration and its condition-names part of the declaration, and a declaration
    /// no item references still has to be a conforming one) and skips what a copy carried: an item whose VALUE was
    /// copied from a template or a SAME AS target (<see cref="DataItem.ValueCopiedFrom"/>) and a condition-name a
    /// clone reproduced (<see cref="Condition88.ClonedFrom"/>). A VALUE the TYPE reference site writes itself is no
    /// copy, so it is asked at the reference site against the composed description.</para></summary>
    public void Run(DataBinder binder)
    {
        foreach (var item in binder.Forests.DeclaredForest())
        {
            // The subject of both screens is the entry that wrote the VALUE: a TYPE / SAME AS copy
            // carries the template's or target's literal (ValueCopiedFrom) and a cloned condition-name its source's
            // (ClonedFrom), and each was answered where it is declared, once, however many reference sites copy it.
            // The forest holds the TYPEDEF templates (ISO §2023:13.18.58.4 GR1: their subordinate entries and
            // condition-names are part of the declaration), so an unused declaration answers too.
            if (item.Pic is { } pic && !pic.IsRecovery && item.ValueCopiedFrom is null)
            {
                using var _ = binder.Edition.At(item);
                string where = $"data item '{item.DisplayName}'";
                var subject = ValueSubject.ForElementary(pic, item.IsDynamicLength, item.IsAnyLength, item.PicIsValueImplied);
                if (item.RawValue is { } raw) binder.ValueLiterals.ScreenNumericEditedLiteralClass(pic, raw, where, subject);
                // Each literal the clause writes, once, not once per table element it initializes,
                // and read off the clause rather than the resolved plan, which a template never has (its OCCURS
                // chain is where it ends up, ResolveTableValuesPass) and which omits a mis-shaped phrase.
                if (item.TableValues is { } specs)
                    foreach (var lit in specs.SelectMany(s => s.Literals).Distinct(StringComparer.Ordinal))
                        binder.ValueLiterals.ScreenNumericEditedLiteralClass(pic, lit, where, subject);
            }
            foreach (var cond in item.Level88Entries)
            {
                if (cond.ClonedFrom is not null) continue;
                using var atEntry = binder.Edition.At(cond.DeclaredAt);
                binder.ConditionValues.Check(cond);
                if (cond.Parent.OperandPic is not { } cp)
                {
                    if (!cond.Parent.IsElementary) ScreenGroupConditionName(binder, item, cond);
                    continue;
                }
                var condSubject = ValueSubject.ForConditionName(cp, binder.Edition.Edition);
                foreach (var (literal, isFalseValue) in cond.WrittenLiterals)
                    binder.ValueLiterals.ScreenNumericEditedLiteralClass(cp, literal,
                        isFalseValue ? cond.Subject + Condition88.FalsePhraseSubject : cond.Subject, condSubject);
            }
        }
    }
}
