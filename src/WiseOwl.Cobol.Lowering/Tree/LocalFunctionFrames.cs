// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE FRAME OF A BODY'S LOCAL FUNCTIONS: the closure conversion of a local function's captures, the twin of <see cref="Closures"/> for a function no delegate holds. A
/// <see cref="LocalFunctionDecl"/> reads and writes the enclosing body's locals themselves, not copies (ECMA-334 §12.21.6.2, captured outer variables, which a local function's body
/// captures as a lambda's does). The tree states such a read as the plain <see cref="LocalPlace"/> it is in C#; a back end that writes the function as a method of its own lays
/// those locals out here, as the C# compiler does for a local function never converted to a delegate: every local that a local function of the body reads without declaring it
/// is a field of one frame, a value type the body holds as a local, and each local function is a method of the containing type that takes the frame by reference after its
/// own parameters (an instance method where the body has an instance). A parameter of the enclosing method a local function names (<see cref="EnclosingParamPlace"/>) is a field
/// of the frame too, copied there at the method's entry, and the method reads and writes it through the frame from then on, so the method and its functions share one variable.
/// A function that captures nothing still takes the frame when the body has one, so a call between two functions hands it on unchanged.
/// A closure environment of the enclosing body (<see cref="CapturedPlace"/>, a <see cref="DisplayClassDecl"/> the body opens around the function's declaration) that a local
/// function reads is a field of the frame too: the environment's instance, stored there when the body opens it, as the C# compiler hands a local function the display class of
/// the variables it captures from an enclosing lambda scope. The function reads a captured variable through that instance, so the body, its lambdas and its functions share it.
/// <para>What the frame cannot hold is refused with its reason: a by-reference frame lives in the body's activation, so no lambda may call a local function or read a captured
/// local (a delegate outlives the activation); and a local function declared inside another would need a frame of its own per activation of the outer one, which no emitter
/// builds.</para>
/// </summary>
internal static class LocalFunctionFrames
{
    /// <summary>The local functions <paramref name="Functions"/> a body declares, in the order it declares them, and the locals <paramref name="Captured"/> of the body one of them
    /// reads without declaring, in the order of their ids, then the parameters <paramref name="Parameters"/> of the enclosing method one of them names, in the order of their indexes
    /// (the frame's fields), and the closure environments <paramref name="Environments"/> of the body one of them reads, by id. Empty <paramref name="Captured"/>,
    /// <paramref name="Parameters"/> and <paramref name="Environments"/> are no frame.</summary>
    public sealed record Frame(ImmutableArray<LocalFunctionDecl> Functions, ImmutableArray<Local> Captured, ImmutableArray<EnclosingParamPlace> Parameters,
        ImmutableArray<int> Environments)
    {
        private readonly ImmutableHashSet<int> _captured = [.. Captured.Select(l => l.Id)];

        /// <summary>Whether the body holds a frame the functions take by reference.</summary>
        public bool HasFrame => !Captured.IsEmpty || !Parameters.IsEmpty || !Environments.IsEmpty;

        /// <summary>Whether a local function reads the closure environment <paramref name="id"/> of the body, whose instance the frame then holds.</summary>
        public bool HoldsEnvironment(int id) => Environments.Contains(id);

        /// <summary>Whether <paramref name="local"/> lives in the frame.</summary>
        public bool Holds(Local local) => _captured.Contains(local.Id);
    }

    /// <summary>The frame of <paramref name="body"/>, a method's or a lambda's: its local functions and the locals they capture.</summary>
    public static Frame Of(Block body)
    {
        var functions = new List<LocalFunctionDecl>();
        var lambdas = new List<Lambda>();
        new Walker(functions, lambdas, insideFunction: null).Child("", body);
        if (functions.Count == 0) return new Frame([], [], [], []);
        var captured = new SortedDictionary<int, Local>();
        var parameters = new SortedDictionary<int, EnclosingParamPlace>();
        var environments = new SortedSet<int>();
        foreach (var function in functions)
        {
            var reads = new References();
            reads.Child("", function.Body);
            foreach (var place in reads.Environments.Where(p => !reads.Opened.Contains(p.EnvironmentId))) environments.Add(place.EnvironmentId);
            foreach (var local in reads.Read.Values.Where(l => !reads.Declared.Contains(l.Id))) captured[local.Id] = local;
            foreach (var parameter in reads.Parameters) parameters.TryAdd(parameter.Index, parameter);
        }
        var frame = new Frame([.. functions], [.. captured.Values], [.. parameters.Values], [.. environments]);
        foreach (var lambda in lambdas)
        {
            var reads = new References();
            reads.Child("", lambda.Body);
            if (reads.Calls.FirstOrDefault() is { } call)
                throw new InvalidOperationException($"a lambda calls the local function '{call.Name}': its frame is a by-reference value of the body's activation, which no delegate may hold");
            if (reads.Read.Values.FirstOrDefault(frame.Holds) is { } held)
                throw new InvalidOperationException($"a lambda reads the local '{held.Name}', which a local function captures in its by-reference frame, which no delegate may hold");
        }
        return frame;
    }

    /// <summary>The local functions of a body and the lambdas made in it (outside every local function, and inside one), stopping at each lambda's body, which is a method of its
    /// own with a frame of its own.</summary>
    private sealed class Walker(List<LocalFunctionDecl> functions, List<Lambda> lambdas, LocalFunctionDecl? insideFunction) : Sink
    {
        protected override bool Enter(object node)
        {
            switch (node)
            {
                case LocalFunctionDecl f when insideFunction is not null:
                    throw new InvalidOperationException($"the local function '{f.Function.Name}' is declared inside the local function '{insideFunction.Function.Name}': a frame per activation of the outer one is not laid out");
                case LocalFunctionDecl f:
                    functions.Add(f);
                    new Walker(functions, lambdas, f).Child("", f.Body);
                    return false;
                case Lambda l:
                    lambdas.Add(l);
                    return false;
                default:
                    return true;
            }
        }
    }

    /// <summary>The locals a body reads or writes and those it declares, the closure environments it reads through and those it opens, and the local functions it calls.</summary>
    private sealed class References : Sink
    {
        public readonly Dictionary<int, Local> Read = [];
        public readonly HashSet<int> Declared = [];
        public readonly List<CapturedPlace> Environments = [];
        public readonly HashSet<int> Opened = [];
        public readonly List<LocalFunction> Calls = [];
        public readonly List<EnclosingParamPlace> Parameters = [];

        protected override bool Enter(object node)
        {
            switch (node)
            {
                case LocalPlace p: Read[p.Local.Id] = p.Local; break;
                case LocalDecl d: Declared.Add(d.Local.Id); break;
                case CatchClause { Variable: { } v }: Declared.Add(v.Id); break;
                case IsPattern { Designation: { } d }: Declared.Add(d.Id); Read[d.Id] = d; break;
                case CapturedPlace c: Environments.Add(c); break;
                case LocalFunctionCall call: Calls.Add(call.Function); break;
                case EnclosingParamPlace p: Parameters.Add(p); break;
                case DisplayClassDecl e: Opened.Add(e.Id); foreach (var field in e.Fields) Declared.Add(field.Id); break;
                case For { Environment: { } forEnvironment }: Opened.Add(forEnvironment); break;
            }
            return true;
        }
    }

    /// <summary>A walk of every node through the generated description of each kind's state; <see cref="Enter"/> says whether to walk under a node.</summary>
    private abstract class Sink : IEmitShapeSink
    {
        protected abstract bool Enter(object node);

        public void Begin(string kind) { }
        public void End() { }
        public void Scalar(string name, object? value) { }
        public void BeginList(string name, int count) { }
        public void EndList() { }
        public void ScalarItem(object? value) { }
        public void Item(object? node) => Child("", node);

        public void Child(string name, object? node)
        {
            if (node is null || !Enter(node)) return;
            EmitShape.Describe(node, this);
        }
    }
}
