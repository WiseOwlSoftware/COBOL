// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// Every compile-time input that changes what a carried definition's source means (<see cref="CarriedDefinition"/>; ISO §2023:9.3.12: an expansion "is treated in all
/// respects the same as if it were a class that is not a parameterized class").
/// A parameterized definition published to the external repository is expanded by a compilation that was not the one
/// it was written for, so the expansion is made under this state, not the expanding compilation's: the importer re-lexes the
/// recorded source at <see cref="Target"/> with the recorded <see cref="CobolWordsMap"/>, and the
/// expansion's own assembly is compiled with the directive lines the three text members state. The text members are directive
/// lines (free-form source), so the one directive processor that read them the first time reads them again; a state with none is
/// the empty string. These records live in the model layer because the emitter writes them and may read only the model.
/// <para><b>Exhaustive by a drift test</b> (<c>CompileStateDriftTests</c>): every member of <c>CompilerDriver.Options</c> and
/// every member of <c>BindSession</c> is a field here, or is named in that test's list of what changes no meaning, with its
/// reason. A new option that the test does not know is red before it can be silently dropped from a skeleton.</para>
/// </summary>
/// <param name="Edition">The year of <c>CompilerDriver.Options.Edition</c>.</param>
/// <param name="Acceptance">What <c>CompilerDriver.Options.Edition</c> accepts beyond the standard.</param>
/// <param name="Compatibility">The compatibility mode of <c>CompilerDriver.Options.Edition</c>.</param>
/// <param name="SignEncoding"><c>Options.SignEncoding</c> (the over-punch convention is baked into every emitted profile).</param>
/// <param name="FlagExtensions"><c>Options.FlagExtensions</c> (it only adds warnings, but a skeleton states every option the
/// expanding compile could read, so the key and the separate compile agree on it).</param>
/// <param name="NumericDisplay"><c>Options.NumericDisplay</c> (the form DISPLAY and ACCEPT give a numeric operand).</param>
/// <param name="CobolWordsMap"><c>BindSession.CobolWords</c> as the <c>&gt;&gt;COBOL-WORDS</c> directive lines that state it.</param>
/// <param name="DirectiveFolds"><c>BindSession.Turn</c>, <c>Propagate</c>, <c>RefModZeroLength</c> and <c>LeapSecond</c> folded at
/// the definition's first line, as the directive lines that state that fold.</param>
/// <param name="CompilationVariables"><c>BindSession.CompilationVariables</c> as of the definition, as <c>&gt;&gt;DEFINE</c>
/// lines (a constant's FROM reads one).</param>
internal sealed record CompileState(int Edition, Acceptance Acceptance, CompatibilityMode Compatibility, SignEncoding SignEncoding, bool FlagExtensions,
    RepositoryNumericDisplay NumericDisplay, string CobolWordsMap, string DirectiveFolds, string CompilationVariables)
{
    /// <summary>The edition the source is read at, with what is accepted beyond it.</summary>
    public EditionInfo Target => EditionInfo.Of(Edition, Acceptance, Compatibility);

    /// <summary>The step of acceptance as the repository records it: the option's name without its hyphens, null for a compilation with neither.</summary>
    public string? AcceptanceSpelling => Acceptance == Acceptance.Default ? null : ClosedSetOption<Acceptance>.SpellingOf(Acceptance);

    /// <summary>The compatibility mode as the repository records it: the command line's spelling, null for none.</summary>
    public string? CompatibilitySpelling =>
        Compatibility == CompatibilityMode.None ? null : ClosedSetOption<CompatibilityMode>.SpellingOf(Compatibility);

    /// <summary>Does <paramref name="other"/> bind a source the way this state does? Every member but <see cref="FlagExtensions"/>, which
    /// only adds warnings. The one answer for both questions that need it: whether an expansion of a skeleton read from the repository may
    /// be compiled in a group's own assembly (<c>ExpansionPlacementPass</c>), and whether the group's screens of that text say what the
    /// skeleton's own compilation said (<c>CompilationGroupBinder.Bind</c>).</summary>
    public bool BindsAs(CompileState other) => this with { FlagExtensions = false } == other with { FlagExtensions = false };
}

/// <summary>One class-specifier or interface-specifier of a skeleton's own REPOSITORY paragraph that is not a formal: the word
/// it declares and the identity it stands for (ISO §2023:12.3.8.4 GR2: the literal, else the word). The expansion binds the skeleton's
/// own words to these identities wherever it is made, and its key holds the record of what each names.</summary>
internal sealed record ResolutionRecord(string Word, bool IsInterface, string Identity);

/// <summary>A definition a module carries so that another compilation can bind it again:
/// its source after text manipulation, the resolution of each class-specifier and interface-specifier of its
/// own REPOSITORY paragraph, and the <see cref="CompileState"/> it was compiled under. The re-binding compilation reads the source under that
/// state and binds the definition's own words to those resolutions, never to its own options or words, so the definition means there what it
/// meant where it was written. A skeleton carries one (<see cref="SkeletonRecord.Definition"/>), so that it can be expanded.</summary>
/// <param name="Source">The on-channel token text from <c>CLASS-ID</c> / <c>INTERFACE-ID</c> to the end marker (<c>SkeletonText</c>).</param>
/// <param name="Resolutions">The class-specifiers and interface-specifiers of the definition's own REPOSITORY paragraph that are not
/// formals, each with the identity it stood for.</param>
/// <param name="State">The compile-time inputs that change what <paramref name="Source"/> means.</param>
internal sealed record CarriedDefinition(string Source, RecordList<ResolutionRecord> Resolutions, CompileState State)
{
    /// <summary>The digest a copy of the class is made from (<see cref="CopiedDefinition.Digest"/>), which the copy verifies the deployed class
    /// still carries.</summary>
    public string Digest => CopiedDefinition.Digest(Source, State.Edition, State.AcceptanceSpelling, State.CompatibilitySpelling, State.SignEncoding, State.NumericDisplay,
        State.CobolWordsMap, State.DirectiveFolds, State.CompilationVariables, [.. Resolutions.Select(r => r.Word)],
        [.. Resolutions.Select(r => r.IsInterface)], [.. Resolutions.Select(r => r.Identity)]);
}

/// <summary>What a parameterized class or interface publishes: its
/// formals with the kind each is declared as, and its <see cref="CarriedDefinition"/>.</summary>
internal sealed record SkeletonRecord(RecordList<string> Formals, RecordList<bool> FormalIsInterface, CarriedDefinition Definition);

/// <summary>What an expansion publishes beside its class record: the definition it expands and the
/// actuals, all by externalized name, the <see cref="Key"/> that says what it means, and whether it is the only unit of an
/// assembly of its own (placement (a)) or lives in the expanding group's assembly (placement (b)). <see cref="Parts"/> are the labeled
/// digests of the components the key is made of (<c>ExpansionKey.Of</c>), so a compilation that finds this expansion stale can say
/// which component changed. <see cref="Homes"/> are the simple names of the assemblies the classes it names lived in when it was made (each
/// resolution in turn, then each actual; empty for a class the standard supplies): the key hashes a class's record, not its home, so
/// they say which classes the expansion's code was compiled against.</summary>
internal sealed record ExpansionIdentity(string DefinitionIdentity, RecordList<string> ActualIdentities, string Key, RecordList<string> Parts,
    RecordList<string> Homes, bool OwnAssembly);
