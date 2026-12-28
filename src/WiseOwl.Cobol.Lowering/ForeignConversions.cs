// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>A conversion that rests on another module's class or interface is asked of the object. The compiler proved that the class conforms to the class or interface it is converted to
/// (ISO §2023:9.3.10, §2023:9.3.11) for the module it was compiled with, and the deployed one may be another. C# states no test of a conversion it takes for proven, so an object that does not conform
/// would pass, and a call through it afterwards reach another method or none. <c>CobolObject.Conforming</c> tests it where it is executed; for a class that does conform the optimizing JIT knows the answer.
/// <para>A conversion between two classes or interfaces of the module itself is not asked: their relation is the module's own, and no module between them can have been compiled again.</para></summary>
internal static class ForeignConversions
{
    /// <summary><paramref name="module"/> with each reference conversion between generated types of which one is another module's asked of the object.</summary>
    /// <param name="module">The declarations.</param>
    /// <param name="isOfAnotherModule">Whether the type of a name is of another module.</param>
    public static ModuleDecl Asked(ModuleDecl module, Func<string, bool> isOfAnotherModule)
    {
        object? Map(object node)
        {
            if (node is not Conversion { Kind: ConversionKind.Reference } c || Named(c.Operand.Type) is not { } from || Named(c.To) is not { } to || from == to
                || !isOfAnotherModule(from.QualifiedName) && !isOfAnotherModule(to.QualifiedName)) return null;
            var b = new EmitBuilder();
            using var family = b.Family(c.Origin);
            return b.Call(new MethodInstance(RuntimeRefs.CobolObject.Conforming, [to]), null,
                b.Convert(EmitRewrite.Rewrite(c.Operand, Map), new PrimitiveType(Primitive.Object), ConversionKind.Reference));
        }
        return EmitRewrite.Rewrite(module, Map);
    }

    /// <summary>The generated class or interface <paramref name="type"/> is, or null.</summary>
    internal static ModuleType? Named(EmitType type) => type switch
    {
        ModuleType m => m,
        NullableType { Inner: ModuleType m } => m,
        _ => null,
    };
}
