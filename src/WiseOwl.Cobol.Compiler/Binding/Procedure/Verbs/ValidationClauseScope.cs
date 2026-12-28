// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.ReportSection;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The entries that validation clauses describe, and the VARYING counters a clause's words can name (§2023:13.18.64): what
/// <see cref="ValidationClauseScreen"/> asks as it checks the clauses, and <see cref="ValidateBinder"/> as it binds a statement over them.</summary>
internal sealed class ValidationClauseScope(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The entries whose VARYING clause <see cref="DeclareCounters"/> refused, for the copies of the clause (<see cref="SourceRefused"/>).</summary>
    private readonly HashSet<DataItem> _refusedCounters = new(ReferenceEqualityComparer.Instance);

    /// <summary>Every entry of this element that validation clauses describe, a TYPE declaration's first and then each data item's, with the entry a
    /// TYPE or SAME AS clause copied before its copy (SAME AS may name a later entry): the order in which a fault of the clauses as written is
    /// reported where they are written, and not again at each copy (<see cref="SourceRefused"/>).</summary>
    public List<ValidationClauses> EntriesSourceFirst()
    {
        var facts = ctx.Data.State.Clauses;
        var ordered = new List<ValidationClauses>();
        var seen = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        foreach (var clauses in facts.ValidationClauseDeclarations.Concat(facts.ValidationClauseEntries)) Add(clauses);
        return ordered;

        void Add(ValidationClauses clauses)
        {
            if (!seen.Add(clauses.Item)) return;
            if (clauses.CopiedFrom is { } source && ctx.Data.State.Clauses.ValidationClausesOf(source.Item) is { } own) Add(own);
            ordered.Add(clauses);
        }
    }

    /// <summary>Whether the entry <paramref name="clauses"/> were copied from is one of <paramref name="refused"/>: the fault is reported there, where
    /// the clause is written, and the copy, which has it too, is not reported again.</summary>
    public static bool SourceRefused(ValidationClauses clauses, HashSet<DataItem> refused)
    {
        for (var source = clauses.CopiedFrom; source is not null; source = source.CopiedFrom)
            if (refused.Contains(source.Item)) return true;
        return false;
    }

    /// <summary>An entry as a message about its clauses names it: its name, and for a member of a copied description the entry whose TYPE or SAME AS
    /// clause copied it (<see cref="DataItem.ViaReference"/>), the clause's own position being the declaration's.</summary>
    public string Subject(DataItem item) =>
        $"'{item.DisplayName}'" + (item.ReferenceSite is var site && !ReferenceEquals(site, item)
            ? $" (in the description '{site.DisplayName}' copies through its TYPE or SAME AS clause)"
            : ctx.Data.ClauseSyntax.ValidationOf(item) is { CopiedFrom: not null } ? " (whose TYPE or SAME AS clause copies the description)" : "");

    /// <summary>Whether <paramref name="item"/>'s entry decides what <paramref name="operand"/> names. A data item's always does. A TYPE declaration's
    /// does when every name written in it is a member of the declaration or a counter of its VARYING clauses; any other name is one the entry that
    /// references the type supplies, the description being "coded in place" there (§2023:13.18.57.4 GR1), so each such entry is asked, and the
    /// declaration, which describes no storage (§2023:13.18.58.4 GR2), is not. Asked with the entry entered
    /// (<see cref="DataBinder.EnterEntryClauseOf"/>).</summary>
    public bool Decides(DataItem item, Antlr4.Runtime.ParserRuleContext operand, IReadOnlyList<VaryingCounterModel>? counters = null)
    {
        if (!DataForests.InTypeDeclaration(item)) return true;
        counters ??= CountersInScope(item);
        var tokens = ParseTreeWalk.SelfAndDescendants(operand).OfType<Antlr4.Runtime.Tree.ITerminalNode>().Select(t => t.Symbol).ToList();
        for (int i = 0; i < tokens.Count; i++)
        {
            if (!WrittenListReader.IsNameToken(tokens[i])) continue;
            var written = WrittenQualifiedName.Of(tokens, i, WrittenListReader.IsNameToken, out int last);
            i = last;
            if (ReportNames.VaryingCounterNamed(NameKeys.Key(written.Name), counters) is not null) continue;
            if (ctx.Data.Symbols.IdentifyDataName(written, report: false).Single is not { } named || !ReferenceEquals(named.Root, item.Root)) return false;
        }
        return true;
    }

    /// <summary>Whether the validation clauses are syntax of the edition in force. Where they are not, VersionConformancePass refuses each by its
    /// edition (COBOL0900; the binder reads that gate's verdict, never asks one), and no syntax rule of a clause is asked beside that refusal.</summary>
    public bool ClausesAreSyntax => !ctx.Edition.GateRefuses(Constructs.ValidationClauses2002);

    /// <summary>The one declaration of a data description entry's VARYING counters (§2002:13.16.62; §2023:13.18.64), one
    /// <see cref="ValidateVaryingModel"/> per data-name-1, in definition order, so an entry's enclosing counters are declared before its own. Each is
    /// entered as the declaration of its word, and the clause's syntax rules are asked once per entry, COBOL9097: SR1 (the entry contains an OCCURS
    /// clause), SR2 (data-name-1 "shall not be defined elsewhere in the source element, except as data-name-1 in another VARYING clause of an entry not
    /// subordinate to the subject of the current entry") and SR3 (no counter of the clause in its own arithmetic-expression-1). The expressions bind once
    /// here, with the counters of the entries above and of the clause in scope, so their faults are reported once, and the model keeps them for every
    /// VALIDATE statement, a contained program's included (<see cref="ValidateBinder.BindCounters"/>).</summary>
    public void DeclareCounters()
    {
        var bindings = ctx.Data.State.ValidationBindings;
        var syntax = ctx.Data.ClauseSyntax.VaryingCounters;
        // Where the clause is no syntax of the edition its syntax rules are not asked (ClausesAreSyntax), but its counters are still declared, so a
        // reference to one is not reported as an undefined name beside the edition's refusal; so are those of a copy whose source was refused.
        foreach (var clauses in EntriesSourceFirst())
        {
            if (clauses.Varying is not { } varying) continue;
            var item = clauses.Item;
            string name = Subject(item);
            int errors = ctx.Edition.ErrorsRecorded;
            bool sourceRefused = SourceRefused(clauses, _refusedCounters);
            bool asks = ClausesAreSyntax && !sourceRefused;
            using var at = ctx.Edition.At(varying);
            if (asks && !item.IsTable)
                ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.VaryingClauseNoOccursClauseEntry, name);
            var enclosing = item.Parent is { } parent ? CountersInScope(parent) : [];
            var group = new List<ValidateVaryingModel>();
            var method = ctx.Data.Oo.RootOwner.GetValueOrDefault(item.Root);   // the source element of the entry: a method, or this one
            foreach (var spec in varying.validateVaryingSpec())
            {
                var word = spec.cobolWord();
                string counter = word.GetText();
                if (asks) DeclareCounterWord(method, word);
                string? conflict = VaryingCounterNames.DeclareInDataEntry(ctx.Data.Symbols.Entries, word, group.Select(g => g.Name),
                        enclosing.Select(g => g.Name), declares: !clauses.IsCopied(varying)) switch
                    {
                        VaryingCounterDeclaration.TwiceInEntry => "is defined twice in this VARYING clause",
                        VaryingCounterDeclaration.DeclaredAbove => "is defined in the VARYING clause of an entry this entry is subordinate to",
                        _ => (ctx.Data.Symbols.DefinedElsewhere(method, counter)
                              ?? ctx.Data.Symbols.CapacityRegisters.Defines(method?.DataScope, counter)) is { } elsewhere ? $"is also {elsewhere}" : null,
                    };
                if (asks && conflict is not null)
                    ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.VaryingClauseWhoseDataName1, name, counter, conflict);
                var fromCtx = spec.FROM() is not null ? spec.arithmeticExpression(0) : null;
                var byCtx = spec.BY() is not null ? spec.arithmeticExpression(spec.FROM() is not null ? 1 : 0) : null;
                var declared = new ValidateVaryingModel
                {
                    Name = counter,
                    FromWords = fromCtx is null ? null : ReportGroupRules.WordsOf(fromCtx),
                    ByWords = byCtx is null ? null : ReportGroupRules.WordsOf(byCtx),
                    Uid = ctx.Data.TakeUid().Number,
                    Item = item,
                    Enclosing = enclosing,
                };
                syntax.Add(declared, new(word, fromCtx, byCtx));
                group.Add(declared);
            }
            foreach (var v in group) v.Group = group;
            bindings.RecordCounters(item, group);
            foreach (var v in group)
                if (asks && v.FromWords is { } from && group.FirstOrDefault(g => from.Contains(g.Name)) is { } own)
                    ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.VaryingClauseWhoseDataName1Referenced, name, own.Name);
            // The expressions' faults, reported once.
            IReadOnlyList<VaryingCounterModel> scope = [.. enclosing, .. group];
            foreach (var v in group)
            {
                var (_, from, by) = syntax[v];
                if (from is not null) v.From = BindCounterExpr(from, item, scope);
                if (by is not null) v.By = BindCounterExpr(by, item, scope);
            }
            if (sourceRefused || ctx.Edition.ErrorsRecorded != errors) _refusedCounters.Add(item);
        }
    }

    /// <summary>Announce a VARYING clause's data-name-1 as the data-name it is (§2023:8.3.2.2, the one declaration funnel), in the census of the
    /// source element of its entry: <paramref name="method"/>, or this element when null.</summary>
    private void DeclareCounterWord(OoMethodSymbol? method, Core.CobolWordContext word)
    {
        using var at = ctx.Edition.At(word);
        if (method is null) ctx.Data.Words.DeclareUserWord(word.GetText(), UserWordKind.DataName);
        else using (ctx.Data.Oo.EnterMethodDeclarations(method)) ctx.Data.Words.DeclareUserWord(word.GetText(), UserWordKind.DataName);
    }

    /// <summary>A VARYING clause's arithmetic-expression, bound in the scope of the element that declares <paramref name="item"/>'s entry with
    /// <paramref name="scope"/>'s counters nameable; a function it activates is carried as its own evaluation (<see cref="BoundPerEvaluationExpr"/>), as
    /// it is evaluated at each occurrence of each stage (§2023:13.18.64.4 GR3). Null when its binding was refused (reported).</summary>
    public BoundExpr? BindCounterExpr(Core.ArithmeticExpressionContext e, DataItem item, IReadOnlyList<VaryingCounterModel> scope)
    {
        int errors = ctx.Edition.ErrorsRecorded;
        var mark = host.Window.Mark;
        BoundExpr bound;
        using (ctx.Data.EnterEntryClauseOf(item))
        {
            if (!Decides(item, e, scope)) return null;   // a type declaration's expression that each entry of the type decides
            bound = InCounterScope(scope, () => host.Expr.BindExpr(e));
        }
        var carried = host.Window.AttachPerEvaluation(bound, mark);
        return ctx.Edition.ErrorsRecorded == errors ? carried : null;
    }

    /// <summary>The counters <paramref name="item"/>'s own VARYING clause declares: this element's declaration, or a container's for a GLOBAL
    /// record (<see cref="ValidationClauseBindings.CountersOf"/>). Empty when the entry wrote none.</summary>
    public IReadOnlyList<ValidateVaryingModel> CountersOf(DataItem item)
    {
        if (ctx.Data.State.Clauses.ValidationClausesOf(item) is not null) return ctx.Data.State.ValidationBindings.CountersOf(item);
        foreach (var container in ctx.Data.State.Inherited.ContainerValidationClauses)
            if (container.ClausesOf(item) is not null) return container.CountersOf(item);
        return [];
    }

    /// <summary>The counters a clause of <paramref name="item"/>'s entry may name (§2002:13.16.62.2 SR2: "This definition of data-name-1 may be
    /// referenced only within the current entry or a subordinate entry"): those of the entry and of every entry it is subordinate to, outermost
    /// first, so the lookup finds the nearest declaration of a spelling last (<c>ReportNames.VaryingCounterNamed</c>).</summary>
    public List<ValidateVaryingModel> CountersInScope(DataItem item)
    {
        var chain = new List<DataItem>();
        for (DataItem? x = item; x is not null; x = x.Parent) chain.Add(x);
        chain.Reverse();
        return [.. chain.SelectMany(CountersOf)];
    }

    /// <summary>Bind with <paramref name="counters"/> nameable (<see cref="ReferenceResolver.ReportSite"/>, the one scope a VARYING counter's
    /// reference is identified in; <c>ReportWriterBinder.VaryingExpr</c>, <c>PositionBinder</c>) for the span of the binding.</summary>
    public T InCounterScope<T>(IReadOnlyList<VaryingCounterModel> counters, Func<T> bind)
    {
        using var scope = ctx.InVaryingScope(counters.Count == 0 ? null : counters);
        return bind();
    }

    /// <summary>The DEFAULT and DESTINATION clauses <paramref name="item"/>'s entry wrote, and, for an entry a container declares (a GLOBAL
    /// record a contained program validates, §2023:13.18.27.4 GR2), that container's bindings
    /// (<see cref="InheritedGlobals.ContainerValidationClauses"/>, nearest first); null for this element's own entry.</summary>
    public (ValidationClauses? Clauses, ValidationClauseBindings? Container) ClausesOf(DataItem item)
    {
        if (ctx.Data.State.Clauses.ValidationClausesOf(item) is { } own) return (own, null);
        foreach (var container in ctx.Data.State.Inherited.ContainerValidationClauses)
            if (container.ClausesOf(item) is { } inherited) return (inherited, container);
        return (null, null);
    }
}
