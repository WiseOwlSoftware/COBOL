// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ WHAT A FAULT OF LOADING A PROGRAM'S CODE IS, AND HOW IT READS: the one classification the
/// activation (<c>ProgramTable.Create</c>), the entry's own registration (<c>ProgramTable.RegisterEntryModule</c>), a
/// module's registrar (<see cref="ProgramCatalog.RegisterModule"/>) and the sibling-module probe
/// (<see cref="SiblingModuleProbe.ProbeFaultReason"/>) share.</summary>
internal static class CodeLoadFaults
{
    /// <summary>A failure of the CLR to LOAD or INITIALIZE code: a type that cannot be loaded or whose static initializer throws,
    /// a dependency assembly that is missing, unreadable or of another format, a member that is not there. The faults of an
    /// activation's code that are not the program executing: a program whose code cannot be loaded is not located (docs/CONFORMANCE.md
    /// DOC-A.1-14 / -89; DESIGN-external-repository §11.2), however early or late the CLR happens to load it.</summary>
    public static bool IsCodeLoadFailure(Exception e) =>
        e is TypeLoadException or TypeInitializationException or System.IO.FileNotFoundException or System.IO.FileLoadException
            or BadImageFormatException or MissingMemberException;

    /// <summary>The CLR's report that code names a type or a member that a deployed assembly does not have. An assembly that is absent has its stand-in (<see cref="ModuleStandIns"/>) and is not reported.</summary>
    public static bool IsAnotherVersion(Exception e) =>
        e is TypeLoadException and not DllNotFoundException or MissingMemberException or BadImageFormatException;

    /// <summary>Whether the CLR can compile the statements of the generated program class <paramref name="program"/>. Asked when an activation of it reported <see cref="IsAnotherVersion"/>: when it
    /// cannot, none of them has been executed, and otherwise the report is of code they reached.</summary>
    [System.Diagnostics.CodeAnalysis.UnconditionalSuppressMessage("Trimming", "IL2070", Justification = "Every program class has the method, called from its activation; one that is not found is taken for compiled.")]
    public static bool HasStatements(Type program)
    {
        if (program.GetMethod("__Dispatch", System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic) is not { } dispatch) return true;
        try
        {
            System.Runtime.CompilerServices.RuntimeHelpers.PrepareMethod(dispatch.MethodHandle);
            return true;
        }
        catch (Exception e) when (IsCodeLoadFailure(e)) { return false; }
    }

    /// <summary>What a fault is, for a reason a user reads: its type, and the message of its root cause.</summary>
    public static string FaultText(Exception e) =>
        e.GetBaseException() is var root && !ReferenceEquals(root, e)
            ? $"{e.GetType().Name} ({root.GetType().Name}: {root.Message})"
            : $"{e.GetType().Name}: {e.Message}";
}
