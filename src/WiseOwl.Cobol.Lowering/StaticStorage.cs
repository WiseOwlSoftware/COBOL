// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE STATIC STORAGE OF A UNIT WHOSE EVERY ACTIVATION HAS AN INSTANCE OF ITS OWN (a recursive program, a function; <c>DataBindResult.HasStaticStorage</c>). ISO
/// §2023:8.6.4: "For static items that are not object data, there is one copy in a run unit." The static items are therefore never .NET statics, of which there is one copy in a
/// PROCESS: they are the instance fields of one object, of the class <c>__Statics</c> nested in the unit's class, which the module's registrar creates when a run unit registers
/// the module (<see cref="ModuleRegistrarEmitter"/>). The object belongs to that run unit's program table: its <c>__New</c> is the unit's activation factory, which hands it to
/// every instance (the field <c>__statics</c>), and its <c>__Reset</c> is the initial state a CANCEL restores (§2023:14.9.5.4 GR3). So two run units of one process have two
/// objects, the first activation in a run unit finds the initial state (§2023:14.6.2.3.2 case 1), and what the items refer to is released with the run unit (§2023:14.6.11 GR3,
/// GR4 and GR6).
/// <para>Which data members are in it is <c>StorageTierSlice.IsStaticMember</c>'s answer; the registration guard of the unit's files, the attribute settings of its screen
/// records, the state of its reports and of its communication descriptions stand beside them.</para>
/// </summary>
internal static class StaticStorage
{
    private const string ActivationFactory = "__New";
    private const string InitialState = "__Reset";

    private static readonly PrimitiveType Void = new(Primitive.Void);
    private static readonly RuntimeType Program = (RuntimeType)RuntimeRefs.Types.ICobolProgram;

    /// <summary>The class of <paramref name="unit"/>'s static storage object, nested in the unit's class.</summary>
    public static ModuleType TypeOf(ModuleType unit) => new($"{unit.QualifiedName}.{MemberNames.StaticStorageClass}");

    /// <summary>The field of the unit's instance <paramref name="instance"/> that holds the unit's static storage object.</summary>
    public static EmitPlace Holder(EmitBuilder b, ModuleType unit, EmitExpr instance) =>
        b.FieldAt(instance, new FieldRef(unit, MemberNames.StaticStorageField, TypeOf(unit), false));

    /// <summary>The static item <paramref name="name"/> of the unit whose code stands in <paramref name="unit"/>, reached through the running instance.</summary>
    public static EmitPlace Member(EmitBuilder b, ModuleType unit, string name, EmitType type) =>
        b.FieldAt(b.Load(Holder(b, unit, b.Load(b.ThisAt(unit)))), new FieldRef(TypeOf(unit), name, type, false));

    /// <summary>The static item <paramref name="name"/> as the storage class's own code reaches it.</summary>
    public static EmitPlace Own(EmitBuilder b, ModuleType unit, string name, EmitType type) =>
        b.FieldAt(b.Load(b.ThisAt(TypeOf(unit))), new FieldRef(TypeOf(unit), name, type, false));

    /// <summary>The storage class of <paramref name="unit"/>: a field for each static item, the activation factory, and the return to the initial state.</summary>
    public static TypeDecl Declaration(EmitContext ctx, EmitBuilder b, BoundUnit unit, ModuleType self, DataEmitter data)
    {
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        if (unit.Data.Files.Declared.Count > 0)
            members.Add(b.Stamp(new FieldDecl(MemberNames.FilesRegisteredField, new PrimitiveType(Primitive.Boolean), Nullability.Oblivious, false, false, Visibility.Internal, [])));
        members.AddRange(data.StaticFields());
        members.AddRange(ObjectCellEmitter.StaticBackings(ctx, b, unit.Data));
        members.AddRange(ScreenSectionEmitter.StaticAttributeFields(b, unit.Data));
        members.AddRange(ReportSectionEmitter.StaticStateFields(b, unit.Data));
        members.AddRange(CommunicationEmitter.StaticFields(b, unit.Data));
        members.Add(Factory(b, unit, self));
        members.Add(data.StaticReset(self));
        return b.Stamp(new TypeDecl(MemberNames.StaticStorageClass, TypeDeclKind.SealedClass, Visibility.Internal, [], members.ToImmutable(), []));
    }

    /// <summary><c>__New</c>: the unit's instance for one activation, over this storage and, for a contained program, its container's instance.</summary>
    private static MethodDecl Factory(EmitBuilder b, BoundUnit unit, ModuleType self)
    {
        var container = b.Stamp(new ParameterDecl("__o", Program, Nullability.Nullable, null));
        var made = NewInstance(b, unit, self, b.Load(b.ParamAt(0, "__o", Program)), b.Load(b.ThisAt(TypeOf(self))));
        return b.Stamp(new MethodDecl(ActivationFactory, [container], Program, Nullability.Oblivious, false, Visibility.Internal,
            b.Block(b.Return(b.Convert(made, Program, ConversionKind.Reference))), [])) with { BlankLinesBefore = 1 };
    }

    /// <summary>⛔ THE ONE CONSTRUCTION OF AN INSTANCE OF <paramref name="unit"/>'s CLASS, as the class's constructor takes it (<c>ProgramClassEmitter</c>): the instance of the
    /// container for a contained program, then the static storage for a unit that has one.</summary>
    public static EmitExpr NewInstance(EmitBuilder b, BoundUnit unit, ModuleType self, EmitExpr container, EmitExpr? storage)
    {
        var types = ImmutableArray.CreateBuilder<EmitType>();
        var arguments = new List<EmitExpr>();
        if (unit.Parent is { } parent)
        {
            var outer = new ModuleType(ProgramClassEmitter.QualifiedClassName(parent));
            types.Add(outer);
            arguments.Add(b.Convert(container, outer, ConversionKind.Reference));
        }
        if (storage is not null)
        {
            types.Add(TypeOf(self));
            arguments.Add(storage);
        }
        return b.New(new CtorRef(self, types.ToImmutable()), [.. arguments]);
    }

    /// <summary>A new storage object of <paramref name="unit"/>'s class, every item in its initial state.</summary>
    public static EmitExpr New(EmitBuilder b, ModuleType unit) => b.New(new CtorRef(TypeOf(unit), []));

    /// <summary>The activation factory of the storage object <paramref name="storage"/>, as the delegate <paramref name="type"/>.</summary>
    public static EmitExpr FactoryOf(EmitBuilder b, ModuleType unit, EmitExpr storage, EmitType type) =>
        b.MethodGroup(new MethodRef(TypeOf(unit), ActivationFactory, [Program], Program, false, 0), type, storage);

    /// <summary>The return of the storage object <paramref name="storage"/> to the initial state, as an <c>Action</c>.</summary>
    public static EmitExpr ResetOf(EmitBuilder b, ModuleType unit, EmitExpr storage) =>
        b.MethodGroup(new MethodRef(TypeOf(unit), InitialState, [], Void, false, 0), RuntimeRefs.Types.Action, storage);

    /// <summary><c>__Reset</c>, whose statements are <paramref name="statements"/>.</summary>
    public static MethodDecl Reset(EmitBuilder b, IEnumerable<EmitStmt> statements) =>
        b.Stamp(new MethodDecl(InitialState, [], Void, Nullability.Oblivious, false, Visibility.Internal, b.Block([.. statements]), [])) with
        {
            BlankLinesBefore = 1,
            Comments = [b.Stamp(new Comment("static items → initial state (ISO §2023:14.6.2.3.2; §2023:14.9.5.4 GR3)", CommentPlacement.OwnLine))],
        };
}
