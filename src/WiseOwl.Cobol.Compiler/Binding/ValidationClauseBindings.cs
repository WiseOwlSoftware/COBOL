// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One receiver of a DESTINATION clause (§2002:13.16.17.1 identifier-1) as bound, and as written for a message.</summary>
internal readonly record struct ClauseReceiver(Place Place, string Written)
{
    /// <summary>The steps that identify the receiver, run at its store (<c>ValidateBinder.ReceiversOf</c>): a subscript or reference modifier lowered to a
    /// §2023:15.4 temporary, a function it activates. Empty where its positions are read in place, and in the operands the screen binds.</summary>
    public IReadOnlyList<BoundStatement> Identification { get; init; } = [];
}

/// <summary>The operands of one entry's DEFAULT, DESTINATION and VALIDATE-STATUS clauses as bound in the scope of the source element that declares
/// the entry, each DESTINATION receiver identified at its store: <paramref name="DefaultSender"/> the DEFAULT clause's literal-1 or identifier-1 (null for DEFAULT NONE or no DEFAULT clause),
/// <paramref name="Receivers"/> each identifier-1 of the DESTINATION clause in the order written, <paramref name="StatusSenders"/> the literal-1 or
/// identifier-1 of each VALIDATE-STATUS clause in the order written (§2002:13.16.60.3 GR4).</summary>
internal sealed record ClauseOperands(BoundOperand? DefaultSender, IReadOnlyList<ClauseReceiver> Receivers, IReadOnlyList<ClauseSender> StatusSenders)
{
    /// <summary>The steps that identify the DEFAULT identifier (a subscript or reference modifier lowered to a §2023:15.4 temporary, a function it
    /// activates), run where its default is filled (<c>ValidateDefault.Reads</c>): a subscript that reads a VARYING counter is identified at each
    /// occurrence.</summary>
    public IReadOnlyList<BoundStatement> DefaultIdentification { get; init; } = [];

    /// <summary>What the operands' resolution staged ahead of the statement that moves through them (the GET of an object property), carried with a
    /// container's operands for the contained program's statement (<c>ValidateBinder.OperandsOf</c>). Empty for operands a statement resolves
    /// itself, whose staging is already its own.</summary>
    public IReadOnlyList<BoundStatement> Staged { get; init; } = [];
}

/// <summary>A VALIDATE-STATUS clause's literal-1 or identifier-1 and the steps that identify it, run ahead of the clause's move
/// (<see cref="ValidateStatusClause.Reads"/>).</summary>
internal sealed record ClauseSender(BoundOperand Operand, IReadOnlyList<BoundStatement> Identification);

/// <summary>One VALIDATE-STATUS clause of an entry as its screen read it (§2002:13.16.60; §2023:13.18.62): <paramref name="Error"/> true for the
/// ERROR phrase, false for NO ERROR; <paramref name="On"/> the stages the ON phrase names; <paramref name="For"/> each identifier-2 in the order
/// written.</summary>
internal sealed record ValidateStatusFacts(bool Error, ValidateStatusStages On, IReadOnlyList<ValidateStatusFor> For);

/// <summary>One identifier-2 of a VALIDATE-STATUS clause: the data item it names, and its literal subscripts (§2023:13.18.62.3 SR7 a) when the subject
/// of the entry lies in no table and the item does; null when it is not subscripted (the item lies in no table, or in as many as the subject, SR7 b).</summary>
internal sealed record ValidateStatusFor(DataItem Item, IReadOnlyList<long>? Literals);

/// <summary>§2023:13.18.62.3 SR4 for one identifier-2, asked when the whole compilation group is bound: the item <paramref name="Target"/> "shall be
/// the operand of a VALIDATE statement, or shall be subordinate to such an item", reported into <paramref name="Edition"/>, the sink of the element
/// whose entry writes the clause, at <paramref name="At"/> with <paramref name="Message"/> when no VALIDATE statement of the group names it or an item
/// above it.</summary>
internal readonly record struct ValidateStatusOperandRule(DataItem Target, EditionContext Edition, DiagnosticCursor At, DiagnosticMessage Message);

/// <summary>
/// A GLOBAL record's validation clauses, bound once where they are written. A data description
/// entry's clause operands are references written in the source element that declares the entry, so they name what that element sees: a
/// non-global item of its own (§2002:13.16.16.2 has no global-name rule for DEFAULT), or a name a program it contains re-declares
/// (§2023:8.4.6.2.1 GR3a governs a reference written in the contained program, not one written in the container). A program contained in
/// the declaring one may still VALIDATE the record, which is a global name there (§2023:13.18.27.4 GR2), and stage two then moves through
/// the container's clauses (§2002:14.8.46.3 GR6b) and evaluates the container's conditions: PRESENT WHEN (stage selection, §2002:13.16.39.3 GR5),
/// the WHEN phrase of a content-validation entry (stage three, §2002:13.16.61.3 GR22) and INVALID (stage four, §2002:13.16.29.3 GR3). So the
/// declaring element binds each GLOBAL entry's operands and conditions in its own scope, once (<c>ValidationClauseScreen.ScreenClauses</c>), and every
/// contained program's VALIDATE moves through those bound operands and evaluates those bound conditions; it never resolves the clause's words
/// again in its own scope. The roots those operands and conditions reach are bridged and placed in every contained program
/// (<see cref="DataForests.GlobalOperandRoots"/>), as a GLOBAL file's clause operands are, and so are the temporaries the screen made for the
/// functions they activate and the identifications they evaluate (<see cref="ScreenTemps"/>): a function is activated at each evaluation
/// (§2023:8.4.3.2.4 GR1), in whichever program's statement evaluates it, through the activation the screen bound.
/// <para>One per source element (<see cref="DataBindState.ValidationBindings"/>); a contained program reads those of the container that declares the
/// record (<see cref="InheritedGlobals.DeclaringContainer"/>).</para>
/// </summary>
internal sealed class ValidationClauseBindings(ClauseFacts written)
{
    private readonly Dictionary<DataItem, ClauseOperands?> _bound = new(ReferenceEqualityComparer.Instance);

    /// <summary>The validation clauses that describe <paramref name="item"/>, an entry of this source element, or null.</summary>
    internal ValidationClauses? ClausesOf(DataItem item) => written.ValidationClausesOf(item);

    /// <summary>Whether the declaring element's screen bound <paramref name="item"/>'s clauses, and to what. False when the screen did not bind them
    /// (it refused them, under the failed compile).</summary>
    internal bool TryBound(DataItem item, [System.Diagnostics.CodeAnalysis.NotNullWhen(true)] out ClauseOperands? operands) =>
        _bound.TryGetValue(item, out operands);

    /// <summary>Record the operands of a GLOBAL entry's clauses as the declaring element bound them (<c>ValidationClauseScreen.ScreenClauses</c>
    /// only).</summary>
    internal void Record(DataItem item, ClauseOperands operands) => _bound.Add(item, operands);

    private readonly List<DataItem> _screenTemps = [];

    /// <summary>The temporaries the declaring element's screen made while it bound its GLOBAL entries' operands, conditions and VARYING
    /// expressions: a function result, an argument or a §2023:15.4 subscript temporary, which the operands and conditions a contained program
    /// evaluates read and write (<c>InheritStep.OfferScreenTemps</c>).</summary>
    internal IReadOnlyList<DataItem> ScreenTemps => _screenTemps;

    /// <summary>Record the temporaries the screen made (<c>ValidationClauseScreen.ScreenClauses</c> only).</summary>
    internal void RecordScreenTemps(IEnumerable<DataItem> temps) => _screenTemps.AddRange(temps);

    private readonly Dictionary<(DataItem Item, Antlr4.Runtime.ParserRuleContext Condition), BoundCondition> _conditions = [];

    /// <summary>Whether the declaring element's screen bound <paramref name="condition"/> for <paramref name="item"/> (two entries of one type share the
    /// written condition, and each names its own members), the condition-2 of a GLOBAL entry's PRESENT WHEN clause
    /// (§2002:13.16.39), the condition-1 of its INVALID clause (§2002:13.16.29) or of the WHEN phrase of a content-validation entry that follows it
    /// (§2002:13.16.61), and to what: a <see cref="BoundPerEvaluation"/> when it activates a function or a method, whose activations run at each
    /// evaluation. A program the declaring one contains evaluates the condition as bound here, with the VARYING counters it establishes for
    /// the entry (<see cref="CountersOf"/>) and the default values its statement holds (<c>ValidateBinder.BindWhen</c>). False when the screen did
    /// not bind it (it refused it, under the failed compile).</summary>
    internal bool TryCondition(DataItem item, Antlr4.Runtime.ParserRuleContext condition, [System.Diagnostics.CodeAnalysis.NotNullWhen(true)] out BoundCondition? bound) =>
        _conditions.TryGetValue((item, condition), out bound);

    /// <summary>Record a GLOBAL entry's condition as the declaring element bound it (<c>ValidationClauseScreen.ScreenClauses</c> only).</summary>
    internal void RecordCondition(DataItem item, Antlr4.Runtime.ParserRuleContext condition, BoundCondition bound) => _conditions.Add((item, condition), bound);

    private readonly Dictionary<DataItem, BoundCondition> _classTests = new(ReferenceEqualityComparer.Instance);

    /// <summary>The class test <paramref name="item"/>'s CLASS clause makes (§2002:13.16.11.3 GR3: "as described in 8.8.4.1.3, Class
    /// condition"), bound once by the declaring element's screen in its own scope over the entry's subject; each VALIDATE statement, in this
    /// element or a program it contains, asks it of the element it checks (<c>ValidateChecks.ContentChecks</c>). Null when the entry wrote no
    /// CLASS clause or the screen refused it.</summary>
    internal BoundCondition? ClassTestOf(DataItem item) => _classTests.GetValueOrDefault(item);

    /// <summary>Record the class test of <paramref name="item"/>'s CLASS clause (<c>ValidationClauseScreen.ScreenClauses</c> only).</summary>
    internal void RecordClassTest(DataItem item, BoundCondition test) => _classTests.Add(item, test);

    private readonly Dictionary<DataItem, IReadOnlyList<ValidateVaryingModel>> _counters = new(ReferenceEqualityComparer.Instance);

    /// <summary>The counters <paramref name="item"/>'s VARYING clause declares (§2002:13.16.62), declared once by the declaring element's screen
    /// in clause order; each VALIDATE statement, in this element or a program it contains, establishes them for each occurrence of the item
    /// (<c>ValidateBinder.ExpandMembers</c>), and a clause of the entry or of a subordinate entry names them (SR2). Empty when the entry wrote none.</summary>
    internal IReadOnlyList<ValidateVaryingModel> CountersOf(DataItem item) => _counters.GetValueOrDefault(item) ?? [];

    /// <summary>Record the counters of <paramref name="item"/>'s VARYING clause (<c>ValidationClauseScreen.ScreenClauses</c> only).</summary>
    internal void RecordCounters(DataItem item, IReadOnlyList<ValidateVaryingModel> counters) => _counters.Add(item, counters);

    /// <summary>Every entry of this source element that wrote a clause of the validation group, in data-division order: a contained program's VALIDATE
    /// asks its containers' VALIDATE-STATUS entries too (§2002:14.8.46.3 GR6e: "in the order in which their data description entries are specified in
    /// the data division").</summary>
    internal IReadOnlyList<ValidationClauses> Entries => written.ValidationClauseEntries;

    private readonly Dictionary<DataItem, IReadOnlyList<ValidateStatusFacts>> _status = new(ReferenceEqualityComparer.Instance);

    /// <summary>The VALIDATE-STATUS clauses of <paramref name="item"/>'s entry as the declaring element's screen read them, in the order written; empty
    /// when the entry wrote none or the screen refused them.</summary>
    internal IReadOnlyList<ValidateStatusFacts> StatusOf(DataItem item) => _status.GetValueOrDefault(item) ?? [];

    /// <summary>Record the VALIDATE-STATUS clauses of <paramref name="item"/>'s entry (<c>ValidationClauseScreen.ScreenClauses</c> only).</summary>
    internal void RecordStatus(DataItem item, IReadOnlyList<ValidateStatusFacts> status) => _status.Add(item, status);

    private readonly List<ValidateStatusOperandRule> _operandRules = [];

    /// <summary>The identifier-2 of every VALIDATE-STATUS clause this element's screen read, for §2023:13.18.62.3 SR4, which only the whole group can
    /// answer (<c>ValidateStatusOperandRule</c>).</summary>
    internal IReadOnlyList<ValidateStatusOperandRule> OperandRules => _operandRules;

    /// <summary>Record one identifier-2 for §2023:13.18.62.3 SR4 (<c>ValidationClauseScreen.ScreenClauses</c> only).</summary>
    internal void RecordOperandRule(ValidateStatusOperandRule rule) => _operandRules.Add(rule);

    private readonly HashSet<DataItem> _validated = new(ReferenceEqualityComparer.Instance);

    /// <summary>The identifier-1 of every VALIDATE statement this element bound, as the item it references.</summary>
    internal IReadOnlySet<DataItem> Validated => _validated;

    /// <summary>Record the item one VALIDATE statement's identifier-1 references (<c>ValidateBinder.BindOperand</c> only).</summary>
    internal void RecordValidated(DataItem item) => _validated.Add(item);
}
