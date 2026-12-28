// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// What the module's activations compare at run time (method resolution, §2023:9.3.6, and the conformance of a CALL located by name), as static fields of one class: the
/// <see cref="MethodInvocation"/> each typed invocation passes to the class of its object, the descriptions of the returning items a class's CLR member selects among, and the
/// description of an operand (<see cref="Description"/>). All are facts of the source, so the module states each distinct one once and no activation builds one: the text of a
/// description is as long as the item's PICTURE character-string.
/// <para>One instance per module, like <see cref="GroupAtomTable"/>, and emitted once, after every unit. Values are identified by their node
/// (<see cref="EmitTreeDump"/>), so two invocations that meet every method alike share a field.</para>
/// </summary>
internal sealed class MethodResolutionTable
{
    private static readonly ModuleType TableType = new(ModuleNamespace.MethodResolutionClass);
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly ArrayType Descriptions = new(RuntimeRefs.Types.ActivationDescription);

    private readonly Dictionary<string, string> _fieldOfValue = new(StringComparer.Ordinal);
    private readonly List<(string Field, EmitType Type, EmitExpr Value)> _fields = [];

    /// <summary>A read of the field that holds <paramref name="invocation"/>.</summary>
    public EmitExpr Invocation(EmitBuilder b, InvocationMatch invocation) =>
        Read(b, "I", RuntimeRefs.Types.MethodInvocation, v => v.New(RuntimeRefs.MethodInvocation.New, v.Constant(Str, invocation.Elementary), v.Constant(Str, invocation.Group),
            invocation.Returning is { } returning ? ActivationDescriptionTree.Of(returning) : v.Constant(new NullableType(RuntimeRefs.Types.ActivationDescription), null),
            v.Constant(invocation.NoMatch is null ? new NullableType(Str) : Str, invocation.NoMatch)));

    /// <summary>A read of the field that holds <paramref name="description"/>, an argument's or a receiving item's.</summary>
    public EmitExpr Description(EmitBuilder b, ActivationDescription description) => description.Shape is ActivationShape.Omitted ? ActivationDescriptionTree.Of(description)
        : Read(b, "D", RuntimeRefs.Types.ActivationDescription, _ => ActivationDescriptionTree.Of(description));

    /// <summary>A read of the field that holds the descriptions of the returning items of the methods a class selects among, in the order it inspects them.</summary>
    public EmitExpr Returning(EmitBuilder b, IEnumerable<ActivationDescription> descriptions) =>
        Read(b, "R", Descriptions, v => v.ArrayInit(RuntimeRefs.Types.ActivationDescription, [.. descriptions.Select(ActivationDescriptionTree.Of)]));

    private EmitExpr Read(EmitBuilder b, string prefix, EmitType type, Func<EmitBuilder, EmitExpr> build)
    {
        var values = new EmitBuilder();
        using var family = values.Family(EmitFamily.ObjectOrientedUnits);
        var value = build(values);
        string key = EmitTreeDump.Dump(value);
        if (!_fieldOfValue.TryGetValue(key, out string? field))
        {
            field = $"{prefix}{_fields.Count}";
            _fieldOfValue[key] = field;
            _fields.Add((field, type, value));
        }
        return b.Load(b.FieldAt(null, new FieldRef(TableType, field, type, true)));
    }

    /// <summary>The class holding every value read, or null when none was. Called once, after the last unit has been emitted.</summary>
    public TypeDecl? Emit()
    {
        if (_fields.Count == 0) return null;
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        return b.Stamp(new TypeDecl(ModuleNamespace.MethodResolutionClass, TypeDeclKind.StaticClass, Visibility.Internal, [],
            [.. _fields.Select(f => (EmitMember)b.Stamp(new FieldDecl(f.Field, f.Type, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Internal, [], f.Value)))], []));
    }
}
