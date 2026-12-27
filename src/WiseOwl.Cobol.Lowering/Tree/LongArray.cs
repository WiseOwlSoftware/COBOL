// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>The array of a list that has no limit of length, whose elements are structures. Built in one expression, all of them are in the frame of the method at once, some 500 bytes for an argument, and 2,000 overflow
/// the stack of a process's main thread. A long list is therefore filled by blocks of statements, which <see cref="BodyDivision"/> moves to further methods.</summary>
internal static class LongArray
{
    /// <summary>The most elements one expression builds, and one block of a longer list.</summary>
    public const int Block = 32;

    /// <summary>The array of <paramref name="values"/>.</summary>
    /// <param name="b">The builder.</param>
    /// <param name="element">The type of the elements.</param>
    /// <param name="values">The elements, in their order.</param>
    /// <param name="name">The name of the local that holds a long list's array.</param>
    /// <param name="ahead">Takes the statements that fill a long list's array, which run before the expression.</param>
    public static EmitExpr Of(EmitBuilder b, EmitType element, IReadOnlyList<EmitExpr> values, string name, ICollection<EmitStmt> ahead)
    {
        if (values.Count <= Block) return b.ArrayInit(element, [.. values]);
        EmitExpr Number(int value) => b.Constant(new PrimitiveType(Primitive.Int32), value);
        var array = b.NewLocal(name, new ArrayType(element));
        ahead.Add(b.LocalDecl(array, b.NewArray(element, Number(values.Count))));
        for (int first = 0; first < values.Count; first += Block)
            ahead.Add(b.Block([.. values.Skip(first).Take(Block).Select((value, i) => b.Do(b.Store(b.ElementAt(b.Load(b.LocalAt(array)), Number(first + i)), value)))]));
        return b.Load(b.LocalAt(array));
    }
}
