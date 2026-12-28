// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// The module's links to the methods of other modules (ISO §2023:14.9.23.4 GR7b). The CLR resolves every member a .NET method names when
/// it compiles the method, and a paragraph range is one .NET method. So the call of a method that another module declares is in a .NET method of its own, the link <c>__Link3</c>, and the statement
/// calls <c>Call3</c>, which calls the link. When the CLR reports that it does not find what the link names, <c>MethodLinks.Lacks</c>, the filter of the call, says so, and the runtime looks for the method in the object's
/// class now, or raises EC-OO-METHOD. The filter is asked nothing in a complete deployment, and the call costs what a call costs.
/// <para>One instance per module, like <see cref="GroupAtomTable"/>, and emitted once, after every unit. Two statements that call one member share its link, except that each class whose factory object is
/// the receiver has its own: a factory method that two classes inherit is one member and is executed for the class named.</para>
/// </summary>
internal sealed class MethodLinkTable
{
    private const string LinkMethod = "__Link", CallMethod = "Call", BaseLinkMethod = "__BaseLink", BaseCallMethod = "__BaseCall";

    private static readonly PrimitiveType Str = new(Primitive.String), Int = new(Primitive.Int32), Object = new(Primitive.Object);
    private static readonly ModuleType Links = new(ModuleNamespace.MethodLinksClass);
    private static readonly Dictionary<string, TypeDecl> NoDeclaredTypes = [];

    private readonly Dictionary<string, MethodRef> _links = new(StringComparer.Ordinal);
    private readonly List<EmitMember> _members = [];
    private readonly List<EmitMember> _ofHalf = [];

    /// <summary><paramref name="call"/>, a call of a member of another module, through its link: of the method <paramref name="method"/> of the class or interface
    /// <paramref name="owner"/>, as a user reads them. A receiver that is itself a member of another module read with no operand (a class's factory object) is read in the link.</summary>
    public Call Through(EmitBuilder b, Call call, string owner, string method)
    {
        var singleton = call.Receiver is Call { Receiver: null, Args.IsEmpty: true } factory ? factory : null;
        var receiver = singleton is not null ? null : call.IsBaseCall ? call.Receiver : AsWritten(call.Receiver);
        var target = call.Target.Definition;
        ImmutableArray<EmitType> types = receiver is null || call.IsBaseCall ? target.ParameterTypes : [ForeignConversions.Named(receiver.Type) ?? target.DeclaringType, .. target.ParameterTypes];
        string key = string.Join('|', [call.IsBaseCall ? EmitTypeText.Format(receiver!.Type) : "", EmitTypeText.Format(target.DeclaringType), target.Name,
            singleton is null ? "" : EmitTypeText.Format(singleton.Target.Definition.DeclaringType), EmitTypeText.Format(call.Type), .. types.Select(t => EmitTypeText.Format(t))]);
        if (!_links.TryGetValue(key, out var invoke))
        {
            var l = new EmitBuilder();
            using var family = l.Family(EmitFamily.ObjectOrientedUnits);
            _links[key] = invoke = Declare(l, call, singleton, receiver, types, owner, method);
        }
        return call.IsBaseCall ? b.Call(invoke, receiver, call.Args) : b.Call(invoke, null, receiver is null ? call.Args : [receiver, .. call.Args]);
    }

    /// <summary>The members that the links of base calls add to the type just rendered (<see cref="Declare"/>).</summary>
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
                p => Result(l, l.Call(call.Target, singleton is not null ? As(l, l.Call(singleton.Target, null), target.DeclaringType) : receiver is null ? null : As(l, p[0], target.DeclaringType), receiver is null ? p : p[1..])));
            return Member(l, _members, Links, $"{CallMethod}{n}", types, call.Type, true, Visibility.Internal, p => Guarded(p, null, link, null));
        }
        var self = (ModuleType)receiver!.Type;
        Member(l, _members, Links, $"{LinkMethod}{n}", [target.DeclaringType, .. types], call.Type, true, Visibility.Private, p => Result(l, l.Call(call.Target, p[0], p[1..])));
        EmitExpr This() => l.Load(l.ThisAt(self));
        var baseLink = Member(l, _ofHalf, self, $"{BaseLinkMethod}{n}", types, call.Type, false, Visibility.Private, p => Result(l, l.BaseCall(self, call.Target, p)));
        return Member(l, _ofHalf, self, $"{BaseCallMethod}{n}", types, call.Type, false, Visibility.Private, p => Guarded(p, This, baseLink, self));

        ImmutableArray<EmitStmt> Guarded(ImmutableArray<EmitExpr> p, Func<EmitExpr>? instance, MethodRef link, ModuleType? subclass)
        {
            var report = l.NewLocal("__report", RuntimeRefs.Types.Exception);
            ImmutableArray<EmitExpr> all = instance is null ? p : [instance(), .. p];
            var found = l.Call(RuntimeRefs.MethodLinks.Invoke, null, l.TypeOf(Links), l.Constant(Int, n), l.Constant(Str, owner), l.Constant(Str, method), l.Constant(Str, target.Name),
                subclass is null ? l.Constant(RuntimeRefs.Types.Type, null) : l.TypeOf(subclass),
                l.ArrayInit(Object, [.. all.Select(a => l.Convert(a, Object, IsValue(a.Type) ? ConversionKind.Box : ConversionKind.Reference))]));
            return [l.Try(l.Block(Result(l, l.Call(link, instance?.Invoke(), p))),
                [l.Catch(RuntimeRefs.Types.Exception, report, l.Call(RuntimeRefs.MethodLinks.Lacks, null, l.TypeOf(Links), l.Constant(Int, n), l.Load(l.LocalAt(report))),
                    l.Block(EmitTypeText.Is(call.Type, Primitive.Void) ? l.Do(found) : l.Return(l.Convert(found, call.Type, IsValue(call.Type) ? ConversionKind.Unbox : ConversionKind.Reference))))])];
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

    private static ImmutableArray<EmitStmt> Result(EmitBuilder l, Call call) => EmitTypeText.Is(call.Type, Primitive.Void) ? [l.Do(call)] : [l.Return(call)];

    /// <summary>The receiver as the statement has it: the link converts it to the type that declares the member (<see cref="As"/>).</summary>
    private static EmitExpr? AsWritten(EmitExpr? receiver) =>
        receiver is Conversion { Kind: ConversionKind.Reference, Operand: var operand } && ForeignConversions.Named(operand.Type) is not null ? operand : receiver;

    /// <summary>The receiver as the type that declares the member, asked of the object (<c>MethodLinks.Receiver</c>): its class may have been compiled again without the superclass or the interface
    /// that has the member, and the search for a method begins in the class of the object (§2023:9.3.6), so the object is then searched as when the member is gone.</summary>
    private static EmitExpr As(EmitBuilder l, EmitExpr receiver, EmitType declaring) =>
        EmitTypeText.Same(ForeignConversions.Named(receiver.Type) ?? receiver.Type, declaring) ? receiver
            : l.Call(new MethodInstance(RuntimeRefs.MethodLinks.Receiver, [declaring]), null, l.Convert(receiver, Object, ConversionKind.Reference));

    /// <summary>The class of the links, or null when no statement names a member of another module. Called once, after the last unit has been emitted.</summary>
    public TypeDecl? Emit()
    {
        if (_links.Count == 0) return null;
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        return b.Stamp(new TypeDecl(ModuleNamespace.MethodLinksClass, TypeDeclKind.StaticClass, Visibility.Internal, [],
            [.. _members], []));
    }
}
