// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// The program-prototype-names: the
/// REPOSITORY paragraph's program-specifiers as written (ISO §2023:12.3.8.2), the program prototypes they resolve to through
/// §2023:12.3.8.4 GR10 with §2023:8.4.6.8's containing program definitions, and the §2023:12.3.8.3 SR1 memory of every name the
/// paragraph specifies. Each table is keyed by <see cref="CobolName"/> and private: a program-prototype-name a statement writes is
/// <c>Identify</c> of
/// <see cref="NameClass.ProgramPrototype"/>, and a prototype-name a SYMBOL carries as text (a restricted program-pointer's USAGE
/// TO phrase, a program-address-identifier's prototype) is resolved here from the symbol, so no caller turns a name into a
/// prototype.
/// <para>The element's table composes it (<see cref="SymbolTable.Prototypes"/>),
/// with the function-prototype-names: the user-defined-function
/// specifiers as written, the ones whose <c>AS literal-5</c> was refused, and the user-defined functions the element may name,
/// resolved through §2023:12.3.8.4 GR11 with §2023:8.4.6.6's containing function definition
/// (<see cref="RepositoryPrototypeBinder.ResolveFunctions"/>); a function-prototype-name a statement writes is <c>Identify</c> of
/// <see cref="NameClass.FunctionPrototype"/>, keyed by the word the &gt;&gt;COBOL-WORDS directive made of its token
/// (<see cref="FunctionWord"/>, §2023:7.3.10.4 GR2 to GR4). It enters each declaration through the element's
/// <see cref="ElementEntries"/>, and the store's pass <see cref="RepositoryPrototypeBinder"/> writes its prototypes.</para>
/// </summary>
internal sealed class PrototypeNames(ElementEntries entries)
{
    /// <summary>The program-specifiers in scope, in the order written (the container's first: units bind container-first and a
    /// contained unit inherits before its own REPOSITORY binds, §2023:12.3.8.4 GR10's "scope of the containing environment
    /// division").</summary>
    private readonly InheritedTable<CobolName, ProgramSpecifier> _programSpecifiers = new();

    /// <summary>The nearest containing element that writes a specifier, or the outermost one, whose resolution of its specifiers (<see cref="RepositoryPrototypeBinder"/>) is this element's when it writes none
    /// itself; null for an element that inherits none.</summary>
    private PrototypeNames? _specifying;

    /// <summary>Whether what the specifiers of <see cref="_specifying"/> resolved to is this element's answer (<see cref="ProgramPrototypesInherited"/>); false for the half of a class, which resolves the class's
    /// specifiers itself.</summary>
    private bool _takesSpecifying;

    /// <summary>The program-prototype-names a specifier declares that register no prototype, why, and the specifier's REPOSITORY
    /// entry (the declaration a reference answers through on the refusal ledger).</summary>
    private readonly Dictionary<CobolName, (ProgramSpecifierRefusal Why, ParserRuleContext Entry)> _refusedProgramSpecifiers = [];

    /// <summary>The program prototypes this element may name (§2023:8.4.6.8), made by <see cref="RepositoryPrototypeBinder.ResolvePrograms"/> once
    /// the group's REPOSITORY can be searched; empty before.</summary>
    private Dictionary<CobolName, ProgramPrototype> _programPrototypes = [];

    /// <summary>The programs of <see cref="_programPrototypes"/> that are others in the programs this one contains: a specifier of the name this outermost program externalizes. The program is not specified
    /// previously to itself (§2023:12.3.8.4 GR10 a), and is to every program it contains.</summary>
    private Dictionary<CobolName, ProgramPrototype> _programPrototypesInside = [];

    /// <summary>The prototypes of the definitions of <see cref="_containingDefinitions"/> a word named, and what makes one; null before the element's prototypes are resolved.</summary>
    private Dictionary<CobolName, ProgramPrototype> _definitionPrototypes = [];
    private Func<BoundUnit, ProgramPrototype>? _definitionPrototype;

    /// <summary>The §2023:12.3.8.3 SR1 memory of this element's REPOSITORY paragraph: each specified name's first specification
    /// and the externalized name it gave.</summary>
    private readonly Dictionary<CobolName, (RepositorySpecification Spec, string Externalized)> _repositorySpecified = [];

    /// <summary>The names of the definitions containing this source element (<see cref="BoundUnit.Parent"/>): its own
    /// and, for a contained program, every program containing it, all of the unit's own kind (<see cref="_containingAreFunctions"/>).
    /// They are the no-specifier leg of the two prototype-name scope rules: ISO §2023:8.4.6.6 admits "the user-function-name of the
    /// containing function definition" as a function-prototype-name and §2023:8.4.6.8 "the program-name of a containing program
    /// definition" as a program-prototype-name. Empty for a class, factory or interface forest: a class
    /// is neither definition kind. Declared before the element's data binds, so its USAGE TO screen reads them.</summary>
    private ImmutableDictionary<CobolName, BoundUnit> _containingDefinitions = ImmutableDictionary<CobolName, BoundUnit>.Empty;

    /// <summary>Whether <see cref="_containingDefinitions"/> are function definitions (the element is one) or program definitions.</summary>
    private bool _containingAreFunctions;

    // ---- declaration -----------------------------------------------------------------------------------------------------

    /// <summary>Declare the definitions containing this source element, <paramref name="unit"/> itself and those that contain the program that directly contains it, whose table is
    /// <paramref name="container"/> (null for an outermost unit), once, by <c>UnitDataBinder.Bind</c> before the element's data binds. Of two definitions of one name the nearer is the one the name means.</summary>
    internal void DeclareContainingDefinitions(BoundUnit unit, PrototypeNames? container)
    {
        _containingAreFunctions = unit.IsFunction;
        _containingDefinitions = (container?._containingDefinitions ?? _containingDefinitions).SetItem(NameKeys.Key(unit.Name), unit);
    }

    /// <summary>Declare the program-name or user-function-name of <paramref name="unit"/>, this source element (§2023:8.3.2.2): its
    /// entry, at the unit's first token, is the program map's, and the one a program-prototype-name or function-prototype-name of a
    /// containing definition (§2023:8.4.6.8, §2023:8.4.6.6) answers. Made by <c>UnitDataBinder.Bind</c> before the unit's
    /// containing definitions are declared, so the unit is its own. The END PROGRAM or END FUNCTION header's name,
    /// <paramref name="endMarker"/>, is a reference to the unit (§2023:10.7.3 SR2, SR7: it names the program it ends), recorded as an
    /// occurrence of the entry when it spells the unit's name.</summary>
    internal void DeclareProgram(BoundUnit unit, Antlr4.Runtime.ParserRuleContext? endMarker)
    {
        OwnUnitName = (NameKeys.Key(unit.Name), unit.DeclaredAt.Line);
        _ownUnitIsFunction = unit.IsFunction;
        var id = entries.Enter(NameClass.Program, unit.Name, NameKeys.PositionOf(unit.DeclaredAt), unit, unit.WrittenName);
        if (endMarker is not null && NameKeys.WordOf(endMarker) == OwnUnitName?.Word) entries.Record(id, endMarker, report: true);
    }

    /// <summary>The occurrence of a program a CALL or CANCEL literal names:
    /// <paramref name="written"/> is literal-1 (§2023:14.9.4.3 SR2; §1985:X.5.2.3 SR1), at which the occurrence stands, and
    /// <paramref name="target"/> answers the program of the compilation group it names, or null when the group defines none, so the call reaches a
    /// program compiled elsewhere and the occurrence is of the group's one external-program entry of that name. Nothing when no listing
    /// records references.</summary>
    internal OccurrenceId RecordProgramName(Antlr4.Runtime.ParserRuleContext written, ExternalizedProgramName name, Func<BoundUnit?> target)
    {
        if (!entries.RecordsReferences) return default;
        var entry = target() is { } program ? entries.EntryOf(program) : entries.ExternalProgram(name);
        return entries.Record(entry, written, report: true);
    }

    /// <summary>The program-name or user-function-name <see cref="DeclareProgram"/> declared, with the line of its paragraph; none for a class, interface or method,
    /// whose name the OO driver declares.</summary>
    internal (CobolName Word, int Line)? OwnUnitName { get; private set; }

    private bool _ownUnitIsFunction;

    /// <summary>Whether a REPOSITORY specifier of <paramref name="kind"/> names this unit itself: a function-specifier that names "the
    /// function definition in which this REPOSITORY paragraph is specified" (§2023:12.3.8.3 SR11), a program-specifier that names "the
    /// program definition" (§2023:12.3.8.3 SR15). Such a specifier is ignored, so it declares no user-defined word: the unit's own
    /// name is the one declaration of that word. A specifier of the other kind is not ignored.</summary>
    internal bool SpecifierNamesOwnUnit(string word, UserWordKind kind)
        => kind == (_ownUnitIsFunction ? UserWordKind.FunctionPrototypeName : UserWordKind.ProgramPrototypeName) && OwnUnitName?.Word == NameKeys.Key(word);

    /// <summary>Declare a program-specifier as written (<c>RepositorySpecifierBinder.BindProgramSpecifier</c>); a repeat of a name keeps the first. Its
    /// entry stands at the program-prototype-name the specifier writes (§2023:12.3.8.2).</summary>
    internal void DeclareProgramSpecifier(ProgramSpecifier specifier)
    {
        var word = ((Frontend.Parsing.CobolParserCore.RepositoryEntryContext)specifier.At).programPrototypeName();
        entries.Enter(NameClass.ProgramPrototype, specifier.Name, NameKeys.PositionOf(word.Start), specifier,
            Frontend.Common.CobolWordRule.WrittenSpelling(word, specifier.Name));
        _programSpecifiers.TryAdd(NameKeys.Key(specifier.Name), specifier);
    }

    /// <summary>Record that the word of a program-specifier or function-specifier, written at the REPOSITORY entry
    /// <paramref name="specifier"/>, refers to the definition or prototype <paramref name="unit"/> of the compilation group, which it names;
    /// nothing for a specifier in the text of a definition the external repository publishes.</summary>
    internal void RecordSpecified(ParserRuleContext specifier, BoundUnit unit)
    {
        var entry = (Frontend.Parsing.CobolParserCore.RepositoryEntryContext)specifier;
        var word = (entry.programPrototypeName() ?? (ParserRuleContext)entry.functionName(0)).Start;
        if (word is not Frontend.Common.ExpansionToken { Region.IsRepositoryText: true }) entries.Record(entries.EntryOf(unit), word, report: true);
    }

    /// <summary>The definition containing this source element that <paramref name="word"/> names (<see cref="NamesContainingDefinition"/>).</summary>
    internal BoundUnit ContainingDefinition(string word) => _containingDefinitions[NameKeys.Key(word)];

    /// <summary>Record that the specifier of <paramref name="word"/>, written at the REPOSITORY entry <paramref name="entry"/>,
    /// registers no prototype, and why; the first reason stays.</summary>
    internal void RefuseProgramSpecifier(string word, ProgramSpecifierRefusal why, ParserRuleContext entry) =>
        _refusedProgramSpecifiers.TryAdd(NameKeys.Key(word), (why, entry));

    /// <summary>A contained unit's, or a class half's, inheritance of its container's program-specifiers (§2023:12.3.8.4 GR10;
    /// §2023:12.3.4 GR1), before its own bind; the container's order is kept.</summary>
    internal void InheritFrom(PrototypeNames container)
    {
        _specifying = container.WritesSpecifier || container._specifying is null ? container : container._specifying;
        _programSpecifiers.InheritFrom(container._programSpecifiers);
        _functionWords.InheritFrom(container._functionWords);
        _functionSpecifiers.InheritFrom(container._functionSpecifiers);
        _refusedFunctionSpecifiers.InheritFrom(container._refusedFunctionSpecifiers);
    }

    /// <summary>Whether this element's own REPOSITORY paragraph writes a program-specifier or a function-specifier, refused ones included.</summary>
    internal bool WritesSpecifier => _programSpecifiers.HasOwn || _refusedProgramSpecifiers.Count != 0 || _functionWords.HasOwn;

    /// <summary>The refusal of the program-specifier in scope that declares <paramref name="key"/> and registers no prototype, or null: this element's own, else the specifying container's.</summary>
    private (ProgramSpecifierRefusal Why, ParserRuleContext Entry)? RefusedSpecifier(CobolName key) =>
        _refusedProgramSpecifiers.TryGetValue(key, out var refusal) ? refusal : _specifying?.RefusedSpecifier(key);

    /// <summary>The §2023:12.3.8.3 SR1 comparison, over the whole specification: "If any object-class-name-1,
    /// interface-name-2, program-prototype-name-1, function-prototype-name-1, intrinsic-function-name-1 or property-name-1 is
    /// specified more than once in the REPOSITORY paragraph, all the specifications for that name shall be identical." Keyed on
    /// the NAME, not on (kind, name), and comparing everything <paramref name="specification"/> says. When <paramref name="name"/>
    /// repeats, answers the first specification's externalized name and, when this one differs from it, the first as written
    /// (<see cref="RepositorySpecification.ToString"/>); null when the name is new, which records <paramref name="specification"/>
    /// with <paramref name="externalized"/> as its first. The one reporter of a difference is the data binder's
    /// (<see cref="RepositorySpecifierBinder.RepeatedRepositorySpecification"/>): the table reports nothing.
    /// </summary>
    internal (string Externalized, string? DifferentFirst)? RepeatOfRepositorySpecification(string name,
        RepositorySpecification specification, string externalized)
    {
        var key = NameKeys.Key(name);
        if (_repositorySpecified.TryGetValue(key, out var first))
            return (first.Externalized, first.Spec != specification ? first.Spec.ToString() : null);
        _repositorySpecified[key] = (specification, externalized);
        return null;
    }

    // ---- the prototypes ------------------------------------------------------------------------------------------------------

    /// <summary>The program-specifiers in scope, in the order written (the container's first), each with the word that keys it: what
    /// <see cref="RepositoryPrototypeBinder.ResolvePrograms"/> resolves.</summary>
    internal IEnumerable<(string Word, ProgramSpecifier Specifier)> ProgramSpecifiersInScope()
    {
        foreach (var (key, specifier) in _programSpecifiers) yield return (key.Word, specifier);
    }

    /// <summary>The program-specifier in scope that declares <paramref name="word"/>, or null.</summary>
    internal ProgramSpecifier? ProgramSpecifierNamed(string word) => _programSpecifiers.GetValueOrDefault(NameKeys.Key(word));

    /// <summary>Whether <paramref name="word"/> is the name of a definition containing this source element of the kind
    /// <paramref name="function"/> asks (<see cref="DeclareContainingDefinitions"/>): a REPOSITORY specifier of that name is ignored
    /// (§2023:12.3.8.3 SR11 for a function-specifier, SR15 for a program-specifier), and the definition is the name's prototype.</summary>
    internal bool NamesContainingDefinition(string word, bool function) =>
        _containingAreFunctions == function && _containingDefinitions.ContainsKey(NameKeys.Key(word));

    /// <summary>The one write of a program-prototype resolution (<see cref="RepositoryPrototypeBinder.ResolvePrograms"/>), which replaces the element's program prototypes (§2023:8.4.6.8): each
    /// prototype a specifier resolved to by the word that names it, with the specifier, whose entry it joins; <paramref name="inside"/>, those the programs the element contains see instead
    /// (<see cref="_programPrototypesInside"/>); and <paramref name="definition"/>, the prototype of a containing program definition, made when a word names it.</summary>
    internal void ProgramPrototypesResolved(IEnumerable<(string Word, ProgramPrototype Prototype, ProgramSpecifier Declaration)> resolved,
        IEnumerable<(string Word, ProgramPrototype Prototype, ProgramSpecifier Declaration)> inside, Func<BoundUnit, ProgramPrototype> definition)
    {
        _programPrototypes = Keyed(resolved);
        _programPrototypesInside = Keyed(inside);
        DefinitionsMadeBy(definition);

        Dictionary<CobolName, ProgramPrototype> Keyed(IEnumerable<(string Word, ProgramPrototype Prototype, ProgramSpecifier Declaration)> prototypes)
        {
            var map = new Dictionary<CobolName, ProgramPrototype>();
            foreach (var (word, prototype, declaration) in prototypes) entries.Answer(map[NameKeys.Key(word)] = prototype, entries.EntryOf(declaration));
            return map;
        }
    }

    /// <summary>The program prototypes of an element that writes no specifier are those of the containing element that does (<see cref="_specifying"/>), and the containing definitions' (<paramref name="definition"/>).</summary>
    internal void ProgramPrototypesInherited(Func<BoundUnit, ProgramPrototype> definition)
    {
        _takesSpecifying = true;
        DefinitionsMadeBy(definition);
    }

    private void DefinitionsMadeBy(Func<BoundUnit, ProgramPrototype> definition)
    {
        _definitionPrototypes = [];
        _definitionPrototype = definition;
        _programSpecifierNames = null;
    }

    /// <summary>The program prototype one word names here, or null (<see cref="NameClass.ProgramPrototype"/>): a containing program definition's, of whatever specifier the name has (§2023:12.3.8.3 SR15), else a
    /// specifier's. It answers the entry of what declared its name.</summary>
    internal ProgramPrototype? ProgramPrototypeNamed(CobolName key)
    {
        if (_definitionPrototype is not { } make) return null;
        if (_definitionPrototypes.TryGetValue(key, out var definition)) return definition;
        if (_containingDefinitions.TryGetValue(key, out var unit) && !unit.IsFunction)
        {
            entries.Answer(definition = _definitionPrototypes[key] = make(unit), entries.EntryOf(unit));
            return definition;
        }
        if (_programPrototypes.TryGetValue(key, out var specified)) return specified;
        return !_takesSpecifying || _specifying is not { } specifying ? null
            : specifying._programPrototypesInside.GetValueOrDefault(key) ?? specifying._programPrototypes.GetValueOrDefault(key);
    }

    /// <summary>The prototype a restricted program-pointer's USAGE TO phrase names (ISO §2023:13.18.60.4 GR25), resolved in this
    /// element (<c>DataBinder.ResolveRestrictedPrototypes</c>); null for any other item and for a name this element's
    /// table does not hold.</summary>
    internal RestrictedPrototype? RestrictedProgramPrototypeOf(DataItem pointer) =>
        pointer.Pic is { Category: PicCategory.ProgramPointer, RestrictedPrototypeName: { } name } && ProgramPrototypeNamed(NameKeys.Key(name)) is { } program
            ? program.Restriction
            : null;

    /// <summary>Record the reference the TO phrase of a restricted pointer writes, at <paramref name="at"/>, to the prototype it names in
    /// this element's table.</summary>
    internal void RecordRestrictingPrototype(PicInfo pointer, Editions.DiagnosticCursor at)
    {
        if (!entries.RecordsReferences || at.Line == 0 || pointer.RestrictedPrototypeName is not { } name) return;
        var key = NameKeys.Key(name);
        var entry = pointer.Category is PicCategory.FunctionPointer ? FunctionPrototypeNamed(key).Id
            : ProgramPrototypeNamed(key) is { } program ? entries.EntryOf(program) : default;
        entries.Record(entry, NameKeys.PositionOf(at), name.Length);
    }

    /// <summary>The signature of the program-prototype a restricted program-pointer <paramref name="pointer"/> names in its USAGE TO
    /// phrase: the prototype resolved where the item was declared (<see cref="DataItem.RestrictedPrototype"/>, which the temporary of a returned
    /// item has of the activated element), else read in this element's table (§2023:8.4.6.8). The one reader every
    /// signature comparison of a restricted program-pointer asks (the SET program-pointer pairs, the address-identifier argument, a
    /// restricted program-pointer's CALL). Null for an unrestricted item and for a name the table does not hold,
    /// which was refused where it was declared; a comparison with such a side has no second fault to report
    /// (<see cref="PrototypeSignatures.Differ"/>).</summary>
    internal CalleeSignature? ProgramSignatureOf(DataItem pointer) =>
        pointer.RestrictedPrototype?.Signature
        ?? (pointer.Pic?.RestrictedPrototypeName is { } name ? ProgramPrototypeNamed(NameKeys.Key(name))?.Signature : null);

    /// <summary>The signature of the program-prototype a program-address-identifier's program-prototype-name-1 arm names
    /// (§2023:8.4.3.13.4 GR3: the identifier "has the characteristics of a program-pointer restricted to" it); null for the
    /// identifier and literal arms and for a name the table does not hold.</summary>
    internal CalleeSignature? ProgramSignatureOf(BoundProgramAddress address) =>
        address.Prototype is { } name ? ProgramPrototypeNamed(NameKeys.Key(name))?.Signature : null;

    /// <summary>The two restrictions an address-identifier's prototype-name arm is described with (§2023:8.4.3.13.4 GR3 for a program,
    /// §2023:8.4.3.12.4 GR3 for a function): its TO phrase by
    /// the prototype's externalized name (<see cref="PointerRestrictions.NamedRestriction(string)"/>) and what it may contain, the
    /// identity of the prototype's signature (<see cref="PrototypeSignatures.Identity(RestrictedPrototype)"/>). Null for the
    /// identifier and literal arms and for a data-address-identifier. A name the table does not hold was refused where it was declared (COBOL5962), and both its
    /// restrictions are its TO phrase as written, which no signature identity can equal.</summary>
    internal PrototypeSignatures.PrototypeRestriction? RestrictionOf(BoundAddressOperand? address)
    {
        if ((address?.Program?.Prototype ?? address?.Function?.Prototype) is not { } name) return null;
        var prototype = address!.Function is { } function ? function.Restriction
            : ProgramPrototypeNamed(NameKeys.Key(name)) is { } program ? program.Restriction : null;
        return prototype is { } p
            ? new(PointerRestrictions.NamedRestriction(p.ExternalizedName), PrototypeSignatures.Identity(p))
            : new(PointerRestrictions.NamedRestriction(name), PointerRestrictions.NamedRestriction(name));
    }

    // ---- questions that answer no symbol -----------------------------------------------------------------------------------

    /// <summary>Whether a PROGRAM specifier of the REPOSITORY paragraph in scope declares <paramref name="name"/>, whatever became of
    /// its externalized name: the one question every reader of "is this word a declared program-prototype-name"
    /// asks (the spelling-(b) arm of <c>CallTargetResolver</c>, <see cref="WhyNoPrototype"/>, the ADDRESS OF PROGRAM operand of
    /// <c>SetBinder</c> and the USAGE PROGRAM-POINTER TO screen of the data binder).</summary>
    internal bool DeclaresProgramSpecifier(string name) =>
        _programSpecifiers.ContainsKey(NameKeys.Key(name)) || RefusedSpecifier(NameKeys.Key(name)) is not null;

    /// <summary>Whether a restricted pointer's <c>USAGE {FUNCTION|PROGRAM}-POINTER TO</c> phrase names a prototype in this element's
    /// scope (§2023:8.4.6.6 for a function-pointer, <paramref name="function"/>, §2023:8.4.6.8 for a program-pointer, the same
    /// sentence over the other namespace): the user-function-name or program-name of a containing definition of that kind, or a name
    /// a REPOSITORY specifier of that kind declares. The data binder's screen of the TO phrase asks it as the entry is declared, so
    /// the screen and the signature the restriction resolves to read one scope.</summary>
    internal bool DeclaresPrototypeName(string name, bool function) =>
        function
            ? DeclaresFunction(NameKeys.Key(name))
            : (!_containingAreFunctions && _containingDefinitions.ContainsKey(NameKeys.Key(name))) || DeclaresProgramSpecifier(name);

    /// <summary>The REPOSITORY entry of the PROGRAM specifier declaring <paramref name="name"/> whose <c>AS literal-3</c> was refused
    /// (§2023:12.3.8.3 SR2) or whose word several programs declare (COBOL1508), or null: a reference to the word is that refusal's cascade, and its binder, not the table, asks
    /// <see cref="EditionContext.NoteCauseReportedAtEntry(object)"/> with this entry to answer for the refusal it builds.
    /// The twin of <see cref="FunctionPrototypeReference.Specifier"/>.</summary>
    internal ParserRuleContext? RefusedProgramSpecifier(string name) =>
        RefusedSpecifier(NameKeys.Key(name)) is { } refusal && refusal.Why is ProgramSpecifierRefusal.Literal3 or ProgramSpecifierRefusal.SeveralUnits
            ? refusal.Entry : null;

    /// <summary>Why <paramref name="name"/> is no program prototype here, the one sentence <c>CallTargetResolver.ResolvePrototype</c>
    /// (COBOL1760) and the ADDRESS OF PROGRAM operand of <c>SetBinder</c> (COBOL2157) add to their refusals. A word a
    /// specifier declares is never called "neither declared"; the two routes to a declared word with no prototype
    /// that this sentence names are different refusals, and only the first is COBOL5962. The third route reports nothing here
    /// (<see cref="RefusedProgramSpecifier"/>):
    /// <list type="number">
    /// <item>no provider answers the specifier (§2023:12.3.8.3 SR14) and COBOL5962 is reported where it is written;</item>
    /// <item>the same, but the external repository holds an entry whose own finding refuses it, which suppresses COBOL5962
    /// (<c>RepositoryResolver.ReportUnanswered</c>): the sentence then names no code;</item>
    /// <item>the specifier's AS literal-3 was refused (§2023:12.3.8.3 SR2), so it registered no row at all, or several programs
    /// declare its word (COBOL1508), and its reference is the silent cascade of that refusal.</item>
    /// </list></summary>
    internal string WhyNoPrototype(string name, EditionInfo edition)
    {
        string repository = $"a PROGRAM specifier in the REPOSITORY paragraph ({edition.CiteRuleFrom2002("§2002:12.2.7.1", "§2023:12.3.8.2", y2014: "§2014:12.3.7.1")})";
        string declared = $"it is declared by {repository}, but ";
        var key = NameKeys.Key(name);
        if (_programSpecifiers.ContainsKey(key))
            return RefusedSpecifier(key) is { } refusal && refusal.Why == ProgramSpecifierRefusal.RepositoryFinding
                ? declared + "the external repository's entry for it was refused by that repository's own finding, so it "
                  + "registers no program prototype"
                : declared + "no program prototype and no program definition specified previously in this compilation group "
                  + $"and no information in the external repository answers that specifier ({edition.CiteRuleFrom2002("§2002:12.2.7.2 SR14", "§2023:12.3.8.3 SR14", y2014: "§2014:12.3.7.2 SR14")}, COBOL5962), "
                  + "so it registers no program prototype";
        return $"it is neither declared by {repository} nor the "
               + $"program-name of a containing program definition ({edition.CiteFrom2002("§2002:8.4.5.7", "§2023:8.4.6.8", y2014: "§2014:8.4.5.7")})";
    }

    /// <summary>The function-prototype-names the REPOSITORY paragraph in scope declares (every user-defined-function specifier,
    /// a refused one included), the container's first.</summary>
    private readonly InheritedTable<CobolName, SymbolId> _functionWords = new();

    /// <summary>The user-defined-function specifiers in scope, in the order written: the container's first, and this element's own
    /// specifier of a name replacing the container's in its place (§2023:12.3.8.3 SR15's shape for a contained element).</summary>
    private readonly InheritedTable<CobolName, FunctionSpecifier> _functionSpecifiers = new();

    /// <summary>The function-prototype-names whose <c>AS literal-5</c> was refused where it is written (§2023:12.3.8.3 SR2), each with
    /// its specifier's REPOSITORY entry: declared (<see cref="_functionWords"/>), but no <see cref="_functionSpecifiers"/> row.</summary>
    private readonly InheritedTable<CobolName, ParserRuleContext> _refusedFunctionSpecifiers = new();

    /// <summary>The user-defined functions this element may name, by function-prototype-name, made by
    /// <see cref="RepositoryPrototypeBinder.ResolveFunctions"/> once the group's REPOSITORY can be searched; empty before.</summary>
    private Dictionary<CobolName, UserFunctionSignature?> _userFunctions = [];
    private Func<string, UserFunctionSignature?>? _groupFunction;

    // ---- declaration -----------------------------------------------------------------------------------------------------

    /// <summary>Declare a user-defined-function specifier's word (<c>RepositorySpecifierBinder</c>'s REPOSITORY loop), written at the REPOSITORY entry
    /// <paramref name="entry"/>. <paramref name="specifier"/> is the specifier, or null when its <c>AS literal-5</c> was refused
    /// (§2023:12.3.8.3 SR2): the word is still declared, but it registers no specifier, so a reference resolves to no prototype and
    /// is that refusal's cascade, answered through <paramref name="entry"/> on the refusal ledger.</summary>
    internal void DeclareFunctionSpecifier(ParserRuleContext word, ParserRuleContext entry, FunctionSpecifier? specifier)
    {
        var key = NameKeys.Key(word.GetText());
        // The specifier's word is the declaration, refused literal or not (its entry, at the word, is what each reference answers).
        string spelled = word.GetText();
        var id = entries.Enter(NameClass.FunctionPrototype, spelled, NameKeys.PositionOf(word.Start), word,
            Frontend.Common.CobolWordRule.WrittenSpelling(word, spelled));
        _functionWords.TryAdd(key, id);
        if (specifier is not null) _functionSpecifiers[key] = specifier;
        else _refusedFunctionSpecifiers.TryAdd(key, entry);
    }

    // ---- the prototypes ------------------------------------------------------------------------------------------------------

    /// <summary>The user-defined-function specifiers in scope, in the order written (the container's first, this element's own of a
    /// name in its place), each with the word that keys it: what <see cref="RepositoryPrototypeBinder.ResolveFunctions"/> resolves.</summary>
    internal IEnumerable<(string Word, FunctionSpecifier Specifier)> FunctionSpecifiersInScope()
    {
        foreach (var (key, specifier) in _functionSpecifiers) yield return (key.Word, specifier);
    }

    /// <summary>The one write of a user-defined-function resolution (<see cref="RepositoryPrototypeBinder.ResolveFunctions"/>): the
    /// table holds each of <paramref name="resolved"/>, the last of a word, a null signature where no provider answers the
    /// specifier (§2023:12.3.8.4 GR11), and <paramref name="groupFunction"/>, the group's function visible at the element under a word,
    /// answers every other word when it is asked. It replaces the element's user-defined functions.</summary>
    internal void FunctionPrototypesResolved(Func<string, UserFunctionSignature?> groupFunction,
        IEnumerable<(string Word, UserFunctionSignature? Signature)> resolved)
    {
        _groupFunction = groupFunction;
        _userFunctions = [];
        _renamed = null;
        foreach (var (word, signature) in resolved) _userFunctions[NameKeys.Key(word)] = signature;
    }

    /// <summary>The user-defined functions of an element that writes no specifier are those of the containing element that does (<see cref="_specifying"/>).</summary>
    internal void FunctionPrototypesInherited() => (_takesSpecifying, _renamed) = (true, null);

    private UserFunctionSignature? UserFunction(CobolName key)
    {
        if (_takesSpecifying && _specifying is { } specifying) return specifying.UserFunction(key);
        if (!_userFunctions.TryGetValue(key, out var signature) && _groupFunction is not null) _userFunctions.Add(key, signature = _groupFunction(key.Word));
        return signature;
    }

    /// <summary>The function-prototype-name one word names here (<see cref="NameClass.FunctionPrototype"/>), or null: a word the
    /// REPOSITORY paragraph declares or the containing function definition's own name (§2023:8.4.6.6), with the function it
    /// resolved to (none when no definition, prototype or repository entry answers it, or before the table is resolved) and its
    /// specifier's REPOSITORY entry.</summary>
    internal (FunctionPrototypeReference? Symbol, SymbolId Id) FunctionPrototypeNamed(CobolName key) =>
        DeclaresFunction(key)
            ? (new FunctionPrototypeReference(key.Word, UserFunction(key), SpecifierEntryOf(key)),
                FunctionEntryOf(key))
            : default;

    private IReadOnlyList<FunctionPrototypeExternalName>? _renamed;

    /// <summary>The function-prototype-names of this element's scope (§2023:8.4.6.6) whose externalized name is another word, each with
    /// that name: what a function-prototype-name held in a data item is read through at run time (§2023:8.4.3.12.4 GR1 a). It answers
    /// for each word what <see cref="FunctionPrototypeNamed"/> answers for the word written in the source.</summary>
    internal IReadOnlyList<FunctionPrototypeExternalName> RenamedFunctionPrototypes()
    {
        if (_renamed is not null) return _renamed;
        if (_takesSpecifying && _specifying is { } specifying) return _renamed = specifying.RenamedFunctionPrototypes();
        var keys = _containingAreFunctions ? _functionWords.Keys.Union(_containingDefinitions.Keys) : _functionWords.Keys;
        return _renamed = [.. keys
            .Select(key => new FunctionPrototypeExternalName(key.Word, UserFunction(key)?.Externalized ?? key.Word))
            .Where(static p => !Runtime.Control.ExternalizedNames.Same(p.Word, p.Externalized))];
    }

    /// <summary>The REPOSITORY entry of the function-specifier in scope declaring <paramref name="key"/> (refused or not), or null when
    /// none does: the declaration a reference answers through on the refusal ledger.</summary>
    private ParserRuleContext? SpecifierEntryOf(CobolName key) =>
        _functionSpecifiers.TryGetValue(key, out var specifier) ? specifier.At : _refusedFunctionSpecifiers.GetValueOrDefault(key);

    /// <summary>Whether <paramref name="key"/> is a function-prototype-name in this element's scope (§2023:8.4.6.6): declared by a
    /// REPOSITORY function-specifier, or the user-function-name of the containing function definition.</summary>
    private bool DeclaresFunction(CobolName key) => _functionWords.ContainsKey(key) || (_containingAreFunctions && _containingDefinitions.ContainsKey(key));

    /// <summary>The entry of the function-prototype-name <paramref name="key"/>: the containing function definition's name, to which a
    /// reference goes even when a specifier writes the name (§2023:12.3.8.3 SR11), else the specifier's word.</summary>
    private SymbolId FunctionEntryOf(CobolName key) =>
        _containingAreFunctions && _containingDefinitions.TryGetValue(key, out var definition) ? entries.EntryOf(definition)
        : _functionWords.GetValueOrDefault(key);

    /// <summary>The function prototype a restricted FUNCTION-pointer's USAGE TO phrase names (ISO §2023:13.18.60.4 GR26), resolved in
    /// this element (<c>DataBinder.ResolveRestrictedPrototypes</c>); null for any other item and for a name this
    /// element's table does not hold.</summary>
    internal RestrictedPrototype? RestrictedFunctionPrototypeOf(DataItem pointer) =>
        pointer.Pic is { Category: PicCategory.FunctionPointer, RestrictedPrototypeName: { } name }
        && UserFunction(NameKeys.Key(name)) is { } function
            ? function.Restriction
            : null;

    /// <summary>The function-prototype-name a function-pointer <paramref name="pointer"/> is restricted to by its USAGE TO phrase
    /// (§2023:8.4.3.2.4 GR4: "the function prototype specified in the TO phrase of the USAGE clause in the definition of
    /// function-pointer-name-1 is used to determine the characteristics of the activated element"), read in this element's table;
    /// null for an unrestricted pointer. The TO phrase was screened against §2023:8.4.6.6 where it is declared, so the reference
    /// answers whether or not the word is still declared here, as the activation always asked.</summary>
    internal FunctionPrototypeReference? FunctionPrototypeOf(DataItem pointer) =>
        pointer.Pic?.RestrictedPrototypeName is { } name
            ? new FunctionPrototypeReference(name, UserFunction(NameKeys.Key(name)), SpecifierEntryOf(NameKeys.Key(name)))
            : null;

    /// <summary>The signature of the function-prototype a restricted function-pointer <paramref name="pointer"/> names in its USAGE TO
    /// phrase, resolved as <see cref="ProgramSignatureOf(DataItem)"/> resolves its twin's (§2023:8.4.6.6): the one reader every signature comparison of a restricted
    /// function-pointer asks (the SET function-pointer pairs, §2023:14.9.39.3 SR20, and GR14's run-time granularity). Null for an
    /// unrestricted item and for a name the table does not hold, which was refused where it was declared; a comparison with such a
    /// side has no second fault to report (<see cref="PrototypeSignatures.Differ"/>).</summary>
    internal CalleeSignature? FunctionSignatureOf(DataItem pointer) =>
        pointer.RestrictedPrototype?.Signature ?? FunctionPrototypeOf(pointer)?.CalleeSignature;

    // ---- questions that answer no symbol -----------------------------------------------------------------------------------

    /// <summary>Whether <paramref name="word"/> is a function-prototype-name in this element's scope (§2023:8.4.6.6), for the readers
    /// that classify a word no token carries (a SUBSCRIPT-mode capture, <c>SubscriptBinder</c>) or that screen a declaration
    /// (<c>PtrBindBasedAndAddressablesPass</c>'s ADDRESS OF FUNCTION screen). A written function-prototype-name is <c>Identify</c>d.</summary>
    internal bool DeclaresFunctionPrototype(string word) => DeclaresFunction(NameKeys.Key(word));

    /// <summary>Whether the table holds a function of the group under <paramref name="word"/> that the element did not declare: the
    /// hint a refused <c>FUNCTION word</c> adds ("the compilation group defines FUNCTION-ID ..., declare it", §2023:12.3.8.4 GR12).</summary>
    internal bool GroupDefinesFunction(string word) => UserFunction(NameKeys.Key(word)) is not null;

    private IReadOnlyList<string>? _programSpecifierNames;

    /// <summary>The externalized names of the programs the program-specifiers name, in the order the specifiers were written, for the
    /// backend's <see cref="ConfigurationFacts"/>: the resolved prototype's, which is not the specifier's word when the word alone
    /// names a program with an AS phrase (determination D-R3). A specifier that resolves to nothing was refused; its own name stands.</summary>
    internal IReadOnlyList<string> ProgramSpecifierExternalizedNames() => _programSpecifierNames ??= _takesSpecifying && _specifying is { } specifying
        ? specifying.ProgramSpecifierExternalizedNames()
        : [.. _programSpecifiers.Select(e => ProgramPrototypeNamed(e.Key)?.ExternalizedName ?? e.Value.ExternalizedName)];
}

/// <summary>One REPOSITORY specification of a name, as §2023:12.3.8.3 SR1 compares it: the specifier kind (class,
/// interface, program, property, user-defined function, or intrinsic function), the value of its
/// <c>[ AS literal-n ]</c> (null when absent, the name is then externalized by the implementor's mapping of the
/// user-defined word, §2023:8.3.2.2, so two case spellings of one word are one specification), and the canonical
/// text of its <c>[ EXPANDS … USING … ]</c> phrase (null when absent). Every part of the written specification
/// that carries a meaning is a component, so "identical" is record equality.</summary>
internal sealed record RepositorySpecification(string Kind, string? As, string? Expands)
{
    public override string ToString() =>
        $"{Kind}{(As is null ? "" : $" AS \"{As}\"")}{(Expands is null ? "" : " " + Expands)}";
}
