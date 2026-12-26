// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The flow state of one body's walk (<see cref="EmitBodyChecker"/>): which locals are declared, in scope and definitely assigned at the point the walk has reached, which labels a
/// goto may name there, and which exception handlers enclose it. The checker's arms move it (a branch forks and joins it, a block opens a scope, a store assigns, a jump stops it)
/// and ask it; an operation that can break a rule returns the message of the rule it breaks, or null, and the arm reports it at its node. A lambda's body and a local function's
/// are bodies of their own, each with a flow of its own: a label and a local do not cross them.
/// </summary>
/// <param name="parameters">The body's parameters, whose <c>out</c> ones are held to definite assignment.</param>
/// <param name="isLambda">Whether the body is a lambda's, whose parameters are its delegate's and are held to none.</param>
internal sealed class BodyFlow(ImmutableArray<ParameterDecl> parameters, bool isLambda)
{
    /// <summary>One point of the body: the variables definitely assigned there, or that no control reaches it (after a jump, a return or a throw), where every variable counts as
    /// assigned. A point the walk hands out does not change as the walk goes on.</summary>
    internal sealed class Point(HashSet<int> assigned, bool dead)
    {
        /// <summary>The point no control reaches: joined with any other point it is that other one.</summary>
        public static readonly Point Unreached = new([], dead: true);

        public IReadOnlySet<int> Assigned => assigned;
        public bool Dead => dead;
    }

    /// <summary>One open scope: the locals it declares (a local ends with its scope) and the labels it holds (a goto names one of an enclosing block).</summary>
    private sealed class Scope
    {
        public HashSet<int> Locals { get; } = [];
        public HashSet<int> Labels { get; } = [];
    }

    /// <summary>The body of an enclosing catch or finally, and how many scopes were open where it begins.</summary>
    private readonly record struct Handler(bool IsFinally, int Depth);

    private HashSet<int> _assigned = [];
    private bool _dead;
    private readonly HashSet<int> _declared = [];                       // every local declared so far in this body (a second declaration is a defect)
    private readonly List<Scope> _scopes = [];                          // the open scopes, outermost first
    private readonly HashSet<int> _labelsDeclared = [];                 // every label of the body (duplicates)
    private readonly HashSet<string> _labelNames = new(StringComparer.Ordinal);   // every label name of the body (B8)
    private readonly HashSet<int> _labelsPassed = [];                   // every label whose position has been passed
    private readonly Dictionary<int, Point> _forward = [];              // the flow into a label from the gotos that precede it
    private readonly Dictionary<Logical, Point> _whereTrue = new(ReferenceEqualityComparer.Instance);   // each AND visited, the flow where it is true (WhenTrue)
    private readonly Stack<Handler> _handlers = new();                  // the enclosing handler bodies, innermost on top (B6)

    // ── branches ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The point the walk is at, to come back to or to join.</summary>
    public Point Fork() => new(new HashSet<int>(_assigned), _dead);

    /// <summary>Go on from <paramref name="at"/>: the start of the next branch, or the point where a part that may not run was entered. The result is the point left.</summary>
    public Point Resume(Point at)
    {
        var left = new Point(_assigned, _dead);
        (_assigned, _dead) = (new HashSet<int>(at.Assigned), at.Dead);
        return left;
    }

    /// <summary>Control also arrives here from <paramref name="other"/>: what is assigned on both ways is assigned.</summary>
    public void Join(Point other)
    {
        if (other.Dead) return;
        if (_dead) Resume(other);
        else _assigned.IntersectWith(other.Assigned);
    }

    /// <summary>The walk is at the end of a finally whose region ended at <paramref name="region"/>: control goes on only where both complete, with what either assigned.</summary>
    public void CompleteFinally(Point region)
    {
        _dead |= region.Dead;
        _assigned.UnionWith(region.Assigned);
    }

    /// <summary>A jump, a return or a throw: no control reaches what follows.</summary>
    public void Stop() => Resume(Point.Unreached);

    /// <summary>The conjunction <paramref name="and"/> is true at <paramref name="point"/>, where every operand has run.</summary>
    public void SetWhereTrue(Logical and, Point point) => _whereTrue[and] = point;

    /// <summary>Go on where <paramref name="condition"/>, the expression visited last, is true (C#'s "definitely assigned when true", ECMA-334 §9.4.4): a pattern test's
    /// designation is assigned there, and so is what every operand of an AND assigns.</summary>
    public void WhenTrue(EmitExpr condition)
    {
        if (condition is IsPattern { Designation: { } designation }) Assign(designation.Id);
        else if (condition is Logical conjunction && _whereTrue.TryGetValue(conjunction, out var all)) _assigned.UnionWith(all.Assigned);
    }

    // ── variables ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Open a scope: a block's, or a loop's or a catch's header, whose variables end with it.</summary>
    public void OpenScope() => _scopes.Add(new Scope());

    /// <summary>Close the innermost open scope.</summary>
    public void CloseScope() => _scopes.RemoveAt(_scopes.Count - 1);

    /// <summary>Declare <paramref name="local"/> in the innermost open scope, not yet assigned.</summary>
    public string? Declare(Local local)
    {
        _scopes[^1].Locals.Add(local.Id);
        return _declared.Add(local.Id) ? null : $"local '{local.Name}' is declared twice";
    }

    /// <summary>Declare the variable <paramref name="variable"/> of a closure environment, not yet assigned. It is reached through its environment, so no scope holds it.</summary>
    public string? DeclareCaptured(Local variable)
    {
        _assigned.Remove(variable.Id);
        return _declared.Add(variable.Id) ? null : $"captured variable '{variable.Name}' is declared twice";
    }

    /// <summary>Whether an open scope declares <paramref name="local"/>.</summary>
    public bool InScope(Local local) => _scopes.Exists(scope => scope.Locals.Contains(local.Id));

    /// <summary>The locals the open scopes declare, by id.</summary>
    public IEnumerable<int> LocalsInScope => _scopes.SelectMany(scope => scope.Locals);

    /// <summary>Whether this body has declared the local <paramref name="id"/>.</summary>
    public bool IsDeclared(int id) => _declared.Contains(id);

    /// <summary>The variable <paramref name="id"/> is definitely assigned from here on.</summary>
    public void Assign(int id) => _assigned.Add(id);

    /// <summary>The variable <paramref name="place"/> names is definitely assigned from here on; a place held to no definite assignment changes nothing.</summary>
    public void Assign(EmitPlace place)
    {
        if (AssignedId(place) is { } id) Assign(id);
    }

    /// <summary>Whether the variable <paramref name="id"/> counts as definitely assigned here.</summary>
    public bool IsAssigned(int id) => _dead || _assigned.Contains(id);

    /// <summary>The variables that count as assigned here, by id: every declared one where no control arrives.</summary>
    public HashSet<int> AssignedHere() => [.. _dead ? _declared : _assigned];

    /// <summary>What is wrong with reading <paramref name="place"/> here: it names a variable that is not definitely assigned.</summary>
    public string? Read(EmitPlace place) => AssignedId(place) is not { } id || IsAssigned(id) ? null : place switch
    {
        LocalPlace local => $"local '{local.Local.Name}' is read before it is definitely assigned",
        CapturedPlace captured => $"captured variable '{captured.Variable.Name}' is read {(isLambda ? "by a lambda made " : "")}before it is definitely assigned",
        ParamPlace parameter => $"the out parameter '{parameter.Name}' is read before it is definitely assigned",
        _ => null,
    };

    /// <summary>⛔ AN OUT PARAMETER IS ASSIGNED WHEN THE METHOD RETURNS (C# CS0177; kb/Work PB6912): the caller reads it next. The message for each one that is not definitely
    /// assigned here, <paramref name="where"/> (a <c>return</c>, or the end of the body).</summary>
    public IEnumerable<string> UnassignedOutParameters(string where)
    {
        if (isLambda) yield break;
        for (int i = 0; i < parameters.Length; i++)
            if (parameters[i].RefKind == EmitRefKind.Out && !IsAssigned(OutParameterId(i)))
                yield return $"the out parameter '{parameters[i].Name}' is not definitely assigned at {where}";
    }

    /// <summary>The flow id of the variable an <c>out</c> parameter names (kb/Work PB6912): a local's id is never negative, so parameter <c>i</c> is <c>-1 - i</c>.</summary>
    private static int OutParameterId(int index) => -1 - index;

    /// <summary>The flow id of the variable <paramref name="place"/> names when it is held to definite assignment: a local, a captured variable, or a method's <c>out</c>
    /// parameter; null for every other place.</summary>
    private int? AssignedId(EmitPlace place) => place switch
    {
        LocalPlace local => local.Local.Id,
        CapturedPlace captured => captured.Variable.Id,
        ParamPlace param when !isLambda && param.Index >= 0 && param.Index < parameters.Length && parameters[param.Index].RefKind == EmitRefKind.Out => OutParameterId(param.Index),
        _ => null,
    };

    // ── labels and handlers ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The innermost open scope, a block's, holds the label <paramref name="target"/>; a block declares its labels before its statements are walked, as a goto may precede
    /// one. B8 (kb/Work PB6906): the C# printer writes a label by its name, so no other label of the body has it (CS0140 in one block, CS0158 nested).</summary>
    public string? DeclareLabel(LabelRef target)
    {
        _scopes[^1].Labels.Add(target.Id);
        if (!_labelsDeclared.Add(target.Id)) return $"label '{target.Name}' is declared twice in this body";
        return _labelNames.Add(target.Name) ? null : $"B8: two labels of this body are named '{target.Name}'";
    }

    /// <summary>The walk passes the label <paramref name="target"/>, where every goto that precedes it arrives too.</summary>
    public void PassLabel(LabelRef target)
    {
        _labelsPassed.Add(target.Id);
        if (_forward.Remove(target.Id, out var arriving)) Join(arriving);
    }

    /// <summary>A goto to <paramref name="target"/>, which names a label of an enclosing block and leaves no finally. What is assigned here arrives at a label still ahead, and no
    /// control goes on.</summary>
    public string? Goto(LabelRef target)
    {
        int depth = _scopes.FindLastIndex(scope => scope.Labels.Contains(target.Id));
        if (!_labelsPassed.Contains(target.Id))
        {
            if (_forward.TryGetValue(target.Id, out var earlier)) Join(earlier);
            _forward[target.Id] = Fork();
        }
        Stop();
        if (depth < 0) return $"goto '{target.Name}' names no label of an enclosing block of this body";
        return _handlers.Any(handler => handler.IsFinally && depth < handler.Depth) ? $"goto '{target.Name}' leaves a finally block" : null;
    }

    /// <summary>Enter the body of a catch.</summary>
    public void EnterCatch() => _handlers.Push(new Handler(IsFinally: false, _scopes.Count));

    /// <summary>Enter the body of a finally.</summary>
    public void EnterFinally() => _handlers.Push(new Handler(IsFinally: true, _scopes.Count));

    /// <summary>Leave the innermost handler's body.</summary>
    public void LeaveHandler() => _handlers.Pop();

    /// <summary>What is wrong with a return here: it leaves a finally.</summary>
    public string? Return() => _handlers.Any(handler => handler.IsFinally) ? "a return leaves a finally block" : null;

    /// <summary>What is wrong with <c>throw;</c> here (B6): it stands in a catch body (CS0156; a lambda's body is its own, so a catch around a lambda does not count), and no
    /// finally stands between it and its nearest catch (CS0724).</summary>
    public string? Rethrow() => !_handlers.TryPeek(out var nearest) ? "B6: a rethrow outside a catch"
        : nearest.IsFinally ? "B6: a rethrow stands in a finally (no catch body is nearer to it)" : null;
}
