// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ WHAT A FAULT OF LOADING A PROGRAM'S CODE IS, AND HOW IT READS (kb/Work PB6607): the one classification the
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

    /// <summary>What a fault is, for a reason a user reads: its type, and the message of its root cause.</summary>
    public static string FaultText(Exception e) =>
        e.GetBaseException() is var root && !ReferenceEquals(root, e)
            ? $"{e.GetType().Name} ({root.GetType().Name}: {root.Message})"
            : $"{e.GetType().Name}: {e.Message}";
}
