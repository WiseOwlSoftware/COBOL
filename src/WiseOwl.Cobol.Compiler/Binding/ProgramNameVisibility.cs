// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The scope of a program-name at bind time (ISO §2023:8.4.6.3), over the group's containment tree: the program a literal reaches
/// (<see cref="ReachedFrom"/>) and the callees AS NESTED may name (<see cref="NestedCallablesOf"/>), both read off the one scope rule the
/// run time applies, <see cref="WiseOwl.Cobol.Runtime.Control.ProgramNameScope"/>.
/// </summary>
internal static class ProgramNameVisibility
{
    /// <summary>The program a literal program-name of <paramref name="caller"/> reaches, at bind time, by its externalized name: the scope of
    /// a program-name for the CALL and CANCEL statements (§2023:8.4.6.3 SR1, SR2, SR3), as <c>ProgramTable.ResolveVisible</c> applies it at run
    /// time, in its order and with its COMMON exception (<see cref="WiseOwl.Cobol.Runtime.Control.ProgramNameScope"/>): (1) a program directly contained
    /// in the caller, (2) the caller itself when RECURSIVE, (3) a COMMON program contained in a container of the caller, the nearest container
    /// first, (4) an outermost program of the compilation group, which any source element of the run unit may reference (SR3). The name is the
    /// externalized name (<see cref="BoundUnit.ExternalizedName"/>), which a literal names and which is the program-name for a contained program
    /// (§2023:11.10.3 SR2). Null for a name the group does not define: the call reaches a program compiled elsewhere. A function is no program
    /// (§2023:8.4.6.3). A null <paramref name="caller"/> is a method or factory method of a class definition, which contains no program and is
    /// contained in none, so arm 4 alone reaches. It is every statement binder's <see cref="StatementBindContext.ProgramReached"/>.</summary>
    internal static BoundUnit? ReachedFrom(BoundUnit? caller, ExternalizedProgramName name, IReadOnlyList<BoundUnit> group)
    {
        bool Named(BoundUnit u) => !u.IsFunction && !u.IsPrototype && new ExternalizedProgramName(u.ExternalizedName).Equals(name);
        return (caller is null ? null : WiseOwl.Cobol.Runtime.Control.ProgramNameScope.FirstVisible(caller, (u, _) => Named(u), u => u.Children,
                u => u.Parent, u => u.Recursive, u => u.Common))
            ?? group.FirstOrDefault(u => u.Parent is null && Named(u));   // arm 4: an outermost program of the compilation group
    }

    /// <summary>The AS NESTED callee table for one caller (§2023:14.9.4.3 SR15 + §2023:10.7.2):
    /// name → the callee's bound PD-header signature. Directly-contained children first; a COMMON program
    /// contained in an ancestor is visible too (nearest wins on a name clash, matching §2023:10.7.2's scope), except from
    /// within that common program's own subtree unless it is RECURSIVE (§2023:8.4.6.3 SR2), the exception
    /// the run-time resolver applies through the same <see cref="WiseOwl.Cobol.Runtime.Control.ProgramNameScope"/>.
    /// <para>The key is the child's program-name, and that is its externalized name: §2023:11.10.3 SR2 ("Literal-1 shall not
    /// be specified in a program that is contained within another program", COBOL1795) means no contained program
    /// has an AS literal, so the run-time <c>ProgramTable</c>'s match on the externalized name finds the unit this
    /// table was keyed on (no spelling pair exists that could disagree).</para>
    /// <para>The signature carries the RETURNING item as well as the formals: §2023:14.9.4.3 SR25
    /// makes §2023:14.8.3, Returning items apply to a Format-2 CALL exactly as §2023:14.8.2 applies to its arguments, and
    /// with AS NESTED both halves of that pair are statically known. Carrying only the formals is what left the
    /// RETURNING half unchecked: the same shape as <c>UserFunctionSignature</c>, which has carried both since
    /// it was written.</para></summary>
    internal static Dictionary<ExternalizedProgramName, CalleeSignature> NestedCallablesOf(BoundUnit unit, ElementBinders binders)
    {
        // Arms 1 and 3 of the one scope rule, every candidate in its order (the first of a name wins); AS NESTED does not reach the
        // caller itself (arm 2).
        var map = new Dictionary<ExternalizedProgramName, CalleeSignature>();
        WiseOwl.Cobol.Runtime.Control.ProgramNameScope.FirstVisible(unit, (c, arm) =>
        {
            if (arm is not WiseOwl.Cobol.Runtime.Control.ProgramNameArm.RecursiveSelf) map.TryAdd(new(c.Name), binders.SignatureOf(c));
            return false;
        }, u => u.Children, u => u.Parent, u => u.Recursive, u => u.Common);
        return map;
    }
}
