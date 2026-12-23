// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>What the statements of one tree use of the method they stand in (<see cref="DividedBody"/>): the locals, parameters, labels and closure environments they name, store to, declare and leave
/// for. A lambda inside them is a method of its own: only the locals and the environments it reads from outside itself count.</summary>
internal sealed class StatementUses
{
    /// <summary>The locals named, by id.</summary>
    public Dictionary<int, Local> Named { get; } = [];
    /// <summary>The locals stored to, or whose address is taken for more than reading.</summary>
    public HashSet<int> Stored { get; } = [];
    /// <summary>The locals declared, by a declaration, a for, a catch, an out argument or a pattern.</summary>
    public HashSet<int> Declared { get; } = [];
    /// <summary>The declared locals that are a pattern's variables, assigned only where the pattern matched.</summary>
    public HashSet<int> Patterns { get; } = [];
    /// <summary>The locals a lambda names and does not declare.</summary>
    public HashSet<int> NamedInLambda { get; } = [];
    /// <summary>The parameters of the method named, by index.</summary>
    public Dictionary<int, ParamPlace> Parameters { get; } = [];
    /// <summary>The parameters stored to, or whose address is taken for more than reading.</summary>
    public HashSet<int> StoredParameters { get; } = [];
    /// <summary>The labels planted.</summary>
    public HashSet<int> Labels { get; } = [];
    /// <summary>The jumps and the returns, in order.</summary>
    public List<EmitStmt> Leaves { get; } = [];
    /// <summary>The closure environments read or stored through.</summary>
    public HashSet<int> Environments { get; } = [];
    /// <summary>The closure environments opened.</summary>
    public HashSet<int> OpenedEnvironments { get; } = [];
    /// <summary>Whether a <c>throw;</c> stands outside every catch of the statements.</summary>
    public bool Rethrows { get; private set; }
    /// <summary>Whether a closure environment holds a parameter of the method, which its lambdas then share with the whole method.</summary>
    public bool CapturesParameter { get; private set; }
    /// <summary>Whether a local function is declared.</summary>
    public bool DeclaresFunction { get; private set; }

    private int _catches, _lambdas;

    /// <summary>What <paramref name="statement"/> uses.</summary>
    public static StatementUses Of(EmitStmt statement)
    {
        var uses = new StatementUses();
        EmitWalk.Walk(statement, uses.Enter);
        uses.NamedInLambda.ExceptWith(uses.Declared);
        return uses;
    }

    private bool Enter(EmitNode node)
    {
        switch (node)
        {
            case LocalPlace p:
                Named[p.Local.Id] = p.Local;
                if (_lambdas > 0) NamedInLambda.Add(p.Local.Id);
                break;
            case Store s: Stores(s.Place); break;
            case PostIncrement i: Stores(i.Place); break;
            case AddressOf { Kind: not EmitRefKind.In } a:
                Stores(a.Place);
                if (a is { Declares: true, Place: LocalPlace declared }) Declared.Add(declared.Local.Id);
                break;
            case CapturedPlace c: Environments.Add(c.EnvironmentId); break;
            case LocalDecl d: Declared.Add(d.Local.Id); break;
            case IsPattern { Designation: { } d }:
                Declared.Add(d.Id);
                Patterns.Add(d.Id);
                break;
            case DisplayClassDecl e:
                OpenedEnvironments.Add(e.Id);
                CapturesParameter |= !e.Parameters.IsEmpty;
                break;
            case For { Environment: { } environment }: OpenedEnvironments.Add(environment); break;
            case ParamPlace p when _lambdas == 0: Parameters[p.Index] = p; break;
            case Label l when _lambdas == 0: Labels.Add(l.Target.Id); break;
            case Goto or Return when _lambdas == 0: Leaves.Add((EmitStmt)node); break;
            case Rethrow when _catches == 0 && _lambdas == 0: Rethrows = true; break;
            case LocalFunctionDecl: DeclaresFunction = true; return false;
            case CatchClause c:
                if (c.Variable is { } variable) Declared.Add(variable.Id);
                if (c.Filter is { } filter) EmitWalk.Walk(filter, Enter);
                _catches++;
                EmitWalk.Walk(c.Body, Enter);
                _catches--;
                return false;
            case Lambda l:
                _lambdas++;
                EmitWalk.Walk(l.Body, Enter);
                _lambdas--;
                return false;
        }
        return true;
    }

    private void Stores(EmitPlace place)
    {
        if (place is LocalPlace l) Stored.Add(l.Local.Id);
        else if (place is ParamPlace p && _lambdas == 0) StoredParameters.Add(p.Index);
    }
}
