// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE ONE PLACE AN EDITED ITEM'S MASK IS WRITTEN INTO EMITTED C#. Every edit, de-edit and VALIDATE test of a numeric-edited or character-edited item takes the
/// item's picture analyzed (<c>EditMask</c>, or <c>FloatEdit.FloatMask</c> for the floating-point form of §2023:13.18.40.4 GR13b): the module states each DISTINCT mask
/// ONCE as a <c>static readonly</c> field of <c>__EditMasks</c> and every use names the field, so the picture is analyzed once per module and not at every execution.
/// <para>One instance per run unit, shared by every per-unit <see cref="Emit.EmitContext"/> like <see cref="GroupAtomTable"/>, and emitted once, after every unit, by
/// <see cref="Emit"/>. Masks are identified by their node (<see cref="EmitTreeDump"/>), so two items of one description share a field.</para>
/// </summary>
internal sealed class EditMaskTable
{
    private static readonly ModuleType TableType = new(ModuleNamespace.EditMasksClass);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private static readonly PrimitiveType Symbol = new(Primitive.Char);

    private readonly Dictionary<string, FieldRef> _fieldOfMask = new(StringComparer.Ordinal);
    private readonly List<(FieldRef Field, EmitExpr Mask)> _fields = [];

    /// <summary>A read of the field that holds the mask of <paramref name="item"/>.</summary>
    public EmitExpr Of(EmitBuilder b, DataItem item) => Of(b, item.OperandPic!, item.BlankWhenZero);

    /// <summary>A read of the field that holds the mask of <paramref name="pic"/>, with every part of the item's editing configuration: BLANK WHEN ZERO
    /// (§2023:13.18.8.4 GR1), DECIMAL-POINT IS COMMA (§2023:12.3.7.4 GR14), the PICTURE EDITING rules (§2023:13.18.40.2 Format 1's EDITING phrase) and the currency
    /// string (§2023:12.3.7.4 GR13). A floating-point edited picture holds no currency symbol (§2023:13.18.40.6 Table 10: no currency column precedes E), so its mask has
    /// no currency string.</summary>
    public EmitExpr Of(EmitBuilder b, PicInfo pic, bool blankWhenZero) => pic.IsFloatEdited
        ? Read(b, RuntimeRefs.Types.FloatEdit_FloatMask, m => m.New(RuntimeRefs.FloatEdit_FloatMask.New, m.Constant(Text, pic.EditMask!), Rules(m, pic),
            m.Constant(Flag, blankWhenZero), m.Constant(Flag, pic.DecimalPointIsComma)))
        : Read(b, RuntimeRefs.Types.EditMask, m => m.New(RuntimeRefs.EditMask.New, m.Constant(Text, pic.EditMask!), Rules(m, pic),
            m.Constant(Flag, blankWhenZero), m.Constant(Flag, pic.DecimalPointIsComma), m.Constant(Text, pic.CurrencyString)));

    /// <summary>A read of the field that holds the mask of the character positions <paramref name="positions"/>, an alphanumeric, alphanumeric-edited or national-edited
    /// picture of simple insertion alone (§2023:13.18.40.5 GR2, Table 7), with the PICTURE EDITING rules of <paramref name="pic"/>.</summary>
    public EmitExpr OfPositions(EmitBuilder b, string positions, PicInfo pic) =>
        Read(b, RuntimeRefs.Types.EditMask, m => m.New(RuntimeRefs.EditMask.New, m.Constant(Text, positions), Rules(m, pic),
            m.Constant(Flag, false), m.Constant(Flag, false), m.Constant(Text, null)));

    /// <summary>The PICTURE EDITING rules: an array of one <c>CobolEdit.EditRule(character-1, negative, positive, simpleInsertion, floating)</c> per resolved rule, in the
    /// binder's order, or null for an item with none.</summary>
    private static EmitExpr Rules(EmitBuilder b, PicInfo pic) =>
        pic.EditingRules is { Count: > 0 } rules
            ? b.ArrayInit(RuntimeRefs.Types.CobolEdit_EditRule, [.. rules.Select(r => (EmitExpr)b.New(RuntimeRefs.CobolEdit_EditRule.New, b.Constant(Symbol, r.Char1),
                b.Constant(Text, r.Neg), b.Constant(Text, r.Pos), b.Constant(Flag, r.SimpleInsertion), b.Constant(Flag, r.Floating)))])
            : b.Constant(new ArrayType(RuntimeRefs.Types.CobolEdit_EditRule), null);

    /// <summary>A read of the field that holds <paramref name="mask"/>, the first use of a mask adding the field.</summary>
    private EmitExpr Read(EmitBuilder b, EmitType type, Func<EmitBuilder, EmitExpr> mask)
    {
        var own = new EmitBuilder();
        EmitExpr node;
        using (own.Family(EmitFamily.EditedData)) node = mask(own);
        string key = EmitTreeDump.Dump(node);
        if (!_fieldOfMask.TryGetValue(key, out var field))
        {
            field = new FieldRef(TableType, $"M{_fields.Count}", type, true);
            _fieldOfMask[key] = field;
            _fields.Add((field, node));
        }
        return b.Load(b.FieldAt(null, field));
    }

    /// <summary>Declare the class holding every mask a unit named; null when none was. Called once, after the last unit has been emitted.</summary>
    public TypeDecl? Emit()
    {
        if (_fields.Count == 0) return null;
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.EditedData);
        return b.Stamp(new TypeDecl(ModuleNamespace.EditMasksClass, TypeDeclKind.StaticClass, Visibility.Internal, [],
            [.. _fields.Select(f => (EmitMember)b.Stamp(new FieldDecl(f.Field.Name, f.Field.Type, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Internal, [], f.Mask)))],
            []));
    }
}
