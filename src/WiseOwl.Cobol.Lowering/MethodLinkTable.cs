// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE MODULE'S LINKS TO THE MEMBERS OF OTHER MODULES (DESIGN-external-repository §15.4; ISO §2023:14.9.23.4 GR7b). The CLR resolves every member a .NET method names when
/// it compiles the method, and a paragraph range is one .NET method. So the part of a statement that names a member of another module is a .NET method of its own, the LINK, which
/// is compiled when a statement first executes it. The statement calls the link's <c>Invoke</c>, which throws EC-OO-METHOD when <c>MethodLink.Fault</c> found that the CLR cannot
/// compile the link. That answer is a <c>static readonly</c> field of a type of its own: it is asked for at the first use, and the optimizing JIT
/// takes it for the constant it is and expands both methods in the statement.
/// <para>One instance per module, like <see cref="GroupAtomTable"/>, and emitted once, after every unit. Two statements that call one member share its link.</para>
/// </summary>
internal sealed class MethodLinkTable
{
    private const string FaultField = "__Fault", CallMethod = "__Call", InvokeMethod = "Invoke";

    private static readonly PrimitiveType Str = new(Primitive.String);

    private readonly Dictionary<string, MethodRef> _links = new(StringComparer.Ordinal);
    private readonly List<TypeDecl> _types = [];
    private readonly List<EmitMember> _ofHalf = [];

    /// <summary><paramref name="call"/>, a call of a member of another module, through its link: of the method <paramref name="method"/> of the class or interface
    /// <paramref name="owner"/>, as a user reads them. A receiver that is itself a member of another module read with no operand (a class's factory object) is read in the link.</summary>
    public Call Through(EmitBuilder b, Call call, string owner, string method)
    {
        var singleton = call.Receiver is Call { Receiver: null, Args.IsEmpty: true } factory ? factory : null;
        var receiver = singleton is null ? call.Receiver : null;
        var target = call.Target.Definition;
        ImmutableArray<EmitType> types = receiver is null || call.IsBaseCall ? target.ParameterTypes : [target.DeclaringType, .. target.ParameterTypes];
        string key = string.Join('|', [call.IsBaseCall ? EmitTypeText.Format(receiver!.Type) : "", EmitTypeText.Format(target.DeclaringType), target.Name,
            singleton?.Target.Definition.Name ?? "", EmitTypeText.Format(call.Type), .. types.Select(t => EmitTypeText.Format(t))]);
        if (!_links.TryGetValue(key, out var invoke))
        {
            var l = new EmitBuilder();
            using var family = l.Family(EmitFamily.ObjectOrientedUnits);
            _links[key] = invoke = call.IsBaseCall
                ? DeclareBase(l, call, (ModuleType)receiver!.Type, types, owner, method)
                : Declare(l, types, call.Type, owner, method, p => l.Call(call.Target, singleton is not null ? l.Call(singleton.Target, null) : receiver is null ? null : p[0], receiver is null ? p : p[1..]));
        }
        return call.IsBaseCall ? b.Call(invoke, receiver, call.Args) : b.Call(invoke, null, receiver is null ? call.Args : [As(b, receiver, target.DeclaringType), .. call.Args]);
    }

    /// <summary>The members that the links of base calls add to the type just rendered (<see cref="DeclareBase"/>).</summary>
    public ImmutableArray<EmitMember> TakeMembers()
    {
        ImmutableArray<EmitMember> members = [.. _ofHalf];
        _ofHalf.Clear();
        return members;
    }

    /// <summary>A link of the module: a static class of the link, <paramref name="build"/>'s call of its parameters, and the guarded call of the link.</summary>
    private MethodRef Declare(EmitBuilder l, ImmutableArray<EmitType> types, EmitType returns, string owner, string method, Func<ImmutableArray<EmitExpr>, Call> build)
    {
        int n = _types.Count;
        var type = LinkType(n);
        var parameters = Parameters(l, types);
        var values = Values(l, parameters);
        var link = new MethodRef(type, CallMethod, types, returns, true, 0);
        _types.Add(LinkDecl(l, n, type, CallMethod,
            Method(l, CallMethod, parameters, returns, isStatic: true, Visibility.Private, Result(l, build(values))),
            Method(l, InvokeMethod, parameters, returns, isStatic: true, Visibility.Internal, [Guard(l, type, owner, method), .. Result(l, l.Call(link, null, values))])));
        return link with { Name = InvokeMethod };
    }

    /// <summary>The link of a base call, which only the class <paramref name="self"/> may make: the link and its guarded call are two private methods of that class
    /// (<see cref="TakeMembers"/>), and the module's type of the link holds the answer alone.</summary>
    private MethodRef DeclareBase(EmitBuilder l, Call call, ModuleType self, ImmutableArray<EmitType> types, string owner, string method)
    {
        int n = _types.Count;
        var parameters = Parameters(l, types);
        var values = Values(l, parameters);
        var link = new MethodRef(self, $"__BaseLink{n}", types, call.Type, false, 0);
        var invoke = link with { Name = $"__BaseCall{n}" };
        _ofHalf.Add(Method(l, link.Name, parameters, call.Type, isStatic: false, Visibility.Private, Result(l, l.BaseCall(self, call.Target, values))));
        _ofHalf.Add(Method(l, invoke.Name, parameters, call.Type, isStatic: false, Visibility.Private,
            [Guard(l, LinkType(n), owner, method), .. Result(l, l.Call(link, l.Load(l.ThisAt(self)), values))]));
        _types.Add(LinkDecl(l, n, self, link.Name));
        return invoke;
    }

    private static ModuleType LinkType(int n) => new($"{ModuleNamespace.MethodLinksClass}.L{n}");

    /// <summary>The type of link <paramref name="n"/>: what <c>MethodLink.Fault</c> answers of the method <paramref name="link"/> of <paramref name="holder"/>, and <paramref name="methods"/>.</summary>
    private static TypeDecl LinkDecl(EmitBuilder l, int n, ModuleType holder, string link, params ImmutableArray<EmitMember> methods) =>
        l.Stamp(new TypeDecl($"L{n}", TypeDeclKind.StaticClass, Visibility.Internal, [],
            [l.Stamp(new FieldDecl(FaultField, Str, Nullability.Nullable, IsStatic: true, IsReadOnly: true, Visibility.Internal, [],
                l.Call(RuntimeRefs.MethodLink.Fault, null, l.TypeOf(holder), l.Constant(Str, link)))), .. methods], []));

    private static EmitStmt Guard(EmitBuilder l, ModuleType type, string owner, string method)
    {
        EmitExpr Fault() => l.Load(l.FieldAt(null, new FieldRef(type, FaultField, Str, true)));
        return l.If(l.IsNull(Fault(), negated: true),
            l.Block(l.Throw(l.Call(RuntimeRefs.MethodLink.NotFound, null, l.Constant(Str, owner), l.Constant(Str, method), Fault()))));
    }

    private static ImmutableArray<EmitStmt> Result(EmitBuilder l, Call call) => EmitTypeText.Is(call.Type, Primitive.Void) ? [l.Do(call)] : [l.Return(call)];

    private static MethodDecl Method(EmitBuilder l, string name, ImmutableArray<ParameterDecl> parameters, EmitType returns, bool isStatic, Visibility visibility, ImmutableArray<EmitStmt> body) =>
        l.Stamp(new MethodDecl(name, parameters, returns, Nullability.Oblivious, isStatic, visibility, l.Block(body), []));

    private static ImmutableArray<ParameterDecl> Parameters(EmitBuilder l, ImmutableArray<EmitType> types) =>
        [.. types.Select((t, i) => l.Stamp(new ParameterDecl($"p{i}", t, Nullability.Oblivious, null)))];

    private static ImmutableArray<EmitExpr> Values(EmitBuilder l, ImmutableArray<ParameterDecl> parameters) =>
        [.. parameters.Select((p, i) => (EmitExpr)l.Load(l.ParamAt(i, p.Name, p.Type)))];

    /// <summary>The receiver as the type that declares the member: an upcast is stated, because it stands as an argument (rule B2).</summary>
    private static EmitExpr As(EmitBuilder b, EmitExpr receiver, EmitType declaring) =>
        EmitTypeText.Same(receiver.Type, declaring) ? receiver : b.Convert(receiver, declaring, ConversionKind.Reference, isImplicit: false);

    /// <summary>The class holding the type of every link, or null when no statement names a member of another module. Called once, after the last unit has been emitted.</summary>
    public TypeDecl? Emit()
    {
        if (_types.Count == 0) return null;
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        return b.Stamp(new TypeDecl(ModuleNamespace.MethodLinksClass, TypeDeclKind.StaticClass, Visibility.Internal, [], [.. _types], []));
    }
}
