// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.CodeGen.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.CodeGen.DataDivision;
using WiseOwl.Cobol.Compiler.CodeGen.Roslyn;
using WiseOwl.Cobol.Compiler.CodeGen.Verbs;

namespace WiseOwl.Cobol.Compiler.CodeGen;

using static WiseOwl.Cobol.Compiler.CodeGen.Emit.EmitText;
/// <summary>
/// ⛔ THE MODULE'S REGISTRATION SURFACE AND ITS RUN-UNIT ENTRY (kb/Work PB6286; DESIGN-architecture-review §8.3, its ProgramEmitter row; deep-dive
/// D2; DESIGN-external-repository §4.5, §11.2): <c>__CobolModule</c>, which registers every program unit of the module into
/// the current run unit once, and <c>Program.Main</c>, which runs the group's main program, nothing for a library. The
/// backend asks <see cref="MainUnit"/> for its output kind, so the entry and the output kind cannot disagree.
/// </summary>
internal static class ModuleRegistrarEmitter
{
    /// <summary>The C# reference to <paramref name="u"/>'s program class from the module's top-level scope — a
    /// contained program's class is nested in its container's (factory construction). The C# spelling of the nesting,
    /// so the Roslyn backend forms it from the units' class names (kb/Work PB4320; it was a model property).</summary>
    private static string ClassRef(BoundUnit u) => u.Parent is { } p ? $"{ClassRef(p)}.{u.ClassName}" : u.ClassName;

    /// <summary>Emit the module registrar + the run-unit entry wrapper (<see cref="EmitModuleRegistrar"/>, then
    /// <c>Main</c>). <c>Main</c> runs the first program as main and performs the §2023:14.6.11 implicit CLOSE at run-unit
    /// termination; STOP RUN unwinds to here (§2023:14.9.42.4 GR1); a main-program GOBACK already returned normally through its
    /// activation entry.</summary>
    internal static void EmitEntryWrapper(IReadOnlyList<BoundUnit> units, CodeWriter w, bool anyFiles, ModuleNamespace ns,
        CallEmitter? call)
    {
        EmitModuleRegistrar(units, w, ns, call);
        w.Line();
        EmitMain(units, w, anyFiles);
    }

    /// <summary>Emit <c>__CobolModule</c>, the ONE public, well-known registration surface of a compiled module (deep-dive
    /// D2; DESIGN-external-repository §4.5, §11.2; the generated program classes are internal). Its one public member,
    /// <c>EnsureRegistered()</c>, is <c>ProgramRegistry.RegisterModule(registrar, runtimeVersion, callAbi, Register)</c>:
    /// it registers the module into the current run unit ONCE, refusing it when the runtime major or call ABI it was
    /// compiled against differs from the running runtime's, or when another module already registered one of its
    /// outermost names. Every route reaches a module through it — the own run unit's <c>Main</c>, a CALLing run unit's
    /// sibling-assembly probe (the implementor-defined §2023:14.9.4.4 GR3b locate step; §2023:14.6.1: a run unit contains one or
    /// more runtime modules), and a host composing a run unit — so no path registers a module twice. The private
    /// <c>Register()</c> registers every program unit, containers before containees.</summary>
    internal static void EmitModuleRegistrar(IReadOnlyList<BoundUnit> units, CodeWriter w, ModuleNamespace ns, CallEmitter? call)
    {
        using (w.Block($"public static class {ModuleNamespace.RegistrarClass}"))
        {
            w.Line($"public static void EnsureRegistered() => {RuntimeApi.RegisterModule(ns.RegistrarClrName, "Register")};");
            w.Line();
            using (w.Block("private static void Register()"))
            foreach (var u in units)
            {
                if (u.IsPrototype) continue;   // a prototype has no body to register as a runtime module; the information §2023:10.6.3 GR1 requires of its compilation is its host entry (BoundCompilation.EntryUnits)
                string parentPath = u.Parent is { } p ? CsLiteral(p.RegistryKey) : "null";
                string factory = u.Parent is { } pp
                    ? $"static __o => new {ClassRef(u)}(({ClassRef(pp)})__o!)"
                    : $"static __o => new {ClassRef(u)}()";
                // A RECURSIVE unit with static WS storage OR unit-scoped file connectors registers its
                // __ResetStatics — the runtime's §2023:14.6.2.3.2 initial-state hook (run-unit start / CANCEL /
                // INITIAL-container cascade). ⛔ THE ONE condition is DataBindResult.EmitsStaticReset, shared
                // with RecordStructEmitter's emission so the pair cannot diverge (kb/Work PB168). The
                // optional argument is OMITTED for every other unit, keeping their lines byte-identical.
                string reset = u.Data.EmitsStaticReset ? $", {ClassRef(u)}.__ResetStatics" : "";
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
                string? retItem = u.Data.Linkage.Returning is { } ri && u.Places.Of(ri) is { } retPlace
                    ? Call(call).RegisteredReturning(retPlace, describe ? u.ReturningDescription : null) : null;
                // Each FORMAL's registered description (kb/Work PB165), for §2023:14.8.2's argument comparison at a dynamic
                // CALL — the whole description only by a unit that checks EC-PROGRAM-ARG-MISMATCH itself (GR3d's activated
                // half) — and each NUMERIC formal's carrier and each non-numeric ELEMENTARY formal's record builder from every
                // unit, for §2023:14.2.3 GR9's second regime and GR10 at a CALL whose activating element did not know it (kb/Work
                // PB2549, PB2587). Emitted only when some formal states anything, so a unit whose formals are all groups,
                // pointers or ANY LENGTH items and that does not check keeps its Register line as it was. The record builder
                // reads only the formal's own description (its PicInfo carries its currency sign and decimal point), so the
                // current unit's emitters render it for every unit.
                var formalItems = u.Data.Linkage.Formals.Select((f, i) => u.Places.Of(f.Item) is { } fp
                    ? Call(call).RegisteredFormal(fp, describe, describe ? u.FormalDescriptions[i] : null)
                    : RuntimeApi.UnstatedBoundaryItem).ToList();
                string formalsText = formalItems.Any(s => s != RuntimeApi.UnstatedBoundaryItem)
                    ? $", formals: new BoundaryItem[] {{ {string.Join(", ", formalItems)} }}" : "";
                string argMeta = $", formalCount: {fc}, requiredCount: {rq}, argMismatchChecking: {CallEmitter.CallBool(u.Data.UnitChecking.ArgMismatchChecking)}"
                    + (retItem is null ? "" : $", returning: {retItem}") + formalsText;
                string resetNamed = reset.Length > 0 && argMeta.Length > 0
                    ? reset.Replace(", ", ", staticReset: ") : reset;
                // A FUNCTION-ID registers with its discriminator (kb/Work PB154 — §2023:8.4.6.3's first paragraph:
                // a function-name is not a program-name, so CALL/CANCEL/SET TO ENTRY must not see it and a
                // FUNCTION reference must not see a program). Program lines stay byte-identical.
                string fnFlag = u.IsFunction ? ", isFunction: true" : "";
                // PROGRAM-ID/FUNCTION-ID … AS literal (§2023:11.10.4 GR1 / §2023:11.5.4 GR1): the unit registers under BOTH
                // names — Name for what MODULE-NAME reports (§2023:15.65.4 RV4), the externalized one for what
                // CALL/CANCEL/ENTRY resolve (§2023:14.9.4.4 GR3b → §2023:8.3.2.2). OMITTED when they coincide, so every
                // AS-less unit's Register line stays byte-identical (kb/Work PB303).
                string extName = string.Equals(u.ExternalizedName, u.Name, StringComparison.Ordinal)
                    ? "" : $", externalizedName: {CsLiteral(u.ExternalizedName)}";
                w.Line($"{RuntimeApi.Access.ProgramRegistryRegister}({CsLiteral(u.RegistryKey)}, {CsLiteral(u.Name)}, {parentPath}, "
                    + $"{CallEmitter.CallBool(u.Initial)}, {CallEmitter.CallBool(u.Common)}, {CallEmitter.CallBool(u.Recursive)}, {factory}{resetNamed}{argMeta}{fnFlag}{extName});");
            }
        }
    }

    /// <summary>The current unit's CALL emitter, which renders each registered unit's formal and RETURNING descriptions (they
    /// read only the unit's own descriptions). A unit is registered only when a program class was emitted for it, so a
    /// registered unit with no current CALL emitter is an emitter defect, never a module to register silently.</summary>
    private static CallEmitter Call(CallEmitter? call) =>
        call ?? throw new InvalidOperationException("a program unit is registered with no unit emitter current");

    /// <summary>⛔ THE RUN-UNIT MAIN of a compilation group: its first top-level PROGRAM definition (§2023:8.3.1), or null for a
    /// group with none — a LIBRARY (DESIGN-external-repository §7.2), which the backend builds as
    /// <c>OutputKind.DynamicallyLinkedLibrary</c> with no <c>Main</c> and no <c>runtimeconfig.json</c>, reached through its
    /// host entries (§2023:4.3) and, by a COBOL CALL, through <c>EnsureRegistered()</c> from the sibling probe. A prototype
    /// precedes every other unit (§2023:10.6.2 SR1), so units[0] may be a prototype; a PROGRAM prototype (§2023:11.10.2 Format 2,
    /// kb/Work PB894) is not a program definition and has no body (§2023:10.6.2 SR4f, so it is never the main — the same
    /// exclusion the Register loop applies. One function, read by <see cref="EmitMain"/> and by the backend's output
    /// kind, so the two cannot disagree.</summary>
    internal static BoundUnit? MainUnit(IReadOnlyList<BoundUnit> units) =>
        units.FirstOrDefault(u => u is { Parent: null, IsFunction: false, IsPrototype: false });

    /// <summary>Emit the run-unit entry, <c>Program.Main</c>: begin the run unit, register this module through its one
    /// registration member, and run the main program — nothing for a library (<see cref="MainUnit"/> null).</summary>
    private static void EmitMain(IReadOnlyList<BoundUnit> units, CodeWriter w, bool anyFiles)
    {
        if (MainUnit(units) is not { } mainUnit) return;   // a library: no Main (§2023:7.2)
        using (w.Block("internal static class Program"))
        using (w.Block("private static void Main()"))
        {
            w.Line($"{RuntimeApi.Access.ProgramRegistryReset}();");
            if (anyFiles) w.Line($"{RuntimeApi.FileInit()};");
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
            string ensure = $"{ModuleNamespace.RegistrarClass}.EnsureRegistered";
            w.Line($"try {{ {RuntimeApi.RunModule(ensure, CsLiteral(mainUnit.RegistryKey))}; }}");
            w.Line("catch (StopRun) { }");
        }
    }
}
