// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>⛔ THE VARIABLES A BODY REACHES IN AN OBJECT OR A FRAME, NOT IN AN IL LOCAL: the closure environments in scope where the body is being printed and the frame of its
/// local functions, and how the instance of each is pushed there. An environment's instance is in the local of the body that made it, in argument 0 of a lambda of it (and, for
/// one that encloses it, along the chain of enclosing-environment fields), or in the frame a local function reaches. <see cref="IlLambdaHost"/> lays their types out; a place,
/// a call of a local function and a lambda ask this class for the instance.</summary>
internal sealed class IlClosureScope
{
    private readonly IlBodyFrame _frame;
    private readonly IlBodyBuilder _il;
    private readonly IlLambdaHost _lambdas;
    private readonly IlEnvironment? _self;                          // the environment whose lambda this body is (its instance is argument 0), or null
    private readonly Dictionary<int, IlEnvironment> _environments = [];   // the closure environments in scope, by id
    private readonly Dictionary<int, IlLocal> _environmentLocals = [];    // the instance of each environment this body made, by id
    private readonly List<IlEnvironment> _environmentScope = [];          // the environments in scope, innermost last
    private IlLambdaHost.FrameLayout? _layout;   // the local functions this body calls and the frame of the locals they capture (LocalFunctionFrames)
    private readonly IlLambdaHost.FrameLayout? _outerLayout;   // the class frame a lambda this body is reaches through its environment, or null
    private (IlFieldDef Field, IlEnvironment Environment)? _declarationScope;   // in a local function's body: the innermost environment around its declaration it reads
    private int? _frameArgument;                 // in a local function's body: the argument that holds the frame by reference; else the frame is a local of this body
    private IlLocal? _frameLocal;
    private bool _inFunction;                    // the body is a local function's: a ParamPlace is its own parameter, an EnclosingParamPlace the method's in the frame
    private int _displayLocals;                  // the display-class instances this body has named (DisplayLocalName)

    /// <summary>What a body reaches that is a method of <paramref name="environment"/>'s class, or of no environment's (null): that environment and every one enclosing it, through
    /// argument 0 and the chain of enclosing-environment fields.</summary>
    public IlClosureScope(IlBodyFrame frame, IlLambdaHost lambdas, IlEnvironment? environment)
    {
        (_frame, _il, _lambdas, _self) = (frame, frame.Il, lambdas, environment);
        for (var e = environment; e is not null; e = e.Enclosing)
        {
            _environments.Add(e.Id, e);
            _environmentScope.Insert(0, e);
            _outerLayout ??= lambdas.ClassFrame(e);
        }
    }

    // ── what is in scope ─────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Lay out the local functions <paramref name="functions"/> of this body, before any statement of it is printed: a class frame is an environment made at the body's
    /// entry, before any statement reads it.</summary>
    public IlLambdaHost.FrameLayout Lay(LocalFunctionFrames.Frame functions)
    {
        _layout = _lambdas.Lay(functions, _frame.IsStatic, InnermostEnvironment);
        if (_layout.Environment is { } classFrame) Enter(classFrame);
        return _layout;
    }

    /// <summary>This body is that of <paramref name="function"/>, which <paramref name="layout"/> lays out: it takes a by-reference frame after its own parameters, and reaches a class
    /// frame, whose instance method it is, through argument 0.</summary>
    public void EnterFunction(IlLambdaHost.FrameLayout layout, LocalFunctionDecl function)
    {
        _layout = layout;
        _frameArgument = layout.Environment is not null || layout.Type is null ? null : _frame.ArgumentAt(function.Parameters.Length);
        _inFunction = true;
        EnterDeclarationScope(function);
    }

    /// <summary>Copy each parameter of the method a local function of its body captures (<see cref="EnclosingParamPlace"/>) into its field of the frame, at the method's entry and
    /// before any statement, as the C# compiler does: from then on the method and its local functions read and write the one variable the frame holds.</summary>
    public void HoistCapturedParameters()
    {
        if (_layout is not { } layout) return;
        foreach (var (index, field) in layout.ParameterFields.OrderBy(p => p.Key))
        {
            if (index < 0 || index >= _frame.Parameters.Length || _frame.Parameters[index].RefKind != EmitRefKind.None)
                throw new IlModelException($"a local function captures parameter {index} of the method, which the method does not pass by value (rule B19)");
            FrameAddress();
            _il.EmitArgument(IlOp.Ldarg, _frame.ArgumentAt(index));
            _il.Emit(IlOp.Stfld, field);
        }
    }

    /// <summary>Make the instance of the environment <paramref name="id"/> where the statement that opens it stands, hold it in a local, and fill in the environment it was made in
    /// and <c>this</c> when its lambdas capture it; the environment is in scope until <see cref="CloseEnvironment"/>.</summary>
    public IlEnvironment OpenEnvironment(int id, IEnumerable<Local> variables, bool capturesThis)
    {
        IlEnvironment environment = _lambdas.DefineEnvironment(id, variables, capturesThis, InnermostEnvironment);
        IlLocal instance = Enter(environment);
        // a local function of this body reads the environment: the frame holds its instance (LocalFunctionFrames), from where it is made
        if (_layout is { Type: { } frameType } layout && layout.Frame.HoldsEnvironment(id))
        {
            IlFieldDef held = frameType.DefineField($"<>8__env{id}", FieldAttributes.Public, environment.Type);
            layout.HeldEnvironments.Add(id, (held, environment));
            FrameAddress();
            _il.Emit(IlOp.Ldloc, instance);
            _il.Emit(IlOp.Stfld, held);
        }
        return environment;
    }

    /// <summary>⛔ THE NAME OF A LOCAL THAT HOLDS A DISPLAY CLASS'S INSTANCE (kb/Work PB7250): <c>CS$&lt;&gt;8__locals</c> and this body's count of them, as the C# compiler names
    /// the local of an environment or a local functions' frame and lists it in the PDB. A C# expression evaluator recognizes the prefix and shows the instance's fields, the
    /// captured variables, as the locals they are, so a variable a lambda captures is watched by its name in the IL image as in the C# one.</summary>
    private string DisplayLocalName() => "CS$<>8__locals" + _displayLocals++;

    /// <summary>The innermost environment in scope, which an environment made here is made in; null outside every one.</summary>
    private IlEnvironment? InnermostEnvironment => _environmentScope.Count == 0 ? null : _environmentScope[^1];

    /// <summary>Make the instance of <paramref name="environment"/> (a closure environment's, or a class frame's at the body's entry) where the code stands, hold it in a local,
    /// and fill in the environment it was made in and <c>this</c> when its lambdas capture it; it is in scope until <see cref="CloseEnvironment"/>.</summary>
    private IlLocal Enter(IlEnvironment environment)
    {
        IlLocal instance = _il.DeclareLocal(environment.Type, DisplayLocalName());
        _il.Emit(IlOp.Newobj, environment.Constructor);
        _il.Emit(IlOp.Stloc, instance);
        if (environment.Outer is { } outer)
        {
            _il.Emit(IlOp.Ldloc, instance);
            PushEnvironment(environment.Enclosing!.Id);
            _il.Emit(IlOp.Stfld, outer);
        }
        if (environment.This is { } self)
        {
            _il.Emit(IlOp.Ldloc, instance);
            PushThis();
            _il.Emit(IlOp.Stfld, self);
        }
        _environments.Add(environment.Id, environment);
        _environmentLocals.Add(environment.Id, instance);
        _environmentScope.Add(environment);
        return instance;
    }

    /// <summary>In a local function's body: the environments around the function's declaration that it reads are in scope, as they were where the body declared it, reached
    /// through the innermost one, which the frame holds (<see cref="IlLambdaHost.FrameLayout.HeldEnvironments"/>), and its chain of enclosing environments; an environment the
    /// function makes is made in that one.</summary>
    private void EnterDeclarationScope(LocalFunctionDecl function)
    {
        var held = _layout!.HeldEnvironments;
        var read = EmitWalk.Find<CapturedPlace>(function.Body).Select(p => p.EnvironmentId).Distinct().Where(held.ContainsKey).Select(id => held[id]).ToList();
        if (read.Count == 0) return;
        var innermost = read.MaxBy(h => h.Environment.Depth);
        var chain = new List<IlEnvironment>();
        for (IlEnvironment? e = innermost.Environment; e is not null; e = e.Enclosing) chain.Insert(0, e);
        // every environment the function reads encloses its declaration, so each is on the innermost one's chain, which passes through a class frame
        if (read.FirstOrDefault(h => !chain.Contains(h.Environment)) is { Environment: { } apart })
            throw new IlModelException($"the local function '{function.Function.Name}' reads closure environments {apart.Id} and {innermost.Environment.Id}, neither of which encloses the other");
        if (_self is not null && !Encloses(_self, innermost.Environment))
            throw new IlModelException($"the local function '{function.Function.Name}' reads closure environment {innermost.Environment.Id}, which is not made in its class frame");
        _declarationScope = innermost;
        _environmentScope.Clear();
        foreach (IlEnvironment e in chain)
        {
            _environments.TryAdd(e.Id, e);
            _environmentScope.Add(e);
        }
    }

    /// <summary>End the scope of the environment <paramref name="id"/>, the innermost.</summary>
    public void CloseEnvironment(int id)
    {
        _environmentScope.RemoveAt(_environmentScope.Count - 1);
        _environmentLocals.Remove(id);
        _environments.Remove(id);
    }

    // ── the instances ────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Push the instance of the environment <paramref name="id"/>: the local this body made it in, or argument 0 (the environment whose lambda this body is) followed
    /// along the chain of enclosing-environment fields.</summary>
    public void PushEnvironment(int id)
    {
        if (_environmentLocals.TryGetValue(id, out IlLocal? local))
        {
            _il.Emit(IlOp.Ldloc, local);
            return;
        }
        if (_inFunction && _layout is { } layout && layout.HeldEnvironments.TryGetValue(id, out var held))
        {
            FrameAddress();
            _il.Emit(IlOp.Ldfld, held.Field);
            return;
        }
        // in a local function: an environment around its declaration, along the chain of the innermost one it reads (EnterDeclarationScope)
        if (_declarationScope is { } root && _environments.TryGetValue(id, out IlEnvironment? target) && (_self is null || !Encloses(target, _self))
            && Encloses(target, root.Environment))
        {
            FrameAddress();
            _il.Emit(IlOp.Ldfld, root.Field);
            for (IlEnvironment e = root.Environment; e.Id != id; e = e.Enclosing!) _il.Emit(IlOp.Ldfld, e.Outer!);
            return;
        }
        if (_self is null) throw new IlModelException($"closure environment {id} is not in scope");
        _il.EmitArgument(IlOp.Ldarg, 0);
        for (var e = _self; e.Id != id; e = e.Enclosing)
        {
            if (e.Outer is not { } outer || e.Enclosing is null) throw new IlModelException($"closure environment {id} does not enclose environment {_self.Id}");
            _il.Emit(IlOp.Ldfld, outer);
        }
    }

    /// <summary>Push <c>this</c>: argument 0, or, in a lambda of an environment, the <c>&lt;&gt;4__this</c> of the nearest environment along its chain that captured it.</summary>
    public void PushThis()
    {
        if (_self is null)
        {
            _il.EmitArgument(IlOp.Ldarg, 0);
            return;
        }
        _il.EmitArgument(IlOp.Ldarg, 0);
        for (var e = _self; ; e = e.Enclosing)
        {
            if (e.This is { } self)
            {
                _il.Emit(IlOp.Ldfld, self);
                return;
            }
            if (e.Outer is not { } outer || e.Enclosing is null) throw new IlModelException($"a lambda of closure environment {_self.Id} reads `this`, which no environment along its chain captured");
            _il.Emit(IlOp.Ldfld, outer);
        }
    }

    /// <summary>The closure environment <paramref name="id"/> in scope here: one this body or an environment it is a lambda of made, or, in a local function, one the body that
    /// declares it made and the frame holds (<see cref="IlLambdaHost.FrameLayout.HeldEnvironments"/>).</summary>
    private bool TryEnvironment(int id, [NotNullWhen(true)] out IlEnvironment? environment)
    {
        if (_environments.TryGetValue(id, out environment)) return true;
        if (_inFunction && _layout is { } layout && layout.HeldEnvironments.TryGetValue(id, out var held)) { environment = held.Environment; return true; }
        return false;
    }

    /// <summary>The field of the captured variable <paramref name="place"/> names.</summary>
    private IlFieldDef CapturedField(CapturedPlace place) =>
        TryEnvironment(place.EnvironmentId, out IlEnvironment? environment) && environment.Fields.TryGetValue(place.Variable.Id, out IlFieldDef? field)
            ? field
            : throw new IlModelException($"closure environment {place.EnvironmentId} holds no variable '{place.Variable.Name}' here");

    /// <summary>Whether a frame holds <paramref name="local"/>, so that it has no IL local.</summary>
    public bool Holds(Local local) => Held(local) is not null;

    /// <summary>Push the frame that holds <paramref name="local"/> and answer its field; push nothing and answer null when none does.</summary>
    public IlFieldDef? PushHolder(Local local)
    {
        if (Held(local) is not { } held) return null;
        PushFrame(held.Layout);
        return held.Field;
    }

    /// <summary>In the method's own body, push the frame that holds its parameter <paramref name="place"/>, which a local function captures, and answer its field; push nothing and
    /// answer null when none does.</summary>
    public IlFieldDef? PushHolder(ParamPlace place)
    {
        if (_inFunction || _layout is not { } layout || !layout.ParameterFields.TryGetValue(place.Index, out IlFieldDef? field)) return null;
        PushFrame(layout);
        return field;
    }

    /// <summary>In a local function's body, push the frame that holds the enclosing method's parameter <paramref name="place"/>, as it always does, and answer its field.</summary>
    public IlFieldDef PushHolder(EnclosingParamPlace place)
    {
        if (!_inFunction || _layout is not { } layout || !layout.ParameterFields.TryGetValue(place.Index, out IlFieldDef? field))
            throw new IlModelException($"the enclosing method's parameter '{place.Name}' is named outside a local function's body (rule B19)");
        PushFrame(layout);
        return field;
    }

    /// <summary>Push the environment that holds the captured variable <paramref name="place"/> names and answer its field.</summary>
    public IlFieldDef PushHolder(CapturedPlace place)
    {
        PushEnvironment(place.EnvironmentId);
        return CapturedField(place);
    }

    /// <summary>The frame that holds <paramref name="local"/> and its field, when a local function captures it (<see cref="LocalFunctionFrames"/>): the frame of this body's
    /// functions, or the class frame a lambda of it reaches through its environment.</summary>
    private (IlLambdaHost.FrameLayout Layout, IlFieldDef Field)? Held(Local local)
    {
        if (_layout is { } layout && layout.Fields.TryGetValue(local.Id, out IlFieldDef? field)) return (layout, field);
        if (_outerLayout is { } outer && outer.Fields.TryGetValue(local.Id, out IlFieldDef? outerField)) return (outer, outerField);
        return null;
    }

    /// <summary>Push the frame of this body's local functions (<see cref="PushFrame"/>).</summary>
    private void FrameAddress() => PushFrame(_layout ?? throw new IlModelException("a frame access in a body that declares no local function"));

    /// <summary>Push the frame <paramref name="layout"/> lays out: a class frame's instance, as an environment's (<see cref="PushEnvironment"/>); else the address of a frame
    /// the functions take by reference, a local function's frame argument or the body's own frame local.</summary>
    public void PushFrame(IlLambdaHost.FrameLayout layout)
    {
        if (layout.Environment is { } environment)
        {
            PushEnvironment(environment.Id);
            return;
        }
        if (!ReferenceEquals(layout, _layout)) throw new IlModelException("a frame the local functions take by reference, reached from outside the body that declares them");
        if (_frameArgument is int argument) { _il.EmitArgument(IlOp.Ldarg, argument); return; }
        _frameLocal ??= _il.DeclareLocal(_layout.Type!, DisplayLocalName());
        _il.Emit(IlOp.Ldloca, _frameLocal);
    }

    // ── local functions and lambdas ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>The layout that holds the method of <paramref name="function"/>: this body's own, or that of the class frame a lambda this body is reaches through its
    /// environment.</summary>
    public IlLambdaHost.FrameLayout LayoutOf(LocalFunction function)
    {
        IlLambdaHost.FrameLayout layout = _layout is { } own && own.Methods.ContainsKey(function.Id) ? own
            : _outerLayout is { } outer && outer.Methods.ContainsKey(function.Id) ? outer
            : throw new IlModelException($"a call of the local function '{function.Name}', which no enclosing body declares (rule B15)");
        if (layout.Environment is null && _self is not null) throw new IlModelException($"a lambda calls the local function '{function.Name}' of a frame no class holds");
        return layout;
    }

    /// <summary>The environment whose class holds the method of <paramref name="lambda"/>: the closure environment the tree names; for a lambda of none that calls a local function
    /// or reads a local one captures, the functions' class frame, which its delegate holds; null for any other lambda.</summary>
    public IlEnvironment? EnvironmentOf(Lambda lambda)
    {
        IlEnvironment? reached = ReachedFrame(lambda);
        if (lambda.EnvironmentId is not { } id) return reached;
        if (!TryEnvironment(id, out IlEnvironment? environment)) throw new IlModelException($"a lambda of closure environment {id}, which is not in scope");
        if (reached is not null && !Encloses(reached, environment))
            throw new IlModelException($"a lambda of closure environment {id} reaches the local functions' frame, which its environment does not hold");
        return environment;
    }

    /// <summary>The environment of the class frame <paramref name="lambda"/> reaches (<see cref="LocalFunctionFrames.Frame.Reaches"/>): this body's functions', or the one a lambda
    /// this body is reaches through its environment; null when it reaches none.</summary>
    private IlEnvironment? ReachedFrame(Lambda lambda)
    {
        if (_layout is { } own && own.Frame.Reaches(lambda))
            return own.Environment ?? throw new IlModelException("a lambda reaches a frame the local functions take by reference");
        return _outerLayout is { Environment: { } outer } layout && layout.Frame.Reaches(lambda) ? outer : null;
    }

    /// <summary>Whether <paramref name="outer"/> is <paramref name="environment"/> or one along its chain of enclosing environments.</summary>
    private static bool Encloses(IlEnvironment outer, IlEnvironment environment)
    {
        for (IlEnvironment? e = environment; e is not null; e = e.Enclosing)
            if (e.Id == outer.Id) return true;
        return false;
    }
}
