// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ RULE B22, THE NAMES OF A BODY'S VARIABLES (DESIGN-emit-tree.md §6): the declaration spaces of one member's body and of every lambda and local function inside it, and the
/// locals, catch variables, captured variables and parameters each declares by name. A printer names a variable by its <see cref="Local.Name"/> or
/// <see cref="ParameterDecl.Name"/> (the C# printer verbatim), so the names follow C#'s rule (ECMA-334 §7.3, §7.7.1):
/// <list type="bullet">
/// <item>two variables of one name in one declaration space are refused (CS0128);</item>
/// <item>a variable of a function (a member's body, a lambda, a local function) whose name a variable of an enclosing space of the same function has is refused, whichever is
/// declared first: a variable's scope is the whole space that declares it, before its declaration as after (CS0136);</item>
/// <item>a variable of a lambda or local function may have the name of a variable of the function around it (C# lets it shadow), but then the nested body may not name the outer
/// variable where the inner one is in scope: the printed name would be the inner variable's.</item>
/// </list>
/// The spaces are the ones the C# printer writes: a body, each braced block, a <c>for</c>'s or <c>while</c>'s header, a catch. A <see cref="StatementScope"/>'s body and a
/// <see cref="DisplayClassDecl"/>'s scope print among the enclosing block's statements, so they are no space of their own, and the generated names of two statements of one
/// block share its space. The IL emitters address a variable by its identity, so the rule is the C# printer's and the PDB's; the checker holds every back end to it, so a
/// generated name that collides is refused under each. One instance serves a member's body and the bodies nested in it, shared by reference, as the spaces nest across them.
/// </summary>
internal sealed class DeclarationSpaces
{
    private readonly List<Space> _open = [];
    private readonly Dictionary<string, List<Visible>> _visible = new(StringComparer.Ordinal);
    private readonly Dictionary<int, string> _aliases = [];
    private int _nextSpace;

    /// <summary>An open space: the names it declares; the names declared in its closed nested spaces of the same function, each with its description; the variables its
    /// statements and those nested spaces named, each by name to its identity.</summary>
    private sealed class Space(int id, bool function)
    {
        public int Id { get; } = id;
        public bool Function { get; } = function;
        public List<(string Name, string Description)> Own { get; } = [];
        public Dictionary<string, string> Below { get; } = new(StringComparer.Ordinal);
        public Dictionary<string, string> Named { get; } = new(StringComparer.Ordinal);
    }

    /// <summary>A variable in scope: the index of its space among the open ones, its identity and how a finding names it.</summary>
    private readonly record struct Visible(int Index, string Identity, string Description);

    /// <summary>The id of the innermost open space.</summary>
    public int Current => _open[^1].Id;

    /// <summary>Open a declaration space nested in the innermost open one; <paramref name="function"/> when it is the body of a function (a member, a lambda, a local function).</summary>
    public void Open(bool function) => _open.Add(new Space(_nextSpace++, function));

    /// <summary>Close the innermost open space: its variables leave scope, and within one function its names stay held against a later declaration in an enclosing space.</summary>
    public void Close()
    {
        var closed = _open[^1];
        _open.RemoveAt(_open.Count - 1);
        foreach (var (name, _) in closed.Own)
        {
            var visible = _visible[name];
            visible.RemoveAt(visible.Count - 1);
        }
        if (closed.Function || _open.Count == 0) return;
        var parent = _open[^1];
        foreach (var (name, description) in closed.Own) parent.Below.TryAdd(name, description);
        foreach (var (name, description) in closed.Below) parent.Below.TryAdd(name, description);
        foreach (var (name, identity) in closed.Named) parent.Named.TryAdd(name, identity);
    }

    /// <summary>The identity of the local <paramref name="variable"/>: its id, or the parameter it holds when it is a closure environment's captured parameter
    /// (<see cref="Alias"/>).</summary>
    public string IdentityOf(Local variable) => _aliases.TryGetValue(variable.Id, out var parameter) ? parameter : "L" + variable.Id;

    /// <summary>The identity of the parameter at <paramref name="index"/> of the function whose body is the space <paramref name="bodySpace"/>.</summary>
    public static string ParameterIdentity(int bodySpace, int index) => $"P{bodySpace}.{index}";

    /// <summary>A closure environment's captured parameter is the parameter under its own name: <paramref name="variable"/> is named as the parameter <paramref name="parameter"/>.</summary>
    public void Alias(Local variable, string parameter) => _aliases[variable.Id] = parameter;

    /// <summary>Declare the variable <paramref name="name"/> of <paramref name="identity"/> in the innermost open space; the message of the rule it breaks, or null.
    /// <paramref name="description"/> names it (<c>local '__i'</c>) in a finding.</summary>
    public string? Declare(string name, string identity, string description)
    {
        int here = _open.Count - 1;
        var space = _open[here];
        string? broken = null;
        if (!_visible.TryGetValue(name, out var visible)) _visible[name] = visible = [];
        if (visible.Count > 0 && visible[^1] is var outer && !FunctionBetween(outer.Index, here))
            broken = outer.Index == here
                ? $"B22: the {description} is declared in the declaration space of the {outer.Description} (C# CS0128)"
                : $"B22: the {description} is declared in the scope of the {outer.Description}, which an enclosing declaration space of the same function declares (C# CS0136)";
        else if (space.Below.TryGetValue(name, out var nested))
            broken = $"B22: the {description} is declared in a declaration space that encloses the {nested}, declared before it in a nested one of the same function (C# CS0136)";
        else if (space.Named.TryGetValue(name, out var named) && named != identity)
            broken = $"B22: the {description} is declared where its name was already used for another variable, which the printed name would no longer reach";
        visible.Add(new Visible(here, identity, description));
        space.Own.Add((name, description));
        return broken;
    }

    /// <summary>The variable <paramref name="name"/> of <paramref name="identity"/> is named here; the message of the rule it breaks when the name in scope is another variable's
    /// (a lambda's or local function's own variable that shadows the outer one the body names), or null.</summary>
    public string? Name(string name, string identity, string description)
    {
        _open[^1].Named.TryAdd(name, identity);
        if (!_visible.TryGetValue(name, out var visible) || visible.Count == 0 || visible[^1].Identity == identity) return null;
        return $"B22: the {description} is named where the {visible[^1].Description} of a nested function is in scope: the printed name would be that variable's";
    }

    /// <summary>Whether a function's body opens between the open space at <paramref name="outer"/> and the one at <paramref name="inner"/>.</summary>
    private bool FunctionBetween(int outer, int inner)
    {
        for (int i = outer + 1; i <= inner; i++)
            if (_open[i].Function) return true;
        return false;
    }
}
