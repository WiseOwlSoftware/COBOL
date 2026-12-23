// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Tests.Conformance.Interruption;

/// <summary>The items a cell shows after its statement, by name, each as the program displays it.</summary>
internal sealed class World
{
    private readonly Dictionary<string, string> _values = InterruptionProgram.Items.ToDictionary(i => i.Name, i => i.Initial);

    /// <summary>The value of an item.</summary>
    public string this[string item]
    {
        get => _values[item];
        set => _values[item] = _values.ContainsKey(item) ? value.TrimEnd() : throw new ArgumentException($"the program shows no item {item}", nameof(item));
    }

    /// <summary>An item as a number, and the store of a number in the item's own width.</summary>
    public int Number(string item) => int.Parse(this[item], System.Globalization.CultureInfo.InvariantCulture);

    /// <summary>Stores <paramref name="value"/> with the digits the item has.</summary>
    public void Store(string item, int value) => this[item] = value.ToString(new string('0', this[item].Length), System.Globalization.CultureInfo.InvariantCulture);
}

/// <summary>What a cell must show: the texts displayed, in order, and the items after the statement.</summary>
/// <param name="Trace">The displayed texts. One that ends with <see cref="TraceInterpreter.Optional"/> may be absent: the standard does not say whether it is displayed.</param>
/// <param name="Items">The items.</param>
/// <param name="Rules">The rules that were applied, each in the edition's own text.</param>
/// <param name="Open">Why the standard leaves the whole cell open; null when it does not.</param>
/// <param name="OpenItems">The items whose values it leaves open.</param>
internal sealed record Expectation(IReadOnlyList<string> Trace, World Items, IReadOnlyList<string> Rules, string? Open, IReadOnlyList<string> OpenItems);

/// <summary>
/// Computes the expected trace of a cell: it executes the form's declared steps, cuts them at the interruption point, and applies the edition's rules for the handler. It knows nothing
/// of the compiler; every rule it applies is one of <see cref="Rules"/>.
/// </summary>
internal sealed class TraceInterpreter
{
    /// <summary>Where control is after a step.</summary>
    private enum Flow
    {
        /// <summary>At the next step.</summary>
        GoesOn,

        /// <summary>At the next report item.</summary>
        ItemLeft,

        /// <summary>At the implicit CONTINUE after the statement.</summary>
        Left,

        /// <summary>At the implicit CONTINUE after the SORT statement whose procedure was executing.</summary>
        SortLeft,

        /// <summary>At the procedure a RESUME statement names.</summary>
        Transferred,

        /// <summary>The run unit has ended.</summary>
        Ended,
    }

    private readonly Cell _cell;
    private readonly bool _ending;
    private readonly World _world = new();
    private readonly List<string> _trace = [];
    private readonly List<string> _rules = [];
    private string? _open;
    private bool _handled;
    private bool _notActivated;

    /// <summary>Marks a text of a trace that may be absent.</summary>
    public const string Optional = "?";

    private TraceInterpreter(Cell cell, bool ending) => (_cell, _ending) = (cell, ending);

    /// <summary>The expectation of <paramref name="cell"/>. <paramref name="ending"/> says that the cell is one of <see cref="StatementForm.EndingCells"/>.</summary>
    public static Expectation Expect(Cell cell, bool ending = false)
    {
        var run = new TraceInterpreter(cell, ending);
        cell.Form.Arrange.Effect(run._world);
        Flow flow = run.Run(cell.Form.Steps);
        if (flow is Flow.GoesOn or Flow.Left or Flow.SortLeft) run._trace.Add("next");
        if (flow != Flow.Ended) cell.Form.Settle.Effect(run._world);
        OpenResult[] open = [.. cell.Form.Open.Where(o => o.In(cell))];
        return new Expectation(run._trace, run._world, run._rules, run._open ?? open.FirstOrDefault(o => o.Items is null)?.Reason, [.. open.SelectMany(o => o.Items ?? [])]);
    }

    private Flow Run(IReadOnlyList<Step> steps)
    {
        foreach (Step step in steps)
        {
            if (_notActivated && step is not Step.Identify) return Flow.Left;
            Flow flow = Run(step);
            if (flow != Flow.GoesOn) return flow;
        }
        return Flow.GoesOn;
    }

    private Flow Run(Step step)
    {
        switch (step)
        {
            case Step.Identify identify:
                return Identify(identify);
            case Step.Do effect:
                effect.Effect(_world);
                return Flow.GoesOn;
            case Step.Say say:
                _trace.Add(say.Text(_world));
                return Flow.GoesOn;
            case Step.NotPhrase phrase:
                if (_handled) Apply(Rules.NotPhraseSkipped);
                else _trace.Add(phrase.Text);
                return Flow.GoesOn;
            case Step.Meets meets when _cell.Point.Kind == PointKind.Operation:
                meets.Before(_world);
                return Operation(meets.Condition);
            case Step.Meets:
                return Flow.GoesOn;
            case Step.Provoked provoked:
                return Run(_cell.Point.Kind == PointKind.Operation ? provoked.Then : provoked.Else);
            case Step.Until until:
                return Repeat(until);
            case Step.Separate separate:
                return RunSeparate(separate);
            case Step.ReportItem item:
                return Run(item.Steps) is var flow && flow == Flow.ItemLeft ? Flow.GoesOn : flow;
            default:
                throw new InvalidOperationException($"no rule executes a {step.GetType().Name}");
        }
    }

    private Flow Repeat(Step.Until until)
    {
        for (int turns = 0; turns < 100; turns++)
        {
            Flow test = Run(until.Test);
            if (test != Flow.GoesOn) return test;
            if (until.Done(_world)) return Flow.GoesOn;
            Flow body = Run(until.Body);
            if (body != Flow.GoesOn) return body;
        }
        throw new InvalidOperationException($"{_cell}: the declared steps do not end");
    }

    /// <summary>A statement of its own: leaving it goes on with the steps after it, and its handled condition is not one of the statement around it.</summary>
    private Flow RunSeparate(Step.Separate separate)
    {
        bool outer = _handled;
        _handled = false;
        Flow flow = Run(separate.Steps);
        _handled = outer;
        if (flow != Flow.Left) return flow;
        if (separate.Rule is { } rule) Apply(rule);
        return Flow.GoesOn;
    }

    private Flow Identify(Step.Identify identify)
    {
        _trace.Add($"f{identify.Position}{(_notActivated ? Optional : "")}");
        if (_cell.Point.Position != identify.Position) return Flow.GoesOn;
        Apply(identify.Rule);
        if (_cell.Point.Kind == PointKind.Raises) return Nonfatal("EC-USER-A", _cell.Form.RuleOf(identify));
        Apply(Rules.Subscript);
        return Fatal("EC-BOUND-SUBSCRIPT");
    }

    private Flow Operation(OperationCondition condition)
    {
        Apply(condition.Rule);
        if (condition.Effect is { } effect) Apply(effect);
        if (condition.Phrase is { } phrase)
        {
            Apply(condition.PhraseRule!);
            _trace.Add(phrase);
            return Flow.Left;
        }
        if (condition.Fatal) return Fatal(condition.Name);
        if (condition.Own != StatementRule.ByEdition) return Nonfatal(condition.Name, condition.Own);
        if (_cell.Handler == Handler.None)
        {
            Apply(condition.EndRule!);
            return Flow.Left;
        }
        Flow flow = Nonfatal(condition.Name, StatementRule.ByEdition);
        if (flow != Flow.GoesOn) return flow;
        Apply(condition.EndRule!);     // the statement goes on with what its rules give for the condition: its end
        return Flow.Left;
    }

    /// <summary>A nonfatal condition: the edition's general rule, unless there is a rule of its own, <paramref name="own"/>, of the statement or of the function whose argument is
    /// evaluated.</summary>
    private Flow Nonfatal(string condition, StatementRule own)
    {
        switch (_cell.Handler)
        {
            case Handler.Unchecked:
                if (own is StatementRule.Call or StatementRule.Invoke or StatementRule.Argument)
                    _open = "the statement's rule says that no element is activated when a condition exists, and the general rule says that execution continues as if it did not; neither yields";
                Apply(Rules.NotChecked);
                return Flow.GoesOn;
            case Handler.None:
                Apply(Rules.NoHandler);
                if (own == StatementRule.SizeErrorPhrase)
                    _open = "the rule of the SIZE ERROR phrase ends the statement after the condition is processed, and does not say whether a condition that nothing takes was";
                return ByOwnRule(own);
            case Handler.UseCompletes:
                Take("D", condition);
                if (own is not (StatementRule.ByEdition or StatementRule.Sort)) return ByOwnRule(own);
                if (condition.StartsWith("EC-I-O", StringComparison.Ordinal))
                {
                    Apply(Rules.UseCompletesInputOutput);
                    return Flow.Left;
                }
                Apply(Rules.UseCompletes);
                return _cell.Edition >= 2023 ? Flow.Left : Flow.GoesOn;
            case Handler.UseResumesNext:
                Take("D", condition);
                return ResumedNext();
            case Handler.UseResumesAt:
                Take("D", condition);
                Apply(Rules.ResumeAt);
                return Flow.Transferred;
            case Handler.When:
                Apply(Rules.WhenBeforeUse);
                Take("W", condition);
                Apply(Rules.WhenNonfatal);
                return Flow.Left;
            default:
                throw new InvalidOperationException($"{_cell}: {_cell.Handler} is no handler of a nonfatal condition");
        }
    }

    /// <summary>The statement's own rule for a condition while its operands are identified, or, without one, that the statement goes on.</summary>
    private Flow ByOwnRule(StatementRule own)
    {
        switch (own)
        {
            case StatementRule.ByEdition or StatementRule.Sort:
                return Flow.GoesOn;
            case StatementRule.SizeErrorPhrase:
                Apply(Rules.SizeErrorPhraseCeases);
                return Flow.Left;
            case StatementRule.Call:
                return NotActivated(Rules.CallArguments);
            case StatementRule.Invoke:
                return NotActivated(Rules.InvokeArguments);
            case StatementRule.Argument:
                Apply(Rules.FunctionArguments);
                Apply(Rules.FunctionValue);
                return Flow.Left;
            case StatementRule.Generate:
                Apply(Rules.GenerateItems);
                return Flow.ItemLeft;
            case StatementRule.Terminate:
                Apply(Rules.TerminateItems);
                return Flow.ItemLeft;
            default:
                throw new InvalidOperationException($"{own} has no rule");
        }
    }

    /// <summary>No element is activated. The arguments are evaluated together, and the rule that ends the statement after the condition does not say whether those that follow the
    /// interrupted one still are; COBOL-2023 leaves the statement when a USE procedure returns.</summary>
    private Flow NotActivated(Rule rule)
    {
        Apply(rule);
        if (_cell is { Edition: >= 2023, Handler: Handler.UseCompletes }) return Flow.Left;
        _notActivated = true;
        return Flow.GoesOn;
    }

    /// <summary>A fatal condition: the statement stops where it is; only a RESUME statement continues the run unit.</summary>
    private Flow Fatal(string condition)
    {
        Apply(Rules.FatalInterrupts);
        switch (_cell.Handler)
        {
            case Handler.UseResumesNext:
                Take("D", condition);
                return ResumedNext();
            case Handler.UseResumesAt:
                Take("D", condition);
                Apply(Rules.ResumeAt);
                return Flow.Transferred;
            case Handler.WhenResumes:
                Apply(Rules.WhenBeforeUse);
                Take("W", condition);
                Apply(Rules.ResumeNext);
                return Flow.Left;
            case Handler.UseCompletes when _ending:
                Take("D", condition);
                Apply(Rules.FatalUseCompletes);
                return Flow.Ended;
            case Handler.When when _ending:
                Apply(Rules.WhenBeforeUse);
                Take("W", condition);
                Apply(Rules.FatalWhenCompletes);
                return Flow.Ended;
            case Handler.None when _ending:
                Apply(Rules.FatalNoHandler);
                return Flow.Ended;
            default:
                throw new InvalidOperationException($"{_cell}: {_cell.Handler} does not continue the run unit after a fatal condition");
        }
    }

    /// <summary>Where RESUME AT NEXT STATEMENT in a USE procedure sends control: after the statement in which the condition arose, unless that statement is one of a SORT's procedure. The
    /// procedure then did not complete normally, and the SORT is terminated.</summary>
    private Flow ResumedNext()
    {
        Apply(Rules.ResumeNext);
        if (_cell.Form.Rule != StatementRule.Sort) return Flow.Left;
        Apply(Rules.ResumeIsNotNormal);
        Apply(Rules.SortTerminated);
        return Flow.SortLeft;
    }

    private void Take(string handler, string condition)
    {
        _trace.Add($"{handler} {condition}");
        _world["HS"] = _world["FS"];
        _handled = true;
    }

    private void Apply(Rule rule)
    {
        string text = rule.At(_cell.Edition).TrimEnd();
        if (!_rules.Contains(text)) _rules.Add(text);
    }
}
