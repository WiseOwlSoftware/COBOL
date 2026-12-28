// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The scope of a program-name at bind time (ISO §2023:8.4.6.3), over the containment tree of the compilation group <paramref name="group"/>: the program a literal reaches
/// (<see cref="ReachedFrom"/>) and the program AS NESTED names (<see cref="NestedCallable"/>), both read off the one scope rule the
/// run time applies, <see cref="ProgramNameScope"/>. A name is looked up among the programs its outermost program contains, kept by name once for all of the calls of the group, and
/// the scope rule is asked of the program found, not of all of the programs in reach.
/// </summary>
internal sealed class ProgramNameVisibility(IReadOnlyList<BoundUnit> group)
{
    private readonly Dictionary<BoundUnit, ILookup<ExternalizedProgramName, BoundUnit>> _externalized = new(ReferenceEqualityComparer.Instance), _named = new(ReferenceEqualityComparer.Instance);
    private ILookup<ExternalizedProgramName, BoundUnit>? _outermost;

    /// <summary>The program a literal program-name of <paramref name="caller"/> reaches, at bind time, by its externalized name: the scope of
    /// a program-name for the CALL and CANCEL statements (§2023:8.4.6.3 SR1, SR2, SR3), as <c>ProgramTable.ResolveVisible</c> applies it at run
    /// time, in its order and with its COMMON exception (<see cref="ProgramNameScope"/>): (1) a program directly contained
    /// in the caller, (2) the caller itself when RECURSIVE, (3) a COMMON program contained in a container of the caller, the nearest container
    /// first, (4) an outermost program of the compilation group, which any source element of the run unit may reference (SR3). The name is the
    /// externalized name (<see cref="BoundUnit.ExternalizedName"/>), which a literal names and which is the program-name for a contained program
    /// (§2023:11.10.3 SR2). Null for a name the group does not define: the call reaches a program compiled elsewhere. A function is no program
    /// (§2023:8.4.6.3). A null <paramref name="caller"/> is a method or factory method of a class definition, which contains no program and is
    /// contained in none, so arm 4 alone reaches. It is every statement binder's <c>StatementBindContext.ProgramReached</c>.</summary>
    internal BoundUnit? ReachedFrom(BoundUnit? caller, ExternalizedProgramName name)
    {
        _outermost ??= Programs(group.Where(static u => u.Parent is null));
        return (caller is null ? null : InScope(caller, Contained(_externalized, caller, Programs)[name], nestedOnly: false))
            ?? (caller is { Parent: null, Recursive: true } && IsProgram(caller) && new ExternalizedProgramName(caller.ExternalizedName).Equals(name) ? caller : null)   // arm 2 for an outermost program
            ?? _outermost[name].FirstOrDefault();   // arm 4: an outermost program of the compilation group

        static bool IsProgram(BoundUnit u) => !u.IsFunction && !u.IsPrototype;
        static ILookup<ExternalizedProgramName, BoundUnit> Programs(IEnumerable<BoundUnit> units) => units.Where(IsProgram).ToLookup(static u => new ExternalizedProgramName(u.ExternalizedName));
    }

    /// <summary>The program of <paramref name="named"/> whose name is in the scope of <paramref name="caller"/> (<see cref="ProgramNameScope.ArmReaching"/>), or null. There is one program of the
    /// name unless the source repeats a program-name, which is reported (§2023:8.4.6.3).</summary>
    private static BoundUnit? InScope(BoundUnit caller, IEnumerable<BoundUnit> named, bool nestedOnly) =>
        named.FirstOrDefault(u => ProgramNameScope.ArmReaching(caller, u, static x => x.Parent, static (outer, inner) => inner.SelfAndContainers().Skip(1).Contains(outer), static x => x.Recursive,
            static x => x.Common) is { } arm && !(nestedOnly && arm is ProgramNameArm.RecursiveSelf));

    /// <summary>The program an AS NESTED call of <paramref name="caller"/> names (§2023:14.9.4.3 SR15 + §2023:10.7.2), or null. Directly-contained children first; a COMMON program
    /// contained in an ancestor is visible too (nearest wins on a name clash, matching §2023:10.7.2's scope), except from
    /// within that common program's own subtree unless it is RECURSIVE (§2023:8.4.6.3 SR2), the exception
    /// the run-time resolver applies through the same <see cref="ProgramNameScope"/>.
    /// <para>The key is the child's program-name, and that is its externalized name: §2023:11.10.3 SR2 ("Literal-1 shall not
    /// be specified in a program that is contained within another program", COBOL1795) means no contained program
    /// has an AS literal, so the run-time <c>ProgramTable</c>'s match on the externalized name finds the same unit
    /// (no spelling pair exists that could disagree).</para>
    /// <para>Its signature (<see cref="ElementBinders.SignatureOf"/>) carries the RETURNING item as well as the formals: §2023:14.9.4.3 SR25
    /// makes §2023:14.8.3, Returning items apply to a Format-2 CALL exactly as §2023:14.8.2 applies to its arguments, and
    /// with AS NESTED both halves of that pair are statically known. Carrying only the formals is what left the
    /// RETURNING half unchecked: the same shape as <c>UserFunctionSignature</c>, which has carried both since
    /// it was written.</para></summary>
    internal BoundUnit? NestedCallable(BoundUnit caller, ExternalizedProgramName name) =>
        // Arms 1 and 3 of the one scope rule: AS NESTED does not reach the caller itself by arm 2; a COMMON and RECURSIVE one reaches itself by arm 3 (§2023:8.4.6.3 SR2).
        InScope(caller, Contained(_named, caller, static units => units.ToLookup(static u => new ExternalizedProgramName(u.Name)))[name], nestedOnly: true);

    /// <summary>The programs that the outermost program of <paramref name="unit"/> contains, directly or indirectly, by <paramref name="byName"/>.</summary>
    private static ILookup<ExternalizedProgramName, BoundUnit> Contained(Dictionary<BoundUnit, ILookup<ExternalizedProgramName, BoundUnit>> kept, BoundUnit unit,
        Func<IEnumerable<BoundUnit>, ILookup<ExternalizedProgramName, BoundUnit>> byName)
    {
        var outermost = unit.Outermost;
        if (!kept.TryGetValue(outermost, out var contained)) kept.Add(outermost, contained = byName(CompilationGroupRules.Containees(outermost)));
        return contained;
    }
}
