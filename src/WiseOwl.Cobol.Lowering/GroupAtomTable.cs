// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE ONE PLACE A §2023:8.5.1.12 ATOM ARRAY IS WRITTEN INTO EMITTED C#. Every shape a statement or an
/// activation boundary hands the runtime — <c>VarGroupConversion.Reshape</c> / <c>Overlay</c> / <c>Compare</c>, the
/// fixed ⇄ variable-length conversions, <c>CobolArg.Atoms</c>, a formal's adapter — is a <see cref="GroupAtom"/> array
/// that the compiler knows in full, so the module states each DISTINCT array ONCE as a <c>static readonly</c> field of
/// <c>__GroupAtoms</c> and every use names the field. Written inline, a literal allocated its array and one record per
/// atom on every execution of a variable-length MOVE, comparison or CALL; and the runtime's per-pair caches (the
/// correspondence walk and the carrier geometry, <c>CobolVarGroup</c>) key on the array's reference, which an inline
/// literal never repeats.
/// <para>One instance per run unit, shared by every per-unit <see cref="Emit.EmitContext"/> like the
/// <see cref="NameAllocator"/>, and emitted once, after every unit, by <see cref="Emit"/>. Arrays are identified by their
/// node (<see cref="ActivationDescriptionTree.Atoms(GroupAtom[])"/>, keyed by <see cref="EmitTreeDump"/>), never by printed C#, so two descriptions of one shape share a field.</para>
/// </summary>
internal sealed class GroupAtomTable
{
    /// <summary>The emitted static class that holds the arrays: the compiler's reserved name, so every back end keeps it
    /// out of the names a program is published under.</summary>
    public const string ClassName = WiseOwl.Cobol.Compiler.Binding.Model.ModuleNamespace.GroupAtomsClass;

    private readonly Dictionary<string, string> _fieldOfShape = new(StringComparer.Ordinal);
    private readonly List<(string Field, EmitExpr Array)> _fields = [];

    /// <summary>The C# expression naming the field that holds <paramref name="atoms"/>; the first use of a shape adds
    /// the field.</summary>
    public string Ref(GroupAtom[] atoms) => $"{ClassName}.{Field(atoms)}";

    /// <summary>The node of <see cref="Ref"/>: a read of the static field that holds <paramref name="atoms"/> (kb/Work PB6912: the host entry's <c>Call</c>
    /// states a variable-length record's area shape).</summary>
    public EmitExpr RefNode(EmitBuilder b, GroupAtom[] atoms) => b.Load(b.FieldAt(null, new FieldRef(TableType, Field(atoms), ArrayOfAtoms, true)));

    private static readonly ModuleType TableType = new(ClassName);
    private static readonly ArrayType ArrayOfAtoms = new(RuntimeRefs.Types.GroupAtom);

    /// <summary>The name of the field that holds <paramref name="atoms"/>; the first use of a shape adds the field.</summary>
    private string Field(GroupAtom[] atoms)
    {
        var array = ActivationDescriptionTree.Atoms(atoms);
        string key = EmitTreeDump.Dump(array);
        if (!_fieldOfShape.TryGetValue(key, out string? field))
        {
            field = $"A{_fields.Count}";
            _fieldOfShape[key] = field;
            _fields.Add((field, array));
        }
        return field;
    }

    /// <summary>Declare the class holding every array <see cref="Ref"/> named — nothing when none was — as an emit-tree type (kb/Work PB6912): a node may then
    /// name its fields (<see cref="RefNode"/>). Called once, after the last unit has been emitted; null when no array was named.</summary>
    public TypeDecl? Emit()
    {
        if (_fields.Count == 0) return null;
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.GroupRecords);
        return b.Stamp(new TypeDecl(ClassName, TypeDeclKind.StaticClass, Visibility.Internal, [],
            [.. _fields.Select(f => (EmitMember)b.Stamp(new FieldDecl(f.Field, ArrayOfAtoms, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Internal, [], f.Array)))],
            []));
    }
}
