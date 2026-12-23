// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Tests.Conformance.Interruption;

/// <summary>What takes the condition, and how it answers.</summary>
internal enum Handler
{
    /// <summary>No phrase, no WHEN phrase and no USE procedure takes it; checking is enabled.</summary>
    None,

    /// <summary>Checking for the condition is not enabled where the statement is written.</summary>
    Unchecked,

    /// <summary>A USE procedure that completes normally.</summary>
    UseCompletes,

    /// <summary>A USE procedure that executes RESUME AT NEXT STATEMENT.</summary>
    UseResumesNext,

    /// <summary>A USE procedure that executes RESUME AT a procedure-name.</summary>
    UseResumesAt,

    /// <summary>A WHEN phrase of the PERFORM that contains the statement (COBOL-2023), completing normally; a USE procedure for the condition exists too and must not run.</summary>
    When,

    /// <summary>The same, executing RESUME AT NEXT STATEMENT.</summary>
    WhenResumes,
}

/// <summary>Where the statement is interrupted.</summary>
internal enum PointKind
{
    /// <summary>Nowhere: the form's normal execution.</summary>
    Normal,

    /// <summary>The function in the position propagates the nonfatal condition EC-USER-A.</summary>
    Raises,

    /// <summary>The function in the position returns a subscript past the table: the fatal condition EC-BOUND-SUBSCRIPT.</summary>
    OutOfRange,

    /// <summary>The statement's own operation meets its condition (<see cref="Step.Meets"/>).</summary>
    Operation,
}

/// <summary>An interruption point: a kind and, for an operand, the position the tracing function names.</summary>
internal readonly record struct Point(PointKind Kind, int Position = 0)
{
    public override string ToString() => Kind switch
    {
        PointKind.Normal => "normal",
        PointKind.Raises => $"f{Position} raises EC-USER-A",
        PointKind.OutOfRange => $"f{Position} out of range",
        _ => "the operation's condition",
    };
}

/// <summary>One cell of the matrix.</summary>
internal sealed record Cell(StatementForm Form, Point Point, Handler Handler, int Edition)
{
    public override string ToString() => Point.Kind == PointKind.Normal ? $"{Form.Name} / normal" : $"{Form.Name} / {Point} / {Handler}";
}

/// <summary>What a statement's own rule says of a condition that arises while it is executed.</summary>
internal enum StatementRule
{
    /// <summary>Nothing: the edition's general rule applies.</summary>
    ByEdition,

    /// <summary>An arithmetic statement with the SIZE ERROR phrase: a condition while its operands are identified ends it.</summary>
    SizeErrorPhrase,

    /// <summary>CALL: a condition while its arguments are evaluated means that no program is called.</summary>
    Call,

    /// <summary>INVOKE: a condition while its arguments are evaluated means that no method is invoked.</summary>
    Invoke,

    /// <summary>A function or an inline method invocation, in any statement: a condition while its arguments are evaluated means that it is not activated and has no value.</summary>
    Argument,

    /// <summary>GENERATE: the statement goes on with the next report item.</summary>
    Generate,

    /// <summary>TERMINATE: the statement goes on with the next report item.</summary>
    Terminate,

    /// <summary>A format 1 SORT: a USE procedure that does not complete normally, invoked by a statement of the input or output procedure, terminates it.</summary>
    Sort,
}

/// <summary>The condition a statement's operation meets.</summary>
/// <param name="Name">The exception-name.</param>
/// <param name="Fatal">Whether the condition is fatal.</param>
/// <param name="Rule">The rule that sets it to exist.</param>
internal sealed record OperationCondition(string Name, bool Fatal, Rule Rule)
{
    /// <summary>The rule for what the operation has done when the condition is processed.</summary>
    public Rule? Effect { get; init; }

    /// <summary>What the statement's conditional phrase without NOT displays, when the form has the phrase: it takes the condition, and nothing else runs.</summary>
    public string? Phrase { get; init; }

    /// <summary>The rule that gives the condition to the phrase.</summary>
    public Rule? PhraseRule { get; init; }

    /// <summary>The rule that ends the statement when neither a phrase nor a procedure takes the condition; null for a fatal condition, and for one of an argument.</summary>
    public Rule? EndRule { get; init; }

    /// <summary>Whose rule decides what follows: <see cref="StatementRule.ByEdition"/> for a condition of the statement's operation, or the element whose argument met it.</summary>
    public StatementRule Own { get; init; }
}

/// <summary>One step of a statement, in the order of the standard.</summary>
internal abstract record Step
{
    private Step() { }

    /// <summary>The identifier that holds <c>TR (Position)</c> is identified. When the function is a subscript the range check is part of the step.</summary>
    /// <param name="Position">The position.</param>
    /// <param name="Subscript">Whether the function is a subscript.</param>
    /// <param name="Rule">The rule for when the identifier is identified.</param>
    /// <param name="Argument">Whether it is an argument of a function or of an inline method invocation, which is activated by a later step.</param>
    public sealed record Identify(int Position, bool Subscript, Rule Rule, bool Argument = false) : Step;

    /// <summary>A store, a transfer or an input-output operation: an effect that a later interruption does not undo.</summary>
    public sealed record Do(Action<World> Effect) : Step;

    /// <summary>A phrase, a contained statement or an activated element displays a text.</summary>
    public sealed record Say(Func<World, string> Text) : Step;

    /// <summary>The conditional phrase with NOT.</summary>
    public sealed record NotPhrase(string Text) : Step;

    /// <summary>The operation meets its condition, in the cells of <see cref="PointKind.Operation"/>. <paramref name="Before"/> is what the operation did before that.</summary>
    public sealed record Meets(OperationCondition Condition, Action<World> Before) : Step;

    /// <summary>The steps of the cells of <see cref="PointKind.Operation"/>, and those of the others, when the operation's condition changes what the statement does before it.</summary>
    public sealed record Provoked(IReadOnlyList<Step> Then, IReadOnlyList<Step> Else) : Step;

    /// <summary>The steps of <paramref name="Test"/>, then, until <paramref name="Done"/>, the steps of <paramref name="Body"/> and the test again.</summary>
    public sealed record Until(IReadOnlyList<Step> Test, Func<World, bool> Done, IReadOnlyList<Step> Body) : Step;

    /// <summary>Steps that are a statement of their own, so an interruption leaves these steps and no more: a member of a series the standard executes as separate statements
    /// (<paramref name="Rule"/>), or a statement of a procedure that the statement executes (no rule: it is one).</summary>
    public sealed record Separate(IReadOnlyList<Step> Steps, Rule? Rule = null) : Step;

    /// <summary>One report item of a report group that the statement presents.</summary>
    public sealed record ReportItem(IReadOnlyList<Step> Steps) : Step;
}

/// <summary>A result the standard leaves open for some cells of a form.</summary>
/// <param name="In">The cells.</param>
/// <param name="Reason">What the text leaves open.</param>
/// <param name="Items">The items whose value is open while the rest of the cell is compared; null when nothing of the cell is.</param>
internal sealed record OpenResult(Func<Cell, bool> In, string Reason, string[]? Items = null);

/// <summary>One statement form: its text, its declared steps, and what its cells need around it.</summary>
/// <param name="Name">The form's name in the test list.</param>
/// <param name="Statement">The COBOL text; a function <c>TR (n)</c> stands in each operand position that can be interrupted.</param>
/// <param name="Steps">The steps of the statement, in the order of the standard.</param>
internal sealed record StatementForm(string Name, string Statement, params IReadOnlyList<Step> Steps)
{
    /// <summary>The statement's own rule for a condition.</summary>
    public StatementRule Rule { get; init; }

    /// <summary>COBOL statements executed before the statement, and their effect on the items the cell shows.</summary>
    public (string Text, Action<World> Effect) Arrange { get; init; } = ("", static _ => { });

    /// <summary>COBOL statements executed after <see cref="Arrange"/> in a cell whose operation meets its condition; <see cref="Ordinary"/> in every other cell.</summary>
    public string Provoke { get; init; } = "";

    /// <summary>The counterpart of <see cref="Provoke"/> in the other cells.</summary>
    public string Ordinary { get; init; } = "";

    /// <summary>COBOL statements executed after the statement, before its items are shown, and their effect.</summary>
    public (string Text, Action<World> Effect) Settle { get; init; } = ("", static _ => { });

    /// <summary>The handlers the form has no cell for.</summary>
    public IReadOnlyList<Handler> Without { get; init; } = [];

    /// <summary>The results the standard leaves open.</summary>
    public IReadOnlyList<OpenResult> Open { get; init; } = [];

    /// <summary>Whether the rule of <paramref name="identify"/>'s position is the function's: it is an argument, and the statement has no rule for a report item without a value.</summary>
    public StatementRule RuleOf(Step.Identify identify) => identify.Argument && Rule is not (StatementRule.Generate or StatementRule.Terminate) ? StatementRule.Argument : Rule;

    /// <summary>Whether the form has an ending cell for every handler.</summary>
    public bool EveryEnd { get; init; }

    /// <summary>The operand positions, in the order of their first step, and whether each is a subscript.</summary>
    public IReadOnlyList<(int Position, bool Subscript)> Positions =>
        [.. Flatten(Steps).OfType<Step.Identify>().Select(i => (i.Position, i.Subscript)).Distinct()];

    /// <summary>The condition of the form's own operation, or null.</summary>
    public OperationCondition? Condition => Flatten(Steps).OfType<Step.Meets>().SingleOrDefault()?.Condition;

    /// <summary>The form's cells at <paramref name="edition"/>: its normal execution, then each interruption point under each handler that exists for it.</summary>
    public IEnumerable<Cell> Cells(int edition)
    {
        yield return new Cell(this, new Point(PointKind.Normal), Handler.UseCompletes, edition);
        foreach (var (position, subscript) in Positions)
        {
            foreach (Handler h in Offered(edition, Handler.None, Handler.Unchecked, Handler.UseCompletes, Handler.UseResumesNext, Handler.UseResumesAt, Handler.When))
                yield return new Cell(this, new Point(PointKind.Raises, position), h, edition);
            if (!subscript) continue;
            foreach (Handler h in Offered(edition, Handler.UseResumesNext, Handler.UseResumesAt, Handler.WhenResumes))
                yield return new Cell(this, new Point(PointKind.OutOfRange, position), h, edition);
        }
        if (Condition is not { } condition) yield break;
        Handler[] handlers = condition.Fatal
            ? [Handler.UseResumesNext, Handler.UseResumesAt, Handler.WhenResumes]
            : [Handler.None, Handler.UseCompletes, Handler.UseResumesNext, Handler.UseResumesAt, Handler.When];
        foreach (Handler h in Offered(edition, handlers))
            yield return new Cell(this, new Point(PointKind.Operation), h, edition);
    }

    /// <summary>The cells of the form that end the run unit: a fatal condition whose handler completes normally, or that nothing takes. Each needs a run of its own, so a form has the cell in
    /// which the fatal condition is met between a USE procedure and the rest of the statement, and one form has every handler: what ends a run unit does not depend on the statement.</summary>
    public IEnumerable<Cell> EndingCells(int edition)
    {
        Point? point = Positions.Where(p => p.Subscript).Select(p => (Point?)new Point(PointKind.OutOfRange, p.Position)).FirstOrDefault()
            ?? (Condition is { Fatal: true, Phrase: null } c && !c.Name.StartsWith("EC-I-O", StringComparison.Ordinal) ? new Point(PointKind.Operation) : null);
        if (point is not { } p) yield break;
        foreach (Handler h in Offered(edition, EveryEnd ? [Handler.UseCompletes, Handler.None, Handler.When] : [Handler.UseCompletes])) yield return new Cell(this, p, h, edition);
    }

    private IEnumerable<Handler> Offered(int edition, params Handler[] handlers) =>
        handlers.Where(h => !Without.Contains(h) && (edition >= 2023 || h is not (Handler.When or Handler.WhenResumes)));

    private static IEnumerable<Step> Flatten(IEnumerable<Step> steps) => steps.SelectMany(s => s switch
    {
        Step.Provoked c => Flatten(c.Then.Concat(c.Else)),
        Step.Until u => Flatten(u.Test.Concat(u.Body)),
        Step.Separate s1 => Flatten(s1.Steps),
        Step.ReportItem r => Flatten(r.Steps),
        _ => [s],
    });
}
