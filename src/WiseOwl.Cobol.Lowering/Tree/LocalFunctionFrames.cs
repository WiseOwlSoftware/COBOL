// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE FRAME OF A BODY'S LOCAL FUNCTIONS: the closure conversion of a local function's captures, the twin of <see cref="Closures"/> for a local function. A
/// <see cref="LocalFunctionDecl"/> reads and writes the enclosing body's locals themselves, not copies (ECMA-334 §12.21.6.2, captured outer variables, which a local function's body
/// captures as a lambda's does). The tree states such a read as the plain <see cref="LocalPlace"/> it is in C#; a back end that writes the function as a method of its own lays
/// those locals out here, as the C# compiler does for a local function no lambda reaches: every local that a local function of the body reads without declaring it
/// is a field of one frame, a value type the body holds as a local, and each local function is a method of the containing type that takes the frame by reference after its
/// own parameters (an instance method where the body has an instance). A parameter of the enclosing method a local function names (<see cref="EnclosingParamPlace"/>) is a field
/// of the frame too, copied there at the method's entry, and the method reads and writes it through the frame from then on, so the method and its functions share one variable.
/// A function that captures nothing still takes the frame when the body has one, so a call between two functions hands it on unchanged.
/// A closure environment of the enclosing body (<see cref="CapturedPlace"/>, a <see cref="DisplayClassDecl"/> the body opens around the function's declaration) that a local
/// function reads is a field of the frame too: the environment's instance, stored there when the body opens it, as the C# compiler hands a local function the display class of
/// the variables it captures from an enclosing lambda scope. The function reads a captured variable through that instance, so the body, its lambdas and its functions share it.
/// <para>A frame a delegate reaches is a class (<see cref="Frame.Delegated"/>): a lambda of the body, inside a local function or not, that calls one of its functions or reads
/// a local the frame holds captures the frame itself, as C# makes the display class of a scope a lambda captures from a class and its local functions methods of that class
/// (Roslyn's closure conversion; a delegate outlives the activation, so no by-reference value may hold the state it reads). Every local function of the body is then a method
/// of the frame's class, and <c>this</c>, which a function or such a lambda reads, a field of it. A local function declared inside another would need a frame of its own per
/// activation of the outer one, which no emitter builds: it is refused with that reason.</para>
/// </summary>
internal static class LocalFunctionFrames
{
    /// <summary>The local functions <paramref name="Functions"/> a body declares, in the order it declares them, and the locals <paramref name="Captured"/> of the body one of them
    /// reads without declaring, in the order of their ids, then the parameters <paramref name="Parameters"/> of the enclosing method one of them names, in the order of their indexes
    /// (the frame's fields), and the closure environments <paramref name="Environments"/> of the body one of them reads, by id. <paramref name="Delegated"/>: a lambda of the body
    /// reaches the frame (<see cref="Reaches"/>), which is then a class; <paramref name="ReadsThis"/>: a function's body or such a lambda's reads <c>this</c>, which a class frame
    /// then holds. Empty <paramref name="Captured"/>, <paramref name="Parameters"/> and <paramref name="Environments"/> and no <paramref name="Delegated"/> are no frame.</summary>
    public sealed record Frame(ImmutableArray<LocalFunctionDecl> Functions, ImmutableArray<Local> Captured, ImmutableArray<EnclosingParamPlace> Parameters,
        ImmutableArray<int> Environments, bool Delegated, bool ReadsThis)
    {
        private readonly ImmutableHashSet<int> _captured = [.. Captured.Select(l => l.Id)];
        private readonly ImmutableHashSet<int> _functions = [.. Functions.Select(f => f.Function.Id)];

        /// <summary>Whether the body holds a frame the functions share: a class one a delegate reaches, or a value the functions take by reference.</summary>
        public bool HasFrame => Delegated || !Captured.IsEmpty || !Parameters.IsEmpty || !Environments.IsEmpty;

        /// <summary>Whether a local function reads the closure environment <paramref name="id"/> of the body, whose instance the frame then holds.</summary>
        public bool HoldsEnvironment(int id) => Environments.Contains(id);

        /// <summary>Whether <paramref name="local"/> lives in the frame.</summary>
        public bool Holds(Local local) => _captured.Contains(local.Id);

        /// <summary>Whether <paramref name="lambda"/>, or a lambda inside it, calls one of the body's local functions or reads a local the frame holds: its delegate then holds the
        /// frame, a class.</summary>
        public bool Reaches(Lambda lambda)
        {
            bool reaches = false;
            EmitWalk.Walk(lambda.Body, node =>
            {
                reaches |= node switch
                {
                    LocalFunctionCall call => _functions.Contains(call.Function.Id),
                    LocalPlace place => Holds(place.Local),
                    _ => false,
                };
                return !reaches;
            });
            return reaches;
        }
    }

    /// <summary>The frame of <paramref name="body"/>, a method's or a lambda's: its local functions, the locals they capture, and whether a lambda of the body reaches them.</summary>
    public static Frame Of(Block body)
    {
        var functions = new List<LocalFunctionDecl>();
        var lambdas = new List<Lambda>();
        Declarations(body, functions, lambdas, insideFunction: null);
        if (functions.Count == 0) return new Frame([], [], [], [], Delegated: false, ReadsThis: false);
        var captured = new SortedDictionary<int, Local>();
        var parameters = new SortedDictionary<int, EnclosingParamPlace>();
        var environments = new SortedSet<int>();
        foreach (var function in functions)
        {
            var reads = References.Of(function.Body);
            foreach (var place in reads.Environments.Where(p => !reads.Opened.Contains(p.EnvironmentId))) environments.Add(place.EnvironmentId);
            foreach (var local in reads.Read.Values.Where(l => !reads.Declared.Contains(l.Id))) captured[local.Id] = local;
            foreach (var parameter in reads.Parameters) parameters.TryAdd(parameter.Index, parameter);
        }
        var frame = new Frame([.. functions], [.. captured.Values], [.. parameters.Values], [.. environments], Delegated: false, ReadsThis: false);
        var delegating = lambdas.Where(frame.Reaches).ToList();
        if (delegating.Count == 0) return frame;
        bool readsThis = functions.Any(f => EmitWalk.Find<ThisPlace>(f.Body).Count > 0) || delegating.Any(l => EmitWalk.Find<ThisPlace>(l.Body).Count > 0);
        return frame with { Delegated = true, ReadsThis = readsThis };
    }

    /// <summary>The local functions of a body and the lambdas made in it (outside every local function, and inside one), stopping at each lambda's body, which is a method of its
    /// own with a frame of its own.</summary>
    private static void Declarations(EmitNode root, List<LocalFunctionDecl> functions, List<Lambda> lambdas, LocalFunctionDecl? insideFunction) => EmitWalk.Walk(root, node =>
    {
        switch (node)
        {
            case LocalFunctionDecl f when insideFunction is not null:
                throw new InvalidOperationException($"the local function '{f.Function.Name}' is declared inside the local function '{insideFunction.Function.Name}': a frame per activation of the outer one is not laid out");
            case LocalFunctionDecl f:
                functions.Add(f);
                Declarations(f.Body, functions, lambdas, f);
                return false;
            case Lambda l:
                lambdas.Add(l);
                return false;
            default:
                return true;
        }
    });

    /// <summary>The locals a body reads or writes and those it declares, the closure environments it reads through and those it opens, and the method parameters it names.</summary>
    private sealed class References
    {
        public readonly Dictionary<int, Local> Read = [];
        public readonly HashSet<int> Declared = [];
        public readonly List<CapturedPlace> Environments = [];
        public readonly HashSet<int> Opened = [];
        public readonly List<EnclosingParamPlace> Parameters = [];

        public static References Of(EmitNode body)
        {
            var references = new References();
            EmitWalk.Walk(body, references.Enter);
            return references;
        }

        private bool Enter(EmitNode node)
        {
            switch (node)
            {
                case LocalPlace p: Read[p.Local.Id] = p.Local; break;
                case LocalDecl d: Declared.Add(d.Local.Id); break;
                case CatchClause { Variable: { } v }: Declared.Add(v.Id); break;
                case IsPattern { Designation: { } d }: Declared.Add(d.Id); Read[d.Id] = d; break;
                case CapturedPlace c: Environments.Add(c); break;
                case EnclosingParamPlace p: Parameters.Add(p); break;
                case DisplayClassDecl e: Opened.Add(e.Id); foreach (var field in e.Fields) Declared.Add(field.Id); break;
                case For { Environment: { } forEnvironment }: Opened.Add(forEnvironment); break;
            }
            return true;
        }
    }
}
