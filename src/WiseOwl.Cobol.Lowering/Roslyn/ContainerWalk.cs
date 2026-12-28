// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The way from a contained program's instance to a containing one's, where GLOBAL storage lives (§2023:13.18.27.4 GR2). Each contained class holds the instance of the program that directly
/// contains it (<see cref="MemberNames.OuterField"/>), and one three or more levels deep may hold that of a container farther out too (<see cref="MemberNames.FartherField"/>), so that a
/// reference across <c>d</c> levels reads some 2 log d fields and not d: neither the code of a nest whose every program names an item of the outermost one nor the time of each such reference grows
/// with the depth. A nest of two levels, the depth of nearly every program, has the first field alone.
/// <para>Which container that is follows from the level alone: a level is a sum of numbers 2^k-1, the greatest first, and the second field spans the last of them (3 at levels 3 and 6, 7 at level
/// 7). It is the farther container of the farther container of the directly containing program, so the constructor finds it in two reads.</para>
/// </summary>
internal static class ContainerWalk
{
    /// <summary>How many levels out the container is that a program <paramref name="level"/> levels inside the outermost one holds in its second field; 1 for a program with no second field.</summary>
    public static int Span(int level)
    {
        int part = 1;
        while (level > 0)
        {
            for (part = 1; 2 * part + 1 <= level; part = 2 * part + 1) { }
            level -= part;
        }
        return part;
    }

    /// <summary>The instance <paramref name="levels"/> levels out of <paramref name="instance"/>, an instance of the program class <paramref name="type"/> that is <paramref name="level"/> levels inside
    /// the outermost program, and its class. <paramref name="container"/> gives the class a number of levels out of <paramref name="type"/>.</summary>
    public static (ModuleType Type, EmitExpr Instance) Out(EmitBuilder b, ModuleType type, EmitExpr instance, int level, int levels, Func<int, ModuleType> container)
    {
        for (int at = 0; at < levels;)
        {
            int span = Span(level - at);
            if (span > levels - at) span = 1;
            at += span;
            var next = container(at);
            instance = b.Load(b.FieldAt(instance, new FieldRef(type, span > 1 ? MemberNames.FartherField : MemberNames.OuterField, next, false)));
            type = next;
        }
        return (type, instance);
    }
}
