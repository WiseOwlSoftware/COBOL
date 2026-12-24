// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE MODULE'S LINKS TO THE METHODS OF OTHER MODULES (DESIGN-external-repository §15.4; ISO §2023:14.9.23.4 GR7b). The CLR resolves every member a .NET method names when
/// it compiles the method, and a paragraph range is one .NET method. So the call of a method that another module declares is in a .NET method of its own, the LINK <c>__Link3</c>, and the statement
/// calls <c>Call3</c>, which calls the link. A module that has a link asks once, at its first such call, which links the CLR does not resolve (<c>MethodLinks.Missing</c>): with none, the ordinary case,
/// the answer is null in a <c>static readonly</c> field, a constant to the optimizing JIT, which expands both methods in the statement. Only with one does a call go through <c>Other3</c>, which has
/// the runtime look for the method in the object's class now, or raise EC-OO-METHOD.
/// <para>One instance per module, like <see cref="GroupAtomTable"/>, and emitted once, after every unit. Two statements that call one member share its link, except that each class whose factory object is
/// the receiver has its own: a factory method that two classes inherit is one member and is executed for the class named.</para>
/// </summary>
internal sealed class MethodLinkTable
{
    private const string MissingField = "__Missing", LinkMethod = "__Link", CallMethod = "Call", OtherMethod = "Other", BaseLinkMethod = "__BaseLink", BaseCallMethod = "__BaseCall", BaseOtherMethod = "__BaseOther";

    private static readonly PrimitiveType Str = new(Primitive.String), Int = new(Primitive.Int32), Object = new(Primitive.Object);
    private static readonly ModuleType Links = new(ModuleNamespace.MethodLinksClass);
    private static readonly EmitType Answer = RuntimeRefs.Types.MethodLinks;
    private static readonly Dictionary<string, TypeDecl> NoDeclaredTypes = [];

    private readonly Dictionary<string, MethodRef> _links = new(StringComparer.Ordinal);
    private readonly List<EmitMember> _members = [];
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
            singleton is null ? "" : EmitTypeText.Format(singleton.Target.Definition.DeclaringType), EmitTypeText.Format(call.Type), .. types.Select(t => EmitTypeText.Format(t))]);
        if (!_links.TryGetValue(key, out var invoke))
        {
            var l = new EmitBuilder();
            using var family = l.Family(EmitFamily.ObjectOrientedUnits);
            _links[key] = invoke = Declare(l, call, singleton, receiver, types, owner, method);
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

    /// <summary>Declare the link of <paramref name="call"/> and return what a statement calls. A base call may be made only in the class whose base it is, so its link and what guards it are methods of
    /// that class (<see cref="TakeMembers"/>), and the module's own link, a call of the same method that nothing executes, is what the CLR is asked about.</summary>
    private MethodRef Declare(EmitBuilder l, Call call, Call? singleton, EmitExpr? receiver, ImmutableArray<EmitType> types, string owner, string method)
    {
        int n = _links.Count;
        var target = call.Target.Definition;
        if (!call.IsBaseCall)
        {
            var link = Member(l, _members, Links, $"{LinkMethod}{n}", types, call.Type, true, Visibility.Private,
                p => Result(l, l.Call(call.Target, singleton is not null ? l.Call(singleton.Target, null) : receiver is null ? null : p[0], receiver is null ? p : p[1..])));
            var other = Member(l, _members, Links, $"{OtherMethod}{n}", types, call.Type, true, Visibility.Private, p => Other(p, null, link, null));
            return Member(l, _members, Links, $"{CallMethod}{n}", types, call.Type, true, Visibility.Internal, p => Guarded(p, null, link, other));
        }
        var self = (ModuleType)receiver!.Type;
        Member(l, _members, Links, $"{LinkMethod}{n}", [target.DeclaringType, .. types], call.Type, true, Visibility.Private, p => Result(l, l.Call(call.Target, p[0], p[1..])));
        EmitExpr This() => l.Load(l.ThisAt(self));
        var baseLink = Member(l, _ofHalf, self, $"{BaseLinkMethod}{n}", types, call.Type, false, Visibility.Private, p => Result(l, l.BaseCall(self, call.Target, p)));
        var baseOther = Member(l, _ofHalf, self, $"{BaseOtherMethod}{n}", types, call.Type, false, Visibility.Private, p => Other(p, This, baseLink, self));
        return Member(l, _ofHalf, self, $"{BaseCallMethod}{n}", types, call.Type, false, Visibility.Private, p => Guarded(p, This, baseLink, baseOther));

        EmitExpr Missing() => l.Load(l.FieldAt(null, new FieldRef(Links, MissingField, Answer, true)));
        ImmutableArray<EmitStmt> Guarded(ImmutableArray<EmitExpr> p, Func<EmitExpr>? instance, MethodRef link, MethodRef other) =>
            [l.If(l.IsNull(Missing(), negated: true), l.Block(Ending(l, l.Call(other, instance?.Invoke(), p)))), .. Result(l, l.Call(link, instance?.Invoke(), p))];
        // the method that the link names is there and another link's is not, or it is looked for in the object's class
        ImmutableArray<EmitStmt> Other(ImmutableArray<EmitExpr> p, Func<EmitExpr>? instance, MethodRef link, ModuleType? subclass)
        {
            ImmutableArray<EmitExpr> all = instance is null ? p : [instance(), .. p];
            var found = l.Call(RuntimeRefs.MethodLinks.Invoke, Missing(), l.Constant(Int, n), l.Constant(Str, owner), l.Constant(Str, method), l.Constant(Str, target.Name),
                subclass is null ? l.Constant(RuntimeRefs.Types.Type, null) : l.TypeOf(subclass),
                l.ArrayInit(Object, [.. all.Select(a => l.Convert(a, Object, IsValue(a.Type) ? ConversionKind.Box : ConversionKind.Reference))]));
            return [l.If(l.Call(RuntimeRefs.MethodLinks.Lacks, Missing(), l.Constant(Int, n)), l.Block(EmitTypeText.Is(call.Type, Primitive.Void)
                    ? [l.Do(found), l.Return()]
                    : [l.Return(l.Convert(found, call.Type, IsValue(call.Type) ? ConversionKind.Unbox : ConversionKind.Reference))])),
                .. Result(l, l.Call(link, instance?.Invoke(), p))];
        }
    }

    private static bool IsValue(EmitType type) => EmitDeclarationChecker.IsValueType(NoDeclaredTypes, type);

    /// <summary>Declare a method of <paramref name="holder"/> among <paramref name="members"/>, whose body <paramref name="body"/> makes of its parameters' values.</summary>
    private static MethodRef Member(EmitBuilder l, List<EmitMember> members, ModuleType holder, string name, ImmutableArray<EmitType> types, EmitType returns, bool isStatic, Visibility visibility,
        Func<ImmutableArray<EmitExpr>, ImmutableArray<EmitStmt>> body)
    {
        ImmutableArray<ParameterDecl> parameters = [.. types.Select((t, i) => l.Stamp(new ParameterDecl($"p{i}", t, Nullability.Oblivious, null)))];
        members.Add(l.Stamp(new MethodDecl(name, parameters, returns, Nullability.Oblivious, isStatic, visibility, l.Block(body([.. types.Select((t, i) => (EmitExpr)l.Load(l.ParamAt(i, $"p{i}", t)))])), [])));
        return new MethodRef(holder, name, types, returns, isStatic, 0);
    }

    /// <summary>What <paramref name="call"/> returns, returned; a call of a method of no result ends the block it is in.</summary>
    private static ImmutableArray<EmitStmt> Ending(EmitBuilder l, Call call) => EmitTypeText.Is(call.Type, Primitive.Void) ? [l.Do(call), l.Return()] : [l.Return(call)];

    private static ImmutableArray<EmitStmt> Result(EmitBuilder l, Call call) => EmitTypeText.Is(call.Type, Primitive.Void) ? [l.Do(call)] : [l.Return(call)];

    /// <summary>The receiver as the type that declares the member: an upcast is stated, because it stands as an argument (rule B2).</summary>
    private static EmitExpr As(EmitBuilder b, EmitExpr receiver, EmitType declaring) =>
        EmitTypeText.Same(receiver.Type, declaring) ? receiver : b.Convert(receiver, declaring, ConversionKind.Reference, isImplicit: false);

    /// <summary>The class of the links, or null when no statement names a member of another module. Called once, after the last unit has been emitted.</summary>
    public TypeDecl? Emit()
    {
        if (_links.Count == 0) return null;
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        return b.Stamp(new TypeDecl(ModuleNamespace.MethodLinksClass, TypeDeclKind.StaticClass, Visibility.Internal, [],
            [b.Stamp(new FieldDecl(MissingField, Answer, Nullability.Nullable, IsStatic: true, IsReadOnly: true, Visibility.Internal, [], b.Call(RuntimeRefs.MethodLinks.Missing, null, b.TypeOf(Links)))), .. _members], []));
    }
}
