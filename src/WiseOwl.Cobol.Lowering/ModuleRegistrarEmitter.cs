// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
/// <summary>
/// ⛔ THE MODULE'S REGISTRATION SURFACE AND ITS RUN-UNIT ENTRY (kb/Work PB6286; DESIGN-architecture-review §8.3, its ProgramEmitter row; deep-dive
/// D2; DESIGN-external-repository §4.5, §11.2): <c>__CobolModule</c>, which registers every program unit of the module into
/// the current run unit once, and <c>Program.Main</c>, which runs the group's main program, nothing for a library. The
/// backend asks <see cref="BoundCompilation.MainUnit"/> for its output kind, so the entry and the output kind cannot disagree.
/// </summary>
internal static class ModuleRegistrarEmitter
{
    /// <summary>Declare the module registrar and the run-unit entry wrapper (<see cref="EmitModuleRegistrar"/>, then <see cref="EmitMain"/>) in the current unit. <c>Main</c>
    /// runs the first program as main and performs the §2023:14.6.11 implicit CLOSE at run-unit termination; STOP RUN unwinds to here (§2023:14.9.42.4 GR1); a
    /// main-program GOBACK already returned normally through its activation entry. Which unit is the main program is the implementor's to say (§2023:15.65.4 RV5:
    /// "The implementor shall document how a main program is identified"): here the group's first program; a library (<paramref name="mainUnit"/> null) names none,
    /// so it has no <c>Main</c>.
    /// <para>A unit with a non-numeric elementary formal is registered as text (<c>AsText</c>): that formal's landing is the MOVE's record builder, which
    /// <c>MovedRecordBuilder.MovedRecord</c> returns as C# text (<c>CallEmitter.RegisterFormal</c>; kb/Work PB6882 decision 8), and a node cannot take a producer's
    /// text (kb/Work PB6882 decision 7). Its other formals and its RETURNING item are nodes, taken into the text through <c>EmitHole.Text</c>. The run stands in
    /// <c>Register()</c> where the unit's call stands.</para></summary>
    internal static void EmitEntryWrapper(IReadOnlyList<BoundUnit> units, BoundUnit? mainUnit, CodeWriter w, bool anyFiles, ModuleNamespace ns,
        CallEmitter? call)
    {
        var b = new EmitBuilder();
        using var shell = b.Family(EmitFamily.ProgramShell);
        w.Declare(EmitModuleRegistrar(b, units, ns, call, AsText));
        if (mainUnit is not null) w.Declare(EmitMain(b, mainUnit, anyFiles));

        UnconvertedStatements AsText(BoundUnit u, Registration r)
        {
            var run = w.OpenStatements();
            string className = ProgramClassEmitter.QualifiedClassName(u);
            string factory = u.Parent is { } container
                ? $"static __o => new {className}(({ProgramClassEmitter.QualifiedClassName(container)})__o!)"
                : $"static __o => new {className}()";
            string reset = u.Data.EmitsStaticReset ? $", staticReset: {className}.__ResetStatics" : "";
            var items = r.Formals.Select(f => f.MovedText ?? EmitHole.Text(f.Node ?? CallEmitter.UnstatedFormal(b)));
            string formals = $", formals: new BoundaryItem[] {{ {string.Join(", ", items)} }}";
            string argMeta = $", formalCount: {r.FormalCount}, requiredCount: {r.RequiredCount}, argMismatchChecking: {CallEmitter.CallBool(r.Describe)}"
                + (r.Returning is null ? "" : $", returning: {EmitHole.Text(r.Returning)}") + formals;
            w.Line($"{RuntimeApi.Access.ProgramRegistryRegister}({CsLiteral(u.RegistryKey)}, {CsLiteral(u.Name)}, {(u.Parent is { } p ? CsLiteral(p.RegistryKey) : "null")}, "
                + $"{CallEmitter.CallBool(u.Initial)}, {CallEmitter.CallBool(u.Common)}, {CallEmitter.CallBool(u.Recursive)}, {factory}{reset}{argMeta}"
                + (u.IsFunction ? ", isFunction: true" : "") + (r.ExternalizedName is null ? "" : $", externalizedName: {CsLiteral(r.ExternalizedName)}") + ");");
            return run.Close();
        }
    }

    /// <summary>The registrar and the empty <c>Main</c> of a module that declares no program unit (a class-only or interface-only compilation unit, §2023:10.6).</summary>
    internal static void EmitEmptyEntry(CodeWriter w, ModuleNamespace ns)
    {
        var b = new EmitBuilder();
        using var shell = b.Family(EmitFamily.ProgramShell);
        w.Declare(EmitModuleRegistrar(b, [], ns, call: null, asText: (_, _) => throw new InvalidOperationException("a module with no program unit registers none")));
        w.Declare(EmitMain(b, mainUnit: null, anyFiles: false));
    }

    /// <summary>What a unit registered as text states beyond its identity (<see cref="RegisterUnit"/>): the count facts, the checking bit, the RETURNING item's and the
    /// formals' registered descriptions (<c>CallEmitter</c>; a moved formal's is text), and the externalized name when it differs.</summary>
    private sealed record Registration(int FormalCount, int RequiredCount, bool Describe, EmitExpr? Returning, IReadOnlyList<CallEmitter.RegisteredFormal> Formals,
        string? ExternalizedName);

    private static readonly EmitType Void = new PrimitiveType(Primitive.Void);
    private static readonly EmitType Bool = new PrimitiveType(Primitive.Boolean);
    private static readonly EmitType Int = new PrimitiveType(Primitive.Int32);
    private static readonly EmitType Str = new PrimitiveType(Primitive.String);
    private static readonly EmitType NullableItem = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.BoundaryItem]);

    /// <summary>The registrar's own type (<c>__CobolModule</c>), whose members the registrar's nodes name.</summary>
    private static readonly ModuleType Registrar = new(ModuleNamespace.RegistrarClass);

    /// <summary>The module's <c>__CobolModule</c>, the ONE public, well-known registration surface of a compiled module (deep-dive
    /// D2; DESIGN-external-repository §4.5, §11.2; the generated program classes are internal). Its one public member,
    /// <c>EnsureRegistered()</c>, is <c>ProgramRegistry.RegisterModule(registrar, runtimeVersion, callAbi, Register)</c>:
    /// it registers the module into the current run unit ONCE, refusing it when the runtime major or call ABI it was
    /// compiled against differs from the running runtime's, or when another module already registered one of its
    /// outermost names. Every route reaches a module through it — the own run unit's <c>Main</c>, a CALLing run unit's
    /// sibling-assembly probe (the implementor-defined §2023:14.9.4.4 GR3b locate step; §2023:14.6.1: a run unit contains one or
    /// more runtime modules), and a host composing a run unit — so no path registers a module twice. The private
    /// <c>Register()</c> registers every program unit, containers before containees (kb/Work PB6902: a declared static class; a unit with a formal whose
    /// landing is the MOVE's record builder is a run of statements, see <see cref="EmitEntryWrapper"/>).</summary>
    private static TypeDecl EmitModuleRegistrar(EmitBuilder b, IReadOnlyList<BoundUnit> units, ModuleNamespace ns, CallEmitter? call,
        Func<BoundUnit, Registration, UnconvertedStatements> asText)
    {
        var register = new MethodRef(Registrar, "Register", [], Void, true, 0);
        var ensure = b.Stamp(new MethodDecl("EnsureRegistered", [], Void, Nullability.Oblivious, true, Visibility.Public, b.Block(b.Do(b.Call(RuntimeRefs.ProgramRegistry.RegisterModule, null,
            b.Constant(Str, ns.RegistrarClrName), b.Constant(Str, RuntimeAbi.Version.ToString()), b.Constant(Int, RuntimeAbi.CallAbi), b.MethodGroup(register, RuntimeRefs.Types.Action)))), []));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var u in units)
        {
            if (u.IsPrototype) continue;   // a prototype has no body to register as a runtime module; the information §2023:10.6.3 GR1 requires of its compilation is its host entry (BoundCompilation.EntryUnits)
            body.Add(RegisterUnit(b, u, call, asText));
        }
        var registerDecl = b.Stamp(new MethodDecl("Register", [], Void, Nullability.Oblivious, true, Visibility.Private, b.Block(body.ToImmutable()), []));
        return b.Stamp(new TypeDecl(ModuleNamespace.RegistrarClass, TypeDeclKind.StaticClass, Visibility.Public, [], [ensure, registerDecl], []));
    }

    /// <summary>One unit's <c>ProgramRegistry.Register(…)</c>.</summary>
    private static EmitStmt RegisterUnit(EmitBuilder b, BoundUnit u, CallEmitter? call, Func<BoundUnit, Registration, UnconvertedStatements> asText)
    {
        // §2023:14.8.2.1 / §2023:14.9.4.4 GR3d (kb/Work PB133 wave C2b): EVERY unit registers its count facts and
        // its ACTIVATED-half checking bit; the required count excludes the trailing OPTIONAL run
        // (§2023:14.8.2.1's omissible tail). A unit with NO formals is the case of zero formals, not of no
        // facts: it used to register nothing, so `CALL "NOFORMALS" USING A` ran silently under enabled
        // EC-PROGRAM-ARG-MISMATCH checking where §2023:14.8.2.1 says the argument count shall equal the
        // formal count (kb/Work PB1040's sweep). The RETURNING item's fixed character length rides the
        // same registration (§2023:14.8.3.3 via GR3d), when it has one.
        int fc = u.Data.Linkage.Formals.Count;
        int rq = fc;
        while (rq > 0 && u.Data.Linkage.Formals[rq - 1].Optional) rq--;
        bool describe = u.Data.UnitChecking.ArgMismatchChecking;
        EmitExpr? retItem = u.Data.Linkage.Returning is { } ri && u.Places.Of(ri) is { } retPlace
            ? Call(call).RegisteredReturning(b, retPlace, describe ? u.ReturningDescription : null) : null;
        // Each FORMAL's registered description (kb/Work PB165), for §2023:14.8.2's argument comparison at a dynamic
        // CALL — the whole description only by a unit that checks EC-PROGRAM-ARG-MISMATCH itself (GR3d's activated
        // half) — and each NUMERIC formal's carrier and each non-numeric ELEMENTARY formal's record builder from every
        // unit, for §2023:14.2.3 GR9's second regime and GR10 at a CALL whose activating element did not know it (kb/Work
        // PB2549, PB2587). Stated only when some formal states anything. The record builder reads only the formal's own
        // description (its PicInfo carries its currency sign and decimal point), so the current unit's emitters render it for every unit.
        var formalItems = u.Data.Linkage.Formals.Select((f, i) => u.Places.Of(f.Item) is { } fp
            ? Call(call).RegisterFormal(b, fp, describe, describe ? u.FormalDescriptions[i] : null)
            : new CallEmitter.RegisteredFormal(null, null)).ToList();
        // PROGRAM-ID/FUNCTION-ID … AS literal (§2023:11.10.4 GR1 / §2023:11.5.4 GR1): the unit registers under BOTH
        // names — Name for what MODULE-NAME reports (§2023:15.65.4 RV4), the externalized one for what
        // CALL/CANCEL/ENTRY resolve (§2023:14.9.4.4 GR3b → §2023:8.3.2.2); null when they coincide.
        // A FUNCTION-ID registers with its discriminator (kb/Work PB154 — §2023:8.4.6.3's first paragraph:
        // a function-name is not a program-name, so CALL/CANCEL/SET TO ENTRY must not see it and a
        // FUNCTION reference must not see a program).
        string? extName = string.Equals(u.ExternalizedName, u.Name, StringComparison.Ordinal) ? null : u.ExternalizedName;
        string className = ProgramClassEmitter.QualifiedClassName(u);
        if (formalItems.Any(f => f.MovedText is not null))
            return asText(u, new Registration(fc, rq, describe, retItem, formalItems, extName));
        var program = (RuntimeType)RuntimeRefs.Types.ICobolProgram;
        var self = new ModuleType(className);
        // the factory: static __o => new C() for an outermost program (its parameter annotated possibly null, as the runtime's Func<ICobolProgram?, ICobolProgram> states it), static __o => new C((Outer)__o!) for a contained one (its constructor takes its container's instance)
        var o = b.Stamp(new ParameterDecl("__o", program, Nullability.Nullable, null));
        EmitExpr made = u.Parent is { } container
            ? b.New(new CtorRef(self, [new ModuleType(ProgramClassEmitter.QualifiedClassName(container))]),
                b.Convert(b.Load(b.ParamAt(0, "__o", program)), new ModuleType(ProgramClassEmitter.QualifiedClassName(container)), ConversionKind.Reference))
            : b.New(new CtorRef(self, []));
        var factory = b.Lambda(null, [o], b.Block(b.Return(b.Convert(made, program, ConversionKind.Reference))),
            new GenericInstance(RuntimeRefs.Types.Func_2, [program, program]), isStatic: true);
        // A RECURSIVE unit with static WS storage OR unit-scoped file connectors registers its
        // __ResetStatics — the runtime's §2023:14.6.2.3.2 initial-state hook (run-unit start / CANCEL /
        // INITIAL-container cascade). ⛔ THE ONE condition is DataBindResult.EmitsStaticReset, shared
        // with RecordStructEmitter's emission so the pair cannot diverge (kb/Work PB168).
        EmitExpr reset = u.Data.EmitsStaticReset
            ? b.MethodGroup(new MethodRef(self, "__ResetStatics", [], Void, true, 0), RuntimeRefs.Types.Action)
            : b.Constant(RuntimeRefs.Types.Action, null);
        return b.Do(b.Call(RuntimeRefs.ProgramRegistry.Register, null,
            b.Constant(Str, u.RegistryKey), b.Constant(Str, u.Name), b.Constant(Str, u.Parent?.RegistryKey),
            b.Constant(Bool, u.Initial), b.Constant(Bool, u.Common), b.Constant(Bool, u.Recursive), factory, reset,
            b.Constant(Int, fc), b.Constant(Int, rq), b.Constant(Bool, describe), b.Constant(Bool, u.IsFunction), b.Constant(Str, extName),
            retItem is null ? b.Constant(NullableItem, null) : b.New(new CtorRef(NullableItem, [RuntimeRefs.Types.BoundaryItem]), retItem),
            formalItems.Any(f => f.States)
                ? b.ArrayInit(RuntimeRefs.Types.BoundaryItem, [.. formalItems.Select(f => f.Node ?? CallEmitter.UnstatedFormal(b))])
                : b.Constant(new ArrayType(RuntimeRefs.Types.BoundaryItem), null)));
    }

    /// <summary>The current unit's CALL emitter, which renders each registered unit's formal and RETURNING descriptions (they
    /// read only the unit's own descriptions). A unit is registered only when a program class was emitted for it, so a
    /// registered unit with no current CALL emitter is an emitter defect, never a module to register silently.</summary>
    private static CallEmitter Call(CallEmitter? call) =>
        call ?? throw new InvalidOperationException("a program unit is registered with no unit emitter current");

    /// <summary>The run-unit entry, <c>Program.Main</c>: begin the run unit, register this module through its one registration member, and run the main program; the empty
    /// <c>Main</c> of a module with no program unit when <paramref name="mainUnit"/> is null.</summary>
    private static TypeDecl EmitMain(EmitBuilder b, BoundUnit? mainUnit, bool anyFiles)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        if (mainUnit is not null)
        {
            body.Add(b.Do(b.Call(RuntimeRefs.ProgramRegistry.Reset, null)));
            if (anyFiles) body.Add(b.Do(b.Call(RuntimeRefs.CobolFile.Init, null)));
            // The run-unit TERMINATION surface is owned by the runtime's RunModule boundary
            // (ProgramTable.RunModule): the module's OWN registration (EnsureRegistered, which the run unit may refuse,
            // PB2097 — kb/Work PB2846: it used to run before the boundary, so a version-skew refusal of the main module
            // escaped as an unhandled .NET exception), the delivery of the run unit's STOP status to the process exit code
            // (§2023:14.9.42.4 GR5: RunModule alone writes Environment.ExitCode, once, when the run unit has ended; the
            // RunUnit.ExitStatus setter is plain run-unit state and a host entry's activation writes nothing, so a second
            // process entry must call RunModule, kb/Work PB3163), the §2023:14.6.12 abnormal-termination diagnostic + nonzero exit on a fatal EC, and
            // the §2023:14.6.11 implicit CLOSE of ALL run-unit connectors. Runtime-side so each applies to the WHOLE run unit —
            // incl. a separately-compiled CALLed module whose EC/file descriptors this compilation group never
            // saw — not just this group (SSOT §18.16 keeps the wrapper scaffolding-free). The entry wrapper only
            // catches StopRun, the normal STOP RUN / main-program-GOBACK unwind boundary.
            var ensure = b.MethodGroup(new MethodRef(Registrar, "EnsureRegistered", [], Void, true, 0), RuntimeRefs.Types.Action);
            body.Add(b.Try(b.Block(b.Do(b.Call(RuntimeRefs.ProgramRegistry.RunModule, null, ensure, b.Constant(Str, mainUnit.RegistryKey)))),
                [b.Catch(RuntimeRefs.Types.StopRun, null, null, b.Block())]));
        }
        var main = b.Stamp(new MethodDecl("Main", [], Void, Nullability.Oblivious, true, Visibility.Private, b.Block(body.ToImmutable()), []));
        return b.Stamp(new TypeDecl(ModuleNamespace.MainClass, TypeDeclKind.StaticClass, Visibility.Internal, [], [main], []));
    }
}
