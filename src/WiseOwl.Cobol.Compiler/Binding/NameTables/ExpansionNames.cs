// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>
/// The parameterized expansion's names (§2023:9.3.12, §2023:12.3.8.4 GR5 and GR8; <see cref="OoExpansion"/>): the compilation
/// group's tier of the table, before its class table exists.
/// A parameterized class or interface definition and every expansion a
/// REPOSITORY specifier asks for are class and interface definitions of the group: their names share the group's one namespace of
/// object-class-names and interface-names (§2023:8.4.6.4, §2023:8.3.2.2), and an expansion's externalized name is its identity
/// (§2023:9.3.12): the word its specifier declares belongs to that specifier's REPOSITORY paragraph, so the group holds the expansion under
/// a name of its own (<see cref="GroupNameOf"/>). The expansion runs before <see cref="ObjectClassNames"/> is built, because it makes the definitions that table is
/// built from, so its names are a table of their own here, made by <see cref="OoExpansion.Expand"/>, handed to
/// <see cref="OoClassTable"/> in the expansion's result, and asked thereafter only whether a word names a parameterized definition
/// (§2023:12.3.8.4 GR1) or one some expansion re-binds.
/// <para>The words a definition writes are no element's table either: a formal parameter-name is scoped to its definition
/// (§2023:11.3.4 GR6, §2023:11.6.4 GR4), a REPOSITORY specifier's declared name to its paragraph (§2023:12.3.8.3 SR4, SR7). Their
/// questions (<see cref="SpecifierDeclaring"/>, <see cref="RepeatedFormals"/>, <see cref="IsFormal"/>,
/// <see cref="Substitution"/>) are questions of the parse tree, asked before any element's table exists, answered here with the
/// table's one name equality as <see cref="EndMarkerNames.Agrees"/> is.</para>
/// </summary>
internal sealed class ExpansionNames
{
    /// <summary>The group's written parameterized definitions, by their name.</summary>
    private readonly Dictionary<CobolName, OoExpansion.Skeleton> _skeletons = [];

    /// <summary>The parameterized definitions another group published that an EXPANDS phrase named, by their externalized name.</summary>
    private readonly Dictionary<CobolName, OoExpansion.Skeleton> _importedSkeletons = [];

    /// <summary>The group's written definitions by their name, the parameterized ones with the others.</summary>
    private readonly Dictionary<CobolName, Written> _written = [];

    /// <summary>A written definition: its name as written, its externalized name and what it defines.</summary>
    private sealed record Written(string Name, string Identity, bool IsInterface, bool IsParameterized);

    /// <summary>The externalized name each EXPANDS phrase of the group states, with the kind it expands.</summary>
    private readonly HashSet<(string Identity, bool IsInterface)> _expansionIdentities = [];

    /// <summary>What each class-specifier and interface-specifier names (<see cref="Specified"/>), answered once.</summary>
    private readonly Dictionary<Core.RepositoryEntryContext, SpecifiedClass> _specified = new(ReferenceEqualityComparer.Instance);

    /// <summary>Every name an actual parameter may resolve to as a class (the written plain classes and every class expansion
    /// name) and as an interface.</summary>
    private readonly HashSet<CobolName> _classes = [];
    private readonly HashSet<CobolName> _interfaces = [];

    /// <summary>The distinct expansions, by externalized name (§2023:9.3.12 identity).</summary>
    private readonly Dictionary<CobolName, OoExpansion.Expansion> _expansions = [];

    /// <summary>The parameterized definition each EXPANDS phrase that makes or repeats an expansion names, in the order written.</summary>
    private readonly List<(Core.RepositoryEntryContext Entry, OoExpansion.Skeleton Of)> _expands = [];

    /// <summary>The parameterized definitions some expansion re-binds.</summary>
    private readonly HashSet<CobolName> _expanded = [];

    /// <summary>Declare a written parameterized definition; false when its name is a parameterized definition's already.</summary>
    internal bool DeclareSkeleton(OoExpansion.Skeleton skeleton) => _skeletons.TryAdd(NameKeys.Key(skeleton.Name), skeleton);

    /// <summary>The written parameterized definition the written word <paramref name="word"/> names (an EXPANDS phrase's target,
    /// a specifier's declared name), or null.</summary>
    internal OoExpansion.Skeleton? WrittenSkeleton(ParserRuleContext? word) =>
        word is null || _skeletons.Count == 0 ? null : _skeletons.GetValueOrDefault(NameKeys.Key(word.GetText()));

    /// <summary>The written parameterized class (or, <paramref name="isInterface"/>, interface) whose externalized name is
    /// <paramref name="identity"/>, or null.</summary>
    internal OoExpansion.Skeleton? SkeletonExternalized(string identity, bool isInterface) =>
        _skeletons.Values.FirstOrDefault(s => s.IsInterface == isInterface && s.Source is { } source && Runtime.Control.ExternalizedNames.Same(source.Identity, identity));

    /// <summary>What a class-specifier or interface-specifier names: the <paramref name="Unit"/> determination D-R3 selects, and whether it
    /// is a parameterized definition, which only an EXPANDS phrase of the REPOSITORY paragraph may use (§2023:12.3.8.4 GR1, GR7).</summary>
    internal sealed record SpecifiedClass(SpecifiedUnit Unit, bool IsParameterized);

    /// <summary>Which class or interface a REPOSITORY specifier names, answered once for the EXPANDS phrases (<see cref="OoExpansion"/>) and
    /// for every reference (<see cref="ObjectClassNames"/>): determination D-R3 (<see cref="RepositoryNameRule.Select"/>) for the class-specifier
    /// or interface-specifier <paramref name="entry"/> of <paramref name="word"/>, writing the literal <paramref name="literal"/> or none, over
    /// the definitions of the group, parameterized and not, the expansions it asks for and the external repository
    /// (<paramref name="importer"/>). A standard class or interface (§2023:16.1, §2023:16.2) answers its name after every definition of a program, by
    /// externalized name and by word, so a unit means one class compiled with the program's class of that name or apart from it. A specifier with an EXPANDS phrase names the
    /// expansion it creates (§2023:12.3.8.4 GR5, GR8), so it has no other answer.</summary>
    internal SpecifiedClass Specified(Core.RepositoryEntryContext entry, string word, string? literal, IOoImporter? importer)
    {
        if (_specified.TryGetValue(entry, out var known)) return known;
        if (entry.expandsPhrase() is not null) return _specified[entry] = new SpecifiedClass(new SpecifiedUnit(literal ?? word, []), IsParameterized: false);
        bool isInterface = entry.INTERFACE() is not null;
        var unit = RepositoryNameRule.Select(word, literal, name => IsParameterized(name) is not null, Declaring);
        if (unit is { ExternalizedName: null, Others.Count: 0 } && OoStandardClasses.IdentityOf(literal ?? word, isInterface) is { } standard)
            unit = new SpecifiedUnit(standard, []);
        return _specified[entry] = new SpecifiedClass(unit, unit.ExternalizedName is { } selected && IsParameterized(selected) == true);

        // Whether the class or interface externalized `name` is parameterized: the group's, then the repository's; null: none is.
        // A name the standard gives a class is looked for without the findings a search that must answer reports (IOoImporter.Publishes).
        bool? IsParameterized(string name) =>
            _written.Values.FirstOrDefault(w => w.IsInterface == isInterface && Runtime.Control.ExternalizedNames.Same(w.Identity, name)) is { } written ? written.IsParameterized
            : _expansionIdentities.Any(e => e.IsInterface == isInterface && Runtime.Control.ExternalizedNames.Same(e.Identity, name)) ? false
            : OoStandardClasses.IdentityOf(name, isInterface) is not null && importer?.Publishes(name, isInterface) != true ? null
            : importer?.Published(name, isInterface, entry) is { } kind ? kind is RepositoryUnitKind.ParameterizedClass or RepositoryUnitKind.ParameterizedInterface
            : null;

        IEnumerable<NamedUnit> Declaring()
        {
            if (_written.GetValueOrDefault(NameKeys.Key(word)) is { } own && own.IsInterface == isInterface)
                yield return new NamedUnit(own.Identity, GroupUnitOrigin.DescribeGroupUnit(
                    $"the {(own.IsParameterized ? "parameterized " : "")}{RepositoryIndexCache.KindWord(isInterface ? RepositoryFamily.Interface : RepositoryFamily.Class)}", own.Name, own.Identity));
            foreach (var published in importer?.Declaring(word, isInterface) ?? []) yield return published;
        }
    }

    /// <summary>The written parameterized definitions, in the order declared.</summary>
    internal IEnumerable<OoExpansion.Skeleton> WrittenSkeletons => _skeletons.Values;

    /// <summary>Whether the group writes any parameterized definition.</summary>
    internal bool HasWrittenSkeletons => _skeletons.Count != 0;

    /// <summary>The published parameterized definition of the externalized name <paramref name="identity"/> that an EXPANDS phrase already
    /// read; or null.</summary>
    internal OoExpansion.Skeleton? ImportedSkeleton(string identity) => _importedSkeletons.GetValueOrDefault(NameKeys.Key(identity));

    /// <summary>Record a published parameterized definition an EXPANDS phrase read, under its externalized name.</summary>
    internal void DeclareImportedSkeleton(OoExpansion.Skeleton skeleton) => _importedSkeletons[NameKeys.Key(skeleton.Source!.Identity)] = skeleton;

    /// <summary>Whether a parameterized definition of the group declares <paramref name="word"/>: what a word no specifier declares
    /// says of itself (a specifier's word names what <see cref="Specified"/> answers).</summary>
    internal bool DeclaresParameterized(string word) => _written.GetValueOrDefault(NameKeys.Key(word)) is { IsParameterized: true };

    /// <summary>Record the written definition <paramref name="name"/> (as written) and what it is externalized as; the first of a word stands,
    /// and a second is refused (COBOL0820).</summary>
    internal void DeclareWritten(ParserRuleContext name, string identity, bool isInterface, bool isParameterized) =>
        _written.TryAdd(NameKeys.Key(name.GetText()), new Written(WrittenSource.Of(name), identity, isInterface, isParameterized));

    /// <summary>Record the externalized name an EXPANDS phrase of the group gives the expansion it asks for.</summary>
    internal void DeclareExpansionIdentity(string identity, bool isInterface) => _expansionIdentities.Add((identity, isInterface));

    /// <summary>The externalized name of the written definition <paramref name="word"/> that is not parameterized, or null.</summary>
    internal string? WrittenIdentity(string word) => _written.GetValueOrDefault(NameKeys.Key(word)) is { IsParameterized: false } written ? written.Identity : null;

    /// <summary>Declare <paramref name="word"/> as a class (or, <paramref name="isInterface"/>, an interface) an actual parameter
    /// may name: a written plain definition, or an expansion's name.</summary>
    internal void DeclareDefinition(string word, bool isInterface) => (isInterface ? _interfaces : _classes).Add(NameKeys.Key(word));

    /// <summary>Whether <paramref name="word"/> is declared as a class (or, <paramref name="isInterface"/>, an interface) an
    /// actual parameter may name.</summary>
    internal bool DeclaresDefinition(string word, bool isInterface) => (isInterface ? _interfaces : _classes).Contains(NameKeys.Key(word));

    /// <summary>Declare <paramref name="expansion"/> under its externalized name, or answer the expansion that name already declares (one
    /// externalized name is one class instance, §2023:9.3.12).</summary>
    internal OoExpansion.Expansion? DeclareExpansion(OoExpansion.Expansion expansion) =>
        _expansions.TryAdd(NameKeys.Key(expansion.Identity), expansion) ? null : _expansions[NameKeys.Key(expansion.Identity)];

    /// <summary>The name the class table holds <paramref name="expansion"/> under: its word when that is its externalized name too and no
    /// written definition of the group has the word for another externalized name; else a key made of the externalized name, which no
    /// word spells (<see cref="OoClassSymbol.ImportedKey"/>). So a specifier that writes only a word finds the class of that externalized name,
    /// and never an expansion another source element gave the word to.</summary>
    internal string GroupNameOf(OoExpansion.Expansion expansion) =>
        Runtime.Control.ExternalizedNames.Same(expansion.Name, expansion.Identity)
            && (WrittenIdentity(expansion.Name) is not { } written || Runtime.Control.ExternalizedNames.Same(written, expansion.Identity)) ? expansion.Name
        : expansion.Of.IsInterface ? OoInterfaceSymbol.ImportedKey(expansion.Identity)
        : OoClassSymbol.ImportedKey(expansion.Identity);

    /// <summary>Whether an expansion the class table holds under a key of its externalized name has <paramref name="word"/> for that name:
    /// its emitted type has the word's name (<c>OoClassTableBuilder</c>), so a written definition of the word takes another.</summary>
    internal bool ExpansionTakesTypeNameOf(string word) =>
        _expansions.Count != 0 && _expansions.TryGetValue(NameKeys.Key(word), out var expansion)
        && !Runtime.Control.ExternalizedNames.Same(GroupNameOf(expansion), word);

    /// <summary>Record that the EXPANDS phrase of the specifier <paramref name="entry"/> names <paramref name="of"/>.</summary>
    internal void DeclareExpands(Core.RepositoryEntryContext entry, OoExpansion.Skeleton of) => _expands.Add((entry, of));

    /// <summary>The specifiers whose EXPANDS phrase names a parameterized definition, each with it (<see cref="ObjectClassNames.RecordExpands"/>).</summary>
    internal IReadOnlyList<(Core.RepositoryEntryContext Entry, OoExpansion.Skeleton Of)> Expands => _expands;

    /// <summary>Record that some expansion re-binds the parameterized definition <paramref name="word"/>.</summary>
    internal void MarkExpanded(string word) => _expanded.Add(NameKeys.Key(word));

    /// <summary>Whether some expansion re-binds the parameterized definition <paramref name="word"/>: it is then checked through
    /// its expansions, never also as itself (one fact, one diagnostic).</summary>
    internal bool IsExpanded(string word) => _expanded.Count != 0 && _expanded.Contains(NameKeys.Key(word));

    // ---- questions of a definition's own words, asked of the parse tree --------------------------------------------------------

    /// <summary>The class-specifier or interface-specifier of <paramref name="entries"/> (one REPOSITORY paragraph's) that declares
    /// <paramref name="word"/> (object-class-name-1 or interface-name-2), the first in the order written, or null.
    /// <paramref name="specifierOnly"/> skips an entry with an EXPANDS phrase (an expansion, not a specifier of a written class);
    /// <paramref name="isInterface"/>, when set, admits only an entry of that kind.</summary>
    internal static Core.RepositoryEntryContext? SpecifierDeclaring(IEnumerable<Core.RepositoryEntryContext> entries, string word,
        bool specifierOnly = false, bool? isInterface = null)
    {
        var key = NameKeys.Key(word);
        foreach (var r in entries)
            if ((!specifierOnly || r.expandsPhrase() is null)
                && (isInterface is not { } kind || (r.INTERFACE() is not null) == kind)
                && DeclaredWord(r) is { } declared && NameKeys.Key(declared.GetText()) == key)
                return r;
        return null;
    }

    /// <summary>The word a CLASS or INTERFACE specifier declares (object-class-name-1, interface-name-2), as the parser read it;
    /// null for every other specifier.</summary>
    internal static ParserRuleContext? DeclaredWord(Core.RepositoryEntryContext r) =>
        (ParserRuleContext?)r.className() ?? r.interfaceName();

    /// <summary>The parameter-names of a USING clause written after an earlier one of the same name, in the order written (a
    /// given parameter-name "shall not appear more than once", §2023:11.3.3 SR9, §2023:11.6.3 SR7).</summary>
    internal static IEnumerable<Core.OoParameterNameContext> RepeatedFormals(IEnumerable<Core.OoParameterNameContext> formals)
    {
        var seen = new HashSet<CobolName>();
        foreach (var f in formals)
            if (!seen.Add(NameKeys.Key(f.GetText()))) yield return f;
    }

    /// <summary>Whether <paramref name="word"/> is one of the parameter-names <paramref name="formals"/>.</summary>
    internal static bool IsFormal(IReadOnlyList<Core.OoParameterNameContext> formals, string word)
    {
        var key = NameKeys.Key(word);
        foreach (var f in formals)
            if (NameKeys.Key(f.GetText()) == key) return true;
        return false;
    }

    /// <summary>The replacement of each formal parameter-name of an expansion's definition by its actual parameter
    /// (§2023:12.3.8.4 GR5, GR8): <see cref="FormalSubstitution.ActualFor"/> answers the actual a word of the definition stands for.</summary>
    internal static FormalSubstitution Substitution(IReadOnlyList<Core.OoParameterNameContext> formals, IReadOnlyList<string> actuals)
    {
        var map = new Dictionary<CobolName, string>();
        for (int i = 0; i < formals.Count; i++) map[NameKeys.Key(formals[i].GetText())] = actuals[i];
        return new FormalSubstitution(map);
    }
}

/// <summary>One expansion's formal-to-actual replacement (<see cref="ExpansionNames.Substitution"/>).</summary>
internal sealed class FormalSubstitution
{
    private readonly Dictionary<CobolName, string> _actuals;

    internal FormalSubstitution(Dictionary<CobolName, string> actuals) => _actuals = actuals;

    /// <summary>The actual parameter that replaces <paramref name="word"/> when it is a formal parameter-name, else null.</summary>
    internal string? ActualFor(string word) => _actuals.GetValueOrDefault(NameKeys.Key(word));
}
