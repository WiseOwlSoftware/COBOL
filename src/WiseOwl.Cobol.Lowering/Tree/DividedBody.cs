// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>One body divided by <see cref="BodyDivision"/>: what is left of it (<see cref="Body"/>), and the parts its runs of statements became (<see cref="Parts"/>). A block past its target first
/// has its large statements reduced, inside out, then its statements moved, run after run, until it is within the target; a run ends early where C# or the tree forbids the move (<see cref="Cut"/>), and
/// the statement that forbids it stays.</summary>
internal sealed class DividedBody
{
    /// <summary>A part's name, signature, the arguments its call passes and its body.</summary>
    internal sealed record Part(string Name, ImmutableArray<ParameterDecl> Parameters, ImmutableArray<EmitExpr> Arguments, EmitType Return, Block Body);

    /// <summary>The least weight that becomes a part: a lighter run is little more than the call that would replace it.</summary>
    private const int LeastPart = 40;

    /// <summary>What a run weighs at least for each local its part is passed: the argument is two nodes of the call, so a lighter run would leave a call as heavy as itself.</summary>
    private const int PassedWeight = 3;

    /// <summary>What a part weighs beside the statements moved to it: its block, the scope of the COBOL statement they were moved from with its block, and the return of 0 at its end.</summary>
    private const int PartWeight = 5;

    /// <summary>The most locals of the body a part is passed. The .NET runtime refuses a method whose arguments take more than some 64 KB of the stack, and a call with thousands of arguments is no
    /// smaller than the statements it replaces.</summary>
    private const int MostPassed = 1_000;

    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Void = new(Primitive.Void);

    private readonly BodyDivision _division;
    private readonly int _bound;
    private readonly ImmutableArray<ParameterDecl> _parameters;
    private readonly bool _returnsValue;
    private readonly Func<EmitBuilder, Part, EmitExpr> _call;
    private readonly Func<string> _nextName;
    private readonly StatementUses _own;                                // what the whole body declares: a local or an environment it does not is the enclosing method's, which a local function captures
    private readonly HashSet<int> _shared = [];                         // the locals a call of a part passes, which are assigned at their declarations
    private readonly List<Part> _parts = [];

    /// <summary>Divide <paramref name="body"/>, of the parameters <paramref name="parameters"/> and the return type <paramref name="returns"/>, to <paramref name="bound"/>. <paramref name="call"/> makes
    /// the call of a part, and <paramref name="nextName"/> names the next one.</summary>
    public DividedBody(BodyDivision division, int bound, Block body, ImmutableArray<ParameterDecl> parameters, EmitType returns, Func<EmitBuilder, Part, EmitExpr> call, Func<string> nextName)
    {
        (_division, _bound, _parameters, _call, _nextName) = (division, bound, parameters, call, nextName);
        _returnsValue = !EmitTypeText.Same(returns, Void);
        _own = StatementUses.Of(body);
        var divided = Reduce(body, bound, null);
        Body = Assigned(divided);
        Parts = [.. _parts.Select(p => p with { Body = Assigned(p.Body) })];
    }

    /// <summary>What is left of the body: its statements, with a call of a part where each run stood.</summary>
    public Block Body { get; }

    /// <summary>The parts, in the order they were made.</summary>
    public ImmutableArray<Part> Parts { get; }

    /// <summary><paramref name="body"/> with a value for each local passed to a part and declared without one: an argument is definitely assigned (C# CS0165), and no statement read the local before it was.</summary>
    private Block Assigned(Block body) => EmitRewrite.Rewrite(body, node => node switch
    {
        LocalDecl { Init: null } d when _shared.Contains(d.Local.Id) => d with { Init = new DefaultValue(d.Local.Type) { Origin = d.Origin } },
        EmitExpr => node,
        _ => null,
    });

    // ── reducing ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    private int Weight(ImmutableArray<EmitStmt> statements) => statements.Sum(_division.Weight);

    /// <summary><paramref name="block"/> reduced to <paramref name="target"/>, as far as its statements can be moved. It is code of the COBOL statement at <paramref name="scope"/>, or of none.</summary>
    private Block Reduce(Block block, int target, StatementSpan? scope)
    {
        var statements = block.Statements;
        int whole = Weight(statements);
        if (whole <= target) return block;
        statements = [.. statements.Select(s => _division.Weight(s) is var weight && weight > target ? Reduce(s, Rest(target, whole - weight), scope) : s)];
        for (int weight = Weight(statements); weight > target;)
        {
            statements = MoveRuns(statements, scope);
            int left = Weight(statements);
            if (left >= weight - weight / 8) break;      // what is left cannot be moved, or is calls alone
            weight = left;
        }
        return block with { Statements = statements };
    }

    /// <summary>What is left of <paramref name="target"/> for one large piece beside <paramref name="others"/>: a small neighbor's weight comes off, so the piece and its neighbors are within the target
    /// together; large neighbors are moved themselves. A target never falls below a quarter of the bound, however deep the statements nest.</summary>
    private int Rest(int target, int others) => others < target / 2 && target - others >= _bound / 4 ? target - others : target;

    /// <summary><paramref name="statement"/> with each block of it past the target reduced; the sections of a switch on a variable then divided over switches in parts; and last, whole blocks of it moved
    /// (the arms of a long ELSE IF chain, each within the target, are past it together).</summary>
    private EmitStmt Reduce(EmitStmt statement, int target, StatementSpan? scope)
    {
        if (statement is StatementScope own) scope = own.Span;
        int whole = _division.Weight(statement);
        var blocks = Blocks(statement);
        statement = Replace(statement, blocks.Where(b => _division.Weight(b) > target).Select(b => (b, Reduce(b, Rest(target, whole - _division.Weight(b)), scope))));
        if (statement is Switch { Value: Load { Place: LocalPlace or ParamPlace } } selection) statement = MoveSections(selection, target, scope);
        // Every block outside the others is one part of the statement's weight, so what a move takes off the block comes off the statement.
        int left = _division.Weight(statement);
        var reduced = new List<(Block, Block)>();
        foreach (var block in Blocks(statement).OrderByDescending(_division.Weight))
        {
            if (left <= target || _division.Weight(block) < LeastPart) break;
            var moved = MoveRuns(block.Statements, scope);
            if (Weight(moved) >= _division.Weight(block)) continue;
            var smaller = block with { Statements = moved };
            left -= _division.Weight(block) - _division.Weight(smaller);
            reduced.Add((block, smaller));
        }
        return Replace(statement, reduced);
    }

    /// <summary>The outermost blocks of <paramref name="statement"/>, which hold the statements inside it.</summary>
    private static List<Block> Blocks(EmitStmt statement)
    {
        if (statement is Block self) return [self];
        var blocks = new List<Block>();
        EmitWalk.Walk(statement, node =>
        {
            if (node is Block block) blocks.Add(block);
            return node is not (Block or EmitExpr or LocalFunctionDecl);
        });
        return blocks;
    }

    private static EmitStmt Replace(EmitStmt statement, IEnumerable<(Block Old, Block New)> blocks)
    {
        var replacements = new Dictionary<object, Block>(ReferenceEqualityComparer.Instance);
        foreach (var (old, @new) in blocks) replacements[old] = @new;
        return replacements.Count == 0 ? statement : EmitRewrite.Rewrite(statement, node => node is Block or EmitExpr ? replacements.GetValueOrDefault(node) ?? node : null);
    }

    /// <summary>The switch <paramref name="selection"/> on a variable with its sections, run after run, moved to switches of the same variable in parts: the section that stands for a run has all its case
    /// values. The default section stays.</summary>
    private Switch MoveSections(Switch selection, int target, StatementSpan? scope)
    {
        while (_division.Weight(selection) is var weight && weight > target)
        {
            // what a switch of a run weighs beside its sections: a section weighs one node and its body
            int around = PartWeight + weight - selection.Sections.Sum(Section);
            var sections = ImmutableArray.CreateBuilder<SwitchSection>();
            for (int first = 0; first < selection.Sections.Length;)
            {
                int end = first + 1;
                for (int run = around + Section(selection.Sections[first]); end < selection.Sections.Length; end++)
                    if ((run += Section(selection.Sections[end])) > _bound) break;
                ImmutableArray<SwitchSection> taken = selection.Sections[first..end];
                ImmutableArray<EmitStmt> one = [new Switch(selection.Value, taken, null) { Origin = selection.Origin }];
                if (MoveRuns(one, scope) is var moved && Weight(moved) < Weight(one))
                    sections.Add(new SwitchSection([.. taken.SelectMany(s => s.Values)], new Block(moved) { Origin = selection.Origin }) { Origin = selection.Origin });
                else
                    sections.AddRange(taken);
                first = end;
            }
            var next = selection with { Sections = sections.ToImmutable() };
            if (_division.Weight(next) >= weight - weight / 8) return next;
            selection = next;
        }
        return selection;

        int Section(SwitchSection section) => 1 + _division.Weight(section.Body);
    }

    // ── moving ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The statements of one block with each run of them within the bound moved to a part.</summary>
    private ImmutableArray<EmitStmt> MoveRuns(ImmutableArray<EmitStmt> statements, StatementSpan? scope)
    {
        var run = new BlockUses(statements, [.. statements.Select(StatementUses.Of)]);
        var kept = ImmutableArray.CreateBuilder<EmitStmt>();
        // a block can have thousands of statements that stay (the declarations of what its other statements share), so the end a run may reach only moves forward, and a statement that ended one run
        // ends the runs that begin before it too
        int reach = 0, weight = PartWeight, stays = 0;
        for (int first = 0; first < statements.Length;)
        {
            for (; reach < statements.Length && (reach <= first || weight + _division.Weight(statements[reach]) <= _bound); reach++) weight += _division.Weight(statements[reach]);
            int from = first;
            int end = Cut(run, first, stays > first ? Math.Min(stays, reach) : reach, ref stays);
            if (end == first) kept.Add(statements[first++]);
            else
            {
                if (Weight(statements[first..end]) >= Math.Max(LeastPart, PassedWeight * Passed(run, first, end))) kept.AddRange(Move(run, first, end, scope));
                else kept.AddRange(statements[first..end]);
                first = end;
            }
            for (; from < first; from++) weight -= _division.Weight(statements[from]);
        }
        return kept.ToImmutable();
    }

    /// <summary>The locals a part of the statements from <paramref name="first"/> up to <paramref name="end"/> would be passed.</summary>
    private int Passed(BlockUses block, int first, int end)
    {
        var declared = new HashSet<int>();
        var passed = new HashSet<int>();
        for (int i = first; i < end; i++) declared.UnionWith(block.Uses[i].Declared);
        for (int i = first; i < end; i++) passed.UnionWith(block.Uses[i].Named.Keys.Where(id => Outside(id, declared)));
        return passed.Count;
    }

    /// <summary>The statements of a block, what each uses, and where the block last names each local and first and last jumps to each label.</summary>
    private sealed class BlockUses
    {
        public ImmutableArray<EmitStmt> Statements { get; }
        public ImmutableArray<StatementUses> Uses { get; }
        public Dictionary<int, int> LastNamed { get; } = [];
        public Dictionary<int, (int First, int Last)> Jumped { get; } = [];

        public BlockUses(ImmutableArray<EmitStmt> statements, ImmutableArray<StatementUses> uses)
        {
            (Statements, Uses) = (statements, uses);
            for (int i = 0; i < uses.Length; i++)
            {
                foreach (int id in uses[i].Named.Keys) LastNamed[id] = i;
                foreach (var jump in uses[i].Leaves.OfType<Goto>())
                    Jumped[jump.Target.Id] = Jumped.TryGetValue(jump.Target.Id, out var range) ? (range.First, i) : (i, i);
            }
        }
    }

    /// <summary>Where a run must end: the statements from <paramref name="first"/> up to the returned index (at most <paramref name="end"/>) can be moved. A statement stays when
    /// <list type="bullet">
    /// <item>it declares a local a statement after the run names, or a label a statement outside the run jumps to: the declaration stays in the block, where both sides reach it;</item>
    /// <item>it names a local the run does not declare and C# passes to no method as this pass would: a reference, a pattern's variable (assigned only where the pattern matched) or one a lambda reads
    /// (CS1628);</item>
    /// <item>it reads a closure environment opened outside it, opens one that holds a parameter of the method, rethrows the exception of a catch outside it, or declares a local function;</item>
    /// <item>it returns a value other than a constant or a variable the caller holds too;</item>
    /// <item>with it the run names more than <see cref="MostPassed"/> locals it does not declare.</item>
    /// </list>
    /// <paramref name="stays"/> becomes the first statement met that stays.</summary>
    private int Cut(BlockUses block, int first, int end, ref int stays)
    {
        // One walk to the first statement that stays wherever the run ends, or whose local or label is named past the end asked for; then the run ends at the last place in it
        // that no declaration's reach crosses: reached[k] is the last statement that names what the k statements from first declare.
        var declared = new HashSet<int>();
        var passed = new HashSet<int>();
        var reached = new List<int> { -1 };
        int at = first;
        for (; at < end; at++)
        {
            var uses = block.Uses[at];
            int reach = reached[^1];
            foreach (int id in uses.Declared) reach = Math.Max(reach, block.LastNamed.GetValueOrDefault(id));
            foreach (int id in uses.Labels) if (block.Jumped.TryGetValue(id, out var jumps)) reach = Math.Max(reach, jumps.First < first ? int.MaxValue : jumps.Last);
            if (reach >= end) break;
            declared.UnionWith(uses.Declared);
            passed.UnionWith(uses.Named.Keys.Where(id => Outside(id, declared)));
            if (passed.Count > MostPassed || uses.Rethrows || uses.DeclaresFunction || uses.CapturesParameter
                || uses.Environments.Any(id => _own.OpenedEnvironments.Contains(id) && !uses.OpenedEnvironments.Contains(id))
                || uses.Named.Any(l => Outside(l.Key, declared) && (l.Value.Type is ByRefType || _own.Patterns.Contains(l.Key) || uses.NamedInLambda.Contains(l.Key)))
                || uses.Parameters.Keys.Any(p => _parameters[p].RefKind == EmitRefKind.Out)
                || uses.Leaves.OfType<Return>().Any(r => r.Value is not (null or Constant or Load { Place: ParamPlace }) && !(r.Value is Load { Place: LocalPlace l } && !declared.Contains(l.Local.Id))))
                break;
            reached.Add(reach);
        }
        if (at < end && at > first) stays = at;   // one that stays at the start says nothing of the runs after it
        for (end = at; ; end--)
        {
            while (reached[end - first] >= end) end--;
            // a run that never completes and leaves only by an exception keeps its last statement in a body that returns a value, whose end C# would find reachable (CS0161)
            if (end == first || !_returnsValue || Completes(block.Statements[end - 1]) || Leaving(block, first, end).Any()) return end;
        }
    }

    /// <summary>Whether the local <paramref name="id"/> is this body's and not one of <paramref name="declared"/>.</summary>
    private bool Outside(int id, HashSet<int> declared) => _own.Declared.Contains(id) && !declared.Contains(id);

    /// <summary>The jumps and returns that leave the run, in order.</summary>
    private static IEnumerable<EmitStmt> Leaving(BlockUses block, int first, int end)
    {
        var labels = block.Uses[first..end].SelectMany(u => u.Labels).ToHashSet();
        return block.Uses[first..end].SelectMany(u => u.Leaves).Where(s => s is not Goto g || !labels.Contains(g.Target.Id));
    }

    /// <summary>What an exit does: the label it jumps to, or the constant or variable it returns.</summary>
    private static object ExitKey(EmitStmt exit) => exit switch
    {
        Goto g => ("goto", g.Target.Id),
        Return { Value: null } => "return",
        Return { Value: Constant c } => ("constant", c.Value),
        Return { Value: Load { Place: LocalPlace l } } => ("local", l.Local.Id),
        Return { Value: Load { Place: ParamPlace p } } => ("parameter", p.Index),
        _ => throw new InvalidOperationException($"DividedBody: a {exit.GetType().Name} is no exit of a run (Cut admits none)"),
    };

    /// <summary>Move the statements of <paramref name="block"/> from <paramref name="first"/> up to <paramref name="end"/> to a new part; the statements that stand in their place.
    /// The part's code is still that of the COBOL statement at <paramref name="scope"/>, whose place an abnormal termination names and a debugger stops at.</summary>
    private ImmutableArray<EmitStmt> Move(BlockUses block, int first, int end, StatementSpan? scope)
    {
        var statements = block.Statements[first..end];
        var uses = block.Uses[first..end];
        var b = new EmitBuilder();
        using var family = b.Family(statements[0].Origin);

        // the signature: the parameters of the body the run names, then its locals
        var declared = uses.SelectMany(u => u.Declared).ToHashSet();
        var parameters = ImmutableArray.CreateBuilder<ParameterDecl>();
        var arguments = ImmutableArray.CreateBuilder<EmitExpr>();
        var parameterIndex = new Dictionary<int, int>();
        var localIndex = new Dictionary<int, int>();
        void Pass(EmitPlace place, string name, bool stored)
        {
            // a declaration states that its variable may be null beside its type, never in it
            var (type, annotation) = place.Type is NullableType annotated ? (annotated.Inner, Nullability.Nullable) : (place.Type, Nullability.Oblivious);
            parameters.Add(b.Stamp(new ParameterDecl(name, type, annotation, null, RefKind: stored ? EmitRefKind.Ref : EmitRefKind.None)));
            arguments.Add(stored ? b.AddressOf(place) : b.Load(place));
        }
        var storedParameters = uses.SelectMany(u => u.StoredParameters).ToHashSet();
        foreach (var place in uses.SelectMany(u => u.Parameters.Values).DistinctBy(p => p.Index).OrderBy(p => p.Index))
        {
            parameterIndex[place.Index] = parameters.Count;
            Pass(place, place.Name, storedParameters.Contains(place.Index));
        }
        var storedLocals = uses.SelectMany(u => u.Stored).ToHashSet();
        foreach (var local in uses.SelectMany(u => u.Named.Values).DistinctBy(l => l.Id).Where(l => Outside(l.Id, declared)).OrderBy(l => l.Id))
        {
            localIndex[local.Id] = parameters.Count;
            _shared.Add(local.Id);
            Pass(b.LocalAt(local), local.Name, storedLocals.Contains(local.Id));
        }

        // the exits, numbered from 1 in the order the run states them
        var exits = Leaving(block, first, end).DistinctBy(ExitKey).ToList();
        var exitNumber = exits.Select((exit, i) => KeyValuePair.Create(ExitKey(exit), i + 1)).ToDictionary();
        bool completes = Completes(statements[^1]);

        object? Moved(object node) => node switch
        {
            LocalPlace l when localIndex.TryGetValue(l.Local.Id, out int i) => new ParamPlace(i, l.Local.Name, l.Local.Type) { Origin = l.Origin },
            ParamPlace p => p with { Index = parameterIndex[p.Index] },
            Goto g when exitNumber.TryGetValue(ExitKey(g), out int n) => Exit(n, g, "goto " + g.Target.Name),
            Return r => Exit(exitNumber[ExitKey(r)], r, "return"),
            EmitExpr e when !NamesPassed(e) => node,        // most expressions name nothing that is passed, and copying a tree is what costs
            Lambda => node,         // a method of its own: its parameters are its own, and it names no local of the caller's (Cut)
            _ => null,
        };
        bool NamesPassed(EmitExpr expression)
        {
            bool names = false;
            EmitWalk.Walk(expression, node => !(names |= node is ParamPlace || (node is LocalPlace l && localIndex.ContainsKey(l.Local.Id))) && node is not Lambda);
            return names;
        }
        static Return Exit(int number, EmitStmt exit, string what) => new(new Constant(Int, number) { Origin = exit.Origin })
        {
            Origin = exit.Origin,
            Comments = [new Comment("the caller's exit: " + what, CommentPlacement.EndOfLine) { Origin = exit.Origin }],
        };
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.AddRange(statements.Select(s => EmitRewrite.Rewrite(s, Moved)));
        if (completes && exits.Count > 0) body.Add(b.Return(b.Constant(Int, 0)));

        var moved = b.Block(body.ToImmutable());
        if (scope is { } statement) moved = b.Block([b.Statement(statement, moved) with { Resumed = true }]);
        var part = new Part(_nextName(), parameters.ToImmutable(), arguments.ToImmutable(), exits.Count > 0 ? Int : Void, moved);
        _parts.Add(part);
        var call = _call(b, part);

        // the call, and the exit it reports; the last exit stands alone where the run always leaves by one, so C# knows the end is not reached
        int tested = completes ? exits.Count : exits.Count - 1;
        var stands = ImmutableArray.CreateBuilder<EmitStmt>();
        stands.Add(tested switch
        {
            <= 0 => b.Do(call),
            1 => b.If(b.Binary(BinaryOp.Equal, call, b.Constant(Int, 1)), b.Block(exits[0])),
            _ => b.Switch(call, [.. exits.Take(tested).Select((exit, i) => b.Section([i + 1], b.Block(exit)))]),
        });
        if (!completes && exits.Count > 0) stands.Add(exits[^1]);
        return stands.ToImmutable();
    }

    /// <summary>Whether control can reach the end of <paramref name="statement"/> (ECMA-334 clause 13.2), false only where C# and the tree's checker know it cannot.</summary>
    private static bool Completes(EmitStmt statement) => statement switch
    {
        Goto or Return or Throw or Rethrow or Loop => false,
        Block b => b.Statements.IsEmpty || Completes(b.Statements[^1]),
        StatementScope s => Completes(s.Body),
        DisplayClassDecl d => Completes(d.Scope),
        If { Else: { } otherwise } i => Completes(i.Then) || Completes(otherwise),
        Try t => (Completes(t.Body) || t.Catches.Any(c => Completes(c.Body))) && (t.Finally is null || Completes(t.Finally)),
        Switch { Default: { } otherwise } s => Completes(otherwise) || s.Sections.Any(section => Completes(section.Body)),
        StringSwitch { Default: { } otherwise } s => Completes(otherwise) || s.Sections.Any(section => Completes(section.Body)),
        _ => true,
    };
}
