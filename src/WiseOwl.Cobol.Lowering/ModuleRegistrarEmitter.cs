// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// The module's registration surface and its run-unit entry:
/// <c>__CobolModule</c>, which registers every program unit of the module into
/// the current run unit once, and <c>Program.Main</c>, which runs the group's main program, nothing for a library. The
/// backend asks <see cref="BoundCompilation.MainUnit"/> for its output kind, so the entry and the output kind cannot disagree.
/// </summary>
internal static class ModuleRegistrarEmitter
{
    /// <summary>Declare the module registrar and the run-unit entry wrapper (<see cref="EmitModuleRegistrar"/>, then <see cref="EmitMain"/>), returned as declarations of the module its builder places. <c>Main</c>
    /// runs the first program as main and performs the §2023:14.6.11 implicit CLOSE at run-unit termination; STOP RUN unwinds to here (§2023:14.9.42.4 GR1); a
    /// main-program GOBACK already returned normally through its activation entry. Which unit is the main program is the implementor's to say (§2023:15.65.4 RV5:
    /// "The implementor shall document how a main program is identified"): here the group's first program; a library (<paramref name="mainUnit"/> null) names none,
    /// so it has no <c>Main</c>.
    /// </summary>
    internal static ImmutableArray<TypeDecl> EmitEntryWrapper(IReadOnlyList<BoundUnit> units, BoundUnit? mainUnit, bool anyFiles, ModuleNamespace ns, BoundaryItemNodes? items, IReadOnlyList<ModuleType> references, SignEncoding? signEncoding)
    {
        var b = new EmitBuilder();
        using var shell = b.Family(EmitFamily.ProgramShell);
        TypeDecl registrar = EmitModuleRegistrar(b, units, ns, items, references, signEncoding);
        return mainUnit is null ? [registrar] : [registrar, EmitMain(b, mainUnit, anyFiles)];
    }

    /// <summary>The registrar and the empty <c>Main</c> of a module that declares no program unit (a class-only or interface-only compilation unit, §2023:10.6), as declarations of the module.</summary>
    internal static ImmutableArray<TypeDecl> EmitEmptyEntry(ModuleNamespace ns, IReadOnlyList<ModuleType> references, SignEncoding? signEncoding)
    {
        var b = new EmitBuilder();
        using var shell = b.Family(EmitFamily.ProgramShell);
        return [EmitModuleRegistrar(b, [], ns, items: null, references, signEncoding),
            EmitMain(b, mainUnit: null, anyFiles: false)];
    }

    private static readonly EmitType Void = new PrimitiveType(Primitive.Void);
    private static readonly EmitType Bool = new PrimitiveType(Primitive.Boolean);
    private static readonly EmitType Int = new PrimitiveType(Primitive.Int32);
    private static readonly EmitType Str = new PrimitiveType(Primitive.String);
    private static readonly EmitType NullableItem = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.BoundaryItem]);

    /// <summary>The registrar's own type (<c>__CobolModule</c>), whose members the registrar's nodes name.</summary>
    private static readonly ModuleType Registrar = new(ModuleNamespace.RegistrarClass);

    /// <summary>The module's <c>__CobolModule</c>, the one public, well-known registration surface of a compiled module (the generated program classes are internal).
    /// Its one public member,
    /// <c>EnsureRegistered()</c>, is <c>ProgramTable.RegisterModule(registrar, runtimeVersion, callAbi, Register)</c>:
    /// it registers the module into the current run unit once, refusing it when the runtime version or call ABI it was
    /// compiled against does not fit the running runtime's (<see cref="RuntimeAbi.Skew"/>), or when the module stores signs by another <c>--sign-encoding</c> than the run unit's
    /// modules do (<paramref name="signEncoding"/>, <see cref="ModuleSignEncoding"/>), or when another module already registered one of its
    /// outermost names, or when a module whose types its code names was compiled so (<paramref name="references"/>, the registrar types of
    /// those modules). Every route reaches a module through it, the own run unit's <c>Main</c>, a CALLing run unit's
    /// sibling-assembly probe (the implementor-defined §2023:14.9.4.4 GR3b locate step; §2023:14.6.1: a run unit contains one or
    /// more runtime modules), and a host composing a run unit, so no path registers a module twice. The private
    /// <c>Register()</c> registers every program unit, containers before containees (a declared static class).</summary>
    private static TypeDecl EmitModuleRegistrar(EmitBuilder b, IReadOnlyList<BoundUnit> units, ModuleNamespace ns, BoundaryItemNodes? items, IReadOnlyList<ModuleType> references, SignEncoding? signEncoding)
    {
        var register = new MethodRef(Registrar, "Register", [], Void, true, 0);
        ImmutableArray<EmitExpr> module = [b.Constant(Str, ns.RegistrarClrName), b.Constant(Str, RuntimeAbi.Version.ToString()), b.Constant(Int, RuntimeAbi.CallAbi), b.MethodGroup(register, RuntimeRefs.Types.Action)];
        // each reference is a lambda, so the CLR resolves the other module when the runtime asks for it, never where this member is compiled
        EmitExpr Named() => b.ArrayInit(RuntimeRefs.Types.Action,
            [.. references.Select(r => b.Lambda(null, [], b.Block(b.Do(b.Call(new MethodRef(r, "EnsureRegistered", [], Void, true, 0), null))), RuntimeRefs.Types.Action, isStatic: true))]);
        // a module that stores a sign by its --sign-encoding states the encoding too (ModuleRepresentation); one that stores none states none
        var registration = signEncoding is { } encoding
            ? b.Call(RuntimeRefs.ProgramTable.RegisterModule_String_String_Int32_Action_ActionArray_SignEncoding, RunUnitNodes.Programs(b),
                [.. module, Named(), b.Constant(RuntimeRefs.Types.SignEncoding, (int)encoding)])
            : references.Count == 0
            ? b.Call(RuntimeRefs.ProgramTable.RegisterModule_String_String_Int32_Action, RunUnitNodes.Programs(b), module)
            : b.Call(RuntimeRefs.ProgramTable.RegisterModule_String_String_Int32_Action_ActionArray, RunUnitNodes.Programs(b), module.Add(Named()));
        var ensure = b.Stamp(new MethodDecl("EnsureRegistered", [], Void, Nullability.Oblivious, true, Visibility.Public, b.Block(b.Do(registration)), []));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        for (int i = 0; i < units.Count; i++)
        {
            var u = units[i];
            if (u.IsPrototype) continue;   // a prototype has no body to register as a runtime module; the information §2023:10.6.3 GR1 requires of its compilation is its host entry (BoundCompilation.EntryUnits)
            body.AddRange(RegisterUnit(b, u, i, items));
        }
        var registerDecl = b.Stamp(new MethodDecl("Register", [], Void, Nullability.Oblivious, true, Visibility.Private, b.Block(body.ToImmutable()), []));
        return b.Stamp(new TypeDecl(ModuleNamespace.RegistrarClass, TypeDeclKind.StaticClass, Visibility.Public, [], [ensure, registerDecl], []));
    }

    /// <summary>The registration of one unit, the module's <paramref name="ordinal"/>-th: its <c>ProgramTable.Register(…)</c>, after the creation of the static storage of a
    /// unit that has one.</summary>
    private static IEnumerable<EmitStmt> RegisterUnit(EmitBuilder b, BoundUnit u, int ordinal, BoundaryItemNodes? items)
    {
        // §2023:14.8.2.1 / §2023:14.9.4.4 GR3d: every unit registers its count facts and
        // its activated-half checking bit; the required count excludes the trailing OPTIONAL run
        // (§2023:14.8.2.1's omissible tail). A unit with no formals is the case of zero formals, not of no
        // facts: registering nothing would let `CALL "NOFORMALS" USING A` run silently under enabled
        // EC-PROGRAM-ARG-MISMATCH checking where §2023:14.8.2.1 says the argument count shall equal the
        // formal count. The RETURNING item rides the same registration, one that states nothing included: whether
        // the header has one is itself what §2023:14.8.3.1 compares.
        int fc = u.Data.Linkage.Formals.Count;
        int rq = fc;
        while (rq > 0 && u.Data.Linkage.Formals[rq - 1].Optional) rq--;
        bool describe = u.Data.UnitChecking.ArgMismatchChecking;
        EmitExpr? retItem = u.Data.Linkage.Returning is { } ri && u.Places.Of(ri) is { } retPlace
            ? Items(items).RegisteredReturning(b, retPlace, describe ? u.ReturningDescription : null) ?? BoundaryItemNodes.UnstatedItem(b) : null;
        // Each formal's registered description, for §2023:14.8.2's argument comparison at a dynamic
        // CALL, the whole description only by a unit that checks EC-PROGRAM-ARG-MISMATCH itself (GR3d's activated
        // half), and each NUMERIC formal's carrier and each non-numeric elementary formal's record builder from every
        // unit, for §2023:14.2.3 GR9's second regime and GR10 at a CALL whose activating element did not know it. Stated only when some formal states anything. The record builder reads only the formal's own
        // description (its PicInfo carries its currency sign and decimal point), so the current unit's emitters render it for every unit.
        var formalItems = u.Data.Linkage.Formals.Select((f, i) => u.Places.Of(f.Item) is { } fp
            ? Items(items).RegisterFormal(b, fp, describe, describe ? u.FormalDescriptions[i] : null)
            : null).ToList();
        // PROGRAM-ID/FUNCTION-ID … AS literal (§2023:11.10.4 GR1 / §2023:11.5.4 GR1): the unit registers under both
        // names, Name for what MODULE-NAME reports (§2023:15.65.4 RV4), the externalized one for what
        // CALL/CANCEL/ENTRY resolve (§2023:14.9.4.4 GR3b → §2023:8.3.2.2); null when they coincide.
        // A FUNCTION-ID registers with its discriminator (§2023:8.4.6.3's first paragraph:
        // a function-name is not a program-name, so CALL/CANCEL/SET TO ENTRY must not see it and a
        // FUNCTION reference must not see a program).
        string? extName = string.Equals(u.ExternalizedName, u.Name, StringComparison.Ordinal) ? null : u.ExternalizedName;
        string className = ProgramClassEmitter.QualifiedClassName(u);
        var program = (RuntimeType)RuntimeRefs.Types.ICobolProgram;
        var self = new ModuleType(className);
        var factoryType = new GenericInstance(RuntimeRefs.Types.Func_2, [program, program]);
        EmitExpr factory, reset;
        if (u.Data.HasStaticStorage)
        {
            // A unit with static storage (StaticStorage; ISO §2023:8.6.4): this registration is the run unit's, so the storage created here is the run unit's one copy. Its
            // factory gives it to every activation's instance, and its reset is the runtime's §2023:14.6.2.3.2 initial-state hook (CANCEL / INITIAL-container cascade).
            var storage = b.NewLocal($"__s{ordinal}", StaticStorage.TypeOf(self));
            yield return b.LocalDecl(storage, StaticStorage.New(b, self));
            factory = StaticStorage.FactoryOf(b, self, b.Load(b.LocalAt(storage)), factoryType);
            reset = StaticStorage.ResetOf(b, self, b.Load(b.LocalAt(storage)));
        }
        else
        {
            // static __o => new C() for an outermost program (its parameter annotated possibly null, as the runtime's Func<ICobolProgram?, ICobolProgram> states it),
            // static __o => new C((Outer)__o!) for a contained one (its constructor takes its container's instance)
            var o = b.Stamp(new ParameterDecl("__o", program, Nullability.Nullable, null));
            var made = StaticStorage.NewInstance(b, u, self, b.Load(b.ParamAt(0, "__o", program)), storage: null);
            factory = b.Lambda(null, [o], b.Block(b.Return(b.Convert(made, program, ConversionKind.Reference))), factoryType, isStatic: true);
            reset = b.Constant(RuntimeRefs.Types.Action, null);
        }
        var ahead = new List<EmitStmt>();
        var registered = formalItems.Any(f => f is not null)
            ? LongArray.Of(b, RuntimeRefs.Types.BoundaryItem, [.. formalItems.Select(f => f ?? BoundaryItemNodes.UnstatedItem(b))], $"__f{ordinal}", ahead)
            : b.Constant(new ArrayType(RuntimeRefs.Types.BoundaryItem), null);
        foreach (var statement in ahead) yield return statement;
        yield return b.Do(b.Call(RuntimeRefs.ProgramTable.Register, RunUnitNodes.Programs(b),
            b.Constant(Str, u.RegistryKey), b.Constant(Str, u.Name), b.Constant(Str, u.Parent?.RegistryKey),
            b.Constant(Bool, u.Initial), b.Constant(Bool, u.Common), b.Constant(Bool, u.Recursive), factory, reset,
            b.Constant(Int, fc), b.Constant(Int, rq), b.Constant(Bool, describe), b.Constant(Bool, u.IsFunction), b.Constant(Str, extName),
            retItem is null ? b.Constant(NullableItem, null) : b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.BoundaryItem), retItem),
            registered, b.Constant(Str, u.SignatureIdentity)));
    }

    /// <summary>The current unit's <see cref="BoundaryItemNodes"/>, which renders each registered unit's formal and RETURNING descriptions (they
    /// read only the unit's own descriptions). A unit is registered only when a program class was emitted for it, so a
    /// registered unit with no current unit's emitters is an emitter defect, never a module to register silently.</summary>
    private static BoundaryItemNodes Items(BoundaryItemNodes? items) =>
        items ?? throw new InvalidOperationException("a program unit is registered with no unit emitter current");

    /// <summary>The run-unit entry, <c>Program.Main</c>: begin the run unit, register this module through its one registration member, and run the main program; the empty
    /// <c>Main</c> of a module with no program unit when <paramref name="mainUnit"/> is null.</summary>
    private static TypeDecl EmitMain(EmitBuilder b, BoundUnit? mainUnit, bool anyFiles)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        if (mainUnit is not null)
        {
            body.Add(b.Do(b.Call(RuntimeRefs.RunUnit.Begin, null)));
            if (anyFiles) body.Add(b.Do(b.Call(RuntimeRefs.CobolFile.Init, null)));
            // The run-unit termination surface is owned by the runtime's RunModule boundary
            // (ProgramTable.RunModule): the module's own registration (EnsureRegistered, which the run unit may refuse, and which
            // runs inside the boundary so a version-skew refusal of the main module
            // does not escape as an unhandled .NET exception), the delivery of the run unit's STOP status to the process exit code
            // (§2023:14.9.42.4 GR5: RunModule alone writes Environment.ExitCode, once, when the run unit has ended; the
            // RunUnit.ExitStatus setter is plain run-unit state and a host entry's activation writes nothing, so a second
            // process entry must call RunModule), the §2023:14.6.12 abnormal-termination diagnostic + nonzero exit on a fatal EC, and
            // the §2023:14.6.11 implicit CLOSE of all run-unit connectors. Runtime-side so each applies to the whole run unit
            // (incl. a separately-compiled CALLed module whose EC/file descriptors this compilation group never
            // saw) not just this group, and the wrapper stays free of scaffolding. The entry wrapper only
            // catches StopRun, the normal STOP RUN / main-program-GOBACK unwind boundary.
            var ensure = b.MethodGroup(new MethodRef(Registrar, "EnsureRegistered", [], Void, true, 0), RuntimeRefs.Types.Action);
            body.Add(b.Try(b.Block(b.Do(b.Call(RuntimeRefs.ProgramTable.RunModule, RunUnitNodes.Programs(b), ensure, b.Constant(Str, mainUnit.RegistryKey)))),
                [b.Catch(RuntimeRefs.Types.StopRun, null, null, b.Block())]));
        }
        var main = b.Stamp(new MethodDecl("Main", [], Void, Nullability.Oblivious, true, Visibility.Private, b.Block(body.ToImmutable()), []));
        return b.Stamp(new TypeDecl(ModuleNamespace.MainClass, TypeDeclKind.StaticClass, Visibility.Internal, [], [main], []));
    }
}
