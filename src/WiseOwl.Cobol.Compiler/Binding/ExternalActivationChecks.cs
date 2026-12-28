// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>Which EC-EXTERNAL conditions an activation can raise, asked of the compilation group (ISO §2023:14.8.4.1: checking "enabled in both the activating and
/// activated runtime elements"). The run time compares an activated element's descriptions with those of every element described before it
/// (<c>ExternalTable</c>), so a condition of two describers can be raised when an activation of one of them has it enabled in both halves:
/// <list type="bullet">
/// <item>the activated half is the element's own mask before its environment division (<see cref="UnitChecking.ExternalCheckMask"/>, <see cref="MethodChecking.ExternalCheckMask"/>);</item>
/// <item>the activating half is the checking state of the statement that activates it (<see cref="IProfiledStatement.CheckingProfile"/>): a CALL or a function activation by a
/// literal or a name activates the program of that name, one by an identifier may activate any, and an INVOKE any method of the group. An element cannot
/// activate itself unless it is recursive.</item>
/// </list>
/// An outermost element that no statement of the group activates, and that is not the group's first, is a subprogram whose activator is another compilation's: its checking is
/// not known here, so the condition can be raised if the activated half has it.</summary>
internal sealed class ExternalActivationChecks
{
    private readonly Dictionary<FileModel, ExternalChecks> _raised = new(ReferenceEqualityComparer.Instance);

    public ExternalActivationChecks(ExternalDescribers describers, EditionInfo edition)
    {
        if (!edition.ExternalDisagreementIsRunTime) return;   // the editions before it have no such condition
        var (units, classes) = (describers.Units, describers.Classes);
        var activations = units.SelectMany(u => ActivationsIn(u.Bound).Select(a => (Activator: (BoundUnit?)u, Statement: a)))
            .Concat(classes.SelectMany(c => ActivationsIn(c.Bound).Concat(ActivationsIn(c.FactoryBound))).Select(a => (Activator: (BoundUnit?)null, Statement: a)))
            .ToList();
        var byName = activations.Where(a => a.Statement is BoundCallProgram { LiteralName: not null }).ToLookup(a => ((BoundCallProgram)a.Statement).LiteralName!, CobolNames.Comparer);
        var byIdentifier = new Activators(activations.Where(a => a.Statement is BoundCallProgram { LiteralName: null }));
        foreach (var unit in units)
        {
            var activated = (ExternalChecks)unit.Data.UnitChecking.ExternalCheckMask;
            if (activated == ExternalChecks.None) continue;
            var except = unit.Recursive ? null : unit;
            var named = new Activators(new[] { unit.ExternalizedName, unit.Name }.Distinct(CobolNames.Comparer).SelectMany(name => byName[name]));
            bool fromOutside = !named.AnyBut(except) && !byIdentifier.AnyBut(except) && unit.Parent is null && !ReferenceEquals(unit, units[0]);
            Record(unit.Data.Files.Declared, activated & (fromOutside ? activated : named.HalfBut(except) | byIdentifier.HalfBut(except)));
        }
        var invocations = new Activators(activations.Where(a => a.Statement is BoundInvoke or BoundInvokeUniversal));
        foreach (var c in classes)
        {
            RecordHalf(c.Data, c.Symbol.Methods);
            RecordHalf(c.FactoryData, c.Symbol.FactoryMethods);
        }

        void RecordHalf(DataBindResult half, IEnumerable<OoMethodSymbol> methods)
        {
            var activated = methods.Aggregate(ExternalChecks.None, (mask, m) => mask | (ExternalChecks)m.Checking.ExternalCheckMask);
            Record(half.Files.Declared, activated & (invocations.AnyBut(null) ? invocations.HalfBut(null) : activated));
        }

        void Record(IEnumerable<FileModel> files, ExternalChecks raised)
        {
            if (raised == ExternalChecks.None) return;
            foreach (var f in files) _raised[f] = raised;
        }
    }

    /// <summary>Whether an activation of an element that describes <paramref name="a"/> or <paramref name="b"/> can raise one of <paramref name="conditions"/>.</summary>
    public bool CanRaise(ExternalChecks conditions, FileModel a, FileModel b) =>
        ((_raised.GetValueOrDefault(a) | _raised.GetValueOrDefault(b)) & conditions) != 0;

    /// <summary>The activating statements of one kind: the elements they are in, and for each condition those of them that hold a statement with it enabled. A statement of a class is in no unit.</summary>
    private sealed class Activators
    {
        private static readonly object s_class = new();
        private readonly HashSet<object> _elements = new(ReferenceEqualityComparer.Instance);
        private readonly HashSet<object>[] _enabledIn = [.. ExternalConditions.All.Select(static _ => new HashSet<object>(ReferenceEqualityComparer.Instance))];

        public Activators(IEnumerable<(BoundUnit? Activator, BoundStatement Statement)> activations)
        {
            foreach (var (unit, statement) in activations)
            {
                object element = unit ?? s_class;
                _elements.Add(element);
                for (int i = 0; i < _enabledIn.Length; i++)
                    if (((IProfiledStatement)statement).CheckingProfile.Enabled(ExternalConditions.All[i].Name)) _enabledIn[i].Add(element);
            }
        }

        /// <summary>Whether an element other than <paramref name="except"/> holds one of the statements.</summary>
        public bool AnyBut(BoundUnit? except) => Holds(_elements, except);

        /// <summary>The conditions one of the statements outside <paramref name="except"/> has enabled.</summary>
        public ExternalChecks HalfBut(BoundUnit? except)
        {
            var half = ExternalChecks.None;
            for (int i = 0; i < _enabledIn.Length; i++)
                if (Holds(_enabledIn[i], except)) half |= ExternalConditions.All[i].Check;
            return half;
        }

        private static bool Holds(HashSet<object> elements, BoundUnit? except) => elements.Count > (except is not null && elements.Contains(except) ? 1 : 0);
    }

    /// <summary>Every CALL, function activation and INVOKE of <paramref name="program"/>, nested statements and the activations its operands' evaluation holds included.</summary>
    private static IEnumerable<BoundStatement> ActivationsIn(BoundProgram? program)
    {
        var pending = new Stack<BoundStatement>(program?.Paragraphs.SelectMany(p => p.Statements) ?? []);
        while (pending.TryPop(out var s))
        {
            if (s is BoundCallProgram or BoundInvoke or BoundInvokeUniversal) yield return s;
            foreach (var child in s.StatementChildren()) pending.Push(child);
            foreach (var step in s.OwnValueParts().SelectMany(BoundValueWalk.SelfAndDescendants).SelectMany(BoundStatementTree.EvaluationSteps)) pending.Push(step);
        }
    }
}
