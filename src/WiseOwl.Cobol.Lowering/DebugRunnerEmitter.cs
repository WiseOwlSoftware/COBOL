// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.ProgramClassRefs;

/// <summary>
/// THE DEBUGGING MEMBERS OF A DEBUG-ACTIVE PROGRAM CLASS (X3.23-1985 USE FOR DEBUGGING, VCR Table 7 row 7.17; DESIGN-architecture-review §8.3 (18)): the DEBUG-ITEM register,
/// the DEBUG-SUB profiles and the trigger state as fields (<see cref="Fields"/>), the runners <c>__RunDebug</c>, <c>__DebugReady</c> and <c>__RunDebugRef</c>
/// (<see cref="Runner"/>), and <c>__RunDebug</c>'s method reference (<see cref="RunDebug"/>), which the pc dispatcher calls at each debug subject. The two field names
/// only this type and the dispatcher's activation write are its own (<see cref="DebugItemField"/>, which the place tree reads, and <see cref="DebugStartedField"/>); the names
/// the statement emitters also write stay <see cref="DispatchState"/>'s. The runners run a debugging section through <see cref="ProgramClassRefs.BoundedDispatch"/>, so this
/// type holds no reference to <see cref="DispatchEmitter"/>. Its members are built in the family scope the dispatcher opens (<see cref="DispatchEmitter.EmitDispatcher"/>).
/// </summary>
internal sealed class DebugRunnerEmitter(EmitContext ctx, ProgramClassRefs classRefs)
{
    /// <summary>The DEBUG-ITEM register of the program class (a <see cref="DebugItem"/>), which a DEBUG-ITEM member's place reads and writes (<c>PlaceTree.DebugRead</c>).</summary>
    public const string DebugItemField = "__dbgItem";

    /// <summary>The program instance has begun its first execution: START PROGRAM is the first execution only (§1985:XV.3.2.4 GR16), set by the activation.</summary>
    public const string DebugStartedField = "__dbgStarted";

    /// <summary>The X3.23-1985 DEBUG-ITEM special register and the state of its triggers (VCR Table 7 row 7.17), fields of a debug-active program class.</summary>
    public IEnumerable<EmitMember> Fields(BoundProgram bound, EmitBuilder b)
    {
        FieldDecl Declare(string name, EmitType type, EmitExpr? initializer = null, bool isStatic = false, bool isReadOnly = false) =>
            b.Stamp(new FieldDecl(name, type, Nullability.Oblivious, isStatic, isReadOnly, Visibility.Private, [], initializer));
        // DEBUG-CONTENTS is declared as wide as the widest data-name or cd-name target needs (general rule 15).
        yield return Declare(DebugItemField, RuntimeRefs.Types.DebugItem, b.New(RuntimeRefs.DebugItem.New, b.Constant(Int, bound.DebugContentsWidth)), isReadOnly: true);
        // DEBUG-SUB-1..3 are numeric items (general rule 10: PICTURE S9999 SIGN IS LEADING SEPARATE), image-carried: a numeric use
        // decodes their image through the profile of their description.
        foreach (var sub in bound.DebugSubRegisters ?? [])
            yield return Declare(sub.ProfileName, RuntimeRefs.Types.NumProfile, NumProfileTree.Of(sub.Pic!, ctx.SignEncoding), isStatic: true, isReadOnly: true);   // the profile of sub.CobolName
        // the transfer-of-control cause of the next debug trigger (default Transfer → SPACES)
        yield return Declare(DispatchState.DebugCauseField, RuntimeRefs.Types.DebugCause);
        // the paragraph (pc) the transfer that set __dbgCause was made from, -1 for none: a section subject runs only for control reaching the section from outside it (§1985:XV.3.2.4 GR3a)
        yield return Declare(DispatchState.DebugFromField, Int, b.Constant(Int, DispatchState.NoDebugSource));
        // this program instance has begun its first execution: START PROGRAM is the first execution only (§1985:XV.3.2.4 GR16)
        yield return Declare(DebugStartedField, Bool);
        // the CAUSING statement's source line — DEBUG-LINE for a non-START-PROGRAM trigger
        yield return Declare(DispatchState.DebugLineField, Int);
        // the statement last begun lies in a debugging section (recorded with __dbgLine where a debugging section monitors a USE procedure)
        yield return Declare(DispatchState.DebugRaisedInSectionField, Bool);
        // the transfer of control that set __dbgCause was written in a debugging section, which causes no debugging section (§1985:XV.3.2.4 GR1)
        yield return Declare(DispatchState.DebugInSectionField, Bool);
    }

    /// <summary>The debug trigger runner <c>__RunDebug(string __nm, int __subjLine, int __ds, int __de, int __ss = 0, int __se = -1)</c> of the program class, its section bounds
    /// optional: the one statement of its signature, which <see cref="Runner"/> declares it by and the dispatcher calls it by at each debug subject.</summary>
    public static MethodRef RunDebug(ModuleType self) =>
        new(self, "__RunDebug", [Str, Int, Int, Int, Int, Int], Void, false, 0, MethodRole.Ordinary, [new(4, "__ss", 0), new(5, "__se", -1)], false);

    /// <summary>The reference trigger runner <c>__RunDebugRef(int __line, string __nm, string __contents, int __ds, int __de, params long[] __occ)</c> of the program class: the one
    /// statement of its signature, which <see cref="Runner"/> declares it by and every data-name, file-name and cd-name trigger calls it by (<c>DebugTriggerEmitter</c>).</summary>
    public static MethodRef RunDebugRef(ModuleType self) =>
        new(self, "__RunDebugRef", [Int, Str, Str, Int, Int, new ArrayType(new PrimitiveType(Primitive.Int64))], Void, false, 0, MethodRole.Ordinary, [], true);

    /// <summary>The getter of the program class's <c>bool __DebugReady</c> property, the object-time switch a trigger reads before it evaluates its DEBUG-CONTENTS operand: the one
    /// statement of the property's name and type, which <see cref="Runner"/> declares it by and every trigger calls it by (<c>DebugTriggerEmitter</c>).</summary>
    public static MethodRef DebugReady(ModuleType self) =>
        new(self, "get_" + DebugReadyProperty, [], Bool, false, 0, MethodRole.Getter, [], false);

    private const string DebugReadyProperty = "__DebugReady";

    /// <summary>The private instance method <paramref name="method"/> of the program class, declared by its reference: each parameter of <paramref name="names"/> takes its type, its
    /// default and its <c>params</c> mark from the reference, so the declaration and every call agree by construction.</summary>
    private static MethodDecl Declare(EmitBuilder b, MethodRef method, ImmutableArray<string> names, Block body)
    {
        if (names.Length != method.ParameterTypes.Length)
            throw new InvalidOperationException($"internal: {method.Name} declares {names.Length} parameter names for {method.ParameterTypes.Length} parameters");
        var parameters = ImmutableArray.CreateBuilder<ParameterDecl>(names.Length);
        for (int i = 0; i < names.Length; i++)
        {
            var type = method.ParameterTypes[i];
            var optional = method.Defaults.SingleOrDefault(d => d.Position == i);
            if (optional is not null && optional.Name != names[i])
                throw new InvalidOperationException($"internal: {method.Name}'s parameter {i} is {names[i]}, and its reference names the default {optional.Name}");
            parameters.Add(Param(b, names[i], type, optional is null ? null : b.Constant(type, optional.Value), isParams: method.IsParams && i == names.Length - 1));
        }
        return b.Stamp(new MethodDecl(method.Name, parameters.MoveToImmutable(), method.ReturnType, Nullability.Oblivious, method.IsStatic, Visibility.Private, body, []));
    }

    /// <summary>Emit the X3.23-1985 debug trigger runner (VCR Table 7 row 7.17): space-fill DEBUG-ITEM, set
    /// DEBUG-LINE/DEBUG-NAME/DEBUG-CONTENTS for the triggering occurrence, then run the debugging declarative body
    /// over the bounded pc range. Guarded by the OBJECT-TIME switch (<c>RunUnit.DebugMode</c>, default ON — the CCVS
    /// posture) and by the causing statement's place: a statement appearing in a debugging section causes no debugging section (§1985:XV.3.2.4 GR1;
    /// <see cref="DispatchState.DebugCauseNodes"/> records it at each transfer), so a statement of a USE procedure the section PERFORMs does. Emitted ONLY for a debug-active program.</summary>
    public IEnumerable<EmitMember> Runner(EmitBuilder b, ModuleType self)
    {
        var cause = RuntimeRefs.Types.DebugCause;
        FieldPlace F(string name, EmitType type) => Field(b, self, name, type);
        EmitExpr P(int index, string name, EmitType type) => b.Load(b.ParamAt(index, name, type));
        EmitExpr DebugMode() => b.Call(RuntimeRefs.RunUnit.get_DebugMode, b.Call(RuntimeRefs.RunUnit.get_Current, null));

        // The debugging section runs over its bounded range; the trigger's state it found is restored however the section ends. The section's own PERFORMs and GO TOs
        // set the cause of the transfer they make; the cause this trigger found is the next trigger's too when one procedure-name pair shares the pc (a section and its
        // first paragraph, §1985:XV.3.2.4 GR3a), so it is restored.
        (List<EmitStmt> Saves, List<EmitStmt> Restores) Saved(params (string Field, EmitType Type, string Local, EmitExpr? Restore)[] state)
        {
            var saves = new List<EmitStmt>();
            var restores = new List<EmitStmt>();
            foreach (var (field, type, name, restore) in state)
            {
                var local = name.Length == 0 ? null : b.NewLocal(name, type);
                if (local is not null) saves.Add(b.LocalDecl(local, b.Load(F(field, type))));
                restores.Add(Set(b, F(field, type), restore ?? b.Load(b.LocalAt(local!))));
            }
            return (saves, restores);
        }

        // __RunDebug(string __nm, int __subjLine, int __ds, int __de, int __ss = 0, int __se = -1)
        var runDebug = new List<EmitStmt>
        {
            b.Commented(b.If(b.Unary(UnaryOp.Not, DebugMode()), b.Block(b.Return())), "the X3.23-1985 object-time debug switch (default ON)"),
            // ⛔ THIS GUARD IS NOT §2023:14.9.49.4 GR2's, and deliberately raises no EC-FLOW-USE. The two are EDITION-DISJOINT: USE FOR DEBUGGING is the
            // X3.23-1985 declarative ISO 2002 deleted (`use-for-debugging-removed-2002`, COBOL0902), and
            // EC-FLOW-USE is a 2002 EC-model name — at --std 85 there is no exception-name to set, and at 2002+
            // there is no debugging declarative to re-enter. GR2's guard is EmitRunUseBody's. This one is
            // §1985:XV.3.2.4 GR1's, asked of the statement that transferred control here.
            b.If(b.Load(F(DispatchState.DebugInSectionField, Bool)), b.Block(b.Return())),
            // A SECTION subject (__ss..__se, its own pcs) is executed when control reaches it from outside: a transfer made from one of its own
            // paragraphs, a loop back to its first, is not (§1985:XV.3.2.4 GR3a).
            b.If(b.Logical(LogicalOp.AndAlso,
                    b.Binary(BinaryOp.GreaterOrEqual, b.Load(F(DispatchState.DebugFromField, Int)), P(4, "__ss", Int)),
                    b.Binary(BinaryOp.LessOrEqual, b.Load(F(DispatchState.DebugFromField, Int)), P(5, "__se", Int))),
                b.Block(b.Return())),
        };
        // DEBUG-LINE: START PROGRAM has no causing statement — it is the subject's own first executable
        // statement (DB101A START-PROGRAM-TEST :257-264); every other cause is the causing (transferring)
        // statement, carried in __dbgLine by the transfer site.
        var line = b.NewLocal("__line", Int);
        runDebug.Add(b.LocalDecl(line, b.Conditional(
            b.Binary(BinaryOp.Equal, b.Load(F(DispatchState.DebugCauseField, cause)), b.Constant(cause, (int)DebugCause.StartProgram)),
            P(1, "__subjLine", Int), b.Load(F(DispatchState.DebugLineField, Int)))));
        runDebug.Add(b.Do(b.Call(RuntimeRefs.DebugItem.Populate, b.Load(F(DebugItemField, RuntimeRefs.Types.DebugItem)),
            b.Load(b.LocalAt(line)), P(0, "__nm", Str), b.Load(F(DispatchState.DebugCauseField, cause)))));
        var (saves, restores) = Saved(
            (DispatchState.DebugCauseField, cause, "__savedCause", null), (DispatchState.DebugLineField, Int, "__savedLine", null),
            (DispatchState.DebugFromField, Int, "__savedFrom", null), (DispatchState.DebugRaisedInSectionField, Bool, "__savedRaised", null),
            (DispatchState.DebugInSectionField, Bool, "", b.Constant(Bool, false)));
        runDebug.AddRange(saves);
        runDebug.Add(b.Try(b.Block(classRefs.BoundedDispatch(b, self, P(2, "__ds", Int), P(3, "__de", Int))), [], b.Block([.. restores])));
        yield return Declare(b, RunDebug(self), ["__nm", "__subjLine", "__ds", "__de", "__ss", "__se"], b.Block([.. runDebug]));

        // The data-name, ALL REFERENCES OF and cd-name triggers (docs/CONTROL_FLOW_DESIGN.md D20), named __DebugReady so a fire evaluates its
        // DEBUG-CONTENTS operand only when the section will run. The planner gives a statement of a debugging section no fire (§1985:XV.3.2.4 GR1),
        // so no run-time guard stands in for it: a statement of a USE procedure the section PERFORMs does run the section that monitors what it changes.
        yield return b.Stamp(new PropertyDecl(DebugReadyProperty, DebugReady(self).ReturnType, Nullability.Oblivious, false, Visibility.Private,
            b.Block(b.Commented(b.Return(DebugMode()), "the object-time switch"))));

        // __RunDebugRef(int __line, string __nm, string __contents, int __ds, int __de, params long[] __occ)
        var runDebugRef = RunDebugRef(self);
        var occurrences = runDebugRef.ParameterTypes[5];
        var runRef = new List<EmitStmt>
        {
            b.Do(b.Call(RuntimeRefs.DebugItem.PopulateReference, b.Load(F(DebugItemField, RuntimeRefs.Types.DebugItem)),
                P(0, "__line", Int), P(1, "__nm", Str), P(2, "__contents", Str), P(5, "__occ", occurrences))),
        };
        (saves, restores) = Saved(
            (DispatchState.DebugCauseField, cause, "__savedCause", null), (DispatchState.DebugLineField, Int, "__savedLine", null),
            (DispatchState.DebugFromField, Int, "__savedFrom", null), (DispatchState.DebugInSectionField, Bool, "__savedIn", null),
            (DispatchState.DebugRaisedInSectionField, Bool, "__savedRaised", null));
        // the restores in the text's order: the cause, the line, the source pc, the raised-in-section mark, then the in-section mark
        runRef.AddRange(saves);
        runRef.Add(b.Try(b.Block(classRefs.BoundedDispatch(b, self, P(3, "__ds", Int), P(4, "__de", Int))), [], b.Block(restores[0], restores[1], restores[2], restores[4], restores[3])));
        yield return Declare(b, runDebugRef, ["__line", "__nm", "__contents", "__ds", "__de", "__occ"], b.Block([.. runRef]));
    }
}
