// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;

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

    /// <summary>Every program this provider holds that declares the name <paramref name="word"/> in its PROGRAM-ID paragraph and
    /// that a source element at <paramref name="position"/> may name by it (§2023:12.3.8.3 SR14: a prototype of the group, a
    /// definition "specified previously" in it, or a program of the external repository), in the order the provider prefers them.
    /// <para>With <paramref name="otherThan"/> null this is D-R3 step 2, asked of an entry that writes no literal: the first program is
    /// the specifier's answer, so a repository entry that cannot be read is a finding of the compilation. With
    /// <paramref name="otherThan"/> set it is step 3's look for a DIFFERENT program: one externalized <paramref name="otherThan"/> is
    /// not listed, and what the provider cannot read is no finding at all, because the program step 1 selected supplies the
    /// details (GR10 b) ignores the repository's), so the one that shadows it is advice for REPO-13, never a fault of this
    /// compilation.</para></summary>
    IEnumerable<ProgramAnswer> ProgramsByWord(string word, int position, string? otherThan);

    /// <summary>The function twin of <see cref="ProgramsByWord"/> (§2023:12.3.8.3 SR10; §2023:8.4.6.7: a definition "that follows that
    /// function definition within the compilation group", or one in the external repository).</summary>
    IEnumerable<FunctionAnswer> FunctionsByWord(string word, int position, string? otherThan);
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

/// <summary>What the resolver found for a specifier: the <paramref name="Answer"/>, and — D-R3 step 3 — the
/// <paramref name="Shadowed"/> unit that declares the same word under another externalized name, or null.</summary>
internal sealed record RepositoryResolution<T>(T Answer, T? Shadowed) where T : class, IRepositoryAnswer;

/// <summary>
/// ⛔ THE REPOSITORY SPECIFIER RESOLVER (DESIGN-external-repository §8.0, §8.2, §8.3): every program-specifier and
/// function-specifier of the compilation group resolves here, over the providers in their search order — the group
/// first, then the external repository (§2023:12.3.8.4 GR10 / GR11 a) and b) before c)) — by the one rule of
/// <see cref="RepositoryNameRule"/> (determination D-R3).
/// <para>A specifier no provider answers is REPO-1 (§2023:8.2 step 4, §2023:8.3), reported once per specifier by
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

    /// <summary>⛔ REPO-1 (ISO §2023:12.3.8.3 SR14 for a program, SR10 for a function; DESIGN-external-repository §14) for the
    /// <paramref name="specifier"/> — the REPOSITORY entry of the written <c>PROGRAM</c> / <c>FUNCTION <paramref name="word"/> [AS literal]</c> whose
    /// externalized name is <paramref name="externalizedName"/> (the literal, when <paramref name="byLiteral"/>) — that no provider answered, at the edition's current position
    /// (the caller places it on the specifier): once per specifier, however many source elements inherit it, and not at all
    /// when the external repository refused it with a finding of its own.</summary>
    public void ReportUnanswered(Antlr4.Runtime.ParserRuleContext specifier, RepositoryFamily family, string word, string externalizedName, bool byLiteral, EditionContext edition)
    {
        if (!_reported.Add(specifier)) return;
        // The specifier declares no prototype a reference can resolve to, and its refusal is reported here or by the external
        // repository's finding: each reference through the word answers through the entry on the refusal ledger.
        edition.NoteEntryRefusalReported(specifier);
        if (External.Refused(family, byLiteral ? null : word, externalizedName)) return;
        edition.Error(DiagnosticCatalog.RepositorySpecifierUnanswered,
            RepositoryNameRule.Unanswered(family, word, externalizedName, byLiteral, External.Searched(family, externalizedName), edition.Edition));
    }

    /// <summary>The program a REPOSITORY entry <c>PROGRAM <paramref name="word"/> [AS literal-3]</c> names —
    /// <paramref name="externalizedName"/> is literal-3 (<paramref name="byLiteral"/>), or the word itself when no AS is written (GR10
    /// NOTE 1) — as seen by a source element at <paramref name="position"/>: GR10 a) / b) / c) by externalized name, then the program
    /// SR14 admits by its name alone. Null: no provider answers.</summary>
    public RepositoryResolution<ProgramAnswer>? ResolveProgram(string word, string externalizedName, bool byLiteral, int position) =>
        Resolve(externalizedName, byLiteral, p => p.Program(externalizedName, position), (p, otherThan) => p.ProgramsByWord(word, position, otherThan));

    /// <summary>The function twin of <see cref="ResolveProgram"/> for <c>FUNCTION <paramref name="word"/> [AS literal-5]</c>: GR11 a) /
    /// b) / c) by externalized name (NOTE 2), then the function SR10 and §2023:8.4.6.7 admit by its user-function-name. The answer's
    /// signature carries the function's own word; the caller gives it the entry's, which is how the element refers to it.</summary>
    public RepositoryResolution<FunctionAnswer>? ResolveFunction(string word, string externalizedName, bool byLiteral, int position) =>
        Resolve(externalizedName, byLiteral, p => p.Function(externalizedName, position), (p, otherThan) => p.FunctionsByWord(word, position, otherThan));

    /// <summary>D-R3 (<see cref="RepositoryNameRule"/>) over the providers in order. Step 3 is asked only of a step 1 answer: a step 2
    /// answer IS the unit the word names. Which units an element can see under a word is the one rule each provider's word list
    /// states, so the warning never names a unit the search itself ignores.</summary>
    private RepositoryResolution<T>? Resolve<T>(string externalizedName, bool byLiteral, Func<IRepositoryProvider, T?> byName,
        Func<IRepositoryProvider, string?, IEnumerable<T>> byWord) where T : class, IRepositoryAnswer
    {
        T? FirstOfWord(string? otherThan) => _providers.SelectMany(p => byWord(p, otherThan)).FirstOrDefault();
        var answer = RepositoryNameRule.Answer(byLiteral, () => _providers.Select(byName).FirstOrDefault(static a => a is not null), () => FirstOfWord(null));
        if (answer is null) return null;
        bool byExternalizedName = ExternalizedNames.Same(answer.ExternalizedName, externalizedName);
        return new RepositoryResolution<T>(answer, byExternalizedName ? FirstOfWord(answer.ExternalizedName) : null);
    }
}
