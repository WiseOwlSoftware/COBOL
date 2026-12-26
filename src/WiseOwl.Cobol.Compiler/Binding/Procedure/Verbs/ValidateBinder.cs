// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.ReportSection;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE VALIDATE STATEMENT (§2023:14.9.50; ISO/IEC 1989:2002 §14.8.46; docs/rearchitecture/DESIGN-validate-facility.md). Each identifier-1 is resolved,
/// screened against the statement's syntax rules (§2023:14.9.50.3 SR1, SR2, SR4, SR5; SR3 in <see cref="BindStatuses"/>; SR6 is the
/// exception-checking PERFORM's, <c>EcBinder.ExceptionPerform</c>) and expanded at bind time into a <see cref="BoundValidate"/> over "the elements of the
/// operand" (GR2), as INITIALIZE expands into its stores. A statement naming several identifiers is one node per identifier-1 in a
/// <see cref="BoundImplicitSeries"/> (GR3), so a RESUME NEXT STATEMENT from a declarative lands at the next implicit VALIDATE.
/// <para>Stage one (GR6 a): each elementary item is checked for compatibility with its PICTURE, SIGN and USAGE through
/// the class condition the standard's own class tests define (§2023:8.8.4.4.4 GR3 n), b), e)), bound here as a <see cref="BoundClassCondition"/> so the
/// emitter renders the one condition renderer's answer. A table below identifier-1 is a loop over its occurrences (GR7 b); a part of the operand whose storage a cursor cannot reach is refused by
/// name (COBOL7363): a validation covering part of the operand would call a record valid that the standard calls invalid.</para>
/// <para>Stage two (GR6 b): an element whose entry wrote a DESTINATION clause (§2002:13.16.17) moves its content, or the default value
/// stage one established for it (§2002:13.16.16), to each identifier-1 of the clause. The clauses' operands are written in the data division and
/// resolved here, in the procedure phase: <see cref="ScreenClauses"/> asks every entry's syntax rules once, before any statement binds, and each
/// VALIDATE statement then binds the moves its operand's elements make.</para>
/// <para>Stage five (GR6 e): every entry whose VALIDATE-STATUS clause names an element of the operand (§2002:13.16.60), in data-division order, with
/// the elements it names marked in the walk (<see cref="ValidateStatusMark"/>) so the emitter keeps an indicator per occurrence of each.</para>
/// </summary>
internal sealed class ValidateBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The entries whose DEFAULT or DESTINATION clause <see cref="ScreenClauses"/> refused: reported there, once, and left out of every
    /// statement's stage two under the failed compile.</summary>
    private readonly HashSet<DataItem> _refusedClauses = new(ReferenceEqualityComparer.Instance);

    /// <summary>The entries whose VARYING clause <see cref="DeclareCounters"/> refused, for the copies of the clause (<see cref="SourceRefused"/>).</summary>
    private readonly HashSet<DataItem> _refusedCounters = new(ReferenceEqualityComparer.Instance);

    /// <summary>Every entry of this element that validation clauses describe, a TYPE DECLARATION's first and then each data item's, with the entry a
    /// TYPE or SAME AS clause copied before its copy (SAME AS may name a later entry): the order in which a fault of the clauses as written is
    /// reported where they are written, and not again at each copy (<see cref="SourceRefused"/>).</summary>
    private List<ValidationClauses> EntriesSourceFirst()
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
    private static bool SourceRefused(ValidationClauses clauses, HashSet<DataItem> refused)
    {
        for (var source = clauses.CopiedFrom; source is not null; source = source.CopiedFrom)
            if (refused.Contains(source.Item)) return true;
        return false;
    }

    /// <summary>An entry as a message about its clauses names it: its name, and for a member of a copied description the entry whose TYPE or SAME AS
    /// clause copied it (<see cref="DataItem.ViaReference"/>), the clause's own position being the declaration's.</summary>
    private string Subject(DataItem item) =>
        $"'{item.DisplayName}'" + (item.ReferenceSite is var site && !ReferenceEquals(site, item)
            ? $" (in the description '{site.DisplayName}' copies through its TYPE or SAME AS clause)"
            : ctx.Data.ClauseSyntax.ValidationOf(item) is { CopiedFrom: not null } ? " (whose TYPE or SAME AS clause copies the description)" : "");

    /// <summary>Whether <paramref name="item"/>'s entry decides what <paramref name="operand"/> names. A data item's always does. A TYPE DECLARATION's
    /// does when every name written in it is a member of the declaration or a counter of its VARYING clauses; any other name is one the entry that
    /// references the type supplies, the description being "coded in place" there (§2023:13.18.57.4 GR1), so each such entry is asked, and the
    /// declaration, which describes no storage (§2023:13.18.58.4 GR2), is not. Asked with the entry entered
    /// (<see cref="DataBinder.EnterEntryClauseOf"/>).</summary>
    private bool Decides(DataItem item, Antlr4.Runtime.ParserRuleContext operand, IReadOnlyList<VaryingCounterModel>? counters = null)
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

    /// <summary>⛔ THE ONE SCREEN OF THE DEFAULT AND DESTINATION CLAUSES (§2002:13.16.16.2, §2002:13.16.17.2), asked of every entry of
    /// the unit that wrote one, whether or not a VALIDATE statement reaches it: a syntax rule is about the entry, not about the statement that runs it.
    /// The MOVE validity each clause defines (DEFAULT SR2, DESTINATION SR1) is the MOVE statement's own screen, framed as the clause's implicit move
    /// (<see cref="MoveBinder.ScreenImplicitMove"/>); DEFAULT SR1 and DESTINATION SR2 and SR3 are COBOL9097. The VALIDATE-STATUS clause's rules are
    /// <see cref="ScreenStatus"/>'s, but SR4, which asks every VALIDATE statement of the group (<see cref="ScreenStatusOperands"/>).</summary>
    public void ScreenClauses()
    {
        int temps = ctx.Data.Temps.Clones.Count;
        DeclareCounters();
        if (ClausesAreSyntax) ScreenEntries();
        // The temporaries the screen made, which the operands, conditions and VARYING expressions of a GLOBAL entry read and write wherever a
        // contained program evaluates them (InheritStep.BridgeScreenTemps).
        if (ctx.Data.State.Clauses.ValidationClauseEntries.Any(c => c.Item.IsGlobalName))
            ctx.Data.State.ValidationBindings.RecordScreenTemps(ctx.Data.Temps.Clones.Skip(temps).Select(c => c.Temp));
    }

    /// <summary>Screen each entry's clauses (<see cref="ScreenClauses"/>), and bind a GLOBAL entry's operands for the programs this element
    /// contains as a statement of this element resolves them (<see cref="ResolveOperands"/>), with the evaluation their resolution stages.</summary>
    private void ScreenEntries()
    {
        foreach (var clauses in EntriesSourceFirst())
        {
            if (SourceRefused(clauses, _refusedClauses))
            {
                _refusedClauses.Add(clauses.Item);
                continue;
            }
            int errors = ctx.Edition.ErrorsRecorded;
            var mark = host.Window.Mark;
            // An entry's clause operands name what the source element that declares it sees: a method's entry its
            // method's items, an object's entry the object's, whichever method's statement later asks (each stage two enters the same scope),
            // and the VARYING counters of the entry and of the entries it is subordinate to (§2002:13.16.62.2 SR2).
            ClauseOperands? bound;
            using (ctx.Data.EnterEntryClauseOf(clauses.Item)) bound = InCounterScope(CountersInScope(clauses.Item), () => ScreenEntry(clauses));
            // A screen evaluates nothing: what its resolutions staged is each statement's own to bind.
            host.Window.DrainPerEvaluation(mark);
            if (ctx.Edition.ErrorsRecorded != errors) _refusedClauses.Add(clauses.Item);
            // A GLOBAL entry's operands, bound here in the scope of the element that declares it, for the programs it contains
            // (ValidationClauseBindings): they never resolve the clause's words in their own scope. They are resolved as a statement of this element
            // resolves them, and what that resolution stages is carried with them, for the contained program's statement to evaluate.
            else if (bound is not null && IsBoundForContained(clauses.Item))
            {
                var operands = ResolveOperands(clauses);
                var staged = host.Window.DrainPerEvaluation(mark) ?? [];
                if (operands is not null) ctx.Data.State.ValidationBindings.Record(clauses.Item, operands with { Staged = staged });
            }
        }
    }

    /// <summary>Whether a program this element contains may validate <paramref name="item"/>: a global name of the data division. A GLOBAL type
    /// declaration's entry is no operand of a VALIDATE statement (§2023:13.18.58.4 GR2).</summary>
    private static bool IsBoundForContained(DataItem item) => item.IsGlobalName && !DataForests.InTypeDeclaration(item);

    /// <summary>Whether the validation clauses are syntax of the edition in force. Where they are not, VersionConformancePass refuses each by its
    /// edition (COBOL0900; the binder reads that gate's verdict, never asks one), and no syntax rule of a clause is asked beside that refusal.</summary>
    private bool ClausesAreSyntax => !ctx.Edition.GateRefuses(Constructs.ValidationClauses2002);

    /// <summary>⛔ THE ONE DECLARATION OF A DATA DESCRIPTION ENTRY'S VARYING COUNTERS (§2002:13.16.62; §2023:13.18.64), one
    /// <see cref="ValidateVaryingModel"/> per data-name-1, in definition order, so an entry's enclosing counters are declared before its own. Each is
    /// entered as the declaration of its word, and the clause's syntax rules are asked once per entry, COBOL9097: SR1 (the entry contains an OCCURS
    /// clause), SR2 (data-name-1 "shall not be defined elsewhere in the source element, except as data-name-1 in another VARYING clause of an entry not
    /// subordinate to the subject of the current entry") and SR3 (no counter of the clause in its own arithmetic-expression-1). The expressions bind once
    /// here, with the counters of the entries above and of the clause in scope, so their faults are reported once, and the model keeps them for every
    /// VALIDATE statement, a contained program's included (<see cref="BindCounters"/>).</summary>
    private void DeclareCounters()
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
                ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                    $"{name} has a VARYING clause and no OCCURS clause; the entry containing the VARYING clause shall also contain an OCCURS clause "
                    + $"({Rule("§2002:13.16.62.2 SR1", "§2014:13.18.64.2 SR1", "§2023:13.18.64.3 SR1")})");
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
                    ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                        $"{name} has a VARYING clause whose data-name-1 '{counter}' {conflict}; data-name-1 shall not be defined elsewhere in the source "
                        + "element, except as data-name-1 in another VARYING clause of an entry not subordinate to the subject of the current entry "
                        + $"({Rule("§2002:13.16.62.2 SR2", "§2014:13.18.64.2 SR2", "§2023:13.18.64.3 SR2")})");
                var fromCtx = spec.FROM() is not null ? spec.arithmeticExpression(0) : null;
                var byCtx = spec.BY() is not null ? spec.arithmeticExpression(spec.FROM() is not null ? 1 : 0) : null;
                var declared = new ValidateVaryingModel
                {
                    Name = counter,
                    FromWords = fromCtx is null ? null : ReportGroupRules.WordsOf(fromCtx),
                    ByWords = byCtx is null ? null : ReportGroupRules.WordsOf(byCtx),
                    Uid = ctx.Data.TakeUid(),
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
                    ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                        $"{name} has a VARYING clause whose data-name-1 '{own.Name}' is referenced in arithmetic-expression-1 of the same clause; "
                        + "data-name-1 shall not be referenced in arithmetic-expression-1 of the same VARYING clause "
                        + $"({Rule("§2002:13.16.62.2 SR3", "§2014:13.18.64.2 SR3", "§2023:13.18.64.3 SR3")})");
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
    /// <paramref name="scope"/>'s counters nameable; a function it activates is carried as its own evaluation (<see cref="BoundUdfEvaluatedExpr"/>), as
    /// it is evaluated at each occurrence of each stage (§2023:13.18.64.4 GR3). Null when its binding was refused (reported).</summary>
    private BoundExpr? BindCounterExpr(Core.ArithmeticExpressionContext e, DataItem item, IReadOnlyList<VaryingCounterModel> scope)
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
    private IReadOnlyList<ValidateVaryingModel> CountersOf(DataItem item)
    {
        if (ctx.Data.State.Clauses.ValidationClausesOf(item) is not null) return ctx.Data.State.ValidationBindings.CountersOf(item);
        foreach (var container in ctx.Data.State.Inherited.ContainerValidationClauses)
            if (container.ClausesOf(item) is not null) return container.CountersOf(item);
        return [];
    }

    /// <summary>The counters a clause of <paramref name="item"/>'s entry may name (§2002:13.16.62.2 SR2: "This definition of data-name-1 may be
    /// referenced only within the current entry or a subordinate entry"): those of the entry and of every entry it is subordinate to, outermost
    /// first, so the lookup finds the nearest declaration of a spelling last (<c>ReportNames.VaryingCounterNamed</c>).</summary>
    private List<ValidateVaryingModel> CountersInScope(DataItem item)
    {
        var chain = new List<DataItem>();
        for (DataItem? x = item; x is not null; x = x.Parent) chain.Add(x);
        chain.Reverse();
        return [.. chain.SelectMany(CountersOf)];
    }

    /// <summary>Bind with <paramref name="counters"/> nameable (<see cref="ReferenceResolver.ReportSite"/>, the one scope a VARYING counter's
    /// reference is identified in; <c>ReportWriterBinder.VaryingExpr</c>, <c>PositionBinder</c>) for the span of the binding.</summary>
    private T InCounterScope<T>(IReadOnlyList<VaryingCounterModel> counters, Func<T> bind)
    {
        using var scope = ctx.InVaryingScope(counters.Count == 0 ? null : counters);
        return bind();
    }

    /// <summary>The counters <paramref name="child"/>'s VARYING clause declares, bound for one statement's loop over its occurrences
    /// (§2023:13.18.64.4 GR3): each expression with the established counters of the entries above it and the clause's own in scope. Null when one
    /// is refused (reported): its binding failed, it names a counter this statement does not establish, or the clause is a container's whose
    /// expression this stage does not carry into a contained program.</summary>
    private List<ValidateCounter>? BindCounters(DataItem child, Operand operand)
    {
        var counters = CountersOf(child);
        var bound = new List<ValidateCounter>(counters.Count);
        if (counters.Count == 0) return bound;
        bool container = ctx.Data.State.Clauses.ValidationClausesOf(child) is null;
        string phrase = $"the VARYING clause of '{child.DisplayName}'";
        foreach (var counter in counters)
        {
            var (_, fromCtx, byCtx) = ctx.Data.ClauseSyntax.VaryingCounters[counter];
            if (fromCtx is null && byCtx is null)
            {
                bound.Add(new ValidateCounter(counter.Local, counter.Name, null, null));
                continue;
            }
            BoundExpr? from = null, by = null;
            foreach (var (e, declared, isFrom) in new[] { (fromCtx, counter.From, true), (byCtx, counter.By, false) })
            {
                if (e is null) continue;
                if (declared is null) return null;   // its binding was refused where the entry is declared (reported there)
                BoundExpr x = declared;
                if (declared is BoundUdfEvaluatedExpr)
                {
                    // A function the expression activates is carried by each statement's own evaluation: bound again here, in the scope of the
                    // element that declares the entry. A contained program validating its container's GLOBAL record is not in that scope, and
                    // evaluates the expression as the container's screen bound it, with the activations it carries (ValidationClauseBindings).
                    if (!container)
                    {
                        if (BindCounterExpr(e, child, [.. CountersInScope(child.Parent!), .. counter.Group]) is not { } again) return null;
                        x = again;
                    }
                    operand.State.Activates = true;
                }
                // A reference to an element of the operand reads its default where stage one established one (§2023:13.18.17.4 GR1).
                if (ValidateDefaultReads.SubstituteValue(x, p => ReadOf(p, operand), out var unreached) is not { } read)
                {
                    UnbuiltDefault(operand, phrase, unreached);
                    return null;
                }
                if (isFrom) from = read; else by = read;
            }
            bound.Add(new ValidateCounter(counter.Local, counter.Name, from, by));
        }
        return bound;
    }

    /// <summary>The file whose record <paramref name="item"/> lies in, when the file's RECORD clause has the VARYING phrase with a DEPENDING phrase
    /// (§2023:14.9.50.4 GR8: identifier-1 that "references, in whole or in part, a record in the file section whose FD entry contains a RECORD clause
    /// with the VARYING phrase" is processed as though filled on the right by spaces). The record's length is then the DEPENDING item's content
    /// (§2023:13.18.43.4 GR13a). Without the DEPENDING phrase the record's length is its own description's, and the READ that delivers a shorter
    /// record already fills the record area with spaces (<c>RecordArea.Fit</c>), so nothing is left to fill; null then, and for a record of no file.</summary>
    private static FileModel? VaryingRecordFile(DataItem item)
    {
        var record = item.Root;
        return record.RecordOfFile is { Varying.DependingOperand: not null, VaryingDependingItem: not null } file ? file : null;
    }

    /// <summary>Screen one entry's clauses, and answer their operands as bound here (null when the subject has no place, under a refused
    /// declaration).</summary>
    private ClauseOperands? ScreenEntry(ValidationClauses clauses)
    {
        var item = clauses.Item;
        string name = Subject(item);
        // PRESENT WHEN SR1 asks the entry's description, not its storage, so a type declaration's own entry is screened too.
        if (clauses.PresentWhen is { } present)
        {
            using var at = ctx.Edition.At(present);
            // A strongly-typed group item: one of a strong type, or a type declaration's own STRONG entry (§2023:8.5.3.3).
            DataItem? strong = null;
            for (DataItem? x = item; x is not null; x = x.Parent) if (StrongTypeModel.DeclaredStrong(x)) strong = x;
            if (item.Level is 1 or 77)
                ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                    $"{name} is a level-{item.Level:00} entry and has a PRESENT WHEN clause; the PRESENT WHEN clause shall not be specified in a "
                    + $"data description entry that has a level number of 1 or 77 ({Rule("§2002:13.14.2 SR18", "§2014:13.16.2 SR20", "§2023:13.16.3 SR20")})");
            else if (strong is not null)
                ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                    $"{name} is {(ReferenceEquals(strong, item) ? "a strongly-typed group item" : "subordinate to a strongly-typed group item")} "
                    + "and has a PRESENT WHEN clause; the PRESENT WHEN clause shall not be specified for a strongly-typed group item or any item "
                    + $"subordinate to a strongly-typed group item ({Rule("§2002:13.16.39.2 SR1", "§2014:13.18.41.2 SR1", "§2023:13.18.41.3 SR1")})");
            else ScreenCondition(present.condition(), item);
        }
        // The subject as a sending or receiving operand: its first occurrence when it is a table element. The MOVE rules ask its class and
        // category, which every occurrence shares.
        if (SubjectPlace(item) is not { } subject) return null;
        BoundOperand? defaultSender = null;
        var receivers = new List<ClauseReceiver>();
        if (clauses.Default is { } d)
        {
            using var at = ctx.Edition.At(d);
            if (SubjectClassAdmits(subject, "a DEFAULT", Rule("§2002:13.16.16.2 SR1", "§2014:13.18.17.2 SR1", "§2023:13.18.17.3 SR1"))
                && Decides(item, d) && DefaultSender(d) is { } sender)
            {
                host.Move.ScreenImplicitMove(sender, [subject], ImplicitMovePhrase.ValidateDefault);
                defaultSender = sender;
            }
        }
        if (clauses.Destination is { } dest)
            foreach (var dref in dest.dataReference())
            {
                using var at = ctx.Edition.At(dref);
                if (!Decides(item, dref)) continue;
                if (host.Receiving.ResolveReceiving(dref) is not { } receiver) continue;   // reported by the resolver
                if (item.IsGlobalName && (receiver.Item is { IsGlobalName: false } ? receiver.Item.DisplayName : LocalNameInPositions(dref)) is { } local)
                    ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                        $"{name} is a global name and its DESTINATION clause names '{local}', which is not; if the subject of the "
                        + "entry is a global name, every data-name appearing in identifier-1 shall be a global name ("
                        + $"{Rule("§2002:13.16.17.2 SR3", "§2014:13.18.18.2 SR3", "§2023:13.18.18.3 SR3")})");
                if (StatusEntries().FirstOrDefault(e => IsWithin(e.Clauses.Item, receiver.Item)).Clauses is { } status)
                    ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                        $"{name} has a DESTINATION clause naming '{WrittenSource.Of(dref)}', and the entry of '{status.Item.DisplayName}' "
                        + $"{(ReferenceEquals(status.Item, receiver.Item) ? "" : "subordinate to it ")}contains a VALIDATE-STATUS clause; the data description "
                        + "entry for the data item referenced by identifier-1 or any data item subordinate to identifier-1 shall not contain a VALIDATE-STATUS "
                        + $"clause ({Rule("§2002:13.16.17.2 SR2", "§2014:13.18.18.2 SR2", "§2023:13.18.18.3 SR2")})");
                host.Move.ScreenImplicitMove(new BoundFieldOperand(subject), [receiver], ImplicitMovePhrase.ValidateDestination);
                receivers.Add(new ClauseReceiver(receiver, WrittenSource.Of(dref)));
            }
        if (clauses.Class is { } classClause)
        {
            using var at = ctx.Edition.At(classClause);
            if (!IsCharacterClass(subject))
                ctx.Edition.Error(DiagnosticCatalog.ContentValidationRule,
                    $"{name} has a CLASS clause and is of class "
                    + $"{(StrongTypeModel.IsStrongGroup(item) ? "its type-name" : OperandClass.ClassOfPlace(subject) is { } c ? OperandClass.Name(c) : "none of the classes")}; "
                    + "the subject of the entry shall be of class alphabetic, alphanumeric, or national "
                    + $"({Rule("§2002:13.16.11.2 SR1", "§2014:13.18.11.2 SR1", "§2023:13.18.11.3 SR1")})");
            else if (ClassTest(classClause.validateClassOperand(), new BoundFieldOperand(ViewPlace(subject, ClassViewOf(subject)))) is { } test)
                ctx.Data.State.ValidationBindings.RecordClassTest(item, test);
        }
        foreach (var invalid in clauses.Invalid)
        {
            var condition = invalid.condition();
            using var at = ctx.Edition.At(condition);
            if (SubjectClassAdmits(subject, "an INVALID", Rule("§2002:13.16.29.2 SR1", "§2014:13.18.31.2 SR1", "§2023:13.18.31.3 SR1")))
                ScreenCondition(condition, item);
        }
        ScreenContentEntries(clauses);
        var statusSenders = ScreenStatus(clauses, subject);
        return new ClauseOperands(defaultSender, receivers, statusSenders);
    }

    /// <summary>The syntax rules of the entry's VALIDATE-STATUS clauses (§2002:13.16.60.2; §2023:13.18.62.3), COBOL9097 each, and the clauses as read
    /// (<see cref="ValidateStatusFacts"/>), recorded for every VALIDATE statement when every clause is clean: SR1 the move of literal-1 or
    /// identifier-1 into the subject, SR2 no zero-length literal-1, SR3 no OCCURS DEPENDING at or above the entry, SR5 to SR8 each identifier-2
    /// (<see cref="ScreenStatusTarget"/>), and the ON phrase's choice indicators (§2023:5.2.6.4: "any single alternative shall be specified only
    /// once"). SR4 asks every VALIDATE statement of the group, so each identifier-2 is recorded for it (<see cref="ScreenStatusOperands"/>). The
    /// senders as bound here.</summary>
    private List<ClauseSender> ScreenStatus(ValidationClauses clauses, Place subject)
    {
        var senders = new List<ClauseSender>(clauses.Status.Count);
        if (clauses.Status.Count == 0) return senders;
        var item = clauses.Item;
        string name = Subject(item);
        bool clean = true;
        DataItem? odo = null;
        for (DataItem? x = item; x is not null; x = x.Parent) if (x.OccursSpec?.DependingOperand is not null) odo = x;
        if (odo is not null)
        {
            using var at = ctx.Edition.At(clauses.Status[0]);
            using var atPhrase = ctx.Edition.At(odo.OccursSpec!.DependingAt);
            ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                $"{name} has a VALIDATE-STATUS clause and {(ReferenceEquals(odo, item) ? "its entry contains" : $"is subordinate to '{odo.DisplayName}', whose entry contains")} "
                + "an OCCURS clause with the DEPENDING phrase; the entry containing the VALIDATE-STATUS clause shall not contain or be subordinate to an OCCURS "
                + $"clause with the DEPENDING phrase ({Rule("§2002:13.16.60.2 SR2", "§2014:13.18.62.2 SR3", "§2023:13.18.62.3 SR3")})");
            clean = false;
        }
        var facts = new List<ValidateStatusFacts>(clauses.Status.Count);
        foreach (var status in clauses.Status)
        {
            using var at = ctx.Edition.At(status);
            var on = ValidateStatusStages.None;
            foreach (var stage in status.validateStatusStage())
            {
                var named = stage.nnFormat1 is not null ? ValidateStatusStages.Format
                    : stage.nnContent1 is not null ? ValidateStatusStages.Content
                    : ctx.CobolWords.Is(stage.GetText(), "RELATION") ? ValidateStatusStages.Relation   // a context-sensitive word (§2023:8.10)
                    : ValidateStatusStages.None;
                if (named == ValidateStatusStages.None)
                {
                    ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                        $"the ON phrase of the VALIDATE-STATUS clause of {name} names '{stage.GetText()}'; it names FORMAT, CONTENT or RELATION "
                        + $"({Rule("§2002:13.16.60.1", "§2014:13.18.62.1", "§2023:13.18.62.2")})");
                    clean = false;
                }
                else if ((on & named) != 0)
                {
                    ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                        $"the ON phrase of the VALIDATE-STATUS clause of {name} names {stage.GetText().ToUpperInvariant()} twice; one or more of the "
                        + "alternatives contained within the choice indicators shall be specified, but any single alternative shall be specified only once "
                        + $"({EditionInfo.Designated(ctx.Edition.Edition.ChoiceIndicatorRule)})");
                    clean = false;
                }
                on |= named;
            }
            if (status.refDataReference1 is { } identifier && !Decides(item, identifier)) clean = false;   // each entry of the type is asked
            else if (StatusSender(status) is not { } sender) clean = false;   // reported by the resolver
            else
            {
                // A rule of literal-1 or identifier-1 is reported at it, not at the clause.
                using var atSender = ctx.Edition.At(status.sendingOperand());
                if (sender is BoundStringLiteral { IsZeroLength: true } && ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.ZeroLengthLiteral2014))
                {
                    ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                        $"the VALIDATE-STATUS clause of {name} specifies a zero-length literal-1; literal-1 shall not be a zero-length literal "
                        + $"({EditionInfo.Designated(ctx.Edition.Edition.CiteFrom2014("§2014:13.18.62.2 SR2", "§2023:13.18.62.3 SR2"))})");
                    clean = false;
                }
                else
                {
                    host.Move.ScreenImplicitMove(sender, [subject], ImplicitMovePhrase.ValidateStatus);
                    senders.Add(new ClauseSender(sender, []));
                }
            }
            var targets = new List<ValidateStatusFor>();
            foreach (var dref in status.dataReference())
            {
                using var atTarget = ctx.Edition.At(dref);
                if (Decides(item, dref) && ScreenStatusTarget(item, dref) is { } target) targets.Add(target);
                else clean = false;
            }
            facts.Add(new ValidateStatusFacts(status.NO() is null, on, targets));
        }
        if (clean) ctx.Data.State.ValidationBindings.RecordStatus(item, facts);
        return senders;
    }

    /// <summary>One identifier-2 of a VALIDATE-STATUS clause of <paramref name="subject"/>'s entry against §2002:13.16.60.2 SR4 to SR7
    /// (§2023:13.18.62.3 SR5 to SR8), and recorded for SR4 (§2023:13.18.62.3 SR4), which the whole group answers. Null when refused (reported).</summary>
    private ValidateStatusFor? ScreenStatusTarget(DataItem subject, Core.DataReferenceContext dref)
    {
        string name = Subject(subject), written = WrittenSource.Of(dref);
        string Says(string why) => $"{name} has a VALIDATE-STATUS clause whose FOR phrase names '{written}'; {why}";
        if (ctx.Refs.ResolveTableOperand(dref) is not { } named) return null;   // reported by the resolver
        var item = named.Item;
        if (named.IsReferenceModified)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                Says($"identifier-2 shall not be reference modified ({Rule("§2002:13.16.60.2 SR4", "§2014:13.18.62.2 SR5", "§2023:13.18.62.3 SR5")})"));
            return null;
        }
        int arity = item.SubscriptArity, subjectArity = subject.SubscriptArity;
        Place? place = named.SubscriptCount > 0 || arity == 0 ? host.Operand.ResolveSending(dref).PlaceOrReported(ctx.Edition) : SubjectPlace(item);
        if (place is null) return null;   // reported by the resolver
        // SR4 of a level 66 entry is settled here: no VALIDATE statement may reference one (§2023:14.9.50.3 SR4), and its level-number states
        // no hierarchy (§2023:8.5.1.3.2: entries "introduced by a RENAMES clause" have "no true concept of level"), so it is subordinate to nothing.
        if (place.NamedItem.Level == 66)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                Says("it is a level 66 entry, which no VALIDATE statement may reference "
                    + $"({Rule("§2002:14.8.46.2 SR4", "§2014:14.9.46.2 SR4", "§2023:14.9.50.3 SR4")}) and which is subordinate to no item; the data item referenced by "
                    + $"identifier-2 shall be the operand of a VALIDATE statement, or shall be subordinate to such an item ({Rule("§2002:13.16.60.2 SR3", "§2014:13.18.62.2 SR4", "§2023:13.18.62.3 SR4")})"));
            return null;
        }
        if (OperandClass.ClassOfPlace(place) is { } cls and (Table2Class.Index or Table2Class.MessageTag or Table2Class.Object or Table2Class.Pointer))
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                Says($"it is of class {OperandClass.Name(cls)}, and identifier-2 shall not be of class index, "
                    + $"{(ctx.Edition.Edition.Cite("", "message-tag, ", y2002: "", y2014: ""))}object, or pointer "
                    + $"({Rule("§2002:13.16.60.2 SR5", "§2014:13.18.62.2 SR6", "§2023:13.18.62.3 SR6")})"));
            return null;
        }
        string subscripts = Rule("§2002:13.16.60.2 SR6", "§2014:13.18.62.2 SR7", "§2023:13.18.62.3 SR7");
        IReadOnlyList<long>? literals = null;
        if (arity == 0)
        {
            if (subjectArity > 0)
            {
                ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                    Says($"it is subject to no OCCURS clause, so the VALIDATE-STATUS clause shall not be specified in an entry that is subject to any OCCURS clause ({subscripts})"));
                return null;
            }
        }
        else if (subjectArity == 0)
        {
            var positions = named.SubscriptCount == arity ? PlaceCursor.OccurrencePositions(place) : null;
            if (positions is null || positions.Count != arity || positions.Any(p => p is not PositionConstant))
            {
                ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                    Says($"the entry is subject to no OCCURS clause, so identifier-2 shall be subscripted, the number of subscripts shall be the same as the number "
                        + $"of nested OCCURS clauses to which the data item referenced by identifier-2 is subject ({arity}), and only literal subscripts may be "
                        + $"specified ({subscripts})"));
                return null;
            }
            literals = positions.Select(p => ((PositionConstant)p).Value).ToList();
        }
        else
        {
            var levels = item.SubscriptLevels();
            var subjectLevels = subject.SubscriptLevels();
            if (named.SubscriptCount > 0 || arity != subjectArity
                || Enumerable.Range(0, arity).Any(d => levels[d].Occurs is not { } n || subjectLevels[d].Occurs != n))
            {
                ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                    Says("the entry is subject to an OCCURS clause, so identifier-2 shall not be subscripted, and the data item it references and the subject "
                        + "of the entry shall both be subject to the same number of OCCURS clauses with equal numbers of occurrences in the corresponding OCCURS "
                        + $"clauses ({subscripts})"));
                return null;
            }
        }
        if (item.IsGlobalName && !subject.IsGlobalName)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                Says($"it is a global name, so the subject of the entry shall be global ({Rule("§2002:13.16.60.2 SR7", "§2014:13.18.62.2 SR8", "§2023:13.18.62.3 SR8")})"));
            return null;
        }
        // A type declaration's clause names no operand of a statement; each copy of it does.
        if (!DataForests.InTypeDeclaration(subject)) ctx.Data.State.ValidationBindings.RecordOperandRule(new ValidateStatusOperandRule(item, ctx.Edition, ctx.Edition.Cursor,
            Says($"no VALIDATE statement of the compilation group references it or an item it is subordinate to; the data item referenced by identifier-2 "
                + $"shall be the operand of a VALIDATE statement, or shall be subordinate to such an item ({Rule("§2002:13.16.60.2 SR3", "§2014:13.18.62.2 SR4", "§2023:13.18.62.3 SR4")})")));
        return new ValidateStatusFor(item, literals);
    }

    /// <summary>§2023:13.18.62.3 SR4 over the whole compilation group, once every element's VALIDATE statements are bound: each identifier-2 a
    /// VALIDATE-STATUS clause names (<see cref="ValidationClauseBindings.OperandRules"/>) shall be the operand of a VALIDATE statement or subordinate to
    /// one (<see cref="ValidationClauseBindings.Validated"/>), in whichever element of the group the statement is written: a GLOBAL entry's clause may
    /// name an item that only a contained program validates. COBOL9097 for each that none reaches.</summary>
    internal static void ScreenStatusOperands(IReadOnlyList<ValidationClauseBindings> elements)
    {
        var validated = new HashSet<DataItem>(elements.SelectMany(e => e.Validated), ReferenceEqualityComparer.Instance);
        foreach (var bindings in elements)
            foreach (var rule in bindings.OperandRules)
            {
                bool reached = false;
                for (DataItem? x = rule.Target; x is not null && !reached; x = x.Parent) reached = validated.Contains(x);
                if (reached) continue;
                using var at = rule.Edition.At(rule.At);
                rule.Edition.Error(DiagnosticCatalog.ValidationClauseRule, rule.Message);
            }
    }

    /// <summary>The VALIDATE-STATUS clause's literal-1 or identifier-1 (§2002:13.16.60.3 GR4) as a sending operand; null for an identifier the resolver
    /// reported. A constant-name or symbolic-character stands where literal-1 does (§2023:13.10.3 SR2), asked first, as <see cref="DefaultSender"/> asks.</summary>
    private BoundOperand? StatusSender(Core.ValidateStatusClauseContext s)
    {
        return SenderOf(s.sendingOperand(), "a VALIDATE-STATUS clause's sending operand");
    }

    /// <summary>Literal-1 or identifier-1 of a DEFAULT or VALIDATE-STATUS clause, identifier-1 being a sending operand of the MOVE the clause makes (§2023:13.18.17.3 SR2), classified
    /// as every procedure operand is (<c>OperandBinder.ClassifyBareReference</c>): a VARYING counter of the entry or of an entry above it in scope
    /// (§2023:13.18.64.4 GR4 NOTE: "as a source data item ... or as part of the identifier in the DEFAULT clause"), a constant-name or symbolic-character
    /// standing for a literal (§2023:13.10.3 SR2), a register, the data item the reference resolves to, or the temporary item of any other identifier format. An index-name
    /// is no MOVE sending operand (§2023:13.18.38.3 SR7). Null when the reference is refused (reported).</summary>
    private BoundOperand? SenderOf(Core.SendingOperandContext? operand, string where)
    {
        if (operand is null) return null;
        using var at = ctx.Edition.At(operand);
        var sender = host.SendingId.Bind(operand, where);
        if (host.Operand.ScreenIndexNameOperand(sender, WrittenSource.Of(operand), where)) return null;
        return sender is BoundOperandError ? null : sender;
    }

    /// <summary>The entries that contain VALIDATE-STATUS clauses a VALIDATE statement of this element can reach, in data-division order: this element's
    /// own (but one whose clauses <see cref="ScreenClauses"/> refused), then each containing program's GLOBAL ones, nearest first, each with the bindings
    /// of the element that declares it (null for this element's own) and the clauses as its screen read them.</summary>
    private IEnumerable<(ValidationClauses Clauses, ValidationClauseBindings? Container, IReadOnlyList<ValidateStatusFacts> Facts)> StatusEntries()
    {
        var own = ctx.Data.State.ValidationBindings;
        foreach (var clauses in ctx.Data.State.Clauses.ValidationClauseEntries)
            if (clauses.Status.Count > 0 && !_refusedClauses.Contains(clauses.Item)) yield return (clauses, null, own.StatusOf(clauses.Item));
        foreach (var container in ctx.Data.State.Inherited.ContainerValidationClauses)
            foreach (var clauses in container.Entries)
                if (clauses.Status.Count > 0 && clauses.Item.IsGlobalName) yield return (clauses, container, container.StatusOf(clauses.Item));
    }

    /// <summary>The syntax rule the DEFAULT (§2002:13.16.16.2 SR1) and INVALID (§2002:13.16.29.2 SR1) clauses share: "The subject of the entry shall
    /// not be of class index, object, or pointer"; §2023:13.18.17.3 SR1 and §2023:13.18.31.3 SR1 name message-tag too, a class only the 2023 edition
    /// defines. False, reported (COBOL9097), when <paramref name="subject"/> is of one of them; <paramref name="clause"/> names the clause with its
    /// article.</summary>
    private bool SubjectClassAdmits(Place subject, string clause, string rule)
    {
        if (OperandClass.ClassOfPlace(subject) is not ({ } cls and (Table2Class.Index or Table2Class.MessageTag or Table2Class.Object or Table2Class.Pointer)))
            return true;
        ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
            $"{Subject(subject.Item)} is of class {OperandClass.Name(cls)} and has {clause} clause; the subject of the entry shall not be of class "
            + ctx.Edition.Edition.Cite("", "index, message-tag, object, or pointer", y2002: "index, object, or pointer", y2014: "index, object, or pointer")
            + $" ({rule})");
        return false;
    }

    /// <summary>Whether the item at <paramref name="p"/> is "of class alphabetic, alphanumeric, or national", the classes a CLASS clause may be
    /// written for (§2002:13.16.11.2 SR1, §2014:13.18.11.2 SR1, §2023:13.18.11.3 SR1) and so the classes this stage checks: the class lattice's
    /// answer read through its Table 2 class column (<see cref="ItemClass.TableTwoClass"/>), so a numeric-edited item is of class
    /// alphanumeric when its usage is display and of class national when its usage is national (§2002:8.5.2 Table 3; §2023:8.5.2.1 Table 2).
    /// A strongly-typed group's class is its type-name ("Both the class and the category of a strongly-typed group item are the type-name",
    /// §2023:8.5.2.1), where the lattice answers alphanumeric for a function argument alone.</summary>
    private static bool IsCharacterClass(Place p) => !StrongTypeModel.IsStrongGroup(p.Item)
        && OperandClass.ClassOfPlace(p) is { } cls
        && ItemClass.TableTwoClass(cls) is Table2Class.Alphabetic or Table2Class.Alphanumeric or Table2Class.National;

    /// <summary>Whether a CLASS test reads the item at <paramref name="p"/> as itself: an item whose category every class test admits as
    /// identifier-1, of class alphabetic, alphanumeric or national and not numeric-edited. A numeric-edited item is of class alphanumeric or
    /// national (<see cref="IsCharacterClass"/>), but the class condition refuses ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, class-name-1
    /// and BOOLEAN over category numeric-edited (§2002:8.8.4.1.3.2 SR4 and SR5, §2014:8.8.4.1.3.2 SR4 and SR5, §2023:8.8.4.4.3 SR4 and SR5),
    /// while the CLASS clause checks "each character of the value of the data item" (§2002:13.16.11.3 GR3), so such an item is checked on its
    /// characters, as NUMERIC already reads them for every category but numeric (§2002:8.8.4.1.3.3 GR2a2).</summary>
    private static bool IsReadAsItself(Place p) => !StrongTypeModel.IsStrongGroup(p.Item)
        && OperandClass.ClassOfPlace(p) is Table2Class.Alphabetic or Table2Class.Alphanumeric or Table2Class.National;

    /// <summary>The view a CLASS test reads of an item of usage display or national (<see cref="IsReadAsItself"/>).</summary>
    private static ClassView ClassViewOf(Place p) => IsReadAsItself(p) ? ClassView.Item : ClassView.Characters;

    /// <summary>The place a CLASS test reads at <paramref name="at"/> through <paramref name="view"/>: the item, or a reference-modified view of its
    /// whole storage, which is of class and category alphanumeric, or national when the usage is national (§2002:8.4.2.3.3 GR6).</summary>
    private static Place ViewPlace(Place at, ClassView view) => view is ClassView.Characters ? new RefModPlace(at, new PositionConstant(1), null) : at;

    /// <summary>The class test the CLASS clause's operand names (§2002:13.16.11.3 GR3: each character is checked "as described in 8.8.4.1.3,
    /// Class condition"), over <paramref name="subject"/>: the class condition's own binder, so its operand rules (§2023:8.8.4.4.3) and the
    /// class-name and alphabet-name resolution are the class condition's. Null when the binder refused it (reported).</summary>
    private BoundCondition? ClassTest(Core.ValidateClassOperandContext operand, BoundOperand subject)
    {
        var classes = host.Cond.Class;
        char? kind = operand.NUMERIC() is not null ? ClassConditionModel.Numeric
            : operand.ALPHABETIC() is not null ? ClassConditionModel.Alphabetic
            : operand.ALPHABETIC_LOWER() is not null ? ClassConditionModel.AlphabeticLower
            : operand.ALPHABETIC_UPPER() is not null ? ClassConditionModel.AlphabeticUpper
            : operand.BOOLEAN() is not null ? ClassConditionModel.Boolean
            : null;
        int errors = ctx.Edition.ErrorsRecorded;
        BoundCondition test;
        if (kind is { } k)
        {
            classes.CheckClassConditionOperand(subject, k);
            test = new BoundClassCondition(subject, k, Negated: false);
        }
        else test = classes.BindUserWordClassCondition(operand.cobolWord(), not: false, () => subject);   // alphabet-name-1 or class-name-1
        return ctx.Edition.ErrorsRecorded == errors ? test : null;
    }

    /// <summary>A class test bound over one subject, asked of another: the CLASS clause's test (<see cref="ValidationClauseBindings.ClassTestOf"/>)
    /// over an element of the operand, or over the default value stage one holds for it. A partial function over the open condition root: its
    /// arms are the three nodes <see cref="ClassTest"/> binds, the only conditions <see cref="ValidationClauseBindings.RecordClassTest"/> holds.</summary>
    private static BoundCondition ClassTestOn(BoundCondition test, Place at) => test switch
    {
        BoundClassCondition c => c with { Operand = new BoundFieldOperand(at) },
        BoundUserClassCondition c => c with { Operand = new BoundFieldOperand(at) },
        BoundCodedSetClassCondition c => c with { Operand = new BoundFieldOperand(at) },
        _ => throw new InvalidOperationException($"a CLASS clause bound to {test.GetType().Name}, which is no class test"),
    };

    /// <summary>The syntax rules of the content-validation entries that follow one entry (§2002:13.16.61.2 format 5): SR27, the VALID phrase and
    /// the INVALID phrase not both for one conditional variable, and the WHEN phrase's condition-1, bound once here in the scope of the element
    /// that declares the entry so its faults are reported once (each statement binds it again, <see cref="ContentChecksOf"/>).</summary>
    private void ScreenContentEntries(ValidationClauses clauses)
    {
        var entries = clauses.ContentEntries;
        if (entries.Count == 0) return;
        if (entries.FirstOrDefault(e => e.Valid != entries[0].Valid) is { } other)
        {
            using var at = ctx.Edition.At(other.Values.DeclaredAt);
            ctx.Edition.Error(DiagnosticCatalog.ContentValidationRule,
                $"{Subject(clauses.Item)} is followed by content-validation entries with the VALID phrase and with the INVALID phrase; the VALID "
                + "phrase and the INVALID phrase shall not both be specified for the same conditional variable "
                + $"({Rule("§2002:13.16.61.2 SR27", "§2014:13.18.63.2 SR30", "§2023:13.18.63.3 SR37")})");
        }
        foreach (var entry in entries)
            if (entry.When is { } when)
            {
                using var at = ctx.Edition.At(when);
                ScreenCondition(when, clauses.Item);
            }
    }

    /// <summary>Bind one condition an entry writes (PRESENT WHEN's condition-2, INVALID's or a content-validation entry's WHEN phrase's
    /// condition-1), in the scope the screen entered, so its faults are reported once, here: each statement of this element binds it again
    /// (<see cref="BindWhen"/>), for the functions it activates at each evaluation. A GLOBAL entry's condition is recorded as bound here for the
    /// programs this element contains (<see cref="ValidationClauseBindings.TryCondition"/>), which evaluate the container's condition and never
    /// resolve its words in their own scope, with the activations it stages (a <see cref="BoundUdfEvaluated"/>), which those programs run at each
    /// evaluation as this element's statements do.</summary>
    private void ScreenCondition(Core.ConditionContext condition, DataItem item)
    {
        if (!Decides(item, condition)) return;
        int errors = ctx.Edition.ErrorsRecorded;
        var mark = host.Window.Mark;
        var bound = host.Cond.BindCondition(condition);   // reported by the condition binder
        var taken = host.Window.DrainPerEvaluation(mark);
        if (ctx.Edition.ErrorsRecorded == errors && IsBoundForContained(item))
            ctx.Data.State.ValidationBindings.RecordCondition(item, condition, taken is null ? bound : new BoundUdfEvaluated(taken, bound));
    }

    /// <summary>The first data-name or index-name written in a subscript or a reference modifier of <paramref name="dref"/> that is not a
    /// global name, or null: §2002:13.16.17.2 SR3's "every data-name appearing in identifier-1" covers those words as well as the item
    /// identifier-1 names (whose qualifiers are its ancestors, global with it, §2023:8.4.6.2.2).</summary>
    private string? LocalNameInPositions(Core.DataReferenceContext dref) =>
        NamesInPositions(dref).Where(n => !n.Item.IsGlobalName).Select(n => n.Name).FirstOrDefault();

    /// <summary>Each data-name or index-name written in a subscript or a reference modifier of <paramref name="dref"/>, with the item it
    /// names (an index-name's table). Each word is identified with the qualifiers written after it, through the probing resolver (the
    /// reference's own resolution reported any fault).</summary>
    private IEnumerable<(string Name, DataItem Item)> NamesInPositions(Core.DataReferenceContext dref)
    {
        var names = ctx.Refs.Prober.Names;
        foreach (var suffix in dref.dataReferenceSuffix())
        {
            var parts = new List<Antlr4.Runtime.ParserRuleContext>();
            if (suffix.subscriptPart() is { } subscripts) parts.Add(subscripts);
            if (suffix.refModPart() is { } refMod) parts.Add(refMod);
            if (suffix.qualification() is { } q) { parts.AddRange(q.subscriptPart()); parts.AddRange(q.refModPart()); }
            foreach (var part in parts)
            {
                var tokens = ParseTreeWalk.SelfAndDescendants(part).OfType<Antlr4.Runtime.Tree.ITerminalNode>().Select(t => t.Symbol).ToList();
                for (int i = 0; i < tokens.Count; i++)
                {
                    if (!WrittenListReader.IsNameToken(tokens[i])) continue;
                    var written = WrittenQualifiedName.Of(tokens, i, WrittenListReader.IsNameToken, out int last);
                    if (names.DataItemNamed(written) is { } named) yield return (named.CobolName ?? "FILLER", named);
                    else if (names.ResolveIndexName(written, tokens[i]) is { Outcome: IndexRefOutcome.Resolved, Decl: { } index })
                        yield return (index.Name, index.Table);
                    i = last;
                }
            }
        }
    }

    /// <summary>The DEFAULT and DESTINATION clauses <paramref name="item"/>'s entry wrote, and, for an entry a container declares (a GLOBAL
    /// record a contained program validates, §2023:13.18.27.4 GR2), that container's bindings
    /// (<see cref="InheritedGlobals.ContainerValidationClauses"/>, nearest first); null for this element's own entry.</summary>
    private (ValidationClauses? Clauses, ValidationClauseBindings? Container) ClausesOf(DataItem item)
    {
        if (ctx.Data.State.Clauses.ValidationClausesOf(item) is { } own) return (own, null);
        foreach (var container in ctx.Data.State.Inherited.ContainerValidationClauses)
            if (container.ClausesOf(item) is { } inherited) return (inherited, container);
        return (null, null);
    }

    /// <summary>The operands of <paramref name="clauses"/> for one VALIDATE statement. For this element's own entry they are resolved here, once
    /// per statement (<see cref="OperandState.Operands"/>), in the scope of the source element that declares the entry. Each DESTINATION receiver
    /// is identified at its store (<c>ReceivingOperandBinder.ResolveReceivingAtStore</c>; §2023:14.9.25.4 GR1, the rules of the MOVE statement the clause
    /// makes, §2023:13.18.18.4 GR1), so a subscript lowered to a temporary reads the VARYING counter of the occurrence being distributed and every
    /// store stage two made before it. Each identification is kept with its operand and placed where the statement identifies it, its references to
    /// elements of the operand reading their defaults (§2023:13.18.17.4 GR1): a DESTINATION receiver's at its store
    /// (<see cref="ReceiversOf"/>), the DEFAULT identifier's in the steps that fill its default (<see cref="ClauseOperands.DefaultIdentification"/>),
    /// which run at each occurrence where it names a counter, and a VALIDATE-STATUS identifier's ahead of its move (<see cref="BindStatuses"/>). For a container's entry they are the
    /// operands the container bound in its own scope (<see cref="ValidationClauseBindings"/>): the clause's words
    /// name what the container sees, a local item of the container or one this program re-declares, and are never resolved here. Null when
    /// the operands are refused (reported here) or were reported by their resolution.</summary>
    private ClauseOperands? OperandsOf(ValidationClauses clauses, ValidationClauseBindings? container, Operand operand)
    {
        var item = clauses.Item;
        string name = item.DisplayName;
        if (container is not null)
        {
            if (operand.State.Operands.TryGetValue(item, out var carried)) return carried;
            if (!container.TryBound(item, out var bound))
            {
                // The container's screen refused the clause, under the failed compile; nothing else leaves a GLOBAL entry's clause unbound.
                if (!ctx.Edition.HasErrors)
                    throw new InvalidOperationException($"the clauses of the GLOBAL entry '{name}' were not bound by the program that declares it");
                return null;
            }
            // What the operands' resolution staged is this statement's, as it is a statement's of the container (ResolveOperands).
            ctx.Data.Procedure.PendingPreOps.AddRange(bound.Staged);
            operand.State.Operands[item] = bound;
            return bound;
        }
        if (operand.State.Operands.TryGetValue(item, out var resolved)) return resolved;
        resolved = ResolveOperands(clauses);
        operand.State.Operands[item] = resolved;
        return resolved;
    }

    /// <summary>The operands of <paramref name="clauses"/> as a statement of this element resolves them (<see cref="OperandsOf"/>), in the scope of
    /// the source element that declares the entry. Null when they were reported by their resolution.</summary>
    private ClauseOperands? ResolveOperands(ValidationClauses clauses)
    {
        var item = clauses.Item;
        // The VARYING counters of the entry and the entries above it are nameable (a subscript of a DESTINATION receiver or of the DEFAULT identifier,
        // §2023:13.18.64.4 GR4 NOTE): the statement establishes each, for a table it walks (ValidateLoop) or one identifier-1 pins (ValidatePinned).
        var counters = CountersInScope(item);
        using var declaring = ctx.Data.EnterEntryClauseOf(item);   // the entry's own element's names, as ScreenClauses resolved them
        return InCounterScope(counters, () =>
        {
            var receivers = new List<ClauseReceiver>();
            foreach (var dref in clauses.Destination?.dataReference() ?? [])
            {
                var (receiver, steps) = host.Window.Capture(() => host.Receiving.ResolveReceiving(dref));
                if (receiver is null) return null;   // reported by ScreenClauses' resolution
                receivers.Add(new ClauseReceiver(receiver, WrittenSource.Of(dref)) { Identification = steps ?? [] });
            }
            BoundOperand? sender = null;
            List<BoundStatement>? identification = null;
            if (clauses.Default is { } d && !IsNone(d) && ((sender, identification) = host.Window.Capture(() => DefaultSender(d))).sender is null)
                return null;   // reported by ScreenClauses
            var statusSenders = new List<ClauseSender>(clauses.Status.Count);
            foreach (var status in clauses.Status)
            {
                var (statusSender, steps) = host.Window.Capture(() => StatusSender(status));
                if (statusSender is null) return null;   // reported by ScreenClauses
                statusSenders.Add(new ClauseSender(statusSender, steps ?? []));
            }
            return new ClauseOperands(sender, receivers, statusSenders) { DefaultIdentification = identification ?? [] };
        });
    }

    /// <summary>The rule the edition in force numbers, designated for a message (the facility begins at 2002, so no 1985 rule exists).</summary>
    private string Rule(string y2002, string y2014, string y2023) =>
        EditionInfo.Designated(ctx.Edition.Edition.Cite("", y2023, y2002: y2002, y2014: y2014));

    /// <summary>The subject of an entry as an operand: the item, at occurrence 1 of every table it lies in.</summary>
    private Place? SubjectPlace(DataItem item) =>
        ctx.Refs.Places.PlaceForItem(item, [.. Enumerable.Repeat<Position>(new PositionConstant(1), item.SubscriptArity)]);

    /// <summary>The DEFAULT clause's explicit value (§2002:13.16.16.3 GR2): literal-1, or identifier-1 as a sending operand; null for DEFAULT NONE
    /// (GR4, "NONE" being a context-sensitive word of the clause, §2023:8.10) and for an identifier the resolver reported.</summary>
    private BoundOperand? DefaultSender(Core.ValidateDefaultClauseContext d)
    {
        if (IsNone(d)) return null;
        return SenderOf(d.sendingOperand(), "a DEFAULT clause's sending operand");
    }

    /// <summary>DEFAULT NONE (§2002:13.16.16.1), whose NONE the grammar reads as the clause's keyword (§2023:8.10).</summary>
    private static bool IsNone(Core.ValidateDefaultClauseContext d) => d.defaultNoneWord() is not null;

    /// <summary>Bind <c>VALIDATE { identifier-1 } …</c> (§2023:14.9.50.2).</summary>
    public BoundStatement Bind(Core.ValidateFacilityStatementContext v)
    {
        var members = new List<BoundStatement>();
        foreach (var dref in v.dataReference())
            if (host.Statements.ImplicitStatement(() => BindOperand(dref)) is { } node) members.Add(node);
        return BoundImplicitSeries.Of(members);
    }

    /// <summary>One identifier-1: screened, then expanded into its elements. Null when the operand was refused (the diagnostic is reported).</summary>
    private BoundValidate? BindOperand(Core.DataReferenceContext dref)
    {
        using var atOperand = ctx.Edition.At(dref);
        if (ScreenValidateOperand(dref) is not { } place) return null;
        string written = WrittenSource.Of(dref);
        if (PlaceCursor.Over(place) is not { } cursor)
        {
            Unbuilt(written, "its storage form is one this stage cannot reach");
            return null;
        }
        ctx.Data.State.ValidationBindings.RecordValidated(place.Item);   // §2023:13.18.62.3 SR4 (ScreenStatusOperands)
        var operand = new Operand(place, written, new OperandState());
        if (HoldCounts(operand) is not { } counts) return null;
        using var holding = ctx.Refs.Places.HoldingCounts(operand.State.HeldCounts);
        var key = OccurrenceKey(place);
        if (PinnedTables(place, key, operand) is not { } pinned) return null;
        if (BindStatuses(operand, key) is not { } statuses) return null;
        var steps = new List<ValidateStep>();
        if (pinned.Count > 0) _establishes.Push([]);
        bool expanded = Expand(cursor, steps, operand, key, []);
        var pinnedEstablishes = pinned.Count > 0 ? _establishes.Pop() : [];
        if (!expanded) return null;
        // Innermost first, so each pinned table holds the steps below it; the defaults that read a pinned counter are established in the innermost.
        for (int i = pinned.Count - 1; i >= 0; i--)
        {
            var (occurrence, counters) = pinned[i];
            steps = [new ValidatePinned(NextLoopVar(), occurrence, counters, i == pinned.Count - 1 ? pinnedEstablishes : [], steps)];
        }
        return new BoundValidate(place, steps, operand.State.Fills, operand.State.Activates, VaryingRecordFile(place.Item), statuses, counts);
    }

    /// <summary>The statement's hold of the number of occurrences of the occurs-depending table identifier-1 holds (§2023:14.9.50.4 GR7c), with the
    /// steps that fill it from the DEPENDING item as the statement begins (<see cref="BoundValidate.Counts"/>): a temporary of the DEPENDING item's
    /// description, recorded by the table's clause (<see cref="OperandState.HeldCounts"/>) for every place of the statement to read
    /// (<c>PlaceBuilder.HoldingCounts</c>). An occurs-depending table is the trailing storage of its record and contains no other (§2023:13.18.38.3 SR1
    /// b, SR22), so identifier-1 holds at most one and stage one meets it at most once. Empty when identifier-1 holds none; null, reported, when the
    /// hold cannot be made.</summary>
    private List<BoundStatement>? HoldCounts(Operand operand)
    {
        if (RecordTree.OdoTableBeneath(operand.Place.Item) is not { OccursSpec: { Depending: { } depending } spec } table
            || ctx.Refs.Places.ResolveDepending(spec) is not { } read)
            return [];
        var temp = ctx.Data.Temps.Create(depending, "__VALCNT-", "__valcnt", table.DisplayName);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } held)
        {
            Unbuilt(operand.Written, $"the number of occurrences of the table '{table.DisplayName}' has a storage form this stage cannot hold");
            return null;
        }
        operand.State.HeldCounts[spec] = held;
        return [CountMove(read, held)];
    }

    /// <summary>The move that fills a count's hold <paramref name="held"/> from <paramref name="from"/>, the DEPENDING item or the value a reference
    /// to it reads.</summary>
    private BoundMove CountMove(Place from, Place held) =>
        host.Move.BindMoveOf(new BoundFieldOperand(from), [held], ImplicitMovePhrase.ValidateOccurrenceCount with { ValidityAskedByStatement = true });

    /// <summary>Stage one's evaluation of the DEPENDING item of <paramref name="table"/> where it meets the table (§2023:14.9.50.4 GR7 c;
    /// <see cref="ValidateLoop.Hold"/>): the DEPENDING item read as a condition reads it, so one that is an element of the operand gives its default
    /// where stage one established one (§2023:13.18.17.4 GR1: "any subsequent reference to that data item"). Empty for a table whose count the
    /// statement does not hold; null when the read is refused (reported).</summary>
    private IReadOnlyList<BoundStatement>? CountHold(DataItem table, Operand operand)
    {
        if (table.OccursSpec is not { } spec || !operand.State.HeldCounts.TryGetValue(spec, out var held)) return [];
        if (spec.Depending is not { } depending || ctx.Refs.Places.ResolveOccurrence(depending, spec.DependingOccurrence) is not { } read) return [];
        var reference = ReadOf(read, operand);
        if (reference.Refused) return null;
        return reference.Read is { } selected ? [.. reference.Select!, CountMove(selected, held)] : [CountMove(read, held)];
    }

    /// <summary>A temporary of <paramref name="item"/>'s description for this statement. A temporary of a group holding the occurs-depending table
    /// whose count the statement holds holds a copy of that table, whose count is the same hold (<see cref="OperandState.HeldCounts"/>), so the
    /// temporary is read and written at the length the item is.</summary>
    private DataItem TempOf(DataItem item, string cobolPrefix, string csPrefix, Operand operand)
    {
        var temp = ctx.Data.Temps.Create(item, cobolPrefix, csPrefix, item.DisplayName);
        ShareHeldCount(item, temp, operand);
        return temp;
    }

    /// <summary>Give <paramref name="copy"/>, a temporary of <paramref name="item"/>'s description, the statement's hold of the count of the
    /// occurs-depending table <paramref name="item"/> holds, for the table's copy (<see cref="OperandState.HeldCounts"/>).</summary>
    private static void ShareHeldCount(DataItem item, DataItem copy, Operand operand)
    {
        if (RecordTree.OdoTableBeneath(item) is { OccursSpec: { } spec } && operand.State.HeldCounts.TryGetValue(spec, out var held)
            && RecordTree.OdoTableBeneath(copy) is { OccursSpec: { } copied })
            operand.State.HeldCounts[copied] = held;
    }

    /// <summary>Stage five of the statement (§2002:14.8.46.3 GR6e): every entry whose VALIDATE-STATUS clause has a FOR phrase that references an element of
    /// the operand, in data-division order (<see cref="StatusEntries"/>), each clause with the identifier-2 that name elements of the operand and the move
    /// into the subject at each of its occurrences, and the elements they name recorded for the expansion to mark (<see cref="OperandState.Targets"/>).
    /// §2023:14.9.50.3 SR3 is asked here: an entry that is identifier-1's or subordinate to it shall not contain such a clause. Null when refused
    /// (reported).</summary>
    private List<ValidateStatusEntry>? BindStatuses(Operand operand, IReadOnlyList<Position>? key)
    {
        var o = operand.Place.Item;
        var entries = new List<ValidateStatusEntry>();
        foreach (var (clauses, container, facts) in StatusEntries())
        {
            if (!facts.Any(f => f.For.Any(t => IsWithin(t.Item, o)))) continue;   // no FOR phrase references an element of the operand
            var item = clauses.Item;
            if (IsWithin(item, o))
            {
                ctx.Edition.Error(DiagnosticCatalog.ValidateOperandDescription,
                    $"VALIDATE '{operand.Written}' — the entry of '{item.DisplayName}' {(ReferenceEquals(item, o) ? "is identifier-1's" : "is subordinate to identifier-1")} and "
                    + "contains a VALIDATE-STATUS clause referencing identifier-1 or an item subordinate to it; the data description entry for the data item "
                    + "referenced by identifier-1 or any data item subordinate to identifier-1 shall not contain a VALIDATE-STATUS clause referencing identifier-1 "
                    + $"or an item subordinate to identifier-1 ({Rule("§2002:14.8.46.2 SR3", "§2014:14.9.46.2 SR3", "§2023:14.9.50.3 SR3")})");
                return null;
            }
            if (OperandsOf(clauses, container, operand) is not { } operands) return null;   // reported
            // GR8: each occurrence of the subject; SR3 forbids a DEPENDING phrase there, so every table it lies in has a fixed number of occurrences.
            var dims = item.SubscriptLevels().Select(level => new ValidateStatusDimension(NextLoopVar(), RecordLayout.DeclaredOccurrences(level))).ToList();
            IReadOnlyList<Position> at = [.. dims.Select(d => (Position)new PositionLocal(d.Var))];
            if (ctx.Refs.Places.PlaceForItem(item, at) is not { } subject)
            {
                Unbuilt(operand.Written, $"the storage of '{item.DisplayName}', whose VALIDATE-STATUS clause names an element of the operand, is one this stage cannot reach");
                return null;
            }
            var bound = new List<ValidateStatusClause>(facts.Count);
            for (int i = 0; i < facts.Count; i++)
            {
                var reads = new List<ValidateStatusRead>();
                foreach (var named in facts[i].For)
                {
                    if (!IsWithin(named.Item, o)) continue;   // not an element of this operand: the clause does not read it (GR6)
                    if (TargetOf(named.Item, operand, key) is not { } target) return null;
                    IReadOnlyList<Position> occurrence = named.Literals is { } literals ? [.. literals.Select(n => (Position)new PositionConstant(n))]
                        : named.Item.SubscriptArity > 0 ? at : [];
                    reads.Add(new ValidateStatusRead(target, occurrence));
                }
                // GR4 moves "the current content" of identifier-1, so only what identifies it reads a default.
                var (written, identification) = operands.StatusSenders[i];
                if (ValidateDefaultReads.SubstituteIdentified(written, identification, readsItem: written is not BoundFieldOperand, p => ReadOf(p, operand),
                        out var unreached) is not { } sender)
                {
                    UnbuiltDefault(operand, $"the VALIDATE-STATUS clause of '{item.DisplayName}'", unreached);
                    return null;
                }
                var move = host.Move.BindMoveOf(sender.Value, [subject], ImplicitMovePhrase.ValidateStatus with { ValidityAskedByStatement = true });
                bound.Add(new ValidateStatusClause(facts[i].Error, facts[i].On, reads, sender.Steps, move));
            }
            entries.Add(new ValidateStatusEntry(dims, bound, host.Init.BindImplicitDefault(subject)));
        }
        return entries;
    }

    /// <summary>The indicator of the element <paramref name="item"/> for this statement, made when first asked, so every clause naming it reads one.
    /// Null when identifier-1's storage form does not say which occurrence it is (reported).</summary>
    private ValidateStatusTarget? TargetOf(DataItem item, Operand operand, IReadOnlyList<Position>? key)
    {
        if (operand.State.Targets.TryGetValue(item, out var target)) return target;
        int pinned = operand.Place.Item.SubscriptArity;
        if (key is null && pinned > 0 || SubjectPlace(item) is not { } first)
        {
            Unbuilt(operand.Written, $"a VALIDATE-STATUS clause names '{item.DisplayName}', and identifier-1's storage form does not say which occurrence it is");
            return null;
        }
        target = new ValidateStatusTarget(first, [.. (key ?? []).Take(pinned)]);
        operand.State.Targets[item] = target;
        return target;
    }

    /// <summary>The tables identifier-1 lies in, or is an occurrence of, whose entry wrote a VARYING clause, outermost first, each with the occurrence
    /// identifier-1's subscript pins (§2023:14.9.50.4 GR7a) and its counters bound for the statement (<see cref="ValidatePinned"/>). Null when one is
    /// refused (reported): its counters' binding failed, or identifier-1's place does not say which occurrence it is.</summary>
    private List<(Position Occurrence, List<ValidateCounter> Counters)>? PinnedTables(Place place, IReadOnlyList<Position>? key, Operand operand)
    {
        var chain = new List<DataItem>();
        for (DataItem? x = place.Item; x is not null; x = x.Parent) if (CountersOf(x).Count > 0) chain.Add(x);
        chain.Reverse();
        var pinned = new List<(Position, List<ValidateCounter>)>(chain.Count);
        foreach (var table in chain)
        {
            if (key is null || table.SubscriptArity < 1 || table.SubscriptArity > key.Count)
            {
                Unbuilt(operand.Written, $"the VARYING clause of '{table.DisplayName}' counts the occurrences of a table identifier-1 lies in, and "
                    + "identifier-1's storage form does not say which occurrence it is");
                return null;
            }
            if (BindCounters(table, operand) is not { } counters) return null;
            pinned.Add((key[table.SubscriptArity - 1], counters));
        }
        return pinned;
    }

    /// <summary>identifier-1 as resolved and as written: what the expansion reports against and what GR9 and GR10 compare storage with; and what
    /// its expansion gathers for the whole statement (<see cref="State"/>).</summary>
    private readonly record struct Operand(Place Place, string Written, OperandState State);

    /// <summary>What one VALIDATE operand's expansion gathers for the statement as a whole: the default values its later stages read, one per
    /// element, made when first asked (<see cref="TryHoldDefault"/>), and whether a condition its stages evaluate activates a function or a method
    /// (<see cref="BoundValidate.Activates"/>, set by <see cref="BindWhen"/>).</summary>
    private sealed class OperandState
    {
        public readonly Dictionary<DataItem, HeldDefault> ByItem = new(ReferenceEqualityComparer.Instance);

        /// <summary>The elements whose default is held per occurrence and whose stage-one fill is placed (<see cref="EstablishAt"/>).</summary>
        public readonly HashSet<DataItem> Established = new(ReferenceEqualityComparer.Instance);

        /// <summary>The fills stage one makes at their elements' places in its walk (<see cref="EstablishInOrder"/>).</summary>
        public readonly Dictionary<DataItem, ValidateDefault> InOrder = new(ReferenceEqualityComparer.Instance);

        /// <summary>The clause operands of each entry of this element the statement reaches, resolved once (<see cref="OperandsOf"/>): a receiver
        /// identified at its store is one written reference, whose identification the statement places at each of its stores. Null where the
        /// resolution was refused.</summary>
        public readonly Dictionary<DataItem, ClauseOperands?> Operands = new(ReferenceEqualityComparer.Instance);

        /// <summary>The statement's hold of each occurs-depending table's number of occurrences, by the OCCURS clause that declares the table or a
        /// temporary's copy of it (<see cref="HoldCounts"/>, <see cref="TempOf"/>).</summary>
        public readonly Dictionary<OccursSpec, Place> HeldCounts = new(ReferenceEqualityComparer.Instance);
        public readonly List<ValidateDefault> Fills = [];
        public bool Activates;

        /// <summary>The elements a VALIDATE-STATUS clause names for stage five (<see cref="BindStatuses"/>), each marked where the expansion reaches it
        /// (<see cref="ExpandMarked"/>).</summary>
        public readonly Dictionary<DataItem, ValidateStatusTarget> Targets = new(ReferenceEqualityComparer.Instance);
    }

    /// <summary>The occurrence numbers identifier-1's own reference already pins (<see cref="PlaceCursor.OccurrencePositions"/>) — the subscripts a
    /// REDEFINES view below it is addressed by (<c>PlaceBuilder.PlaceForItem</c>) — or null when the place has no structural path to read them from
    /// (a view's window) and sits in a table, where no count of them is known.</summary>
    private static IReadOnlyList<Position>? OccurrenceKey(Place place) =>
        PlaceCursor.OccurrencePositions(place) ?? (place.DenotedItem is { SubscriptArity: 0 } ? [] : null);

    /// <summary>The classes "the elements of the operand" are drawn from: every item "except for items of class index, object, or
    /// pointer" (§2023:14.9.50.4 GR2), asked of the one operand-class classifier. A message-tag item is left out as well: stage one
    /// has no check for its content.</summary>
    private const OperandClasses ElementClasses = OperandClasses.NumericElementaryItem | OperandClasses.OtherClassItem;

    private int _loopVar;   // program-unique loop-counter ordinal

    /// <summary>The default values of the loop being expanded, innermost on top, whose DEFAULT identifier names a VARYING counter
    /// (<see cref="ValidateLoop.Establishes"/>, <see cref="TryHoldDefault"/>).</summary>
    private readonly Stack<List<ValidateDefault>> _establishes = new();

    /// <summary>The next per-occurrence loop counter of the unit, by its identity: the backend names it.</summary>
    private MethodLocal NextLoopVar() => new StatementLocal(StatementLocalRole.ValidateOccurrence, _loopVar++);

    /// <summary>The cursor at <paramref name="child"/>, an immediate subordinate of <paramref name="cur"/>'s item, with <paramref name="key"/> the
    /// occurrence numbers of the tables above it (its own dimension included when it is the table). A REDEFINES view that is not its class's canonical
    /// member has no structural cursor (<c>MemberCursor.Child</c> stays null for it: INITIALIZE skips a redefinition, §2023:14.9.20.4 GR5 a 3), so it is
    /// built the way a reference to it is: through <c>PlaceBuilder.PlaceForItem</c> at those occurrence numbers.</summary>
    private PlaceCursor? ChildCursor(PlaceCursor cur, DataItem child, IReadOnlyList<Position>? key)
    {
        if (cur.Child(child) is { } structural) return structural;
        if (child.Class is null || key is null) return null;
        return ctx.Refs.Places.PlaceForItem(child, key) is { } place ? PlaceCursor.Over(place) : null;
    }

    /// <summary>The elements of the operand in definition order (§2023:14.9.50.4 GR2), each with its stage-one test. A REDEFINES entry is an element
    /// like any other: §2002:13.16.42.3 GR3 "each definition is used by the VALIDATE statement independently of the others, subjecting the same
    /// data locations to more than one set of checks"; the PRESENT WHEN clause selects among them (§2023:13.18.41.4 GR5), so an element whose entry
    /// writes one is a <see cref="ValidatePresent"/> holding its own steps and its subordinates'. A table is a loop over its occurrences (GR7 b). False
    /// when part of the operand is one this stage does not build (reported as COBOL7363).</summary>
    private bool Expand(PlaceCursor cur, List<ValidateStep> steps, Operand operand, IReadOnlyList<Position>? key, IReadOnlyList<BoundCondition> classes)
    {
        var item = cur.Item;
        if (!EstablishInOrder(item, steps, operand)) return false;
        var (declared, container) = ClausesOf(item);
        if (declared?.PresentWhen is not { } presentWhen || _refusedClauses.Contains(item)
            || !(item.IsGroup || item.IsElementary && OperandClassScreen.IsIn(cur.ToPlace(), ElementClasses)))
            return ExpandMarked(cur, steps, operand, key, classes);
        // §2023:13.18.41.4 GR5: condition-2 decides, per occurrence, whether the subject and every item subordinate to it are processed at all.
        var activations = new List<BoundStatement>();
        if (BindWhen(presentWhen.condition(), item, container, operand, activations, $"the PRESENT WHEN clause of '{item.DisplayName}'") is not { } present) return false;
        var body = new List<ValidateStep>();
        if (!ExpandMarked(cur, body, operand, key, classes)) return false;
        steps.Add(new ValidatePresent(activations.Count == 0 ? present : new BoundUdfEvaluated(activations, present), body));
        return true;
    }

    /// <summary>The steps of the element at <paramref name="cur"/> and its subordinates (<see cref="ExpandElement"/>), inside the mark of a VALIDATE-STATUS
    /// clause's identifier-2 when one names it (<see cref="ValidateStatusMark"/>): within a present subject's steps, so an occurrence a false PRESENT WHEN
    /// condition leaves out is not processed (§2023:14.9.50.4 GR5).</summary>
    private bool ExpandMarked(PlaceCursor cur, List<ValidateStep> steps, Operand operand, IReadOnlyList<Position>? key, IReadOnlyList<BoundCondition> classes)
    {
        if (!operand.State.Targets.TryGetValue(cur.Item, out var target)) return ExpandElement(cur, steps, operand, key, classes);
        if (key is null && cur.Item.SubscriptArity > 0)
        {
            Unbuilt(operand.Written, $"a VALIDATE-STATUS clause names '{cur.Item.DisplayName}', whose occurrence this stage cannot identify");
            return false;
        }
        var body = new List<ValidateStep>();
        if (!ExpandElement(cur, body, operand, key, classes)) return false;
        steps.Add(new ValidateStatusMark(target, key ?? [], body));
        return true;
    }

    /// <summary>The steps of the element at <paramref name="cur"/> and its subordinates, whatever its PRESENT WHEN clause (<see cref="Expand"/>).</summary>
    private bool ExpandElement(PlaceCursor cur, List<ValidateStep> steps, Operand operand, IReadOnlyList<Position>? key, IReadOnlyList<BoundCondition> classes)
    {
        var item = cur.Item;
        string written = operand.Written;
        if (item.IsElementary)
        {
            var place = cur.ToPlace();
            if (!OperandClassScreen.IsIn(place, ElementClasses)) return true;
            if (!BindElement(place, FormatTest(place, item), operand, classes, out var element)) return false;
            if (element is not null) steps.Add(element);
            return true;
        }
        if (!item.IsGroup) return true;
        // A group is an element of its own when its entry wrote a DESTINATION clause (stage two) or content-validation entries follow it (stage three):
        // a ValidateGroup holding its subordinates' steps, so each stage orders it against them as its rule says (§2002:14.8.46.3 GR6c: a subordinate
        // before its group). Its CLASS clause checks each subordinate elementary item (§2002:13.16.11.3 GR4), so it travels down with the walk, never
        // tested on the group itself. A group with no stage of its own adds its subordinates' steps where it stands.
        if (!BindElement(ctx.Refs.Places.AsOperand(cur.ToPlace()), format: null, operand, classes: [], out var group)) return false;
        List<ValidateStep> members = group is null ? steps : [];
        if (!ExpandMembers(cur, members, operand, key, ClassTestOf(item) is { } own ? [.. classes, own] : classes)) return false;
        if (group is not null) steps.Add(new ValidateGroup(group, members));
        return true;
    }

    /// <summary>The steps of the immediate subordinates of <paramref name="cur"/>'s group, in definition order, each with the CLASS tests of the
    /// groups above it (<paramref name="below"/>); a table's in the loop over its occurrences (GR7 b). False as <see cref="Expand"/> is.</summary>
    private bool ExpandMembers(PlaceCursor cur, List<ValidateStep> steps, Operand operand, IReadOnlyList<Position>? key, IReadOnlyList<BoundCondition> below)
    {
        var item = cur.Item;
        string written = operand.Written;
        foreach (var child in item.Children)
        {
            if (!(child.IsGroup || child.IsElementary) || child.Renames is not null) continue;   // no storage of its own (a 66-level entry)
            string name = child.DisplayName;
            if (!child.IsTable)
            {
                if (ChildCursor(cur, child, key) is not { } childCursor)
                {
                    Unbuilt(written, $"the storage of '{name}' is one this stage cannot reach");
                    return false;
                }
                if (!Expand(childCursor, steps, operand, key, below)) return false;
                continue;
            }
            // GR7 b: each occurrence is processed independently - one loop over the table's current occurrences (GR7 c: the DEPENDING item's value).
            var v = NextLoopVar();
            Position occurrence = new PositionLocal(v);
            IReadOnlyList<Position>? inner = key is null ? null : [.. key, occurrence];
            var tableCursor = cur.Child(child);
            PlaceCursor? element = tableCursor is null ? ChildCursor(cur, child, inner)
                : child.IsDynamicTable ? tableCursor.DynamicElement(occurrence)
                : tableCursor.Indexed(occurrence);
            if (element is null || OccurrenceCounts.Current(child, tableCursor?.StoragePath, ctx.Refs.Places) is not { } count)
            {
                Unbuilt(written, $"the occurrences of the table '{name}' cannot be reached or counted here");
                return false;
            }
            if (CountHold(child, operand) is not { } hold) return false;
            // GR7b: the counters of the table's VARYING clause, "initially set and implicitly incremented for each occurrence".
            if (BindCounters(child, operand) is not { } counters) return false;
            var body = new List<ValidateStep>();
            _establishes.Push([]);
            bool expanded = Expand(element, body, operand, inner, below);
            var establishes = _establishes.Pop();
            if (!expanded) return false;
            // ⛔ A loop whose elements take part in no stage still EVALUATES its counters' expressions: data-name-1 is established "for each repetition of the
            // associated data item during each stage" (§2023:13.18.64.4 GR3) — the table's occurrences are processed even when every content suits them —
            // so a written FROM or BY can activate a function (§2023:8.4.3.2.4 GR1) or produce a noninteger value, EC-VALIDATE-VARYING (GR6). The emitter
            // decides whether that evaluation is observable (its checking enabled, a function activated); the loop is kept for it to decide.
            if (body.Count > 0 || hold.Count > 0 || establishes.Count > 0 || counters.Any(c => c.From is not null || c.By is not null))
                steps.Add(new ValidateLoop(v, count, body, counters, establishes, hold));
        }
        return true;
    }

    /// <summary>Bind the element at <paramref name="place"/> with its stage-one test <paramref name="format"/> (null when every content suits it), its
    /// stage two when its entry wrote a DESTINATION clause (§2002:14.8.46.3 GR6b), and its stage three when its entry wrote a CLASS clause, a group
    /// above it within the operand wrote one (<paramref name="classes"/>, §2002:13.16.11.3 GR4), or content-validation entries follow its entry
    /// (GR6c). An element with no stage is left out (<paramref name="element"/> null). False when the element is one this stage does not build or breaks
    /// GR9 or GR10 (reported).</summary>
    private bool BindElement(Place place, BoundCondition? format, Operand operand, IReadOnlyList<BoundCondition> classes, out ValidateElement? element)
    {
        element = null;
        var item = place.Item;
        var (declared, container) = ClausesOf(item);
        if (declared is not null && _refusedClauses.Contains(item)) declared = null;   // a clause ScreenClauses refused, under the failed compile
        if (ContentChecksOf(place, declared, container, classes, operand) is not { } content) return false;
        BoundCondition? relation = null;
        if (declared is { Invalid.Count: > 0 } && !TryRelationOf(item, declared, container, operand, out relation)) return false;
        bool distributes = declared is { Destination: not null };
        // A default that depends on the occurrence (its DEFAULT identifier is or names a VARYING counter) is assigned by stage one at each
        // occurrence (§2023:13.18.17.4 GR1), where the counters hold that occurrence's values (§2023:13.18.64.4 GR3, GR4), and held there for
        // every later reference, whichever stage or occurrence makes it: here, at the element's own occurrence in the walk.
        ClauseOperands? operands = null;
        HeldDefault? hold = null;
        if (declared?.Default is { } identified && !IsNone(identified) && identified.sendingOperand()?.sendingIdentifier() is not null)
        {
            if ((operands = OperandsOf(declared, container, operand)) is null) return container is null;
            if (operands.DefaultSender is { } sender && !DefaultClearsOperand(item, sender, operand)) return false;
        }
        if (declared?.Default is { } occurrenceDefault && !IsNone(occurrenceDefault) && DefaultReadsCounter(item))
        {
            if ((operands ??= OperandsOf(declared, container, operand)) is null) return container is null;
            if (!TryHoldDefault(item, operands, operand, out hold) || !EstablishAt(item, hold, place, operands, operand)) return false;
        }
        if (!distributes && content.IsEmpty && relation is null)
        {
            if (format is not null) element = new ValidateElement(place, format);
            return true;
        }
        string name = item.DisplayName;
        bool none = declared?.Default is { } defaultClause && IsNone(defaultClause);
        // §2002:13.16.16.3 GR1: "any subsequent reference to that data item during the execution of the current VALIDATE statement uses the default
        // value rather than the actual content of the item". Stage three reads it where it can differ from the content the check would read: a
        // DEFAULT clause's own value (an elementary item invalid on format takes no content check, GR5), or a national group's INITIALIZE default
        // (GR1 c, GR3: its numeric items initialize to zero). An alphanumeric item or group that contains all spaces initializes to spaces.
        bool contentReadsDefault = !content.IsEmpty
            && (declared?.Default is not null && !none || item.IsGroup && item.GroupUsage is GroupUsage.National);
        bool holdsDefault = distributes && !none || contentReadsDefault;
        // A refused operand fails the compile here; one its resolution reported fails it already, and a contained program's refusal is reported.
        if (operands is null && declared is { Default: not null } or { Destination: not null } && (operands = OperandsOf(declared, container, operand)) is null)
            return container is null;
        foreach (var (receiver, written) in operands?.Receivers ?? [])
        {
            // GR9: stage two never changes the operand it distributes. "The data item referenced by identifier-1", as subscripted, against the
            // data item the clause specifies, as subscripted: refused only where the overlap is certain at compile time (two occurrences of
            // one table are disjoint).
            if (StorageExtent.CertainlyOverlap(receiver, operand.Place))
            {
                ctx.Edition.Error(DiagnosticCatalog.ValidateOperandOverlap,
                    $"VALIDATE '{operand.Written}': the DESTINATION clause of '{name}' names '{written}', which '{operand.Written}' contains "
                    + "or overlaps; the data item referenced by identifier-1 shall not contain or overlap any data item specified in a DESTINATION clause "
                    + $"contained in or subordinate to the description of identifier-1 ({Rule("§2002:14.8.46.3 GR9", "§2014:14.9.46.3 GR9", "§2023:14.9.50.4 GR9")})");
                return false;
            }
        }

        // Stage one's default value (§2002:13.16.16.3 GR2, GR3), held in a temporary of the item's description: "The data item itself remains
        // unchanged", and the receivers take it by the MOVE rules as they would take the item. DEFAULT NONE moves nothing (GR4).
        Place? held = null;
        if (holdsDefault)
        {
            if (hold is null && !TryHoldDefault(item, operands, operand, out hold)) return false;
            if ((held = HeldAt(hold, place, operand)) is null) return false;
        }

        // Stage three's test (§2002:14.8.46.3 GR6c), over the default value where GR1's circumstance holds and stage three reads it.
        BoundCondition? contentValid = content.On(place);
        if (contentReadsDefault && held is not null && contentValid is not null && DefaultApplies(place, item, format, none: false, operand) is { } established)
            contentValid = new BoundLogical(LogicalOperator.Or,
                [new BoundLogical(LogicalOperator.And, [established, content.On(held)!]), new BoundLogical(LogicalOperator.And, [new BoundNot(established), contentValid])]);

        if (!distributes)
        {
            element = new ValidateElement(place, format, ContentValid: contentValid, RelationInvalid: relation);
            return true;
        }
        // GR6: "moved to the data item referenced by each identifier-1 in the order specified, according to the rules for the MOVE statement" - one
        // move per receiver, so each is identified immediately before its store (§2023:14.9.25.4 GR1) and no sending value is frozen ahead of the
        // statement's loops. With DEFAULT NONE the receivers never take a default (GR4), though stage three may read one.
        if (ReceiversOf(name, operands!, operand) is not { } receivers) return false;
        var phrase = ImplicitMovePhrase.ValidateDestination with { ValidityAskedByStatement = true };
        var fromActual = receivers.Select(r => host.Move.BindMoveOf(new BoundFieldOperand(place), [r], phrase)).ToList();
        var fromDefault = held is null || none ? null : receivers.Select(r => host.Move.BindMoveOf(new BoundFieldOperand(held), [r], phrase)).ToList();
        element = new ValidateElement(place, format, DefaultApplies(place, item, format, none, operand), fromActual, fromDefault, contentValid, relation);
        return true;
    }

    /// <summary>The receivers of the DESTINATION clause of the entry <paramref name="name"/> names, each identified at its store
    /// (<c>ReceivingOperandBinder.ResolveReceivingAtStore</c>'s rule, §2023:14.9.25.4 GR1) by the steps its resolution staged. What identifies one, a subscript, a
    /// reference modifier or a function's argument, reads the default of an element of the operand where stage one established one
    /// (§2023:13.18.17.4 GR1); the receiver itself is stored, never read. Null, reported, when such a default cannot be read.</summary>
    private List<Place>? ReceiversOf(string name, ClauseOperands operands, Operand operand)
    {
        var receivers = new List<Place>(operands.Receivers.Count);
        foreach (var written in operands.Receivers)
        {
            if (ValidateDefaultReads.SubstituteIdentified(written.Place, written.Identification, readsItem: false, p => ReadOf(p, operand), out var unreached)
                is not { } receiver)
            {
                UnbuiltDefault(operand, $"the DESTINATION clause of '{name}'", unreached);
                return null;
            }
            if (receiver.Steps.Count > 0)
                ctx.Data.Procedure.ReceiverIdentifications.Add(new ReceiverBracket(new WrittenReceiverKey(receiver.Value), receiver.Steps, [], []));
            receivers.Add(receiver.Value);
        }
        return receivers;
    }

    /// <summary>Report that <paramref name="phrase"/> reads the default of <paramref name="unreached"/> where its temporary cannot stand in for it;
    /// nothing when the read itself was refused (null, reported there).</summary>
    private void UnbuiltDefault(Operand operand, string phrase, Place? unreached)
    {
        if (unreached is not null)
            Unbuilt(operand.Written, $"{phrase} reads the default value of '{unreached.Item.DisplayName}' where its temporary cannot stand in for it");
    }

    /// <summary>Where one statement holds an element's default value (§2002:13.16.16.3 GR2, GR3; "The data item itself remains unchanged"):
    /// <paramref name="Whole"/>, one temporary of the element's description for every occurrence, or, when null, <paramref name="Temp"/> is the cell of
    /// a grid with one cell per occurrence (<c>CompilerTemps.CreateGrid</c>), for a default that depends on the occurrence; <see cref="HeldAt"/>
    /// addresses it.</summary>
    private sealed record HeldDefault(DataItem Temp, Place? Whole);

    /// <summary>The hold of <paramref name="item"/>'s default value for this statement (<see cref="HeldDefault"/>), made when first asked. A default
    /// that does not depend on the occurrence is one temporary, filled ahead of stage one (<see cref="BoundValidate.Defaults"/>): the DEFAULT
    /// clause's literal or identifier moved there, or with none (no DEFAULT clause, or DEFAULT NONE, GR4) the implicit INITIALIZE value. One whose
    /// DEFAULT identifier is or names a VARYING counter is a grid, filled by stage one at each occurrence it processes (<see cref="EstablishAt"/>).
    /// False, reported, when the default cannot be held or the DEFAULT clause breaks §2002:14.8.46.3 GR10.</summary>
    private bool TryHoldDefault(DataItem item, ClauseOperands? operands, Operand operand, out HeldDefault held)
    {
        if (operand.State.ByItem.TryGetValue(item, out held!)) return true;
        string name = item.DisplayName;
        if (operands?.DefaultSender is not null && DefaultReadsCounter(item))
        {
            // One cell per occurrence of every table the element lies in: the default of each occurrence is the value of identifier-1 with the
            // counters at that occurrence's values (§2023:13.18.64.4 GR3, GR4), assigned by stage one (§2023:13.18.17.4 GR1). A dynamic-capacity
            // table's dimension is one too, whose capacity grows as stage one stores a cell.
            var levels = item.SubscriptLevels();
            ctx.Data.Temps.CreateGrid(item, [.. levels.Select(level => level.IsDynamicTable ? (int?)null : RecordLayout.DeclaredOccurrences(level))],
                "__VALDEF-", "__valdef", name, out var cell);
            ShareHeldCount(item, cell, operand);
            held = new HeldDefault(cell, null);
            operand.State.ByItem[item] = held;
            return true;
        }
        var temp = TempOf(item, "__VALDEF-", "__valdef", operand);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } tempPlace)
        {
            Unbuilt(operand.Written, $"the default value of '{name}' has a storage form this stage cannot hold");
            return false;
        }
        if (DefaultFill(item, operands, operand, tempPlace) is not { } fill) return false;
        held = new HeldDefault(temp, tempPlace);
        operand.State.ByItem[item] = held;
        if (DefaultReadsHeldCell(item, operand)) operand.State.InOrder[item] = fill;
        else operand.State.Fills.Add(fill);
        return true;
    }

    /// <summary>The place that holds <paramref name="held"/>'s default for the occurrence <paramref name="at"/> names, a reference to the element or the
    /// element in the walk: the one temporary, or the grid's cell at <paramref name="at"/>'s occurrence numbers. Null, reported, when the reference's
    /// storage form names no occurrence numbers (<c>PlaceCursor.OccurrencePositions</c>).</summary>
    private Place? HeldAt(HeldDefault held, Place at, Operand operand)
    {
        if (held.Whole is { } whole) return whole;
        if (PlaceCursor.OccurrencePositions(at) is { } positions && positions.Count == held.Temp.SubscriptArity
            && ctx.Refs.Places.PlaceForItem(held.Temp, positions) is { } cell)
            return cell;
        Unbuilt(operand.Written, $"the default value of '{at.Item.DisplayName}' depends on the occurrence, and this reference names its occurrence in a way "
            + "this stage cannot address");
        return null;
    }

    /// <summary>Place stage one's fill of <paramref name="item"/>'s default at the occurrence <paramref name="place"/>, the element in the walk, when it
    /// is held per occurrence: in the loop over the element's innermost table, after its counters (<see cref="ValidateLoop.Establishes"/>), once per
    /// statement. False, reported, when the fill cannot be built.</summary>
    private bool EstablishAt(DataItem item, HeldDefault held, Place place, ClauseOperands? operands, Operand operand)
    {
        if (held.Whole is not null || operand.State.Established.Contains(item)) return true;
        if (HeldAt(held, place, operand) is not { } cell || DefaultFill(item, operands, operand, cell) is not { } fill) return false;
        operand.State.Established.Add(item);
        _establishes.Peek().Add(fill);
        return true;
    }

    /// <summary>Hold <paramref name="item"/>'s default and place its fill here, at the element's place in stage one (<see cref="ValidateEstablish"/>), when
    /// it is one value for every occurrence whose DEFAULT identifier reads an earlier element's default that stage one establishes per occurrence
    /// (<see cref="DefaultReadsHeldCell"/>): the fill reads a cell no step ahead of stage one has filled. False, reported, when the default cannot be
    /// held.</summary>
    private bool EstablishInOrder(DataItem item, List<ValidateStep> steps, Operand operand)
    {
        if (DefaultReadsCounter(item) || !DefaultReadsHeldCell(item, operand)) return true;
        var (declared, container) = ClausesOf(item);
        if (!TryHoldDefault(item, OperandsOf(declared!, container, operand), operand, out _)) return false;
        steps.Add(new ValidateEstablish(operand.State.InOrder[item]));
        return true;
    }

    /// <summary>Whether the DEFAULT identifier of <paramref name="item"/>'s entry, or a subscript, reference modifier or function argument in it, names an
    /// earlier element of the operand whose default stage one establishes as it walks: one held per occurrence (<see cref="DefaultReadsCounter"/>), or
    /// one that itself reads such a default.</summary>
    private bool DefaultReadsHeldCell(DataItem item, Operand operand)
    {
        var (declared, container) = ClausesOf(item);
        if (declared?.Default is not { } clause || clause.sendingOperand()?.sendingIdentifier() is null || IsNone(clause) || _refusedClauses.Contains(item)
            || OperandsOf(declared, container, operand) is not { DefaultSender: { } sender } operands)
            return false;
        bool found = false;
        _ = ValidateDefaultReads.SubstituteIdentified(sender, operands.DefaultIdentification, readsItem: true, p =>
        {
            found |= Follows(item, p.Item, operand.Place.Item) && (DefaultReadsCounter(p.Item) || DefaultReadsHeldCell(p.Item, operand));
            return ReferenceRead.Content;
        }, out _);
        return found;
    }

    /// <summary>§2023:14.9.50.4 GR10 (§2014:14.9.46.3 GR10, §2002:14.8.46.3 GR10): identifier-1 "shall not contain or overlap any data item specified in a
    /// DEFAULT clause contained in or subordinate to the description of identifier-1 unless that DEFAULT clause follows ... the description of the data item
    /// that the DEFAULT clause references". The rule is of every DEFAULT clause of the operand's elements, whether or not a stage reads the default it
    /// gives. False, reported, when <paramref name="sender"/>, the identifier of <paramref name="item"/>'s clause, breaks it.</summary>
    private bool DefaultClearsOperand(DataItem item, BoundOperand sender, Operand operand)
    {
        if (sender is not BoundFieldOperand { Place: var from } || !StorageExtent.CertainlyOverlap(from, operand.Place)
            || Follows(item, from.Item, operand.Place.Item))
            return true;
        ctx.Edition.Error(DiagnosticCatalog.ValidateOperandOverlap,
            $"VALIDATE '{operand.Written}': the DEFAULT clause of '{item.DisplayName}' names '{from.Item.DisplayName}', which "
            + $"'{operand.Written}' contains or overlaps, and the clause does not follow that item's description within the subordinate "
            + $"items of identifier-1 ({Rule("§2002:14.8.46.3 GR10", "§2014:14.9.46.3 GR10", "§2023:14.9.50.4 GR10")})");
        return false;
    }

    /// <summary>The steps that fill <paramref name="target"/> with <paramref name="item"/>'s default value: the DEFAULT identifier's identification,
    /// then the move of literal-1 or identifier-1 (§2023:13.18.17.4 GR2), or the implicit INITIALIZE value (GR3, GR4). Null, reported, when the
    /// DEFAULT clause breaks §2002:14.8.46.3 GR10 or names an earlier element whose value this stage cannot read.</summary>
    private ValidateDefault? DefaultFill(DataItem item, ClauseOperands? operands, Operand operand, Place target)
    {
        var sender = operands?.DefaultSender;
        string name = item.DisplayName;
        BoundMove? fromClause = null;
        BoundInitialize? initialize = null;
        IReadOnlyList<BoundStatement> reads = [];
        if (sender is not null)
        {
            if (!DefaultClearsOperand(item, sender, operand)) return null;
            // GR10's exception: the clause follows the description of the element it names, so the default value is "the value of the data
            // item referenced by identifier-1" (§2023:13.18.17.4 GR2) as this statement reads it, that element's own default where stage one
            // establishes it (GR1: "any subsequent reference to that data item ... uses the default value") and its content otherwise: the
            // read a condition makes (ReadOf), whose own default is held first. So is each element a subscript, a reference modifier or a function
            // argument of identifier-1 names. An element that does not precede this one has no default yet when this one's is established, so the
            // reference is no subsequent one and reads the content.
            if (ValidateDefaultReads.SubstituteIdentified(sender, operands!.DefaultIdentification, readsItem: true,
                    p => Follows(item, p.Item, operand.Place.Item) ? ReadOf(p, operand) : ReferenceRead.Content, out var unreached) is not { } read)
            {
                UnbuiltDefault(operand, $"the DEFAULT clause of '{name}'", unreached);
                return null;
            }
            (sender, reads) = read;
            fromClause = host.Move.BindMoveOf(sender, [target], ImplicitMovePhrase.ValidateDefault with { ValidityAskedByStatement = true });
        }
        else
            initialize = host.Init.BindImplicitDefault(target);
        return new ValidateDefault(target, reads, fromClause, initialize);
    }

    /// <summary>Whether <paramref name="item"/>'s DEFAULT identifier is or names a VARYING counter of its entry or of an entry above it
    /// (§2002:13.16.62.2 SR2), so its value depends on the occurrence.</summary>
    private bool DefaultReadsCounter(DataItem item) =>
        ClausesOf(item).Clauses?.Default?.sendingOperand()?.sendingIdentifier() is { } written
        && CountersInScope(item).Any(c => ReportGroupRules.HasWord(written, c.Name));

    /// <summary>How a reference a condition or another clause of the statement makes reads its data item (§2002:13.16.16.3 GR1, through
    /// <see cref="ValidateDefaultReads"/>). A reference to an element of the operand reads the default value stage one established for the occurrence
    /// it names, where GR1's circumstance holds for that occurrence and the default can differ from the content: a DEFAULT clause's value, the
    /// INITIALIZE value of an item invalid on format, or of a national group (GR3). Every other reference reads the content: the default the
    /// implicit INITIALIZE gives an alphanumeric or national item, or a group of alphanumeric display items, that contains all spaces is all
    /// spaces, and an item that is no element of the operand (a group containing it, an item of class index or pointer, another record's
    /// redefinition of it) has no default established. A reference through a view of the item (a reference modification, a national or bit
    /// group's character string) reads the same view of the value, and a table(ALL) function argument reads each element it enumerates so
    /// (<see cref="AllRead"/>). Refused (reported) when the default cannot be held (<see cref="TryHoldDefault"/>).</summary>
    private ReferenceRead ReadOf(Place reference, Operand operand)
    {
        var operandItem = operand.Place.Item;
        if (!StorageExtent.SameStorageLine(reference, operandItem)) return ReferenceRead.Content;
        // A table(ALL) function argument (§2023:15.3 AR14) is "as if each table element associated with that subscript position were specified":
        // each element is a reference to its occurrence, read through the element place the enumeration addresses it by (reference-modified
        // when the argument is, IntrinsicBinder).
        var all = reference as TableAllPlace;
        var element = all?.Element ?? reference;
        var refMod = element as RefModPlace;
        // A reference modification views the item through the image its category is modified in (RefModBinder.RefModView), which the default's
        // own view rebuilds below.
        var read = refMod?.Inner is NumericImagePlace or GroupImagePlace or NatImagePlace or BitImagePlace ? ((PlaceDecorator)refMod.Inner).Inner
            : refMod?.Inner ?? element;
        // Any other view of the item (a national or bit group's character string, §2023:13.18.29.4 GR1b, GR2b) is the same view of the value read.
        var views = new List<PlaceDecorator>();
        while (read is PlaceDecorator view and not OdoGroupPlace and not TableAllPlace and not RefModPlace) { views.Add(view); read = view.Inner; }
        if (read.DenotedItem is not { Renames: null } item || !IsWithin(item, operandItem)) return ReferenceRead.Content;
        if (!(item.IsGroup || item.IsElementary && OperandClassScreen.IsIn(read, ElementClasses))) return ReferenceRead.Content;
        var (declared, container) = ClausesOf(item);
        if (declared is not null && _refusedClauses.Contains(item)) declared = null;
        bool fromClause = declared?.Default is { } d && !IsNone(d);
        var format = item.IsElementary ? FormatTest(read, item) : null;
        if (!fromClause && format is null && !(item.IsGroup && item.GroupUsage is GroupUsage.National)) return ReferenceRead.Content;
        if (DefaultApplies(read, item, format, none: false, operand) is not { } established) return ReferenceRead.Content;
        BoundCondition? inOperand = null;
        if (operandItem.SubscriptArity > 0)
        {
            // The operand is one occurrence of a table: a reference names an element of the operand only when it names an occurrence inside
            // it. An occurrence outside it is no element of the operand, so no default is established for it and the reference reads its content
            // (GR1: "any subsequent reference to that data item"). Decided here where both occurrences are literal, and otherwise at run time by
            // comparing the reference's subscripts with the operand's, level by level.
            if (StorageExtent.OfStore(read) is { } named && StorageExtent.OfStore(operand.Place) is { } validated)
            {
                if (!named.Overlaps(validated)) return ReferenceRead.Content;
            }
            else inOperand = SameOccurrence(read, operand.Place);
        }
        ClauseOperands? operands = null;
        if (fromClause && (operands = OperandsOf(declared!, container, operand)) is null) return ReferenceRead.Refusal;   // reported by ScreenClauses
        if (!TryHoldDefault(item, operands, operand, out var held) || HeldAt(held, read, operand) is not { } heldAt) return ReferenceRead.Refusal;
        if (inOperand is not null) established = new BoundLogical(LogicalOperator.And, [inOperand, established]);
        // The value read through the reference's own view: a temporary of the item's description, viewed as the reference views the item, and the
        // same reference modification of it, since a subset of the value read as the reference is a subset of the item (§2023:8.4.3.3.4 GR5).
        Place Viewed(Place value)
        {
            for (int i = views.Count - 1; i >= 0; i--) value = views[i] with { Inner = value };
            return value;
        }
        Place Modified(DataItem temp, Place value) => refMod is null ? value
            : ctx.Refs.RefMods.RefModView(temp, value, new RefModSpec(refMod.Start, refMod.Length, refMod.AllowZeroLength))
                ?? throw new InvalidOperationException($"the reference modification of '{item.DisplayName}' has no view over a temporary of its own "
                    + "description, which RefModView built over the item");
        if (all is not null)
        {
            var hold = AllRead(all, established, Viewed(heldAt));
            return ReferenceRead.Default(hold.Held, host.Window.OperandSteps([hold.Hold]));
        }
        if (SelectionOf(item, read, established, heldAt, operand) is not { } selected) return ReferenceRead.Refusal;
        return ReferenceRead.Default(Modified(selected.Temp, Viewed(selected.Place)), selected.Select);
    }

    /// <summary>The held form of a table(ALL) function argument <paramref name="all"/> (§2023:15.3 AR14) over an element whose default can differ
    /// from its content (<see cref="SendingValueTemp.HoldTableAll"/>: a temporary table of the element's description, filled in enumeration order
    /// each time the reference is read, a reference-modified argument's held elements viewed as it views each element): each element it
    /// enumerates holds <paramref name="defaultValue"/>, the default value held for its occurrence, where <paramref name="established"/> holds of
    /// it, and its content otherwise (§2023:13.18.17.4 GR1), the store <see cref="SelectionOf"/> makes.</summary>
    private (TableAllPlace Held, BoundHoldTableAll Hold) AllRead(TableAllPlace all, BoundCondition established, Place defaultValue)
    {
        var move = ImplicitMovePhrase.ValidateDefault with { ValidityAskedByStatement = true };
        if (host.SendingValue.HoldTableAll(all, "valsel", (element, heldElement) => new BoundIf(established,
                [host.Move.BindMoveOf(new BoundFieldOperand(defaultValue), [heldElement], move)],
                [host.Move.BindMoveOf(new BoundFieldOperand(element), [heldElement], move)])) is not { } hold)
            throw new InvalidOperationException($"the table(ALL) argument over '{all.Element.Item.DisplayName}' has no held form, which every element of "
                + "the operand of a VALIDATE statement has (§2023:14.9.50.4 GR2 leaves out the classes a held table cannot describe)");
        return hold;
    }

    /// <summary>True at run time when <paramref name="reference"/> names storage inside the occurrence the table element <paramref name="operand"/>
    /// names: the model's tests (<see cref="StorageExtent.WithinAtRunTime"/>), each over the positions' values (<see cref="BoundPositionRead"/>).
    /// The reference is undecorated and declared within the operand's item, so the two are of one storage form, which the model always answers.</summary>
    private static BoundCondition SameOccurrence(Place reference, Place operand)
    {
        if (StorageExtent.WithinAtRunTime(reference, operand) is not { Count: > 0 } tests)
            throw new InvalidOperationException($"the storage model has no run-time occurrence test for '{reference.Item.DisplayName}' within "
                + $"'{operand.Item.DisplayName}' ({reference.Undecorated.GetType().Name} in {operand.Undecorated.GetType().Name}): a reference and the "
                + "table element it lies in are of one storage form");
        var conditions = tests.SelectMany(Conditions).ToList();
        return conditions.Count == 1 ? conditions[0] : new BoundLogical(LogicalOperator.And, conditions);

        static IEnumerable<BoundCondition> Conditions(PositionTest test) => test switch
        {
            PositionTest.Equal e => [Compare(e.Reference, RelationalOperator.Equal, e.Operand)],
            PositionTest.Within w => [Compare(w.Offset, RelationalOperator.GreaterOrEqual, w.Start),
                Compare(w.Offset, RelationalOperator.Less, new PositionBinary(w.Start, PositionOperator.Add, new PositionConstant(w.Width)))],
        };

        static BoundCondition Compare(Position left, RelationalOperator op, Position right) =>
            new BoundRelational(new BoundComputedOperand(new BoundPositionRead(left)), op, new BoundComputedOperand(new BoundPositionRead(right)));
    }

    /// <summary>The value one reference to <paramref name="item"/> reads (§2002:13.16.16.3 GR1, <see cref="ValidateDefaultReads"/>): a temporary of
    /// the item's description, and the step that fills it each time the reference is read, with the default value <paramref name="held"/> where
    /// <paramref name="established"/> holds and with the content at <paramref name="read"/> otherwise. Both moves copy exactly: the temporary has the
    /// item's description, and the content is moved only where no default is established, so it is valid on format. The step is an evaluation of
    /// the condition's operand (<see cref="OperandEvaluationWindow.OperandSteps"/>). Null, reported, when the temporary cannot be held.</summary>
    private (DataItem Temp, Place Place, IReadOnlyList<BoundStatement> Select)? SelectionOf(DataItem item, Place read, BoundCondition established,
        Place held, Operand operand)
    {
        var temp = TempOf(item, "__VALSEL-", "__valsel", operand);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } place)
        {
            Unbuilt(operand.Written, $"the value a condition reads of '{item.DisplayName}' has a storage form this stage cannot hold");
            return null;
        }
        var move = ImplicitMovePhrase.ValidateDefault with { ValidityAskedByStatement = true };
        return (temp, place, host.Window.OperandSteps([new BoundIf(established,
            [host.Move.BindMoveOf(new BoundFieldOperand(held), [place], move)],
            [host.Move.BindMoveOf(new BoundFieldOperand(read), [place], move)])]));
    }

    /// <summary>Stage four's test of one element (§2002:14.8.46.3 GR6d): true when it is invalid on relation, the condition-1 of each of its entry's
    /// INVALID clauses joined by OR ("as though a single INVALID clause had been specified using a condition made by writing each of the original
    /// conditions in parentheses joined by the logical connector OR"), bound for this statement in the scope of the element that declares the entry.
    /// A function a condition references is activated when stage four evaluates it (§2023:8.4.3.2.4 GR1), once per check, ahead of the test.
    /// The test takes effect only while the element's indicator is still valid (§2002:13.16.29.3 GR2), which the emitter reads from stage three's
    /// answer, so a function the content check activates is activated once per check.
    /// False, reported, when a condition is refused: its binding failed, it reads a default value this stage cannot read, or it is a container's
    /// that evaluates a function or a method at each use (<see cref="BindWhen"/>).</summary>
    private bool TryRelationOf(DataItem item, ValidationClauses declared, ValidationClauseBindings? container, Operand operand,
        out BoundCondition? relation)
    {
        relation = null;
        var activations = new List<BoundStatement>();
        var conditions = new List<BoundCondition>();
        foreach (var invalid in declared.Invalid)
        {
            if (BindWhen(invalid.condition(), item, container, operand, activations, $"the INVALID clause of '{item.DisplayName}'") is not { } bound) return false;
            conditions.Add(bound);
        }
        BoundCondition any = conditions.Count == 1 ? conditions[0] : new BoundLogical(LogicalOperator.Or, conditions);
        relation = activations.Count == 0 ? any : new BoundUdfEvaluated(activations, any);
        return true;
    }

    /// <summary>The CLASS test of <paramref name="item"/>'s own entry (<see cref="ValidationClauseBindings.ClassTestOf"/>), bound by the screen of the
    /// element that declares the entry: this program's, or a container's for a GLOBAL record. Null when the entry wrote no CLASS clause.</summary>
    private BoundCondition? ClassTestOf(DataItem item)
    {
        var (declared, container) = ClausesOf(item);
        if (declared?.Class is null || _refusedClauses.Contains(item)) return null;
        return (container ?? ctx.Data.State.ValidationBindings).ClassTestOf(item);
    }

    /// <summary>Stage three's checks of one element (§2002:14.8.46.3 GR6c): the CLASS tests that apply to it and the value sets of the
    /// content-validation entries that follow its entry, each with its WHEN condition bound for this statement. Null when one of them is refused
    /// (reported).</summary>
    private ContentChecks? ContentChecksOf(Place place, ValidationClauses? declared, ValidationClauseBindings? container,
        IReadOnlyList<BoundCondition> classes, Operand operand)
    {
        var item = place.Item;
        var tests = new List<ClassCheck>();
        foreach (var test in classes)
            if (GroupClassCheck(test, place) is { } check) tests.Add(check);
        if (item.IsElementary && ClassTestOf(item) is { } own) tests.Add(new ClassCheck(own, ClassViewOf(place)));
        var entries = new List<(Condition88 Values, BoundCondition? When)>();
        var activations = new List<BoundStatement>();
        foreach (var entry in declared?.ContentEntries ?? [])
        {
            if (entry.When is not { } when) { entries.Add((entry.Values, null)); continue; }
            if (BindWhen(when, item, container, operand, activations, $"the WHEN phrase of the content-validation entry of '{item.DisplayName}'") is not { } bound) return null;
            entries.Add((entry.Values, bound));
        }
        return new ContentChecks(tests, entries, activations, declared?.ContentEntries is [{ Valid: true }, ..],
            ctx.EcState.Turn.Enabled("EC-RANGE-INVALID", null, host.Statements.StatementLine ?? int.MaxValue));
    }

    /// <summary>How a group's CLASS test applies to <paramref name="place"/>, a subordinate elementary item or a group below it (§2023:13.18.11.4 GR4:
    /// "General rules 2 and 3 are applied to each of its subordinate elementary items"; GR3 checks "each character of the value of the data item"
    /// as the class condition does). An item <see cref="IsReadAsItself"/> admits is tested as it is. Any other item whose usage is display or national
    /// (numeric, numeric-edited, boolean) is tested on its characters. An item of another usage holds no characters: the
    /// class condition admits it only for NUMERIC over a numeric item (§2023:8.8.4.4.3 SR3, SR8), whose test then reads the item itself
    /// (§2023:8.8.4.4.4 GR3n.1.b and c.), and every other test does not apply to it (D-VALIDATE-CLASS-NON-CHARACTER). Null when the test
    /// does not apply.</summary>
    private static ClassCheck? GroupClassCheck(BoundCondition test, Place place)
    {
        if (IsReadAsItself(place)) return new ClassCheck(test, ClassView.Item);
        if (ItemCategory.IsDisplayOrNationalUsage(place.Item)) return new ClassCheck(test, ClassView.Characters);
        return test is BoundClassCondition { ClassKind: ClassConditionModel.Numeric } && ItemCategory.IsElementaryNumericReference(place)
            ? new ClassCheck(test, ClassView.Item) : null;
    }

    /// <summary>What a CLASS test reads of the element it checks: the element itself, or its characters (a reference-modified view of its whole
    /// storage, §2023:8.4.3.3.4 GR5), never its value as a number.</summary>
    private enum ClassView { Item, Characters }

    /// <summary>One CLASS test of an element and the view of the element it reads (<see cref="GroupClassCheck"/>).</summary>
    private sealed record ClassCheck(BoundCondition Test, ClassView View);

    /// <summary>A condition an entry of the operand writes, for one statement: the WHEN phrase's condition-1 of a content-validation entry
    /// (§2002:13.16.61.3 GR22), an INVALID clause's (§2002:13.16.29.3 GR3) or a PRESENT WHEN clause's condition-2, <paramref name="phrase"/> naming
    /// it, bound in the scope of the element that declares the entry, as its screen bound it; for a containing program's entry
    /// (<paramref name="container"/>), the condition the container's screen bound (<see cref="ValidationClauseBindings.TryCondition"/>), refused
    /// (COBOL7363) when it evaluates a function or a method at each use. It is evaluated after stage one, so a reference it makes to an element of the operand reads
    /// the default value stage one established for it, where one is (§2002:13.16.16.3 GR1; <see cref="ReadOf"/>, <see cref="ValidateDefaultReads"/>).
    /// Null, reported, when such a reference is one this stage cannot read the default through, or when its binding was refused (reported by the
    /// screen).
    /// <para>Stage three evaluates the condition at each check, for each occurrence, and only for an element a check reaches, so a function it
    /// activates is activated there (§2023:8.4.3.2.4 GR1: the value "is determined when the function is referenced at runtime"), never hoisted
    /// ahead of the statement's first stage. The activations are drained onto <paramref name="activations"/>, not attached to the condition:
    /// a check may ask the condition in more than one place (<see cref="ContentChecks.On"/>), and each entry's condition-1 decides once per
    /// check whether the entry applies (§2002:13.16.61.3 GR22), so the check runs them once, ahead of its entries.</para></summary>
    private BoundCondition? BindWhen(Core.ConditionContext when, DataItem item, ValidationClauseBindings? container, Operand operand,
        List<BoundStatement> activations, string phrase)
    {
        List<BoundStatement>? taken = null;
        BoundCondition bound;
        if (container is not null)
        {
            // A containing program's entry: its condition as the container's screen bound it, in the container's scope with the counters of the
            // entry and the entries above it nameable (ScreenCondition), which this statement establishes (BindCounters).
            if (!container.TryCondition(item, when, out var carried))
            {
                // The container's screen refused the condition, under the failed compile; nothing else leaves a GLOBAL entry's condition unbound.
                if (!ctx.Edition.HasErrors)
                    throw new InvalidOperationException($"{phrase} was not bound by the program that declares it");
                return null;
            }
            // The functions it activates run at each evaluation (§2023:8.4.3.2.4 GR1), as a statement of the container runs them.
            if (carried is BoundUdfEvaluated staged)
            {
                taken = [.. staged.Activations];
                bound = staged.Inner;
            }
            else bound = carried;
        }
        else
        {
            // The VARYING counters the statement establishes for the entry and the entries above it (§2002:13.16.62.2 SR2) are nameable.
            var counters = CountersInScope(item);
            int errors = ctx.Edition.ErrorsRecorded;
            var mark = host.Window.Mark;
            using (ctx.Data.EnterEntryClauseOf(item)) bound = InCounterScope(counters, () => host.Cond.BindCondition(when));
            if (ctx.Edition.ErrorsRecorded != errors) return null;
            // The functions the condition activates run ahead of it, so it is asked as the evaluation it is: an argument that reads a default reads
            // its selection, filled ahead of the activation.
            taken = host.Window.DrainPerEvaluation(mark);
        }
        BoundCondition asked = taken is null ? bound : new BoundUdfEvaluated(taken, bound);
        if (ValidateDefaultReads.Substitute(asked, p => ReadOf(p, operand), out var unreached) is not { } read)
        {
            UnbuiltDefault(operand, phrase, unreached);
            return null;
        }
        if (taken is null) return read;
        operand.State.Activates = true;
        // The activations as rewritten: each preceded by the selections its arguments read.
        var evaluated = (BoundUdfEvaluated)read;
        activations.AddRange(evaluated.Activations);
        return evaluated.Inner;
    }

    /// <summary>Stage three's checks of one element, built over a place: the element itself, or the default value stage one holds for it.
    /// <paramref name="Entries"/> are one kind, VALID or INVALID (<paramref name="Valid"/>; §2002:13.16.61.2 SR27). <paramref name="Activations"/> are
    /// the function activations the entries' WHEN conditions read, run once per check ahead of the entries (<see cref="BindWhen"/>).
    /// <paramref name="CheckRanges"/>: a THROUGH range that its collating sequence inverts can set EC-RANGE-INVALID (§2023:14.7.8 GR2), whose checking is the VALIDATE
    /// statement's (its guard).</summary>
    private sealed record ContentChecks(IReadOnlyList<ClassCheck> Classes, IReadOnlyList<(Condition88 Values, BoundCondition? When)> Entries,
        IReadOnlyList<BoundStatement> Activations, bool Valid, bool CheckRanges)
    {
        public bool IsEmpty => Classes.Count == 0 && Entries.Count == 0;

        /// <summary>True when the content at <paramref name="at"/> is valid on content, or null when there is no check. Each CLASS test holds
        /// (§2002:13.16.11.3 GR3). An entry whose WHEN condition is false is "as though ... omitted" (§2002:13.16.61.3 GR22); the value is in the
        /// union of the VALID entries' sets when any VALID entry applies (GR23), and in none of the INVALID entries' sets (GR24).</summary>
        public BoundCondition? On(Place at)
        {
            if (IsEmpty) return null;
            var all = new List<BoundCondition>(Classes.Select(c =>
                ClassTestOn(c.Test, ViewPlace(at, c.View))));
            if (Entries.Count > 0)
            {
                var members = new List<BoundCondition>();
                foreach (var (values, when) in Entries)
                {
                    BoundCondition member = new BoundCondition88(at, values, CheckRanges);
                    members.Add(when is null ? member : new BoundLogical(LogicalOperator.And, [when, member]));
                }
                BoundCondition inSet = members.Count == 1 ? members[0] : new BoundLogical(LogicalOperator.Or, members);
                BoundCondition entries;
                if (!Valid) entries = new BoundNot(inSet);
                else if (Entries.Any(e => e.When is null)) entries = inSet;
                else
                {
                    // Every VALID entry has a WHEN phrase: when none applies, no set of allowable values is defined.
                    var whens = Entries.Select(e => e.When!).ToList();
                    BoundCondition anyApplies = whens.Count == 1 ? whens[0] : new BoundLogical(LogicalOperator.Or, whens);
                    entries = new BoundLogical(LogicalOperator.Or, [new BoundNot(anyApplies), inSet]);
                }
                // The conditions above may ask a WHEN twice; the functions it activates run once, ahead of them all.
                all.Add(Activations.Count == 0 ? entries : new BoundUdfEvaluated(Activations, entries));
            }
            return all.Count == 1 ? all[0] : new BoundLogical(LogicalOperator.And, all);
        }
    }

    /// <summary>Whether <paramref name="subject"/>'s entry follows <paramref name="named"/>'s within the subordinate items of
    /// <paramref name="operand"/> (§2002:14.8.46.3 GR10's exception): both are below it and the named item is defined first.</summary>
    private static bool Follows(DataItem subject, DataItem named, DataItem operand) =>
        IsWithin(named, operand) && IsWithin(subject, operand) && named.Uid < subject.Uid;

    private static bool IsWithin(DataItem item, DataItem group)
    {
        for (DataItem? x = item; x is not null; x = x.Parent) if (ReferenceEquals(x, group)) return true;
        return false;
    }

    /// <summary>§2002:13.16.16.3 GR1's circumstance, the test stage two reads per occurrence (the operand's content does not change between the two
    /// stages, GR9): a) an elementary item that is invalid on format, or "of usage display or national and contains all spaces" whatever its
    /// category (an all-spaces <c>PIC ZZZ</c> is valid on format, §2002:13.16.38.4 GR15b, and still takes its default); b) an alphanumeric or
    /// strongly-typed group whose subordinate elementary items are all of usage display, all spaces and none invalid on format; c) a national group
    /// whose subordinate elementary items all contain spaces. With DEFAULT NONE (<paramref name="none"/>) the circumstance is GR4's own: "if the
    /// data item contains all spaces or the data item is elementary and is found to be invalid on format, any DESTINATION clause specified for the
    /// data item is ignored", so a group that contains all spaces whatever its subordinates. Null when the circumstance cannot arise.</summary>
    private BoundCondition? DefaultApplies(Place place, DataItem item, BoundCondition? format, bool none, Operand operand)
    {
        BoundCondition AllSpaces() => new BoundRelational(new BoundFieldOperand(place), RelationalOperator.Equal, new BoundFigurative('S'));
        if (item.IsGroup)
        {
            if (item.GroupUsage is GroupUsage.Bit) return null;
            if (none || item.GroupUsage is GroupUsage.National) return AllSpaces();   // GR4; c)
            if (!SpacesValidOnFormat(place, item, operand, out var editedValid)) return null;   // b)
            return editedValid.Count == 0 ? AllSpaces() : new BoundLogical(LogicalOperator.And, [AllSpaces(), .. editedValid]);
        }
        BoundCondition? invalid = format is null ? null : new BoundNot(format);
        BoundCondition? spaces = item.Pic is { Usage: Usage.Display or Usage.National } ? AllSpaces() : null;   // a)
        return (invalid, spaces) switch
        {
            (null, null) => null,
            ({ } i, null) => i,
            (null, { } sp) => sp,
            ({ } i, { } sp) => new BoundLogical(LogicalOperator.Or, [i, sp]),
        };
    }

    /// <summary>GR1 b)'s condition on the subordinates of the group at <paramref name="group"/> once the group holds all spaces: every subordinate
    /// elementary item is of usage display, and none is invalid on format with the spaces it then holds. A space is valid on format for an
    /// alphanumeric or alphabetic item without a '9' position and invalid for one with a '9' and for a numeric or boolean one (<see cref="FormatTest"/>); an edited item's all-spaces content is
    /// valid exactly when its PICTURE admits it, which its own format test decides at run time, asked of its first occurrence (every occurrence
    /// holds the same spaces), each such test in <paramref name="edited"/>. False when b) cannot hold.</summary>
    private bool SpacesValidOnFormat(Place group, DataItem item, Operand operand, out List<BoundCondition> edited)
    {
        edited = [];
        foreach (var e in Elementaries(item))
        {
            if (e.Pic is not { Usage: Usage.Display } pic) return false;
            if (!ItemCategory.IsEditedCategory(pic))
            {
                if (pic.Category is PicCategory.Alphanumeric && PositionsOf(pic)?.Contains('9') is not true) continue;
                return false;
            }
            if (PlaceCursor.OccurrencePositions(group) is not { } positions
                || ctx.Refs.Places.PlaceForItem(e, [.. positions, .. Enumerable.Repeat<Position>(new PositionConstant(1), e.SubscriptArity - positions.Count)]) is not { } at)
            {
                Unbuilt(operand.Written, $"whether the group '{item.DisplayName}' takes its default depends on the edited item '{e.DisplayName}', which this "
                    + "stage cannot address");
                return false;
            }
            edited.Add(FormatTest(at, e)!);
        }
        return true;
    }

    private static IEnumerable<DataItem> Elementaries(DataItem group) =>
        group.Children.Where(c => c.Renames is null).SelectMany(c => c.IsGroup ? Elementaries(c) : c.IsElementary ? [c] : Enumerable.Empty<DataItem>());

    /// <summary>Stage one's test for one elementary item (§2023:14.9.50.4 GR6 a: "compatibility with the PICTURE, SIGN, and USAGE clauses"): the content
    /// a numeric item holds is a number (the numeric class test, §2023:8.8.4.4.4 GR3n), an alphabetic item holds only letters and spaces (GR3 b) and a
    /// boolean item only 0 and 1 (GR3 e); an edited item's content, and that of an alphanumeric item with 'A' or '9' positions, is one its PICTURE
    /// admits (<see cref="BoundPictureConformance"/>, §2023:13.18.40.4 GR15, GR19). Null for an item every content suits.</summary>
    private static BoundCondition? FormatTest(Place place, DataItem item)
    {
        if (item.Pic is not { } pic) return null;
        if (PositionsOf(pic) is { } positions) return new BoundPictureConformance(new BoundFieldOperand(place), positions);
        if (ItemCategory.IsEditedCategory(pic)) return new BoundPictureConformance(new BoundFieldOperand(place), Positions: null);
        char? kind = pic.Category switch
        {
            PicCategory.Numeric when pic.IsClassNumeric => 'N',
            PicCategory.Boolean => 'B',
            PicCategory.Alphanumeric when pic.IsAlphabetic => 'A',
            _ => null,
        };
        return kind is { } k ? new BoundClassCondition(new BoundFieldOperand(place), k, Negated: false) : null;
    }

    /// <summary>The symbols of a PICTURE whose character positions are checked one by one, independently of each other (§2023:13.18.40.4 GR15): an
    /// alphanumeric-edited or national-edited picture, and an alphanumeric one with an 'A' or a '9' beside its other symbols (GR6 admits "a
    /// combination of symbols from the set 'A', 'X', and '9'", and GR14 NOTE 1 has the 'A' differ from the 'X' "within the execution of a VALIDATE
    /// statement"). Null for a picture all of one symbol, which a class test answers or every content suits, and for a numeric or numeric-edited one,
    /// whose positions depend on each other.</summary>
    private static string? PositionsOf(PicInfo pic) => pic switch
    {
        { IsCharacterEdited: true } => pic.EditMask,
        { Category: PicCategory.Alphanumeric, IsAlphabetic: false, Clause.CharacterString: { } symbols } when symbols.AsSpan().ContainsAny('A', '9') => symbols,
        _ => null,
    };

    private void Unbuilt(string written, string why) =>
        ctx.Edition.Error(DiagnosticCatalog.ValidateOperandUnbuilt,
            $"VALIDATE '{written}': {why}; WiseOwl COBOL does not yet validate an operand of this form, and a "
            + "validation of part of the operand would report as valid a record the standard calls invalid (ISO §2023:14.9.50.4 GR7)");

    /// <summary>One identifier-1 of VALIDATE against §2023:14.9.50.3. The reference-modifier (SR1) is read off the written
    /// reference, before resolution, so a numeric item's reference modification — a shape the resolver defers — is
    /// refused too; the rest ask the resolved place. An unresolvable reference was reported by the resolver. The resolved place,
    /// or null when the operand is refused.</summary>
    private Place? ScreenValidateOperand(Core.DataReferenceContext dref)
    {
        string written = WrittenSource.Of(dref);
        bool ok = true;
        if (ReferenceResolver.ReadWritten(dref).IsReferenceModified)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidateOperandForm,
                $"VALIDATE '{written}' — identifier-1 shall not be reference-modified ({Rule("§2002:14.8.46.2 SR1", "§2014:14.9.46.2 SR1", "§2023:14.9.50.3 SR1")})");
            ok = false;
        }

        // An unresolvable reference was reported by the resolver (an undefined name, a subscript on a non-table item). A shape the
        // resolver DEFERS is reported here, never dropped: the statement is a series of implicit VALIDATEs (GR3)
        // and a member left out of it would validate the others and skip this one, so it fails the compile like every other
        // part of an operand this stage cannot validate. A special register is no "data item described in the file, linkage,
        // local-storage, or working-storage section" (SR1), so that deferral is SR1's refusal; a reference-modified operand
        // (SR1's second sentence, reported above) is not reported twice.
        var answer = host.Operand.ResolveSending(dref);
        if (ok && answer.Outcome == RefOutcome.Deferred && answer.Shape == DeferredShape.UnroutedSpecialRegister)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidateOperandForm,
                $"VALIDATE '{written}' — identifier-1 is a special register, and it shall reference a data item described in the "
                + $"file, linkage, local-storage, or working-storage section ({Rule("§2002:14.8.46.2 SR1", "§2014:14.9.46.2 SR1", "§2023:14.9.50.3 SR1")})");
            return null;
        }
        if ((ok ? answer.PlaceOrReported(ctx.Edition) : answer.Place) is not { } place) return null;

        if (place.DenotedItem is not { } item) return null;   // a reference-modified place: SR1 spoke above

        if (item.Section is null)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidateOperandForm,
                $"VALIDATE '{written}' — identifier-1 shall reference a data item described in the file, linkage, "
                + $"local-storage, or working-storage section ({Rule("§2002:14.8.46.2 SR1", "§2014:14.9.46.2 SR1", "§2023:14.9.50.3 SR1")})");
            ok = false;
        }

        if (!OperandClassScreen.Screen(ctx.Edition, OperandPositions.ValidateIdentifier, place, written)) ok = false;

        if (item.Level == 66)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidateOperandDescription,
                $"VALIDATE '{written}' — identifier-1 shall not reference a 66-level entry ({Rule("§2002:14.8.46.2 SR4", "§2014:14.9.46.2 SR4", "§2023:14.9.50.3 SR4")})");
            ok = false;
        }

        if (item.IsAnyLength)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidateOperandDescription,
                $"VALIDATE '{written}' — identifier-1 shall not be described with the ANY LENGTH clause "
                + $"({Rule("§2002:14.8.46.2 SR5", "§2014:14.9.46.2 SR5", "§2023:14.9.50.3 SR5")})");
            ok = false;
        }

        return ok ? place : null;
    }
}
