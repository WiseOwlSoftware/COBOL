// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
//  The inter-program runtime (INTERPROGRAM_DESIGN D1–D5; ISO/IEC 1989:2023 §2023:14.9.4 CALL / §2023:14.9.5 CANCEL /
//  §2023:14.2 procedure-division parameter passing / §2023:8.4.6.3 program-name scope / §2023:8.6.7 EXTERNAL sharing):
//    • ManagedPointer / ManagedPointer<T> — the ONE managed-reference carrier (design D1; the typed-native
//      re-implementation of the legacy ManagedPointer — internally the typed carrier, public name kept per the
//      settled SSOT §18 #12). Serves BY REFERENCE arguments and LINKAGE formals today; USAGE POINTER / ADDRESS OF /
//      BASED / ALLOCATE reuse the same carrier (singular-pattern rule).
//    • ICobolProgram / CobolArg — the uniform opaque calling ABI (design D2): an ordered (mode, carrier, meta)
//      argument list every compiled program-class accepts, so dynamic CALL (identifier) and cross-assembly CALL
//      need no knowledge of the callee's LINKAGE.
//    • ProgramReturn — the called-program return signal (settled SSOT §18 #10; Control/Signals/).
//    • ProgramTable (instance, on RunUnit) — program-name resolution honoring §2023:8.4.6.3, the §2023:14.6.2.3 state model,
//      and CANCEL semantics; ProgramRegistry (this file) is its static emitted-surface shim.
//    • ExternalTable (instance, on RunUnit) — one storage copy per external name per run unit (§2023:8.6.7 /
//      §2023:13.18.22); NOT reset by CANCEL (§2023:14.9.5.4 GR8); ExternalStore is its static shim.
// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════

/// <summary>
/// An ACTIVATION-ATTEMPT failure of CALL / CANCEL / a user-function reference — ISO §2023:14.9.4.4 GR3b–f's "the
/// program call is not successful" set: program not found (GR3b, EC-PROGRAM-NOT-FOUND), a NULL program-pointer
/// (GR3b, EC-PROGRAM-PTR-NULL), an argument-count violation (GR3d, EC-PROGRAM-ARG-MISMATCH), an external
/// non-conformance (GR3e, the EC-EXTERNAL trio), a re-entry of an active non-RECURSIVE program (GR3f,
/// EC-PROGRAM-RECURSIVE-CALL), CANCEL of an active program (§2023:14.9.5.4 GR5, EC-PROGRAM-CANCEL-ACTIVE), or a
/// user-defined-function locate miss (§2023:8.4.3.2.4 GR6b, EC-FUNCTION-NOT-FOUND). <see cref="CarriedNames"/> is
/// the whole set. At <c>--std 85</c> there is no EC machinery — a CALL site with an ON OVERFLOW phrase converts
/// this to the overflow branch (the 85 surface); without one, the run unit terminates loudly (abnormal
/// termination). <paramref name="ecName"/> carries the Table 13 level-3 name so a CALL site compiled with that
/// name's checking enabled (>>TURN, §2023:7.3.25) can set the last exception status and run the §2023:14.9.49 F3
/// declarative selection over the precise condition.
/// <para>⛔ NOT every failure inside a called program: a reference to an OMITTED argument raises
/// EC-PROGRAM-ARG-OMITTED (§2023:14.9.4.4 GR12) at the reference, in the CALLEE (OmittedFormal), precisely because it is
/// an in-execution raise and not an activation failure — the old carrier threw this exception for it and every
/// enclosing CALL site read it as its own GR3h failure. <see cref="ControlTransferred"/> is the
/// general form of that distinction.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class CobolCallException(string message, string ecName = "EC-PROGRAM-IMP")
    : Exception(Exceptions.ExceptionState.CitingInForce(message))
{
    /// <summary>The Table 13 level-3 exception-name of this failure (uppercase).</summary>
    [GeneratedCodeCallable]
    public string EcName { get; } = ecName;

    /// <summary>ISO §2023:14.9.4.4 GR3i — "If the program was successfully called, after control is returned from
    /// the called program the ON EXCEPTION phrase, if specified, is ignored." False while the condition is
    /// still THIS activation attempt's own GR3b–f/GR3e failure ("the program was not successfully called",
    /// GR3h); set to true by the activation boundary (<c>ProgramTable.CallProgram</c>) as the condition
    /// crosses OUT of the called program's execution. The mark is monotone: for every CALL site above the one
    /// that actually failed, control HAD been transferred, so those sites leave the condition to §2023:14.6.13.1
    /// instead of running their own imperative-statement-1. Without it a nested failure ran — and was
    /// swallowed by — every enclosing CALL's ON EXCEPTION phrase.</summary>
    [GeneratedCodeCallable]
    public bool ControlTransferred { get; set; }

    /// <summary>ISO §2023:14.9.4.4 GR3d — a §2023:14.8.2 conformance violation detected while the ACTIVATED element adopts
    /// its formal parameters (<c>ArgumentAdoption.Unreadable</c>). Adoption runs inside
    /// <c>ICobolProgram.Call</c> but before any of the element's statements, and GR3d makes such a violation "the
    /// program call is not successful" — an activation-attempt failure, GR3h's, not a condition propagated from
    /// the called program. The activation boundary CONSUMES this mark (clears it instead of setting
    /// <see cref="ControlTransferred"/>), so a boundary further out — for which control HAD been transferred —
    /// marks it in the ordinary way.</summary>
    public bool RaisedAtAdoption { get; set; }

    /// <summary>ISO §2023:14.9.4.4 GR3h item 1's family partition — "if the exception condition is any of the
    /// EC-PROGRAM or EC-EXTERNAL exception conditions". THE one place that partition is written down: the CALL
    /// emitter's enabled-name split and the emitted phrase arm's runtime filter both ask this. Every other
    /// condition a <see cref="CobolCallException"/> can carry (today EC-FUNCTION-NOT-FOUND and
    /// EC-FUNCTION-PTR-NULL, §2023:8.4.3.2.4 GR6b/GR6c)
    /// takes GR3h item 2's second disjunct instead — the applicable exception processing statements, never
    /// imperative-statement-1.</summary>
    [GeneratedCodeCallable]
    public static bool IsProgramOrExternal(string ec) =>
        ec.StartsWith("EC-PROGRAM-", StringComparison.Ordinal)
        || ec.StartsWith("EC-EXTERNAL-", StringComparison.Ordinal);

    /// <summary>Every Table 13 level-3 exception-name this carrier can actually raise — the ONE declaration of
    /// what a CALL site's catch arms may usefully filter on. A CALL emitter that filtered on the statement's
    /// whole enabled set instead would emit a two-hundred-way dead name test under
    /// <c>&gt;&gt;TURN EC-ALL CHECKING ON</c>. Kept honest by <c>CallExceptionCarrierDriftTests</c>, which
    /// re-derives this set from the <c>new CobolCallException(...)</c> raise sites in the runtime sources —
    /// add a raise site with a new name and the test names this list, so nothing is hand-maintained blind.
    /// <para>EC-PROGRAM-IMP is the constructor default (§2023:14.6.13.1.1's implementor <c>*-IMP</c> level-3 row):
    /// an internal invariant failure at the activation boundary raises it with no explicit name.</para></summary>
    public static readonly string[] CarriedNames =
    [
        "EC-EXTERNAL-DATA-MISMATCH",      // §2023:14.8.4.2 via §2023:14.9.4.4 GR3e
        "EC-EXTERNAL-FILE-MISMATCH",      // §2023:14.8.4.4 via §2023:14.9.4.4 GR3e
        "EC-EXTERNAL-FORMAT-CONFLICT",    // §2023:14.8.4.3 via §2023:14.9.4.4 GR3e
        "EC-FUNCTION-NOT-FOUND",          // §2023:8.4.3.2.4 GR6b — a user-defined-function locate miss
        "EC-FUNCTION-PTR-NULL",           // §2023:8.4.3.2.4 GR6c — a function-identifier through a NULL function-pointer
        "EC-PROGRAM-ARG-MISMATCH",        // §2023:14.8.2.1 via §2023:14.9.4.4 GR3d
        "EC-PROGRAM-CANCEL-ACTIVE",       // §2023:14.9.5.4 GR5
        "EC-PROGRAM-IMP",                 // the ctor default (see above)
        "EC-PROGRAM-NOT-FOUND",           // §2023:14.9.4.4 GR3b
        "EC-PROGRAM-PTR-NULL",            // §2023:14.9.4.4 GR3b, first sentence
        "EC-PROGRAM-RECURSIVE-CALL",      // §2023:14.9.4.4 GR3f
        "EC-PROGRAM-RESOURCES",           // §2023:14.9.4.4 GR3c / §2023:8.4.3.2.4 GR6c — the activation's stack
    ];

    /// <summary>Is <paramref name="ec"/> a name this carrier can raise (<see cref="CarriedNames"/>)?</summary>
    public static bool CanCarry(string ec) => Array.IndexOf(CarriedNames, ec) >= 0;
}

/// <summary>
/// ⛔ THE GENERATED CODE'S ABI OVER THE AMBIENT RUN UNIT'S <see cref="ProgramTable"/> — not a host API
/// (DESIGN-external-repository §4.3 "ONE host surface", §2023:4.4). Generated code calls it: the entry wrapper
/// <c>Reset()</c>/<c>RunModule(...)</c>, a module's <c>__CobolModule.EnsureRegistered()</c> <c>RegisterModule(...)</c>
/// and its private registrar <c>Register(...)</c>, a CALL or CANCEL statement and a generated host entry
/// <c>CallProgram</c>/<c>Cancel</c>. It is public because generated code in OTHER assemblies must be able to call it, and
/// it carries no contract for a hand-written caller: a .NET host activates a program through the program's generated
/// host entry, <c>Cobol.&lt;assembly&gt;.&lt;NAME&gt;.Call</c> and <c>Cancel</c>, which lands every value exactly and
/// decodes every result by its description (docs/CONFORMANCE.md DOC-A.1-141). Each member runs on
/// <c>RunUnit.Current.Programs</c>; <see cref="Reset"/> is the run-unit lifecycle's BEGIN (<see cref="RunUnit.Begin"/>).
/// </summary>
[GeneratedCodeCallable]
[System.ComponentModel.EditorBrowsable(System.ComponentModel.EditorBrowsableState.Never)]
public static class ProgramRegistry
{
    /// <summary>Run-unit start — the emitted driver's first statement: begin a NEW run unit and make it the ambient
    /// one (<see cref="RunUnit.Begin"/>). Every piece of run-unit state is fresh because the run
    /// unit is a new object, not because a list of members was cleared.</summary>
    [GeneratedCodeCallable]
    public static void Reset() => RunUnit.Begin();

    /// <inheritdoc cref="ProgramTable.RegisterModule(string, string, int, Action)"/>
    [GeneratedCodeCallable]
    public static void RegisterModule(string registrar, string runtimeVersion, int callAbi, Action register)
        => RunUnit.Current.Programs.RegisterModule(registrar, runtimeVersion, callAbi, register);

    /// <inheritdoc cref="ProgramTable.RegisterModule(string, string, int, Action, Action[])"/>
    [GeneratedCodeCallable]
    public static void RegisterModule(string registrar, string runtimeVersion, int callAbi, Action register, Action[] references)
        => RunUnit.Current.Programs.RegisterModule(registrar, runtimeVersion, callAbi, register, references);

    /// <inheritdoc cref="ProgramTable.RegisterModule(string, string, int, Action, Action[], SignEncoding)"/>
    [GeneratedCodeCallable]
    public static void RegisterModule(string registrar, string runtimeVersion, int callAbi, Action register, Action[] references, SignEncoding signEncoding)
        => RunUnit.Current.Programs.RegisterModule(registrar, runtimeVersion, callAbi, register, references, signEncoding);

    /// <summary>What every member of the assembly that stands in for a module that is not deployed throws, by the stand-in's number in the process: the
    /// statement's EC-OO-METHOD (ISO §2023:14.9.23.4 GR7b). Only a stand-in calls it.</summary>
    [GeneratedCodeCallable]
    public static Exception ModuleNotAvailable(int standIn) => RunUnit.Current.Programs.ModuleNotAvailable(standIn);

    /// <inheritdoc cref="ProgramTable.Register"/>
    [GeneratedCodeCallable]
    public static void Register(
        string path, string name, string? parentPath,
        bool initial, bool common, bool recursive,
        Func<ICobolProgram?, ICobolProgram> factory,
        Action? staticReset = null,
        int formalCount = -1, int requiredCount = 0, bool argMismatchChecking = false,
        bool isFunction = false, string? externalizedName = null, BoundaryItem? returning = null,
        BoundaryItem[]? formals = null, string? signature = null)
        => RunUnit.Current.Programs.Register(path, name, parentPath, initial, common, recursive, factory,
            staticReset, formalCount, requiredCount, argMismatchChecking, isFunction, externalizedName, returning, formals, signature);

    /// <inheritdoc cref="ProgramTable.RunMain"/>
    public static void RunMain(string path) => RunUnit.Current.Programs.RunMain(path);

    /// <inheritdoc cref="ProgramTable.RunModule"/>
    [GeneratedCodeCallable]
    public static void RunModule(Action ensureRegistered, string mainPath)
        => RunUnit.Current.Programs.RunModule(ensureRegistered, mainPath);

    /// <inheritdoc cref="ProgramTable.CallProgram"/>
    [GeneratedCodeCallable]
    public static void CallProgram(string name, string? callerPath, CobolArg[] args, CobolArg? returning,
        string notFoundEc = "EC-PROGRAM-NOT-FOUND", bool siteArgMismatchChecking = false, string[]? programSpecifiers = null,
        bool siteSizeTruncationChecking = false, bool asFunction = false, string? notFoundRule = null, string? resourcesRule = null,
        string? recursiveCallRule = null)
        => RunUnit.Current.Programs.CallProgram(name, callerPath, args, returning, notFoundEc, siteArgMismatchChecking,
            programSpecifiers, siteSizeTruncationChecking, asFunction, notFoundRule, resourcesRule, recursiveCallRule);

    /// <inheritdoc cref="ProgramTable.Cancel"/>
    [GeneratedCodeCallable]
    public static void Cancel(string name, string? callerPath, bool refusesEveryActiveProgram)
        => RunUnit.Current.Programs.Cancel(name, callerPath, refusesEveryActiveProgram);

    /// <inheritdoc cref="ProgramTable.NoteReportNotTerminated"/>
    [GeneratedCodeCallable]
    public static void NoteReportNotTerminated() => RunUnit.Current.Programs.NoteReportNotTerminated();

    /// <inheritdoc cref="ProgramTable.EntryOf"/>
    [GeneratedCodeCallable]
    public static ProgramPointer EntryOf(string name, out bool notFound)
        => RunUnit.Current.Programs.EntryOf(name, out notFound);

    /// <summary>A §2023:8.4.3.13 PROGRAM-ADDRESS-IDENTIFIER evaluated as a CALL ARGUMENT (ISO §2023:14.9.4.3 SR3) — <see cref="EntryOf"/>, with §2023:8.4.3.13.4 GR4's miss delivered the way §2023:14.9.4.4 GR3a requires of an
    /// argument: "identifier-2 … [is] evaluated … at the beginning of the execution of the CALL statement. If an
    /// exception condition exists, no program is called and execution proceeds as specified in General rule 3h."
    /// With EC-PROGRAM-NOT-FOUND checking enabled (<paramref name="checkNotFound"/>, the CALL statement's own
    /// compile-time TURN state) the miss is raised as the CALL's own pre-transfer failure — thrown while the
    /// argument array is built, before the registry is entered, so the CALL site's GR3h arms take it exactly as
    /// they take its locate failure. Unchecked, the condition is not raised (§2023:14.6.13.1.4) and the argument is
    /// GR4's predefined address NULL.</summary>
    [GeneratedCodeCallable]
    public static ProgramPointer EntryOfArgument(string name, bool checkNotFound)
    {
        var p = EntryOf(name, out bool notFound);
        if (notFound && checkNotFound)
            throw new CobolCallException(
                $"{AddressNotLocated(name, function: false)} (ISO §2023:8.4.3.13.4 GR4 — "
                + "EC-PROGRAM-NOT-FOUND; §2023:14.9.4.4 GR3a — no program is called)", "EC-PROGRAM-NOT-FOUND");
        return p;
    }

    /// <summary>A §2023:8.4.3.13 PROGRAM-ADDRESS-IDENTIFIER evaluated as an ordinary OPERAND — a relation-condition
    /// operand (§2023:8.8.4.2.2 Format 3) or an INVOKE argument (§2023:14.9.23.3 SR9/SR19). §2023:8.4.3.13.4 GR4:
    /// "If the runtime system cannot locate the program, the EC-PROGRAM-NOT-FOUND exception condition is set to
    /// exist and the value of the address-identifier is the predefined address NULL." EC-PROGRAM-NOT-FOUND is a
    /// FATAL condition (Table 13), so with its checking enabled (<paramref name="checkNotFound"/>, the carrying
    /// statement's compile-time TURN state) the miss is raised the way every in-expression fatal condition is — the
    /// last-exception status set, then the fatal throw the statement guard selects a USE declarative for. Unchecked,
    /// the condition is not raised (§2023:14.6.13.1.4) and the value is GR4's NULL. The CALL argument has its own
    /// <see cref="EntryOfArgument"/>, because §2023:14.9.4.4 GR3a/GR3h make the miss the CALL's pre-transfer failure.</summary>
    [GeneratedCodeCallable]
    public static ProgramPointer EntryOfOperand(string name, bool checkNotFound)
    {
        var p = EntryOf(name, out bool notFound);
        if (notFound && checkNotFound)
        {
            string detail = $"{AddressNotLocated(name, function: false)} (ISO §2023:8.4.3.13.4 GR4)";
            ExceptionState.Set("EC-PROGRAM-NOT-FOUND", fatal: true);
            throw new CobolFatalException("EC-PROGRAM-NOT-FOUND", detail);
        }
        return p;
    }

    /// <summary>The one wording of a miss on an address-identifier, probe reason included: the emitted
    /// <c>SET … TO ENTRY</c> / <c>ADDRESS OF FUNCTION</c> raise sites build their fatal reason from it, exactly as the
    /// CALL-argument and operand arms above do.</summary>
    [GeneratedCodeCallable]
    public static string AddressNotLocated(string name, bool function)
        => RunUnit.Current.Programs.Probe.AddressNotLocated(name, function);

    /// <inheritdoc cref="ProgramTable.FunctionAddressOf"/>
    [GeneratedCodeCallable]
    public static FunctionPointer FunctionAddressOf(string name, out bool notFound)
        => RunUnit.Current.Programs.FunctionAddressOf(name, out notFound);

    /// <summary>A §2023:8.4.3.12 FUNCTION-ADDRESS-IDENTIFIER evaluated as a CALL ARGUMENT, the twin of <see cref="EntryOfArgument"/>:
    /// §2023:8.4.3.12.4 GR4's miss, with EC-FUNCTION-NOT-FOUND checking enabled (<paramref name="checkNotFound"/>), is the CALL's own
    /// pre-transfer failure (§2023:14.9.4.4 GR3a), and the predefined address NULL when it is not.</summary>
    [GeneratedCodeCallable]
    public static FunctionPointer FunctionAddressOfArgument(string name, bool checkNotFound)
    {
        var p = FunctionAddressOf(name, out bool notFound);
        if (notFound && checkNotFound)
            throw new CobolCallException(
                $"{AddressNotLocated(name, function: true)} (ISO §2023:8.4.3.12.4 GR4 — "
                + "EC-FUNCTION-NOT-FOUND; §2023:14.9.4.4 GR3a — no program is called)", "EC-FUNCTION-NOT-FOUND");
        return p;
    }

    /// <summary>A §2023:8.4.3.12 FUNCTION-ADDRESS-IDENTIFIER evaluated as an ordinary OPERAND, the twin of <see cref="EntryOfOperand"/>:
    /// §2023:8.4.3.12.4 GR4's EC-FUNCTION-NOT-FOUND is FATAL (Table 13), raised where its checking is enabled
    /// (<paramref name="checkNotFound"/>); unchecked, the value is GR4's NULL.</summary>
    [GeneratedCodeCallable]
    public static FunctionPointer FunctionAddressOfOperand(string name, bool checkNotFound)
    {
        var p = FunctionAddressOf(name, out bool notFound);
        if (notFound && checkNotFound)
        {
            string detail = $"{AddressNotLocated(name, function: true)} (ISO §2023:8.4.3.12.4 GR4)";
            ExceptionState.Set("EC-FUNCTION-NOT-FOUND", fatal: true);
            throw new CobolFatalException("EC-FUNCTION-NOT-FOUND", detail);
        }
        return p;
    }

    /// <inheritdoc cref="ProgramTable.FunctionSignatureMatches"/>
    [GeneratedCodeCallable]
    public static bool FunctionSignatureMatches(FunctionPointer p, string? signature)
        => RunUnit.Current.Programs.FunctionSignatureMatches(p, signature);

    /// <summary>The address a function-pointer ARGUMENT sends into the record allocated for its formal parameter: "if the
    /// formal parameter is of class index, object, or pointer, a SET statement" (§2023:14.2.3 GR9; GR10 says it of BY VALUE), so
    /// §2023:14.9.39.4 GR14 holds. An address that is neither NULL nor of a matching function
    /// (<see cref="ProgramTable.FunctionSignatureMatches"/>) sets the fatal EC-FUNCTION-PTR-INVALID where its checking is enabled
    /// (<paramref name="check"/>, the statement's compile-time TURN state), before anything is activated. Unchecked, the SET changes nothing and
    /// the record keeps the NULL it was allocated with.</summary>
    [GeneratedCodeCallable]
    public static FunctionPointer SentFunctionPointer(FunctionPointer p, string? signature, bool check)
    {
        if (FunctionSignatureMatches(p, signature)) return p;
        return check ? throw InvalidFunctionPointer() : FunctionPointer.Null;
    }

    /// <summary>§2023:14.9.39.4 GR14's fatal EC-FUNCTION-PTR-INVALID, set to exist: the one raise of it, thrown by a SET whose checking is
    /// enabled for the statement's guard to select a declarative.</summary>
    [GeneratedCodeCallable]
    public static CobolFatalException InvalidFunctionPointer()
    {
        ExceptionState.Set("EC-FUNCTION-PTR-INVALID", fatal: true);
        return new CobolFatalException("EC-FUNCTION-PTR-INVALID",
            "the address a SET sends is neither NULL nor the address of a function with the signature of its prototype (ISO §2023:14.9.39.4 GR14)");
    }

    /// <inheritdoc cref="ProgramTable.CallPointer"/>
    [GeneratedCodeCallable]
    public static void CallPointer(ProgramPointer target, string callerPath, CobolArg[] args,
        CobolArg? returning, bool siteArgMismatchChecking = false, string[]? programSpecifiers = null,
        bool siteSizeTruncationChecking = false, string? notFoundRule = null, string? resourcesRule = null,
        string? recursiveCallRule = null, string? pointerNullRule = null)
        => RunUnit.Current.Programs.CallPointer(target, callerPath, args, returning, siteArgMismatchChecking,
            programSpecifiers, siteSizeTruncationChecking, notFoundRule, resourcesRule, recursiveCallRule, pointerNullRule);

    /// <inheritdoc cref="ProgramTable.CallFunctionPointer"/>
    [GeneratedCodeCallable]
    public static void CallFunctionPointer(FunctionPointer target, string callerPath, CobolArg[] args,
        CobolArg? returning, bool siteArgMismatchChecking = false)
        => RunUnit.Current.Programs.CallFunctionPointer(target, callerPath, args, returning, siteArgMismatchChecking);
}
