// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// The parts of the run unit in progress as receivers of a call: <c>RunUnit.Current</c> and what it owns. Every call the generated code makes on run-unit state takes its
/// receiver from here, so the route is written once (DESIGN-runtime-library.md section 2.1).
/// </summary>
internal static class RunUnitNodes
{
    /// <summary><c>RunUnit.Current</c>.</summary>
    public static EmitExpr Current(EmitBuilder b) => b.Call(RuntimeRefs.RunUnit.get_Current, null);

    /// <summary><c>RunUnit.Current.Exceptions</c>: checking, and the raise of a condition.</summary>
    public static EmitExpr Exceptions(EmitBuilder b) => b.Call(RuntimeRefs.RunUnit.get_Exceptions, Current(b));

    /// <summary><c>RunUnit.Current.Exceptions.Last</c>: the last exception status.</summary>
    public static EmitExpr LastException(EmitBuilder b) => b.Call(RuntimeRefs.ExceptionEngine.get_Last, Exceptions(b));

    /// <summary><c>RunUnit.Current.Exceptions.Propagation</c>: what crosses to an activator.</summary>
    public static EmitExpr Propagation(EmitBuilder b) => b.Call(RuntimeRefs.ExceptionEngine.get_Propagation, Exceptions(b));

    /// <summary><c>RunUnit.Current.Exceptions.Declaratives</c>: the declaratives now executing.</summary>
    public static EmitExpr Declaratives(EmitBuilder b) => b.Call(RuntimeRefs.ExceptionEngine.get_Declaratives, Exceptions(b));

    /// <summary><c>RunUnit.Current.Exceptions.PerformFrames</c>: the active exception-checking PERFORM statements.</summary>
    public static EmitExpr PerformFrames(EmitBuilder b) => b.Call(RuntimeRefs.ExceptionEngine.get_PerformFrames, Exceptions(b));

    /// <summary><c>RunUnit.Current.Programs</c>: the registered programs and functions, CALL and CANCEL.</summary>
    public static EmitExpr Programs(EmitBuilder b) => b.Call(RuntimeRefs.RunUnit.get_Programs, Current(b));

    /// <summary><c>RunUnit.Current.Programs.Addresses</c>: program and function addresses.</summary>
    public static EmitExpr Addresses(EmitBuilder b) => b.Call(RuntimeRefs.ProgramTable.get_Addresses, Programs(b));

    /// <summary><c>RunUnit.Current.External</c>: the external data records.</summary>
    public static EmitExpr External(EmitBuilder b) => b.Call(RuntimeRefs.RunUnit.get_External, Current(b));

    /// <summary><c>RunUnit.Current.HostEnvironment</c>: the environment and command-line devices.</summary>
    public static EmitExpr HostEnvironment(EmitBuilder b) => b.Call(RuntimeRefs.RunUnit.get_HostEnvironment, Current(b));

    /// <summary><c>RunUnit.Current.Switches</c>: the external switches.</summary>
    public static EmitExpr Switches(EmitBuilder b) => b.Call(RuntimeRefs.RunUnit.get_Switches, Current(b));

    /// <summary><c>RunUnit.Current.Modules</c>: the activations now executing.</summary>
    public static EmitExpr Modules(EmitBuilder b) => b.Call(RuntimeRefs.RunUnit.get_Modules, Current(b));
}
