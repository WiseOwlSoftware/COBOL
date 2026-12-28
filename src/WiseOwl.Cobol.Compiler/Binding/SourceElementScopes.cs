// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The compilation group's per-source-element working state, for every source element, programs included: the group's symbol-table entries (<see cref="Entries"/>), the memoized
/// §2023:8.4.6.4 REPOSITORY scope of each element (<see cref="RepositoryScopeFor"/>), the §2023:8.3.2.2 user-word census of each
/// element (<see cref="CensusOf(Antlr4.Runtime.RuleContext)"/>, <see cref="CensusOf(OoMethodSymbol)"/>) and the reference-use
/// recorder (<see cref="RecordReferenceUse"/>). The bind session makes one per compilation, before the class table
/// (<c>SourceUnitForest.Collect</c>), so a program-only group reaches it without the OO table, and a change to the non-OO
/// §2023:8.3.2.2 rule edits this file alone. The class table registers its one OO question, which method a method definition
/// declares (<see cref="LocateMethodsBy"/>), when it is made.
/// </summary>
internal sealed class SourceElementScopes
{
    /// <summary>Make the group's tier: <paramref name="edition"/> is where the one rule this tier reports at a reference
    /// (<see cref="RecordReferenceUse"/>) is reported, and its year is the spelling the REPOSITORY AS literals are read in;
    /// <paramref name="variables"/> is the group's &gt;&gt;DEFINE timeline, what a FROM constant-name written as an
    /// AS phrase's operand stands for before any DATA DIVISION binds (<c>PreBindConstants.Identify</c>).</summary>
    internal SourceElementScopes(EditionContext edition, DirectiveTimeline<CompilationVariableEvent> variables)
    {
        _edition = edition;
        _variables = variables;
        // The group's identifications record the references the program wrote only for a listing of the cross-reference,
        // from the first one the group makes.
        if (edition.RecordsReferences) Entries.RecordReferences(edition.VerifiesStorePairing);
    }

    /// <summary>The compilation group's symbol-table entries (<see cref="EntryStore"/>):
    /// every element's table and the group tier enter the names they declare here, so an
    /// entry id is unique in the group. Every binder of the group reaches this one (<c>DataBinder.Elements</c>).</summary>
    internal EntryStore Entries { get; } = new();

    /// <summary>The parse trees behind the group's report descriptions and VARYING counters (<see cref="Binding.ClauseSyntax"/>).</summary>
    internal ClauseSyntax ClauseSyntax { get; } = new();

    private readonly EditionContext _edition;
    private readonly DirectiveTimeline<CompilationVariableEvent> _variables;

    /// <summary>The §2023:8.4.6.4 name scope visible at <paramref name="site"/>: memoized per source element so the
    /// ancestor walk runs once per program / class / interface / method definition rather than once per
    /// reference. This scope is the group's set and is deliberately not the answer to "may this source
    /// element reference that name": go through <c>OoNameResolution.Resolve</c>, which composes the two.</summary>
    internal RepositoryScope RepositoryScopeFor(Antlr4.Runtime.RuleContext? site)
    {
        var key = SourceElementOf(site);
        if (key is null) return RepositoryScope.Empty;
        // Built from the source element, not from `site`: the two walks are identical (nothing between a
        // reference and its source element carries a REPOSITORY paragraph or names a class), and starting at
        // the memo key makes that identity a property of the code rather than an argument about it.
        // An element that adds no name (every contained program, §2023:12.3.3 SR1) has the scope of the element round it, the same object.
        List<Antlr4.Runtime.RuleContext>? asked = null;
        RepositoryScope? scope;
        for (var element = key; !_scopes.TryGetValue(element, out scope);)
        {
            (asked ??= []).Add(element);
            if (!RepositoryScope.AddsNames(element) && SourceElementOf(element.Parent) is { } round)
            {
                element = round;
                continue;
            }
            scope = RepositoryScope.Build(element, _variables, _edition.Edition.Year);
            break;
        }
        foreach (var element in asked ?? []) _scopes[element] = scope;
        return scope;
    }

    // Keyed by parse-tree node identity: a ParserRuleContext does not override Equals, so the default
    // comparer already is reference equality.
    private readonly Dictionary<Antlr4.Runtime.RuleContext, RepositoryScope> _scopes = [];

    /// <summary>§2023:8.3.2.2 at a REFERENCE: "Within a source element, a given user-defined word may be
    /// used as only one type of user-defined word". The object-class-names, interface-names and parameter-names a
    /// source element references are often declared by another element: a method's by its CLASS (the CLASS-ID, the
    /// class's REPOSITORY, its USING clause), a contained program's, a factory definition's or an instance definition's
    /// by a containing element's REPOSITORY (§2023:12.3.4 GR1), none of which is the referring element (§2023:10.5: "A source element is a source unit
    /// excluding any contained source units"). So the referring element's census (<see cref="CensusOf(Antlr4.Runtime.RuleContext)"/>)
    /// learns each one here, from the one funnel every such reference resolves through (<see cref="ObjectClassNames.Lookup"/>),
    /// whatever kind of element refers. A word the element declares itself as the same type is recorded twice, which
    /// is no conflict. A METHOD-ID spelled like its CLASS-ID, or a contained program's paragraph spelled like a class
    /// its container's REPOSITORY declares, is therefore legal until the element references that class-name, and then
    /// refused COBOL2692 at whichever of the two comes second, here or at the declaration funnel
    /// (<c>UserWordDeclarations.DeclareUserWord</c>). The names a CONFIGURATION SECTION declares reach a contained element the
    /// same way (§2023:8.4.6.1), and the data binder records each reference to one here too
    /// (<c>UserWordDeclarations.RecordConfigurationNameUse</c>). False, recording nothing, when no census holds
    /// <paramref name="site"/> (a site in no source element, or in a method that has no symbol).</summary>
    internal bool RecordReferenceUse(Antlr4.Runtime.RuleContext? site, string name, UserWordKind kind,
        Antlr4.Runtime.ParserRuleContext? written = null)
    {
        if (CensusOf(site) is not { } elementWords) return false;
        if (elementWords.Record(name, kind, _edition.Edition) is not { } first) return true;
        using (_edition.At(written ?? site as Antlr4.Runtime.ParserRuleContext))   // at the word, where the caller holds it
            _edition.Error(UserWordCensus.Conflict(name, first, kind, _edition.Edition));
        return true;
    }

    /// <summary>The §2023:8.3.2.2 census of the source element <paramref name="site"/> lies in (§2023:10.5), one per element for
    /// the whole compilation, so the binder that declares the element's words and every reference that uses one
    /// (<see cref="RecordReferenceUse"/>) record into the same object whatever order they run in. A method's is its
    /// symbol's (<see cref="CensusOf(OoMethodSymbol)"/>), found through the class table's method question
    /// (<see cref="LocateMethodsBy"/>). Every other element's is kept here by its parse node: a program's (outermost or
    /// contained, the node its identification division hangs from: <c>UnitDataBinder.Bind</c> passes that division), an
    /// interface's, a class definition's, and its factory and instance definitions', each its own: the class definition's
    /// environment division and CLASS-ID declare their words in the class's census alone, and the factory and
    /// instance binders inherit those names, never re-declare them (<c>OoDriver.BindClassData</c>).
    /// Null for a site in no source element, or in a method that has no symbol (one refused as a duplicate).</summary>
    internal UserWordCensus? CensusOf(Antlr4.Runtime.RuleContext? site)
    {
        var element = SourceElementOf(site);
        if (element is null) return null;
        if (element is Core.MethodDefinitionContext md) return _methodOf(md) is { } method ? CensusOf(method) : null;
        if (!_elementWords.TryGetValue(element, out var words))
            _elementWords[element] = words = new UserWordCensus();
        return words;
    }

    /// <summary>The §2023:8.3.2.2 census of <paramref name="method"/>, a source element of its own (§2023:10.5), so its words may repeat,
    /// as another type, a word of its class or of a sibling method (§2023:8.4.6.1). One per method symbol for the
    /// whole compilation: the binder declaring the method's words (<c>OoDataBinder.EnterMethodDeclarations</c>) and every
    /// reference made inside it (<see cref="CensusOf(Antlr4.Runtime.RuleContext)"/>) record into this object. Binder working
    /// state, so it is kept here and not on the method's model scope.</summary>
    internal UserWordCensus CensusOf(OoMethodSymbol method)
    {
        if (!_methodWords.TryGetValue(method, out var words)) _methodWords[method] = words = new UserWordCensus();
        return words;
    }

    // Keyed by parse-tree node identity, like _scopes.
    private readonly Dictionary<Antlr4.Runtime.RuleContext, UserWordCensus> _elementWords = [];

    // Keyed by symbol identity (a method symbol is a record), like every other per-method map of the bind.
    private readonly Dictionary<OoMethodSymbol, UserWordCensus> _methodWords = new(ReferenceEqualityComparer.Instance);

    /// <summary>The method symbol a method definition declares, the class table's answer (<c>OoClassTable.MethodDefinedBy</c>):
    /// none until the table registers it, which it does once, when it is made, before any binder asks.</summary>
    private Func<Core.MethodDefinitionContext, OoMethodSymbol?> _methodOf = static _ => null;
    private bool _methodsLocated;

    /// <summary>Register the class table's method question (<paramref name="methodOf"/>): which method symbol a method definition
    /// declares, null for one with no symbol. Called once, by the table's constructor; a second registration is a defect of the
    /// bind's wiring.</summary>
    internal void LocateMethodsBy(Func<Core.MethodDefinitionContext, OoMethodSymbol?> methodOf)
    {
        if (_methodsLocated)
            throw new InvalidOperationException("the group's source-element scopes already locate methods through a class table");
        (_methodOf, _methodsLocated) = (methodOf, true);
    }

    /// <summary>The innermost source element containing <paramref name="site"/>: the memo key, and the unit
    /// whose REPOSITORY (plus its containers') the scope is. A method definition is its own key even though it
    /// may not carry a REPOSITORY (§2023:12.3.3 SR2): its scope is its class's, and keying on it costs one entry.</summary>
    private static Antlr4.Runtime.RuleContext? SourceElementOf(Antlr4.Runtime.RuleContext? site)
    {
        for (var c = site; c is not null; c = c.Parent)
            if (c is Core.ProgramUnitContext or Core.NestedProgramContext or Core.ClassDefinitionContext
                or Core.InterfaceDefinitionContext or Core.MethodDefinitionContext
                or Core.FactoryParagraphContext or Core.ObjectParagraphContext)
                return c;
        return null;
    }
}
