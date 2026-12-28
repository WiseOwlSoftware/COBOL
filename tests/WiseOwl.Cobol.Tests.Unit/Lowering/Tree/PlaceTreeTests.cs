// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis;
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The Carrier-to-EmitType map and the tree place builders (kb/Work PB6869; DESIGN-emit-tree.md section 4), one test per arm a compiled program does not
/// readily reach: the segment kinds only a cell-backed area or a method reaches, the guard and the unbuilt forms that refuse, and each carrier kind's type.
/// </summary>
public sealed class PlaceTreeTests
{
    private static readonly IReadOnlySet<string> None = new HashSet<string>();
    private static readonly IReadOnlyDictionary<string, string> NoProfiles = new Dictionary<string, string>();
    private static readonly StorageType Long = new StorageType.Scalar(Carrier.Int64);
    private static readonly StorageType Str = new StorageType.Scalar(Carrier.String);

    /// <summary>⛔ NO PRODUCER CAN STATE A SEGMENT'S STORAGE TYPE (kb/Work PB6869). A segment that stands for a data item is built from the item (<c>new MemberSegment(item)</c>,
    /// <c>FixedTableSegment(index, item)</c>, <c>LocalRootSegment.ForElement</c>, ...), which derives the type in one place; the few that stand for no item (a cell, a character backing,
    /// a hoisted copy of a root) have a named factory that takes no type. So every constructor or static factory that takes a <see cref="StorageType"/> is private, and a producer that tried to choose
    /// the type (the field's where the element's belongs, or another step's) does not compile. Only <see cref="TestSegments"/> reaches them, by <c>UnsafeAccessor</c>.</summary>
    [Fact]
    public void NoAccessSegmentConstructorThatTakesAStorageTypeIsReachableByAProducer()
    {
        var segments = typeof(AccessSegment).Assembly.GetTypes().Where(t => typeof(AccessSegment).IsAssignableFrom(t) && !t.IsAbstract).ToList();
        Assert.True(segments.Count >= 7, "the segment kinds were not found");
        var reachable = segments.SelectMany(t => t.GetConstructors(System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.NonPublic))
            .Where(c => !c.IsPrivate && c.GetParameters().Any(p => p.ParameterType == typeof(StorageType)))
            .Select(c => c.DeclaringType!.Name + "(" + string.Join(", ", c.GetParameters().Select(p => p.ParameterType.Name)) + ")").ToList();
        // a static factory that takes a StorageType hands the same choice to a producer as a constructor would
        reachable.AddRange(segments.SelectMany(t => t.GetMethods(System.Reflection.BindingFlags.Static | System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.DeclaredOnly))
            .Where(m => !m.IsPrivate && m.GetParameters().Any(p => p.ParameterType == typeof(StorageType)))
            .Select(m => m.DeclaringType!.Name + "." + m.Name + "(" + string.Join(", ", m.GetParameters().Select(p => p.ParameterType.Name)) + ")"));
        Assert.True(reachable.Count == 0, "a producer could choose a segment's type through: " + string.Join("; ", reachable));
    }

    /// <summary>Only the members every emitter wrote without a type argument infer it (<c>CobolTable.At</c>, the omitted-formal guards); every other generic member of the same types
    /// (<c>Fill</c>, <c>AllArgs</c>, <c>ArgConcat</c>) prints its <c>&lt;T&gt;</c>, or C# would infer another type or none (CS0411).</summary>
    [Fact]
    public void AGenericMemberOfCobolTable_ThatIsNotAnAccessor_PrintsItsTypeArgument()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var dec = new PrimitiveType(Primitive.Decimal);
        var maker = b.Load(b.LocalAt(b.NewLocal("make", new GenericInstance(RuntimeRefs.Types.Func_2, [new PrimitiveType(Primitive.Int32), dec]))));
        var fill = b.Call(new MethodInstance(RuntimeRefs.CobolTable.Fill, [dec]), null, b.Constant(new PrimitiveType(Primitive.Int32), 3), maker);
        Assert.Equal("CobolTable.Fill<decimal>(3, make)", CSharpExprPrinter.OutsideAnyType.Print(fill));
        Assert.True(CallStyle.PrintsTypeArguments(new MethodInstance(RuntimeRefs.IntrinsicArguments.AllArgs, [dec])));
        Assert.True(CallStyle.PrintsTypeArguments(new MethodInstance(RuntimeRefs.IntrinsicArguments.ArgConcat, [dec])));
        Assert.False(CallStyle.PrintsTypeArguments(new MethodInstance(RuntimeRefs.CobolTable.At_TArray_Occurrence, [dec])));
        Assert.False(CallStyle.PrintsTypeArguments(new MethodInstance(RuntimeRefs.CobolTable.At_TArray_Occurrence_Occurrence_Int32_Int32, [dec])));
    }

    /// <summary>Every carrier kind that names a type has one tree type, and the C# printer's spelling of it is the carrier's key text (<see cref="Carrier.KeyText"/>), an object reference's its class: a kind added to
    /// one table and not the other is red here.</summary>
    [Fact]
    public void EveryCarrierKind_HasOneTreeType_ThatPrintsAsItsKeyText()
    {
        var carriers = new[]
        {
            Carrier.Int64, Carrier.Int128, Carrier.UInt64, Carrier.UInt128, Carrier.Double, Carrier.Single, Carrier.Decimal, Carrier.String, Carrier.CharactersInPlace, Carrier.Pointer,
            Carrier.ProgramPointer, Carrier.FunctionPointer, Carrier.MessageTag, Carrier.Unstored, Carrier.ObjectReference(new ClrTypeName("Account")),
        };
        Assert.Equal(Enum.GetValues<CarrierKind>().Length - 1, carriers.Select(c => c.Kind).Distinct().Count());   // every kind but None
        foreach (var carrier in carriers)
        {
            // An object reference's type is its class, which the key states apart, by its externalized name.
            Assert.Equal(carrier.Kind is CarrierKind.ObjectReference ? "Account" : carrier.KeyText, CSharpTypeText.Of(CarrierTypes.Of(carrier)));
        }
        Assert.Throws<InvalidOperationException>(() => CarrierTypes.Of(default));
    }

    /// <summary>⛔ A REFERENCE TO THE STANDARD CLASS BASE IS THE RUNTIME'S TYPE, NEVER A TYPE OF THE MODULE (§2023:16.1): the module declares no BASE, so an IL emitter could not
    /// resolve a <see cref="ModuleType"/> of that name. A group's own class that shadows the name stays a module type, and so does every other class.</summary>
    [Fact]
    public void AReferenceToTheStandardClassBase_IsTheRuntimesType()
    {
        Assert.Same(RuntimeRefs.Types.CobolObject, CarrierTypes.Of(Carrier.ObjectReference(ObjectRefDescriptor.UniversalClrName)));
        Assert.Same(RuntimeRefs.Types.BASE, CarrierTypes.Of(Carrier.ObjectReference(OoStandardClasses.BaseClrName)));
        Assert.Same(RuntimeRefs.Types.__FACTORY_BASE, CarrierTypes.Of(Carrier.ObjectReference(OoStandardClasses.BaseFactoryClrName)));
        Assert.Same(RuntimeRefs.Types.IBaseInterface, CarrierTypes.OfClass(OoStandardClasses.BaseInterfaceClrName));
        Assert.Same(RuntimeRefs.Types.IBaseFactoryInterface, CarrierTypes.OfClass(OoStandardClasses.BaseFactoryInterfaceClrName));
        Assert.Equal(new ModuleType("BASE"), CarrierTypes.Of(Carrier.ObjectReference(new ClrTypeName("BASE"))));   // the group's own BASE shadows the standard one
        Assert.Throws<InvalidOperationException>(() => CarrierTypes.OfModuleClass(OoStandardClasses.BaseClrName));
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

    private static (PlaceTree Tree, EmitBuilder Builder, CSharpExprPrinter Printer, EmitBuilder.FamilyScope Scope) Make(params string[] staticRoots) =>
        MakeDeclaring(NoProfiles, staticRoots);

    /// <summary><see cref="Make"/> for a unit whose code may name the profiles <paramref name="profileOwners"/>, each mapped to the class that declares it.</summary>
    private static (PlaceTree Tree, EmitBuilder Builder, CSharpExprPrinter Printer, EmitBuilder.FamilyScope Scope) MakeDeclaring(IReadOnlyDictionary<string, string> profileOwners,
        params string[] staticRoots)
    {
        var b = new EmitBuilder();
        var scope = b.Family(EmitFamily.Move);
        return (new PlaceTree(b, new NameAllocator(NameLifetime.Unit), "P", new HashSet<string>(staticRoots).Contains, profileOwners.GetValueOrDefault, _ => null, new HashSet<string>(), null, new HashSet<string>()), b, new CSharpExprPrinter("P"), scope);
    }

    private static IndexDeclaration IndexNamed(string cell) => new("IX", new DataItem { Level = 5, CobolName = "E", ClrName = "E" }, cell);

    /// <summary>⛔ A CONTAINED PROGRAM'S GLOBAL BRIDGE IS A BY-REFERENCE PROPERTY, NEVER A FIELD (kb/Work PB6902; §2023:13.18.27.4 GR2: the storage stays the container's): a member
    /// the unit's class bridges is the variable its getter returns, so the checker sees the property the class declares, and it prints as the member's name, as a field does.</summary>
    [Fact]
    public void ABridgedMember_IsTheVariableItsGetterReturns_AndAnOwnMemberIsAField()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Set);
        var tree = new PlaceTree(b, new NameAllocator(NameLifetime.Unit), "P", None.Contains, NoProfiles.GetValueOrDefault,
            static name => name == "_IX_2" ? new CallBridge(name, new ContainerAnchor.Instance(1), CallBridgeKind.Index, null) : null, new HashSet<string>(), null, new HashSet<string>());
        var bridged = Assert.IsType<DerefPlace>(tree.IndexCellPlace(IndexNamed("_IX_2")));
        var getter = Assert.IsType<MethodRef>(Assert.IsType<Call>(bridged.ByRef).Target);
        Assert.Equal(("get__IX_2", MethodRole.Getter, false), (getter.Name, getter.Role, getter.IsStatic));
        Assert.Equal(new ByRefType(new PrimitiveType(Primitive.Int64), EmitRefKind.Ref), getter.ReturnType);
        Assert.IsType<FieldPlace>(tree.IndexCellPlace(IndexNamed("_IX_3")));
        var printer = new CSharpExprPrinter("P");
        Assert.Equal(("_IX_2", "_IX_3"), (printer.Print(bridged), printer.Print(tree.IndexCellPlace(IndexNamed("_IX_3")))));
    }

    /// <summary>⛔ A VIEW READS AND STORES ITS OWN POSITIONS THROUGH THE CELL OR THE FIELD THAT HOLDS ITS AREA (§2023:13.18.44.4 GR1): the statement names the holder
    /// and the window, never the area's whole image, in each coding a window has.</summary>
    [Theory]
    [InlineData(PicCategory.Alphanumeric, "_scell_A.Window(3, 2)", "_scell_A.StoreWindow(3, 2, \"XY\");",
        "_redef_A.Window(3, 2)", "_redef_A.StoreWindow(3, 2, \"XY\");")]
    [InlineData(PicCategory.National, "_scell_A.NationalWindow(2, 1)", "_scell_A.StoreNationalWindow(2, 1, \"XY\");",
        "_redef_A.NationalWindow(2, 1)", "_redef_A.StoreNationalWindow(2, 1, \"XY\");")]
    [InlineData(PicCategory.Boolean, "_scell_A.BitWindow(16, 3)", "_scell_A.StoreBitWindow(16, CobolBool.Store(\"XY\", 3, false));",
        "_redef_A.BitWindow(16, 3)", "_redef_A.StoreBitWindow(16, CobolBool.Store(\"XY\", 3, false));")]
    public void AViewReadsAndStoresItsWindow_ThroughWhatHoldsItsArea(PicCategory category, string cellRead, string cellStore, string fieldRead, string fieldStore)
    {
        var (tree, b, printer, scope) = Make();
        using var family = scope;
        var usage = category switch { PicCategory.National => Usage.National, PicCategory.Boolean => Usage.Bit, _ => Usage.Display };
        int length = category switch { PicCategory.National => 1, PicCategory.Boolean => 3, _ => 2 };
        var item = new DataItem { Level = 5, CobolName = "E", ClrName = "E", Pic = new PicInfo(category, usage, Length: length, Digits: 0, Scale: 0, Signed: false) };
        WindowCoding? coding = category switch
        {
            PicCategory.National => new NationalWindow(1),
            PicCategory.Boolean => new BitWindow(new PositionConstant(16), 3),
            _ => null,
        };
        var cell = new AccessPath([TestSegments.RootField("_scell_A", new StorageType.Cell())]);
        var ofCell = new RedefViewPlace(cell.Add(CellBackingSegment.Instance), new PositionConstant(2), 2, item) { Coding = coding, Cell = cell };
        var ofField = new RedefViewPlace(new AccessPath([TestSegments.RootField("_redef_A", new StorageType.Area())]), new PositionConstant(2), 2, item) { Coding = coding };
        // the positions print with the conversions of their long arithmetic, which this test does not judge
        string Plain(string text) => text.Replace("2 + 1", "3").Replace("(int)((long)(2))", "2").Replace("(int)((long)(16))", "16");
        string Stored(Place place) => Plain(CSharpStmtPrinter.OneLine(tree.Write(place, b.Constant(new PrimitiveType(Primitive.String), "XY")), printer).Flat());
        Assert.Equal((cellRead, cellStore), (Plain(printer.Print(tree.Read(ofCell))), Stored(ofCell)));
        Assert.Equal((fieldRead, fieldStore), (Plain(printer.Print(tree.Read(ofField))), Stored(ofField)));
    }

    /// <summary>A reference-modified slice of an alphanumeric item reads as <c>CobolString.RefMod</c> of the item's characters at the leftmost position and length its
    /// modifier evaluates (§2023:8.4.3.3.4 GR5b, GR5c), an omitted length the runtime's "to the end" sentinel, and the REF-MOD-ZERO-LENGTH directive passed as written; a
    /// store into one splices the characters into the item (<c>CobolString.SpliceInto</c>): a boolean slice converts them to boolean positions and
    /// pads with boolean zero (§2023:14.6.8.6), and a fill repeats its seed over the slice (§2023:8.3.3.6.4 GR2).</summary>
    [Fact]
    public void ASliceReadsAsRefModOfItsItem_AndAStoreIntoOneIsTheTextsSplice()
    {
        var (tree, b, printer, scope) = Make();
        using var family = scope;
        var item = new DataItem { Level = 1, CobolName = "A", ClrName = "A", Pic = new PicInfo(PicCategory.Alphanumeric, Usage.Display, Length: 8, Digits: 0, Scale: 0, Signed: false) };
        var inner = new MemberPlace(new AccessPath([TestSegments.RootField("A", StorageType.Characters)]), item);
        var fixedSlice = new RefModPlace(inner, new PositionConstant(2), new PositionConstant(3));
        var toTheEnd = new RefModPlace(inner, new PositionConstant(5), null) { AllowZeroLength = true };
        Assert.Equal("CobolString.RefMod(A, (Occurrence)((long)(2)), (Occurrence)((long)(3)))", printer.Print(tree.Read(fixedSlice)));
        Assert.Equal($"CobolString.RefMod(A, (Occurrence)((long)(5)), (Occurrence)((long)({CobolString.OmittedRefModLength})), true)", printer.Print(tree.Read(toTheEnd)));
        var stringType = new PrimitiveType(Primitive.String);
        Assert.Equal("A = CobolString.SpliceInto(A, (Occurrence)((long)(2)), (Occurrence)((long)(3)), \"XYZ\");", CSharpStmtPrinter.OneLine(tree.Write(fixedSlice, b.Constant(stringType, "XYZ")), printer).Flat());
        Assert.Equal($"A = CobolString.SpliceInto(A, (Occurrence)((long)(5)), (Occurrence)((long)({CobolString.OmittedRefModLength})), \"XYZ\", ' ', true);", CSharpStmtPrinter.OneLine(tree.Write(toTheEnd, b.Constant(stringType, "XYZ")), printer).Flat());
        Assert.Equal("A = CobolString.SpliceInto(A, (Occurrence)((long)(2)), (Occurrence)((long)(3)), \"*\", ' ', false, true);", CSharpStmtPrinter.OneLine(tree.WriteFill(fixedSlice, b.Constant(stringType, "*")), printer).Flat());
        var flags = new DataItem { Level = 1, CobolName = "B", ClrName = "B", Pic = new PicInfo(PicCategory.Boolean, Usage.Display, Length: 8, Digits: 0, Scale: 0, Signed: false) };
        var booleanSlice = new RefModPlace(new MemberPlace(new AccessPath([TestSegments.RootField("B", StorageType.Characters)]), flags), new PositionConstant(2), new PositionConstant(3));
        Assert.Equal("B = CobolString.SpliceInto(B, (Occurrence)((long)(2)), (Occurrence)((long)(3)), CobolBool.FromCharacters(\"101\"), '0');", CSharpStmtPrinter.OneLine(tree.Write(booleanSlice, b.Constant(stringType, "101")), printer).Flat());
    }

    /// <summary>A profile is a static field of the class that declares it (kb/Work PB6872): the unit's own class, or for a GLOBAL item of a containing program
    /// (§2023:13.18.27.4 GR2) the container's, which the text reaches by C#'s lookup through the enclosing class and the tree names by its declaring type; a profile no class of
    /// the chain declares is refused by name and the caller keeps its text.</summary>
    [Fact]
    public void AProfileIsTheFieldOfItsDeclaringClass_AndAnUndeclaredOneIsRefused()
    {
        var item = new DataItem { Level = 1, CobolName = "N", ClrName = "N", Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: false) };
        var (foreign, _, _, foreignScope) = Make();
        using (foreignScope)
        {
            Assert.False(foreign.TryProfile(item, out _));
            Assert.Throws<PlaceTree.UnbuiltPlaceException>(() => foreign.Profile(item));
        }
        var (own, _, _, ownScope) = MakeDeclaring(new Dictionary<string, string> { [item.ProfileName] = "P" });
        using (ownScope)
        {
            Assert.True(own.TryProfile(item, out var profile));
            var address = Assert.IsType<AddressOf>(profile);
            Assert.Equal(EmitRefKind.In, address.Kind);
            var field = Assert.IsType<FieldPlace>(address.Place);
            Assert.Null(field.Instance);
            Assert.Equal((item.ProfileName, "P", true), (field.Field.Name, ((ModuleType)field.Field.DeclaringType).QualifiedName, field.Field.IsStatic));
        }
        var (contained, _, _, containedScope) = MakeDeclaring(new Dictionary<string, string> { [item.ProfileName] = "Outer" });
        using (containedScope)
        {
            var address = Assert.IsType<AddressOf>(contained.Profile(item));
            var field = Assert.IsType<FieldPlace>(address.Place);
            Assert.Equal((item.ProfileName, "Outer", true), (field.Field.Name, ((ModuleType)field.Field.DeclaringType).QualifiedName, field.Field.IsStatic));
        }
    }

    /// <summary>The path of a cell-backed area's dynamic-capacity table element's backing: a method local that is the area's cell, the table component, the element's
    /// cell, then the cell's character backing. Each step is a segment kind a cell reaches and an elementary member does not.</summary>
    [Fact]
    public void ACellsTableElementBacking_PrintsTheCellAccessors()
    {
        var identity = new StatementLocal(StatementLocalRole.CorrespondingSendingAnchor, 3);
        var (tree, b, printer, scope) = Make();
        using var family = scope;
        tree.Declare(identity, b.NewLocal(LocalNames.Of(identity), StorageTypes.Of(new StorageType.Cell())));
        foreach (var dir in new[] { AccessDir.Sending, AccessDir.Receiving })
        {
            var path = new AccessPath([
                TestSegments.LocalRoot(identity, new StorageType.Cell()),
                new CellTableSegment(new PositionConstant(2), 1, 8),
                TestSegments.DynTable(new PositionConstant(5), new StorageType.Cell()),
                CellBackingSegment.Instance]);
            Assert.Equal(dir == AccessDir.Sending ? "__corr3s.DynTableAt((int)((long)(2)), 1, 8).RefSending((Occurrence)((long)(5))).Ref" : "__corr3s.DynTableAt((int)((long)(2)), 1, 8).RefReceiving((Occurrence)((long)(5))).Ref", printer.Print(tree.PathValue(path, dir)));
        }
    }

    /// <summary>A fixed table that carries the §2023:13.18.38.4 GR7 bound test prints its five-argument form, with the depending item read through its profile; a dynamic table's element
    /// prints the accessor of the direction (§2023:8.5.1.9.2, §2023:8.5.1.9.3).</summary>
    [Fact]
    public void AnOccursDependingElement_AndADynamicElement_PrintTheirAccessors()
    {
        var depending = new DataItem { Level = 1, CobolName = "N", ClrName = "N", Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: false) };
        var (tree, b, printer, scope) = MakeDeclaring(new Dictionary<string, string> { [depending.ProfileName] = "P" }, "T");
        using var scoped = scope;
        var dependingPlace = new MemberPlace(new AccessPath([TestSegments.RootField("N", StorageType.OfField(depending))]), depending);
        var odo = new AccessPath([
            TestSegments.RootField("T", new StorageType.Array(Long)),
            TestSegments.FixedTable(new PositionConstant(3), Long, new OdoReferenceCheck(dependingPlace, 1, 9))]);
        Assert.Equal("CobolTable.At(__statics.T, (Occurrence)((long)(3)), CobolPosition<PositionUse.Subscript>.Read(N, _P_0), 1, 9)", printer.Print(tree.PathPlace(odo, AccessDir.Sending)));

        var dynamic = new AccessPath([TestSegments.RootField("D", new StorageType.DynTable(Str)), TestSegments.DynTable(new PositionConstant(2), Str)]);
        Assert.Equal("D.RefSending((Occurrence)((long)(2)))", printer.Print(tree.PathPlace(dynamic, AccessDir.Sending)));
        Assert.Equal("D.RefReceiving((Occurrence)((long)(2)))", printer.Print(tree.PathPlace(dynamic, AccessDir.Receiving)));
        Assert.Contains("RefSending", printer.Print(tree.PathPlace(dynamic, AccessDir.Sending)));
        Assert.Contains("RefReceiving", printer.Print(tree.PathPlace(dynamic, AccessDir.Receiving)));
    }

    /// <summary>A root guarded by a *-ARG-OMITTED condition (§2023:14.9.4.4 GR12) is the runtime guard around the root's storage, the text's own form: a storage root through the
    /// guard's <c>ref</c> result, a carrier-resident formal's carrier passed through the guard and then read for its value, each reading the presence member its carrier's
    /// <see cref="OmittedProbe"/> names; a method formal's presence, the local its method declared for the parameter (<see cref="PlaceTree.DeclareParameters"/>), and an undeclared one refuses by name.</summary>
    [Fact]
    public void AGuardedRoot_IsTheRuntimeGuard_AndAMethodFormalsPresenceIsItsDeclaredParameter()
    {
        var (tree, b, printer, scope) = Make();
        using var family = scope;
        var guard = new OmittedFormalGuard(new OmittedProbe.Carrier("__lnk1"), ActivatedElementKind.Program, "F");
        var guarded = new AccessPath([TestSegments.RootField("F", Long, guard)]);
        Assert.Equal("OmittedFormal.Ref(ref F, __lnk1Omitted, ActivatedElementKind.Program, \"F\")", printer.Print(tree.PathPlace(guarded, AccessDir.Sending)));

        // a carrier-resident formal: the guard passes the carrier through, and the carrier's value is what is read
        var item = new DataItem { Level = 1, CobolName = "X", ClrName = "X", Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: false) };
        var carrierGuard = new OmittedFormalGuard(new OmittedProbe.Carrier("__lnk3"), ActivatedElementKind.Function, "X", PassesCarrier: true);
        var resident = new MemberPlace(new AccessPath([TestSegments.RootField("__lnk3", new StorageType.CarrierPointer(Long), carrierGuard), TestSegments.CarrierValue(Long)]), item);
        Assert.Equal("OmittedFormal.Carrier(__lnk3, __lnk3Omitted, ActivatedElementKind.Function, \"X\").Value", printer.Print(tree.Read(resident)));

        var method = new AccessPath([TestSegments.RootField("G", Long, new OmittedFormalGuard(new OmittedProbe.MethodFlag("__omitted2"), ActivatedElementKind.Method, "G"))]);
        Assert.Contains("parameter __omitted2", Assert.Throws<InvalidOperationException>(() => tree.PathPlace(method, AccessDir.Sending)).Message);
        tree.DeclareParameters([b.NewLocal("__omitted2", new PrimitiveType(Primitive.Boolean))]);
        Assert.Equal("OmittedFormal.Ref(ref G, __omitted2, ActivatedElementKind.Method, \"G\")", printer.Print(tree.PathPlace(method, AccessDir.Sending)));
    }

    /// <summary>A BASED item's data-address pointer displaces a window by <c>CobolPtr.OffsetOf</c> of the pointer's field (a <c>long</c>) and a component ordinal by <c>CobolPtr.DynBaseOf</c> (an
    /// <c>int</c>, which stays an <c>int</c> where it meets one, as C# promotes it); a pointer no BASED item of the unit's class declares, and a local no family declared, refuse by name.</summary>
    [Fact]
    public void ABasedItemsPointerDisplacesAWindow_AndAnUndeclaredPointerOrLocalRefusesByName()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Move);
        var tree = new PlaceTree(b, new NameAllocator(NameLifetime.Unit), "P", static name => name == "_sptr", NoProfiles.GetValueOrDefault, _ => null, new HashSet<string>(), null,
            new HashSet<string> { "_ptr", "_sptr" });
        var printer = new CSharpExprPrinter("P");
        Assert.Equal("CobolPtr.OffsetOf(_ptr)", printer.Print(tree.PositionOf(new PositionPointerOffset("_ptr"))));
        Assert.Equal("CobolPtr.OffsetOf(__statics._sptr)", printer.Print(tree.PositionOf(new PositionPointerOffset("_sptr"))));
        var ordinal = tree.PositionOf(new PositionBinary(new PositionConstant(2), PositionOperator.Add, new PositionPointerDynBase("_ptr")));
        Assert.Equal(new PrimitiveType(Primitive.Int32), ordinal.Type);
        Assert.Equal("2 + CobolPtr.DynBaseOf(_ptr)", printer.Print(ordinal));

        var (unbound, _, _, unboundScope) = Make();
        using var family = unboundScope;
        var pointer = new AccessPath([TestSegments.RootField("T", new StorageType.Array(Long)), TestSegments.FixedTable(new PositionPointerOffset("PTR"), Long)]);
        Assert.Contains("data-address pointer PTR", Assert.Throws<PlaceTree.UnbuiltPlaceException>(() => unbound.PathPlace(pointer, AccessDir.Sending)).Message);

        var undeclared = new AccessPath([TestSegments.LocalRoot(new StatementLocal(StatementLocalRole.CorrespondingSendingAnchor, 9), Long)]);
        Assert.Contains("no family declared", Assert.Throws<PlaceTree.UnbuiltPlaceException>(() => unbound.PathPlace(undeclared, AccessDir.Sending)).Message);
    }

    /// <summary>A table(ALL) enumeration's index vector is the parameter of the lambda being built while it is bound (ISO §2023:15.3 AR13: each element is the table's occurrence
    /// the enumeration reaches), and outside that scope it is a local no family declared, refused by name; bound again inside its scope, it refuses.</summary>
    [Fact]
    public void AnIndexVectorIsTheLambdasParameter_WhileItIsBound()
    {
        var (tree, b, printer, scope) = Make();
        using var family = scope;
        var vector = new LocalVector(new StatementLocal(StatementLocalRole.TableAllIndices, 0));
        var element = new PositionLocalElement(vector, 1);
        var parameter = b.ParamAt(0, "__all0", new ArrayType(new PrimitiveType(Primitive.Int64)));
        using (tree.Bind(vector.Local, parameter))
        {
            Assert.Equal("__all0[1]", printer.Print(tree.PositionOf(element)));
            Assert.Contains("bound again", Assert.Throws<InvalidOperationException>(() => tree.Bind(vector.Local, parameter)).Message);
        }
        Assert.Contains("no family declared", Assert.Throws<PlaceTree.UnbuiltPlaceException>(() => tree.PositionOf(element)).Message);
    }

    /// <summary>The path of a carrier's value is a property, which is no place: asked for as one, it refuses; read and written it is the accessor.</summary>
    [Fact]
    public void ACarriersValue_IsAnAccessor_NotAPlace()
    {
        var item = new DataItem { Level = 1, CobolName = "X", ClrName = "X", Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: false) };
        var (tree, b, printer, scope) = Make();
        using var family = scope;
        var path = new AccessPath([TestSegments.RootField("__lnk1", new StorageType.CarrierPointer(Long)), TestSegments.CarrierValue(Long)]);
        var place = new MemberPlace(path, item);
        Assert.Throws<PlaceTree.UnbuiltPlaceException>(() => tree.PathPlace(path, AccessDir.Sending));
        Assert.Equal("__lnk1.Value", printer.Print(tree.Read(place)));
        var rhs = b.Load(b.LocalAt(b.NewLocal("RHS", new PrimitiveType(Primitive.Int64))));
        Assert.Equal("__lnk1.Value = RHS;", CSharpStmtPrinter.OneLine(tree.Write(place, rhs), printer).Flat());
    }
}
