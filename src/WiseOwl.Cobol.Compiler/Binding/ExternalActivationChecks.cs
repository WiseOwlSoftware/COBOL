// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ WHICH EC-EXTERNAL CONDITIONS AN ACTIVATION CAN RAISE, ASKED OF THE COMPILATION GROUP (ISO §2023:14.8.4.1: checking "enabled in both the activating and
/// activated runtime elements"). The run time compares an activated element's descriptions with those of every element described before it
/// (<c>ExternalTable</c>), so a condition of two describers can be raised when an activation of one of them has it enabled in both halves:
/// <list type="bullet">
/// <item>the ACTIVATED half is the element's own mask before its environment division (<see cref="UnitChecking.ExternalCheckMask"/>, <see cref="MethodChecking.ExternalCheckMask"/>);</item>
/// <item>the ACTIVATING half is the checking state of the statement that activates it (<see cref="IProfiledStatement.CheckingProfile"/>): a CALL or a function activation by a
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
        foreach (var unit in units)
        {
            var activated = (ExternalChecks)unit.Data.UnitChecking.ExternalCheckMask;
            if (activated == ExternalChecks.None) continue;
            var activators = activations.Where(a => (!ReferenceEquals(a.Activator, unit) || unit.Recursive) && a.Statement is BoundCallProgram call && MayActivate(call, unit))
                .Select(a => a.Statement).ToList();
            bool fromOutside = activators.Count == 0 && unit.Parent is null && !ReferenceEquals(unit, units[0]);
            Record(unit.Data.Files.Declared, activated & (fromOutside ? activated : ActivatingHalf(activators)));
        }
        var invocations = activations.Select(a => a.Statement).Where(s => s is BoundInvoke or BoundInvokeUniversal).ToList();
        foreach (var c in classes)
        {
            RecordHalf(c.Data, c.Symbol.Methods);
            RecordHalf(c.FactoryData, c.Symbol.FactoryMethods);
        }

        void RecordHalf(DataBindResult half, IEnumerable<OoMethodSymbol> methods)
        {
            var activated = methods.Aggregate(ExternalChecks.None, (mask, m) => mask | (ExternalChecks)m.Checking.ExternalCheckMask);
            Record(half.Files.Declared, activated & (invocations.Count == 0 ? activated : ActivatingHalf(invocations)));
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

    private static bool MayActivate(BoundCallProgram call, BoundUnit unit) =>
        call.LiteralName is not { } name || CobolNames.Same(unit.ExternalizedName, name) || CobolNames.Same(unit.Name, name);

    private static ExternalChecks ActivatingHalf(IEnumerable<BoundStatement> activators) =>
        activators.Aggregate(ExternalChecks.None, (mask, s) => ExternalConditions.All
            .Where(c => ((IProfiledStatement)s).CheckingProfile.Enabled(c.Name)).Aggregate(mask, (m, c) => m | c.Check));

    /// <summary>Every CALL, function activation and INVOKE of <paramref name="program"/>, nested statements and the activations its operands' evaluation holds included.</summary>
    private static IEnumerable<BoundStatement> ActivationsIn(BoundProgram? program)
    {
        var pending = new Stack<BoundStatement>(program?.Paragraphs.SelectMany(p => p.Statements) ?? []);
        while (pending.TryPop(out var s))
        {
            if (s is BoundCallProgram or BoundInvoke or BoundInvokeUniversal) yield return s;
            foreach (var child in s.StatementChildren()) pending.Push(child);
            foreach (var step in s.OwnValueParts().SelectMany(BoundValueWalk.SelfAndDescendants).SelectMany(StepsOf)) pending.Push(step);
        }

        static IEnumerable<BoundStatement> StepsOf(object part) => part switch
        {
            BoundUdfEvaluatedExpr e => e.Activations,
            BoundUdfEvaluated c => c.Activations,
            BoundRangeMembership { HighSteps: { } steps } => steps,
            _ => [],
        };
    }
}
