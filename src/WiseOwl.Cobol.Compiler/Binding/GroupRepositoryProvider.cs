// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The one search of the compilation group that a REPOSITORY specifier resolves through (ISO
/// §2023:12.3.8.4 GR10 for a program-prototype-name, GR11 for a function-prototype-name, one sentence written twice,
/// which is why it is one function here, <see cref="Candidates"/>). It is the
/// group's <see cref="IRepositoryProvider"/>: <see cref="RepositoryResolver"/> asks it first and applies the rules that
/// span providers (determination D-R3) once, over every provider.
/// <para>The rule, in full:</para>
/// <list type="number">
/// <item>a) the externalized name of the prototype is the externalized name of a definition "specified previously in
/// the same compilation group", the details come from that definition;</item>
/// <item>b) otherwise, it is the externalized name of a PROTOTYPE definition "specified in the same compilation
/// group" (not "previously": §2023:10.6.2 SR1 puts every prototype ahead of every other unit anyway), the details come
/// from the prototype definition;</item>
/// <item>c) otherwise the details come from the external repository, another provider's answer, never this one's, but for a
/// definition of a later source of the same command.</item>
/// </list>
/// <para><b>The other sources of the command.</b> The sources of one command are one compilation group (§2023:3.40). That each is read as though it
/// were compiled alone (DESIGN-USER-DOCUMENTATION.md §6.2) is this compiler's choice and no provision of the standard. By that choice a definition of
/// a later source is what a unit compiled before would be, one of the external repository, and two sources may name each other. The
/// repository has to be updated for that (§2023:8.4.6.7: "if the external repository is updated"), so <c>--repository-update off</c> leaves a) and
/// b) alone. Within one source "previously" stays what it is.</para>
/// <para><b>"Previously" is a position, not a membership.</b> A membership test would make every definition in the group visible to every
/// source element, so a REPOSITORY entry naming a definition that follows the element would take a)'s details from it
/// (an order-blind table). The search takes the position of the referencing element
/// (<see cref="BoundUnit.SourcePosition"/>, or a class's own start) and reads only the definitions that start strictly
/// before it. A prototype and its definition must have the same signature (§2023:10.6.2 SR2/SR3, COBOL1513), so a) and
/// b) never disagree on the details; the observable difference is a definition without a prototype that follows its
/// caller, which is c).</para>
/// <para><b>Matched by externalized name</b> for a) and b) (GR10 a) / GR11 a) say "the externalized name" three
/// times). A table that merges a prototype with a definition of the same word would drop the
/// prototype's <c>AS literal-1</c> (§2023:11.5.4 GR2: literal-1 "is the name of the function prototype that is
/// externalized to the operating environment") whenever a definition happens to share its word. The word has one
/// job: the candidates <see cref="Declaring"/> lists for D-R3 steps 2 and 3
/// (§2023:12.3.8.3 SR14, SR10), the units the group tier of the symbol table keys under the word
/// (<see cref="ProcedureUnitNames.Named"/>), read here in the rule's order.</para>
/// </summary>
internal sealed class GroupRepositoryProvider : IRepositoryProvider
{
    private readonly ILookup<string, BoundUnit> _functions;   // by externalized name, each name's in source order
    private readonly ILookup<string, BoundUnit> _programs;
    private readonly IReadOnlyList<Frontend.Pipeline.SourcePart> _sources;   // of a compilation of several whose later sources answer; else none
    private readonly ElementBinders _binders;   // each unit's signature is its binder's linkage facts
    private readonly ProcedureUnitNames _unitNames;   // the group tier's units by word: the one answer to which carry a word

    /// <summary>The group's FUNCTION-ID units (definitions and prototypes, §2023:9.4 puts them in the function namespace)
    /// and its outermost PROGRAM-ID units (a contained program is part of its container's definition and is reachable
    /// only through §2023:14.9.4.3 SR15's AS NESTED, which has its own table), in source order.</summary>
    /// <param name="units">The group's units.</param>
    /// <param name="unitNames">The units by word.</param>
    /// <param name="binders">The units' binders.</param>
    /// <param name="sources">The sources of a compilation of several, where a later one answers a specifier of an earlier one; none where
    /// only what was specified before does.</param>
    public GroupRepositoryProvider(IReadOnlyList<BoundUnit> units, ProcedureUnitNames unitNames, ElementBinders binders,
        IReadOnlyList<Frontend.Pipeline.SourcePart> sources)
    {
        _sources = sources;
        _binders = binders;
        _unitNames = unitNames;
        _functions = units.Where(static u => u.IsFunction).ToLookup(static u => u.ExternalizedName, ExternalizedNames.Comparer);
        _programs = units.Where(static u => !u.IsFunction && u.Parent is null).ToLookup(static u => u.ExternalizedName, ExternalizedNames.Comparer);
    }

    /// <summary>GR10 / GR11 a) then b), as seen by a source element that starts at <paramref name="position"/>: the
    /// ones of <paramref name="units"/> that may supply a prototype's details, in the rule's own order, every
    /// definition that starts strictly before the element, then every prototype definition, then every later definition of another
    /// source, each in source order. The
    /// first is the unit that supplies the details; none is c). For GR10 / GR11 the units are those of the externalized
    /// name; for D-R3 steps 2 and 3, those the symbol table keys under the word (<see cref="ProcedureUnitNames.Named"/>).</summary>
    private IEnumerable<BoundUnit> Candidates(IEnumerable<BoundUnit> units, int position)
    {
        foreach (var u in units)
            if (!u.IsPrototype && u.SourcePosition < position) yield return u;
        foreach (var u in units)
            if (u.IsPrototype) yield return u;
        if (_sources.Count == 0) yield break;
        foreach (var u in units)
            if (!u.IsPrototype && u.SourcePosition >= position && SourceAt(u.SourcePosition) != SourceAt(position)) yield return u;
    }

    /// <summary>The source of a compilation of several that holds <paramref name="position"/>.</summary>
    private Frontend.Pipeline.SourcePart SourceAt(int position) => _sources.Last(s => s.Start <= position);

    /// <inheritdoc/>
    public ProgramAnswer? Program(string externalizedName, int position) =>
        Candidates(_programs[externalizedName], position).FirstOrDefault() is { } u ? ProgramAnswerOf(u) : null;

    /// <inheritdoc/>
    public FunctionAnswer? Function(string externalizedName, int position) =>
        Candidates(_functions[externalizedName], position).FirstOrDefault() is { } u ? FunctionAnswerOf(u) : null;

    /// <inheritdoc/>
    public IEnumerable<NamedUnit> Declaring(RepositoryFamily family, string word, int position) =>
        Candidates(_unitNames.Named(word, functions: family == RepositoryFamily.Function), position)
            .Select(u => new NamedUnit(u.ExternalizedName, new GroupUnitOrigin(u).Describe(RepositoryIndexCache.KindWord(family))));

    /// <summary>The user-defined function a source element at <paramref name="position"/> sees by <paramref name="word"/>, without a
    /// REPOSITORY entry resolving it: of the function units of the word that may supply details as of the element, the first in D-R3 step 2's order
    /// (each definition specified before the element, then each prototype, in source order). The symbol table asks it of a word that none of the
    /// element's own specifiers answers (<see cref="RepositoryPrototypeBinder.ResolveFunctions"/>); it is what lets a reference to a function the element did not declare say
    /// which function it could have meant. The group's alone: a later-compiled unit reaches a repository function only through a
    /// REPOSITORY specifier (§2023:8.4.6.7), so no other provider has a counterpart.</summary>
    public FunctionAnswer? FunctionVisibleAt(string word, int position) =>
        Candidates(_unitNames.Named(word, functions: true), position).FirstOrDefault() is { } u ? FunctionAnswerOf(u) : null;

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
