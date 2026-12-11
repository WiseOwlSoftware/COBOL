// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using System.Numerics;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Families;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Backend.Cil.Lowering;

/// <summary>A data item the lowering gave storage: its field of the program class, its numeric profile's static field,
/// and whether its carrier is <see cref="Int128"/> (more than 18 digits) or <see cref="long"/>.</summary>
internal sealed record CilItem(DataItem Item, IlFieldDef Field, IlFieldDef Profile, bool Wide);

/// <summary>
/// THE PROGRAM SHELL (kb/Work PB6834): one outermost program definition as the types the runtime's activation boundary
/// expects of a compiled module, the same types with the same public names the C# back end writes
/// (DESIGN-external-repository sections 4.3 and 11.2):
/// <list type="bullet">
/// <item>the program class <c>_PRG_name</c>, an <see cref="ICobolProgram"/>: its data items as fields, its numeric
/// profiles as static fields, <c>Call</c> / <c>Activate</c> / <c>CloseFiles</c>, <c>__Activate</c> and the paragraph
/// dispatcher <c>__Dispatch</c> (ISO §2023:14.6.3: control passes from paragraph to paragraph in the order written, and
/// past the last one the program returns as by an implicit GOBACK);</item>
/// <item>the host entry, a public static class of the program's name with <c>Call()</c> and <c>Cancel()</c>, carrying the
/// unit's <c>[CobolUnit]</c> record;</item>
/// <item>the module registrar <c>__CobolModule</c> (<c>EnsureRegistered</c>, <c>Register</c>) and the assembly's
/// <c>[CobolRepository]</c> record;</item>
/// <item><c>Program.Main</c>, which begins the run unit, runs the main program and ends on STOP RUN.</item>
/// </list>
/// The repository records are the compiler's <see cref="RepositoryAttributes"/> values, encoded as they are.
/// </summary>
internal sealed class ProgramLowering
{
    private readonly IlModule _module;
    private readonly ReferenceImporter _imports;
    private readonly BoundCompilation _program;
    private readonly BoundUnit _unit;
    private readonly BackendOptions _options;
    private readonly RefusalLog _refusals;
    private readonly ModuleNamespace _namespace;
    private readonly Dictionary<DataItem, CilItem> _items = new(ReferenceEqualityComparer.Instance);

    public ProgramLowering(IlModule module, ReferenceImporter imports, BoundCompilation program, BoundUnit unit, BackendOptions options,
        RefusalLog refusals)
    {
        _module = module;
        _imports = imports;
        _program = program;
        _unit = unit;
        _options = options;
        _refusals = refusals;
        _namespace = CsNames.ModuleNamespaceOf(options.AssemblyName);
    }

    private IlType ObjectType => _imports.Type(RuntimeMembers.Types.Object);

    private static IlType Void => IlPrimitiveType.Of(IlPrimitive.Void);
    private static IlType Int32 => IlPrimitiveType.Of(IlPrimitive.Int32);
    private static IlType Boolean => IlPrimitiveType.Of(IlPrimitive.Boolean);

    /// <summary>Lower the unit into the module; a refusal is logged and the module is then not to be written.</summary>
    public void Lower()
    {
        _module.AddAssemblyAttribute(new IlAttribute(_imports.Method(RuntimeMembers.RuntimeCompatibilityAttribute.New), [],
            [new IlAttributeNamedArgument(false, nameof(System.Runtime.CompilerServices.RuntimeCompatibilityAttribute.WrapNonExceptionThrows),
                new IlAttributePrimitive(IlPrimitive.Boolean, true))]));
        _module.AddAssemblyAttribute(Attribute(RepositoryAttributes.ModuleAttribute(_namespace.RegistrarClrName,
            RepositoryAttributes.IndexOf(_program.Interfaces, _program.ClassUnits, _program.Expansions, _program.EntryUnits),
            _program.Edition, _program.PublishesSignatures)));

        IlTypeDef programClass = _module.DefineType(_namespace.ClrName, _unit.ClassName,
            TypeAttributes.NotPublic | TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit, ObjectType);
        programClass.AddInterface(_imports.Type(RuntimeMembers.Types.ICobolProgram));
        IlMethodDef constructor = LowerProgramClass(programClass);
        IlTypeDef registrar = LowerRegistrar(constructor);
        IlMethodDef ensureRegistered = registrar.Methods.Single(m => m.Name == EnsureRegisteredName);
        LowerHostEntry(ensureRegistered);
        LowerMain(ensureRegistered);
    }

    // ── The program class ───────────────────────────────────────────────────────────────────────────────────────────────

    private IlMethodDef LowerProgramClass(IlTypeDef type)
    {
        IlFieldDef asCalled = type.DefineField("__asCalled", FieldAttributes.Private, Boolean);
        LowerData(type);

        // The static constructor builds each profile; the instance constructor gives each item its initial value
        // (§2023:14.6.2.3.2: static data is placed in the initial state the first time the program is activated, and the
        // runtime makes one instance per such state).
        IlMethodDef constructor = type.DefineMethod(".ctor",
            MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.SpecialName | MethodAttributes.RTSpecialName,
            new IlMethodSignature(true, Void, []), []);
        var il = new IlBodyBuilder();
        foreach (CilItem item in _items.Values)
        {
            il.EmitArgument(IlOp.Ldarg, 0);
            EmitConstant(il, InitialValue(item.Item), item.Wide);
            il.Emit(IlOp.Stfld, item.Field);
        }
        il.EmitArgument(IlOp.Ldarg, 0);
        il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.Object.New));
        il.Emit(IlOp.Ret);
        constructor.Body = il.Build(constructor.Signature);

        if (_items.Count > 0) LowerProfiles(type);

        IlMethodDef activate = LowerActivate(type);

        // Call (§2023:14.9.4.4 GR1: the caller is the activating runtime element): the activation runs with the called flag set, and
        // the flag is cleared however the activation ends.
        MemberEntry interfaceCall = RuntimeMembers.ICobolProgram.Call;
        IlMethodDef call = type.DefineMethod(interfaceCall.Name,
            MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.NewSlot | MethodAttributes.Virtual | MethodAttributes.Final,
            _imports.Signature(interfaceCall), ["__args", "__ret"]);
        il = new IlBodyBuilder();
        il.EmitArgument(IlOp.Ldarg, 0);
        il.Emit(IlOp.Ldc_I4, 1);
        il.Emit(IlOp.Stfld, asCalled);
        IlLabel tryStart = il.MarkNewLabel();
        il.EmitArgument(IlOp.Ldarg, 0);
        il.Emit(IlOp.Call, activate);
        IlLabel end = il.DefineLabel();
        il.Branch(IlOp.Leave, end);
        IlLabel handlerStart = il.MarkNewLabel();
        il.EmitArgument(IlOp.Ldarg, 0);
        il.Emit(IlOp.Ldc_I4, 0);
        il.Emit(IlOp.Stfld, asCalled);
        il.Emit(IlOp.Endfinally);
        il.MarkLabel(end);
        il.AddFinally(tryStart, handlerStart, handlerStart, end);
        il.Emit(IlOp.Ret);
        call.Body = il.Build(call.Signature);

        // ICobolProgram.Activate, implemented explicitly as the C# back end's is: the program's own __Activate.
        MemberEntry interfaceActivate = RuntimeMembers.ICobolProgram.Activate;
        IlMethodDef explicitActivate = Explicit(type, interfaceActivate);
        il = new IlBodyBuilder();
        il.EmitArgument(IlOp.Ldarg, 0);
        il.Emit(IlOp.Call, activate);
        il.Emit(IlOp.Ret);
        explicitActivate.Body = il.Build(explicitActivate.Signature);

        // CloseFiles: a program with no file closes none.
        MemberEntry interfaceClose = RuntimeMembers.ICobolProgram.CloseFiles;
        IlMethodDef close = type.DefineMethod(interfaceClose.Name,
            MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.NewSlot | MethodAttributes.Virtual | MethodAttributes.Final,
            _imports.Signature(interfaceClose), []);
        il = new IlBodyBuilder();
        il.Emit(IlOp.Ret);
        close.Body = il.Build(close.Signature);

        // A program compiled under an edition before 2002 says so at the activation boundary, by the
        // unit's own fact, which the C# back end reads too.
        if (_unit.IsCobol85Element)
        {
            IlMethodDef isCobol85 = Explicit(type, RuntimeMembers.ICobolProgram.get_IsCobol85);
            il = new IlBodyBuilder();
            il.Emit(IlOp.Ldc_I4, 1);
            il.Emit(IlOp.Ret);
            isCobol85.Body = il.Build(isCobol85.Signature);
        }
        return constructor;
    }

    /// <summary>An explicit implementation of the interface method <paramref name="declaration"/>: a private method
    /// named by the interface and the method, bound to it by a MethodImpl.</summary>
    private IlMethodDef Explicit(IlTypeDef type, MemberEntry declaration)
    {
        IlMethodSignature signature = _imports.Signature(declaration);
        string name = declaration.Name;
        bool accessor = name.StartsWith("get_", StringComparison.Ordinal) || name.StartsWith("set_", StringComparison.Ordinal);
        IlMethodDef body = type.DefineMethod($"{declaration.Declaring.FullName}.{name}",
            MethodAttributes.Private | MethodAttributes.HideBySig | MethodAttributes.NewSlot | MethodAttributes.Virtual | MethodAttributes.Final
            | (accessor ? MethodAttributes.SpecialName : 0),
            signature, [.. declaration.Parameters.Select(p => p.Name)]);
        type.AddOverride(body, _imports.Method(declaration));
        return body;
    }

    // ── Data ───────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Give each data item of the unit a field, or refuse it. ⛔ A whitelist: an item is lowered only when it is
    /// a level 01 or 77 WORKING-STORAGE elementary item of category numeric, usage DISPLAY, with no fraction digits, held
    /// in its native integer carrier, with no clause beyond PICTURE, SIGN and a VALUE that is an integer literal.</summary>
    private void LowerData(IlTypeDef type)
    {
        DataBindResult data = _unit.Data;
        if (data.Forest.Roots.Count != data.Forest.WorkingStorageRoots.Count)
            _refusals.Refuse(EmitFamily.ParametersAndLinkage, "a data description outside the WORKING-STORAGE section");
        foreach (DataItem item in data.Forest.Roots)
        {
            if (Unlowered(item) is { } why)
            {
                _refusals.Refuse(why.Family, $"{why.Shape} ({item.CobolName ?? "FILLER"})");
                continue;
            }
            bool wide = item.Pic!.IsWide;
            IlFieldDef field = type.DefineField(item.ClrName, FieldAttributes.Private, wide ? _imports.Type(RuntimeMembers.Types.Int128) : IlPrimitiveType.Of(IlPrimitive.Int64));
            IlFieldDef profile = type.DefineField(item.ProfileName,
                FieldAttributes.Assembly | FieldAttributes.Static | FieldAttributes.InitOnly, _imports.Type(RuntimeMembers.Types.NumProfile));
            _items.Add(item, new CilItem(item, field, profile, wide));
        }
    }

    /// <summary>The family of an elementary item that is not a numeric DISPLAY integer, by its category and usage.</summary>
    private static EmitFamily NonZonedFamily(PicInfo pic) => pic switch
    {
        { IsFloat: true } => EmitFamily.FloatingData,
        { Category: PicCategory.Numeric, Usage: not Usage.Display } => EmitFamily.BinaryPackedData,
        { Category: PicCategory.NumericEdited } => EmitFamily.EditedData,
        { Category: PicCategory.National or PicCategory.Boolean } => EmitFamily.NationalAndBooleanData,
        { Category: PicCategory.Pointer or PicCategory.ProgramPointer or PicCategory.FunctionPointer } => EmitFamily.PointersAndAllocation,
        { Category: PicCategory.ObjectReference } => EmitFamily.ObjectOrientedStatements,
        { Category: PicCategory.MessageTag } => EmitFamily.MessagingAndTransactions,
        _ => EmitFamily.AlphanumericData,
    };

    private static (EmitFamily Family, string Shape)? Unlowered(DataItem item)
    {
        if (item.Pic is not { } pic || item.HasSubordinates)
            return (EmitFamily.GroupRecords, "a group item");
        if (pic is not { Category: PicCategory.Numeric, Usage: Usage.Display, IsFloat: false })
            return (NonZonedFamily(pic), "an elementary item that is not numeric with usage DISPLAY");
        if (pic.Scale != 0) return (EmitFamily.ZonedIntegerData, "a numeric item with a fraction or a scaling position");
        if (item.Storage is not StorageForm.NativeInt || item.StoreAsImage)
            return (EmitFamily.ZonedIntegerData, "a numeric item held as its character image");
        if (item.Level is not (1 or 77) || item.Section is not EntrySection.WorkingStorage || item.Parent is not null)
            return (EmitFamily.GroupRecords, "an item that is not a level 01 or 77 WORKING-STORAGE entry");
        if (item.IsTable || item.Occurs is not null || item.OccursSpec is not null || item.Indexes.Count > 0 || item.IndexNames.Count > 0
            || item.TableValues is not null || item.TableValuePlan is not null || item.ContainsTableValue)
            return (EmitFamily.Tables, "a table");
        if (item.RedefinesTarget is not null || item.RedefinesTargetName is not null || item.Class is not null || !item.IsCanonical
            || item.Renames is not null || item.Renames66.Count > 0)
            return (EmitFamily.GroupRecords, "an item that redefines, is redefined or is renamed");
        if (item.Own88s.Count > 0) return (EmitFamily.ConditionNames, "an item with condition-names");
        if (item.HasExternalClause || item.HasGlobalClause || item.ExternalizedAs is not null || item.ExternalFromType || item.IsBased
            || item.IsConstantRecord || item.Property is not null || item.IsAnyLength || item.IsDynamicLength || item.DynStructure is not null)
            return (EmitFamily.ExternalAndGlobalData, "an EXTERNAL, GLOBAL, BASED, CONSTANT RECORD, PROPERTY, ANY LENGTH or DYNAMIC LENGTH item");
        if (item.IsTypedef || item.TypeName is not null || item.TypeRefName is not null || item.WrittenTypeName is not null
            || item.TypeDeclaration is not null || item.SameAs is not null || item.SameAsSubscripts.Count > 0
            || item.StrongType || item.ClonedFrom is not null || item.ValueCopiedFrom is not null || item.ReferencedByTypeClause)
            return (EmitFamily.GroupRecords, "a TYPEDEF, TYPE or SAME AS item");
        if (item.BlankWhenZero || item.Justified || item.Synchronized is not null || item.IsAligned || item.AlignedAsLevelOne
            || item.SelectWhen is not null || item.GroupUsage != default)
            return (EmitFamily.ZonedIntegerData, "a BLANK WHEN ZERO, JUSTIFIED, SYNCHRONIZED, ALIGNED or SELECT WHEN item");
        if (item.OmittedGuard is not null || item.ResidentCarrier is not null || item.ActivationLocal is not null || item.IsCompilerTemp
            || item.IsImported || item.RecordOfFile is not null || item.HoldsApproximation || item.Pending != default
            || item.FunctionValueSeparator is not null || item.FunctionDeviceDigits is not null)
            return (EmitFamily.ZonedIntegerData, "an item the compiler synthesized or carries for another unit");
        if (item.RawValue is { } value && !IntegerLiteral(value, out _))
            return (EmitFamily.ZonedIntegerData, "a VALUE that is not an integer literal");
        return null;
    }

    /// <summary>Whether <paramref name="text"/> is an integer numeric literal as written (an optional sign and digits),
    /// and its value.</summary>
    internal static bool IntegerLiteral(string text, out BigInteger value)
    {
        value = default;
        ReadOnlySpan<char> digits = text.AsSpan();
        if (digits.Length > 0 && digits[0] is '+' or '-') digits = digits[1..];
        if (digits.Length is 0 or > 38) return false;
        foreach (char c in digits)
            if (c is < '0' or > '9') return false;
        value = BigInteger.Parse(text, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture);
        return true;
    }

    /// <summary>The value the item starts at: its VALUE, or zero with none. <see cref="Unlowered"/> admits only an integer
    /// literal, so any other VALUE here is an admission the lowering did not make, and it throws rather than store zero.</summary>
    private static BigInteger InitialValue(DataItem item) =>
        item.RawValue is not { } raw ? BigInteger.Zero
        : IntegerLiteral(raw, out BigInteger value) ? value
        : throw new IlModelException($"{item.CobolName}: the VALUE {raw} was admitted but is not an integer literal");

    /// <summary>Push the integer <paramref name="value"/> as an <see cref="Int128"/> (<paramref name="wide"/>) or a
    /// <see cref="long"/>.</summary>
    internal void EmitConstant(IlBodyBuilder il, BigInteger value, bool wide)
    {
        if (!wide)
        {
            il.Emit(IlOp.Ldc_I8, (long)value);
            return;
        }
        if (value >= long.MinValue && value <= long.MaxValue)
        {
            il.Emit(IlOp.Ldc_I8, (long)value);
            il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.Int128.op_Implicit_Int64));
            return;
        }
        var number = (Int128)value;
        il.Emit(IlOp.Ldc_I8, unchecked((long)(ulong)(number >> 64)));
        il.Emit(IlOp.Ldc_I8, unchecked((long)(ulong)number));
        il.Emit(IlOp.Newobj, _imports.Method(RuntimeMembers.Int128.New));
    }

    /// <summary>The static constructor: each item's <see cref="NumProfile"/>, the facts of its PICTURE and USAGE the
    /// runtime's numeric store reads (the values <c>NumProfileTree.Of</c> states for the C# back end).</summary>
    private void LowerProfiles(IlTypeDef type)
    {
        IlMethodDef initializer = type.DefineMethod(".cctor",
            MethodAttributes.Private | MethodAttributes.Static | MethodAttributes.HideBySig | MethodAttributes.SpecialName | MethodAttributes.RTSpecialName,
            new IlMethodSignature(false, Void, []), []);
        var il = new IlBodyBuilder();
        IlType profileType = _imports.Type(RuntimeMembers.Types.NumProfile);
        IlLocal scratch = il.DeclareLocal(profileType);
        foreach (CilItem item in _items.Values)
        {
            PicInfo pic = item.Item.Pic!;
            il.Emit(IlOp.Ldloca, scratch);
            il.Emit(IlOp.Initobj, profileType);
            // The members and values are the compiler's one statement of the profile (PicInfo.ProfileValues), which the
            // C# back end spells as an initializer; an enum is passed as its underlying int32, a bool as 0 or 1.
            foreach ((string member, object value) in pic.ProfileValues(_program.SignEncoding))
                Set(member, value switch
                {
                    bool flag => flag ? 1 : 0,
                    int number => number,
                    Enum constant when Enum.GetUnderlyingType(constant.GetType()) == typeof(int) => Convert.ToInt32(constant, CultureInfo.InvariantCulture),
                    _ => throw new IlModelException($"NumProfile.{member}: a {value.GetType().Name} value has no push stated here"),
                });
            il.Emit(IlOp.Ldloc, scratch);
            il.Emit(IlOp.Stsfld, item.Profile);
        }
        il.Emit(IlOp.Ret);
        initializer.Body = il.Build(initializer.Signature);

        void Set(string property, int value)
        {
            il.Emit(IlOp.Ldloca, scratch);
            il.Emit(IlOp.Ldc_I4, value);
            il.Emit(IlOp.Call, _imports.Method(CatalogIndex.Member(RuntimeMembers.Types.NumProfile, "set_" + property)));
        }
    }

    // ── Activation and the paragraph dispatcher ─────────────────────────────────────────────────────────────────────────

    private IlMethodDef LowerActivate(IlTypeDef type)
    {
        IlMethodDef activate = type.DefineMethod("__Activate", MethodAttributes.Public | MethodAttributes.HideBySig,
            new IlMethodSignature(true, Void, []), []);
        BoundProgram bound = _unit.Bound;
        var il = new IlBodyBuilder();
        if (bound.Paragraphs.Count > 0)
        {
            IlMethodDef dispatch = LowerDispatch(type, bound);
            // GOBACK (an implicit one too, §2023:14.6.3) returns to the activator here.
            IlLabel tryStart = il.MarkNewLabel();
            il.EmitArgument(IlOp.Ldarg, 0);
            il.Emit(IlOp.Ldc_I4, bound.EntryPc);
            il.Emit(IlOp.Ldc_I4, bound.Paragraphs.Count - 1);
            il.Emit(IlOp.Ldc_I4, 1);
            il.Emit(IlOp.Call, dispatch);
            il.Emit(IlOp.Pop);
            IlLabel end = il.DefineLabel();
            il.Branch(IlOp.Leave, end);
            IlLabel handlerStart = il.MarkNewLabel();
            il.Emit(IlOp.Pop);
            il.Branch(IlOp.Leave, end);
            il.MarkLabel(end);
            il.AddCatch(tryStart, handlerStart, handlerStart, end, _imports.Type(RuntimeMembers.Types.ProgramReturn));
        }
        il.Emit(IlOp.Ret);
        activate.Body = il.Build(activate.Signature);
        return activate;
    }

    /// <summary><c>int __Dispatch(int startPc, int exitPc, bool direct)</c>: run the paragraphs from <c>startPc</c>, each
    /// falling through to the next (§2023:14.6.3), until the paragraph <c>exitPc</c> completes (the value returned is the
    /// next paragraph's number) or control passes the last paragraph, which is the implicit GOBACK: a direct activation
    /// returns <see cref="ElementReturn.Returned"/>, any other throws <see cref="ProgramReturn"/> to the activator.</summary>
    private IlMethodDef LowerDispatch(IlTypeDef type, BoundProgram bound)
    {
        const int StartPc = 1, ExitPc = 2, Direct = 3;
        int count = bound.Paragraphs.Count;
        IlMethodDef dispatch = type.DefineMethod("__Dispatch", MethodAttributes.Private | MethodAttributes.HideBySig,
            new IlMethodSignature(true, Int32, [Int32, Int32, Boolean]), ["__startPc", "__exitPc", "__direct"]);
        var il = new IlBodyBuilder();
        IlDocument? document = bound.Paragraphs.SelectMany(p => p.Statements).Select(s => s.Span).FirstOrDefault(s => s is not null) is { } first
            ? _module.Document(SourceDocuments.NameOf(first.File, _options.DocumentRoot)) : null;
        var statements = new StatementLowering(this, _module, _imports, _unit, _options, _refusals, il, Direct);
        void Hidden() { if (document is not null) il.MarkHiddenSequencePoint(document); }

        IlLocal pc = il.DeclareLocal(Int32, "__pc");
        IlLocal atExit = il.DeclareLocal(Boolean, "__atExit");
        IlLabel loopTest = il.DefineLabel(), loopBody = il.DefineLabel(), afterSwitch = il.DefineLabel();
        Hidden();
        il.EmitArgument(IlOp.Ldarg, StartPc);
        il.Emit(IlOp.Stloc, pc);
        il.Branch(IlOp.Br, loopTest);

        il.MarkLabel(loopBody);
        il.Emit(IlOp.Ldloc, pc);
        il.EmitArgument(IlOp.Ldarg, ExitPc);
        il.Emit(IlOp.Ceq);
        il.Emit(IlOp.Stloc, atExit);   // read before the paragraph changes the program counter
        ImmutableArray<IlLabel> cases = [.. Enumerable.Range(0, count).Select(_ => il.DefineLabel())];
        il.Emit(IlOp.Ldloc, pc);
        il.Switch(cases);
        il.Branch(IlOp.Br, afterSwitch);   // unreachable: the loop admits only a paragraph's number
        for (int i = 0; i < count; i++)
        {
            il.MarkLabel(cases[i]);
            bool transfers = false;
            foreach (BoundStatement statement in bound.Paragraphs[i].Statements) transfers = statements.Lower(statement);
            if (transfers) continue;
            Hidden();
            il.Emit(IlOp.Ldc_I4, i + 1);
            il.Emit(IlOp.Stloc, pc);
            il.Branch(IlOp.Br, afterSwitch);
        }

        il.MarkLabel(afterSwitch);
        Hidden();
        IlLabel notAtExit = il.DefineLabel();
        il.Emit(IlOp.Ldloc, atExit);
        il.Branch(IlOp.Brfalse, notAtExit);
        il.Emit(IlOp.Ldloc, pc);
        il.EmitArgument(IlOp.Ldarg, ExitPc);
        il.Emit(IlOp.Ldc_I4, 1);
        il.Emit(IlOp.Add);
        il.Branch(IlOp.Bne_Un, notAtExit);
        il.Emit(IlOp.Ldloc, pc);
        il.Emit(IlOp.Ret);
        il.MarkLabel(notAtExit);
        il.Emit(IlOp.Ldloc, pc);
        il.Emit(IlOp.Ldc_I4, count);
        il.Branch(IlOp.Bne_Un, loopTest);
        EmitReturnToActivator(il, Direct);

        il.MarkLabel(loopTest);
        il.Emit(IlOp.Ldloc, pc);
        il.Emit(IlOp.Ldc_I4, count);
        il.Branch(IlOp.Blt_Un, loopBody);
        il.Emit(IlOp.Ldloc, pc);
        il.Emit(IlOp.Ret);
        dispatch.Body = il.Build(dispatch.Signature);
        return dispatch;
    }

    /// <summary>Return to the activator (§2023:14.9.18.4 GR2 and GR3; the implicit GOBACK of §2023:14.6.3): a dispatcher
    /// its activation called directly returns the sentinel, and one a PERFORM entered unwinds to the activation.</summary>
    internal void EmitReturnToActivator(IlBodyBuilder il, int directArgument)
    {
        IlLabel unwind = il.DefineLabel();
        il.EmitArgument(IlOp.Ldarg, directArgument);
        il.Branch(IlOp.Brfalse, unwind);
        il.Emit(IlOp.Ldc_I4, ElementReturn.Returned);
        il.Emit(IlOp.Ret);
        il.MarkLabel(unwind);
        il.Emit(IlOp.Newobj, _imports.Method(RuntimeMembers.ProgramReturn.New));
        il.Emit(IlOp.Throw);
    }

    /// <summary>The storage of <paramref name="place"/> when it is a whole lowered item, else null.</summary>
    internal CilItem? ItemOf(Place place) =>
        place is MemberPlace { Path.Segments: [RootFieldSegment { Guard: null } root], MemberItem: var item }
        && _items.TryGetValue(item, out CilItem? lowered) && root.MemberClrName == lowered.Field.Name
            ? lowered : null;

    // ── The registrar, the host entry and Main ──────────────────────────────────────────────────────────────────────────

    private const string EnsureRegisteredName = "EnsureRegistered";

    private IlTypeDef LowerRegistrar(IlMethodDef programConstructor)
    {
        IlTypeDef registrar = _module.DefineType(_namespace.ClrName, ModuleNamespace.RegistrarClass,
            TypeAttributes.Public | TypeAttributes.Abstract | TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit, ObjectType);

        // The factory the run unit makes an instance of the program with; its argument is the containing program's
        // instance, which an outermost program has none of.
        IlType program = _imports.Type(RuntimeMembers.Types.ICobolProgram);
        IlMethodDef factory = registrar.DefineMethod($"__New{_unit.ClassName}", MethodAttributes.Private | MethodAttributes.Static | MethodAttributes.HideBySig,
            new IlMethodSignature(false, program, [program]), ["__o"]);
        var il = new IlBodyBuilder();
        il.Emit(IlOp.Newobj, programConstructor);
        il.Emit(IlOp.Ret);
        factory.Body = il.Build(factory.Signature);

        IlMethodDef register = registrar.DefineMethod("Register", MethodAttributes.Private | MethodAttributes.Static | MethodAttributes.HideBySig,
            new IlMethodSignature(false, Void, []), []);
        il = new IlBodyBuilder();
        EmitCall(il, RuntimeMembers.ProgramRegistry.Register, new()
        {
            ["path"] = () => il.Emit(IlOp.Ldstr, _unit.RegistryKey),
            ["name"] = () => il.Emit(IlOp.Ldstr, _unit.Name),
            ["parentPath"] = () => il.Emit(IlOp.Ldnull),
            ["initial"] = () => il.Emit(IlOp.Ldc_I4, 0),
            ["common"] = () => il.Emit(IlOp.Ldc_I4, 0),
            ["recursive"] = () => il.Emit(IlOp.Ldc_I4, 0),
            ["factory"] = () =>
            {
                il.Emit(IlOp.Ldnull);
                il.Emit(IlOp.Ldftn, factory);
                il.Emit(IlOp.Newobj, _imports.Method(RuntimeMembers.Func_2.New, declaringArguments: [program, program]));
            },
            ["formalCount"] = () => il.Emit(IlOp.Ldc_I4, 0),
            ["requiredCount"] = () => il.Emit(IlOp.Ldc_I4, 0),
            ["argMismatchChecking"] = () => il.Emit(IlOp.Ldc_I4, 0),
            ["externalizedName"] = () =>
            {
                if (string.Equals(_unit.ExternalizedName, _unit.Name, StringComparison.Ordinal)) il.Emit(IlOp.Ldnull);
                else il.Emit(IlOp.Ldstr, _unit.ExternalizedName);
            },
        });
        il.Emit(IlOp.Ret);
        register.Body = il.Build(register.Signature);

        IlMethodDef ensure = registrar.DefineMethod(EnsureRegisteredName, MethodAttributes.Public | MethodAttributes.Static | MethodAttributes.HideBySig,
            new IlMethodSignature(false, Void, []), []);
        il = new IlBodyBuilder();
        il.Emit(IlOp.Ldstr, _namespace.RegistrarClrName);
        il.Emit(IlOp.Ldstr, RuntimeAbi.Version.ToString());
        il.Emit(IlOp.Ldc_I4, RuntimeAbi.CallAbi);
        il.Emit(IlOp.Ldnull);
        il.Emit(IlOp.Ldftn, register);
        il.Emit(IlOp.Newobj, _imports.Method(RuntimeMembers.Action.New));
        il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.ProgramRegistry.RegisterModule));
        il.Emit(IlOp.Ret);
        ensure.Body = il.Build(ensure.Signature);
        return registrar;
    }

    private void LowerHostEntry(IlMethodDef ensureRegistered)
    {
        // The host entry's name is allocated in the module's type scope exactly as the C# back end allocates it, so both
        // back ends publish the program under one CLR name (DESIGN-external-repository section 4.3).
        string name = CsNames.Allocate(DataItem.Sanitize(_unit.Name),
            CsNameScope.ModuleTypes([_unit.ClassName, .. ModuleNamespace.ReservedTypeNames]));
        IlTypeDef entry = _module.DefineType(_namespace.ClrName, name,
            TypeAttributes.Public | TypeAttributes.Abstract | TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit, ObjectType);
        entry.AddAttribute(Attribute(RepositoryAttributes.UnitAttribute(_unit.RepositoryKind, _unit.Name, _unit.ExternalizedName, _unit.Record)));
        if (_unit.Record is { } record)
            foreach (AttributeApplication table in RepositoryAttributes.TableAttributes(record))
                entry.AddAttribute(Attribute(table));

        // Call(): activate the program through the run unit's activation boundary, as a CALL naming it does (§2023:14.9.4.4 GR1).
        IlMethodDef call = entry.DefineMethod("Call", MethodAttributes.Public | MethodAttributes.Static | MethodAttributes.HideBySig,
            new IlMethodSignature(false, Void, []), []);
        var il = new IlBodyBuilder();
        il.Emit(IlOp.Call, ensureRegistered);
        IlMethod empty = _imports.Method(RuntimeMembers.Array.Empty, methodArguments: [_imports.Type(RuntimeMembers.Types.CobolArg)]);
        EmitCall(il, RuntimeMembers.ProgramRegistry.CallProgram, new()
        {
            ["name"] = () => il.Emit(IlOp.Ldstr, _unit.ExternalizedName),
            ["callerPath"] = () => il.Emit(IlOp.Ldnull),
            ["args"] = () => il.Emit(IlOp.Call, empty),
            ["returning"] = () => EmitDefault(il, _imports.Type(RuntimeMembers.Types.Nullable_1, _imports.Type(RuntimeMembers.Types.CobolArg))),
            ["siteArgMismatchChecking"] = () => il.Emit(IlOp.Ldc_I4, 1),
        });
        il.Emit(IlOp.Ret);
        call.Body = il.Build(call.Signature);

        // Cancel(): CANCEL the program in the current run unit (§2023:14.9.5.1).
        IlMethodDef cancel = entry.DefineMethod("Cancel", MethodAttributes.Public | MethodAttributes.Static | MethodAttributes.HideBySig,
            new IlMethodSignature(false, Void, []), []);
        il = new IlBodyBuilder();
        il.Emit(IlOp.Ldstr, _unit.ExternalizedName);
        il.Emit(IlOp.Ldnull);
        il.Emit(IlOp.Ldc_I4, 1);
        il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.ProgramRegistry.Cancel));
        il.Emit(IlOp.Ret);
        cancel.Body = il.Build(cancel.Signature);
    }

    private void LowerMain(IlMethodDef ensureRegistered)
    {
        IlTypeDef main = _module.DefineType(_namespace.ClrName, ModuleNamespace.MainClass,
            TypeAttributes.NotPublic | TypeAttributes.Abstract | TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit, ObjectType);
        IlMethodDef entry = main.DefineMethod("Main", MethodAttributes.Private | MethodAttributes.Static | MethodAttributes.HideBySig,
            new IlMethodSignature(false, Void, []), []);
        var il = new IlBodyBuilder();
        il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.ProgramRegistry.Reset));
        IlLabel tryStart = il.MarkNewLabel();
        il.Emit(IlOp.Ldnull);
        il.Emit(IlOp.Ldftn, ensureRegistered);
        il.Emit(IlOp.Newobj, _imports.Method(RuntimeMembers.Action.New));
        il.Emit(IlOp.Ldstr, _unit.RegistryKey);
        il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.ProgramRegistry.RunModule));
        IlLabel end = il.DefineLabel();
        il.Branch(IlOp.Leave, end);
        IlLabel handlerStart = il.MarkNewLabel();   // STOP RUN ends the run unit here (§2023:14.9.42.4 GR6)
        il.Emit(IlOp.Pop);
        il.Branch(IlOp.Leave, end);
        il.MarkLabel(end);
        il.AddCatch(tryStart, handlerStart, handlerStart, end, _imports.Type(RuntimeMembers.Types.StopRun));
        il.Emit(IlOp.Ret);
        entry.Body = il.Build(entry.Signature);
        _module.EntryPoint = entry;
    }

    // ── Calls with the library's own default arguments; attribute values ─────────────────────────────────────────────────

    /// <summary>Call <paramref name="method"/>: each parameter <paramref name="supplied"/> names is pushed by its action,
    /// and every other takes the default value the library declares for it, read here, so the lowering never restates
    /// one. A parameter with neither is an error of the lowering.</summary>
    private void EmitCall(IlBodyBuilder il, MemberEntry method, Dictionary<string, Action> supplied)
    {
        IlMethodSignature signature = _imports.Signature(method);
        string where = $"{method.Declaring.FullName}.{method.Name}";
        foreach (string name in supplied.Keys)
            if (!method.Parameters.Any(p => p.Name == name))
                throw new IlModelException($"{where} has no parameter {name}");
        for (int i = 0; i < method.Parameters.Length; i++)
        {
            ParameterEntry parameter = method.Parameters[i];
            IlType type = signature.Parameters[i];
            if (supplied.TryGetValue(parameter.Name, out Action? push)) push();
            else if (!parameter.HasDefault)
                throw new IlModelException($"{where}: no argument for {parameter.Name}, which has no default");
            else
                switch (parameter.Default)
                {
                    case null: EmitDefault(il, type); break;
                    case string text: il.Emit(IlOp.Ldstr, text); break;
                    case bool flag when type is IlPrimitiveType { Kind: IlPrimitive.Boolean }: il.Emit(IlOp.Ldc_I4, flag ? 1 : 0); break;
                    case int number when type is IlPrimitiveType { Kind: IlPrimitive.Int32 }: il.Emit(IlOp.Ldc_I4, number); break;
                    case var other:
                        throw new IlModelException($"{where}: the default of {parameter.Name} is a {other.GetType().Name}, which the lowering states no push for");
                }
        }
        il.Emit(IlOp.Call, _imports.Method(method));
    }

    /// <summary>Push the default value of <paramref name="type"/>: null for a reference type, the zero value for a
    /// value type (a <c>T?</c> with no value).</summary>
    private static void EmitDefault(IlBodyBuilder il, IlType type)
    {
        if (!type.IsValueType)
        {
            il.Emit(IlOp.Ldnull);
            return;
        }
        IlLocal local = il.DeclareLocal(type);
        il.Emit(IlOp.Ldloca, local);
        il.Emit(IlOp.Initobj, type);
        il.Emit(IlOp.Ldloc, local);
    }

    /// <summary>One repository attribute application (the compiler's <see cref="RepositoryAttributes"/>) as the seam's
    /// attribute: its constructor is the schema type's one public constructor, and each value keeps its type.</summary>
    private IlAttribute Attribute(AttributeApplication application)
    {
        MemberEntry constructor = CatalogIndex.Constructor(application.Type, application.Arguments.Count);
        return new IlAttribute(_imports.Method(constructor), [.. application.Arguments.Select(Value)],
            [.. application.Named.Select(n => new IlAttributeNamedArgument(false, n.Key, Value(n.Value)))]);
    }

    private IlAttributeValue Value(object value) => value switch
    {
        int number => new IlAttributePrimitive(IlPrimitive.Int32, number),
        bool flag => new IlAttributePrimitive(IlPrimitive.Boolean, flag),
        string text => new IlAttributePrimitive(IlPrimitive.String, text),
        char character => new IlAttributePrimitive(IlPrimitive.Char, character),
        Enum member => EnumValue(member.GetType(), Convert.ToInt64(member, CultureInfo.InvariantCulture)),
        Array array => new IlAttributeArray(Prototype(array.GetType().GetElementType()!), [.. array.Cast<object>().Select(Value)]),
        _ => throw new IlModelException($"a {value.GetType().Name} is no attribute argument of the repository schema"),
    };

    private IlAttributeValue Prototype(Type element) =>
        element == typeof(string) ? new IlAttributePrimitive(IlPrimitive.String, null)
        : element == typeof(char) ? new IlAttributePrimitive(IlPrimitive.Char, '\0')
        : element == typeof(bool) ? new IlAttributePrimitive(IlPrimitive.Boolean, false)
        : element.IsEnum ? EnumValue(element, 0)
        : throw new IlModelException($"{element.Name}[] is no attribute argument of the repository schema");

    private IlAttributeEnum EnumValue(Type type, long value) =>
        new(_imports.Named(CatalogIndex.Type(type)), UnderlyingOf(type), value);

    private static IlPrimitive UnderlyingOf(Type enumType) => Type.GetTypeCode(Enum.GetUnderlyingType(enumType)) switch
    {
        TypeCode.SByte => IlPrimitive.SByte,
        TypeCode.Byte => IlPrimitive.Byte,
        TypeCode.Int16 => IlPrimitive.Int16,
        TypeCode.UInt16 => IlPrimitive.UInt16,
        TypeCode.Int32 => IlPrimitive.Int32,
        TypeCode.UInt32 => IlPrimitive.UInt32,
        TypeCode.Int64 => IlPrimitive.Int64,
        TypeCode.UInt64 => IlPrimitive.UInt64,
        var code => throw new IlModelException($"{enumType.Name} has the underlying type {code}"),
    };
}
