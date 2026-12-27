// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// How a large body is divided over several methods. A procedure division is one dispatch method, and the time the JIT takes for a method grows
/// with about the cube of its exception clauses, of which every statement under enabled checking has several; a method also holds at most 65,534 locals. This pass over the finished module moves runs of
/// statements out of a body whose weight (<see cref="Weight"/>) is past <see cref="Bound"/> into parts, members beside it, until neither the body nor a part is past the bound.
/// <para>A part is the statements themselves, moved (<see cref="DividedBody"/>): the pass reads no COBOL construct, so no transfer of control has a rule of its own here. What a run shares with the
/// rest of its body is stated in the part's signature, and what leaves it in the part's result:</para>
/// <list type="bullet">
/// <item>a local or a parameter the run names and does not declare is a parameter of the part, by reference when the run stores to it (<c>__pc</c> and <c>__atExit</c> of a dispatch method), else by
/// value;</item>
/// <item>a jump to a label outside the run and a return are exits: the part returns the number of the exit it took, 0 when its statements completed, and the statement that stands in the run's place
/// calls the part and takes the same jump or return.</item>
/// </list>
/// <para>A run is any consecutive statements of any block, a paragraph's, a sentence's, an IF's or an inline PERFORM's, and the sections of a dispatcher's switch are divided too, so a body of one
/// paragraph, of one sentence or of one statement is bounded as one of many paragraphs is. The parts of a method are private methods of its class; the parts of a local function (an object-oriented
/// method's <c>__MDispatch</c>) are local functions beside it, which reach the method's data as it does.</para>
/// </summary>
internal sealed class BodyDivision
{
    /// <summary>The bound, the one place it is stated: the greatest weight a body keeps, and the greatest a part is given. A body within it is emitted as it was built.</summary>
    public const int DefaultBound = 16_000;

    /// <summary>The weight of one exception clause (a catch, or a finally), where a node weighs 1: a body keeps at most <see cref="DefaultBound"/> / this = 32 of them. The clauses decide the time the
    /// JIT takes, above all when it replaces a running method because one of its loops is hot (on-stack replacement): it then compiles the whole method, whichever loop it is, and every dispatch method
    /// is itself a loop.</summary>
    private const int ClauseWeight = 500;

    /// <summary>The weight of a lambda, whose body is a method of its own and weighs nothing here: a body keeps at most <see cref="DefaultBound"/> / this = 400 of them. For each lambda the C# compiler
    /// searches the scopes and the lambdas of the whole method, so its time for them grows with the square of their number.</summary>
    private const int LambdaWeight = 40;

    /// <summary>The levels of statements inside statements that cost no more than their nodes. A block that holds deeper ones weighs the levels past these too: for each local and each label the C# compiler
    /// walks the scopes from it out to the method, so the time of a nest grows with more than the square of its depth.</summary>
    private const int FreeLevels = 64;

    /// <summary>The environment variable that replaces <see cref="DefaultBound"/>, for a test: under a small bound a small program runs divided.</summary>
    public const string BoundVariable = "WISEOWL_COBOL_BODY_BOUND";

    /// <summary>The bound in force: the positive number <see cref="BoundVariable"/> holds, else <see cref="DefaultBound"/>.</summary>
    public static int Bound =>
        int.TryParse(Environment.GetEnvironmentVariable(BoundVariable), NumberStyles.None, CultureInfo.InvariantCulture, out int bound) && bound > 0 ? bound : DefaultBound;

    private readonly int _bound;
    private readonly Dictionary<EmitStmt, int> _levels = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<EmitStmt, int> _weights = new(ReferenceEqualityComparer.Instance);

    private BodyDivision(int bound) => _bound = bound;

    /// <summary><paramref name="module"/> with every body past <paramref name="bound"/> divided; the module itself when none is.</summary>
    public static EmitModule Divide(EmitModule module, int bound) => DeepStack.Run(() => Divided(module, bound));

    private static EmitModule Divided(EmitModule module, int bound)
    {
        var division = new BodyDivision(bound);
        var types = module.Declaration.Types;
        ImmutableArray<TypeDecl> divided = [.. types.Select(t => division.Type(t, t.Name))];
        return Same(types, divided) ? module : module with { Declaration = module.Declaration with { Types = divided } };
    }

    /// <summary>Whether the two lists hold the very same declarations.</summary>
    private static bool Same<T>(ImmutableArray<T> before, ImmutableArray<T> after) where T : class =>
        before.Length == after.Length && !before.Where((declaration, i) => !ReferenceEquals(declaration, after[i])).Any();

    // ── the bodies of a type ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The class <paramref name="type"/>, of the qualified name <paramref name="name"/>, with each method past the bound followed by its parts. The methods of a record struct and of an
    /// interface, and a constructor, are not divided: none holds statements of a procedure division.</summary>
    private TypeDecl Type(TypeDecl type, string name)
    {
        bool divides = type.Kind is TypeDeclKind.SealedClass or TypeDeclKind.Class or TypeDeclKind.StaticClass;
        var numbers = new Dictionary<string, int>(StringComparer.Ordinal);
        ImmutableArray<EmitMember> members =
        [
            .. type.Members.SelectMany(member => member switch
            {
                TypeDecl nested => [Type(nested, name + "." + nested.Name)],
                MethodDecl method when divides => Method(method, new ModuleType(name), numbers),
                _ => (IEnumerable<EmitMember>)[member],
            }),
        ];
        return Same(type.Members, members) ? type : type with { Members = members };
    }

    /// <summary><paramref name="method"/> of the class <paramref name="self"/>, divided, and its parts. A method that declares local functions has those divided and keeps its own statements: they set up
    /// the data and the functions, and the procedure division is the local function <c>__MDispatch</c>.</summary>
    private IEnumerable<EmitMember> Method(MethodDecl method, ModuleType self, Dictionary<string, int> numbers)
    {
        var functions = EmitWalk.Find<LocalFunctionDecl>(method.Body);
        if (functions.Count > 0) return [functions.Exists(f => Weight(f.Body) > _bound) ? method with { Body = LocalFunctions(method.Body, functions) } : method];
        if (Weight(method.Body) <= _bound) return [method];
        var divided = new DividedBody(this, _bound, method.Body, method.Parameters, method.Return, (b, part) => b.Call(
            new MethodRef(self, part.Name, [.. part.Parameters.Select(p => p.SignatureType)], part.Return, method.IsStatic, 0),
            method.IsStatic ? null : b.Load(b.ThisAt(self)), part.Arguments), () => PartName(method.Name, numbers));
        return
        [
            method with { Body = divided.Body },
            .. divided.Parts.Select(part => new MethodDecl(part.Name, part.Parameters, part.Return, Nullability.Oblivious, method.IsStatic, Visibility.Private, part.Body, [])
            {
                Origin = method.Origin,
                Comments = [PartComment(method.Name, method.Origin)],
            }),
        ];
    }

    /// <summary><paramref name="body"/>, a method's that declares the local functions <paramref name="functions"/>, with each one past the bound divided and followed, in the block that declares it, by
    /// its parts.</summary>
    private Block LocalFunctions(Block body, List<LocalFunctionDecl> functions)
    {
        int nextId = functions.Max(f => f.Function.Id) + 1;
        var numbers = new Dictionary<string, int>(StringComparer.Ordinal);
        IEnumerable<EmitStmt> Function(LocalFunctionDecl f)
        {
            if (Weight(f.Body) <= _bound) return [f];
            var identities = new Dictionary<string, LocalFunction>(StringComparer.Ordinal);
            var divided = new DividedBody(this, _bound, f.Body, f.Parameters, f.Function.Return,
                (b, part) => b.CallLocal(identities[part.Name] = new LocalFunction(nextId++, part.Name, part.Return), part.Arguments), () => PartName(f.Function.Name, numbers));
            return
            [
                f with { Body = divided.Body },
                .. divided.Parts.Select(part => new LocalFunctionDecl(identities[part.Name], part.Parameters, part.Body) { Origin = f.Origin, Comments = [PartComment(f.Function.Name, f.Origin)] }),
            ];
        }
        object? Map(object node) => node switch
        {
            Block block when block.Statements.Any(s => s is LocalFunctionDecl) =>
                block with { Statements = [.. block.Statements.SelectMany(s => s is LocalFunctionDecl f ? Function(f) : [EmitRewrite.Rewrite(s, Map)])] },
            EmitExpr => node,
            _ => null,
        };
        return EmitRewrite.Rewrite(body, Map);
    }

    /// <summary>The next part name of <paramref name="host"/>: a COBOL name holds no double underscore, so no field or method of the class has it.</summary>
    private static string PartName(string host, Dictionary<string, int> numbers) =>
        host + "__" + (numbers[host] = numbers.GetValueOrDefault(host) + 1).ToString(CultureInfo.InvariantCulture);

    private static Comment PartComment(string host, EmitFamily origin) =>
        new($"a run of the statements of {host}, which is too large for one method", CommentPlacement.OwnLine) { Origin = origin };

    // ── the measure ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The weight of <paramref name="body"/> (<see cref="Weight"/>).</summary>
    internal static int WeightOf(Block body) => new BodyDivision(DefaultBound).Weight(body);

    /// <summary>What a statement contributes to its method: a node counts 1, an exception clause <see cref="ClauseWeight"/>, a lambda <see cref="LambdaWeight"/> and a block also the levels in it past <see cref="FreeLevels"/>. A jump, a return without a value and a
    /// declaration without one count 2, what each weighs as the pass rewrites it (<see cref="DividedBody"/>), so a move makes no body heavier. The body of a lambda or a local function is a method of its own and
    /// counts nothing here; neither does a comment.</summary>
    internal int Weight(EmitStmt statement)
    {
        if (_weights.TryGetValue(statement, out int known)) return known;
        int weight = 1 + statement switch { Try { Finally: not null } => ClauseWeight, Goto or Return { Value: null } or LocalDecl { Init: null } => 1, _ => 0 };
        int levels = 0;
        if (statement is not LocalFunctionDecl)
            EmitWalk.Walk(statement, node =>
            {
                if (ReferenceEquals(node, statement)) return true;
                switch (node)
                {
                    case Comment: return false;
                    case EmitStmt inner: weight += Weight(inner); levels = Math.Max(levels, _levels[inner]); return false;
                    case Lambda: weight += LambdaWeight; return false;
                    case CatchClause: weight += ClauseWeight; return true;
                    default: weight++; return true;
                }
            });
        if (statement is Block) weight += Math.Max(0, levels++ - FreeLevels);
        _levels[statement] = levels;
        return _weights[statement] = weight;
    }
}
