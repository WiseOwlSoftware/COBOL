// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.ReportSection;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Frontend.Cst;

/// <summary>
/// The Report Writer half of the statement binder (ISO/IEC 1989:2023 §2023:14.9.21 INITIATE / §2023:14.9.16 GENERATE /
/// §2023:14.9.46 TERMINATE; REPORT_WRITER_DESIGN §5): the three verb binders over the bound
/// <see cref="ReportModel"/>s, the LINE-COUNTER / PAGE-COUNTER reference interception (§2023:8.4.3.15 — the
/// registers are RWCS state, never storage; the <c>BoundLinageCounterRef</c> precedent), and the report-section
/// PRESENT WHEN / VARYING expression binding (§2023:13.18.41/§2023:13.18.64 — written operands captured at data bind,
/// bound HERE through the host's ONE condition/expression binders). P7 Step 10f collaborator; the host is
/// consumed only by <see cref="BindReportGroupClauses"/> (the standard (ctx, host) collaborator shape). The
/// receiving-side counter guard (<c>ResolveReceiving</c>) did NOT ride along — it is the shared receiving
/// spine (5 host pipelines consume it) and hoisted to the core, final home <c>OperandBinder</c> at 10q.
/// </summary>
internal sealed class ReportWriterBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>What the report section's clauses wrote, read as each operand binds.</summary>
    private readonly ClauseSyntax _syntax = ctx.Data.ClauseSyntax;

    /// <summary>Bind every report-section PRESENT WHEN condition (ISO §2023:13.18.41 Format 1) and VARYING FROM/BY
    /// expression (§2023:13.18.64) captured on this unit's report models — once per unit bind, through the ONE
    /// <c>ConditionBinder</c> / expression binder. Each DISTINCT condition context binds exactly once (an
    /// entry's condition appears in every subordinate chain — the memo keeps diagnostics single-shot).
    /// <para>⛔ EVERY CLAUSE OPERAND IS A PER-EVALUATION WINDOW. These clauses bind BEFORE the first
    /// statement and outside every statement, yet a function-identifier, a function-bearing subscript or an inline
    /// invocation in them registers an operand-evaluation step (a user-function activation, a §2023:15.4 subscript temporary
    /// store) on the statement-scoped pending list. Undrained, the FIRST procedure statement hoisted those steps, so the
    /// function ran once, at that statement, and every presentation read its stale result: <c>SOURCE WS-T (FUNCTION MOD
    /// (WS-N, 2) + 1)</c> and <c>SOURCE FUNCTION user-fn (WS-N)</c> printed one value for every line, and a FUNCTION in
    /// PRESENT WHEN was refused outright (COBOL0899) to keep it from doing the same. The clauses are evaluated when a
    /// GENERATE or TERMINATE presents the group — condition-1 "before the processing of any LINE clauses for the report
    /// group" (§2023:13.18.41.4 GR2), the SOURCE COMPUTE "whenever the associated item is printed" (§2023:13.18.53.4 GR2) — and a
    /// function's value "is determined when the function is referenced at runtime" (§2023:8.4.3.2.4 GR1), so each operand
    /// drains its OWN steps (<see cref="PerEvaluation(Func{BoundCondition})"/> and its two twins) and the report emitter
    /// runs them at each evaluation.</para></summary>
    public void BindReportGroupClauses()
    {
        // A condition is bound once per written clause, except that a condition naming a VARYING counter binds once per
        // DECLARING occurrence of that counter: a replayed entry (OCCURS, §2023:13.18.38 Format 3) declares a counter of its own
        // per repetition, and the condition must read the one its field's repetition owns (§2023:13.18.64.4 GR3).
        var memo = new Dictionary<(ReportPresentWhen, string), BoundCondition>();   // a written clause is one object
        var entry = host.Window.Mark;
        BoundCondition Bind(ReportPresentWhen c)
        {
            var condition = _syntax.PresentWhenConditions[c];
            using var at = ctx.Edition.At(condition);
            string scopeKey = ctx.Refs.ReportSite.Varyings is { } scope
                ? string.Join(",", scope.Where(v => c.Words.Contains(v.Name)).Select(v => v.Uid)) : "";
            // A condition §2023:13.15.3 SR16 refused at data bind was reported there, under its rule; binding it would word
            // the same report-section reference again under §2023:13.8.6.2.3.
            if (!memo.TryGetValue((c, scopeKey), out var b))
                memo[(c, scopeKey)] = b = c.Refused
                    ? BoundFailure.Refused<BoundConditionError>(ctx.Edition, "a PRESENT WHEN condition refused by ISO §2023:13.15.3 SR16")
                    : PerEvaluation(() => host.Cond.BindCondition(condition));
            return b;
        }
        var reports = ctx.Data.State.Reports.Declared;
        foreach (var r in reports)
        {
            // The operand-evaluation steps a report's clauses drain are counted per report, outside every statement,
            // so the GENERATE and TERMINATE statements that present its groups know they carry such steps
            // (Presenting below gives each such statement its BoundActivationSite).
            using var evaluations = ctx.Data.Procedure.OperandEvaluations.Enter(default);
            BindReportClauses(r, Bind);
            // or'ed: a CONTROL or OCCURS DEPENDING ON subscript that runs steps set it already (ClauseOccurrenceBinder.BindClauseOccurrences)
            r.EvaluatesOperandSteps |= ctx.Data.Procedure.OperandEvaluations.Current.Steps > 0;
        }
        BindRolledValues(reports);   // after EVERY report's operands are bound: SR4 g) lets a total roll up another report's entry
        // ⛔ NOTHING MAY BE LEFT FOR THE FIRST STATEMENT TO HOIST: a clause operand bound outside a window would leave
        // its steps on the statement-scoped lists, and that is a wrong answer. Loud at compile time.
        if (host.Window.Mark != entry)
            throw new InvalidOperationException("report clause binding left operand-evaluation steps or property operations "
                + "outside a per-evaluation window (kb/Work PB4517)");
    }

    /// <summary>The RD CODE clause's identifier-1 (§2023:13.18.12.2): the place the engine reads at each body group (GR3), through the one
    /// resolution of a sending identifier. A data-name's item was screened and sized by the data phase
    /// (<c>ReportResolver.ResolveReportCode</c>); an identifier of any other format references a temporary item, which SR2 is asked of here: of
    /// category alphanumeric, and of a length the source fixes, since the code is part of every logical record's size (GR2).</summary>
    private void BindCodeIdentifier(ReportModel r, ReportCodeModel code, Core.SendingIdentifierContext identifier)
    {
        using var at = ctx.Edition.At(identifier);
        int? width = null;
        var (operand, steps) = WithSteps(() =>
        {
            var value = host.SendingId.Bind(identifier, "the CODE clause");
            if (value is BoundOperandError || code.Item is not null) return value;
            bool alphanumeric = value is BoundFieldOperand { Place: { } item } ? ItemCategory.IsAlphanumeric(item.Item, ctx.Edition.Edition)
                : OperandClass.OperandCategory(value) is PicCategory.Alphanumeric;
            width = OperandWidth.KnownWidth(value);
            string? why = !alphanumeric ? "does not reference an alphanumeric data item"
                : width is null ? "references a data item whose length only its evaluation gives, so the characters it occupies in every logical record are not a fixed number"
                : null;
            if (why is not null)
            {
                ReportResolver.RefuseCodeIdentifier(ctx.Edition, r, code, why);
                return value;
            }
            return host.SendingId.NameOf(value, "reportcode").Place is { } temporary ? new BoundFieldOperand(temporary) : value;
        });
        if (operand is BoundOperandError || code.Refused) return;
        if (operand is BoundStringLiteral folded) code.Literal = folded.Value;
        else if (operand is BoundFieldOperand { Place: { } place }) (code.Value, code.Steps) = (place, steps);
        if (width is not { } length) return;
        code.Length = length;
        ReportResolver.SizeLineOfRecord(ctx.Edition, r);
    }

    /// <summary>One report's clause expressions, bound with the scope the REPORT SECTION gives them: the RD in whose
    /// description they are written (§2023:8.4.2.2.3 SR9/SR10 — "In the report section, an unqualified reference to the
    /// PAGE-COUNTER is qualified implicitly by the name of the report in whose report description entry the reference
    /// is made"; §2023:13.18.53.3 SR4 — a sum counter "defined in the current report") and the VARYING counters of the
    /// entry being bound (§2023:13.18.64.3 SR2 — "only within the current entry or a subordinate entry").</summary>
    private void BindReportClauses(ReportModel r, Func<ReportPresentWhen, BoundCondition> Bind)
    {
        using var inReport = ctx.Resolving(ctx.Refs.At(new ReportSite(r, Varyings: null)));
        if (r.Code is { Refused: false } code && _syntax.CodeIdentifiers.TryGetValue(code, out var codeIdentifier)) BindCodeIdentifier(r, code, codeIdentifier);
        foreach (var g in r.Groups)
            foreach (var ln in g.Lines)
            {
                BindPresentWhen(ln.PresentWhenClauses, ln.PresentWhen, ln.PresentCounters, Bind);
                foreach (var f in ln.Fields)
                {
                    BindPresentWhen(f.PresentWhenClauses, f.PresentWhen, f.PresentCounters, Bind);
                    BindCounters(f.Varyings);
                    // The field's operands see every counter in scope at the field (SR2).
                    using var scope = ctx.InVaryingScope(ScopeOf(f.Varyings.Select(u => u.Counter)));
                    BindSourceOperands(r, f.Sources, f.PrintItem);
                }
            }
        // The SOURCE operand of an entry with NO printable item has no field to be bound by, and a rolled total still adds
        // it (§2023:13.18.54.4 GR6; §2023:13.18.53.4 GR3 — "the SOURCE clause causes no action, except where the entry is referred
        // to by means of a SUM clause"), so every recorded occurrence binds its own. Each entry's
        // PRESENT WHEN chain binds here too: GR11 asks whether data-name-1 is "declared to be absent". (A SUM entry's
        // occurrence shares its counter's chain, bound below.)
        foreach (var o in r.ItemOccurrences)
        {
            if (o.Sum is not null) continue;
            BindPresentWhen(o.PresentWhenClauses, o.PresentWhen, o.PresentCounters, Bind);
            BindCounters(o.Varyings);
            using var scope = ctx.InVaryingScope(ScopeOf(o.Varyings.Select(u => u.Counter)));
            if (o.Source is not null) BindSourceOperands(r, [o.Source]);
        }
        foreach (var s in r.Sums)
        {
            BindPresentWhen(s.PresentWhenClauses, s.PresentWhen, s.PresentCounters, Bind);
            BindCounters(s.Varyings);
            // SUM addends (§2023:13.18.54.3 SR5). An addend written as identifier-1 is an
            // ORDINARY IDENTIFIER (§2023:8.4.3.1.2 Format 2, qualified-data-name-with-subscripts), so its VALUE
            // is bound HERE, through the same `BindExpr` a procedure-division reference takes — which is
            // what makes `SUM WS-CELL(2)`, `SUM WS-CELL(IX)` and `SUM WS-CELL(IX + 1)` resolve at all: a
            // subscript may be an arithmetic expression or an index-name, and neither has a value at data
            // bind. A REJECTED addend is skipped: its rule has already been named, and re-binding it would
            // report the same words twice under a second clause.
            // A subscript of an addend sees every counter in scope at the entry (§2023:13.18.64.3 SR2, §2023:13.18.64.4 GR4). An addend
            // that is a counter, or computes with one, is refused already (ReportSumResolver: §2023:13.18.54.3 SR5, SR6).
            using var scope = ctx.InVaryingScope(ScopeOf(s.Varyings.Select(u => u.Counter)));
            // ⛔ THE CLAUSE IS ONE OPERATION OF NATIVE OR STANDARD ARITHMETIC (§2002:8.8.1.3 names "the SUM clause"): decided
            // over every addend, the rolled ones' source operands included, before any binds, so the addends bind and the emitter's
            // addition renders under the one arithmetic.
            var addends = s.Terms.SelectMany(t => t.Addends).Where(a => !a.Rejected).ToList();
            s.NativeArithmetic = ctx.SumClauseArithmetic(
                addends.Where(a => !a.Rolled).Select(a => (Antlr4.Runtime.Tree.IParseTree)_syntax.SumAddends[a].Operand),
                addends.Where(a => a.Rolled).SelectMany(a => a.RolledFrom).Select(o => o.Source switch
                {
                    FieldReferenceSource reference => (Antlr4.Runtime.Tree.IParseTree?)_syntax.SourceIdentifiers[reference],
                    FieldComputeSource compute => _syntax.SourceExpressions[compute].Operand,
                    _ => null,   // a counter, a VALUE literal: no native usage
                }).OfType<Antlr4.Runtime.Tree.IParseTree>());
            using var arithmetic = s.NativeArithmetic is { } native ? ctx.InOperationArithmetic(native) : (Scoped<bool>.RestoreScope?)null;
            foreach (var t in s.Terms)
                foreach (var a in t.Addends)
                    if (!a.Rejected && !a.Rolled)   // a rolled total's value is its entry's (RolledValues), not an expression of its own
                    {
                        using var at = ctx.Edition.At(a.At);
                        a.Value = PerEvaluation(() => host.Expr.BindExpr(_syntax.SumAddends[a].Operand));
                    }
            // The SUM clause's own ROUNDED phrase (§2023:13.18.54.2's trailing rounded-phrase) — §2023:13.18.54.4 GR4
            // computes the counter's delivery to the printable item "according to the general rules for the
            // COMPUTE statement with the ROUNDED phrase". Same §2023:14.7.4 reader as SOURCE's.
            s.Rounding = host.Resultant.RoundingOf(_syntax.SumRoundedPhrases.GetValueOrDefault(s));
        }
    }

    /// <summary>Bind the FROM and BY of the counters among <paramref name="uses"/> that nothing has bound yet: each counter once,
    /// whichever reader of it comes first (a printable field, an unprintable entry's occurrence, a sum counter or a PRESENT WHEN
    /// chain). §2023:13.18.64.2 writes them as plain arithmetic-expression-1 and -2, and the report writer's VARYING is on neither
    /// index clause's list (§2023:13.18.38.3 SR7 names only PERFORM's and SEARCH's VARYING; §2023:13.18.60.3 SR10 names no VARYING),
    /// so both screens apply. They may name the counters of the entries above, and a BY those of its own entry
    /// (§2023:13.18.64.3 SR3), so each binds with exactly those in scope.</summary>
    private void BindCounters(IEnumerable<ReportVaryingUse> uses)
    {
        foreach (var v in uses.Select(u => u.Counter))
        {
            if (v.Bound) continue;
            v.Bound = true;
            using var at = ctx.Edition.At(v.Entry);
            // (A FROM naming a counter of its own clause is §2023:13.18.64.3 SR3's prohibition, reported ONCE per written entry by
            // ScreenReportVaryingClauses; it binds in the same scope so the refusal is not followed by a second, misleading
            // "not defined".)
            using var scope = ctx.InVaryingScope(ScopeOf(v.Enclosing.Concat(v.Group)));
            var (_, from, by) = _syntax.VaryingCounters[v];
            if (from is not null) v.From = PerEvaluation(() => host.Expr.BindExpr(from));
            if (by is not null) v.By = PerEvaluation(() => host.Expr.BindExpr(by));
        }
    }

    /// <summary>Bind a PRESENT WHEN chain (§2023:13.18.41.2 Format 1), each condition with the VARYING counters it may name:
    /// §2023:13.18.64.3 SR2 lets a counter be referenced "only within the current entry or a subordinate entry", so a
    /// condition written on entry E sees the counters among <paramref name="counters"/> that E or an entry enclosing E declares —
    /// not those of an entry subordinate to E, which the chain reaches only because it is composed with E's.</summary>
    private void BindPresentWhen(List<ReportPresentWhen> clauses, List<BoundCondition> bound,
        IReadOnlyList<ReportVaryingUse> counters, Func<ReportPresentWhen, BoundCondition> Bind)
    {
        BindCounters(counters);
        foreach (var c in clauses)
        {
            var written = WrittenOn(_syntax.PresentWhenConditions[c]);
            var visible = counters.Where(u => Declares(_syntax.ReportEntries[u.Counter.Entry], written)).Select(u => u.Counter).ToList();
            using var scope = ctx.InVaryingScope(visible.Count > 0 ? ScopeOf(visible) : null);
            bound.Add(Bind(c));
        }
    }

    /// <summary>Whether entry <paramref name="declaring"/> is <paramref name="written"/> or encloses it: the entries that follow it
    /// in the level-number hierarchy (§2023:13.15) up to the first of a level no deeper than its own.</summary>
    private static bool Declares(Core.ReportGroupEntryContext declaring, Core.ReportGroupEntryContext written)
    {
        if (ReferenceEquals(declaring, written)) return true;
        var siblings = ((Antlr4.Runtime.ParserRuleContext)declaring.Parent!).children.OfType<Core.ReportGroupEntryContext>().ToList();
        int level = LevelOf(declaring);
        foreach (var e in siblings.Skip(siblings.IndexOf(declaring) + 1))
        {
            if (LevelOf(e) <= level) return false;
            if (ReferenceEquals(e, written)) return true;
        }
        return false;
    }

    /// <summary>The report group description entry a clause's condition is written on.</summary>
    private static Core.ReportGroupEntryContext WrittenOn(Antlr4.Runtime.ParserRuleContext clause)
    {
        Antlr4.Runtime.RuleContext? up = clause;
        while (up is not Core.ReportGroupEntryContext) up = up!.Parent;
        return (Core.ReportGroupEntryContext)up;
    }

    private static int LevelOf(Core.ReportGroupEntryContext e) => e.levelNumber().Value() ?? 0;

    /// <summary>Bind the SOURCE operands of one report entry, each ONCE (an operand an earlier pass bound is left alone —
    /// a printable entry's field binds them first, a rolled total's unprintable entry here).
    /// <para>A SOURCE identifier-1 is §2023:13.18.53.4 GR1's implicit MOVE sender: bound through the ONE operand binder a
    /// MOVE's sending operand takes, which is what knows a subscript, a reference modification, a counter of this or
    /// another report, a sum counter of the current report, a VARYING counter and a constant-name.</para>
    /// <para>A SOURCE operand written as arithmetic-expression-1, or as identifier-1 under the clause's ROUNDED phrase
    /// (§2023:13.18.53.3 SR5) — §2023:13.18.53.4 GR2's implicit COMPUTE — binds through the same <c>BindExpr</c> a
    /// procedure-division reference takes (a subscript may be an index-name or an
    /// expression and has no value at data bind), and the ROUNDED phrase resolves through the ONE §2023:14.7.4
    /// rounding-mode reader.</para>
    /// <para><paramref name="printable"/> is the entry's printable item — the implicit MOVE's receiving operand
    /// (§2023:13.18.53.4 GR1) — or null for an entry that defines none (no COLUMN clause: §2023:13.18.53.4 GR3, "the SOURCE
    /// clause causes no action", so SR2's "the printable item as the receiving operand" has no receiver).</para></summary>
    private void BindSourceOperands(ReportModel r, IEnumerable<ReportFieldSource> sources, DataItem? printable = null)
    {
        foreach (var source in sources)
            switch (source)
            {
                case FieldReferenceSource { Rejected: false, Value: null } rs:
                {
                    using var at = ctx.Edition.At(rs.At);
                    var (operand, steps) = WithSteps(() => SourceIdentifierOperand(_syntax.SourceIdentifiers[rs]));
                    rs.Steps = steps;
                    // identifier-1 is a data item, so an index-name is no sender (§2023:13.18.53.3 SR2 — a MOVE shall be
                    // valid, and §2023:13.18.38.3 SR7 admits an index-name in no MOVE).
                    if (host.Operand.ScreenIndexNameOperand(operand, rs.Written, $"RD '{r.DisplayName}': SOURCE")
                        || ScreenSourceIdentifier(r, rs, operand, printable)) rs.Rejected = true;
                    else rs.Value = operand;
                    break;
                }
                case FieldComputeSource { Rejected: false, Value: null } cs:
                {
                    using var at = ctx.Edition.At(cs.At);
                    var (expression, rounded) = _syntax.SourceExpressions[cs];
                    (cs.Value, cs.Steps) = WithSteps(() => host.Expr.BindExpr(expression));
                    cs.Rounding = host.Resultant.RoundingOf(rounded);
                    break;
                }
            }
    }

    /// <summary>A SOURCE identifier-1 as the implicit MOVE's sending operand (§2023:13.18.53.4 GR1): a data reference through
    /// the ONE operand binder a MOVE's sender takes, a function-identifier as a sending item of its function's category
    /// (§2023:15.2) and an inline method invocation, object-view or SELF / SUPER as the temporary it references
    /// (§2023:8.4.3.1.2) — the forms <c>ReportOperandBinder.SourceIdentifierOf</c> classifies as identifier-1.</summary>
    private BoundOperand SourceIdentifierOperand(Antlr4.Runtime.ParserRuleContext identifier) => identifier switch
    {
        Core.DataReferenceContext dref => host.Operand.FieldOperand(dref),
        // Not IntrinsicOperand: a numeric function here is already the 85 SOURCE row's (report-source-expression-2002, asked by
        // VersionConformancePass.GateReportSourceFunctions), so the placement screen would report the one operand twice.
        Core.FunctionCallContext fc => IntrinsicBinder.OperandOf(host.Intrinsic.BindIntrinsic(fc), functionValue: true),
        _ => host.OoIdentifier.OoIdentifierOperand(identifier),
    };

    /// <summary>Bind one report-clause CONDITION as its own per-evaluation window (see <see cref="BindReportGroupClauses"/>):
    /// the steps it registers ride the condition as a <see cref="BoundUdfEvaluated"/>, so they run each time the group's
    /// presence probe evaluates it, and a condition that registered none is returned unchanged.</summary>
    private BoundCondition PerEvaluation(Func<BoundCondition> bind)
    {
        var mark = host.Window.Mark;
        return host.Window.AttachPerEvaluation(bind(), mark);
    }

    /// <summary>The EXPRESSION twin of <see cref="PerEvaluation(Func{BoundCondition})"/> — a SUM addend and a VARYING
    /// FROM / BY: the steps ride the expression as a <see cref="BoundUdfEvaluatedExpr"/>, which the report emitter
    /// runs at the addition or the counter setting that reads the value.</summary>
    private BoundExpr PerEvaluation(Func<BoundExpr> bind)
    {
        var mark = host.Window.Mark;
        return host.Window.AttachPerEvaluation(bind(), mark);
    }

    /// <summary>The window of a SOURCE operand (either form) and a CODE identifier, whose steps are kept BESIDE the
    /// bound value: one printable item renders its SOURCE several times (the plain, the checked and the raising
    /// transfer), but the steps run once per placement, and a CODE place has no expression to carry them.</summary>
    private (T Value, IReadOnlyList<BoundStatement>? Steps) WithSteps<T>(Func<T> bind)
    {
        var mark = host.Window.Mark;
        var value = bind();
        return (value, host.Window.DrainPerEvaluation(mark));
    }

    /// <summary>⛔ THE SOURCE CLAUSE'S identifier-1 RULES THAT NEED ITS BOUND ITEM, reported under
    /// COBOL2770 and returned as "refused" so the operand is neither bound nor reported twice.
    /// <list type="bullet">
    /// <item>ISO §2023:13.18.53.3 SR8 — "Identifier-1 shall not reference a variable-length group", asked of every
    /// identifier-1, printable entry or not.</item>
    /// <item>ISO §2023:13.18.53.3 SR2 — "If identifier-1 is specified without the ROUNDED phrase, identifier-1 shall be
    /// described such that a MOVE statement is valid with identifier-1 as the sending operand and the printable item
    /// as the receiving operand" (the ROUNDED spelling is a <see cref="FieldComputeSource"/>, SR5). It is §2023:13.18.53.4
    /// GR1's implicit MOVE, so it is the ONE §2023:14.9.25.3 validity chain every other MOVE asker uses
    /// (<see cref="MoveTable16.Validity(BoundOperand, Table16Operand, DataItem, EditionInfo)"/>: SR2, SR6-SR9 and Table 16), asked
    /// of the entry's printable item. An entry with no COLUMN clause has no printable item (<paramref name="printable"/>
    /// null), hence no receiving operand and nothing to ask — except §2023:14.9.25.3 SR1's sending half, a class rule
    /// about identifier-1 alone (<see cref="MoveTable16.SenderClassRefusal"/>), asked of every identifier-1.</item>
    /// </list></summary>
    private bool ScreenSourceIdentifier(ReportModel r, FieldReferenceSource rs, BoundOperand operand, DataItem? printable)
    {
        string where = $"RD '{r.DisplayName}': SOURCE {rs.Written}";
        if (MoveTable16.OperandItem(operand) is { } item && VariableLengthCompatibility.IsVariableLength(item))
        {
            ctx.Edition.Error(DiagnosticCatalog.ReportSourceOperandRule, $"{where}: identifier-1 references the "
                + $"variable-length group '{item.DisplayName}', which a SOURCE clause shall not name "
                + $"({ctx.Edition.Edition.CiteRuleFrom2014("§2014:13.18.53.2 SR8", "§2023:13.18.53.3 SR8")})");
            return true;
        }
        // §2023:14.9.25.3 SR1's sending half is part of "a MOVE statement is valid": an index, message-tag, object or
        // pointer identifier-1 is refused, printable entry or not. At COBOL-85 the authority is the MOVE's own SR4 that SOURCE SR2
        // imports ("conforms to the rules for sending items in the MOVE statements", §1985:XIII.3.18.3 SR2 → §1985:VI.6.19.3 SR4),
        // not §1985:VI.5.14.3 SR5, which limits Procedure Division statements and so does not reach a Report Section clause;
        // from 2002 the data-division clause is an explicit reference no list of contexts names
        // (§2023:13.18.60.3 SR10 with §2023:8.4.5).
        if (MoveTable16.SenderClassRefusal(operand, ctx.Edition.Edition, procedureDivisionStatement: false) is { } classRefusal)
        {
            ctx.Edition.Error(DiagnosticCatalog.ReportSourceOperandRule, $"{where}: the implicit MOVE of {ImplicitMoveRule()} "
                + $"from identifier-1 is invalid — {classRefusal} ({EditionInfo.Designated(SourceMoveRule())})");
            return true;
        }
        if (printable is null || MoveTable16.Validity(operand, Table16Operand.Of(printable), printable, ctx.Edition.Edition) is not { } refusal)
            return false;
        ctx.Edition.Error(DiagnosticCatalog.ReportSourceOperandRule, $"{where}: the implicit MOVE of {ImplicitMoveRule()} "
            + $"from identifier-1 to the printable item is invalid — {refusal.Reason} ({EditionInfo.Designated(SourceMoveRule())})");
        return true;
    }

    /// <summary>The rule that makes a SOURCE clause an implicit MOVE, in the edition in force (kb/Work PB4950): §2023:13.18.53.4 GR1, or at
    /// COBOL-85 the SOURCE clause's own §1985:XIII.3.18.3 SR2.</summary>
    private string ImplicitMoveRule() =>
        ctx.Edition.Edition.Cite("§1985:XIII.3.18.3 SR2", "§2023:13.18.53.4 GR1", "§2002:13.16.51.3 GR1", "§2014:13.18.53.3 GR1");

    /// <summary>The rule that identifier-1 shall be valid as the sending operand of that MOVE, in the edition in force (kb/Work PB4950).</summary>
    private string SourceMoveRule() =>
        ctx.Edition.Edition.Cite("§1985:XIII.3.18.3 SR2", "§2023:13.18.53.3 SR2", "§2002:13.16.51.2 SR2", "§2014:13.18.53.2 SR2");

    /// <summary>⛔ THE VALUE EACH ROLLED ADDITION ADDS (ISO §2023:13.18.54.4 GR6) — bound once every
    /// report's own clauses are, because a rolled total may name an entry of ANOTHER report (§2023:13.18.54.3 SR4g).
    /// "If data-name-1 specifies an item whose entry contains a SUM clause, the value added is that of the
    /// corresponding sum counter. … If data-name-1 specifies an item whose entry has a SOURCE or VALUE clause, the
    /// value added is that of the operand of the SOURCE or VALUE clause" — as a number, because GR3 adds it
    /// ("consistent with the general rules of the ADD statement"). Only occurrences some addend actually names are
    /// asked: an entry whose SOURCE feeds an alphanumeric printable item is no error until a SUM wants to add it.</summary>
    private void BindRolledValues(IEnumerable<ReportModel> reports)
    {
        var asked = new HashSet<ReportItemOccurrence>(ReferenceEqualityComparer.Instance);
        foreach (var report in reports)
            foreach (var sum in report.Sums)
                foreach (var addend in sum.Terms.SelectMany(t => t.Addends).Where(a => a.Rolled))
                    foreach (var occurrence in addend.RolledFrom)
                        if (asked.Add(occurrence)) occurrence.Value = RolledValueOf(occurrence);
    }

    private BoundExpr? RolledValueOf(ReportItemOccurrence o)
    {
        var report = o.Family.Report;
        if (o.Sum is { } counter)
            return new BoundNumRef(new ReportSumCounterPlace(
                report.CsIndex, counter.Id, counter.Family.Register, ctx.Data.State.Reports.Depth(report)));
        BoundExpr? value = o.Source switch
        {
            FieldComputeSource { Value: { } expression } => expression,
            FieldReferenceSource { Value: { } operand } => NumberOf(operand),
            FieldValueSource { Raw: var raw } => RawNumber(raw),
            _ => null,   // rejected where it was bound
        };
        if (value is null && o.Source is not (FieldComputeSource { Rejected: true } or FieldReferenceSource { Rejected: true }))
            ctx.Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"RD '{report.DisplayName}': the entry '{o.Family.Name}' is the data-name-1 of "
                + "a SUM clause, but the operand of its SOURCE or VALUE clause is not a number a sum counter can add "
                + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:13.16.52.3 GR6", "§2023:13.18.54.4 GR6", y2014: "§2014:13.18.54.3 GR6")} — the value added is that of the operand; GR3 — added by the ADD statement's rules)");
        // The SOURCE operand's own steps run again at the rolled addition: GR6 adds "the value of the
        // operand" when the entry's group is processed, which is an evaluation of its own.
        return value is not null && o.Source?.Steps is { } steps ? new BoundUdfEvaluatedExpr(steps, value) : value;
    }

    /// <summary>A bound SOURCE operand as the number an ADD adds, or null when it is no number — a numeric item, a numeric
    /// literal, a computed value or the figurative ZERO (§2023:8.8.1.1's list of what an arithmetic operand may be).</summary>
    private static BoundExpr? NumberOf(BoundOperand operand) => operand switch
    {
        BoundFieldOperand { Place: var place } when OperandClass.IsArithmeticOperandClass(operand) => new BoundNumRef(place),
        BoundNumericLiteral literal => new BoundNumLiteral(literal.Text, literal.Carrier),
        // A function-identifier written as identifier-1 is a number only when its result is numeric.
        BoundComputedOperand computed when OperandClass.OperandCategory(computed) is PicCategory.Numeric => computed.Expr,
        BoundFigurative { Kind: 'Z' } => new BoundNumLiteral("0"),
        _ => null,
    };

    /// <summary>The number a VALUE clause operand's raw text writes — a numeric literal as written, or the figurative
    /// ZERO — else null (a numeric item's VALUE is numeric, §2023:13.18.63.3 SR4/SR5, so null means a refused operand).</summary>
    private static BoundExpr? RawNumber(string raw)
    {
        string text = raw.Trim();
        if (CobolNames.Same(text, "ZERO") || CobolNames.Same(text, "ZEROS")
            || CobolNames.Same(text, "ZEROES")) return new BoundNumLiteral("0");
        return text.Length > 0 && text.All(c => char.IsAsciiDigit(c) || c is '.' or '+' or '-') ? new BoundNumLiteral(text) : null;
    }

    /// <summary>The scope a report entry's clause expression binds in (<see cref="ReferenceResolver.ReportSite"/>): the counters in
    /// the order the entries declare them, so the symbol table's lookup finds the nearest declaration of a spelling last.</summary>
    private static List<VaryingCounterModel> ScopeOf(IEnumerable<VaryingCounterModel> counters) => [.. counters];

    /// <summary>A bare reference to a VARYING counter in scope (ISO §2023:13.18.64.4 GR3/GR4 — "this allows data-name-1 to be
    /// used as a source data item, as a subscript to a source data item …"): the compose-local integer the placement
    /// declares. Null for any other reference, and always outside a report entry's clause (§2023:13.18.64.3 SR2 — a counter
    /// may be referenced only within its entry or a subordinate entry). Asked by the operand and expression binders
    /// right after the report counters, ahead of name resolution: a counter is "not defined elsewhere in the source
    /// element" (SR2), so no ordinary name can answer the word.</summary>
    public BoundExpr? VaryingExpr(WrittenReference reference) =>
        ctx.Refs.ReportSite.Varyings is not null && reference is { IsBareWord: true, Head: { } w }
            && ctx.Data.Symbols.Identify(w, NameClasses.VaryingCounter, report: true, reportSite: ctx.Refs.ReportSite)?.Symbol
                is { } counter
            ? new BoundVaryingCounterRef(counter.Local) : null;

    /// <summary><c>INITIATE report-name…</c> (ISO §2023:14.9.21): each name shall be an RD entry (SR1); a multi-name
    /// statement IS a separate INITIATE statement per report-name in written order (§2023:14.9.21.4 GR5) — one
    /// <see cref="BoundInitiate"/> per name inside a <see cref="BoundImplicitSeries"/>, so GR5's second sentence
    /// ("processing resumes at the next implicit INITIATE statement, if any") has a boundary to land on.</summary>
    public BoundStatement BindInitiate(Core.InitiateStatementContext stmt) =>
        BindReportNameSeries(ReportNameVerb.Initiate, stmt.reportName(), static (_, r) => new BoundInitiate([r]));

    /// <summary>⛔ THE ONE BINDING OF A <c>report-name-1 …</c> STATEMENT (INITIATE §2023:14.9.21, TERMINATE §2023:14.9.46):
    /// the USE BEFORE REPORTING placement guard (<see cref="RejectInBeforeReporting"/>), then per written
    /// report-name in order its SR1 ("shall be defined by a report description entry"), the contained program's file rule
    /// (<see cref="RejectContainedReportFile"/>) and <paramref name="bindOne"/>'s statement, all members of one
    /// <see cref="BoundImplicitSeries"/> (§2023:14.9.21.4 GR5, §2023:14.9.46.4 GR4: a separate statement per report-name, each a
    /// resumption point). <paramref name="verb"/> carries the verb's word and its rules in each edition.</summary>
    private BoundStatement BindReportNameSeries(ReportNameVerb verb, IReadOnlyList<Core.ReportNameContext> names,
        Func<ReportWriterBinder, ReportModel, BoundStatement> bindOne)
    {
        if (RejectInBeforeReporting(verb.Word) is { } refused) return refused;
        var members = new List<BoundStatement>();
        foreach (var rn in names)
        {
            using var atReport = ctx.Edition.At(rn);
            if (ctx.Data.Symbols.IdentifyReport(rn, report: true) is not { } r)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementOperandRule, $"{verb.Word} '{rn.GetText()}': report-name-1 shall be defined by a report "
                    + $"description entry in the report section ({verb.DefinedIn(ctx.Edition.Edition)})"
                    + HidingOfReportName(rn.GetText()));
            ctx.Data.State.ResolvedOperands.RecordReport(rn, r);   // the report this operand names
            if (RejectContainedReportFile(r, $"{verb.Word} {r.DisplayName}", verb.Contained) is { } notGlobal) return notGlobal;
            members.Add(bindOne(this, r));
        }
        return BoundImplicitSeries.Of(members);
    }

    /// <summary>A <c>report-name-1 …</c> verb's word and its rules (<see cref="BindReportNameSeries"/>): SR1 of the verb's own
    /// clause in each edition, and the contained program's file rule.</summary>
    private sealed record ReportNameVerb(string Word, string DefinedY1985, string DefinedLater, string DefinedY2002, string DefinedY2014,
        ContainedReportRule Contained)
    {
        public static readonly ReportNameVerb Initiate = new("INITIATE", "§1985:XIII.4.4.3 SR1", "§2023:14.9.21.3 SR1",
            "§2002:14.8.20.2 SR1", "§2014:14.9.20.2 SR1", ContainedReportRule.Initiate);
        public static readonly ReportNameVerb Terminate = new("TERMINATE", "§1985:XIII.4.7.3 SR1", "§2023:14.9.46.3 SR1",
            "§2002:14.8.42.2 SR1", "§2014:14.9.42.2 SR1", ContainedReportRule.Terminate);

        /// <summary>SR1's citation in <paramref name="edition"/>, as a message prints it.</summary>
        public string DefinedIn(WiseOwl.Cobol.Editions.EditionInfo edition) => edition.CiteRule(DefinedY1985, DefinedLater, DefinedY2002, DefinedY2014);
    }

    /// <summary><c>GENERATE {data-name | report-name}</c> (ISO §2023:14.9.16): a detail report group (SR1 — detail
    /// reporting) or a report-name whose RD has a CONTROL clause (SR2 — summary reporting, GR2).</summary>
    public BoundStatement BindGenerate(Core.GenerateStatementContext stmt)
    {
        if (RejectInBeforeReporting("GENERATE") is { } refused) return refused;
        var operand = stmt.reportGroupReference();
        using var atOperand = ctx.Edition.At(operand);
        var (name, qualifier) = ReportGroupResolution.Parts(operand);
        // The report-name form (SR2, summary reporting) has NO qualifier — §2023:8.4.2.2 gives a report-name no
        // qualifier at all — so a qualified operand can only be the data-name form and skips this arm. Its one word is the
        // head's, and when it names a report the report-name form IS the reference (the group form below is not asked).
        if (qualifier is null && ctx.Data.Symbols.IdentifyReport(operand.cobolWord(), report: true) is { } summary)
        {
            if (ctx.Edition.NoteCauseReportedAtEntry(summary)) return BoundRejected.Reported(ctx.Edition);   // reported at the second RD
            if (summary.Controls.Count == 0)
                ctx.Edition.Error(DiagnosticCatalog.ReportGenerateNeedsControl, $"GENERATE {name}: the report-name form requires a CONTROL "
                    + "clause in the report description entry ("
                    + ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.16.3 SR2", y2002: "§2002:14.8.15.2 SR2", y2014: "§2014:14.9.15.2 SR2") + ")");
            // §1985:XIII.3.20.3 SR6 — the report-name form needs a report description with no more than one detail report
            // group; COBOL-2002 and later keep only the CONTROL-clause condition above.
            if (!DialectBehaviors.IsActive(DialectBehavior.GenerateReportNameSingleDetail, ctx.Edition.DialectLevel) && summary.Groups.Count(g => g.Kind == ReportGroupKindModel.Detail) is > 1 and var details)
                ctx.Edition.Error(DiagnosticCatalog.ReportGenerateDetailCount, $"GENERATE {name}: the report description entry "
                    + $"holds {details} detail report groups; when a GENERATE report-name statement is specified, the report "
                    + "description entry must include no more than one detail report group (§1985:XIII.3.20.3 SR6)");
            if (RejectContainedReportFile(summary, $"GENERATE {name}", ContainedReportRule.GenerateReport) is { } notGlobal) return notGlobal;
            // Summary reporting (GR2). §1985:XIII.3.20.4 GR11: a report with exactly one detail report group processes the
            // statement "as though a GENERATE data-name statement were being executed" for it, so the subtotalling designated
            // for that detail (SUM ... UPON) is performed though the detail is not printed.
            var detailGroups = summary.Groups.Where(g => g.Kind == ReportGroupKindModel.Detail).ToList();
            return Presenting(new BoundGenerate(summary, null, detailGroups is [{ Name: not null } only] ? only : null), summary);
        }
        // SR1's data-name form, through the ONE funnel: it owns the qualified spelling ("It may be qualified by
        // a report-name") AND the §2023:8.4.2.2.3 SR1 ambiguity, which a loop over the written order would resolve wrongly.
        string where = $"GENERATE {name}{(qualifier is null ? "" : $" OF {qualifier}")}";
        var match = ReportGroupResolution.Resolve(ctx.Data, operand, where, out var report, out var group, NameReach.Visible);
        // Ambiguous is already refused (COBOL1920): stop there, bind nothing on a guessed group.
        if (match == ReportGroupResolution.Match.Ambiguous) return BoundRejected.Reported(ctx.Edition);
        if (match == ReportGroupResolution.Match.Found)
        {
            if (group!.Kind != ReportGroupKindModel.Detail)
                ctx.Edition.Error(DiagnosticCatalog.ReportGenerateNotDetail, $"{where}: the named report group is not a "
                    + "DETAIL group (" + ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.16.3 SR1", y2002: "§2002:14.8.15.2 SR1", y2014: "§2014:14.9.15.2 SR1") + ")");
            // SR3's REPORT half ("the report description entry in which data-name-1 is specified ... shall contain a
            // GLOBAL clause") holds by construction — a container's non-GLOBAL report is not visible here at all,
            // so its groups resolve to nothing (§2023:13.18.27.4 GR2). The FILE half is asked here.
            if (RejectContainedReportFile(report!, where, ContainedReportRule.GenerateGroup) is { } notGlobal) return notGlobal;
            return Presenting(new BoundGenerate(report!, group, null), report!);
        }
        if (ctx.Edition.NoteCauseReportedAtEntry(ctx.Symbols.Reports.RefusedEntriesOf(name))) return BoundRejected.Reported(ctx.Edition);
        // Match.None is UNDIAGNOSED by contract ("leaves the 'this is not a report group' diagnostic to the
        // caller") — so this is the report, never a deferral.
        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementOperandRule, $"{where}: '{name}' names neither a detail report group ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.16.3 SR1", y2002: "§2002:14.8.15.2 SR1", y2014: "§2014:14.9.15.2 SR1")}) "
            + "nor a report description entry (SR2)" + (qualifier is null ? HidingOfReportName(name) : ""));
    }

    /// <summary>⛔ §1985:X.1.3.8.2 GR3a IN A REPORT VERB'S REFUSAL: when the word a report-name position names is a
    /// containing program's GLOBAL report-name that a nearer declaration of the spelling hides
    /// (<see cref="Declarations.ReportNameHiddenBy"/>), the refusal says what the word names here, with its line, so a
    /// programmer looking at the container's RD does not read it as wrong; empty otherwise. One wording for INITIATE, GENERATE and
    /// TERMINATE, whose report-name positions are resolved by the one report-name lookup.</summary>
    private string HidingOfReportName(string written) =>
        ctx.Data.Symbols.Declared.ReportNameHiddenBy(written) is { } hider
            ? "; " + NameResolution.HidingClause(hider, written, "report-name", ctx.Edition.Edition)
            : "";

    /// <summary><c>TERMINATE report-name…</c> (ISO §2023:14.9.46.3 SR1; §2023:14.9.46.4 GR4) — one <see cref="BoundTerminate"/> per
    /// report-name inside a <see cref="BoundImplicitSeries"/>, GR4's "as though a separate TERMINATE statement had
    /// been executed for each report-name-1" and its per-implicit-statement resumption point.</summary>
    public BoundStatement BindTerminate(Core.TerminateStatementContext stmt) =>
        BindReportNameSeries(ReportNameVerb.Terminate, stmt.reportName(), static (binder, r) => binder.Presenting(new BoundTerminate([r]), r));

    /// <summary>⛔ THE LANDING OF A PRESENTING STATEMENT — a GENERATE, or one implicit TERMINATE of a series — for a RESUME out of
    /// something the report engine runs inside it. Two things can produce one, and either makes the statement a
    /// <see cref="BoundActivationSite"/>, whose emitted catch is the landing (<c>EcRaiseSites.EmitActivationSite</c>):
    /// <list type="bullet">
    /// <item>A report clause's operand-evaluation steps (see <see cref="BindReportGroupClauses"/>), counted when ANY report the
    /// statement can reach carries them (a GENERATE of one report runs the SUM UPON additions and the rolled totals of another,
    /// §2023:13.18.54.4 GR6/GR7): ISO §2023:14.9.33.4 GR2 a) 1./2. makes the statement an activation or a §2023:15.4 subscript store
    /// was evaluated in the one a RESUME AT NEXT STATEMENT lands after.</item>
    /// <item>A USE BEFORE REPORTING declarative of this element for a group of <paramref name="report"/>: the statement performs
    /// it implicitly (§2002:14.8.45.3 GR9), so a RESUME it executes ends the statement (§2002:14.8.31.3 GR2, GR3;
    /// <c>ReportGroupPresentation.RunBeforeReporting</c>). Only this element's declaratives count: a container's GLOBAL one cannot
    /// RESUME (§2002:14.8.31.2 SR2, §2002:14.8.31.3 GR1).</item>
    /// </list>
    /// The site wraps THIS statement, not the statement the binder is building, because a TERMINATE of several reports is a
    /// separate statement per report-name and a RESUME NEXT ends only the implicit one it interrupted: "processing resumes at the
    /// next implicit TERMINATE statement, if any" (§2002:14.8.42.3 GR4).</summary>
    private BoundStatement Presenting(BoundStatement statement, ReportModel report)
    {
        bool evaluates = ctx.Data.State.Reports.Visible.Any(r => r.EvaluatesOperandSteps);
        return evaluates || ctx.Table.Declaratives.Any(d => d.ReportGroup is { } g && report.Groups.Contains(g))
            ? new BoundActivationSite(statement) { EvaluatesClauses = evaluates }
            : statement;
    }

    /// <summary><c>SUPPRESS PRINTING</c> (ISO §2023:14.9.45): inhibit the current instance's printing of the report
    /// group named by the USE BEFORE REPORTING procedure in which this SUPPRESS lexically appears. §2023:14.9.45.4 GR1
    /// makes that group a STATIC property of the enclosing declarative, so it is resolved HERE at bind time: the
    /// declarative whose pc range covers the current bind cursor (a Format-2 <c>ReportGroup</c> scope) fixes the
    /// group, and its owning report drives the emitted engine call. §2023:14.9.45.3 SR1 — a SUPPRESS outside any USE
    /// BEFORE REPORTING procedure has no group to inhibit and is rejected (the per-instance suppression itself is
    /// the runtime half, GR2 — the report engine's one-shot flag).</summary>
    public BoundStatement BindSuppress(Core.SuppressStatementContext stmt)
    {
        // The containing declarative comes from the ONE bind-position probe — SUPPRESS's
        // §2023:14.9.45.3 SR1 is a placement rule like §2023:14.9.14.3 SR2 and §2023:14.9.33.3 SR1/SR2, and each of them asks it
        // rather than walking ctx.Table.Declaratives. Ranges are disjoint, so "the declarative containing the cursor,
        // if it is a USE BEFORE REPORTING one" is the same set as "the first declarative that has a report
        // group AND contains the cursor".
        if (ctx.Enclosing.Declarative?.ReportGroup is not { } group)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ReportSuppressContext,
                $"SUPPRESS PRINTING may appear only in a USE BEFORE REPORTING procedure ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.45.3 SR1", y2002: "§2002:14.8.41.2 SR1", y2014: "§2014:14.9.41.2 SR1")})");
        }
        var report = ctx.Data.State.Reports.Visible.First(r => r.Groups.Contains(group));
        return new BoundSuppress(report, group);
    }

    /// <summary>⛔ THE ONE CHECK of the rule the three report-driving verbs each restate: "If
    /// report-name-1 is defined in a containing program, the file description entry associated with report-name-1
    /// shall contain a GLOBAL clause" — §2023:14.9.21.3 SR2 (INITIATE), §2023:14.9.46.3 SR2 (TERMINATE), §2023:14.9.16.3 SR4
    /// (GENERATE report-name) and the file half of §2023:14.9.16.3 SR3 (GENERATE data-name). The report itself is
    /// visible only because it is GLOBAL (<see cref="ReportScope.Visible"/>); the statement drives output to
    /// its FILE, which a contained program may reference only when the FD is GLOBAL too (§2023:13.18.27.3 SR3). Null
    /// when the statement may proceed — the report is this unit's own, or its file is GLOBAL.
    /// <para>The rule begins at 2002: §2002:14.8.20.2 SR2 (INITIATE), §2002:14.8.42.2 SR2 (TERMINATE),
    /// §2002:14.8.15.2 SR3/SR4 (GENERATE) carry it word for word. The 1985 statements have only "Report-name-1 must be
    /// defined by a report description entry" (§1985:XIII.4.4.3 SR1, §1985:XIII.4.7.3 SR1), and a global name may be
    /// referenced by every contained program without describing it again (§1985:X.4.6.4 GR2), so a 1985 compilation
    /// asks nothing here.</para>
    /// <para>The message cites the rule of the edition compiled: <paramref name="rule"/> holds the verb's
    /// rule in each edition that has it.</para></summary>
    private BoundStatement? RejectContainedReportFile(ReportModel report, string where, ContainedReportRule rule) =>
        ctx.Edition.Edition.ContainedReportNeedsGlobalFile && ctx.Data.State.Reports.Depth(report) > 0 && report.File is { IsGlobal: false } file
            ? BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ContainedReportFileNotGlobal,
                $"{where}: report '{report.DisplayName}' is defined in a containing program and its file description entry "
                + $"'{file.DisplayName}' does not contain a GLOBAL clause; the file description entry associated with a "
                + $"containing program's report shall contain a GLOBAL clause ({rule.In(ctx.Edition.Edition)})")
            : null;

    /// <summary>The rule a report-driving verb restates for a containing program's report, in each edition that has it
    /// (<see cref="RejectContainedReportFile"/>). The 1985 statements have none, so a 1985 compilation
    /// never asks for one; every citation was checked with <c>cite.py --check</c> against its edition's text.</summary>
    private sealed record ContainedReportRule(string Y2002, string Y2014, string Y2023)
    {
        public static readonly ContainedReportRule Initiate = new("§2002:14.8.20.2 SR2", "§2014:14.9.20.2 SR2", "§2023:14.9.21.3 SR2");
        public static readonly ContainedReportRule Terminate = new("§2002:14.8.42.2 SR2", "§2014:14.9.42.2 SR2", "§2023:14.9.46.3 SR2");
        public static readonly ContainedReportRule GenerateReport = new("§2002:14.8.15.2 SR4", "§2014:14.9.15.2 SR4", "§2023:14.9.16.3 SR4");
        public static readonly ContainedReportRule GenerateGroup = new("§2002:14.8.15.2 SR3", "§2014:14.9.15.2 SR3", "§2023:14.9.16.3 SR3");

        /// <summary>The rule's citation in <paramref name="edition"/> as a message prints it (<c>EditionInfo.CiteRule</c>), from COBOL-2002 on (the check runs from 2002 alone).</summary>
        public string In(WiseOwl.Cobol.Editions.EditionInfo edition) => edition.ContainedReportNeedsGlobalFile
            ? edition.CiteRule(Y2002, Y2023, Y2002, Y2014)
            : throw new InvalidOperationException("the contained-report file rule begins at COBOL-2002 (kb/Work PB5080)");
    }

    /// <summary>ISO §2023:14.9.49.3 SR10: "The GENERATE, INITIATE, or TERMINATE statements shall not
    /// appear in a paragraph within a USE BEFORE REPORTING procedure." ONE guard read by all three verbs, over the
    /// ONE bind-position probe SUPPRESS's converse rule (§2023:14.9.45.3 SR1) reads, so the three cannot drift apart.
    /// The rule is lexical ("appear in a paragraph"); the same question asked of a statement REACHED through a
    /// PERFORM at run time is §2023:14.9.49.4 GR10's EC-FLOW-REPORT. Null when the statement may
    /// proceed.</summary>
    private BoundStatement? RejectInBeforeReporting(string verb) =>
        ctx.Enclosing.InBeforeReportingProcedure
            ? BoundRejected.Report(ctx.Edition, DiagnosticCatalog.UseBeforeReportingRestriction,
                $"{verb}: this statement is in USE BEFORE REPORTING declarative section "
                + $"'{ctx.Enclosing.Declarative!.SectionName}' — \"The GENERATE, INITIATE, or TERMINATE statements "
                + ctx.Edition.Edition.Cite("must", "shall", y2002: "shall", y2014: "shall") + " not appear in a paragraph within a USE BEFORE REPORTING procedure\" ("
                + ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.49.3 SR10", y2002: "§2002:14.8.45.2 SR10", y2014: "§2014:14.9.45.2 SR10") + ")")
            : null;

    /// <summary>ISO §2023:14.9.49.3 SR11: "A USE BEFORE REPORTING procedure shall not alter the value of
    /// any control data item." Asked of one BOUND statement, through the ONE store classification
    /// (<see cref="BoundStores.StoresInto"/>), by <c>StatementBinder.BindStatement</c> for every statement bound in a
    /// USE BEFORE REPORTING procedure — so every verb that can store is covered by the classification's
    /// totality, never by a per-verb list here.
    /// <para>"Alter the value" is read over the storage the control data item occupies: a store into the item, into
    /// a group that contains it, into an item subordinate to it (a MOVE to the record that holds the control
    /// field alters the field), or into a REDEFINES or RENAMES that shares a byte with it. A store the
    /// statement makes through a file connector without naming the item is a store too: a READ into the record area that
    /// holds the control data item, a FILE STATUS, RELATIVE KEY or DEPENDING ON item. A statement that stores
    /// into SELECTED items of the group it names (MOVE, ADD and SUBTRACT CORRESPONDING; INITIALIZE) is asked for those items, not
    /// for the group (<see cref="StoreView.Storage"/>): INITIALIZE G REPLACING NUMERIC DATA leaves an alphanumeric
    /// control data item of G unaltered, as a CORRESPONDING statement leaves one with no corresponding item. A CALL BY REFERENCE
    /// is not refused: whether the called program alters the argument is not known from this source element.
    /// "Any control data item" is literal — the control data items of every report of the source element, not only the report whose group the procedure names.</para></summary>
    /// <returns>True HAVING REPORTED a violation.</returns>
    public bool CheckControlDataStores(BoundStatement core)
    {
        if (ControlDataStoredBy(core, ControlDataItems()) is not { } hit) return false;
        ctx.Edition.Error(DiagnosticCatalog.UseBeforeReportingRestriction,
            $"this statement alters control data item '{hit.DisplayName}' in USE BEFORE REPORTING declarative section "
            + $"'{ctx.Enclosing.Declarative!.SectionName}' — {ControlDataStoreRule()}");
        return true;
    }

    /// <summary>COBOL9760, the advisory for a store into a control data item in the range of a PERFORM of a USE BEFORE REPORTING procedure
    /// (<see cref="ProcedureReach.PerformedBeforeReporting"/>). The standard forbids the procedure to alter the item and does not say whether
    /// a performed statement counts (docs/CONFORMANCE.md D-RW-PERFORMED-CONTROL-STORE), so the program compiles with the warning. Reported
    /// once per PERFORM, at the PERFORM. Asked once per unit, after its procedures are bound.</summary>
    public void WarnOfPerformedControlDataStores(IReadOnlyList<BoundParagraph> paragraphs)
    {
        if (ctx.Table.Declaratives.Count == 0) return;
        var controls = ControlDataItems();
        if (controls.Count == 0) return;
        foreach (var (section, perform, reached) in ProcedureReach.PerformedBeforeReporting(paragraphs, ctx.Table.Declaratives))
            foreach (var paragraph in reached)
            {
                if (paragraph.Statements.Select(s => ControlDataStoredBy(s, controls)).FirstOrDefault(i => i is not null) is not { } hit) continue;
                using var _ = ctx.Edition.At(perform.At);
                ctx.Edition.Warning(DiagnosticCatalog.BeforeReportingPerformAltersControl,
                    $"the performed range changes the control data item '{hit.DisplayName}' (paragraph '{paragraph.CobolName}'), and the "
                    + $"PERFORM is in USE BEFORE REPORTING declarative section '{section.SectionName}': the next GENERATE statement tests the changed "
                    + "value for a control break. The standard forbids the procedure to alter the item and does not say whether a performed "
                    + $"statement counts; written in the section itself the store is refused — {ControlDataStoreRule()}");
                break;
            }
    }

    /// <summary>The control data items of every report of the source element.</summary>
    private List<DataItem> ControlDataItems() =>
        [.. ctx.Data.State.Reports.Visible.SelectMany(r => r.Controls).Select(c => c.Item).OfType<DataItem>()];

    /// <summary>The first of <paramref name="controls"/> whose storage <paramref name="statement"/>, or a statement nested in it, stores into; or null.</summary>
    private DataItem? ControlDataStoredBy(BoundStatement statement, List<DataItem> controls)
    {
        if (controls.Count == 0) return null;
        DataItem? hit = null;
        BoundStores.StoresInto(statement, stored =>
        {
            foreach (var c in controls)
                if (StorageExtent.SameStorageLine(stored, c)) { hit = c; return true; }
            return false;
        }, ctx.Refs.Places.ConnectorStores);
        return hit;
    }

    /// <summary>The edition's rule that a USE BEFORE REPORTING procedure alters no control data item, quoted and cited.</summary>
    private string ControlDataStoreRule() =>
        "\"A USE BEFORE REPORTING procedure " + ctx.Edition.Edition.Cite("must", "shall", y2002: "shall", y2014: "shall")
        + " not alter the value of any control data item\" ("
        + ctx.Edition.Edition.CiteRule("§1985:XIII.4.9.3 SR4", "§2023:14.9.49.3 SR11", y2002: "§2002:14.8.45.2 SR11", y2014: "§2014:14.9.45.2 SR11") + ")";

    /// <summary>§1985:XIII.3.20.3 SR5, its USE half: "In control footing, page heading, page footing, and
    /// report footing report groups, SOURCE clauses and associated USE statements must not reference any of the following"
    /// — a group containing a control data item, an item subordinate to one, a redefinition or renaming of part of one —
    /// and in page heading and page footing groups the control data-names themselves. Asked by
    /// <c>StatementBinder.BindStatement</c> of every statement bound in a USE BEFORE REPORTING procedure, over the references
    /// the statement WRITES itself (<see cref="BoundReferences.Of"/>: a nested statement is asked at its own position), through
    /// the one relation the SOURCE half asks (<see cref="ReportGroupRules.ControlDataReferenceOf"/>). The procedure is
    /// the declarative section the USE statement heads; a procedure it PERFORMs is not asked, as the segment rule of a
    /// PERFORM range asks only the procedures it names (docs/CONFORMANCE.md section 3.8). COBOL-2002 and later carry no
    /// such rule.</summary>
    /// <returns>True HAVING REPORTED a violation (one per statement).</returns>
    public bool CheckControlDataReferences(BoundStatement core)
    {
        if (DialectBehaviors.IsActive(DialectBehavior.ReportControlDataReferences, ctx.Edition.DialectLevel) || ctx.Enclosing.Declarative is not { ReportGroup: { } group } use) return false;
        var report = ctx.Data.State.Reports.Visible.FirstOrDefault(r => r.Groups.Contains(group));
        if (report is null) return false;
        // The rule is about the data-name the statement REFERENCES, under any decoration, so it asks Place.NamedItem: Place.Item
        // would read a reference to the alias RX, itself the control data item, as one to the item RX renames, and Place.DenotedItem
        // (null for a reference-modified slice) would let DISPLAY WS-KEY (1:1) escape the rule.
        foreach (var place in BoundReferences.Of(core).Places)
            if (place.NamedItem is var item && ReportGroupRules.ControlDataReferenceOf(report, group.Kind, item) is { } hit)
            {
                ctx.Edition.Error(DiagnosticCatalog.ReportSourceControlData, "this statement of USE BEFORE REPORTING declarative "
                    + $"section '{use.SectionName}', which names the "
                    + $"{ReportGroupRules.ReportGroupTypeWords(group.Kind).ToLowerInvariant()} report group '{group.Name}' of "
                    + $"RD '{report.DisplayName}', references '{item.DisplayName}', which {hit.Relation} '{hit.Control.Display}'; "
                    + ReportGroupRules.ControlDataRuleWords(group.Kind, "USE statements"));
                return true;
            }
        return false;
    }

    /// <summary>Intercept a LINE-COUNTER / PAGE-COUNTER data reference (ISO §2023:8.4.3.15) ahead of normal name
    /// resolution (the LINAGE-COUNTER idiom in <c>FieldOperand</c>/<c>RefExpr</c>). Returns null when the
    /// reference is NOT a counter; a <see cref="BoundReportCounterRef"/> when it resolves (the OF/IN
    /// <c>cobolWord</c> is the report-name qualifier, SR2/§2023:8.4.2.2 — unqualified resolves only against a sole
    /// report); a <see cref="BoundExprError"/> (with a bind diagnostic) for a counter that cannot resolve.</summary>
    public BoundExpr? CounterExpr(Core.DataReferenceContext dref)
    {
        bool isPage = dref.PAGE_COUNTER() is not null;
        if (!isPage && dref.LINE_COUNTER() is null) return null;
        string reg = isPage ? "PAGE-COUNTER" : "LINE-COUNTER";
        return ctx.Refs.Counters.ReportOf(dref) is { } report
            ? new BoundReportCounterRef(report, isPage, ctx.Data.State.Reports.Depth(report))
            : BoundFailure.Refused<BoundExprError>(ctx.Edition, $"{reg} reference '{WrittenSource.Of(dref)}'");
    }

    /// <summary>The <see cref="ReportPageCounterPlace"/> for a PAGE-COUNTER RECEIVING reference (ISO §2023:8.4.3.15.3
    /// SR1 — "In the procedure division, PAGE-COUNTER and LINE-COUNTER may be referenced in any context where an
    /// integer data item may appear"; SR3 removes LINE-COUNTER, and only LINE-COUNTER, from the receiving side,
    /// which <c>ReceivingOperandBinder.ResolveReceiving</c> screens before it reaches here). Null when the reference
    /// does not resolve to a report — the qualification diagnostic has then already been raised, exactly as on
    /// the sending side, because BOTH directions ask <see cref="CounterResolver.ReportOf"/>.</summary>
    public Place? CounterPlace(Core.DataReferenceContext dref) =>
        ctx.Refs.Counters.ReportOf(dref) is { } report
            ? new ReportPageCounterPlace(report.CsIndex, report.PageCounterRegister, ctx.Data.State.Reports.Depth(report))
            : null;
}
