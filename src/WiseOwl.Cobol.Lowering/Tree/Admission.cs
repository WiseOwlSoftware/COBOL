// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>Which printer the decision is for, and so the status a family needs for the IL printer to take its nodes (kb/Work PB6855, the plan's section 3).</summary>
public enum AdmissionPolicy
{
    /// <summary><c>auto</c>: the IL printer takes a module whose every node is of a <see cref="EmitFamilyStatus.Lowered"/> family. The walk stops at the first decline.</summary>
    Auto,
    /// <summary>An explicit <c>--backend cecil</c> or <c>srm</c>: the floor is <see cref="EmitFamilyStatus.Converted"/>, and every decline is reported.</summary>
    Explicit,
}

/// <summary>One reason the IL printer does not take a module.</summary>
/// <param name="Family">The family that built the node (<see cref="EmitNode.Origin"/>).</param>
/// <param name="Span">The COBOL statement the node lies in, or null outside every <see cref="StatementScope"/>.</param>
/// <param name="Site">For a raw-text node (<see cref="UnconvertedStatements"/>, <see cref="UnconvertedExpr"/>), the emitter member that recorded it; null otherwise.</param>
/// <param name="Text">The reason, in a few words naming the family and what it still does.</param>
public sealed record AdmissionReason(EmitFamily Family, StatementSpan? Span, string? Site, string Text)
{
    /// <inheritdoc/>
    public override string ToString() => Span is null ? Text : $"{Text} ({Span.File}:{Span.Line})";
}

/// <summary>The verdict of <see cref="Admission.Decide"/>.</summary>
/// <param name="Admitted">True when the IL printer takes the module.</param>
/// <param name="Reasons">Why not: empty when admitted; one reason under <see cref="AdmissionPolicy.Auto"/>, every distinct one under <see cref="AdmissionPolicy.Explicit"/>.</param>
public sealed record AdmissionResult(bool Admitted, ImmutableArray<AdmissionReason> Reasons);

/// <summary>
/// ⛔ THE ONE ADMISSION PREDICATE (kb/Work PB6838 plan section 3, PB6855): whether the IL printer takes an <see cref="EmitModule"/>. It walks the tree that would be
/// printed, so the decision cannot disagree with the program: there is no pre-scan of the bound tree and the IL printer has no refusal logic of its own.
/// <list type="number">
/// <item>A node that is <see cref="UnconvertedStatements"/> or <see cref="UnconvertedExpr"/> declines the module. The reason names the emitter that recorded it and the COBOL statement it lies in.</item>
/// <item>A node whose <see cref="EmitNode.Origin"/> family has a status below the policy's floor declines it: <see cref="EmitFamilyStatus.Lowered"/> under <see cref="AdmissionPolicy.Auto"/>,
/// <see cref="EmitFamilyStatus.Converted"/> under <see cref="AdmissionPolicy.Explicit"/>. A shape lowered by another family's code carries that family's origin, so the cross-family
/// decision is recorded by the code that made it.</item>
/// </list>
/// A node of no family (<see cref="EmitFamily.None"/>) is a defect the checker reports, and declines too, so a module never reaches IL with an unattributed node.
/// </summary>
public static class Admission
{
    /// <summary>Decide whether the IL printer takes <paramref name="module"/>, reading family statuses from <paramref name="statuses"/> (<see cref="EmitFamilyStatuses.Current"/> when null).</summary>
    public static AdmissionResult Decide(EmitModule module, AdmissionPolicy policy, EmitFamilyStatuses? statuses = null)
    {
        ArgumentNullException.ThrowIfNull(module);
        var walker = new Walker(policy, statuses ?? EmitFamilyStatuses.Current, module.OoTypes.IsDefault ? [] : [.. module.OoTypes]);
        // The units first: a decline names the emitter that still writes text, and the module's own declaration (built under the hatch's family until the program shell
        // converts) follows them.
        foreach (EmitUnit unit in module.Units)
            walker.Walk(unit.Body, unit.Name);
        walker.Walk(module.Declaration, "module");
        return new AdmissionResult(walker.Reasons.Count == 0, [.. walker.Reasons]);
    }

    /// <summary>The structural pass: one frame per node, the family and the enclosing statement span read from the node's own state (<see cref="EmitShape"/>).</summary>
    private sealed class Walker(AdmissionPolicy policy, EmitFamilyStatuses statuses, HashSet<string> ooTypes) : IEmitShapeSink
    {
        private sealed class Frame(string kind, StatementSpan? span)
        {
            public readonly string Kind = kind;
            public StatementSpan? Span = span;
            public EmitFamily Family;
            public bool IsNode;
            public string? Site;
            /// <summary>A raw-text node's recording: the statements open where the walk stands in it, innermost last, and whether its span is the statement it records as
            /// text (<see cref="ScalarItem"/>).</summary>
            public Stack<(StatementSpan Span, EmitFamily Family)>? OpenStatements;
            public bool Located;
            /// <summary>The construct family of the statement a raw-text node records as text, once located.</summary>
            public EmitFamily StatementFamily;
        }

        private readonly Stack<Frame> _stack = new();
        private readonly HashSet<(EmitFamily, string, string?)> _seen = [];
        private readonly EmitFamilyStatus _floor = policy == AdmissionPolicy.Auto ? EmitFamilyStatus.Lowered : EmitFamilyStatus.Converted;

        public List<AdmissionReason> Reasons { get; } = [];

        /// <summary>True once the walk has what it needs: the first decline under <see cref="AdmissionPolicy.Auto"/>.</summary>
        public bool Done => policy == AdmissionPolicy.Auto && Reasons.Count > 0;

        public void Walk(object node, string root)
        {
            if (!Done) EmitShape.Describe(node, this);
        }

        public void Begin(string kind) => _stack.Push(new Frame(kind, _stack.Count > 0 ? _stack.Peek().Span : null));

        public void End()
        {
            Frame frame = _stack.Pop();
            if (Done || !frame.IsNode) return;   // a type or a member reference states no origin: it is no node of a family
            bool raw = frame.Kind is nameof(UnconvertedStatements) or nameof(UnconvertedExpr) or nameof(UnconvertedMembers);
            string? text = null;
            // A raw-text node is declined in the name of the statement it records as text when it records one (a sentence's run, opened by the member that holds
            // it), else in its own family's name, else by its site alone.
            if (raw && frame.StatementFamily is >= EmitFamily.ProgramShell and <= EmitFamily.NumericExpressions)
                frame.Family = frame.StatementFamily;
            if (raw)
                text = frame.Family is >= EmitFamily.ProgramShell and <= EmitFamily.NumericExpressions
                    ? $"{TitleOf(frame.Family)} still recorded as raw C# text by {frame.Site ?? "an emitter"}"
                    : $"raw C# text recorded by {frame.Site ?? "an emitter"}";
            else if (frame.Family == EmitFamily.None)
                text = $"a {frame.Kind} was built outside every family scope";
            else if (frame.Family == EmitFamily.Unconverted)
                text = $"a {frame.Kind} built by the migration hatch, which no family owns yet";
            else if (statuses.Of(frame.Family) < _floor)
                text = $"{TitleOf(frame.Family)} is {statuses.Of(frame.Family).ToString().ToLowerInvariant()}, below the {_floor.ToString().ToLowerInvariant()} the {(policy == AdmissionPolicy.Auto ? "auto" : "explicit")} back end needs";
            if (text is not null && _seen.Add((frame.Family, text, frame.Site)))
                Reasons.Add(new AdmissionReason(frame.Family, frame.Span, raw ? frame.Site : null, text));
        }

        public void Scalar(string name, object? value)
        {
            if (_stack.Count == 0) return;
            Frame top = _stack.Peek();
            switch (name, value)
            {
                case ("Origin", EmitFamily origin): top.Family = origin; top.IsNode = true; break;
                case ("Site", string site) when top.Kind is nameof(UnconvertedStatements) or nameof(UnconvertedExpr) or nameof(UnconvertedMembers): top.Site = site; break;
                case ("Span", StatementSpan span): top.Span = span; break;
            }
        }

        public void Child(string name, object? node)
        {
            // A node that names a class or interface the module does not declare (EmitModule.OoTypes: one imported from the external repository, which another assembly declares,
            // or an expansion written apart) names a type the tree states nothing more of: the IL printer references no type of another assembly until plan r2 P3 names it by
            // its assembly, so the program waits on the repository, whatever family the node naming it is of.
            if (node is ModuleType type && ooTypes.Contains(type.QualifiedName) && _seen.Add((EmitFamily.Repository, type.QualifiedName, null)))
                Reasons.Add(new AdmissionReason(EmitFamily.Repository, _stack.Count > 0 ? _stack.Peek().Span : null, null,
                    $"{TitleOf(EmitFamily.Repository)} names the class {type.QualifiedName}, which another assembly declares and the IL printer does not reference yet"));
            if (node is not null && !Done) EmitShape.Describe(node, this);
        }

        public void BeginList(string name, int count) { }

        public void EndList() { }

        public void Item(object? node) => Child("", node);

        /// <summary>A raw-text node's recorded operation: the node's span becomes the innermost statement open at its first line of text, so the reason names the statement
        /// still written as text, and not the member that opened the run (a sentence's run holds statements recorded as nodes too).</summary>
        public void ScalarItem(object? value)
        {
            if (value is not RecordedOperation op || _stack.Count == 0) return;
            Frame top = _stack.Peek();
            if (top.Kind is not (nameof(UnconvertedStatements) or nameof(UnconvertedExpr) or nameof(UnconvertedMembers)) || top.Located) return;
            switch (op.Kind)
            {
                case RecordedKind.BeginStatement when op.Span is { } span:
                    (top.OpenStatements ??= new()).Push((span, op.Family));
                    break;
                case RecordedKind.EndStatement when top.OpenStatements is { Count: > 0 } open:
                    open.Pop();
                    break;
                case RecordedKind.Line when top.OpenStatements is { Count: > 0 } open:
                    (top.Span, top.StatementFamily) = open.Peek();
                    top.Located = true;
                    break;
            }
        }

        private static string TitleOf(EmitFamily family) =>
            family is >= EmitFamily.ProgramShell and <= EmitFamily.NumericExpressions ? EmitFamilies.Of(family).Title : family.ToString();
    }
}
