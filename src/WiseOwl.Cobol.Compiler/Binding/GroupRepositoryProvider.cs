// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE ONE SEARCH OF THE COMPILATION GROUP THAT A REPOSITORY SPECIFIER RESOLVES THROUGH (ISO
/// §2023:12.3.8.4 GR10 for a program-prototype-name, GR11 for a function-prototype-name — one sentence written twice,
/// which is why it is one function here, <see cref="Find"/>; DESIGN-external-repository §8.0, §8.2, §8.3). It is the
/// group's <see cref="IRepositoryProvider"/>: <see cref="RepositoryResolver"/> asks it first and applies the rules that
/// span providers (determination D-R3) once, over every provider.
/// <para>The rule, in full (<c>cite.py --check 12.3.8.4 "specified previously in the same compilation group"</c>):</para>
/// <list type="number">
/// <item>a) the externalized name of the prototype is the externalized name of a DEFINITION "specified PREVIOUSLY in
/// the same compilation group" — the details come from that definition;</item>
/// <item>b) otherwise, it is the externalized name of a PROTOTYPE definition "specified in the same compilation
/// group" (NOT "previously": §2023:10.6.2 SR1 puts every prototype ahead of every other unit anyway) — the details come
/// from the prototype definition;</item>
/// <item>c) otherwise the details come from the external repository — another provider's answer, never this one's.</item>
/// </list>
/// <para><b>"Previously" is a POSITION, not a membership.</b> A membership test would make every definition in the group visible to every
/// source element, so a REPOSITORY entry naming a definition that FOLLOWS the element would take a)'s details from it
/// (an order-blind table). The search takes the position of the referencing element
/// (<see cref="BoundUnit.SourcePosition"/>, or a class's own start) and reads only the definitions that start strictly
/// before it. A prototype and its definition must have the same signature (§2023:10.6.2 SR2/SR3, COBOL1513), so a) and
/// b) never disagree on the details; the observable difference is a definition WITHOUT a prototype that follows its
/// caller, which is c).</para>
/// <para><b>Matched by EXTERNALIZED name</b> for a) and b) (GR10 a) / GR11 a) say "the externalized name" three
/// times). A table that merges a prototype with a definition of the same WORD would drop the
/// prototype's <c>AS literal-1</c> (§2023:11.5.4 GR2: literal-1 "is the name of the function prototype that is
/// externalized to the operating environment") whenever a definition happens to share its word. The WORD has one
/// job: the candidates <see cref="ProgramsByWord"/> and <see cref="FunctionsByWord"/> list for D-R3 steps 2 and 3
/// (§2023:12.3.8.3 SR14, SR10), the units the group tier of the symbol table keys under the word
/// (<see cref="ProcedureUnitNames.Named"/>), read here in the rule's order.</para>
/// </summary>
internal sealed class GroupRepositoryProvider : IRepositoryProvider
{
    private readonly List<BoundUnit> _functions = [];
    private readonly List<BoundUnit> _programs = [];
    private readonly ElementBinders _binders;   // each unit's signature is its binder's linkage facts
    private readonly ProcedureUnitNames _unitNames;   // the group tier's units by word: the one answer to which carry a word

    /// <summary>The group's FUNCTION-ID units (definitions and prototypes — §2023:9.4 puts them in the function namespace)
    /// and its OUTERMOST PROGRAM-ID units (a contained program is part of its container's definition and is reachable
    /// only through §2023:14.9.4.3 SR15's AS NESTED, which has its own table), in source order.</summary>
    public GroupRepositoryProvider(IReadOnlyList<BoundUnit> units, ProcedureUnitNames unitNames, ElementBinders binders)
    {
        _binders = binders;
        _unitNames = unitNames;
        foreach (var u in units)
            if (u.IsFunction) _functions.Add(u);
            else if (u.Parent is null) _programs.Add(u);
    }

    /// <summary>⛔ GR10 / GR11 a) then b), as seen by a source element that starts at <paramref name="position"/>: the
    /// units <paramref name="matches"/> accepts that may supply a prototype's details, in the rule's own order — every
    /// definition that starts strictly before the element, then every prototype definition, each in source order. The
    /// first is the unit that supplies the details (<see cref="Find"/>); none is c). The predicate is the
    /// externalized-name test for GR10 / GR11; for D-R3 steps 2 and 3, <paramref name="units"/> are already the units the symbol
    /// table keys under the word (<see cref="ProcedureUnitNames.Named"/>) and every one matches.</summary>
    private static IEnumerable<BoundUnit> Candidates(IReadOnlyList<BoundUnit> units, Func<BoundUnit, bool> matches, int position)
    {
        foreach (var u in units)
            if (!u.IsPrototype && u.SourcePosition < position && matches(u)) yield return u;
        foreach (var u in units)
            if (u.IsPrototype && matches(u)) yield return u;
    }

    private static BoundUnit? Find(List<BoundUnit> units, Func<BoundUnit, bool> matches, int position) =>
        Candidates(units, matches, position).FirstOrDefault();

    private static Func<BoundUnit, bool> Externalized(string externalized) =>
        u => ExternalizedNames.Same(u.ExternalizedName, externalized);

    /// <inheritdoc/>
    public ProgramAnswer? Program(string externalizedName, int position) =>
        Find(_programs, Externalized(externalizedName), position) is { } u ? ProgramAnswerOf(u) : null;

    /// <inheritdoc/>
    public FunctionAnswer? Function(string externalizedName, int position) =>
        Find(_functions, Externalized(externalizedName), position) is { } u ? FunctionAnswerOf(u) : null;

    /// <inheritdoc/>
    public IEnumerable<ProgramAnswer> ProgramsByWord(string word, int position, string? otherThan) =>
        ByWord(word, functions: false, position, otherThan).Select(ProgramAnswerOf);

    /// <inheritdoc/>
    public IEnumerable<FunctionAnswer> FunctionsByWord(string word, int position, string? otherThan) =>
        ByWord(word, functions: true, position, otherThan).Select(FunctionAnswerOf);

    private IEnumerable<BoundUnit> ByWord(string word, bool functions, int position, string? otherThan) =>
        Candidates(_unitNames.Named(word, functions), static _ => true, position)
            .Where(u => otherThan is null || !ExternalizedNames.Same(u.ExternalizedName, otherThan));   // D-R3 step 3: a DIFFERENT unit

    /// <summary>The user-defined functions a source element at <paramref name="position"/> can see by WORD, without a
    /// REPOSITORY entry resolving them: every function unit that may supply details as of the element, in D-R3 step 2's order
    /// (each definition specified before the element, then each prototype, in source order), so each word's FIRST answer is its
    /// function. The symbol table keys them by word (<see cref="RepositoryPrototypeBinder.ResolveFunctions"/>), and the entries of the
    /// element's own specifiers replace them; the rest is what lets a reference to a function the element did not declare say
    /// which function it could have meant. The group's alone: a later-compiled unit reaches a repository function only through a
    /// REPOSITORY specifier (§2023:8.4.6.7), so no other provider has a counterpart.</summary>
    public IEnumerable<FunctionAnswer> FunctionsVisibleAt(int position) =>
        Candidates(_functions, static _ => true, position).Select(FunctionAnswerOf);

    /// <summary>A program unit's answer: its signature, its externalized name and its origin.</summary>
    private ProgramAnswer ProgramAnswerOf(BoundUnit u) => new(u.ExternalizedName, _binders.SignatureOf(u), new GroupUnitOrigin(u));

    /// <summary>A function unit's answer: its signature under its own word (<see cref="RepositoryPrototypeBinder"/> re-words it with the
    /// referencing entry's word) and its origin.</summary>
    private FunctionAnswer FunctionAnswerOf(BoundUnit u)
    {
        var origin = new GroupUnitOrigin(u);
        var signature = _binders.SignatureOf(u);
        return new(new UserFunctionSignature(u.Name, u.ExternalizedName, signature.Returning, signature.Formals,
            origin.IsDefinitionCompiledHere) { Definition = u }, origin);
    }
}
