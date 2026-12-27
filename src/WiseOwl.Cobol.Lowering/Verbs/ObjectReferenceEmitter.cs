// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The object-oriented statements that activate no method, as nodes: INVOKE NULL (ISO §2023:14.9.23.4 GR5), SET of an object reference (§2023:14.9.39 Format 5), an object view
/// (§2023:8.4.3.5) and SELF as an operand (§2023:8.4.3.8).
/// </summary>
internal sealed class ObjectReferenceEmitter(EmitContext ctx, OtherModules modules)
{
    /// <summary>INVOKE NULL: identifier-1 is the predefined NULL object reference, so §2023:14.9.23.4 GR5 sets EC-OO-NULL and terminates the statement. It is raised by the one
    /// null-receiver guard every instance dispatch goes through (<c>CobolObject.RequireNonNull</c>): the same checking-gated raise an INVOKE through a data item holding NULL takes,
    /// inside the same statement guard (the EC-OO-NULL row of <c>StatementRaiseDeclarations.NodeKindRaises</c>), so a USE declarative on EC-OO-NULL receives it exactly as it does
    /// that one.</summary>
    public ImmutableArray<EmitStmt> EmitNullInvoke(BoundInvokeNull n)
    {
        var b = ObjectNodes.Open(ctx, out _, out var family);
        using (family)
            return [b.Commented(b.Do(ObjectNodes.RequireNonNull(b, b.Constant(new NullableType(RuntimeRefs.Types.CobolObject), null), RuntimeRefs.Types.CobolObject)),
                "INVOKE NULL → EC-OO-NULL (§2023:14.9.23.4 GR5)")];
    }

    /// <summary>SET Format 5 (§2023:14.9.39.4 GR9/GR10): copy the one sender reference into each target in
    /// order. The cast renders total: conformance was bind-checked (COBOL0867), and C# reference conversions
    /// cover the widening directions (typed→universal, subclass→base, null, this).</summary>
    public ImmutableArray<EmitStmt> EmitSetObjectRef(BoundSetObjectRef s)
    {
        var b = ObjectNodes.Open(ctx, out var tree, out var family);
        using var scope = family;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var str = new PrimitiveType(Primitive.String);
        if (s.FromExceptionObject)
        {
            // The register is a universal object reference (§2023:8.4.3.6.3 SR2), so every receiver is one too (§2023:14.9.39.3 SR10, SR12 and SR14, screened by
            // the binder) and takes a copy of the reference.
            foreach (var tp in s.Targets)
                body.Add(b.Commented(tree.Places.Write(tp, ObjectNodes.AsObjectOf(b, b.Call(RuntimeRefs.LastExceptionStatus.get_ExceptionObject, RunUnitNodes.LastException(b)), tp)), "SET universal TO EXCEPTION-OBJECT (§2023:8.4.3.6)"));
            return body.ToImmutable();
        }
        // §2023:14.9.39.4 GR9: the reference is stored in each receiver "in the order specified", so the sender is
        // evaluated once. NULL / SELF / a factory singleton are constants; only a data-item read
        // (which may be subscripted, and which a prior receiver may alias) needs the local (§2023:14.9.39.4 GR16).
        Func<Place, EmitExpr> sender;
        if (s.SourceIsNull) sender = tp => b.Constant(new NullableType(ObjectNodes.ObjectTypeOf(tp)), null);
        else if (s.SourceIsSelf) sender = _ => b.Load(b.ThisAt(tree.Self));
        else if (s.SourceFactoryCs is { } fac)
        {
            sender = _ => modules.Linked(b, b.Call(ObjectNodes.FactoryInstanceGetter(fac), null), "FactoryObject");
        }
        else if (s.Targets.Count > 1)
        {
            var read = tree.Places.Read(s.Source!);
            var once = b.NewLocal(ctx.Names.Next(NameStems.SetObjectReferenceOnce), read.Type);
            body.Add(b.Commented(b.LocalDecl(once, read), "ONE evaluation of the sending operand (ISO §2023:14.9.39.4 GR16)"));
            sender = _ => b.Load(b.LocalAt(once));
        }
        else sender = _ => tree.Places.Read(s.Source!);
        foreach (var tp in s.Targets)
            body.Add(b.Commented(tree.Places.Write(tp, ObjectNodes.AsObjectOf(b, sender(tp), tp)), "SET F5 (ISO §2023:14.9.39.4 GR9 — reference copy)"));
        return body.ToImmutable();
    }

    /// <summary>An object-view's pre-op (ISO §2023:8.4.3.5.4): store identifier-1's reference into the
    /// view's temporary under the AS phrase's description. GR7's UNIVERSAL view checks nothing: every object is a
    /// <c>CobolObject</c>, so the reference converts up; every other description takes the run-time conformance
    /// check (GR2-GR6, EC-OO-CONFORMANCE).</summary>
    public ImmutableArray<EmitStmt> EmitObjectView(BoundObjectView v)
    {
        var b = ObjectNodes.Open(ctx, out var tree, out var family);
        using var scope = family;
        EmitExpr source = v.Source is { } s ? tree.Places.Read(s) : b.Load(b.ThisAt(tree.Self));
        EmitExpr viewed = v.View.IsUniversal
            ? ObjectNodes.AsObjectOf(b, source, v.Target)
            : b.Call(new MethodInstance(RuntimeRefs.CobolObject.ObjectView, [CarrierTypes.OfClass(v.View.Class)]), null,
                b.Convert(source, new PrimitiveType(Primitive.Object), ConversionKind.Reference, isImplicit: false),
                b.Constant(new PrimitiveType(Primitive.Boolean), v.View.Only), b.Constant(new PrimitiveType(Primitive.String), v.Written));
        return [b.Commented(tree.Places.Write(v.Target, viewed), "object-view (ISO §2023:8.4.3.5.4)")];
    }

    /// <summary>SELF as an identifier operand (ISO §2023:8.4.3.8.4 GR1): store the reference to the object the
    /// method was invoked on into the ACTIVE-CLASS temporary. The object is of that class by GR1, so nothing is
    /// checked.</summary>
    public ImmutableArray<EmitStmt> EmitSelfReference(BoundSelfReference s)
    {
        var b = ObjectNodes.Open(ctx, out var tree, out var family);
        using var scope = family;
        return [b.Commented(tree.Places.Write(s.Target, ObjectNodes.AsObjectOf(b, b.Load(b.ThisAt(tree.Self)), s.Target)), "SELF (ISO §2023:8.4.3.8.4 GR1)")];
    }
}
