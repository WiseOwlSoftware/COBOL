// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The syntax rules of the validation clauses as the data division wrote them, asked once per entry in the procedure phase, before any
/// statement binds (docs/rearchitecture/DESIGN-validate-facility.md).</summary>
internal sealed class ValidationClauseScreen(BinderContext ctx, StatementBindContext host, ValidationClauseScope scope)
{
    /// <summary>The entries whose DEFAULT or DESTINATION clause <see cref="ScreenClauses"/> refused: reported there, once, and left out of every
    /// statement's stage two under the failed compile.</summary>
    private readonly HashSet<DataItem> _refusedClauses = new(ReferenceEqualityComparer.Instance);

    /// <summary>Whether <see cref="ScreenClauses"/> refused the DEFAULT or DESTINATION clause of <paramref name="item"/>'s entry.</summary>
    public bool IsRefused(DataItem item) => _refusedClauses.Contains(item);

    /// <summary>⛔ THE ONE SCREEN OF THE DEFAULT AND DESTINATION CLAUSES (§2002:13.16.16.2, §2002:13.16.17.2), asked of every entry of
    /// the unit that wrote one, whether or not a VALIDATE statement reaches it: a syntax rule is about the entry, not about the statement that runs it.
    /// The MOVE validity each clause defines (DEFAULT SR2, DESTINATION SR1) is the MOVE statement's own screen, framed as the clause's implicit move
    /// (<see cref="MoveBinder.ScreenImplicitMove"/>); DEFAULT SR1 and DESTINATION SR2 and SR3 are COBOL9097. The VALIDATE-STATUS clause's rules are
    /// <see cref="ScreenStatus"/>'s, but SR4, which asks every VALIDATE statement of the group (<see cref="ScreenStatusOperands"/>).</summary>
    public void ScreenClauses()
    {
        int temps = ctx.Data.Temps.Clones.Count;
        scope.DeclareCounters();
        if (scope.ClausesAreSyntax) ScreenEntries();
        // The temporaries the screen made, which the operands, conditions and VARYING expressions of a GLOBAL entry read and write wherever a
        // contained program evaluates them (InheritStep.BridgeScreenTemps).
        if (ctx.Data.State.Clauses.ValidationClauseEntries.Any(c => c.Item.IsGlobalName))
            ctx.Data.State.ValidationBindings.RecordScreenTemps(ctx.Data.Temps.Clones.Skip(temps).Select(c => c.Temp));
    }

    /// <summary>Screen each entry's clauses (<see cref="ScreenClauses"/>), and bind a GLOBAL entry's operands for the programs this element
    /// contains as a statement of this element resolves them (<see cref="ResolveOperands"/>), with the evaluation their resolution stages.</summary>
    private void ScreenEntries()
    {
        foreach (var clauses in scope.EntriesSourceFirst())
        {
            if (ValidationClauseScope.SourceRefused(clauses, _refusedClauses))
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
            using (ctx.Data.EnterEntryClauseOf(clauses.Item)) bound = scope.InCounterScope(scope.CountersInScope(clauses.Item), () => ScreenEntry(clauses));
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

    /// <summary>Screen one entry's clauses, and answer their operands as bound here (null when the subject has no place, under a refused
    /// declaration).</summary>
    private ClauseOperands? ScreenEntry(ValidationClauses clauses)
    {
        var item = clauses.Item;
        string name = scope.Subject(item);
        // PRESENT WHEN SR1 asks the entry's description, not its storage, so a type declaration's own entry is screened too.
        if (clauses.PresentWhen is { } present)
        {
            using var at = ctx.Edition.At(present);
            // A strongly-typed group item: one of a strong type, or a type declaration's own STRONG entry (§2023:8.5.3.3).
            DataItem? strong = null;
            for (DataItem? x = item; x is not null; x = x.Parent) if (StrongTypeModel.DeclaredStrong(x)) strong = x;
            if (item.Level is 1 or 77)
                ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.LevelEntryPresentWhenClausePresent, name, $"{item.Level:00}");
            else if (strong is not null)
                ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.PresentWhenClausePresentWhenClause, name,
                    ReferenceEquals(strong, item) ? "a strongly-typed group item" : "subordinate to a strongly-typed group item");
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
                && scope.Decides(item, d) && DefaultSender(d) is { } sender)
            {
                host.Move.ScreenImplicitMove(sender, [subject], ImplicitMovePhrase.ValidateDefault);
                defaultSender = sender;
            }
        }
        if (clauses.Destination is { } dest)
            foreach (var dref in dest.dataReference())
            {
                using var at = ctx.Edition.At(dref);
                if (!scope.Decides(item, dref)) continue;
                if (host.Receiving.ResolveReceiving(dref) is not { } receiver) continue;   // reported by the resolver
                if (item.IsGlobalName && (receiver.Item is { IsGlobalName: false } ? receiver.Item.DisplayName : LocalNameInPositions(dref)) is { } local)
                    ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.GlobalNameDestinationClauseNamesNot, name, local);
                if (StatusEntries().FirstOrDefault(e => ValidateChecks.IsWithin(e.Clauses.Item, receiver.Item)).Clauses is { } status)
                    ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.DestinationClauseNamingEntryContainsValidate, name,
                        WrittenSource.Of(dref), status.Item.DisplayName,
                        ReferenceEquals(status.Item, receiver.Item) ? "" : "subordinate to it ");
                host.Move.ScreenImplicitMove(new BoundFieldOperand(subject), [receiver], ImplicitMovePhrase.ValidateDestination);
                receivers.Add(new ClauseReceiver(receiver, WrittenSource.Of(dref)));
            }
        if (clauses.Class is { } classClause)
        {
            using var at = ctx.Edition.At(classClause);
            if (!ValidateChecks.IsCharacterClass(subject))
                ctx.Edition.Error(DiagnosticArms.ContentValidationRule.ClassClauseClassSubjectEntryClass, name,
                    StrongTypeModel.IsStrongGroup(item) ? "a strongly-typed group, whose class is its type-name"
                    : VariableLengthCompatibility.IsVariableLength(item) ? "a variable-length group, which is of none of the classes"
                    : OperandClass.ClassOfPlace(subject) is { } c ? $"of class {OperandClass.Name(c)}" : "of none of the classes");
            else if (ClassTest(classClause.validateClassOperand(), new BoundFieldOperand(ValidateChecks.ViewPlace(subject, ValidateChecks.ClassViewOf(subject)))) is { } test)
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
        string name = scope.Subject(item);
        bool clean = true;
        DataItem? odo = null;
        for (DataItem? x = item; x is not null; x = x.Parent) if (x.OccursSpec?.DependingOperand is not null) odo = x;
        if (odo is not null)
        {
            using var at = ctx.Edition.At(clauses.Status[0]);
            using var atPhrase = ctx.Edition.At(odo.OccursSpec!.DependingAt);
            ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.ValidateStatusClauseOccursClauseDepending, name,
                ReferenceEquals(odo, item) ? "its entry contains" : $"is subordinate to '{odo.DisplayName}', whose entry contains");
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
                    ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.PhraseValidateStatusClauseNamesNames, name, stage.GetText());
                    clean = false;
                }
                else if ((on & named) != 0)
                {
                    ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.PhraseValidateStatusClauseNamesTwice, name,
                        stage.GetText().ToUpperInvariant(), EditionInfo.Designated(ctx.Edition.Edition.ChoiceIndicatorRule));
                    clean = false;
                }
                on |= named;
            }
            if (status.refDataReference1 is { } identifier && !scope.Decides(item, identifier)) clean = false;   // each entry of the type is asked
            else if (StatusSender(status) is not { } sender) clean = false;   // reported by the resolver
            else
            {
                // A rule of literal-1 or identifier-1 is reported at it, not at the clause.
                using var atSender = ctx.Edition.At(status.sendingOperand());
                if (sender is BoundStringLiteral { IsZeroLength: true } && ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.ZeroLengthLiteral2014))
                {
                    ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.ValidateStatusClauseSpecifiesZeroLength, name);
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
                if (scope.Decides(item, dref) && ScreenStatusTarget(item, dref) is { } target) targets.Add(target);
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
        string name = scope.Subject(subject), written = WrittenSource.Of(dref);
        if (ctx.Refs.ResolveTableOperand(dref) is not { } named) return null;   // reported by the resolver
        var item = named.Item;
        if (named.IsReferenceModified)
        {
            ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.ValidateStatusClauseWhosePhraseNames, name, written);
            return null;
        }
        int arity = item.SubscriptArity, subjectArity = subject.SubscriptArity;
        Place? place = named.SubscriptCount > 0 || arity == 0 ? host.Operand.ResolveSending(dref).PlaceOrReported(ctx.Edition) : SubjectPlace(item);
        if (place is null) return null;   // reported by the resolver
        // SR4 of a level 66 entry is settled here: no VALIDATE statement may reference one (§2023:14.9.50.3 SR4), and its level-number states
        // no hierarchy (§2023:8.5.1.3.2: entries "introduced by a RENAMES clause" have "no true concept of level"), so it is subordinate to nothing.
        if (place.NamedItem.Level == 66)
        {
            ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.ValidateStatusClauseWhosePhraseNamesLevel, name, written);
            return null;
        }
        if (OperandClass.ClassOfPlace(place) is { } cls and (Table2Class.Index or Table2Class.MessageTag or Table2Class.Object or Table2Class.Pointer))
        {
            ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.ValidateStatusClauseWhosePhraseNamesClass, name, written,
                OperandClass.Name(cls));
            return null;
        }
        IReadOnlyList<long>? literals = null;
        if (arity == 0)
        {
            if (subjectArity > 0)
            {
                ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.ValidateStatusClauseWhosePhraseNamesSubject, name, written);
                return null;
            }
        }
        else if (subjectArity == 0)
        {
            var positions = named.SubscriptCount == arity ? PlaceCursor.OccurrencePositions(place) : null;
            if (positions is null || positions.Count != arity || positions.Any(p => p is not PositionConstant))
            {
                ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.ValidateStatusClauseWhosePhraseNamesEntry, name, written, arity);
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
                ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.ValidateStatusClauseWhosePhraseNamesEntrySubject, name, written);
                return null;
            }
        }
        if (item.IsGlobalName && !subject.IsGlobalName)
        {
            ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.ValidateStatusClauseWhosePhraseNamesGlobal, name, written);
            return null;
        }
        // A type declaration's clause names no operand of a statement; each copy of it does.
        if (!DataForests.InTypeDeclaration(subject)) ctx.Data.State.ValidationBindings.RecordOperandRule(new ValidateStatusOperandRule(item, ctx.Edition, ctx.Edition.Cursor,
            DiagnosticArms.ValidationClauseRule.ValidateStatusClauseWhosePhraseNamesNo.With(name, written)));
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
                rule.Edition.Error(rule.Message);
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
    public IEnumerable<(ValidationClauses Clauses, ValidationClauseBindings? Container, IReadOnlyList<ValidateStatusFacts> Facts)> StatusEntries()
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
        ctx.Edition.Error(DiagnosticArms.ValidationClauseRule.ClassClauseSubjectEntryNotClass, scope.Subject(subject.Item),
            OperandClass.Name(cls), clause, rule);
        return false;
    }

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

    /// <summary>The syntax rules of the content-validation entries that follow one entry (§2002:13.16.61.2 format 5): SR27, the VALID phrase and
    /// the INVALID phrase not both for one conditional variable, and the WHEN phrase's condition-1, bound once here in the scope of the element
    /// that declares the entry so its faults are reported once (each statement binds it again, <see cref="ValidateBinder.ContentChecksOf"/>).</summary>
    private void ScreenContentEntries(ValidationClauses clauses)
    {
        var entries = clauses.ContentEntries;
        if (entries.Count == 0) return;
        if (entries.FirstOrDefault(e => e.Valid != entries[0].Valid) is { } other)
        {
            using var at = ctx.Edition.At(other.Values.DeclaredAt);
            ctx.Edition.Error(DiagnosticArms.ContentValidationRule.FollowedContentValidationEntriesValidPhrase, scope.Subject(clauses.Item));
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
    /// (<see cref="ValidateBinder.BindWhen"/>), for the functions it activates at each evaluation. A GLOBAL entry's condition is recorded as bound here for the
    /// programs this element contains (<see cref="ValidationClauseBindings.TryCondition"/>), which evaluate the container's condition and never
    /// resolve its words in their own scope, with the activations it stages (a <see cref="BoundUdfEvaluated"/>), which those programs run at each
    /// evaluation as this element's statements do.</summary>
    private void ScreenCondition(Core.ConditionContext condition, DataItem item)
    {
        if (!scope.Decides(item, condition)) return;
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

    /// <summary>The operands of <paramref name="clauses"/> as a statement of this element resolves them (<see cref="ValidateBinder.OperandsOf"/>), in the scope of
    /// the source element that declares the entry. Null when they were reported by their resolution.</summary>
    public ClauseOperands? ResolveOperands(ValidationClauses clauses)
    {
        var item = clauses.Item;
        // The VARYING counters of the entry and the entries above it are nameable (a subscript of a DESTINATION receiver or of the DEFAULT identifier,
        // §2023:13.18.64.4 GR4 NOTE): the statement establishes each, for a table it walks (ValidateLoop) or one identifier-1 pins (ValidatePinned).
        var counters = scope.CountersInScope(item);
        using var declaring = ctx.Data.EnterEntryClauseOf(item);   // the entry's own element's names, as ScreenClauses resolved them
        return scope.InCounterScope(counters, () =>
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
    public Place? SubjectPlace(DataItem item) =>
        ctx.Refs.Places.PlaceForItem(item, [.. Enumerable.Repeat<Position>(new PositionConstant(1), item.SubscriptArity)]);

    /// <summary>The DEFAULT clause's explicit value (§2002:13.16.16.3 GR2): literal-1, or identifier-1 as a sending operand; null for DEFAULT NONE
    /// (GR4, "NONE" being a context-sensitive word of the clause, §2023:8.10) and for an identifier the resolver reported.</summary>
    public BoundOperand? DefaultSender(Core.ValidateDefaultClauseContext d)
    {
        if (IsNone(d)) return null;
        return SenderOf(d.sendingOperand(), "a DEFAULT clause's sending operand");
    }

    /// <summary>DEFAULT NONE (§2002:13.16.16.1), whose NONE the grammar reads as the clause's keyword (§2023:8.10).</summary>
    public static bool IsNone(Core.ValidateDefaultClauseContext d) => d.defaultNoneWord() is not null;
}
