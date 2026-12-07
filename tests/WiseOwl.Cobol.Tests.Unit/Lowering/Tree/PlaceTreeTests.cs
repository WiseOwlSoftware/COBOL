// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The Carrier-to-EmitType map and the tree place builders (kb/Work PB6869; DESIGN-emit-tree.md section 4), one test per arm the census of <see cref="PlaceTreeDriftTests"/> does not
/// witness: the segment kinds only a cell-backed area or a method reaches, the guard and the unbuilt forms that refuse, and each carrier kind's type.
/// </summary>
public sealed class PlaceTreeTests
{
    private static readonly IReadOnlySet<string> None = new HashSet<string>();
    private static readonly StorageType Long = new StorageType.Scalar(Carrier.Int64);
    private static readonly StorageType Str = new StorageType.Scalar(Carrier.String);

    /// <summary>⛔ NO PRODUCER STATES AN ITEM'S STORAGE TYPE ITSELF (kb/Work PB6869). A segment that stands for a data item is built from the item
    /// (<c>new MemberSegment(item)</c>, <c>new FixedTableSegment(index, item)</c>, <c>new DynTableSegment(index, item)</c>, <c>LocalRootSegment.ForElement/ForField</c>), which derive the type from it
    /// in one place; <c>StorageType.OfField</c> and <c>OfElement</c> are called only there and by the builder of a path's root (<c>PlaceBuilder</c>, whose two uses pick the
    /// guarded field root and the carrier). A new producer that picks the type itself, or the wrong one (the field type where the element type belongs), is red here, so no producer
    /// of a cursor, a verb or a lowering path is outside the check.</summary>
    [Fact]
    public void OnlyTheSegmentFactoriesAndThePathRootChooseAnItemsStorageType()
    {
        var allowed = new Dictionary<string, int>
        {
            ["Compiler/Binding/Model/StorageType.cs"] = int.MaxValue,
            ["Compiler/Binding/Model/AccessPath.cs"] = int.MaxValue,
            ["Compiler/Binding/Model/PlaceBuilder.cs"] = 2,
        };
        var offenders = new List<string>();
        string src = TestRepo.At("src");
        foreach (string file in Directory.EnumerateFiles(src, "*.cs", SearchOption.AllDirectories))
        {
            string relative = Path.GetRelativePath(src, file).Replace('\\', '/').Replace("WiseOwl.Cobol.", "");
            if (relative.Contains("/obj/") || relative.Contains("/bin/")) continue;
            int uses = System.Text.RegularExpressions.Regex.Matches(File.ReadAllText(file), @"StorageType\.Of(Field|Element)\(").Count;
            if (uses > allowed.GetValueOrDefault(relative)) offenders.Add($"{relative}: {uses}");
        }
        Assert.True(offenders.Count == 0, "these files choose an item's storage type themselves instead of building the segment from the item: " + string.Join(", ", offenders));
    }

    /// <summary>Only the members every emitter wrote without a type argument infer it (<c>CobolTable.At</c>, the omitted-formal guards); every other generic member of the same types
    /// (<c>Fill</c>, <c>AllArgs</c>, <c>ArgConcat</c>) prints its <c>&lt;T&gt;</c>, as <c>RuntimeApi</c> writes it, or C# would infer another type or none (CS0411).</summary>
    [Fact]
    public void AGenericMemberOfCobolTable_ThatIsNotAnAccessor_PrintsItsTypeArgument()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var dec = new PrimitiveType(Primitive.Decimal);
        var maker = b.Load(b.LocalAt(b.NewLocal("make", new GenericInstance(RuntimeRefs.Types.Func_2, [new PrimitiveType(Primitive.Int32), dec]))));
        var fill = b.Call(new MethodInstance(RuntimeRefs.CobolTable.Fill, [dec]), null, b.Constant(new PrimitiveType(Primitive.Int32), 3), maker);
        Assert.Equal("CobolTable.Fill<decimal>(3, make)", CSharpExprPrinter.OutsideAnyType.Print(fill));
        Assert.True(CallStyle.PrintsTypeArguments(new MethodInstance(RuntimeRefs.CobolTable.AllArgs, [dec])));
        Assert.True(CallStyle.PrintsTypeArguments(new MethodInstance(RuntimeRefs.CobolTable.ArgConcat, [dec])));
        Assert.False(CallStyle.PrintsTypeArguments(new MethodInstance(RuntimeRefs.CobolTable.At_TArray_Occurrence, [dec])));
        Assert.False(CallStyle.PrintsTypeArguments(new MethodInstance(RuntimeRefs.CobolTable.At_TArray_Occurrence_Occurrence_Int32_Int32, [dec])));
    }

    /// <summary>Every carrier kind that names a type has one tree type, and the C# printer's spelling of it is the text spelling the unconverted emitters use: a kind added to one table and
    /// not the other is red here, which is how the text twin is held until its last emitter is converted.</summary>
    [Fact]
    public void EveryCarrierKind_HasOneTreeType_ThatPrintsAsItsTextSpelling()
    {
        var carriers = new[]
        {
            Carrier.Int64, Carrier.Int128, Carrier.UInt64, Carrier.UInt128, Carrier.Double, Carrier.Single, Carrier.Decimal, Carrier.String, Carrier.Pointer,
            Carrier.ProgramPointer, Carrier.FunctionPointer, Carrier.MessageTag, Carrier.Unstored, Carrier.ObjectReference(new ClassRef("Account")),
        };
        Assert.Equal(Enum.GetValues<CarrierKind>().Length - 1, carriers.Select(c => c.Kind).Distinct().Count());   // every kind but None
        foreach (var carrier in carriers)
        {
            // An object reference is nullable in its declaration (§2023:13.18.63: its initial state is NULL); the type itself is the class.
            Assert.Equal(carrier.EmitType().TrimEnd('?'), CSharpTypeText.Of(CarrierTypes.Of(carrier)));
        }
        Assert.Throws<InvalidOperationException>(() => CarrierTypes.Of(default));
    }

    [Fact]
    public void AStorageType_IsTheTypeOfTheFieldTheDataDivisionDeclares()
    {
        Assert.Equal("long[]", CSharpTypeText.Of(StorageTypes.Of(new StorageType.Array(Long))));
        Assert.Equal("CobolDynTable<string>", CSharpTypeText.Of(StorageTypes.Of(new StorageType.DynTable(Str))));
        Assert.Equal("_T_7", CSharpTypeText.Of(StorageTypes.Of(new StorageType.Record("_T_7"))));
        Assert.Equal("StorageCell", CSharpTypeText.Of(StorageTypes.Of(new StorageType.Cell())));
        Assert.Equal("ManagedPointer<long>", CSharpTypeText.Of(StorageTypes.Of(new StorageType.CarrierPointer(Long))));
    }

    private static (PlaceTree Tree, EmitBuilder Builder, CSharpExprPrinter Printer, EmitBuilder.FamilyScope Scope) Make(params string[] staticRoots)
    {
        var b = new EmitBuilder();
        var scope = b.Family(EmitFamily.Move);
        return (new PlaceTree(b, "P", new HashSet<string>(staticRoots), None), b, new CSharpExprPrinter("P"), scope);
    }

    /// <summary>The path of a cell-backed area's dynamic-capacity table element's backing (kb/Work PB1042): a method local that is the area's cell, the table component, the element's
    /// cell, then the cell's character backing. Each step is a segment kind a cell reaches and an elementary member does not.</summary>
    [Fact]
    public void ACellsTableElementBacking_PrintsAsTheTextDoes()
    {
        var identity = new StatementLocal(StatementLocalRole.CorrespondingSendingAnchor, 3);
        var (tree, b, printer, scope) = Make();
        using var _ = scope;
        tree.Declare(identity, b.NewLocal(LocalNames.Of(identity), StorageTypes.Of(new StorageType.Cell())));
        foreach (var dir in new[] { AccessDir.Sending, AccessDir.Receiving })
        {
            var path = new AccessPath([
                new LocalRootSegment(identity, new StorageType.Cell()),
                new CellTableSegment(new PositionConstant(2), 1, 8),
                new DynTableSegment(new PositionConstant(5), new StorageType.Cell()),
                CellBackingSegment.Instance]);
            Assert.Equal(PlaceRenderer.RenderPath(path, dir), printer.Print(tree.PathPlace(path, dir)));
        }
    }

    /// <summary>A fixed table that carries the §2023:13.18.38.4 GR7 bound test prints its five-argument form, with the depending item read through its profile; a dynamic table's element
    /// prints the accessor of the direction (§2023:8.5.1.9.2, §2023:8.5.1.9.3).</summary>
    [Fact]
    public void AnOccursDependingElement_AndADynamicElement_PrintAsTheTextDoes()
    {
        var depending = new DataItem { Level = 1, CobolName = "N", ClrName = "N", Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: false) };
        var (tree, b, printer, scope) = Make("T");
        using var scoped = scope;
        var dependingPlace = new MemberPlace(new AccessPath([new RootFieldSegment("N", StorageType.OfField(depending))]), depending);
        var odo = new AccessPath([
            new RootFieldSegment("T", new StorageType.Array(Long)),
            new FixedTableSegment(new PositionConstant(3), Long, new OdoReferenceCheck(dependingPlace, 1, 9))]);
        Assert.Equal(PlaceRenderer.RenderPath(odo, AccessDir.Sending), printer.Print(tree.PathPlace(odo, AccessDir.Sending)));

        var dynamic = new AccessPath([new RootFieldSegment("D", new StorageType.DynTable(Str)), new DynTableSegment(new PositionConstant(2), Str)]);
        Assert.Equal(PlaceRenderer.RenderPath(dynamic, AccessDir.Sending), printer.Print(tree.PathPlace(dynamic, AccessDir.Sending)));
        Assert.Equal(PlaceRenderer.RenderPath(dynamic, AccessDir.Receiving), printer.Print(tree.PathPlace(dynamic, AccessDir.Receiving)));
        Assert.Contains("RefSending", printer.Print(tree.PathPlace(dynamic, AccessDir.Sending)));
        Assert.Contains("RefReceiving", printer.Print(tree.PathPlace(dynamic, AccessDir.Receiving)));
    }

    /// <summary>A position that the model states with no type (a pointer displacement), a local no family declared, and a root guarded by a *-ARG-OMITTED condition refuse by name; none prints.</summary>
    [Fact]
    public void WhatTheModelDoesNotYetType_Refuses_AndNeverPrintsAsAnotherPlace()
    {
        var (tree, _, _, scope) = Make();
        using var _ = scope;
        var guard = new OmittedFormalGuard("__omit1", ActivatedElementKind.Program, "F");
        var guarded = new AccessPath([new RootFieldSegment("F", Long, guard)]);
        Assert.Contains("*-ARG-OMITTED", Assert.Throws<NotSupportedException>(() => tree.PathPlace(guarded, AccessDir.Sending)).Message);

        var pointer = new AccessPath([new RootFieldSegment("T", new StorageType.Array(Long)), new FixedTableSegment(new PositionPointerOffset("PTR"), Long)]);
        Assert.Contains("PositionPointerOffset", Assert.Throws<NotSupportedException>(() => tree.PathPlace(pointer, AccessDir.Sending)).Message);

        var undeclared = new AccessPath([new LocalRootSegment(new StatementLocal(StatementLocalRole.CorrespondingSendingAnchor, 9), Long)]);
        Assert.Contains("no family declared", Assert.Throws<NotSupportedException>(() => tree.PathPlace(undeclared, AccessDir.Sending)).Message);
    }

    /// <summary>The path of a carrier's value is a property, which is no place: asked for as one, it refuses; read and written it is the accessor.</summary>
    [Fact]
    public void ACarriersValue_IsAnAccessor_NotAPlace()
    {
        var item = new DataItem { Level = 1, CobolName = "X", ClrName = "X", Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: false) };
        var (tree, b, printer, scope) = Make();
        using var _ = scope;
        var path = new AccessPath([new RootFieldSegment("__lnk1", new StorageType.CarrierPointer(Long)), new CarrierValueSegment(Long)]);
        var place = new MemberPlace(path, item);
        Assert.Throws<NotSupportedException>(() => tree.PathPlace(path, AccessDir.Sending));
        Assert.Equal(PlaceRenderer.Read(place), printer.Print(tree.Read(place)));
        var rhs = b.Load(b.LocalAt(b.NewLocal("RHS", new PrimitiveType(Primitive.Int64))));
        Assert.Equal(PlaceRenderer.Write(place, "RHS"), CSharpStmtPrinter.OneLine(tree.Write(place, rhs), printer));
    }
}
