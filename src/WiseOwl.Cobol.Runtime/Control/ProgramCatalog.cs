// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ THE RUN UNIT'S PROGRAM CATALOG (DESIGN-external-repository §11.2): every registered program and
/// function unit by its path, the OUTERMOST ones by their externalized names, and the set of modules registered, filled only
/// by <see cref="RegisterModule"/> (a module whole, or not at all) and read by <see cref="ProgramTable"/>'s activation, CANCEL
/// and pointer entries. <see cref="ProgramTable.Register"/> and <see cref="ProgramTable.RegisterModule"/> are the run unit's
/// public entries for it.</summary>
internal sealed class ProgramCatalog(RunUnit owner)
{
    private readonly Dictionary<string, ProgramNode> _byPath = new(ExternalizedNames.Comparer);
    /// <summary>The run unit's OUTERMOST programs and functions by <see cref="ProgramNode.CallName"/> (§2023:8.4.6.3 SR3, the
    /// outermost-program rule; one dictionary per kind: a program-name is not a function-name, §2023:8.4.6.3's first paragraph),
    /// filled where <see cref="RegisterModule"/> commits a module's nodes and never otherwise (DESIGN-external-repository §11.2).
    /// The outermost lookup, <see cref="ProgramTable.EntryOf"/> and <see cref="ProgramTable.FunctionAddressOf"/> are lookups,
    /// not scans of every registered unit.</summary>
    private readonly Dictionary<string, ProgramNode> _programs = new(ExternalizedNames.Comparer);
    private readonly Dictionary<string, ProgramNode> _functions = new(ExternalizedNames.Comparer);
    /// <summary>The run unit's ONE module-registration set (DESIGN-external-repository §11.2): the registrar full
    /// name of every module registered into it, by whatever route (the emitted <c>Main</c>, the sibling-module probe,
    /// a host). <see cref="RegisterModule"/> is its only writer.</summary>
    private readonly HashSet<string> _modules = new(StringComparer.Ordinal);
    /// <summary>The registrar full name of every module whose version was accepted, with that of every module its code names a
    /// type of (<see cref="Admit"/>): a registered module, and one reached only through its classes and interfaces, which is
    /// never registered.</summary>
    private readonly HashSet<string> _admitted = new(StringComparer.Ordinal);
    /// <summary>The running <see cref="Admit"/> walk, or null when none runs: while it is not null, a module's
    /// <see cref="RegisterModule"/> asks for its admission alone.</summary>
    private AdmissionWalk? _admitting;

    /// <summary>One walk over a module and the modules whose types it names, in turn: the registrar full names it has reached, and
    /// each module that is not found or cannot be loaded, with the module that names it.</summary>
    private sealed class AdmissionWalk
    {
        public HashSet<string> Modules { get; } = new(StringComparer.Ordinal);
        public List<(System.Reflection.Assembly Requirer, Exception Report)> Missing { get; } = [];
        /// <summary>What names the types each module's code names in another module, to be called when every absent module has its stand-in: a type may derive from an absent one.</summary>
        public List<Action> Types { get; } = [];
    }
    /// <summary>The module <see cref="RegisterModule"/> is registering now, and the nodes its registrar has
    /// registered so far: committed together, or not at all.</summary>
    private (string Module, List<ProgramNode> Nodes, Dictionary<string, ProgramNode> ByPath)? _staging;

    /// <summary>The OUTERMOST program (<paramref name="function"/> false) or function named <paramref name="callName"/>, as
    /// its externalized name is folded, or null.</summary>
    public ProgramNode? Outermost(string callName, bool function) =>
        (function ? _functions : _programs).GetValueOrDefault(callName);

    /// <summary>The unit registered under <paramref name="path"/>, or null (also for a null path).</summary>
    public ProgramNode? Find(string? path) => path is not null && _byPath.TryGetValue(path, out var n) ? n : null;

    /// <summary>The unit registered under <paramref name="path"/>, which must be registered.</summary>
    public ProgramNode At(string path) => _byPath[path];

    /// <summary>The unit that directly contains <paramref name="n"/>, or null for an outermost unit.</summary>
    public ProgramNode? ParentOf(ProgramNode n) => Find(n.ParentPath);

    /// <summary>The outermost (top-level) program-id name of a node's compilation-unit containment chain
    /// (ISO §2023:15.65.4 RV7 — MODULE-NAME CURRENT). Equals the node's own name for a top-level program.</summary>
    public string OutermostName(ProgramNode n)
    {
        var top = n;
        for (var p = ParentOf(top); p is not null; p = ParentOf(top)) top = p;
        return top.Name;
    }

    /// <inheritdoc cref="ProgramTable.Register"/>
    public void Register(
        string path, string name, string? parentPath,
        bool initial, bool common, bool recursive,
        Func<ICobolProgram?, ICobolProgram> factory,
        Action? staticReset, int formalCount, int requiredCount, bool argMismatchChecking,
        bool isFunction, string? externalizedName, BoundaryItem? returning, BoundaryItem[]? formals)
    {
        // RegisterModule is the only writer of the registration set (DESIGN-external-repository §11.2): a unit is
        // registered only by its module's registrar, inside the module's staging, so a module is registered whole or
        // not at all, and never twice.
        var (module, staged, stagedByPath) = _staging
            ?? throw new InvalidOperationException(
                $"program {name} registered outside ProgramTable.RegisterModule: a module registers only through its "
                + "__CobolModule.EnsureRegistered() (kb/Work PB2097)");
        var node = new ProgramNode
        {
            Path = path, Name = name, CallName = ExternalizedNames.Form(externalizedName ?? name), ParentPath = parentPath,
            Module = module,
            Initial = initial, Common = common, Recursive = recursive, Factory = factory,
            FormalCount = formalCount, RequiredCount = requiredCount, ArgMismatchChecking = argMismatchChecking,
            Returning = returning, Formals = formals,
            StaticReset = staticReset, IsFunction = isFunction,
        };
        // A path is one unit's (OutermostPath / ContainedPath are injective), so a second unit under a path the module
        // already staged is a compiler defect: LOUD, never a silent replacement.
        if (stagedByPath.ContainsKey(path))
            throw new InvalidOperationException(
                $"program {name} registered under the path '{path}', which module {module} already registered (kb/Work PB2843)");
        if (parentPath is not null)
        {
            // A containee whose container is unregistered would SILENTLY drop out of the GR4 cancel cascade
            // and the ParentInstance chain — the registrar emits containers first, so this is a compiler
            // defect and LOUD. A container is in its containee's own module (one source element).
            if (!stagedByPath.TryGetValue(parentPath, out var parent))
                throw new InvalidOperationException(
                    $"program {name} registered before its container {parentPath} — the registrar emits containers first (kb/Work PB154)");
            parent.Children.Add(node);
        }
        stagedByPath.Add(path, node);
        staged.Add(node);
    }

    /// <summary>The rule a module that cannot be registered cites, in the edition of the element whose CALL probed for it: a sibling module is registered on the first CALL that names one of its programs, inside that CALL's activating
    /// element, so a COBOL-85 caller is answered by §1985:X.5.2.4 GR3 ("the program specified by the CALL statement cannot be made
    /// available for execution at that time") and every later one by the CALL rule that sets EC-PROGRAM-NOT-FOUND.</summary>
    private string NotLocatedRule => owner.Exceptions.EditionRule("§1985:X.5.2.4 GR3", "ISO §2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND");

    /// <inheritdoc cref="ProgramTable.RegisterModule(string, string, int, Action, Action[], Action[])"/>
    public void RegisterModule(string registrar, string runtimeVersion, int callAbi, Action register, Action[] references, Action[] types)
    {
        if (_admitting is { } running)
        {
            Admit(running, registrar, runtimeVersion, callAbi, references, types);
            return;
        }
        if (_modules.Contains(registrar)) return;
        // The walk's modules are admitted together, when it ends: modules may name each other's classes, so one that was
        // accepted on the way to a refused one is not accepted yet.
        var walk = _admitting = new AdmissionWalk();
        try { Admit(walk, registrar, runtimeVersion, callAbi, references, types); }
        finally { _admitting = null; }
        // A module that is not deployed, or cannot be loaded, has no version to refuse, and only a statement that executes one of its methods needs it
        // (ISO §2023:14.9.23.4 GR7b): from here on the CLR finds its stand-in. An application that composes its run unit itself
        // was linked with every module it names (DESIGN-external-repository §15.5), and the switch removes this code from it.
        if (RuntimeFeatures.DynamicProbe)
        {
            var module = register.Method.Module.Assembly;
            string? problem = Unusable(walk, module, out bool apart);
            if (problem is null && apart) problem = ModuleStandIns.RegisterApart(module, registrar);
            if (problem is not null)
                throw new CobolCallException($"module {registrar} cannot run in this run unit: {problem} ({NotLocatedRule})", "EC-PROGRAM-NOT-FOUND");
            if (apart) return;   // the same module, registered in the load context that has what it needs
        }
        _admitted.UnionWith(walk.Modules);
        if (_staging is { } busy)
            throw new InvalidOperationException(
                $"module {registrar} registered while module {busy.Module} is registering: a registrar registers only its own units");
        try { Commit(registrar, Stage(registrar, register)); }
        // EVERY registrar fault is the CALL's own condition (DESIGN-external-repository §11.2): "If the program cannot be
        // located" (ISO §2023:14.9.4.4 GR3b) sets EC-PROGRAM-NOT-FOUND, and a program is located when it is registered in the run
        // unit (docs/CONFORMANCE.md DOC-A.1-14 / -89), which a faulting registrar never achieves: Commit registers nothing of
        // a module whose registrar failed. The classification is made HERE, once, so the probe, the emitted Main and a host
        // entry (which has no catch of its own) all see it.
        catch (Exception e) when (e is not CobolCallException)
        {
            throw new CobolCallException(
                $"module {registrar} cannot run in this run unit: its registrar failed with {CodeLoadFaults.FaultText(e)}, so none of its "
                + $"programs is registered ({NotLocatedRule})", "EC-PROGRAM-NOT-FOUND");
        }
    }

    /// <summary>Supply what the modules of <paramref name="walk"/> name and the application does not have (<see cref="ModuleStandIns"/>). Returns null, or why it cannot be
    /// done; <paramref name="apart"/> says whether <paramref name="module"/>, the one being registered, has to run in the load context apart, where it is not yet.</summary>
    private static string? Unusable(AdmissionWalk walk, System.Reflection.Assembly module, out bool apart)
    {
        apart = false;
        if (walk.Missing.Count > 0 && ModuleStandIns.Supply(walk.Missing, out apart) is { } problem) return problem;
        bool isApart = ModuleStandIns.IsApart(module);
        var unloaded = new List<(System.Reflection.Assembly Module, TypeLoadException Report)>();
        foreach (var types in walk.Types)
        {
            var user = types.Method.Module.Assembly;
            try { types(); }
            // Of one of the application's own classes, which another module needed in the context apart.
            catch (ModuleStandIns.NotConformingException) when (isApart) { }
            // One of the application's own modules, reached from the context apart, where nothing needs what it lacks.
            catch (Exception e) when (isApart && !ModuleStandIns.IsApart(user) && CodeLoadFaults.IsCodeLoadFailure(e)) { }
            catch (TypeLoadException e) when (!isApart) { unloaded.Add((user, e)); }
            // A module that cannot be loaded has its stand-in in the context apart.
            catch (Exception e) when (apart && e is (System.IO.FileNotFoundException or System.IO.FileLoadException or BadImageFormatException)) { }
            catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e)) { return CodeLoadFaults.FaultText(e); }
        }
        if (unloaded.Count > 0)
        {
            if (ModuleStandIns.Replace(unloaded, module, out bool replaced) is { } unserved) return unserved;
            // A class of the module itself that the CLR does not load, and nothing that could stand in for what it needs.
            if (!replaced && unloaded.Find(u => u.Module == module).Report is { } own) return CodeLoadFaults.FaultText(own);
            apart |= replaced;
        }
        apart &= !isApart;
        return null;
    }

    /// <summary>Accept the version of a module and of every module its code names a type of, whatever it names there (a class, a
    /// factory, an interface, a method, an exception object): the CLR binds such a reference with no run-unit step of its own, so
    /// a module compiled for another layout would run unchecked (DESIGN-external-repository §15.4). Each of
    /// <paramref name="references"/> is that module's own registration member, which states the versions it was compiled with
    /// and, while the walk runs, registers nothing.</summary>
    private void Admit(AdmissionWalk walk, string registrar, string runtimeVersion, int callAbi, Action[] references, Action[] types)
    {
        if (_admitted.Contains(registrar) || !walk.Modules.Add(registrar)) return;
        if (RuntimeAbi.Skew(runtimeVersion, callAbi) is { } skew)
            throw new CobolCallException($"module {registrar} cannot run in this run unit: {skew} ({NotLocatedRule})",
                "EC-PROGRAM-NOT-FOUND");
        walk.Types.AddRange(types);
        if (RuntimeFeatures.DynamicProbe && references.Length > 0) SiblingAssemblies.Serve(references[0].Method.Module.Assembly);
        foreach (var reference in references)
        {
            try { reference(); }
            catch (Exception e) when (e is System.IO.FileNotFoundException or System.IO.FileLoadException or BadImageFormatException) { walk.Missing.Add((reference.Method.Module.Assembly, e)); }
            // An earlier registration in this process met the absent module, and its stand-in holds what every module deployed then names.
            catch (ModuleStandIns.ReachedException e)
            {
                if (ModuleStandIns.Refusal(e.Id, reference.Method.Module.Assembly) is { } unserved)
                    throw new CobolCallException($"module {registrar} cannot run in this run unit: {unserved} ({NotLocatedRule})", "EC-PROGRAM-NOT-FOUND");
            }
            catch (TypeLoadException) when (RuntimeFeatures.DynamicProbe) { walk.Types.Insert(0, reference); }   // the assembly there is another one, with no registrar
            catch (Exception e) when (CodeLoadFaults.IsCodeLoadFailure(e))
            {
                throw new CobolCallException($"module {registrar} cannot run in this run unit: a module whose type it names has no "
                    + $"registration this runtime can read, {CodeLoadFaults.FaultText(e)} ({NotLocatedRule})", "EC-PROGRAM-NOT-FOUND");
            }
        }
    }

    /// <summary>What a member of the stand-in <paramref name="standIn"/> throws (<see cref="ModuleStandIn"/>). While a walk runs it is the module's
    /// registration member that is asked, and the answer is that the module is absent. Otherwise a statement executes a method of the module,
    /// or creates an object of a class derived from one of its classes: "If the method is not found or the resources necessary to execute the
    /// method are not available, the EC-OO-METHOD exception condition is set to exist" (ISO §2023:14.9.23.4 GR7b).
    /// A SET statement that sends the factory object of one of its classes has no such condition (§2023:14.9.39.4), whatever checking the program turns on, so its stop raises none.</summary>
    public Exception ModuleNotAvailable(int standIn)
    {
        if (_admitting is not null) return new ModuleStandIns.ReachedException(standIn);
        string detail = $"{ModuleStandIns.NotAvailable(standIn)}, so no method and no object of its classes is available (ISO §2023:14.9.23.4 GR7b)";
        owner.Exceptions.OoMethodError(detail);
        return Exceptions.ExceptionEngine.UncheckedAbort("EC-OO-METHOD", detail, " for this statement (a SET statement has no such exception condition)");
    }

    /// <summary>Run the module's registrar into a staging list: the units it registers, committed together or not at all.</summary>
    private List<ProgramNode> Stage(string registrar, Action register)
    {
        var staged = new List<ProgramNode>();
        _staging = (registrar, staged, new Dictionary<string, ProgramNode>(ExternalizedNames.Comparer));
        try { register(); }
        finally { _staging = null; }
        return staged;
    }

    /// <summary>Commit a staged module (<see cref="ProgramTable.RegisterModule"/> 3.): refused whole when it carries an
    /// externalized name the run unit already holds, else every one of its nodes registered.</summary>
    private void Commit(string registrar, List<ProgramNode> staged)
    {
        // ISO §2023:8.3.2.2 GRL2.2: "Within a run unit, all instances of a given name that is externalized to the operating
        // environment shall identify the same kind of entity or item", and two source elements naming one externalized
        // name "refer to the same instance". A second module defining an outermost program or function under a name
        // another module already registered (as a program or as a function) is a second definition of that one
        // instance, so the module is refused WHOLE: never a second node the outermost lookup would shadow, nor a
        // half-registered module.
        var names = new HashSet<string>(ExternalizedNames.Comparer);
        foreach (var n in staged)
        {
            if (n.ParentPath is not null) continue;
            if ((Outermost(n.CallName, function: false) ?? Outermost(n.CallName, function: true)) is { } existing)
                throw new CobolCallException(
                    $"module {registrar} cannot run in this run unit: its {(n.IsFunction ? "function" : "program")} "
                    + $"'{n.CallName}' is already registered, as a {(existing.IsFunction ? "function" : "program")}, by "
                    + $"module {existing.Module}, and an externalized name identifies one instance in a run unit "
                    + $"({owner.Exceptions.EditionRule("§1985:X.1.3.8.1; §1985:X.5.2.4 GR3", "ISO §2023:8.3.2.2 GRL2.2; §2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND")})",
                    "EC-PROGRAM-NOT-FOUND");
            if (!names.Add(n.CallName))
                throw new InvalidOperationException(
                    $"module {registrar} registers the externalized name '{n.CallName}' twice: one name identifies one instance in a run unit (ISO §2023:8.3.2.2 GRL2.2");
        }
        // Once no outermost name repeats, no path does (OutermostPath roots each at its unique externalized name), so a
        // repeated path is a module whose registrar did not form its paths through OutermostPath / ContainedPath: LOUD,
        // because committing it would replace another module's node.
        foreach (var n in staged)
            if (_byPath.TryGetValue(n.Path, out var other))
                throw new InvalidOperationException(
                    $"module {registrar} registers the path '{n.Path}' module {other.Module} already registered: a path "
                    + "is formed by ProgramTable.OutermostPath / ContainedPath (kb/Work PB2843)");
        // Run-unit start = initial state for the unit's static data (§2023:14.6.2.3.2 case 1), and run-unit termination
        // releases it (§2023:14.6.11 3/4/6) — both through the run unit's ONE static-storage adoption. A reset
        // runs as it is adopted and may throw, so every unit's is adopted BEFORE any node is registered: a module whose
        // static reset fails has registered nothing.
        foreach (var n in staged)
            if (n.StaticReset is not null) owner.AdoptStaticStorage(n.StaticReset);
        _modules.Add(registrar);
        foreach (var n in staged)
        {
            _byPath.Add(n.Path, n);
            if (n.ParentPath is null) (n.IsFunction ? _functions : _programs).Add(n.CallName, n);
        }
    }
}
