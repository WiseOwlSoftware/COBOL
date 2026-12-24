// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE MEMBERS THAT EVALUATE A CLAUSE OPERAND'S SUBSCRIPT. A <see cref="PositionEvaluated"/> is a position whose steps — the §2023:15.4
/// temporary's store and any activation it needs — run each time its clause reads it (<c>StatementBinder.BindClauseOccurrences</c>):
/// at an input-output statement for FILE STATUS and RELATIVE KEY (§2002:14.5.4), at each page for a LINAGE operand, at each control break for a
/// CONTROL, at each reference to the table for an OCCURS DEPENDING ON object. Those sites are expressions anywhere in the unit (a place's
/// access path, a lambda, the report construction), and no statement can precede an expression, so the position renders as a call of a
/// generated member, <c>__ClauseSubscript_n()</c>, whose body runs the steps through the ONE statement emitter and returns the value
/// (<c>PlaceTree.PositionOf</c>). Each step is an operand evaluation (<see cref="Compiler.Binding.Bound.BoundStatement.OperandEvaluation"/>),
/// so the statement emitter renders a RESUME landing inside it as the unwinding throw (<c>DispatchState.ResumeLandingNode</c>), which the
/// calling statement's activation site catches (§2023:14.9.33.4 GR2 a)): a member holds no label to jump to.
/// <para>A program class's members are taken once its statements are emitted (<see cref="TakeMembers"/>); the body of one may name
/// another (a step's own place under an evaluated occurs-depending table), so the take emits until none is left. Inside an OO method
/// (<see cref="EnterMethod"/>) the position is a LOCAL FUNCTION of the method instead, because its steps may read the method's own
/// LOCAL-STORAGE, which are locals of the activation; the method body places the functions after its locals
/// (<see cref="TakeMethodFunctions"/>).</para>
/// </summary>
/// <param name="ctx">The unit's emission context.</param>
/// <param name="statements">The one statement emitter, which renders the steps.</param>
/// <param name="declared">The members of the program classes emitted so far, shared by the run unit's units: a containing program's class is
/// emitted before its contained programs', so a position it declares is found here and called on its instance.</param>
internal sealed class ClauseSubscriptMembers(EmitContext ctx, StatementEmitter statements, Dictionary<PositionEvaluated, MethodRef> declared)
{
    private readonly Dictionary<PositionEvaluated, MethodRef> _members = new(ReferenceEqualityComparer.Instance);
    private readonly Queue<PositionEvaluated> _unemitted = new();
    private Dictionary<PositionEvaluated, LocalFunction>? _functions;   // an OO method's, while its statements are emitted
    private readonly Queue<PositionEvaluated> _unemittedFunctions = new();
    private DataEmitter Data => _data ??= new DataEmitter(ctx);
    private DataEmitter? _data;

    /// <summary>The call of <paramref name="position"/>'s member, the member named on first use.</summary>
    public EmitExpr Call(PositionEvaluated position)
    {
        var tree = ctx.RequiredTree("a clause operand's evaluated subscript");
        var b = tree.Builder;
        if (_functions is { } functions)
        {
            if (!functions.TryGetValue(position, out var function))
            {
                functions[position] = function = b.NewLocalFunction($"__ClauseSubscript_{functions.Count}", TypeOf(tree, position));
                _unemittedFunctions.Enqueue(position);
            }
            return b.CallLocal(function);
        }
        // a containing program's clause: its class's member, through its instance (GlobalClauseOccurrences)
        if (declared.TryGetValue(position, out var container)) return tree.Places.CallOnContainer(container);
        if (!_members.TryGetValue(position, out var member))
        {
            _members[position] = member = new MethodRef(tree.Self, $"__ClauseSubscript_{_members.Count}", [], TypeOf(tree, position), false, 0);
            _unemitted.Enqueue(position);
        }
        return b.Call(member, b.Load(b.ThisAt(tree.Self)));
    }

    /// <summary>What the member of <paramref name="position"/> returns: the type of its value's read, which names a temporary the member itself declares
    /// (<see cref="Body"/>), so the temporaries are made known to the read first.</summary>
    private EmitType TypeOf(TreeEmission tree, PositionEvaluated position)
    {
        foreach (var temporary in position.Temporaries.Where(DataEmitter.HasOwnLocal)) Data.TemporaryLocal(temporary);
        return tree.Places.PositionOf(position.Value).Type;
    }

    /// <summary>Begin an OO method's statements: the positions they evaluate are local functions of the method.</summary>
    public void EnterMethod() => _functions = new(ReferenceEqualityComparer.Instance);

    /// <summary>End an OO method's statements: the local functions they named (<see cref="Call"/>), for the method body to place after its
    /// locals.</summary>
    public ImmutableArray<EmitStmt> TakeMethodFunctions(EmitBuilder b)
    {
        var functions = _functions ?? throw new InvalidOperationException("internal: an OO method's clause-subscript functions are taken outside its statements");
        var tree = ctx.RequiredTree("a clause operand's evaluated subscript");
        var declarations = ImmutableArray.CreateBuilder<EmitStmt>();
        while (_unemittedFunctions.TryDequeue(out var position))
            declarations.Add(b.Commented(b.LocalFunctionDecl(functions[position], [], b.Block([.. Body(b, tree, position)])),
                "a clause operand's subscript, evaluated where its clause reads it (ISO §2002:14.5.4)"));
        _functions = null;
        return declarations.ToImmutable();
    }

    /// <summary>The temporaries of <paramref name="position"/>'s steps as locals (one in a cell: the cell saved and restored around them), the steps, through the ONE statement emitter, then the return of its value.</summary>
    private List<EmitStmt> Body(EmitBuilder b, TreeEmission tree, PositionEvaluated position)
    {
        var body = new List<EmitStmt>(Data.TemporaryLocals(position.Temporaries));
        foreach (var step in position.Steps) body.AddRange(statements.EmitStatement(step).Statements);
        body.Add(b.Return(tree.Places.PositionOf(position.Value)));
        var (entry, exit) = ActivationPointerSeed.Around(b, [.. OoEmitter.ActivationPointerSeeds(ctx, b, tree.Self, ctx.Data, position.Temporaries)]);
        // a temporary the views of a step's activation read or store is a captured variable of this scope, as C# captures it
        var scope = Closures.Convert(b, [.. body]);
        return entry.IsEmpty ? [.. scope] : [.. entry, b.Try(b.Block(scope), [], b.Block(exit))];
    }

    /// <summary>Name the members of the program's clause operands that its contained programs read (<see cref="GlobalClauseOccurrences"/>), which
    /// its own code may not name.</summary>
    public void NameGlobal()
    {
        foreach (var position in GlobalClauseOccurrences.Of(ctx.Data.Files.Declared, ctx.Data.Forest.Roots).SelectMany(o => o.Positions).OfType<PositionEvaluated>())
            Call(position);
    }

    /// <summary>The members the unit's code named (<see cref="Call"/>), each running its position's steps and returning its value.</summary>
    public ImmutableArray<EmitMember> TakeMembers(EmitBuilder b)
    {
        var tree = ctx.RequiredTree("a clause operand's evaluated subscript");
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        while (_unemitted.TryDequeue(out var position))
        {
            var member = _members[position];
            members.Add(b.Stamp(new MethodDecl(member.Name, [], member.ReturnType, Nullability.Oblivious, false, Visibility.Private,
                b.Block([.. Body(b, tree, position)]), [])) with
            {
                Comments = [b.Stamp(new Comment("a clause operand's subscript, evaluated where its clause reads it (ISO §2002:14.5.4)", CommentPlacement.OwnLine))],
            });
        }
        foreach (var (position, member) in _members) declared.Add(position, member);
        _members.Clear();
        return members.ToImmutable();
    }
}
