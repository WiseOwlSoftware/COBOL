// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// The PROGRAM-PROTOTYPE-NAMES (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, slice 6"; kb/Work PB5932): the
/// REPOSITORY paragraph's program-specifiers as written (ISO §2023:12.3.8.2), the program prototypes they resolve to through
/// §2023:12.3.8.4 GR10 with §2023:8.4.6.8's containing program definitions, and the §2023:12.3.8.3 SR1 memory of every name the
/// paragraph specifies. Each table is keyed by <see cref="CobolName"/> and private: a program-prototype-name a statement writes is
/// <c>Identify</c> of
/// <see cref="NameClass.ProgramPrototype"/>, and a prototype-name a SYMBOL carries as text (a restricted program-pointer's USAGE
/// TO phrase, a program-address-identifier's prototype) is resolved here from the symbol, so no caller turns a name into a
/// prototype.
/// </summary>
public sealed partial class SymbolTable
{
    /// <summary>The program-specifiers in scope, in the order written (the container's first: units bind container-first and a
    /// contained unit inherits before its own REPOSITORY binds, §2023:12.3.8.4 GR10's "scope of the containing environment
    /// division").</summary>
    private readonly Dictionary<CobolName, ProgramSpecifier> _programSpecifiers = [];

    /// <summary>The program-prototype-names a specifier DECLARES that register no prototype, and why (kb/Work PB4708).</summary>
    private readonly Dictionary<CobolName, ProgramSpecifierRefusal> _refusedProgramSpecifiers = [];

    /// <summary>The program prototypes this element may name (§2023:8.4.6.8), made by <see cref="RepositoryPrototypeBinder.ResolvePrograms"/> once
    /// the group's REPOSITORY can be searched; empty before.</summary>
    private Dictionary<CobolName, ProgramPrototype> _programPrototypes = [];

    /// <summary>The §2023:12.3.8.3 SR1 memory of THIS element's REPOSITORY paragraph: each specified name's first specification
    /// and the externalized name it gave.</summary>
    private readonly Dictionary<CobolName, (RepositorySpecification Spec, string Externalized)> _repositorySpecified = [];

    /// <summary>The names of the definitions CONTAINING this source element (<see cref="BinderDriver.ContainingDefinitions"/>): its own
    /// and, for a contained program, every program containing it, all of the unit's own kind (<see cref="_containingAreFunctions"/>).
    /// They are the no-specifier leg of the two prototype-name scope rules: ISO §2023:8.4.6.6 admits "the user-function-name of the
    /// containing function definition" as a function-prototype-name and §2023:8.4.6.8 "the program-name of a containing program
    /// definition" as a program-prototype-name (kb/Work PB452, PB817, PB3121). Empty for a class, factory or interface forest: a class
    /// is neither definition kind. Declared before the element's data binds, so its USAGE TO screen reads them.</summary>
    private readonly Dictionary<CobolName, BoundUnit> _containingDefinitions = [];

    /// <summary>Whether <see cref="_containingDefinitions"/> are function definitions (the element is one) or program definitions.</summary>
    private bool _containingAreFunctions;

    // ---- declaration -----------------------------------------------------------------------------------------------------

    /// <summary>Declare the definitions containing this source element (<paramref name="unit"/>, null for a class forest), once, by
    /// <c>BinderDriver.BindUnitData</c> before the element's data binds.</summary>
    internal void DeclareContainingDefinitions(BoundUnit? unit)
    {
        _containingAreFunctions = unit?.IsFunction == true;
        foreach (var u in BinderDriver.ContainingDefinitions(unit)) _containingDefinitions.TryAdd(NameKeys.Key(u.Name), u);
    }

    /// <summary>Declare the program-name or user-function-name of <paramref name="unit"/>, this source element (§2023:8.3.2.2): its
    /// entry, at the unit's first token, is the program map's, and the one a program-prototype-name or function-prototype-name of a
    /// containing definition (§2023:8.4.6.8, §2023:8.4.6.6) answers. Made by <c>BinderDriver.BindUnitData</c> before the unit's
    /// containing definitions are declared, so the unit is its own. The END PROGRAM or END FUNCTION header's name,
    /// <paramref name="endMarker"/>, is a reference to the unit (§2023:10.7.3 SR2, SR7: it names the program it ends), recorded as an
    /// occurrence of the entry when it spells the unit's name.</summary>
    internal void DeclareProgram(BoundUnit unit, Antlr4.Runtime.ParserRuleContext? endMarker)
    {
        _ownUnitName = NameKeys.Key(unit.Name);
        var id = Entries.Enter(NameClass.Program, unit.Name, NameKeys.PositionOf(unit.DeclaredAt), unit);
        if (endMarker is not null && NameKeys.WordOf(endMarker) == _ownUnitName) Entries.Record(id, endMarker, report: true);
    }

    /// <summary>⛔ THE OCCURRENCE OF A PROGRAM A CALL OR CANCEL LITERAL NAMES (DESIGN-listing.md sections 6.7 and 6.7.1, "The program-name
    /// literal"): <paramref name="written"/> is literal-1 (§2023:14.9.4.3 SR2; §1985:X.5.2.3 SR1), at which the occurrence stands, and
    /// <paramref name="target"/> the program of the compilation group it names, or null when the group defines none, so the call reaches a
    /// program compiled elsewhere and the occurrence is of the group's one external-program entry of that name. Nothing when no listing
    /// records references.</summary>
    internal OccurrenceId RecordProgramName(Antlr4.Runtime.ParserRuleContext written, ExternalizedProgramName name, BoundUnit? target)
    {
        if (!Entries.RecordsReferences) return default;
        var entry = target is not null ? Entries.EntryOf(target) : Entries.ExternalProgram(name);
        return Entries.Record(entry, written, report: true);
    }

    /// <summary>The program-name or user-function-name <see cref="DeclareProgram"/> declared; none for a class, interface or method,
    /// whose name the OO driver declares.</summary>
    private CobolName? _ownUnitName;

    /// <summary>Does a REPOSITORY specifier's <paramref name="word"/> name this unit itself? Such a specifier is ignored
    /// (§2023:12.3.8.3 SR11 for a function-specifier, SR15 for a program-specifier, each of which says the specifier is ignored), so it declares no
    /// user-defined word: the unit's own name is the one declaration of that word (kb/Work PB990).</summary>
    internal bool NamesOwnUnit(string word) => _ownUnitName == NameKeys.Key(word);

    /// <summary>Declare a program-specifier as written (<c>DataBinder.BindProgramSpecifier</c>); a repeat of a name keeps the first. Its
    /// entry stands at the program-prototype-name the specifier writes (§2023:12.3.8.2).</summary>
    internal void DeclareProgramSpecifier(ProgramSpecifier specifier)
    {
        Entries.Enter(NameClass.ProgramPrototype, specifier.Name,
            NameKeys.PositionOf(((Frontend.Parsing.CobolParserCore.RepositoryEntryContext)specifier.At).programPrototypeName().Start), specifier);
        _programSpecifiers.TryAdd(NameKeys.Key(specifier.Name), specifier);
    }

    /// <summary>Record that the specifier of <paramref name="word"/> registers no prototype, and why; the first reason stays.</summary>
    internal void RefuseProgramSpecifier(string word, ProgramSpecifierRefusal why) => _refusedProgramSpecifiers.TryAdd(NameKeys.Key(word), why);

    /// <summary>A contained unit's, or a class half's, inheritance of its container's program-specifiers (§2023:12.3.8.4 GR10;
    /// §2023:12.3.4 GR1), before its own bind; the container's order is kept.</summary>
    private void InheritProgramSpecifiers(SymbolTable container)
    {
        foreach (var (key, specifier) in container._programSpecifiers) _programSpecifiers.TryAdd(key, specifier);
        foreach (var (key, refusal) in container._refusedProgramSpecifiers) _refusedProgramSpecifiers.TryAdd(key, refusal);
    }

    /// <summary>⛔ THE §2023:12.3.8.3 SR1 COMPARISON, OVER THE WHOLE SPECIFICATION (kb/Work PB1017): "If any object-class-name-1,
    /// interface-name-2, program-prototype-name-1, function-prototype-name-1, intrinsic-function-name-1 or property-name-1 is
    /// specified more than once in the REPOSITORY paragraph, all the specifications for that name shall be identical." Keyed on
    /// THE NAME, not on (kind, name), and comparing everything <paramref name="specification"/> says. When <paramref name="name"/>
    /// repeats, answers the FIRST specification's externalized name and, when this one differs from it, the first as written
    /// (<see cref="RepositorySpecification.ToString"/>); null when the name is new, which records <paramref name="specification"/>
    /// with <paramref name="externalized"/> as its first. The one reporter of a difference is the data binder's
    /// (<see cref="DataBinder.RepeatedRepositorySpecification"/>): the table reports nothing (DESIGN-architecture-review section
    /// 8.3 (10) step 7).</summary>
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

    /// <summary>Whether <paramref name="word"/> is the name of a definition CONTAINING this source element of the kind
    /// <paramref name="function"/> asks (<see cref="DeclareContainingDefinitions"/>): a REPOSITORY specifier of that name is ignored
    /// (§2023:12.3.8.3 SR11 for a function-specifier, SR15 for a program-specifier), and the definition is the name's prototype.</summary>
    internal bool NamesContainingDefinition(string word, bool function) =>
        _containingAreFunctions == function && _containingDefinitions.ContainsKey(NameKeys.Key(word));

    /// <summary>The ONE write of a program-prototype resolution (<see cref="RepositoryPrototypeBinder.ResolvePrograms"/>): each
    /// resolved prototype by the word that names it, with the declaration whose entry it joins (the specifier, or a containing
    /// program definition), keyed in the order given, so a later pair of one word replaces an earlier one (the self entry is
    /// given last). It replaces the element's program prototypes (§2023:8.4.6.8).</summary>
    internal void ProgramPrototypesResolved(IEnumerable<(string Word, ProgramPrototype Prototype, object Declaration)> resolved)
    {
        var map = new Dictionary<CobolName, ProgramPrototype>();
        foreach (var (word, prototype, declaration) in resolved)
            Entries.Answer(map[NameKeys.Key(word)] = prototype, Entries.EntryOf(declaration));
        _programPrototypes = map;
    }

    /// <summary>The program prototype one word names here, or null (<see cref="NameClass.ProgramPrototype"/>).</summary>
    internal ProgramPrototype? ProgramPrototypeNamed(CobolName key) => _programPrototypes.GetValueOrDefault(key);

    /// <summary>The prototype a restricted PROGRAM-pointer's USAGE TO phrase names (ISO §2023:13.18.60.4 GR25), resolved in THIS
    /// element (<c>DataBinder.ResolveRestrictedPrototypes</c>, kb/Work PB2495); null for any other item and for a name this element's
    /// table does not hold.</summary>
    internal RestrictedPrototype? RestrictedProgramPrototypeOf(DataItem pointer) =>
        pointer.Pic is { Category: PicCategory.ProgramPointer, RestrictedPrototypeName: { } name } && ProgramPrototypeNamed(NameKeys.Key(name)) is { } program
            ? RestrictedPrototype.Of(program)
            : null;

    /// <summary>The signature of the program-prototype a restricted program-pointer <paramref name="pointer"/> names in its USAGE TO
    /// phrase, read in THIS element's table (§2023:8.4.6.8), the scope its declaration was screened against. THE ONE reader every
    /// signature comparison of a restricted program-pointer asks (the SET program-pointer pairs, the address-identifier argument, a
    /// restricted program-pointer's CALL, kb/Work PB609). Null for an unrestricted item and for a name the table does not hold,
    /// which was refused where it was declared; a comparison with such a side has no second fault to report
    /// (<see cref="StatementBinder.SignaturesDiffer"/>).</summary>
    internal CalleeSignature? ProgramSignatureOf(DataItem pointer) =>
        pointer.Pic?.RestrictedPrototypeName is { } name ? ProgramPrototypeNamed(NameKeys.Key(name))?.Signature : null;

    /// <summary>The signature of the program-prototype a program-address-identifier's program-prototype-name-1 arm names
    /// (§2023:8.4.3.13.4 GR3: the identifier "has the characteristics of a program-pointer restricted to" it); null for the
    /// identifier and literal arms and for a name the table does not hold.</summary>
    internal CalleeSignature? ProgramSignatureOf(BoundProgramAddress address) =>
        address.Prototype is { } name ? ProgramPrototypeNamed(NameKeys.Key(name))?.Signature : null;

    /// <summary>The two restrictions a program-address-identifier's program-prototype-name-1 arm is described with: its TO phrase by
    /// the prototype's externalized name (<see cref="PrototypeSignatures.NamedRestriction(string)"/>) and what it may contain, the
    /// identity of the prototype's signature (<see cref="PrototypeSignatures.Identity(RestrictedPrototype)"/>). Null for the
    /// identifier and literal arms. A name the table does not hold was refused where it was declared (REPO-1), and both its
    /// restrictions are its TO phrase as written (kb/Work PB4107), which no signature identity can equal.</summary>
    internal PrototypeSignatures.PrototypeRestriction? ProgramRestrictionOf(BoundProgramAddress? address) =>
        address?.Prototype is not { } name ? null
        : ProgramPrototypeNamed(NameKeys.Key(name)) is { } p
            ? new(PrototypeSignatures.NamedRestriction(p.ExternalizedName), PrototypeSignatures.Identity(RestrictedPrototype.Of(p)))
            : new(PrototypeSignatures.NamedRestriction(name), PrototypeSignatures.NamedRestriction(name));

    // ---- questions that answer no symbol -----------------------------------------------------------------------------------

    /// <summary>Whether a PROGRAM specifier of the REPOSITORY paragraph in scope declares <paramref name="name"/>, whatever became of
    /// its externalized name (kb/Work PB4708): the one question every reader of "is this word a declared program-prototype-name"
    /// asks (the spelling-(b) arm of <c>CallBinder</c>, <see cref="WhyNoPrototype"/>, the ADDRESS OF PROGRAM operand of
    /// <c>SetBinder</c> and the USAGE PROGRAM-POINTER TO screen of the data binder).</summary>
    internal bool DeclaresProgramSpecifier(string name) =>
        _programSpecifiers.ContainsKey(NameKeys.Key(name)) || _refusedProgramSpecifiers.ContainsKey(NameKeys.Key(name));

    /// <summary>Whether a restricted pointer's <c>USAGE {FUNCTION|PROGRAM}-POINTER TO</c> phrase names a prototype in this element's
    /// scope (§2023:8.4.6.6 for a function-pointer, <paramref name="function"/>, §2023:8.4.6.8 for a program-pointer, the same
    /// sentence over the other namespace): the user-function-name or program-name of a containing definition of that kind, or a name
    /// a REPOSITORY specifier of that kind declares. The data binder's screen of the TO phrase asks it as the entry is declared, so
    /// the screen and the signature the restriction resolves to read one scope (kb/Work PB3121).</summary>
    internal bool DeclaresPrototypeName(string name, bool function) =>
        function
            ? DeclaresFunction(NameKeys.Key(name))
            : (!_containingAreFunctions && _containingDefinitions.ContainsKey(NameKeys.Key(name))) || DeclaresProgramSpecifier(name);

    /// <summary>Whether <paramref name="word"/> is the program-name of a CONTAINED program whose subtree holds <paramref name="node"/>:
    /// the program written around it and every contained program between it and the outermost one, each a containing program
    /// definition of the source element that writes <paramref name="node"/>, so a program-prototype-name there (§2023:8.4.6.8). The
    /// parse-tree half of <see cref="DeclaresPrototypeName"/>'s containing-definition leg, for a CONTAINER asking about its contained
    /// programs' statements before they bind (<c>StorageClaimScan</c>, kb/Work PB3227 review R1-1): the container's own table holds
    /// only itself and the programs containing it.</summary>
    internal static bool NamesContainedProgramHolding(Antlr4.Runtime.Tree.IParseTree node, string word)
    {
        for (var up = node.Parent; up is not null; up = up.Parent)
            if (up is WiseOwl.Cobol.Frontend.Parsing.CobolParserCore.NestedProgramContext nested
                && nested.identificationDivision()?.identificationBody()?.programIdParagraph()?.programName()?.GetText() is { } name
                && NameKeys.Key(name) == NameKeys.Key(word))
                return true;
        return false;
    }

    /// <summary>Whether <paramref name="name"/> is declared by a PROGRAM specifier whose <c>AS literal-3</c> was refused
    /// (§2023:12.3.8.3 SR2) and reported where it is written (kb/Work PB4936): a reference to it is that refusal's cascade, and its
    /// binder, not the table, asks <see cref="EditionContext.NoteCauseReportedEarlier"/> to answer for the refusal it builds
    /// (DESIGN-architecture-review section 8.3 (10) step 7). The twin of <see cref="FunctionPrototypeReference.LiteralRefused"/>.</summary>
    internal bool ProgramSpecifierLiteralRefused(string name) =>
        _refusedProgramSpecifiers.TryGetValue(NameKeys.Key(name), out var refusal) && refusal == ProgramSpecifierRefusal.Literal3;

    /// <summary>WHY <paramref name="name"/> is no program prototype here, the one sentence <c>CallBinder.ResolvePrototype</c>
    /// (COBOL1760) and the ADDRESS OF PROGRAM operand of <c>SetBinder</c> (COBOL2157) add to their refusals (kb/Work PB4633,
    /// PB4708). A word a specifier DECLARES is never called "neither declared"; the two routes to a declared word with no prototype
    /// that this sentence names are different refusals, and only the first is REPO-1. The third route reports nothing here
    /// (<see cref="ProgramSpecifierLiteralRefused"/>):
    /// <list type="number">
    /// <item>no provider answers the specifier (§2023:12.3.8.3 SR14) and COBOL5962 is reported where it is written;</item>
    /// <item>the same, but the external repository holds an entry whose own finding refuses it, which suppresses REPO-1
    /// (<c>RepositoryResolver.ReportUnanswered</c>): the sentence then names no REPO-1 and no code;</item>
    /// <item>the specifier's AS literal-3 was refused (§2023:12.3.8.3 SR2), so it registered no row at all, and its reference is
    /// the silent cascade of that refusal.</item>
    /// </list></summary>
    internal string WhyNoPrototype(string name)
    {
        const string declared = "it is declared by a PROGRAM specifier in the REPOSITORY paragraph (ISO §2023:12.3.8.2), but ";
        var key = NameKeys.Key(name);
        if (_programSpecifiers.ContainsKey(key))
            return _refusedProgramSpecifiers.TryGetValue(key, out var refusal) && refusal == ProgramSpecifierRefusal.RepositoryFinding
                ? declared + "the external repository's entry for it was refused by that repository's own finding, so it "
                  + "registers no program prototype"
                : declared + "no program prototype and no program definition specified previously in this compilation group "
                  + "and no information in the external repository answers that specifier (ISO §2023:12.3.8.3 SR14, COBOL5962), "
                  + "so it registers no program prototype";
        return "it is neither declared by a PROGRAM specifier in the REPOSITORY paragraph (ISO §2023:12.3.8.2) nor the "
               + "program-name of a containing program definition (§2023:8.4.6.8)";
    }

    /// <summary>The program-specifiers' externalized names, in the order they were written, for the backend's
    /// <see cref="ConfigurationFacts"/> (kb/Work PB2361).</summary>
    internal IReadOnlyList<string> ProgramSpecifierExternalizedNames() =>
        [.. _programSpecifiers.Values.Select(static s => s.ExternalizedName)];
}

/// <summary>ONE REPOSITORY specification of a name, as §2023:12.3.8.3 SR1 compares it: the specifier KIND (class,
/// interface, program, property, user-defined function, or intrinsic function), the value of its
/// <c>[ AS literal-n ]</c> (null when absent — the name is then externalized by the implementor's mapping of the
/// user-defined word, §2023:8.3.2.2, so two case spellings of one word are one specification), and the canonical
/// text of its <c>[ EXPANDS … USING … ]</c> phrase (null when absent). Every part of the written specification
/// that carries a meaning is a component, so "identical" is record equality.</summary>
internal sealed record RepositorySpecification(string Kind, string? As, string? Expands)
{
    public override string ToString() =>
        $"{Kind}{(As is null ? "" : $" AS \"{As}\"")}{(Expands is null ? "" : " " + Expands)}";
}
