// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ ONE SOURCE OF REPOSITORY ANSWERS (DESIGN-external-repository §8.0): the compilation group
/// (<see cref="GroupRepositoryProvider"/>) and the external repository (<see cref="RepositoryIndexCache"/>). Each
/// answers by EXTERNALIZED name (ISO §2023:12.3.8.4 GR10 / GR11 a)–c)) and lists the units that declare a WORD (determination
/// D-R3 steps 2 and 3; §2023:12.3.8.3 SR10, SR14). A provider states only what it holds; the rule that spans providers and kinds
/// lives once, in <see cref="RepositoryNameRule"/>.
/// </summary>
internal interface IRepositoryProvider
{
    /// <summary>The details of the program whose externalized name is <paramref name="externalizedName"/>, as a source
    /// element that starts at <paramref name="position"/> (its own start, or a class's)
    /// sees them: GR10 a) / b) in the group, c) in the external repository, which has no source order. Null when this
    /// provider holds none.</summary>
    ProgramAnswer? Program(string externalizedName, int position);

    /// <summary>GR11 a) / b) / c)'s twin of <see cref="Program"/> for a function.</summary>
    FunctionAnswer? Function(string externalizedName, int position);

    /// <summary>Every unit of <paramref name="family"/> this provider holds that declares the name <paramref name="word"/> in its
    /// identification division and that a source element at <paramref name="position"/> may name by it (§2023:12.3.8.3 SR14 and SR10: a prototype
    /// of the group, a definition "specified previously" in it, or a unit of the external repository; §2023:8.4.6.7), in the order the provider
    /// prefers them: the units determination D-R3 (<see cref="RepositoryNameRule.Select"/>) chooses among by word. Nothing is reported: the
    /// one selected is then asked for by its externalized name, and a fault of its entry is that question's finding.</summary>
    IEnumerable<NamedUnit> Declaring(RepositoryFamily family, string word, int position);
}

/// <summary>Where a repository answer's details come from (DESIGN-external-repository §8.0): a unit of the compilation
/// group (<see cref="GroupUnitOrigin"/>), or an entry of the external repository (<see cref="RepositoryEntryOrigin"/>).</summary>
internal closed record RepositoryOrigin
{
    /// <summary>True when the element the answer names is a DEFINITION this compilation group compiles, so the program
    /// or function a CALL through it activates is the one whose formals the bind checked (§2023:14.9.4.4 GR3d) can find no
    /// difference at run time; §2023:4.2's <c>CalleeCompiledHere</c>). False for a prototype definition (its program is
    /// compiled elsewhere, GR10 b) / GR11 b)) and for a repository entry (c)).</summary>
    public abstract bool IsDefinitionCompiledHere { get; }

    /// <summary>How a diagnostic names the answer's unit: <c>the function F AS "G"</c>, <c>a function prototype …</c>.</summary>
    public abstract string Describe(string kind);
}

/// <summary>A unit of the compilation group.</summary>
internal sealed record GroupUnitOrigin(BoundUnit Unit) : RepositoryOrigin
{
    public override bool IsDefinitionCompiledHere => !Unit.IsPrototype;

    public override string Describe(string kind) =>
        DescribeGroupUnit(Unit.IsPrototype ? $"a {kind} prototype" : $"the {kind}", Unit.WrittenName, Unit.ExternalizedName);

    /// <summary>How a diagnostic names a unit of the group, a class or an interface included.</summary>
    public static string DescribeGroupUnit(string kind, string word, string externalizedName) =>
        $"{kind} {word} AS \"{externalizedName}\" of this compilation group";
}

/// <summary>What a provider answers for a program or a function: the unit's own externalized name, by which it is activated, and
/// where its details come from.</summary>
internal interface IRepositoryAnswer
{
    string ExternalizedName { get; }

    RepositoryOrigin Origin { get; }
}

/// <summary>A program's details and where they come from.</summary>
internal sealed record ProgramAnswer(string ExternalizedName, CalleeSignature Signature, RepositoryOrigin Origin) : IRepositoryAnswer;

/// <summary>A function's details (under the answering unit's own word) and where they come from.</summary>
internal sealed record FunctionAnswer(UserFunctionSignature Signature, RepositoryOrigin Origin) : IRepositoryAnswer
{
    public string ExternalizedName => Signature.Externalized;
}

/// <summary>What the resolver found for a specifier: the <paramref name="Unit"/> it names, and that unit's details, or null when it names none
/// or the entry that has them cannot be read.</summary>
internal sealed record RepositoryResolution<T>(SpecifiedUnit Unit, T? Answer) where T : class, IRepositoryAnswer;

/// <summary>
/// ⛔ THE REPOSITORY SPECIFIER RESOLVER (DESIGN-external-repository §8.0, §8.2, §8.3): every program-specifier and
/// function-specifier of the compilation group resolves here, over the providers in their search order — the group
/// first, then the external repository (§2023:12.3.8.4 GR10 / GR11 a) and b) before c)) — by the one rule of
/// <see cref="RepositoryNameRule"/> (determination D-R3).
/// <para>A specifier no provider answers is REPO-1 (§2023:8.2 step 4, §2023:8.3), and one whose word several units declare COBOL1508, reported once per specifier by
/// <see cref="ReportUnanswered"/>, unless the external repository's own finding already refused it
/// (<see cref="RepositoryIndexCache.Refused"/>).</para>
/// </summary>
internal sealed class RepositoryResolver(GroupRepositoryProvider group, RepositoryIndexCache external)
{
    private readonly IReadOnlyList<IRepositoryProvider> _providers = [group, external];
    private readonly HashSet<object> _reported = new(ReferenceEqualityComparer.Instance);

    /// <summary>The group's provider, for what only the group holds (<see cref="GroupRepositoryProvider.FunctionsVisibleAt"/>).</summary>
    public GroupRepositoryProvider Group { get; } = group;

    /// <summary>The external repository's provider, for the entries §2023:9.2's check compares against.</summary>
    public RepositoryIndexCache External { get; } = external;

    /// <summary>⛔ The refusal of a <paramref name="specifier"/> without details (ISO §2023:12.3.8.3 SR14 for a program, SR10 for a function;
    /// DESIGN-external-repository §14) — the REPOSITORY entry of the written <c>PROGRAM</c> / <c>FUNCTION <paramref name="word"/> [AS literal]</c> whose
    /// externalized name is <paramref name="externalizedName"/> (the literal, when <paramref name="byLiteral"/>) — at the edition's current position
    /// (the caller places it on the specifier): once per specifier, however many source elements inherit it, and not at all
    /// when the external repository refused it with a finding of its own (<see cref="Refused"/>).</summary>
    public void ReportUnanswered(Antlr4.Runtime.ParserRuleContext specifier, RepositoryFamily family, string word, string externalizedName, bool byLiteral,
        SpecifiedUnit unit, EditionContext edition)
    {
        if (!_reported.Add(specifier)) return;
        // The specifier declares no prototype a reference can resolve to, and its refusal is reported here or by the external
        // repository's finding: each reference through the word answers through the entry on the refusal ledger.
        edition.NoteEntryRefusalReported(specifier);
        if (!Refused(family, externalizedName, unit))
            RepositoryNameRule.ReportUnanswered(family, word, externalizedName, byLiteral, unit, () => External.Searched(family, externalizedName), edition);
    }

    /// <summary>Whether the external repository reported a finding of its own for a specifier that states <paramref name="externalizedName"/> and
    /// names <paramref name="unit"/>: asked by the name it states, or by the one its word gave.</summary>
    public bool Refused(RepositoryFamily family, string externalizedName, SpecifiedUnit unit) =>
        External.Refused(family, externalizedName) || unit.ExternalizedName is { } selected && External.Refused(family, selected);

    /// <summary>What a REPOSITORY entry <c>PROGRAM <paramref name="word"/> [AS literal-3]</c> names —
    /// <paramref name="externalizedName"/> is literal-3 (<paramref name="byLiteral"/>), or the word itself when no AS is written (GR10
    /// NOTE 1) — as seen by a source element at <paramref name="position"/>.</summary>
    public RepositoryResolution<ProgramAnswer> ResolveProgram(string word, string externalizedName, bool byLiteral, int position) =>
        Resolve(RepositoryFamily.Program, word, externalizedName, byLiteral, position, (p, name) => p.Program(name, position));

    /// <summary>The function twin of <see cref="ResolveProgram"/> for <c>FUNCTION <paramref name="word"/> [AS literal-5]</c> (GR11, NOTE 2). The answer's
    /// signature carries the function's own word; the caller gives it the entry's, which is how the element refers to it.</summary>
    public RepositoryResolution<FunctionAnswer> ResolveFunction(string word, string externalizedName, bool byLiteral, int position) =>
        Resolve(RepositoryFamily.Function, word, externalizedName, byLiteral, position, (p, name) => p.Function(name, position));

    /// <summary>D-R3 (<see cref="RepositoryNameRule.Select"/>) over the providers in order, then the details of the unit selected by its
    /// externalized name, GR10's and GR11's a), b), c). Which units an element can see under a word is the one rule each provider's word
    /// list states, so no report names a unit the search itself ignores.</summary>
    private RepositoryResolution<T> Resolve<T>(RepositoryFamily family, string word, string externalizedName, bool byLiteral, int position,
        Func<IRepositoryProvider, string, T?> byName) where T : class, IRepositoryAnswer
    {
        T? Details(string name) => _providers.Select(p => byName(p, name)).FirstOrDefault(static a => a is not null);
        var unit = RepositoryNameRule.Select(word, byLiteral ? externalizedName : null, name => Details(name) is not null,
            () => _providers.SelectMany(p => p.Declaring(family, word, position)));
        return new RepositoryResolution<T>(unit, unit.ExternalizedName is { } selected ? Details(selected) : null);
    }
}
