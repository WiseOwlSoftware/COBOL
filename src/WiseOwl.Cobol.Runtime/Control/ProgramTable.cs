// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control.Signals;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
//  The inter-program runtime (ISO/IEC 1989:2023 §2023:14.9.4 CALL / §2023:14.9.5 CANCEL /
//  §2023:14.2 procedure-division parameter passing / §2023:8.4.6.3 program-name scope / §2023:8.6.7 EXTERNAL sharing):
//    • ManagedPointer / ManagedPointer<T>, the one managed-reference carrier. It serves BY REFERENCE arguments,
//      LINKAGE formals, USAGE POINTER, ADDRESS OF, BASED and ALLOCATE.
//    • ICobolProgram / CobolArg, the uniform opaque calling ABI: an ordered (mode, carrier, meta)
//      argument list every compiled program-class accepts, so dynamic CALL (identifier) and cross-assembly CALL
//      need no knowledge of the callee's LINKAGE.
//    • ProgramReturn, the called-program return signal (Control/Signals/).
//    • ProgramTable (instance, on RunUnit), program-name resolution honoring §2023:8.4.6.3, the §2023:14.6.2.3 state model,
//      and CANCEL semantics.
//    • ExternalTable (instance, on RunUnit), one storage copy per external name per run unit (§2023:8.6.7 /
//      §2023:13.18.22); NOT reset by CANCEL (§2023:14.9.5.4 GR8).
// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════

/// <summary>
/// The run-unit program registry (one instance per run unit, owned by <see cref="RunUnit"/>): every compiled program unit registers at run-unit start
/// (name, containment, COMMON / INITIAL / RECURSIVE attributes, instance factory), each module whole through its
/// <c>__CobolModule.EnsureRegistered()</c> and <see cref="RegisterModule(string, string, int, Action, Action[])"/>; CALL resolves names per the
/// §2023:8.4.6.3 scope rules and drives the §2023:14.6.2.3 state model; CANCEL implements §2023:14.9.5. Instances ARE the
/// state: a plain program's cached singleton realizes last-used persistence (§2023:8.6.4 / §2023:14.6.2.3.3); dropping the
/// instance realizes initial-state-on-next-CALL (§2023:14.9.5.4 GR3); a fresh instance per activation realizes INITIAL
/// (§2023:14.6.2.3.2) and RECURSIVE. In-assembly static registration is the primary profile; an
/// unresolved outermost name additionally probes the application directory for a sibling compiled module
/// (<c>&lt;name&gt;.dll</c>) and invokes the <c>EnsureRegistered()</c> of the registrar its
/// <see cref="Repository.CobolRepositoryAttribute"/> record names (<see cref="SiblingModuleProbe"/>): the
/// implementation-defined §2023:14.9.4.4 GR3b "locate the program" mechanism (a host-composed run unit
/// registers every module itself for AOT/trimming, where the probe never fires).
/// <para>Its collaborators: the registered units, the outermost names and
/// the registered modules are the <see cref="ProgramCatalog"/>'s (<see cref="Register"/> and <see cref="RegisterModule(string, string, int, Action, Action[])"/> are
/// its public entries); the sibling-module locate step and the reason a probe failed are the <see cref="SiblingModuleProbe"/>'s;
/// GR3d's admission of an activation's arguments and their landing are <see cref="ActivationConformance"/>'s; what a code-load
/// fault is, <see cref="CodeLoadFaults"/>'. This type keeps the activation boundary, CANCEL, the run-unit entries and the
/// pointer entries, which read the catalog.</para>
/// <para>It is the generated code's ABI, not a host API: the entry wrapper calls <c>RunModule</c>, a module's <c>EnsureRegistered()</c>
/// <c>RegisterModule</c> and its private registrar <c>Register</c>, a CALL or CANCEL statement and a generated host entry <c>CallProgram</c> and
/// <c>Cancel</c>. It is public because generated code in other assemblies must be able to call it, and it carries no contract for a hand-written
/// caller: a .NET host activates a program through the program's generated host entry, <c>Cobol.&lt;assembly&gt;.&lt;NAME&gt;.Call</c> and
/// <c>Cancel</c>, which lands every value exactly and decodes every result by its description (docs/conformance DOC-A.1-141).</para>
/// </summary>
[System.ComponentModel.EditorBrowsable(System.ComponentModel.EditorBrowsableState.Never)]
[GeneratedCodeCallable]
public sealed class ProgramTable
{
    private readonly RunUnit _owner;
    private readonly ProgramCatalog _catalog;

    /// <summary>The registry of <paramref name="owner"/>, with nothing registered.</summary>
    /// <param name="owner">The run unit the programs run in.</param>
    public ProgramTable(RunUnit owner)
    {
        _owner = owner;
        _catalog = new ProgramCatalog(owner);
        Probe = new SiblingModuleProbe(_catalog);
        Addresses = new ProgramAddresses(_catalog, Probe, owner.Exceptions);
    }

    /// <summary>The sibling-module probe of this run unit: its locate step and the reason a probe failed, which every
    /// not-found message carries (<see cref="SiblingModuleProbe.NotLocatedReason"/>, <see cref="SiblingModuleProbe.AddressNotLocated"/>).</summary>
    internal SiblingModuleProbe Probe { get; }

    /// <summary>The addresses of this run unit's programs and functions.</summary>
    [GeneratedCodeCallable]
    public ProgramAddresses Addresses { get; }

    /// <summary>The path of an outermost unit: the run-unit key every <see cref="Register"/>, CALL, CANCEL and
    /// <see cref="RunMain"/> names a unit by, formed here once for the compiler that emits it. It is
    /// rooted at the unit's externalized name, never its declared one: §2023:8.3.2.2 GRL2.2 makes the externalized name the one
    /// that identifies an outermost program within a run unit ("Within a run unit, all instances of a given name that
    /// is externalized to the operating environment shall identify the same kind of entity or item"), and
    /// <see cref="RegisterModule(string, string, int, Action, Action[])"/> refuses a second module carrying one, so the root is unique run-unit-wide. Two
    /// modules may each declare <c>PROGRAM-ID. WORKER</c> (one of them <c>AS "X"</c>); a declared-name root would give both
    /// the key <c>WORKER</c>, and the second module's node would replace the first's, so the first's contained programs
    /// would not be contained in its caller (EC-PROGRAM-NOT-FOUND). The root is escaped (<c>\</c> → <c>\\</c>,
    /// <c>/</c> → <c>\/</c>) because an AS literal may hold the separator: <c>AS "A/B"</c> must never meet the
    /// containee <c>B</c> of an outermost <c>A</c>. A containee's segment is a COBOL word, which holds neither
    /// character, so the whole path is injective.</summary>
    /// <param name="externalizedName">The name the unit is externalized by.</param>
    public static string OutermostPath(string externalizedName) =>
        ExternalizedNames.Form(externalizedName).Replace("\\", "\\\\", StringComparison.Ordinal)
            .Replace("/", "\\/", StringComparison.Ordinal);

    /// <summary>The path of a contained unit: its outermost program's path and its program-name. §2023:8.4.6.3: "The names
    /// assigned to programs that are contained directly or indirectly within the same outermost program shall be
    /// unique within that outermost program", so the path is unique under its unique root (<see cref="OutermostPath"/>) without the units between the two, and it is no longer
    /// than its two names however deep the unit is contained.</summary>
    /// <param name="outermostPath">The path of the outermost program that contains it, directly or indirectly.</param>
    /// <param name="name">Its program-name.</param>
    public static string ContainedPath(string outermostPath, string name) => outermostPath + "/" + name;

    /// <summary>The run-unit root of a CLASS's keys (the root of its factory and object file connectors, of its
    /// EXTERNAL describers and of its SORT stores) formed here once, the class sibling of <see cref="OutermostPath"/>.
    /// It is rooted at the class's externalized name (CLASS-ID <c>AS literal-1</c>, §2023:11.3.4 GR1), never
    /// its declared one: §2023:8.3.2.2 GRL2.2 makes the externalized name the one that identifies a class within a run unit, so
    /// two separately compiled modules that each declare <c>CLASS-ID. ACCT</c> (one of them <c>AS "LEDGER-ACCT"</c>) must
    /// not share a file connector or an EXTERNAL describer, and two that SHARE an externalized name are one class. The
    /// leading <c>/</c> is the namespace: <see cref="OutermostPath"/> escapes every <c>/</c> it holds, so no program's
    /// path, contained or not, can begin with one, and a class's keys never meet a program's.</summary>
    /// <param name="externalizedName">The name the class is externalized by.</param>
    public static string ClassPath(string externalizedName) => "/" + OutermostPath(externalizedName);

    /// <summary>The run-unit identity of one half of a class (the OBJECT or the FACTORY paragraph, two source
    /// elements that each describe their own external items, §2023:14.8.4.3): its class's <see cref="ClassPath"/> and the
    /// half's keyword. The <c>/</c> separator cannot occur unescaped in the root, so the identity is injective.</summary>
    /// <param name="externalizedName">The name the class is externalized by.</param>
    /// <param name="factory">Whether the half is the FACTORY paragraph and not the OBJECT paragraph.</param>
    public static string ClassHalfPath(string externalizedName, bool factory) =>
        ClassPath(externalizedName) + (factory ? "/FACTORY" : "/OBJECT");

    /// <summary>Register one program unit (emitted once per unit at run-unit start, containers before containees).
    /// <para>A unit's static items have "one copy in a run unit" (§2023:8.6.4), so they belong to this registration, never to the generated class: for a
    /// RECURSIVE-and-not-INITIAL unit with static WS storage, unit-scoped file connectors or screen records the registrar creates one storage
    /// object, <paramref name="factory"/> gives it to the instance of every activation, and <paramref name="staticReset"/> returns it to the initial
    /// state, which <see cref="CancelNode"/> asks (§2023:14.9.5.4 GR3 /
    /// §2023:14.6.2.3.2 cases 2 and 3). Case 1, the first activation in a run unit, is the new object. Any other unit's static items are its one instance's.</para></summary>
    /// <param name="path">The unit's run-unit key, from <see cref="OutermostPath"/> or <see cref="ContainedPath"/>.</param>
    /// <param name="name">Its PROGRAM-ID or FUNCTION-ID name as declared.</param>
    /// <param name="parentPath">The key of the unit that directly contains it, or null for an outermost one.</param>
    /// <param name="initial">Whether it has the INITIAL attribute.</param>
    /// <param name="common">Whether it has the COMMON attribute.</param>
    /// <param name="recursive">Whether it has the RECURSIVE attribute.</param>
    /// <param name="factory">Creates an instance of its class; it receives the instance of the unit that contains it, or
    /// null for an outermost one.</param>
    /// <param name="staticReset">Returns its static items to their initial state; null for a unit without any.</param>
    /// <param name="formalCount">How many formal parameters it has; -1 when that is not stated, and the number of arguments
    /// is then not checked.</param>
    /// <param name="requiredCount">How many of them, from the first, must have an argument.</param>
    /// <param name="argMismatchChecking">Whether checking for EC-PROGRAM-ARG-MISMATCH is on in the unit.</param>
    /// <param name="isFunction">Whether it is a function and not a program.</param>
    /// <param name="externalizedName">The PROGRAM-ID / FUNCTION-ID <c>AS literal-1</c> value (§2023:11.10.4 GR1 /
    /// §2023:11.5.4 GR1), the name CALL, CANCEL and the program-address-identifier resolve. OMITTED (null) when the
    /// unit wrote no AS phrase, which §2023:8.3.2.2 GRL2.2 makes the declared name itself.</param>
    /// <param name="returning">The unit's RETURNING item's description (<see cref="BoundaryItem"/>),
    /// what the activating CALL's receiver is checked against at §2023:14.9.4.4 GR3d; null for a unit with no RETURNING
    /// item.</param>
    /// <param name="formals">Each formal's registered description (<see cref="BoundaryItem"/>), in order,
    /// what an activating element's argument is compared with at a dynamic CALL (§2023:14.8.2), and what it is landed through
    /// at one (§2023:14.2.3 GR9's second regime and GR10, <see cref="BoundaryItem.Land"/>). The whole description
    /// is registered only by a unit that checks EC-PROGRAM-ARG-MISMATCH itself (the activated half of GR3d's
    /// enabled-in-both gate); every other unit registers each NUMERIC formal's profile and carrier alone, because the
    /// crossing's conversion is not a check. An entry that states nothing is neither compared nor landed.</param>
    /// <param name="signature">The identity of a function's signature, spelled as the description of a function-pointer restricted to a
    /// prototype of that signature spells it (<see cref="ActivationDescription.ContentRestriction"/>); null for a program.</param>
    [GeneratedCodeCallable]
    public void Register(
        string path, string name, string? parentPath,
        bool initial, bool common, bool recursive,
        Func<ICobolProgram?, ICobolProgram> factory,
        Action? staticReset = null,
        int formalCount = -1, int requiredCount = 0, bool argMismatchChecking = false,
        bool isFunction = false, string? externalizedName = null, BoundaryItem? returning = null,
        BoundaryItem[]? formals = null, string? signature = null) =>
        _catalog.Register(path, name, parentPath, initial, common, recursive, factory, staticReset, formalCount, requiredCount,
            argMismatchChecking, isFunction, externalizedName, returning, formals, signature);

    /// <summary>Register one compiled module into this run unit: the body of every module's one public registration
    /// member, <c>__CobolModule.EnsureRegistered</c>. The emitted
    /// <c>Main</c>, the sibling-module probe and a host composing a run unit all reach a module through it, so there is
    /// one way in:
    /// <list type="number">
    ///   <item>a module already in the run unit's registration set (<paramref name="registrar"/>) returns at once: a
    ///     module a host registered is never registered again by a probe, and vice versa;</item>
    ///   <item>a module compiled against another runtime major, a newer minor or another call ABI is refused
    ///     (<see cref="RuntimeAbi.Skew"/>): loading it would fail later inside the callee, or read
    ///     argument images the two sides lay out differently;</item>
    ///   <item><paramref name="register"/> runs into a staging list, committed only when none of the module's
    ///     outermost programs or functions is already registered by another module: within a run unit one externalized
    ///     name identifies one instance, of one kind (ISO §2023:8.3.2.2 GRL2.2), so a second module carrying it is refused whole, naming both
    ///     modules, and nothing of it is registered.</item>
    /// </list>
    /// A refusal is a <see cref="CobolCallException"/> with EC-PROGRAM-NOT-FOUND and the reason: the condition the
    /// activation that needed the module raises anyway (ISO §2023:14.9.4.4 GR3b), so the carried names are unchanged; reached
    /// from the probe it becomes the probe's failure reason.</summary>
    /// <param name="registrar">The module's registrar full name, <c>Cobol.&lt;S&gt;.__CobolModule</c>: its identity in
    /// the registration set.</param>
    /// <param name="runtimeVersion">The runtime version the module was compiled against.</param>
    /// <param name="callAbi">The call ABI the module was compiled for.</param>
    /// <param name="register">The module's private registrar body: one <see cref="Register"/> per unit, containers
    /// before containees.</param>
    [GeneratedCodeCallable]
    public void RegisterModule(string registrar, string runtimeVersion, int callAbi, Action register) =>
        RegisterModule(registrar, runtimeVersion, callAbi, register, []);

    /// <summary>Register one compiled module whose code names a type of other modules (a class or an interface imported from the
    /// external repository, or an expansion written to an assembly of its own), as
    /// <see cref="RegisterModule(string, string, int, Action)"/> does, once each of them, and each module they name in turn, is
    /// compiled for this runtime too. A referenced module is not registered: a reference to one of its classes does not make its
    /// programs available. One that is not deployed is stood in for (<see cref="ModuleStandIn"/>), so the statement that executes one of its
    /// methods raises EC-OO-METHOD (ISO §2023:14.9.23.4 GR7b); one that is deployed and cannot be loaded refuses the module that names it.</summary>
    /// <param name="registrar">The module's registrar full name.</param>
    /// <param name="runtimeVersion">The runtime version the module was compiled against.</param>
    /// <param name="callAbi">The call ABI the module was compiled for.</param>
    /// <param name="register">The module's private registrar body.</param>
    /// <param name="references">The registration member (<c>__CobolModule.EnsureRegistered</c>) of each module whose types the code names.</param>
    [GeneratedCodeCallable]
    public void RegisterModule(string registrar, string runtimeVersion, int callAbi, Action register, Action[] references) =>
        _catalog.RegisterModule(registrar, runtimeVersion, callAbi, register, references, signEncoding: null);

    /// <summary>Register one compiled module that holds a numeric item whose operational sign shares a character position with a digit, as
    /// <see cref="RegisterModule(string, string, int, Action, Action[])"/> does, once its sign encoding is the run unit's. The
    /// items of one run unit are read in place by every element they reach (ISO §2023:14.2.3 GR8), so its modules store the sign in one
    /// representation (<see cref="ModuleRepresentation"/>). A module that holds no such item registers without one and is
    /// refused by none.</summary>
    /// <param name="registrar">The module's registrar full name.</param>
    /// <param name="runtimeVersion">The runtime version the module was compiled against.</param>
    /// <param name="callAbi">The call ABI the module was compiled for.</param>
    /// <param name="register">The module's private registrar body.</param>
    /// <param name="references">The registration member of each module whose types the code names.</param>
    /// <param name="signEncoding">The convention the module was compiled with (<c>--sign-encoding</c>).</param>
    [GeneratedCodeCallable]
    public void RegisterModule(string registrar, string runtimeVersion, int callAbi, Action register, Action[] references, SignEncoding signEncoding) =>
        _catalog.RegisterModule(registrar, runtimeVersion, callAbi, register, references, signEncoding);

    /// <inheritdoc cref="ProgramCatalog.ModuleNotAvailable"/>
    internal Exception ModuleNotAvailable(int standIn) => _catalog.ModuleNotAvailable(standIn);

    /// <summary>What every member of the assembly that stands in for a module that is not deployed throws, by the stand-in's number in the process: the
    /// statement's EC-OO-METHOD (ISO §2023:14.9.23.4 GR7b). Only a stand-in calls it, from a body with no run unit in hand.</summary>
    /// <param name="standIn">The number the stand-in was given when it was made.</param>
    [GeneratedCodeCallable]
    public static Exception StandInReached(int standIn) => RunUnit.Current.Programs.ModuleNotAvailable(standIn);

    /// <summary>Run the run unit's main program (the first program of the compilation group), owning the run-unit
    /// termination epilogue: the §2023:14.6.12 abnormal-termination surface (a fatal EC escaping the run unit → the
    /// documented diagnostic + the run unit's nonzero <see cref="RunUnit.ExitStatus"/>) and the §2023:14.6.11 implicit CLOSE of
    /// ALL open run-unit connectors. Both are RUN-UNIT-scoped (not main-compilation-group-scoped), so each applies even when the fatal
    /// EC or the open file originates in a SEPARATELY-COMPILED CALLed module whose descriptors the main group's
    /// entry wrapper never saw: the entry wrapper only catches <see cref="StopRun"/> (the normal-termination unwind
    /// boundary; the STOP status itself is the run unit's <see cref="RunUnit.ExitStatus"/>, written by the STOP statement
    /// wherever in the run unit it executes). It never writes the host process's exit code (DOC-A.1-167)
    /// and never reconfigures the process's console: only <see cref="RunModule"/>, the entry of the process, does either.
    /// It is not a host route: a .NET host activates a program through the program's generated host entry
    /// (the one host surface).
    /// <para>The whole of it runs on the run unit's own thread (<see cref="ActivationStack.RunOnRunUnitThread"/>), whose stack is sized for COBOL activation frames, so a RECURSIVE program reaches a realistic
    /// depth and the activation past the last one the stack can hold is §2023:14.9.4.4 GR3c's EC-PROGRAM-RESOURCES rather
    /// than a process kill. The thread is transparent: the <see cref="StopRun"/> unwind still reaches the entry
    /// wrapper's catch on the calling thread.</para></summary>
    /// <param name="path">The main program's path.</param>
    /// <param name="ensureRegistered">The registration member of the module that holds it, run inside the boundary; null when the program is registered already.</param>
    internal void RunMain(string path, Action? ensureRegistered = null) =>
        ActivationStack.RunOnRunUnitThread(() => RunOnThisThread(ensureRegistered, path));

    /// <summary>Run a compiled module as the run unit's entry, the standalone executable's <c>Main</c>:
    /// <see cref="RunMain"/>'s boundary with the module's own registration inside it. <paramref name="ensureRegistered"/>
    /// is the module's registration member (<c>__CobolModule.EnsureRegistered</c>), and a registration the run unit
    /// refuses (a module built against a runtime version or call ABI that does not fit, or one carrying an already-registered
    /// outermost name) is a <see cref="CobolCallException"/> that reaches the same §2023:14.6.12 abnormal-termination
    /// surface as any other fatal condition, because no statement of the entry runs outside the boundary that owns it.
    /// A .NET host never enters here: it activates a program through the program's generated host entry,
    /// <c>Cobol.&lt;assembly&gt;.&lt;NAME&gt;.Call</c>, whose activation is <see cref="CallProgram"/>'s outermost arm.
    /// <para>This is the boundary that is the process (DOC-A.1-167: "A standalone <c>cobol</c> executable IS its own
    /// host"), so it alone delivers the run unit's termination status to the process exit code, once, when the run unit
    /// has ended (normally, by STOP RUN's unwind, or abnormally): the one write of <c>Environment.ExitCode</c> in the
    /// runtime, clamped to the host's 32-bit range by <see cref="CobolNum.Position32"/>. It is
    /// also the one runtime entry that configures the process's standard streams (<see cref="IO.StandardStreams.EnsureUtf8"/>), before the run unit begins.</para></summary>
    /// <param name="ensureRegistered">The module's registration member.</param>
    /// <param name="mainPath">The main program's path. A module with no main program (a library)
    /// has no <c>Main</c> and never enters here.</param>
    [GeneratedCodeCallable]
    public void RunModule(Action ensureRegistered, string mainPath)
    {
        // The process's console is this entry's too, for the same reason: the standard streams carry
        // UTF-8 (DOC-A.1-59), set here and in the CLI's Main, never by a host entry, so a run unit
        // a host embeds writes through the console the host configured and leaves it as it found it.
        IO.StandardStreams.EnsureUtf8();
        // The process's terminal is this entry's by the same rule. It constructs nothing
        // until the run unit's first screen statement.
        Screens.ProcessTerminal.Install(_owner);
        try { RunMain(mainPath, ensureRegistered); }
        finally { Environment.ExitCode = CobolNum.Position32(_owner.ExitStatus); }   // StopRun unwinds through here too
    }

    private void RunOnThisThread(Action? ensureRegistered, string path)
    {
        string? reported = null;
        try
        {
            // The text subsystems' start-up (Control/CollationRuntime.cs) inside the boundary: a setting it cannot read
            // ends the run unit through the catches below, never as a raw CLR exception.
            CollationRuntime.Initialize();
            _owner.Locale.RefuseAnUnavailableDefault();
            // The module's own registration is a statement of the run unit like any other: a refusal
            // is a CobolCallException (EC-PROGRAM-NOT-FOUND, §2023:14.9.4.4 GR3b), and the catches below end the run unit.
            RegisterEntryModule(ensureRegistered);
            ActivateMain(path);
        }
        // Every ending but STOP RUN's is abnormal (§2023:14.6.12), and RunUnit.Terminate's file-only ROLLBACK reads it (§2023:9.1.18.5): a filter, so it records the ending before the finally and never catches.
        catch (Exception e) when (_owner.NoteEnding(e)) { throw; }
        // The §2023:14.6.12 abnormal-termination surface for a fatal condition that reached the run-unit boundary
        // unhandled, every family, so none escapes as a raw CLR crash: the run-unit fatals of EndsRunUnitAbnormally
        // and the CALL/CANCEL machinery fatals (CobolCallException, EC-PROGRAM-NOT-FOUND / -RECURSIVE-CALL /
        // -CANCEL-ACTIVE / EC-FUNCTION-NOT-FOUND, §2023:14.9.4.4 GR3h → §2023:14.6.13.1.3 #8), which a COBOL main's boundary ends
        // the run unit for and a host's boundary hands its activator (CallFromHost). Runtime-side so a fatal from ANY
        // runtime element reaches the surface, incl. a separately-compiled CALLed module (an implementor
        // choice).
        catch (Exception e) when (EndsRunUnitAbnormally(e) || e is CobolCallException) { AbnormalTermination(e); reported = EndingText(e); }
        finally
        {
            // §2023:14.6.11's runtime epilogue, item 2's implicit CLOSE of every open file in the RUN UNIT (executed even
            // when termination is abnormal, §2023:14.6.12) and items 3/4/6's release of what static storage still holds,
            // is RunUnit.Terminate, the one epilogue the RunUnit.Run embedding boundary runs too (idempotent, so
            // nesting them is harmless). StopRun unwinding from Activate passes THROUGH here on its way to the entry
            // wrapper's catch.
            _owner.EndAfter(reported);
        }
    }

    /// <summary>The entry's own registration (<see cref="RunModule"/>). Every fault of the registrar is already a
    /// <see cref="CobolCallException"/> (<see cref="RegisterModule(string, string, int, Action, Action[])"/>); the one it cannot make is a registration member that cannot
    /// be run at all, a module whose own code or dependency the CLR cannot load (the member is compiled on its first call), which
    /// is the same condition: a program whose code cannot be loaded is not located (<see cref="Create"/>).</summary>
    private static void RegisterEntryModule(Action? ensureRegistered)
    {
        try { ensureRegistered?.Invoke(); }
        catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e))
        {
            throw new CobolCallException(
                $"the module could not be loaded and registered: {CodeLoadFaults.FaultText(e)} (ISO §2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND)",
                "EC-PROGRAM-NOT-FOUND");
        }
    }

    /// <summary>Activate the run unit's main program: the ModuleStack main frame, the activation's nonfatal selector and the
    /// §2023:14.9.5.4 GR7 "called" mark, all restored when the activation ends. Runs inside <see cref="RunOnThisThread"/>'s
    /// termination boundary.</summary>
    private void ActivateMain(string path)
    {
        var n = _catalog.At(path);
        var inst = n.Instance ??= Create(n, null, "EC-PROGRAM-NOT-FOUND", function: false, rules: default);
        n.Active++;
        // The main activation is not "called in this run unit" (§2023:14.9.5.4 GR7; §1985:X.5.3.4 GR8): no CALL entered the main activation, so it
        // leaves CalledSinceCancel alone. From 2002 a CANCEL of the main is refused as active before GR7 is asked; at 85
        // it is GR8's "has not been called in this run unit", no action.
        n.MainActive = true;
        // TOP-LEVEL / the run-unit main (§2023:15.65.4 RV5/r10), with the activation's own facts: the
        // §2023:14.6.13.1.4 #3 selector for a nonfatal condition raised at a runtime site is the activation's,
        // and so is its edition answer to a broken intrinsic argument rule. The main program has no
        // activating element, so its two activator facts stand as they are (the root's, zero and false, at a run unit's start).
        // The frame's pop restores them all.
        var modules = _owner.Modules;
        modules.PushMain(n.Name, n.Recursive, modules.Running with { Selector = inst, Edition = inst.Edition });
        // A GOBACK … RAISING in the main program stages for no activation at all (ModuleStack.ActivatingActivation
        // is −1 for the main frame), so nothing can ever take it, §2023:14.9.18.4 GR3: "A RAISING phrase, if
        // specified, is ignored".
        try { inst.Activate(); }
        finally
        {
            n.Active--; n.MainActive = false; modules.Pop();
        }
    }

    /// <summary>The §2023:14.6.12 abnormal-run-unit-termination indication (§2023:14.6.11 CLOSE is the caller's finally): the
    /// OS "shall indicate an abnormal termination", this implementation writes the diagnostic to stderr and sets the run
    /// unit's termination status to the nonzero ERROR value (Annex A ERROR is 1, an implementor choice),
    /// which the entry that is the process delivers as its exit code (<see cref="RunModule"/>) and a host reads from
    /// <see cref="RunUnit.ExitStatus"/>; it overrides a STATUS an earlier STOP RUN wrote.</summary>
    private void AbnormalTermination(Exception ending)
    {
        // The report belongs on the terminal as the run unit found it, not in the screen the program was showing: written in
        // screen mode it lands at the screen's cursor, over the screen's text, and is gone when the terminal leaves the mode.
        // RunUnit.Terminate, the caller's finally, leaves again
        // and finds nothing to do.
        _owner.Screen.Leave();
        RunUnitReport.Write(AbnormalTerminationReport(ending));
        _owner.ExitStatus = RunUnit.ErrorTerminationStatus;
    }

    /// <summary>The one wording of an abnormal run-unit termination's report, on stderr for a standalone run unit and as
    /// the <see cref="RunUnitEndedException"/> message for a host: the condition's report on the first line, and below it the statement at
    /// fault and the statements that activated its source element, when the module's PDB is there to say (<see cref="TerminationPlace"/>).</summary>
    private string AbnormalTerminationReport(Exception ending) =>
        "abnormal run-unit termination: " + EndingText(ending) + TerminationPlace.Of(ending, _catalog.Units);

    /// <summary>The method that activates a program or function, and the one that activates the main program: the frames
    /// <see cref="TerminationPlace"/> tells one activation from the next by.</summary>
    internal const string ActivationBoundary = nameof(Activate), MainActivationBoundary = nameof(ActivateMain);

    /// <summary>The run-unit FATALS: the conditions that terminate the run unit abnormally (§2023:14.6.12) when they reach its
    /// outermost activation boundary, at either kind of boundary (<see cref="RunOnThisThread"/> for a COBOL main,
    /// <see cref="CallFromHost"/> for a .NET host). <see cref="CobolFatalException"/> (with its
    /// <see cref="CobolSizeError"/>) is an exception condition that terminates the run unit: a checking-enabled
    /// unresumed fatal EC, §2023:14.6.13.1.3 GR7, or a runtime raise point such as a NULL BASED reference or an OO
    /// EC-OO-UNIVERSAL; <see cref="CobolImplementorFatalException"/> is an implementor-defined stop that raised no
    /// exception condition (§2023:14.6.13.1.1 NOTE 3), which ends the run unit through the same boundary because a .NET stack
    /// trace is not a diagnostic a COBOL programmer can act on. So does the CLR's report that code names what a deployed module does not have
    /// (<see cref="CodeLoadFaults.IsAnotherVersion"/>). A <see cref="CobolCallException"/> is not one of them:
    /// each boundary decides it itself.</summary>
    internal static bool EndsRunUnitAbnormally(Exception e) => e is CobolFatalException or CobolImplementorFatalException || CodeLoadFaults.IsAnotherVersion(e);

    /// <summary>What the report of the ending <paramref name="e"/> says.</summary>
    internal static string EndingText(Exception e) => e is BadImageFormatException
        ? $"the file of a module that is deployed is damaged, so its code cannot be executed ({CodeLoadFaults.FaultText(e)})"
        : CodeLoadFaults.IsAnotherVersion(e)
        ? $"a module that is deployed is not the one another module of the run unit was compiled with, so the code that names it cannot be executed ({CodeLoadFaults.FaultText(e)})"
        : e.Message;

    /// <summary>
    /// Execute one CALL (ISO §2023:14.9.4.4): resolve <paramref name="name"/> from <paramref name="callerPath"/> per
    /// the §2023:8.4.6.3 scope rules (GR3b), enforce the non-recursive re-entry rule (GR3f), pick the instance per the
    /// §2023:14.6.2.3 state model, activate, and apply the INITIAL program's implicit CANCEL on return (§2023:14.9.18.4 GR2).
    /// Failures raise <see cref="CobolCallException"/>: the call site's ON OVERFLOW / ON EXCEPTION phrase (when
    /// present) converts it to the exception branch (GR3h); otherwise the run unit terminates loudly.
    /// </summary>
    /// <param name="programSpecifiers">The externalized names of the activating element's §2023:12.3.8.2 program-specifiers
    /// (empty when it writes none), stated by a site that describes its arguments for GR3 d) because the program it
    /// activates is not a definition its compilation group compiles, or that held no signature of
    /// the activated program and passes an argument BY CONTENT or BY VALUE; null for a site that
    /// held the signature, and checked and landed every argument at compile time against
    /// a definition its group compiles, except the address of a function located at run time (<see cref="CobolArg.LocatedFunctionChecking"/>),
    /// or that passes every argument BY REFERENCE and describes none. A described site that held a signature
    /// landed each argument against it already; landing it again through the activated formal is the identity whenever the
    /// formal is the description the site landed for, and the conformance check above stops a call whose formal is not
    /// when checking is enabled in both elements.
    /// §2023:14.8.2.3.2 and §2023:14.8.2.3.3 give "a
    /// program for which there is a program-specifier in the REPOSITORY paragraph of the activating element" rule 2 (the
    /// clause identity, or a COMPUTE, SET or MOVE) and every other program rule 1 (the same length), and which program a
    /// CALL reaches is known only here: a CALL by data-name or through a program-pointer can reach either. The same split
    /// decides §2023:14.2.3 GR9's crossing, so a site whose activated program's formals it did not know states
    /// them whenever it passes an argument BY CONTENT, checking or not.</param>
    /// <param name="siteSizeTruncationChecking">The CALL statement's EC-SIZE-TRUNCATION checking state, stated by a site whose
    /// activated program's formals it did not know: §2023:14.2.3 GR9/GR10's COMPUTE is the ACTIVATING element's,
    /// so its checking decides whether an argument that overflows its formal raises (§2023:14.7.5) when the landing happens
    /// here (<see cref="ActivationConformance.Admit"/>).</param>
    /// <param name="asFunction">Whether the name is a function's and not a program's.</param>
    /// <param name="name">The program-name or function-name as the statement gives it.</param>
    /// <param name="callerPath">The activating program's path (<see cref="OutermostPath"/>, <see cref="ContainedPath"/>),
    /// whose §2023:8.4.6.3 scope locates <paramref name="name"/>; <c>""</c> for a CALL written in a METHOD, which is contained in
    /// no program. A CALL that names its program by a program-prototype-name passes the path of the program that directly contains
    /// that one, <c>""</c> for an outermost program (§2023:12.3.8.4 GR10, §2023:8.4.6.8); <c>null</c> for an activator outside every program, a .NET host: the run unit's outermost activation
    /// boundary (<see cref="CallFromHost"/>).</param>
    /// <param name="args">The arguments in the order of the USING phrase.</param>
    /// <param name="returning">Receives the RETURNING value; null when the caller wants none.</param>
    /// <param name="notFoundEc">The exception-name for an element that cannot be located.</param>
    /// <param name="siteArgMismatchChecking">Whether checking for the argument-mismatch condition is on at the CALL.</param>
    /// <param name="notFoundRule">The citation the CALL site's edition gives a program that cannot be located, or null for
    /// COBOL-2023's (<see cref="CallSiteRules"/>).</param>
    /// <param name="resourcesRule">The citation the CALL site's edition gives a program whose resources are not available, or null
    /// for COBOL-2023's (<see cref="CallSiteRules"/>).</param>
    /// <param name="recursiveCallRule">The citation the CALL site's edition gives an active program without the RECURSIVE attribute,
    /// or null for COBOL-2023's (<see cref="CallSiteRules"/>).</param>
    [GeneratedCodeCallable]
    public void CallProgram(string name, string? callerPath, CobolArg[] args, CobolArg? returning,
        string notFoundEc = "EC-PROGRAM-NOT-FOUND", bool siteArgMismatchChecking = false,
        string[]? programSpecifiers = null, bool siteSizeTruncationChecking = false, bool asFunction = false, string? notFoundRule = null,
        string? resourcesRule = null, string? recursiveCallRule = null)
    {
        var rules = new CallSiteRules(notFoundRule, resourcesRule, recursiveCallRule);
        if (callerPath is null)
            CallFromHost(name, args, returning, notFoundEc, siteArgMismatchChecking, programSpecifiers, siteSizeTruncationChecking, asFunction,
                rules);
        else
            Activate(name, callerPath, args, returning, notFoundEc, siteArgMismatchChecking, programSpecifiers, siteSizeTruncationChecking,
                asFunction, rules);
    }

    /// <summary>The run unit's outermost activation boundary under A .NET host (docs/conformance
    /// DOC-A.1-167): the host's counterpart of
    /// <see cref="RunOnThisThread"/>. The activation is <see cref="Activate"/>'s, the one §2023:14.9.4.4 GR3 boundary every COBOL
    /// CALL crosses; only §2023:8.4.6.3's outermost-program rule locates the program, because the activator is in no program.
    /// What this arm adds is the run-unit ending: a STOP RUN performs "The operations described in 14.6.11, Normal run unit
    /// termination" and then "Execution of the run unit terminates and control is transferred to the operating system"
    /// (ISO §2023:14.9.42.4 1) and 6)), and a run-unit fatal (<see cref="EndsRunUnitAbnormally"/>) terminates the run unit
    /// abnormally, after which "the runtime system attempts to perform the operations of normal termination as specified in
    /// 14.6.11" and "The operating system shall indicate an abnormal termination of the run unit if such a capability exists
    /// within the operating system" (§2023:14.6.12). Here the host is that system: the run unit performs the §2023:14.6.11 actions
    /// (<see cref="RunUnit.EndForHost"/>), the host's ambient run unit becomes a new one, and the host receives the one
    /// documented <see cref="RunUnitEndedException"/> with the termination status and whether the ending was abnormal,
    /// never the internal <see cref="StopRun"/> or fatal signals, never a process exit (§2023:14.2.3 GR13): the implementor
    /// specifies the mechanisms for a non-COBOL activator).
    /// <para>A <see cref="CobolCallException"/> leaves as itself (the exception contract's item 2): an activation attempt
    /// that failed, or such a condition propagating out of the activated program, which the host may handle and continue in
    /// the same run unit.</para>
    /// <para>The ending is recognized by an exception filter and the epilogue runs after the try statement, never in a catch
    /// block: a catch block runs on top of the stack the condition was thrown from, and a host thread has
    /// only the .NET runtime's stack margin, which the §2023:14.6.11 file closes must not have to share with the deepest
    /// activation of a recursion that exhausted it.</para></summary>
    private void CallFromHost(string name, CobolArg[] args, CobolArg? returning, string notFoundEc,
        bool siteArgMismatchChecking, string[]? programSpecifiers, bool siteSizeTruncationChecking, bool asFunction, CallSiteRules rules)
    {
        Exception? ending = null;
        try
        {
            CollationRuntime.Initialize();   // inside the boundary, as RunOnThisThread does
            _owner.Locale.RefuseAnUnavailableDefault();
            Activate(name, scopePath: null, args, returning, notFoundEc, siteArgMismatchChecking, programSpecifiers,
                siteSizeTruncationChecking, asFunction, rules);
            // §2023:14.9.40.4 GR17 at the host boundary, the one activating site that emits no pickup of its own: the emitted
            // sites ask it after their pickup, ActivationReturnEmitter.EmitActivationReturned.
            _owner.SortFiles.AfterActivationReturn();
        }
        catch (Exception e) when (e is StopRun || EndsRunUnitAbnormally(e)) { ending = e; }
        if (ending is null) return;
        bool abnormal = ending is not StopRun;
        _owner.NoteEnding(ending);   // §2023:14.6.12's file-only ROLLBACK for an abnormal ending (RunUnit.Terminate)
        _owner.EndForHost();
        throw new RunUnitEndedException(abnormal ? RunUnit.ErrorTerminationStatus : _owner.ExitStatus, abnormal, abnormal
            ? AbnormalTerminationReport(ending)
            : $"STOP RUN ended the run unit during the host's activation of '{ExternalizedNames.Form(name)}' (ISO §2023:14.9.42.4 GR6)");
    }

    /// <summary>The §2023:14.9.4.4 GR3 activation boundary every CALL, function activation and host activation crosses
    /// (<see cref="CallProgram"/>, whose parameters it takes).</summary>
    /// <param name="name">The program-name or function-name as the statement gives it.</param>
    /// <param name="scopePath">The path whose §2023:8.4.6.3 scope locates <paramref name="name"/>: the activating program's
    /// (<see cref="CallProgram"/>'s <c>callerPath</c>), or null to locate an outermost unit alone (§2023:8.4.6.3 SR3): for a .NET host,
    /// whose activator is in no program, and for a call through a program-pointer or a function-pointer, whose content is
    /// the address of an outermost program (§2023:13.18.60.4 GR24) or of a function, never a name the
    /// activator's own scope re-resolves.</param>
    /// <param name="args">The arguments in the order of the USING phrase.</param>
    /// <param name="returning">Receives the RETURNING value; null when the caller wants none.</param>
    /// <param name="notFoundEc">The exception-name for an element that cannot be located.</param>
    /// <param name="siteArgMismatchChecking">Whether checking for the argument-mismatch condition is on at the CALL.</param>
    /// <param name="programSpecifiers">The externalized names of the activating element's program-specifiers; null for a
    /// site that checked its arguments when it was compiled.</param>
    /// <param name="siteSizeTruncationChecking">Whether checking for EC-SIZE-TRUNCATION is on at the CALL.</param>
    /// <param name="asFunction">Whether the name is a function's and not a program's.</param>
    /// <param name="rules">The citations the messages give, those of the CALL site's edition.</param>
    /// <remarks>The other parameters are <see cref="CallProgram"/>'s; <paramref name="rules"/> holds its three
    /// citations.</remarks>
    private void Activate(string name, string? scopePath, CobolArg[] args, CobolArg? returning,
        string notFoundEc, bool siteArgMismatchChecking, string[]? programSpecifiers, bool siteSizeTruncationChecking, bool asFunction,
        CallSiteRules rules = default)
    {
        // The ACTIVATING element's EC-EXTERNAL half (§2023:14.8.4.1 / §2023:14.9.4.4 GR3e): the CALL statement guard's
        // checking flags, read here, before this activation's own checking scope opens below. The flags are a
        // saved-and-restored scope, so a failed attempt (NOT-FOUND, RECURSIVE-CALL) leaks nothing into the next
        // statement.
        var excState = _owner.Exceptions;
        int activatingExternalMask = excState.ExternalActivatingMask;
        bool activatingApplyCommit = excState.IsChecked(CheckedCondition.FlowApplyCommit);   // §2023:12.4.6.3.4 GR3/GR4's activating half
        var n = ResolveVisible(name, scopePath, wantFunction: asFunction)
            ?? throw new CobolCallException(
                asFunction
                    ? $"FUNCTION '{ExternalizedNames.Form(name)}': the user-defined function could not be located in the run unit"
                      + $"{Probe.NotLocatedReason(name, wantFunction: true)} (ISO §2023:8.4.3.2.4 GR6b — {notFoundEc})"
                    : $"CALL '{ExternalizedNames.Form(name)}': program not found in the run unit{Probe.NotLocatedReason(name, wantFunction: false)} "
                      + $"({rules.NotFound})",
                notFoundEc);
        // §2023:14.9.4.4 GR3c / §2023:8.4.3.2.4 GR6c: "If the program is located but the resources necessary to
        // execute the program are not available, the EC-PROGRAM-RESOURCES exception condition is set to exist, the program
        // call is not successful". The one resource checked is the stack the activation needs (ActivationStack; Annex A.1
        // items 14 and 89), asked before anything of the activation is set up, so a failed attempt leaves nothing to undo.
        if (!ActivationStack.IsAvailable())
            throw new CobolCallException(
                asFunction
                    ? $"FUNCTION '{n.Name}': the stack the function activation needs {ActivationStack.Exhausted} "
                      + "(ISO §2023:8.4.3.2.4 GR6c — EC-PROGRAM-RESOURCES)"
                    : $"CALL '{n.Name}': the stack the program needs {ActivationStack.Exhausted} ({rules.Resources})",
                "EC-PROGRAM-RESOURCES");
        if (n.Active > 0 && !n.Recursive)
            throw new CobolCallException(
                $"CALL '{n.Name}': program is already active and has no RECURSIVE attribute ({rules.RecursiveCall})",
                "EC-PROGRAM-RECURSIVE-CALL");
        // §2023:14.9.4.4 GR3d and §2023:14.2.3 GR9/GR10's landing at the boundary (ActivationConformance): a refusal leaves
        // nothing of the activation to undo.
        args = ActivationConformance.Admit(n, args, returning, siteArgMismatchChecking, programSpecifiers, siteSizeTruncationChecking);

        ICobolProgram inst;
        bool freshInstance = n.Initial || n.Recursive;
        ICobolProgram? displacedInstance = null;
        if (freshInstance)
        {
            // The registry slot is how contained programs reach their container's instance
            // (ParentInstance), so a nested activation must restore the instance it displaces. Otherwise the depth-2
            // instance would stay in the slot after return, and the contained programs called by the still-running
            // depth-1 activation would alias a dead frame's automatic data (§2023:14.6.2.3.2).
            displacedInstance = n.Instance;
            // INITIAL: initial state on every activation (§2023:14.6.2.3.2), a fresh instance is the initial state
            // (its WS is INITIAL data, §2023:13.5.4 GR2, emitted as instance fields).
            // RECURSIVE (incl. every FUNCTION, §2023:8.6.6): per-activation instance, the instance
            // carries the AUTOMATIC data (LOCAL-STORAGE, §2023:13.6.4 GR1), the formal carriers, and the PERFORM
            // control state (§2023:14.6.2.2), each in initial state per activation; the unit's WORKING-STORAGE is
            // static data (§2023:13.5.4 GR1) in the storage object the factory holds: one copy in last-used state (§2023:14.6.2.3.3)
            // shared across all concurrent and successive activations of this run unit, untouched by this fresh instance.
            // An INITIAL program's contained programs re-initialize too (ISO §2023:11.10.4 GR3). Their CANCEL comes first: a contained program that an abnormally
            // ended activation left with an open file is closed here, and the CLOSE stores its I-O status into a GLOBAL item of its container, which must not be an item of the
            // instance this activation starts in the initial state (§2023:14.6.2.3.2). It also comes before the slot below changes, so a CANCEL that fails leaves nothing
            // to restore; from there to the try whose finally restores the slot nothing raises a condition.
            if (n.Initial) CancelContained(n);
            inst = Create(n, ParentInstance(n), notFoundEc, asFunction, rules);
            n.Instance = inst;   // contained-program factories reach their container through the registry
        }
        else
            inst = n.Instance ??= Create(n, ParentInstance(n), notFoundEc, asFunction, rules);   // cached singleton: last-used state (§2023:14.6.2.3.3)

        n.Active++;
        n.CalledSinceCancel = true;   // §2023:14.9.5.4 GR7: called in this run unit (cleared again by CANCEL)
        // §2023:15.65.4 RV7/r8 frame; a RECURSIVE program or a function is a recursive runtime element (§2023:8.6.6: "Functions and
        // methods are always recursive"), which the frame records for §2023:9.1.18.7's "under the control of" (ModuleStack.AnyRecursive).
        // The frame carries the activation's own facts, and its pop restores the activator's:
        // - the activated element's selector for a nonfatal condition raised at a runtime site (§2023:14.6.13.1.4 #3): the declaratives that qualify are the activated element's (§2023:14.9.49.4 GR3 analyzes "the USE statements
        //   in the source element", GR4 a) "the source element that contains the statement that caused the condition"), so the
        //   callee's own selector, the interface default's "no qualifying declarative" when it has none, displaces the
        //   activator's for the duration of the activation;
        // - its edition, which answers a broken intrinsic argument rule by its own text: a COBOL-85 callee
        //   terminates, a later-edition one raises EC-ARGUMENT-FUNCTION, whoever activated it;
        // - the activating half of §2023:14.8.4.1 / §2023:14.9.4.4 GR3e, captured before resolution, as the activated element's
        //   activator mask for its ExternalTable.Describe gate, so a nested activation never sees its activator's;
        // - the activating element's EC-FLOW-APPLY-COMMIT checking (§2023:12.4.6.3.4 GR3/GR4).
        // The exception-checking PERFORM's WHEN frames need nothing here: this push is their boundary
        // (PerformFrameStack.RunTopFrame stops at a frame another activation pushed).
        _owner.Modules.Push(n.Name, n.Outermost.Name, n.Container is not null, n.Recursive || n.IsFunction,
            new ActivationContext(inst, inst.Edition, activatingExternalMask, activatingApplyCommit));
        var exc = excState;
        // The ambient checking flags are per SOURCE TEXT, not per run unit: §2023:7.3.25.4 GR6 enables
        // checking "for the procedure division statements and procedure division headers that follow in the
        // compilation group", so the activated element's statements start from all-off and each sets only what
        // its own line enables. The activator's flags, standing because this CALL (or function activation, which
        // comes through here too) runs inside its statement guard, are saved and handed back on return. Taken
        // BEFORE GR3e: its EC-EXTERNAL checks read the latched masks above, never these flags.
        var savedChecking = exc.PushAllCheckingOff();
        // The RETURN-CODE register (a nonstandard extension, docs/conformance §3.2) belongs to an outermost program and the programs it contains. An outermost
        // program starts with zero, and what it leaves is the activator's when it returns from a CALL without RETURNING: a CALL with RETURNING and a function
        // have a result of their own, and the activator's register keeps its value. An activation that is not successful changes nothing.
        // §2023:14.9.4.4 GR3e→GR3g: the activation boundary, and the one place that knows which side of it a
        // failure came from. GR3e's external-conformance check is an activation-attempt step ("the program
        // call is not successful"), so it runs here, before the transfer, and its raise stays attributable to
        // this CALL's GR3h. Everything inside inst.Call is GR3g's "control is transferred to the called
        // program", so a CobolCallException escaping it is marked: GR3i then makes every enclosing CALL site
        // ignore its own ON EXCEPTION phrase and leave the condition to §2023:14.6.13.1, so a callee's unhandled
        // failure never runs the activator's imperative-statement-1 and is never swallowed there.
        bool transferred = false, returned = false, rangeTerminated = false;
        try
        {
            // GR3e: pre-transfer; inside the try so the finally still balances. An activating element that checks nothing leaves only the
            // registration, which the run unit needs once: the descriptions are constants of the element.
            if (activatingExternalMask != 0 || !n.ExternalsDescribed)
            {
                inst.DescribeExternals();
                n.ExternalsDescribed = true;
            }
            transferred = true;         // GR3g: control is transferred to the called program
            long activatorReturnCode = _owner.ReturnCode;
            if (n.Container is null) _owner.ReturnCode = 0;
            inst.Call(args, returning);
            returned = true;
            // A program whose header has no RETURNING item gives a CALL that asks for one its RETURN-CODE, the only value it has (Micro Focus' and GnuCOBOL's rule): the
            // standard has no such CALL (§2023:14.8.3.1), and a site that checks EC-PROGRAM-ARG-MISMATCH has refused it. The site makes the MOVE
            // (RunUnit.ResultIsReturnCode); an item that can hold no number leaves the value in the activator's register, as a CALL that asks for no result does.
            bool givesReturnCode = !asFunction && n.Returning is null && returning is not null;
            if (n.Container is null && !givesReturnCode && (asFunction || returning is not null)) _owner.ReturnCode = activatorReturnCode;
            _owner.OfferReturnCode(givesReturnCode, n.Container is null ? activatorReturnCode : _owner.ReturnCode);
            // No §2023:14.9.40.4 GR17 question here. A USE procedure of the activated element that ended in
            // EXIT PROGRAM or GOBACK while a SORT whose range activated it is active terminates that SORT in the
            // activator (SortFileTable.AfterActivationReturn) - but only AFTER the activator has taken what the return
            // staged: a GOBACK ... RAISING condition is raised in the activating element "after the result, if any, of the
            // activated element is returned" (§2023:14.9.18.4 GR1b), by the pickup the activating statement emits. Asked
            // here, the termination would leave before that pickup could run, and the staged condition would be raised at the
            // activator's next, unrelated activation. Every emitted activating site (ActivationReturnEmitter.EmitActivationReturned, the one
            // tail of the CALL and INVOKE lanes) asks it after its pickup; the host boundary asks it below.
        }
        // The CLR compiles the program's statements where they are first executed, so what they name that a deployed module does not have is reported here, before the first of them:
        // the program's code cannot be loaded, which is Create's answer.
        catch (Exception e) when (transferred && CodeLoadFaults.IsAnotherVersion(e) && !CodeLoadFaults.HasStatements(inst.GetType()))
        {
            throw NotLoaded(n, e, notFoundEc, asFunction, rules);
        }
        // A filter, never a catch-and-rethrow. A catch block runs on top of the stack the condition
        // was thrown from, so a `throw;` inside it starts a NESTED dispatch there: a condition crossing N activation
        // boundaries stacked N dispatches, and the EC-PROGRAM-RESOURCES of a recursion that had used the stack overflowed
        // it again on the way out. The filter marks the condition during the dispatch's first pass (innermost
        // boundary first) and declines it, so it passes through untouched.
        catch (CobolCallException cx) when (transferred && MarkBoundaryCrossing(cx))
        {
            throw new System.Diagnostics.UnreachableException("MarkBoundaryCrossing declines every condition");
        }
        // §2023:14.9.40.4 GR17: a USE procedure invoked while a format 1 SORT is active did not complete
        // normally, and this activation is in the terminated SORT's range (GR10/GR13, "all statements that are executed
        // as the result of a transfer of control in the range"), so it ends with it: the signal passes through to the
        // SORT statement's landing. Noted by a declining filter, as above, so the INITIAL program's implicit CANCEL
        // in the finally still runs for an activation that ended this way.
        catch (SortTerminationSignal) when (SortTerminationSignal.EndsActivation(ref rangeTerminated))
        {
            throw new System.Diagnostics.UnreachableException("EndsActivation declines every signal");
        }
        finally
        {
            n.Active--; _owner.Modules.Pop();
            exc.RestoreChecking(savedChecking);
            if (freshInstance)
            {
                // The fresh instance dies with its activation: the storage it owned (an INITIAL program's items, "An
                // initial item persists while the program is in active state", and a RECURSIVE one's LOCAL-STORAGE)
                // has ended (ISO §2023:8.6.4), so a pointer taken into it is not a valid address.
                inst.EndStorage(StorageEnd.ActivationEnded);
                n.Instance = displacedInstance;   // see above
            }
            if (n.Initial && (returned || rangeTerminated)) EndInitialActivation(n, inst);
        }

        // No boundary default here. A condition the callee staged with GOBACK / EXIT
        // PROGRAM … RAISING names this activation's activator (ExceptionEngine, the staged slot carries the
        // ModuleStack identity), so only a pickup emitted in the activating element can take it, and an activator
        // that emitted none never has it raised, §2023:14.9.18.4 GR1b for an unchecked activator.
    }

    /// <summary>Create the instance of <paramref name="n"/>'s program (its <c>Factory</c>) for an activation. The CLR loads a
    /// program's class and the assemblies it depends on lazily, so a class or a dependency that cannot be loaded or initialized
    /// surfaces here, as the CLR's own exception, however early the module's registrar ran. A program whose code cannot be loaded
    /// is not located (§2023:14.9.4.4 GR3 b; docs/conformance DOC-A.1-14 / -89 take GnuCOBOL's answer for a module that cannot be
    /// loaded, and GR3 c)'s checked resources are the implementor's), so it is EC-PROGRAM-NOT-FOUND (EC-FUNCTION-NOT-FOUND for a
    /// function, §2023:8.4.3.2.4 GR6b with the loader's message, the activation not successful, never an escaping fatal of another
    /// kind and never one that depends on when the CLR happened to load the assembly). An
    /// exception the program's own code throws while it executes is not one of these and keeps its own meaning.</summary>
    private static ICobolProgram Create(ProgramNode n, ICobolProgram? parent, string notFoundEc, bool function, CallSiteRules rules)
    {
        try
        {
            var instance = n.Factory(parent);
            n.InstanceType = instance.GetType();
            return instance;
        }
        catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e)) { throw NotLoaded(n, e, notFoundEc, function, rules); }
    }

    private static CobolCallException NotLoaded(ProgramNode n, Exception e, string notFoundEc, bool function, CallSiteRules rules) => new(
        function
            ? $"FUNCTION '{n.Name}': the code of the user-defined function could not be loaded: {CodeLoadFaults.FaultText(e)} "
              + $"(ISO §2023:8.4.3.2.4 GR6b — {notFoundEc})"
            : $"CALL '{n.Name}': the code of the program could not be loaded: {CodeLoadFaults.FaultText(e)} ({rules.NotFound})",
        notFoundEc);

    /// <summary>The end of an INITIAL program's activation, on return, or when the range of a terminated format 1 SORT
    /// that activated it ends (§2023:14.9.40.4 GR17), whose activation always starts from a fresh instance,
    /// so the one that ends must not keep its files open.</summary>
    private void EndInitialActivation(ProgramNode n, ICobolProgram inst)
    {
        // "If the program … is an initial program, an implicit CANCEL statement referencing that program is
        // executed upon return" (ISO §2023:14.9.18.4 GR2): close its files (§2023:14.9.5.4 GR9), cascade (GR4), drop state.
        // No `Active == 0` guard is needed: an INITIAL program is never recursive (§2023:11.10.3 SR5 forbids
        // the INITIAL clause under a recursive container, so the attribute §2023:11.10.4 GR4 hands down never reaches
        // one, and SR6/0886 keep the two attributes apart in a single program) hence it can never return
        // while an outer activation of itself is running.
        inst.CloseFiles();
        CancelContained(n);
        _reportsNotTerminated = 0;   // an INITIAL program's return is no statement whose checking could raise it
        n.Instance = null;
        n.CalledSinceCancel = false;   // §2023:14.9.18.4 GR2 IS a CANCEL: the unit is "at present canceled",
                                       // so a later explicit CANCEL is GR7's no-op
    }

    /// <summary>Mark a <see cref="CobolCallException"/> leaving the called program across its activation boundary
    /// (<see cref="CallProgram"/>'s exception filter), and decline it: always false. GR3d: a formal the
    /// activated element could not adopt is this attempt's failure, so the mark is consumed and the next boundary out sees
    /// an ordinary propagated condition. Otherwise the condition escaped the called program's execution, and §2023:14.9.4.4
    /// GR3i makes every enclosing CALL site ignore its ON EXCEPTION phrase.</summary>
    private static bool MarkBoundaryCrossing(CobolCallException cx)
    {
        if (cx.RaisedAtAdoption) cx.RaisedAtAdoption = false;
        else cx.ControlTransferred = true;
        return false;
    }

    /// <summary>Execute a CALL through a program-pointer (ISO §2023:14.9.4.3 SR1, identifier-1 references a
    /// program-pointer item; §2023:14.9.4.4 GR3, the item "contains the location of the program being called").
    /// A NULL pointer has no program to call: §2023:14.9.4.4's "invalid program address" execution is undefined,
    /// this implementation defines it as the EC-PROGRAM-NOT-FOUND loud failure (never a silent no-op). The
    /// held name is an outermost program's identity (§2023:13.18.60.4 GR24: "For a COBOL program, the address is for an
    /// outermost program"; <see cref="ProgramAddresses.EntryOf"/> forms it from the outermost table alone), so the activation locates it by
    /// the outermost table alone (§2023:8.4.6.3 SR3, <see cref="Activate"/> with no scope path). Asked through the activator's scope, a program
    /// it contains, the activator itself or a COMMON program of the same name would shadow the outermost program the pointer
    /// addresses, and a different program would run.</summary>
    /// <param name="target">The pointer's content.</param>
    /// <param name="args">The arguments in the order of the USING phrase.</param>
    /// <param name="returning">Receives the RETURNING value; null when the caller wants none.</param>
    /// <param name="siteArgMismatchChecking">Whether checking for the argument-mismatch condition is on at the CALL.</param>
    /// <param name="programSpecifiers">As <see cref="CallProgram"/>'s.</param>
    /// <param name="siteSizeTruncationChecking">As <see cref="CallProgram"/>'s.</param>
    /// <param name="notFoundRule">The citation the CALL site's edition gives a program that cannot be located, or null for
    /// COBOL-2023's (<see cref="CallSiteRules"/>).</param>
    /// <param name="resourcesRule">The citation the CALL site's edition gives a program whose resources are not available, or null
    /// for COBOL-2023's (<see cref="CallSiteRules"/>).</param>
    /// <param name="recursiveCallRule">The citation the CALL site's edition gives an active program without the RECURSIVE attribute,
    /// or null for COBOL-2023's (<see cref="CallSiteRules"/>).</param>
    /// <param name="pointerNullRule">The citation the CALL site's edition gives a program-pointer holding NULL, or null for
    /// COBOL-2023's (<see cref="CallSiteRules"/>).</param>
    [GeneratedCodeCallable]
    public void CallPointer(ProgramPointer target, CobolArg[] args, CobolArg? returning,
        bool siteArgMismatchChecking = false, string[]? programSpecifiers = null, bool siteSizeTruncationChecking = false,
        string? notFoundRule = null, string? resourcesRule = null, string? recursiveCallRule = null, string? pointerNullRule = null)
    {
        var rules = new CallSiteRules(notFoundRule, resourcesRule, recursiveCallRule, pointerNullRule);
        // §2023:14.9.4.4 GR3b names two distinct conditions and the NULL case is the FIRST of them: "If the data item
        // referenced by identifier-1 contains the predefined address NULL, the EC-PROGRAM-PTR-NULL exception
        // condition is set to exist. If the program cannot be located or identifier-1 references a zero-length
        // item, the EC-PROGRAM-NOT-FOUND exception condition is set to exist." This site raises EC-PROGRAM-PTR-NULL for NULL, not
        // EC-PROGRAM-NOT-FOUND, so a `USE AFTER EXCEPTION CONDITION EC-PROGRAM-PTR-NULL` declarative
        // can select it. (GR3g's "invalid program address … undefined" governs a NON-null bad address, not
        // NULL.) Table 13: Fatal.
        if (target.IsNull)
        {
            throw new CobolCallException(
                $"CALL through a NULL program-pointer: the pointer contains the predefined address NULL ({rules.PointerNull})",
                "EC-PROGRAM-PTR-NULL");
        }
        Activate(target.Name!, scopePath: null, args, returning, "EC-PROGRAM-NOT-FOUND", siteArgMismatchChecking,
            programSpecifiers, siteSizeTruncationChecking, asFunction: false, rules);
    }

    /// <summary>Activate the function a FUNCTION-POINTER holds, a function-identifier written with
    /// function-pointer-name-1 (ISO §2023:8.4.3.2), the consumer of a SET Format 8 pointer. §2023:8.4.3.2.4
    /// GR6c: "If function-pointer-name-1 is specified, the runtime system attempts to execute the function at the
    /// address pointed to by function-pointer-name-1. If function-pointer-name-1 is NULL, the EC-FUNCTION-PTR-NULL
    /// exception condition is set to exist, no function is activated" (Table 13: Fatal). A non-NULL pointer holds
    /// the function's externalized name (<see cref="FunctionPointer"/>), so the activation is the same function
    /// activation a function-prototype reference takes (<see cref="Activate"/> with GR6b's EC-FUNCTION-NOT-FOUND as the
    /// locate-miss name) never a second lookup path, located as the program-pointer twin <see cref="CallPointer"/> locates
    /// its program: by the outermost table alone, since the pointer holds an address, not a name the activator's scope
    /// re-resolves.</summary>
    /// <param name="target">The pointer's content.</param>
    /// <param name="args">The arguments, in order.</param>
    /// <param name="returning">Receives the function's value.</param>
    /// <param name="siteArgMismatchChecking">Whether checking for the argument-mismatch condition is on at the
    /// reference.</param>
    [GeneratedCodeCallable]
    public void CallFunctionPointer(FunctionPointer target, CobolArg[] args,
        CobolArg? returning, bool siteArgMismatchChecking = false)
    {
        if (target.IsNull)
        {
            throw new CobolCallException(
                "function-identifier through a NULL function-pointer: the pointer contains the predefined address "
                + "NULL, so no function is activated (ISO §2023:8.4.3.2.4 GR6c — EC-FUNCTION-PTR-NULL)",
                "EC-FUNCTION-PTR-NULL");
        }
        Activate(target.Name!, scopePath: null, args, returning, "EC-FUNCTION-NOT-FOUND", siteArgMismatchChecking,
            programSpecifiers: null, siteSizeTruncationChecking: false, asFunction: true);
    }

    /// <summary>
    /// Execute one CANCEL target (ISO §2023:14.9.5): a zero-length name is a no-op (GR12); a name not in the run unit
    /// is a no-op (the never-made-available case); an active program raises (GR5, EC-PROGRAM-CANCEL-ACTIVE, the
    /// program is not canceled); otherwise contained programs cancel in reverse source order (GR4), the
    /// program's open file connectors close implicitly (GR9, no optional phrases, no USE procedures), and the
    /// next CALL finds the program in its initial state (GR3). EXTERNAL data is untouched (GR8). A never-called
    /// or already-canceled program is a no-op (GR7).
    /// </summary>
    /// <param name="name">The program-name as the statement gives it.</param>
    /// <param name="callerPath">As <see cref="CallProgram"/>'s: <c>null</c> for a .NET host, whose CANCEL locates only an
    /// outermost program (§2023:8.4.6.3).</param>
    /// <param name="refusesEveryActiveProgram">Which edition's GR5 the CANCEL statement obeys
    /// (<see cref="DialectBehavior.CancelRefusesEveryActiveProgram"/>, folded where the statement is compiled): true from
    /// 2002, where the program "shall not be in the active state"; false at 85, where §1985:X.5.3.4 GR5 forbids only a
    /// program "that has been called and has not yet executed an EXIT PROGRAM statement", so the run unit's active main
    /// program, which was never called, is GR8's no-action case. A .NET host's CANCEL is no COBOL
    /// statement of any edition and passes true.</param>
    [GeneratedCodeCallable]
    public void Cancel(string name, string? callerPath, bool refusesEveryActiveProgram)
    {
        string n = ExternalizedNames.Form(name);
        if (n.Length == 0) return;   // §2023:14.9.5.4 GR12
        // GR7: a name not located in the run unit is no action, so the sibling-module probe must not run
        // (it loads assemblies, fires registrars/static resets, and caches the miss, suppressing a later
        // CALL's legitimate probe); and a FUNCTION name is not a program-name (§2023:8.4.6.3).
        var node = ResolveVisible(n, callerPath, wantFunction: false, probe: false);
        if (node is null) return;
        _reportsNotTerminated = 0;
        try { CancelNode(node, refusesEveryActiveProgram); }
        catch { _reportsNotTerminated = 0; throw; }
        RaiseReportsNotTerminated();
    }

    /// <summary>How many of the implicit CLOSE statements the CANCEL in progress executed (§2023:14.9.5.4 GR9) closed a file with
    /// an active report (§2023:14.9.6.4 GR5), each noted by the emitted <c>CloseFiles</c> through <see cref="NoteReportNotTerminated"/>.
    /// The condition is the CANCEL statement's, raised once the CANCEL is complete.</summary>
    private int _reportsNotTerminated;

    /// <summary>The implicit CLOSE of a cancelled (or returning INITIAL) program completed on a file with an active report: GR5
    /// "the CLOSE statement for that file is completed and the EC-REPORT-NOT-TERMINATED exception condition is set to exist"
    /// (§2023:14.9.6.4). The program being cancelled has no statement whose checking could say whether the condition is checked, so
    /// the raise waits for the statement that executes the CLOSE (<see cref="RaiseReportsNotTerminated"/>).</summary>
    [GeneratedCodeCallable]
    public void NoteReportNotTerminated() => _reportsNotTerminated++;

    /// <summary>Raise EC-REPORT-NOT-TERMINATED once per noted implicit CLOSE, under the checking the executing statement set
    /// (<see cref="CheckedCondition.ReportNotTerminated"/>): the CANCEL's, whose declaratives run (§2023:14.6.13.1.4 #3).
    /// Each condition is one implicit CLOSE statement, so a declarative that completes normally runs once per noted close; a
    /// RESUME NEXT STATEMENT leaves the CANCEL (§2023:14.9.33.4 GR2a) and the notes still owed are dropped, the files being closed
    /// already.</summary>
    private void RaiseReportsNotTerminated()
    {
        try
        {
            while (_reportsNotTerminated > 0)
            {
                _reportsNotTerminated--;
                _owner.Exceptions.RaiseIfEnabled(CheckedCondition.ReportNotTerminated, "a file is closed while an associated report is active (ISO §2023:14.9.6.4 GR5)");
            }
        }
        finally { _reportsNotTerminated = 0; }
    }

    private void CancelNode(ProgramNode n, bool refusesEveryActiveProgram)
    {
        if (refusesEveryActiveProgram ? n.Active > 0 : n.Active > (n.MainActive ? 1 : 0))
            throw new CobolCallException(
                refusesEveryActiveProgram
                    ? $"CANCEL '{n.Name}': program is active (ISO §2023:14.9.5.4 GR5 — EC-PROGRAM-CANCEL-ACTIVE; not canceled)"
                    : $"CANCEL '{n.Name}': program has been called and has not executed an EXIT PROGRAM statement "
                      + "(§1985:X.5.3.4 GR5 — EC-PROGRAM-CANCEL-ACTIVE; not canceled)",
                "EC-PROGRAM-CANCEL-ACTIVE");
        // GR7: "has not been called in this run unit or has been called and is at present canceled": no
        // action, the whole body. The predicate is modeled, never derived from Instance nullness (a returned
        // RECURSIVE activation restores a NULL slot while run-state remains) and never from the registry (a
        // never-called unit's connectors were never registered, so the transient close below would ask for
        // names the registry cannot hold).
        if (!n.CalledSinceCancel) return;
        for (int i = n.Children.Count - 1; i >= 0; i--)   // GR4: contained programs, REVERSE source order
            CancelNode(n.Children[i], refusesEveryActiveProgram);
        // GR9, implicit CLOSE of every open internal file connector, even with no cached instance: a
        // RECURSIVE activation restores a NULL slot on return while its connectors persist (and stay open)
        // in the run-unit registry, so a close gated on the instance would leak the OS handle and the post-CANCEL
        // reopen would answer '30'. A transient factory instance supplies the emitted CloseFiles
        // surface; its construction runs field initializers only. The implicit CLOSE stores each file's I-O status into
        // its FILE STATUS item, which can be a GLOBAL item of a container, reached through the parent
        // chain, so the chain is never broken: a container with no live instance (a RECURSIVE container whose
        // activation's finally restored its slot to null) is supplied transiently the same way (InstanceForClose).
        InstanceForClose(n).CloseFiles();
        // §2023:8.6.4: a static item persists to "the execution of a CANCEL statement of a program that directly or
        // indirectly contains the items", the instance's storage ends here (contained programs already did, above),
        // and a pointer taken into it is not a valid address of storage (§2023:8.6.5; §2023:13.18.5.4 GR4).
        n.Instance?.EndStorage(StorageEnd.Cancelled);
        n.Instance = null;   // GR3, the next CALL finds the initial state (GR8: the external store untouched)
        // A RECURSIVE unit's WS is static data in the unit's storage object (§2023:13.5.4 GR1), dropping the instance does not
        // touch it; its reset reassigns every static WS field/index cell to its initializer
        // so the next CALL finds the §2023:14.6.2.3.2 initial state (GR3; also case 2, an INITIAL container's
        // activation cascades here via CancelContained). EXTERNAL data stays untouched (GR8: it lives on
        // the run unit's ExternalTable, never in this object).
        // Outside the instance check: the activation-slot restore leaves the cached
        // instance NULL once every activation of a recursive unit has returned, so the GR3 reset must not hide
        // behind it, a dangling depth-1 instance would mask it (recursive_ws's CANCEL
        // then re-call would find WS-CTR=03 where §2023:14.9.5.4 GR3 derives 0). On a never-called unit the reset is an
        // idempotent no-op, so GR7's no-op posture is preserved.
        n.StaticReset?.Invoke();
        n.CalledSinceCancel = false;   // GR7: "at present canceled": the next CANCEL is a no-op
    }

    /// <summary>The implicit CANCEL of an INITIAL program's contained programs (§2023:11.10.4 GR3, §2023:14.9.18.4 GR2). No
    /// contained program is active when its INITIAL container is entered or returns, so GR5's two editions agree here and
    /// the 2002 test is asked.</summary>
    private void CancelContained(ProgramNode n)
    {
        for (int i = n.Children.Count - 1; i >= 0; i--) CancelNode(n.Children[i], refusesEveryActiveProgram: true);
    }

    /// <summary>The instance a CANCEL's implicit CLOSE runs on: the live one, or a transient factory instance whose parent
    /// chain is completed the same way, so the emitted CloseFiles can store into a container's GLOBAL FILE STATUS item that
    /// lives in a container further out.</summary>
    private ICobolProgram InstanceForClose(ProgramNode n) =>
        n.Instance ?? n.Factory(n.Container is { } parent ? InstanceForClose(parent) : null);

    private ICobolProgram? ParentInstance(ProgramNode n) =>
        n.Container is { } p
            ? p.Instance ?? throw new CobolCallException(
                $"internal: contained program '{n.Name}' activated while its container is not instantiated")
            : null;

    /// <summary>
    /// Resolve a CALL/CANCEL program-name from the calling program per ISO §2023:8.4.6.3. The name matched is the
    /// externalized one (<see cref="ProgramNode.CallName"/>): §2023:14.9.4.4 GR3b makes literal-1 "the program-name of the
    /// program being called, as described in 8.3.2.2, User-defined words", and §2023:8.3.2.2 GRL2.2 makes an AS phrase's
    /// literal that name. Without an AS phrase CallName is Name. The scope arms: (1) a program directly
    /// contained in the caller; (2) the caller itself when RECURSIVE (self-call); (3) a COMMON program contained
    /// in a (transitive) container of the caller, except from within that COMMON program or its containees
    /// unless it is recursive; (4) an outermost program of the run unit (callable from anywhere).
    /// </summary>
    private ProgramNode? ResolveVisible(string? name, string? callerPath, bool wantFunction = false, bool probe = true)
    {
        // §2023:8.4.6.3's FIRST paragraph scopes PROGRAM-names to CALL/CANCEL/program-address/end-marker, and a
        // FUNCTION-ID's name is a function-name, never a program-name, so a program lookup must not see a
        // registered function (CANCEL of a UDF name would re-initialize its statics) and a
        // function lookup (the EC-FUNCTION-NOT-FOUND callers) must not see a program. One discriminator per arm.
        string target = ExternalizedNames.Form(name);
        if (target.Length == 0) return null;
        var caller = _catalog.Find(callerPath);

        // Rules 1 to 3, with the COMMON exception, are ProgramNameScope's, shared with the bind-time scope the
        // listing and AS NESTED read. An outermost program that calls itself reaches itself by arm 4 too.
        if (caller?.Outermost.ContainedByName is { } contained && contained.TryGetValue(target, out var named) && named.IsFunction == wantFunction
            && ProgramNameScope.ArmReaching(caller, named, static n => n.Container, static (outer, inner) => outer.Contains(inner), static n => n.Recursive, static n => n.Common) is not null)
            return named;
        if (_catalog.Outermost(target, wantFunction) is { } outermost) return outermost;     // arm 4: outermost programs (§2023:8.4.6.3 SR3)

        // Arm-4 fallthrough: the run unit may be composed of separately compiled modules ("a run unit contains
        // one or more runtime modules", ISO §2023:14.6.1; §2023:14.9.4.4 GR3b, the runtime system "attempts to locate"
        // the called program; the locating mechanics beyond the §2023:8.4.6.3 name scope are implementor-defined).
        // Probe the application directory for a sibling compiled module named after the program, register it through
        // its one registration member, and retry arm 4 once.
        return probe ? Probe.Outermost(target, wantFunction) : null;
    }
}
