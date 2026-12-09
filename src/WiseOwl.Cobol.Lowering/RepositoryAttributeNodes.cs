// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Globalization;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ A REPOSITORY ATTRIBUTE AS AN EMIT-TREE NODE (DESIGN-external-repository §6.2, §17.4; DESIGN-emit-tree.md section 2; kb/Work PB6912 step 2): the compiler's
/// <see cref="RepositoryAttributes"/> decides each <see cref="AttributeApplication"/> once for every back end, and this class lowers one to the <see cref="AttributeUse"/> a
/// declaration node carries (<see cref="TypeDecl.Attributes"/>, <see cref="ParameterDecl.Attributes"/>, <see cref="MethodDecl.ReturnAttributes"/>): the attribute type's
/// constructor from the runtime catalogue (<see cref="RuntimeRefs"/>) and each value a <see cref="Constant"/>, or a one-dimensional array of them an <see cref="ArrayInit"/>.
/// The host entry class's declarations (kb/Work PB6912 step 4) are its consumer; until it converts, the class is written as text by <see cref="RepositoryAttributeRenderer"/>,
/// and <c>RepositoryAttributeNodesTests</c> holds the two to one spelling: the C# printer's text of each node is the renderer's.
/// </summary>
internal static class RepositoryAttributeNodes
{
    /// <summary>One application as a node: the attribute type's one public constructor of the application's argument count (every schema attribute's constructor is
    /// <c>[GeneratedCodeCallable]</c>, so the runtime catalogue holds it), each positional and named argument the node of its value. Rule D15 holds the positional
    /// arguments to the constructor's parameters.</summary>
    internal static AttributeUse Node(EmitBuilder b, AttributeApplication application)
    {
        if (!Constructors.TryGetValue((RuntimeTypeOf(application.Type), application.Arguments.Count), out var ctor))
            throw new InvalidOperationException($"RepositoryAttributeNodes: the runtime catalogue has no constructor of {application.Type.FullName} taking "
                + $"{application.Arguments.Count} argument(s) (a schema attribute's constructor is [GeneratedCodeCallable])");
        return b.Stamp(new AttributeUse(ctor, [.. application.Arguments.Select(a => Argument(b, a))],
            [.. application.Named.Select(n => b.Stamp(new NamedArg(n.Key, IsField: false, Argument(b, n.Value))))]));
    }

    /// <summary>One argument value: a number, a flag, a string, a character, a member of a persisted enum (its underlying integer, typed by the enum, as ECMA-335 II.23.3
    /// encodes it), or a one-dimensional array of those (the only values an attribute argument of the schema holds).</summary>
    private static EmitExpr Argument(EmitBuilder b, object value) => value switch
    {
        int number => b.Constant(new PrimitiveType(Primitive.Int32), number),
        bool flag => b.Constant(new PrimitiveType(Primitive.Boolean), flag),
        string text => b.Constant(new PrimitiveType(Primitive.String), text),
        char character => b.Constant(new PrimitiveType(Primitive.Char), character),
        Enum member => b.Constant(RuntimeTypeOf(member.GetType()), Convert.ChangeType(member, Enum.GetUnderlyingType(member.GetType()), CultureInfo.InvariantCulture)),
        Array array => b.ArrayInit(ElementType(array.GetType().GetElementType()!), [.. array.Cast<object>().Select(e => Argument(b, e))]),
        _ => throw new InvalidOperationException($"RepositoryAttributeNodes: a {value.GetType().Name} is no attribute argument of the schema"),
    };

    private static EmitType ElementType(Type element) =>
        element == typeof(string) ? new PrimitiveType(Primitive.String) : element == typeof(char) ? new PrimitiveType(Primitive.Char)
            : element == typeof(bool) ? new PrimitiveType(Primitive.Boolean)
            : element.IsEnum ? RuntimeTypeOf(element)
            : throw new InvalidOperationException($"RepositoryAttributeNodes: {element.Name}[] is no attribute argument of the schema");

    /// <summary>A schema type (an attribute or a persisted enum of the runtime) by its metadata identity, as the runtime catalogue names it.</summary>
    private static RuntimeType RuntimeTypeOf(Type type) =>
        type.IsNested || type.IsGenericType
            ? throw new InvalidOperationException($"RepositoryAttributeNodes: {type.FullName} is no top-level non-generic type of the schema")
            : new RuntimeType(new TypeRef(type.Assembly.GetName().Name!, type.Namespace ?? "", type.Name, 0));

    /// <summary>The runtime catalogue's constructors by declaring type and parameter count; a type with two of one count is left out, and a lookup of it fails loudly.</summary>
    private static readonly FrozenDictionary<(RuntimeType Type, int Count), CtorRef> Constructors =
        RuntimeRefs.All.Select(r => r.Reference).OfType<CtorRef>().Where(c => c.DeclaringType is RuntimeType)
            .GroupBy(c => ((RuntimeType)c.DeclaringType, c.ParameterTypes.Length))
            .Where(g => g.Count() == 1)
            .ToFrozenDictionary(g => g.Key, g => g.Single());
}
