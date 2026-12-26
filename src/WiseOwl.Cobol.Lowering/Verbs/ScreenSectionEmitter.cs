// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The SCREEN SECTION (ISO/IEC 1989:2023 §2023:13.9, §2023:13.17; docs/rearchitecture/DESIGN-screen-facility.md section 3.4) as emit-tree nodes of the family
/// <see cref="EmitFamily.ReportScreenCommunicationSections"/>. A screen record is a description, not storage, so it becomes one engine and five methods of the class of
/// the program that declares it:
/// <list type="bullet">
/// <item>the engine field <c>__SCR_n</c>, a <c>CobolScreen</c> built from the record's layout table when the instance is first activated or, in a class definition, when
/// the object is created (<see cref="EmitScreenConstruction"/>). The attributes of screen items are static items (§2023:8.6.4): the settings SET ATTRIBUTE makes
/// are the engine's own where the instance holds the unit's static data, and the static field <c>__SCR_n_Attributes</c> in a function and a recursive program, whose
/// every activation has an instance and an engine of its own. <c>__ResetStatics</c> returns that field to the initial state with the unit's other static data
/// (<see cref="AttributeResets"/>; §2023:14.6.2.3.2);</item>
/// <item><c>__SCR_n_Load</c> and <c>__SCR_n_Store</c>, the only screen code that touches COBOL data: a switch over the item number whose arms run the statements the
/// binder bound for the item (<see cref="ScreenLoad"/>, <see cref="ScreenStore"/>), which are MOVE and COMPUTE statements the statement emitter lowers as it lowers any
/// other (§2023:14.9.1.4 GR13 and GR22, §2023:14.9.11.4 GR13). No conversion is written here;</item>
/// <item><c>__SCR_n_Consistent</c>, the argument rule of NUMVAL or NUMVAL-C for a field's characters (§2023:14.9.1.4 GR20): TEST-NUMVAL or TEST-NUMVAL-C rendered over
/// the store's own function reference (<see cref="ScaledFunctionRenderer.ArgumentTestOf"/>), so the editor and the transfer ask one rule with one set of arguments;</item>
/// <item><c>__SCR_n_Operand</c>, the value of an identifier operand of LINE, COLUMN or a color clause, read when the engine asks;</item>
/// <item><c>__SCR_n_Unchanged</c>, the characters that stand for a field the operator does not change: the item's whole device form, which for a numeric-edited
/// item is the numeric form of its value (row I4 of the design's section 2.14).</item>
/// </list>
/// The engine receives the five methods as delegates. The statements that drive it are <see cref="ScreenStatementEmitter"/>'s.
/// </summary>
internal sealed class ScreenSectionEmitter(EmitContext ctx, NumericRenderer num, ConditionRenderer cond, NumericStoreEmitter numericStore, EcState ecState)
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Str = new(Primitive.String);

    private TreeEmission Tree => ctx.RequiredTree("the SCREEN SECTION");

    private EmitBuilder B => Tree.Builder;

    private EmitExpr I(int value) => B.Constant(Int, value);

    /// <summary>The members of the unit's class for the screen records the unit declares: each record's engine field, in a unit whose static data are static
    /// fields each record's attribute settings (<see cref="StaticAttributes"/>), then each record's five methods.</summary>
    public ImmutableArray<EmitMember> EmitScreenMembers()
    {
        var records = ctx.Data.Screens.Declared;
        if (records.Count == 0) return [];
        var b = B;
        using var scope = b.Family(EmitFamily.ReportScreenCommunicationSections);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var record in records)
            members.Add(b.Stamp(new FieldDecl(MemberNames.ScreenEngineField(record.Ordinal), RuntimeRefs.Types.CobolScreen, Nullability.Oblivious, false, false,
                Visibility.Private, [], b.Constant(RuntimeRefs.Types.CobolScreen, null))) with
            {
                BlankLinesBefore = members.Count == 0 ? 1 : 0,
                Comments = [b.Stamp(new Comment($"screen record {record.Name ?? "FILLER"} (ISO §2023:13.17)", CommentPlacement.EndOfLine))],
            });
        if (ctx.Data.UnitStaticWs)
            foreach (var record in records)
                members.Add(b.Stamp(new FieldDecl(MemberNames.ScreenAttributesField(record.Ordinal), RuntimeRefs.Types.ScreenAttributeSettings, Nullability.Oblivious, true,
                    false, Visibility.Private, [], NoSettings(b))) with
                {
                    Comments = [b.Stamp(new Comment($"the attribute settings of {record.Name ?? "FILLER"}: static items (ISO §2023:8.6.4)", CommentPlacement.EndOfLine))],
                });
        foreach (var record in records)
        {
            members.Add(Load(record));
            members.Add(Store(record));
            members.Add(Consistent(record));
            members.Add(Operand(record));
            members.Add(Unchanged(record));
        }
        return members.ToImmutable();
    }

    /// <summary>The construction of the engines of the unit's screen records, each from its layout table, its attribute settings and the delegates over its five
    /// methods. It runs once for an instance of the unit's class, because the methods read that instance's data. The settings live as long as the unit's static
    /// data do (§2023:8.6.4): where the instance holds the static data (a program that is not recursive, an initial program, a factory, an object) the engine
    /// has settings of its own, and a new instance is the initial state, in which "The attributes of screen items are set as specified in the screen description
    /// entry" (§2023:14.6.2.3.2); where the static data are static fields, the engine of each activation reads the record's one static settings object
    /// (<see cref="StaticAttributes"/>).</summary>
    public ImmutableArray<EmitStmt> EmitScreenConstruction()
    {
        var records = ctx.Data.Screens.Declared;
        if (records.Count == 0) return [];
        var b = B;
        using var scope = b.Family(EmitFamily.ReportScreenCommunicationSections);
        var ctor = RuntimeRefs.CobolScreen.New;
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var record in records)
        {
            var layout = b.ArrayInit(RuntimeRefs.Types.ScreenFieldSpec, [.. record.Items.Select(item => Spec(item.Spec))]);
            statements.Add(b.Do(b.Store(Tree.Places.ScreenEnginePlace(record.Ordinal, 0), b.New(ctor,
                layout,
                ctx.Data.UnitStaticWs ? b.Load(StaticAttributes(b, Tree.Self, record)) : NoSettings(b),
                OwnMethod(record, LoadRole, [Int, Int, Int], Str, ctor.ParameterTypes[2]),
                OwnMethod(record, StoreRole, [Int, Int, Int, Str], RuntimeRefs.Types.ScreenConditions, ctor.ParameterTypes[3]),
                OwnMethod(record, ConsistentRole, [Int, Str], Bool, ctor.ParameterTypes[4]),
                OwnMethod(record, OperandRole, [Int], Long, ctor.ParameterTypes[5]),
                OwnMethod(record, UnchangedRole, [Int], Str, ctor.ParameterTypes[6]),
                b.Constant(Bool, ctx.Data.Configuration.DecimalPointIsComma),
                b.Constant(Str, ctx.Data.Configuration.CurrencyStrings)))));
        }
        return statements.ToImmutable();
    }

    /// <summary>Attribute settings in which no SET statement has changed anything: every attribute is as its entry describes it (§2023:14.6.2.3.2).</summary>
    private static EmitExpr NoSettings(EmitBuilder b) => b.New(RuntimeRefs.ScreenAttributeSettings.New);

    /// <summary>The static field of <paramref name="unit"/>'s class that holds the attribute settings of <paramref name="record"/>, in a unit whose static data are
    /// static fields (<c>DataBindResult.UnitStaticWs</c>).</summary>
    private static EmitPlace StaticAttributes(EmitBuilder b, ModuleType unit, ScreenModel record) =>
        b.FieldAt(null, new FieldRef(unit, MemberNames.ScreenAttributesField(record.Ordinal), RuntimeRefs.Types.ScreenAttributeSettings, true));

    /// <summary>The statements of <c>__ResetStatics</c> for the screen records <paramref name="data"/> declares: when static data is placed in the initial state,
    /// "The attributes of screen items are set as specified in the screen description entry" (§2023:14.6.2.3.2), so each record's static settings field receives
    /// the value its declaration carries. None for a unit whose instance holds its static data, where a new instance is the initial state.</summary>
    public static ImmutableArray<EmitStmt> AttributeResets(EmitBuilder b, DataBindResult data, ModuleType unit)
    {
        if (!data.UnitStaticWs || data.Screens.Declared.Count == 0) return [];
        using var scope = b.Family(EmitFamily.ReportScreenCommunicationSections);
        return [.. data.Screens.Declared.Select(record => b.Commented(b.Do(b.Store(StaticAttributes(b, unit, record), NoSettings(b))),
            $"the attributes of screen record {record.Name ?? "FILLER"} as its entries describe them (§2023:14.6.2.3.2)"))];
    }

    private const string LoadRole = "Load";
    private const string StoreRole = "Store";
    private const string ConsistentRole = "Consistent";
    private const string OperandRole = "Operand";
    private const string UnchangedRole = "Unchanged";

    /// <summary>The instance method <paramref name="role"/> of <paramref name="record"/> as a delegate over <c>this</c>.</summary>
    private EmitExpr OwnMethod(ScreenModel record, string role, ImmutableArray<EmitType> parameters, EmitType returns, EmitType delegateType)
    {
        var self = Tree.Self;
        return B.MethodGroup(new MethodRef(self, MemberNames.ScreenMethod(record.Ordinal, role), parameters, returns, false, 0), delegateType, B.Load(B.ThisAt(self)));
    }

    /// <summary>One entry of the layout table: the binder's <see cref="ScreenFieldSpec"/>, written as the construction of the same value.</summary>
    private EmitExpr Spec(ScreenFieldSpec spec)
    {
        var b = B;
        var ctor = RuntimeRefs.ScreenFieldSpec.New;
        return b.New(ctor, I(spec.Parent), b.Constant(Bool, spec.IsGroup), I(spec.Size), b.Constant(ctor.ParameterTypes[3], (int)spec.Category),
            b.Constant(ctor.ParameterTypes[4], (int)spec.Attributes), b.Constant(ctor.ParameterTypes[5], (int)spec.Behavior),
            Position(spec.Line), Position(spec.Column), Position(spec.Foreground), Position(spec.Background), I(spec.Occurs), I(spec.FullDigits));
    }

    /// <summary>One LINE, COLUMN or color clause of the layout table.</summary>
    private EmitExpr Position(ScreenOperand operand)
    {
        var b = B;
        var ctor = RuntimeRefs.ScreenOperand.New;
        return b.New(ctor, b.Constant(ctor.ParameterTypes[0], (int)operand.Kind), b.Constant(Long, operand.Constant), I(operand.Operand));
    }

    private MethodDecl Method(ScreenModel record, string role, ImmutableArray<ParameterDecl> parameters, EmitType returns, Block body, string comment) =>
        B.Stamp(new MethodDecl(MemberNames.ScreenMethod(record.Ordinal, role), parameters, returns, Nullability.Oblivious, false, Visibility.Private, body, [])) with
        {
            Comments = [B.Stamp(new Comment($"screen record {record.Name ?? "FILLER"}: {comment}", CommentPlacement.OwnLine))],
        };

    private ParameterDecl Param(string name, EmitType type) => ProgramClassRefs.Param(B, name, type);

    /// <summary>The stores of the occurrence numbers into the temporaries that subscript the item's operands (<see cref="ScreenItemModel.Occurrences"/>), outermost first.
    /// Each written OCCURS clause is one dimension, <c>OCCURS 1 TIMES</c> too, and the engine passes its number from 1.</summary>
    private IEnumerable<EmitStmt> Occurrences(ScreenItemModel item)
    {
        var b = B;
        if (item.Occurrences.Count > 2)
            throw new InvalidOperationException($"the screen item {item.Name ?? "FILLER"} has {item.Occurrences.Count} dimensions, and the engine passes two occurrence numbers");
        for (int dimension = 0; dimension < item.Occurrences.Count; dimension++)
        {
            var number = b.Convert(b.Load(b.ParamAt(1 + dimension, dimension == 0 ? "occurrence1" : "occurrence2", Int)), Long, ConversionKind.NumericWiden);
            foreach (var statement in numericStore.StoreArith(item.Occurrences[dimension], new NumX(number, 0), CobolRounding.Truncation))
                yield return statement;
        }
    }

    /// <summary><c>string __SCR_n_Load(int item, int occurrence1, int occurrence2)</c>: the item's transfer from its FROM or USING item or its literal, by the MOVE rules
    /// (§2023:14.9.1.4 GR13, §2023:14.9.11.4 GR13), and then the item's device form, whole. An item without a source has no arm: the engine gives it the fill of its
    /// category and does not ask.</summary>
    private MethodDecl Load(ScreenModel record)
    {
        var b = B;
        var sections = ImmutableArray.CreateBuilder<SwitchSection>();
        foreach (var item in record.Items)
        {
            if (item.Load is not { } load) continue;
            var arm = new List<EmitStmt>();
            arm.AddRange(Occurrences(item));
            arm.AddRange(cond.Steps(load.Steps));
            arm.Add(b.Return(CharactersOf(load.DeviceForm)));
            sections.Add(b.Section([item.Index], b.Block([.. arm])));
        }
        var body = b.Block(b.Switch(b.Load(b.ParamAt(0, "item", Int)), sections.ToImmutable()), b.Return(b.Constant(Str, "")));
        return Method(record, LoadRole, [Param("item", Int), Param("occurrence1", Int), Param("occurrence2", Int)], Str, body,
            "each output item's MOVE from its source, and its device form (§2023:14.9.1.4 GR13, §2023:14.9.11.4 GR13)");
    }

    /// <summary><c>ScreenConditions __SCR_n_Store(int item, int occurrence1, int occurrence2, string text)</c>: the transfer of a field's characters to the item's TO
    /// or USING item (§2023:14.9.1.4 GR22), and the one condition that kept the field from being transferred, or none. The characters go into the store's temporary. A
    /// numeric or numeric-edited item whose characters are no argument of NUMVAL or NUMVAL-C is not transferred and the answer is EC-DATA-INCOMPATIBLE (GR21: "the
    /// fields with inconsistent data are not transferred"). Its COMPUTE is the ACCEPT's, so the ACCEPT's checking decides its size error (§2023:14.7.5), and one
    /// method serves every ACCEPT of the record: where the statement enables EC-SIZE-TRUNCATION (<c>ExceptionState.IsChecked(CheckedCondition.SizeTruncation)</c>, which
    /// <c>ScreenStatementEmitter</c> sets around the engine's call), the method runs the store's size-checked steps (<see cref="ScreenStore.Checked"/>), which leave
    /// the receiving item unchanged on a size error, and answers EC-SIZE-TRUNCATION for the statement to raise; elsewhere it runs the COMPUTE as a statement without
    /// that checking does. A compilation group that checks no exception condition has the second form alone (<see cref="EcState.Active"/>).</summary>
    private MethodDecl Store(ScreenModel record)
    {
        var b = B;
        var answers = RuntimeRefs.Types.ScreenConditions;
        EmitStmt Answer(ScreenConditions condition) => b.Return(b.Constant(answers, (int)condition));
        var sections = ImmutableArray.CreateBuilder<SwitchSection>();
        foreach (var item in record.Items)
        {
            if (item.Store is not { } store) continue;
            var arm = new List<EmitStmt>();
            arm.AddRange(Occurrences(item));
            arm.Add(Characters(store, b.Load(b.ParamAt(3, "text", Str))));
            if (NumvalOf(item, store) is { } numval)
                arm.Add(b.If(b.Unary(UnaryOp.Not, Acceptable(numval)), b.Block(Answer(ScreenConditions.DataIncompatible))));
            if (store.Checked is { } sizeChecked && ecState.Active)
            {
                var sizeError = b.Binary(BinaryOp.NotEqual,
                    NumericRenderer.HostInt64Node(num.AsNum(new BoundFieldOperand(sizeChecked.SizeError), ReceiverContext.None)), b.Constant(Long, 0L));
                arm.Add(b.If(new NumNodes(b).RuntimeTruncationChecking(), b.Block(
                [
                    .. cond.Steps(sizeChecked.Steps),
                    b.If(sizeError, b.Block(Answer(ScreenConditions.SizeTruncation))),
                    Answer(ScreenConditions.None),
                ])));
            }
            arm.AddRange(cond.Steps(store.Steps));
            arm.Add(Answer(ScreenConditions.None));
            sections.Add(b.Section([item.Index], b.Block([.. arm])));
        }
        var body = b.Block(b.Switch(b.Load(b.ParamAt(0, "item", Int)), sections.ToImmutable()), Answer(ScreenConditions.None));
        return Method(record, StoreRole, [Param("item", Int), Param("occurrence1", Int), Param("occurrence2", Int), Param("text", Str)], answers, body,
            "each input item's transfer to its TO or USING item (§2023:14.9.1.4 GR22)");
    }

    /// <summary><c>bool __SCR_n_Consistent(int item, string text)</c>: whether a field's characters are consistent with the item's PICTURE, which for a numeric item is
    /// "acceptable as an argument to the NUMVAL function" and for a numeric-edited one to NUMVAL-C (§2023:14.9.1.4 GR20). Every other item accepts what the editor let
    /// the operator key.</summary>
    private MethodDecl Consistent(ScreenModel record)
    {
        var b = B;
        var sections = ImmutableArray.CreateBuilder<SwitchSection>();
        foreach (var item in record.Items)
        {
            if (item.Store is not { } store || NumvalOf(item, store) is not { } numval) continue;
            sections.Add(b.Section([item.Index], b.Block(Characters(store, b.Load(b.ParamAt(1, "text", Str))), b.Return(Acceptable(numval)))));
        }
        var body = b.Block(b.Switch(b.Load(b.ParamAt(0, "item", Int)), sections.ToImmutable()), b.Return(b.Constant(Bool, true)));
        return Method(record, ConsistentRole, [Param("item", Int), Param("text", Str)], Bool, body,
            "whether a field's characters are an argument of NUMVAL or NUMVAL-C (§2023:14.9.1.4 GR20)");
    }

    /// <summary><c>long __SCR_n_Operand(int index)</c>: the value of the identifier operand <paramref name="record"/> numbers <c>index</c>
    /// (<see cref="ScreenModel.Operands"/>), an unsigned integer item of a LINE, COLUMN or color clause.</summary>
    private MethodDecl Operand(ScreenModel record)
    {
        var b = B;
        var sections = ImmutableArray.CreateBuilder<SwitchSection>();
        for (int index = 0; index < record.Operands.Count; index++)
            sections.Add(b.Section([index], b.Block(b.Return(NumericRenderer.HostInt64Node(num.AsNum(record.Operands[index], ReceiverContext.None))))));
        var body = b.Block(b.Switch(b.Load(b.ParamAt(0, "index", Int)), sections.ToImmutable()), b.Return(b.Constant(Long, 0L)));
        return Method(record, OperandRole, [Param("index", Int)], Long, body, "the identifier operands of LINE, COLUMN and the color clauses");
    }

    /// <summary><c>string __SCR_n_Unchanged(int item)</c>: the characters <c>Store</c> receives for a field the operator does not change, which the engine asks right
    /// after <c>Load</c> of the same field, while the item's temporaries hold what that load made. They are the item's whole device form, so the transfer gives the
    /// receiving item the value the item was given (§2023:14.9.1.4 GR13, GR22): for a numeric-edited item the numeric form of its value
    /// (<see cref="ScreenLoad.NumericForm"/>), which NUMVAL-C reads whatever the PICTURE's editing, for every other item the form <c>Load</c> returned.</summary>
    private MethodDecl Unchanged(ScreenModel record)
    {
        var b = B;
        var sections = ImmutableArray.CreateBuilder<SwitchSection>();
        foreach (var item in record.Items)
        {
            if (item.Load is not { } load) continue;
            sections.Add(b.Section([item.Index], b.Block(b.Return(CharactersOf(load.NumericForm ?? load.DeviceForm)))));
        }
        var body = b.Block(b.Switch(b.Load(b.ParamAt(0, "item", Int)), sections.ToImmutable()), b.Return(b.Constant(Str, "")));
        return Method(record, UnchangedRole, [Param("item", Int)], Str, body, "the characters that stand for a field the operator does not change (§2023:14.9.1.4 GR22)");
    }

    /// <summary>The characters the item at <paramref name="place"/> holds, as any operand's characters are read.</summary>
    private EmitExpr CharactersOf(Place place) => new OperandCharacters(num).AsString(new BoundFieldOperand(place));

    /// <summary>The store of a field's characters into the temporary the bound transfer reads (<see cref="ScreenStore.Text"/>): aligned at the left in the temporary's
    /// positions and filled with spaces, as the content of an alphanumeric or national item.</summary>
    private EmitStmt Characters(ScreenStore store, EmitExpr text) =>
        Tree.Places.Write(store.Text, B.Call(RuntimeRefs.ScreenStatement.Characters, null, text, ReceivingStore.CharacterPositions(B, Tree.Places, store.Text)));

    /// <summary>The NUMVAL or NUMVAL-C reference of the item's store: the right side of its COMPUTE (§2023:14.9.1.4 GR22). An item of another category has none.</summary>
    private static BoundIntrinsicCall? NumvalOf(ScreenItemModel item, ScreenStore store)
    {
        if (item.Spec.Category is not (ScreenFieldCategory.Numeric or ScreenFieldCategory.NumericEdited)) return null;
        return store.Steps.OfType<BoundCompute>().Select(static compute => compute.Rhs).OfType<BoundIntrinsicCall>()
                   .FirstOrDefault(static call => call.Sig.Id is IntrinsicFunction.Numval or IntrinsicFunction.NumvalC)
               ?? throw new InvalidOperationException($"the store of the {item.Spec.Category} screen item {item.Name ?? "FILLER"} holds no COMPUTE of FUNCTION NUMVAL or "
                   + "NUMVAL-C (§2023:14.9.1.4 GR22), so its consistency rule (GR20) has no function reference to ask");
    }

    /// <summary>The test that the store's temporary holds an argument <paramref name="numval"/> accepts: TEST-NUMVAL or TEST-NUMVAL-C of the same arguments answers 0
    /// (§2023:15.93.4, §2023:15.94.4).</summary>
    private EmitExpr Acceptable(BoundIntrinsicCall numval) =>
        B.Binary(BinaryOp.Equal, NumericRenderer.HostInt64Node(num.Intrinsics.Scaled.ArgumentTestOf(numval)), B.Constant(Long, 0L));
}
