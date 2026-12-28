// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>Which arm of the program-name scope rule (<see cref="ProgramNameScope"/>) reached a program.</summary>
public enum ProgramNameArm
{
    /// <summary>(1) A program directly contained in the referencing program.</summary>
    Contained,
    /// <summary>(2) The referencing program itself, when it has the recursive attribute and not the common one (rule 1; rule 2 states what a program with both may refer to, which is arm 3).</summary>
    RecursiveSelf,
    /// <summary>(3) A COMMON program directly contained in a container of the referencing program,
    /// under the exception <see cref="ProgramNameScope.CommonProgramReferable"/> states; a program with the common and the recursive attribute reaches itself so.</summary>
    Common,
}

/// <summary>
/// The one spelling of the scope of a program-name (ISO/IEC 1989:2023 §2023:8.4.6.3): which program a
/// CALL or CANCEL of a program-name reaches from the referencing program. (1) A program directly
/// contained in the caller; (2) the caller itself when it is RECURSIVE and not COMMON; (3) a COMMON program directly contained in a container of
/// the caller, "except that the program possessing the common attribute and any programs contained
/// within it may reference the program-name only if the program possesses the recursive attribute"; (4) an outermost program of
/// the run unit, which each side looks up in its own population (the compilation group at bind time, the registered and probed
/// modules at run time), so arm 4 is the caller's.
/// <para>The rule is asked of one program (<see cref="ArmReaching"/>), never of the programs in reach one after the other: "The names assigned to programs that are contained
/// directly or indirectly within the same outermost program shall be unique within that outermost program", so a name is looked up among the programs its outermost program
/// contains, and the program found is in reach or no contained program is.</para>
/// <para>Three readers ask it and must agree: the run-time resolver (<see cref="ProgramTable"/>'s <c>ResolveVisible</c>), the
/// compiler's literal-target scope (<c>ProgramNameVisibility.ReachedFrom</c>, which the listing's CALL graph reads) and the AS NESTED
/// callee table (<c>ProgramNameVisibility.NestedCallable</c>, §2023:14.9.4.3 SR15, arms 1 and 3). Each reader writing the arms itself would let the bind-time and run-time
/// copies drift: an arm dropped in one
/// copy would list an edge the run time refuses with every listing test green. The containment tree is a parameter:
/// each side has its own.</para>
/// </summary>
public static class ProgramNameScope
{
    /// <summary>The arm by which <paramref name="caller"/> reaches <paramref name="program"/>, a program contained in the same outermost program, or null when the name of
    /// <paramref name="program"/> is not in its scope.</summary>
    /// <param name="caller">The program that refers to the name.</param>
    /// <param name="program">The program that has the name.</param>
    /// <param name="containerOf">A program's directly containing program, or null for an outermost program.</param>
    /// <param name="contains">Whether the first program contains the second, directly or indirectly.</param>
    /// <param name="isRecursive">Whether a program has the recursive attribute.</param>
    /// <param name="isCommon">Whether a program has the common attribute.</param>
    public static ProgramNameArm? ArmReaching<T>(T caller, T program, Func<T, T?> containerOf, Func<T, T, bool> contains, Func<T, bool> isRecursive, Func<T, bool> isCommon)
        where T : class
    {
        var container = containerOf(program);
        if (ReferenceEquals(container, caller)) return ProgramNameArm.Contained;
        if (ReferenceEquals(program, caller) && !isCommon(program)) return isRecursive(program) ? ProgramNameArm.RecursiveSelf : null;
        return container is not null && isCommon(program) && contains(container, caller) && CommonProgramReferable(program, isRecursive(program), caller, contains)
            ? ProgramNameArm.Common : null;
    }

    /// <summary>May <paramref name="caller"/> reference the COMMON program <paramref name="common"/> (which the
    /// caller's containment chain already reaches through a container of <paramref name="common"/>) under §2023:8.4.6.3
    /// 2)? True unless the caller is the common program or is contained (directly or indirectly) within it, in which
    /// case only a RECURSIVE common program is referable.</summary>
    /// <param name="common">The COMMON program.</param>
    /// <param name="commonIsRecursive">Whether it has the recursive attribute.</param>
    /// <param name="caller">The program that refers to its name.</param>
    /// <param name="contains">Whether the first program contains the second, directly or indirectly.</param>
    public static bool CommonProgramReferable<T>(T common, bool commonIsRecursive, T caller, Func<T, T, bool> contains) where T : class =>
        commonIsRecursive || !(ReferenceEquals(caller, common) || contains(common, caller));
}
