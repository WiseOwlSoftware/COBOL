// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>
/// The object-class-names and interface-names, the compilation group's tier of the table.
/// A class or interface definition is a source unit of the group, built
/// before any source element binds so that a reference resolves a class defined later in the file, and one
/// element's REPOSITORY paragraph names classes of other units (§2023:8.4.6.4), so the names are the group's, not one
/// element's: one <see cref="ObjectClassNames"/> per <see cref="OoClassTable"/>, which builds the symbols and owns their order and the
/// skeletons; the §2023:8.3.2.2 censuses and the scopes are the group's <see cref="SourceElementScopes"/>. Every table here is
/// keyed by <see cref="CobolName"/> and private:
/// <list type="bullet">
/// <item>a written object-class-name or interface-name resolves through <see cref="Compiler.Oo.OoNameResolution.Resolve"/> or its non-diagnosing half
/// <see cref="Lookup"/>, in the referring source element's §2023:8.4.6.4 scope (<see cref="RepositoryScope"/>);</item>
/// <item>a name a SYMBOL carries as text (an object-reference description's class) is resolved here from the
/// carrier (<see cref="ClassOf"/> and its siblings); a RAISING element carries the symbol itself (<see cref="RaisingTarget"/>);</item>
/// <item>an identity the external repository publishes (§2023:8.13) is looked up or imported
/// by that identity (<see cref="FindByExternalizedName"/>, <see cref="ImportClass"/>): the operating environment's name, no
/// word of the program;</item>
/// <item>the questions that answer no symbol (an interface's method surface by method-name, the RETURNING reference graph of
/// §2023:9.3.8.2.3, a property's accessors) are the tier's, so no caller compares two of these names.</item>
/// </list>
/// </summary>
internal sealed class ObjectClassNames
{
    private readonly OoClassTable _table;

    /// <summary>The group's per-source-element tier: the entries every name here enters, the §2023:8.4.6.4 scope a written name
    /// resolves in and the §2023:8.3.2.2 census a reference records into.</summary>
    private readonly SourceElementScopes _elements;

    /// <summary>The classes of the group (a CLASS-ID's object-class-name; an expansion's <see cref="ExpansionNames.GroupNameOf"/>), and each
    /// imported class under its table key (<see cref="OoClassSymbol.ImportedKey"/>). Classes and interfaces share one name namespace (§2023:8.3.2.2).</summary>
    private readonly Dictionary<CobolName, OoClassSymbol> _classes = [];

    /// <summary>The interfaces of the group, and each imported interface under its table key.</summary>
    private readonly Dictionary<CobolName, OoInterfaceSymbol> _interfaces = [];

    /// <summary>The imported classes by their externalized identity.</summary>
    private readonly Dictionary<CobolName, OoClassSymbol> _importedClasses = [];

    /// <summary>The imported interfaces by their externalized identity.</summary>
    private readonly Dictionary<CobolName, OoInterfaceSymbol> _importedInterfaces = [];

    /// <summary>The identities already asked of the importer (a refusal is remembered).</summary>
    private readonly HashSet<CobolName> _classImportsAsked = [];
    private readonly HashSet<CobolName> _interfaceImportsAsked = [];

    /// <summary>Per interface, the prototype it presents for a method-name it inherits from several interfaces
    /// (§2023:11.6.3 SR5, <see cref="ChooseInheritedPrototype"/>), keyed by its externalized name as <see cref="AllPrototypes"/> is.</summary>
    private readonly Dictionary<OoInterfaceSymbol, Dictionary<ExternalizedMethodName, OoMethodSymbol>> _conformingChoice = [];

    internal ObjectClassNames(OoClassTable table, SourceElementScopes elements) => (_table, _elements) = (table, elements);

    /// <summary>The standard class BASE, entered the first time the group names it: the standard declares it, not the source, so
    /// its entry stands at no position, and a group that never names it has none (as an imported class is entered when it is
    /// imported).</summary>
    private OoClassSymbol StandardBase
    {
        get
        {
            if (!_elements.Entries.IdOf(_table.StandardBase).IsSet)
                _elements.Entries.Enter(null, NameClass.ObjectClass, _table.StandardBase.DisplayName, default, _table.StandardBase);
            return _table.StandardBase;
        }
    }

    /// <summary>The standard class BASE when <paramref name="name"/> is the name §2023:16.1 gives it: what a word no specifier declares would mean
    /// (<see cref="WhyUnresolved"/>). What a specifier of that name means is <see cref="ExpansionNames.Specified"/>'s answer.</summary>
    private OoClassSymbol? StandardClassNamed(CobolName name) =>
        name == NameKeys.Key(_table.StandardBase.DisplayName) ? StandardBase : null;

    /// <summary>The interface twin of <see cref="StandardClassNamed"/>, one of the two §2023:16.2 names.</summary>
    private OoInterfaceSymbol? StandardInterfaceNamed(CobolName name) => StandardInterface(i => i.DisplayName, name);

    /// <summary>The interface of the standard class BASE whose <paramref name="by"/> is <paramref name="name"/> (§2023:16.2), entered
    /// the first time the group names it, as <see cref="StandardBase"/> is; null when it is neither.</summary>
    private OoInterfaceSymbol? StandardInterface(Func<OoInterfaceSymbol, string> by, CobolName name)
    {
        var found = _table.StandardBase.Implements.Concat(_table.StandardBase.FactoryImplements)
            .FirstOrDefault(i => NameKeys.Key(by(i)) == name);
        if (found is not null && _interfaces.TryAdd(NameKeys.Key(found.Name), found))
            _elements.Entries.Enter(null, NameClass.Interface, found.Name, default, found);
        return found;
    }

    // ---- declarations (OoClassTableBuilder.Build, the importer) ------------------------------------------------------------

    /// <summary>Whether a class of the group carries the name <paramref name="word"/> (a duplicate CLASS-ID or an interface
    /// spelled like one).</summary>
    internal bool NamesClass(string word) => _classes.ContainsKey(NameKeys.Key(word));

    /// <summary>Whether an interface of the group carries the name <paramref name="word"/>.</summary>
    internal bool NamesInterface(string word) => _interfaces.ContainsKey(NameKeys.Key(word));

    /// <summary>Declare a class of the group under its object-class-name, written at <paramref name="word"/> (its CLASS-ID's, or the
    /// specifier's that asks for an expansion, <see cref="SourceMap.NameOf(OoClassSymbol)"/>), where its entry stands; false (and no entry) when one is already declared. <paramref name="endMarker"/>, the name of its END CLASS
    /// marker, is a reference to it when it repeats the name (§2023:10.7.3 SR4).</summary>
    internal bool TryDeclareClass(OoClassSymbol symbol, IToken word, ParserRuleContext? endMarker)
    {
        if (!_classes.TryAdd(NameKeys.Key(symbol.Name), symbol)) return false;
        var id = _elements.Entries.Enter(null, NameClass.ObjectClass, symbol.DeclaredName, new(word.Line, word.Column), symbol,
            Frontend.Common.CobolWordRule.WrittenSpelling(word, symbol.DeclaredName));
        RecordEndMarker(id, symbol.Name, endMarker);
        return true;
    }

    private void RecordEndMarker(SymbolId declared, string name, ParserRuleContext? endMarker)
    {
        if (endMarker is not null && NameKeys.WordOf(endMarker) == NameKeys.Key(name))
            _elements.Entries.Record(declared, NameKeys.PositionOf(endMarker.Start), endMarker.Start.Text.Length);
    }

    /// <summary>Declare an interface of the group under its interface-name, written at <paramref name="word"/> (its INTERFACE-ID's, or
    /// the specifier's that asks for an expansion), where its entry stands (the caller has refused a duplicate). <paramref name="endMarker"/>, the name of its END INTERFACE marker, is a
    /// reference to it when it repeats the name (§2023:10.7.3 SR6).</summary>
    internal void DeclareInterface(OoInterfaceSymbol symbol, IToken word, ParserRuleContext? endMarker)
    {
        _interfaces.Add(NameKeys.Key(symbol.Name), symbol);
        var id = _elements.Entries.Enter(null, NameClass.Interface, symbol.DeclaredName, new(word.Line, word.Column), symbol,
            Frontend.Common.CobolWordRule.WrittenSpelling(word, symbol.DeclaredName));
        RecordEndMarker(id, symbol.Name, endMarker);
    }

    /// <summary>Declare a parameterized class or interface definition the group writes: its own name at <paramref name="word"/>, which its
    /// END marker and the EXPANDS phrases refer to (<see cref="RecordExpands"/>), and its parameter-names (§2023:11.3.2 / §2023:11.6.2
    /// <c>USING parameter-name-1</c>), each an entry at its word, which a reference to the formal answers (<see cref="Lookup"/>'s third
    /// outcome). An expansion binds the definition's text with each formal replaced (§2023:12.3.8.4 GR5, GR8), so the words that name a
    /// formal are recorded here, as they are written, before any expansion resolves the actual parameter at their positions.</summary>
    internal void DeclareParameterized(ParserRuleContext definition, NameClass @class, ParserRuleContext word, Core.OoParameterNameContext[] formals,
        ParserRuleContext? endMarker)
    {
        var id = _elements.Entries.Enter(null, @class, word.GetText(), NameKeys.PositionOf(word.Start), definition,
            Frontend.Common.CobolWordRule.WrittenSpelling(word, word.GetText()));
        RecordEndMarker(id, word.GetText(), endMarker);
        foreach (var formal in formals)
            if (!_elements.Entries.IdOf(formal).IsSet)
                _elements.Entries.Enter(null, NameClass.ParameterName, formal.GetText(), new(formal.Start.Line, formal.Start.Column), formal,
                    Frontend.Common.CobolWordRule.WrittenSpelling(formal, formal.GetText()));
        if (!_elements.Entries.RecordsReferences) return;
        foreach (var reference in OoExpansion.FormalReferences(definition, formals))
        {
            var formal = formals.First(f => NameKeys.Key(f.GetText()) == NameKeys.Key(reference.Text));
            _elements.Entries.Record(_elements.Entries.IdOf(formal), NameKeys.PositionOf(reference), reference.Text.Length);
        }
    }

    /// <summary>The entry each class-specifier, interface-specifier and property-specifier of the group declares, by the position of its word.</summary>
    private readonly Dictionary<SymbolPosition, SymbolId> _specifierWords = [];

    /// <summary>The specifiers <see cref="_specifierWords"/> holds, in the order declared.</summary>
    private readonly List<Core.RepositoryEntryContext> _specifiers = [];

    /// <summary>Declare the word of the class-specifier, interface-specifier or property-specifier <paramref name="specifier"/>
    /// (§2023:12.3.8.2: object-class-name-1, interface-name-2, property-name-1) and answer its entry, which stands at the word, as a
    /// program-specifier's and a function-specifier's does (<see cref="PrototypeNames"/>): every reference in the specifier's scope is to it,
    /// and it is itself a reference to what it names (<see cref="RecordSpecifiers"/>). An expansion's entry already stands at the word that
    /// asks for it, a repeated specifier (§2023:12.3.8.3 SR1) is the first one's, and the specifiers of a definition expanded more than once
    /// are written once. None for a parameter-name, which the USING phrase declares, and for a word of an expansion that is written elsewhere: an
    /// actual parameter, and the text of a definition the external repository publishes.</summary>
    internal SymbolId DeclareSpecifier(Core.RepositoryEntryContext specifier)
    {
        if (SpecifierWord(specifier) is not { } word
            || word.Start is Frontend.Common.ExpansionToken { ClientWritten: true } or Frontend.Common.ExpansionToken { Region.IsRepositoryText: true }
            || specifier.PROPERTY() is null && _elements.RepositoryScopeFor(specifier).IsFormal(word.GetText())) return default;
        var at = NameKeys.PositionOf(word.Start);
        if (_specifierWords.TryGetValue(at, out var known)) return known;
        var entries = _elements.Entries;
        var @class = ClassOfSpecifier(specifier);
        var key = NameKeys.Key(word.GetText());
        var first = (specifier.Parent as Core.RepositoryParagraphContext) is { } paragraph ? FirstOf(paragraph, @class, key) : null;
        SymbolId id;
        if (first is not null && !ReferenceEquals(first, specifier)) id = DeclareSpecifier(first);
        else if (specifier.expandsPhrase() is not null && ResolveSpecifier(specifier) is { } answer && (answer.Class ?? (object?)answer.Interface) is { } expansion
            && entries.IdOf(expansion) is { IsSet: true } expanded && entries[expanded].At == at) id = expanded;
        else id = entries.Enter(null, @class, word.GetText(), at, specifier, Frontend.Common.CobolWordRule.WrittenSpelling(word, word.GetText()));
        if (!id.IsSet) return default;
        _specifierWords.Add(at, id);
        _specifiers.Add(specifier);
        return id;
    }

    /// <summary>The first specifier of each word in the REPOSITORY paragraph read last.</summary>
    private (Core.RepositoryParagraphContext Paragraph, Dictionary<(NameClass, CobolName), Core.RepositoryEntryContext> Firsts)? _firstSpecifiers;

    private Core.RepositoryEntryContext? FirstOf(Core.RepositoryParagraphContext paragraph, NameClass @class, CobolName word)
    {
        if (_firstSpecifiers is not { } read || !ReferenceEquals(read.Paragraph, paragraph))
        {
            var firsts = new Dictionary<(NameClass, CobolName), Core.RepositoryEntryContext>();
            foreach (var r in paragraph.repositoryEntry())
                if (SpecifierWord(r) is { } declared) firsts.TryAdd((ClassOfSpecifier(r), NameKeys.Key(declared.GetText())), r);
            _firstSpecifiers = read = (paragraph, firsts);
        }
        return read.Firsts.GetValueOrDefault((@class, word));
    }

    /// <summary>The word a class-specifier, an interface-specifier or a property-specifier declares; null for every other specifier.</summary>
    private static ParserRuleContext? SpecifierWord(Core.RepositoryEntryContext specifier) =>
        specifier.PROPERTY() is not null ? specifier.propertyName() : ExpansionNames.DeclaredWord(specifier);

    private static NameClass ClassOfSpecifier(Core.RepositoryEntryContext specifier) =>
        specifier.PROPERTY() is not null ? NameClass.Property
        : specifier.INTERFACE() is not null ? NameClass.Interface : NameClass.ObjectClass;

    /// <summary>The entry a reference through <paramref name="specifier"/> is of: its word's, else that of <paramref name="named"/>, what it
    /// names (also when no specifier declares the word: the containing definition's own name, §2023:12.3.8.3 SR5, SR8).</summary>
    private SymbolId EntryThrough(Core.RepositoryEntryContext? specifier, object named) =>
        specifier is not null && DeclareSpecifier(specifier) is { IsSet: true } word ? word : _elements.Entries.IdOf(named);

    /// <summary>Record that the word of each class-specifier and interface-specifier refers to the class or interface it names, parameterized or
    /// not, and what the EXPANDS phrases name (<see cref="RecordExpands"/>). Asked once every element has bound, so each specifier has its answer. A
    /// property-specifier's is recorded where its property is searched for (<see cref="RecordSpecifiedProperty"/>).</summary>
    internal void RecordSpecifiers()
    {
        var entries = _elements.Entries;
        if (!entries.RecordsReferences) return;
        RecordExpands();
        foreach (var specifier in _specifiers.Where(static s => s.PROPERTY() is null).ToList())
        {
            var (cls, ifc) = ResolveSpecifier(specifier);
            object? named = cls ?? (object?)ifc ?? (Specified(specifier) is { IsParameterized: true, Unit.ExternalizedName: { } identity }
                ? _table.ParameterizedDefinition(identity, specifier.INTERFACE() is not null)?.Ctx : null);
            RecordSpecified(specifier, named is null ? default : entries.IdOf(named));
        }
    }

    /// <summary>Record that the word of the property-specifier <paramref name="specifier"/> refers to the property that
    /// <paramref name="accessor"/> is a method of; null when no one class or interface of the paragraph has the property alone.</summary>
    internal void RecordSpecifiedProperty(Core.RepositoryEntryContext specifier, OoMethodSymbol? accessor)
    {
        if (_elements.Entries.RecordsReferences && DeclareSpecifier(specifier).IsSet)
            RecordSpecified(specifier, accessor is null ? default : MethodEntry(accessor));
    }

    /// <summary>Record that the word of <paramref name="specifier"/> refers to <paramref name="named"/>, or to the first specifier of the word
    /// when it repeats one. The word that asks for an expansion is the expansion's own.</summary>
    private void RecordSpecified(Core.RepositoryEntryContext specifier, SymbolId named)
    {
        var entries = _elements.Entries;
        var word = SpecifierWord(specifier)!.Start;
        var at = NameKeys.PositionOf(word);
        var declared = _specifierWords[at];
        if (entries[declared].At != at) named = declared;
        else if (named == declared) return;
        entries.Record(named, at, word.Text.Length);
    }

    /// <summary>Record the references of the group's EXPANDS phrases (§2023:12.3.8.2): the parameterized definition each names, and each
    /// actual parameter, each through its own specifier of the same REPOSITORY paragraph (§2023:12.3.8.3 SR4, SR7).
    /// A parameterized definition another group published is entered here, at no position.</summary>
    private void RecordExpands()
    {
        var entries = _elements.Entries;
        foreach (var (entry, of) in _table.Expands)
        {
            var phrase = entry.expandsPhrase();
            var target = phrase.expandsTarget();
            var definition = entries.IdOf(of.Ctx);
            if (!definition.IsSet) definition = entries.Enter(null, of.IsInterface ? NameClass.Interface : NameClass.ObjectClass, of.Name, default, of.Ctx);
            var paragraph = ((Core.RepositoryParagraphContext)entry.Parent).repositoryEntry();
            entries.Record(EntryThrough(ExpansionNames.SpecifierDeclaring(paragraph, target.GetText(), specifierOnly: true, of.IsInterface), of.Ctx),
                NameKeys.PositionOf(target.Start), target.Start.Text.Length);
            foreach (var actual in phrase.expandsActual())
            {
                if (ExpansionNames.SpecifierDeclaring(paragraph, actual.GetText()) is not { } specifier) continue;
                var (cls, ifc) = ResolveSpecifier(specifier);
                if ((cls ?? (object?)ifc) is { } named) entries.Record(EntryThrough(specifier, named), NameKeys.PositionOf(actual.Start), actual.Start.Text.Length);
            }
        }
    }

    /// <summary>The entry of each property-name the group's property methods define, by the class or interface, its half and the name.</summary>
    private readonly Dictionary<(object Definition, bool Factory, CobolName Name), SymbolId> _properties = [];

    /// <summary>Declare the method-name of <paramref name="method"/>, which a METHOD-ID paragraph of <paramref name="definition"/> writes at
    /// <paramref name="word"/>. <paramref name="endMarker"/>, the name of its END METHOD marker, is a reference to it when it repeats the name
    /// (§2023:10.7.3 SR5). The GET and the SET PROPERTY method of one property-name define one property (§2023:11.7.4 GR6, GR7): the first
    /// makes its entry and the other refers to it.</summary>
    internal void DeclareMethod(object definition, OoMethodSymbol method, ParserRuleContext word, ParserRuleContext? endMarker)
    {
        var entries = _elements.Entries;
        if (method.PropertyName is not { } property)
        {
            var id = entries.Enter(null, NameClass.Method, method.Name, NameKeys.PositionOf(word.Start), method, method.WrittenName);
            RecordEndMarker(id, method.Name, endMarker);
            return;
        }
        var key = (definition, method.IsFactory, NameKeys.Key(property));
        if (_properties.TryGetValue(key, out var known))
        {
            entries.Answer(method, known);
            entries.Record(known, NameKeys.PositionOf(word.Start), word.Start.Text.Length);
            return;
        }
        _properties.Add(key, entries.Enter(null, NameClass.Property, property, NameKeys.PositionOf(word.Start), method, method.WrittenName));
    }

    /// <summary>Record the reference <paramref name="written"/> to <paramref name="method"/>: literal-1 of an INVOKE statement or of an inline
    /// method invocation, or the property-name of an object property, which <paramref name="specifier"/> declares.</summary>
    internal void RecordMethod(OoMethodSymbol method, IToken written, Core.RepositoryEntryContext? specifier = null)
    {
        var entries = _elements.Entries;
        if (!entries.RecordsReferences) return;
        var id = specifier is null ? default : DeclareSpecifier(specifier);
        entries.Record(id.IsSet ? id : MethodEntry(method), NameKeys.PositionOf(written), written.Text.Length);
    }

    /// <summary>The entry of the method-name or property-name of <paramref name="method"/>. The property-name of a PROPERTY clause is its data
    /// item's (§2023:13.18.42.4 GR1). A method no METHOD-ID of the group writes (the standard class BASE's, an imported class's) is entered
    /// where its first reference is identified, at no position.</summary>
    private SymbolId MethodEntry(OoMethodSymbol method)
    {
        var entries = _elements.Entries;
        var id = entries.IdOf((object?)method.PropertySubject ?? method);
        return id.IsSet ? id
            : entries.Enter(null, method.PropertyName is null ? NameClass.Method : NameClass.Property, method.PropertyName ?? method.Name, default, method,
                method.WrittenName);
    }

    // ---- the external repository's identities ------------------------------------------------------------------------

    /// <summary>The class whose externalized name (its CLASS-ID's <c>AS literal-1</c>, or its name) is
    /// <paramref name="externalized"/>: what a REPOSITORY class-specifier's <c>AS literal-1</c> names (ISO §2023:12.3.8.4 GR2): the group's, else the standard class by its identity (<see cref="OoStandardClasses.BaseIdentity"/>), else one
    /// already imported.</summary>
    internal OoClassSymbol? FindByExternalizedName(string externalized)
    {
        var key = NameKeys.Key(externalized);
        return _table.Classes.FirstOrDefault(c => NameKeys.Key(c.ExternalizedName) == key)
            ?? (NameKeys.Key(_table.StandardBase.ExternalizedName) == key ? StandardBase : _importedClasses.GetValueOrDefault(key));
    }

    /// <summary>The interface twin of <see cref="FindByExternalizedName"/> (literal-2): the group's, else one of the standard class
    /// BASE's two, else one already imported.</summary>
    internal OoInterfaceSymbol? FindInterfaceByExternalizedName(string externalized)
    {
        var key = NameKeys.Key(externalized);
        return _table.Interfaces.FirstOrDefault(i => NameKeys.Key(i.ExternalizedName) == key) ?? StandardInterface(i => i.ExternalizedName, key)
            ?? _importedInterfaces.GetValueOrDefault(key);
    }

    /// <summary>The import: the class whose externalized name is
    /// <paramref name="identity"/> (the group's own definition, the standard class by its identity, else one already imported)
    /// and otherwise the one the external repository publishes, registered here by that identity so the whole group shares
    /// one symbol per identity. Null when nothing answers; the importer has
    /// reported a finding of its own when it refused one. Each identity is asked of the importer once (a refusal is remembered), and a table
    /// with no importer has nothing to ask. <paramref name="specifier"/> is the REPOSITORY entry that names it, where the importer's findings stand
    /// whichever reference asks first; null for a class only another import names.</summary>
    internal OoClassSymbol? ImportClass(string identity, Core.RepositoryEntryContext? specifier = null) =>
        FindByExternalizedName(identity) ?? ImportedClass(identity, specifier);

    private OoClassSymbol? ImportedClass(string identity, Core.RepositoryEntryContext? specifier)
    {
        if (_table.Importer is not { } importer || !_classImportsAsked.Add(NameKeys.Key(identity))) return null;
        if (importer.Class(identity, _table, specifier) is not { } found) return null;
        // Registered before it is completed: a method of the class that takes the class itself, or a class that takes it,
        // names this identity, which must answer with the symbol under construction rather than ask again.
        var symbol = found.Symbol;
        // Imported from the external repository: declared by no source text of this group, so its entry stands at no position.
        _elements.Entries.Enter(null, NameClass.ObjectClass, symbol.Name, default, symbol);
        _importedClasses[NameKeys.Key(symbol.ExternalizedName)] = symbol;
        _table.AddImported(symbol);
        _classes[NameKeys.Key(symbol.Name)] = symbol;
        CompleteImport(found.Complete);
        return symbol;
    }

    /// <summary>The interface twin of <see cref="ImportClass"/> (ISO §2023:12.3.8.3 SR9),
    /// registered here by identity and before it is completed (its INHERITS list and its prototypes name other interfaces, and
    /// a prototype may name its own).</summary>
    internal OoInterfaceSymbol? ImportInterface(string identity, Core.RepositoryEntryContext? specifier = null) =>
        FindInterfaceByExternalizedName(identity) ?? ImportedInterface(identity, specifier);

    private OoInterfaceSymbol? ImportedInterface(string identity, Core.RepositoryEntryContext? specifier)
    {
        if (_table.Importer is not { } importer || !_interfaceImportsAsked.Add(NameKeys.Key(identity))) return null;
        if (importer.Interface(identity, _table, specifier) is not { } found) return null;
        var symbol = found.Symbol;
        _elements.Entries.Enter(null, NameClass.Interface, symbol.Name, default, symbol);
        _importedInterfaces[NameKeys.Key(symbol.ExternalizedName)] = symbol;
        _table.AddImported(symbol);
        _interfaces[NameKeys.Key(symbol.Name)] = symbol;
        CompleteImport(found.Complete);
        return symbol;
    }

    /// <summary>Fill an imported symbol from its record, which may import what it names; when the outermost import ends, every type it added is
    /// complete and is described (<see cref="OoClassTable.DescribeLateImports"/>).</summary>
    private void CompleteImport(Action complete)
    {
        _importsOpen++;
        complete();
        if (--_importsOpen == 0) _table.DescribeLateImports();
    }

    private int _importsOpen;

    // ---- a written name ------------------------------------------------------------------------------------------------

    /// <summary>The one statement of why a parameterized name is refused outside the REPOSITORY paragraph,
    /// or null when <paramref name="name"/> names no parameterized definition. A parameterized definition is a skeleton, never a
    /// class or interface, so a reference to it can never resolve, and the message says which rule rather than "not defined":
    /// §2023:12.3.8.4 GR1 (class) and GR7 (interface), §2014:12.3.7.3 GR1 and GR7, confine the name to the REPOSITORY paragraph;
    /// at COBOL-2002, whose text gives an unexpanded name no meaning (§2002:9.3.12, §2002:9.3.13), the refusal is the
    /// determination D-PARAMETERIZED-UNEXPANDED (<c>docs/conformance/3/</c>). Every reference site asks it: the funnel
    /// (<see cref="Compiler.Oo.OoNameResolution.Resolve"/>) and the INVOKE receiver's class-name-1 reading.</summary>
    /// <param name="edition">The edition whose rule the ground cites.</param>
    /// <param name="site">The reference: the specifier in force there says what the word names.</param>
    /// <param name="name">The word to look up.</param>
    /// <param name="nameWritten">The same word as the message shows it.</param>
    /// <param name="ruleCitation">The referencing construct's own rule, or null when the ground alone is cited.</param>
    internal string? ParameterizedGround(EditionInfo edition, RuleContext? site, string name, string nameWritten, string? ruleCitation) =>
        !NamesParameterized(site, name) ? null
        : $"'{nameWritten}' is a parameterized class or interface (its CLASS-ID / INTERFACE-ID paragraph has a USING clause), "
          + "which may be specified only in the REPOSITORY paragraph — reference an expansion of it, declared with the EXPANDS "
          + $"phrase ({(ruleCitation is null ? "" : ruleCitation + "; ")}"
          + EditionInfo.Designated(edition.CiteFrom2002("§2002:9.3.12; §2002:9.3.13; determination D-PARAMETERIZED-UNEXPANDED", "§2023:12.3.8.4 GR1/GR7",
              "§2014:12.3.7.3 GR1/GR7"))
          + ")";

    /// <summary>Whether <paramref name="name"/> at <paramref name="site"/> names a parameterized definition: the one its specifier in force there
    /// names (<see cref="Specified"/>), else, with no specifier, the one of the group that declares the word.</summary>
    private bool NamesParameterized(RuleContext? site, string name)
    {
        var scope = _elements.RepositoryScopeFor(site);
        var cls = scope.SpecifierEntry(name, interfaceSpecifier: false);
        var ifc = scope.SpecifierEntry(name, interfaceSpecifier: true);
        return cls is null && ifc is null ? _table.DeclaresParameterized(name)
            : cls is not null && Specified(cls).IsParameterized || ifc is not null && Specified(ifc).IsParameterized;
    }

    /// <summary>The interface of the compilation group named <paramref name="name"/>, whatever source element asks: the recovery of
    /// a refused INHERITS or IMPLEMENTS operand that names an interface the group defines but the element's REPOSITORY does not
    /// declare (<see cref="OoNameUnresolved.DefinedNotDeclared"/>). The refusal was reported; the definition takes the interface the
    /// programmer wrote, so no conformance rule refuses the same mistake again at each use of the class.</summary>
    internal OoInterfaceSymbol? DefinedInterface(string name) => InterfaceKeyed(name);

    /// <summary>Why a written <paramref name="name"/> that <see cref="Lookup"/> did not resolve and that names no parameterized
    /// definition (<see cref="ParameterizedGround"/>) is refused (§2023:8.4.6.4): the standard class not declared in the REPOSITORY
    /// paragraph, a definition of the group not declared there, or no definition. The one reporter,
    /// <see cref="Compiler.Oo.OoNameResolution.Resolve"/>, words each with its caller's site, code and rule; the table reports
    /// nothing.</summary>
    internal OoNameUnresolved WhyUnresolved(string name, OoNameWant want)
    {
        var cls = want is OoNameWant.Class or OoNameWant.Either ? ClassKeyed(name) : null;
        if (cls is null && want is OoNameWant.Class or OoNameWant.Either && StandardClassNamed(NameKeys.Key(name)) is not null)
            return OoNameUnresolved.StandardClassNotDeclared;
        bool wantsInterface = want is OoNameWant.Interface or OoNameWant.Either;
        if (cls is not null || wantsInterface && InterfaceKeyed(name) is not null) return OoNameUnresolved.DefinedNotDeclared;
        return wantsInterface && StandardInterfaceNamed(NameKeys.Key(name)) is not null
            ? OoNameUnresolved.StandardInterfaceNotDeclared : OoNameUnresolved.NotDefined;
    }

    /// <summary>The non-diagnosing half of <see cref="Compiler.Oo.OoNameResolution.Resolve"/>, for the sites that partition on "is this word a class-name
    /// here?": the PROCEDURE DIVISION / METHOD-ID RAISING word that may instead be an exception-name (§2023:14.2.2 SR7 vs SR8 and
    /// SR9), and INVOKE's receiver, which may instead be an identifier. The partition uses the same scoped set: a class the
    /// source element cannot reference is not a class-name in that position. A name of several words names nothing.
    /// <para>A name that resolves is a USE of the word as that type in the referring source element, which that element's
    /// §2023:8.3.2.2 census records (<see cref="SourceElementScopes.RecordReferenceUse"/>): the one thing this half
    /// reports, and only for a word the element has made two types. A parameter-name is recorded as the type its own
    /// definition's REPOSITORY specifier declares it (§2023:11.3.3 SR8 / §2023:11.6.3 SR4 require that specifier), so the
    /// definition's own references to its formal agree with its declaration of it. The census records the word as written,
    /// as the declaration funnel does, so a conflict is worded in the programmer's spelling.</para>
    /// <para>This is the compilation group tier's recording point, the twin of <see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>: only the
    /// table makes an <see cref="OoNameResult"/>, and it records the occurrence here, at <paramref name="written"/>, under the
    /// condition the census use is recorded.</para></summary>
    internal OoNameResult Lookup(RuleContext? site, ParserRuleContext written, OoNameWant want)
    {
        if (NameKeys.WordOf(written) is not { } key) return default;
        var found = Find(site, key, want);
        if (found.IsFormal || found.Ok)
        {
            _elements.RecordReferenceUse(site, written.GetText(),
                found.Class is not null || found.IsFormal && _elements.RepositoryScopeFor(site).DeclaresClass(key.Word)
                    ? UserWordKind.ObjectClassName : UserWordKind.InterfaceName, written);
            // The answer carries the entry its declaration made: the specifier's in force here, or the class's or interface's own.
            var scope = _elements.RepositoryScopeFor(site);
            found = found with
            {
                Entry = found.Ok
                    ? EntryThrough(scope.SpecifierEntry(key.Word, interfaceSpecifier: found.Interface is not null), found.Class ?? (object)found.Interface!)
                    : _elements.Entries.IdOf(scope.FormalDeclaration(key.Word)
                        ?? throw new InvalidOperationException($"the formal '{key.Word}' has no declaration")),
            };
            if (!found.Entry.IsSet)
                throw new InvalidOperationException($"ObjectClassNames.Lookup answered '{key.Word}', whose declaration entered no "
                    + "entry: every declaring path enters its name");
            // The written word's occurrence, under the condition its use is recorded; a site that asks twice for one written
            // word (RaisingPhrase.Partition's re-ask under FACTORY OF) records it once, keyed by where it is written.
            _elements.Entries.Record(found.Entry, NameKeys.PositionOf(written.Start), written.Start.Text.Length);
        }
        return found;
    }

    /// <summary>The resolution <see cref="Lookup"/> answers, before it records the use.</summary>
    private OoNameResult Find(RuleContext? site, CobolName key, OoNameWant want)
    {
        var scope = _elements.RepositoryScopeFor(site);
        string name = key.Word;
        // A parameter-name of the enclosing parameterized definition, in a position of the kind its own REPOSITORY specifier
        // declares (§2023:11.3.3 SR8 / §2023:11.6.3 SR4 make that declaration mandatory). Asked first: inside the definition
        // the word names the formal even when some class of the group is spelled the same, since every expansion replaces it
        // (§2023:12.3.8.4 GR5 / GR8).
        if (scope.IsFormal(name)
            && (want is OoNameWant.Class or OoNameWant.Either && scope.DeclaresClass(name)
                || want is OoNameWant.Interface or OoNameWant.Either && scope.DeclaresInterface(name)))
            return new OoNameResult(null, null, IsFormal: true);
        if (want is OoNameWant.Class or OoNameWant.Either && scope.ClassTarget(name, out _)
            && ClassSpecified(scope, name) is { } cls)
            return new OoNameResult(cls, null);
        if (want is OoNameWant.Interface or OoNameWant.Either && scope.InterfaceTarget(name, out _)
            && InterfaceSpecified(scope, name) is { } ifc)
            return new OoNameResult(null, ifc);
        return default;
    }

    /// <summary>The one word-to-symbol rule of a REPOSITORY specifier: the class that the class-specifier in force in
    /// <paramref name="scope"/> for <paramref name="word"/> names (<see cref="InterfaceSpecified"/> is its interface twin, the same rule over the interfaces): the class
    /// externalized as determination D-R3 selects (<see cref="Specified"/>), of the group, the external repository, or the standard class
    /// BASE (<see cref="ImportClass"/>; the group's definition wins a tie with the repository). A word with no
    /// specifier is the containing definition's own name, whose own specifier "is ignored" (§2023:12.3.8.3 SR5,
    /// SR8): it is that definition's (<see cref="ClassDefinedAs"/>), whatever else has the word or is externalized so. Null when nothing answers, or a parameterized definition does,
    /// which is no class (§2023:12.3.8.4 GR1; <see cref="ParameterizedGround"/>). Every asker asks this, and keeps only its own
    /// question: <see cref="Find"/> (a reference) and <see cref="ResolveSpecifier"/> (the specifier itself), which the §2023:12.3.8.3 SR6
    /// and SR9 screens, the SR16 property check and the expansion placement ask.</summary>
    private OoClassSymbol? ClassSpecified(RepositoryScope scope, string word) =>
        scope.SpecifierEntry(word, interfaceSpecifier: false) is not { } specifier ? ClassDefinedAs(scope.Definition, word)
        : Specified(specifier) is { IsParameterized: false, Unit.ExternalizedName: { } identity } ? ImportClass(identity, specifier) : null;

    /// <summary>The interface twin of <see cref="ClassSpecified"/>, over the group's interfaces, the external repository's and the
    /// standard class BASE's (§2023:16.2).</summary>
    private OoInterfaceSymbol? InterfaceSpecified(RepositoryScope scope, string word) =>
        scope.SpecifierEntry(word, interfaceSpecifier: true) is not { } specifier ? InterfaceKeyed(_table.InterfaceOf(scope.Definition)?.Name ?? word)
        : Specified(specifier) is { IsParameterized: false, Unit.ExternalizedName: { } identity } ? ImportInterface(identity, specifier) : null;

    /// <summary>The class that the class definition <paramref name="definition"/> declares, which its own name <paramref name="word"/> means
    /// inside it (§2023:8.4.6.4), under the key the table holds it by, which an expansion's word need not be. The definition an imported class
    /// carries, bound here as the source of a copy (<see cref="OoClassSymbol.CopyOf"/>), is in no name table, and its name is that imported
    /// class.</summary>
    private OoClassSymbol? ClassDefinedAs(ParserRuleContext? definition, string word)
    {
        var defined = _table.ClassOf(definition);
        return defined?.CopyOf ?? ClassKeyed(defined?.Name ?? word);
    }

    /// <summary>What the class-specifier or interface-specifier <paramref name="specifier"/> names (<see cref="ExpansionNames.Specified"/>).</summary>
    internal ExpansionNames.SpecifiedClass Specified(Core.RepositoryEntryContext specifier)
    {
        bool isInterface = specifier.INTERFACE() is not null;
        string word = (isInterface ? (ParserRuleContext)specifier.interfaceName() : specifier.className()).GetText();
        var scope = _elements.RepositoryScopeFor(specifier);
        string? literal;
        if (isInterface) scope.InterfaceTarget(word, out literal); else scope.ClassTarget(word, out literal);
        return _table.Specified(specifier, word, literal);
    }

    /// <summary>The REPOSITORY entries of the specifiers in force at <paramref name="site"/> that declare <paramref name="word"/> as
    /// <paramref name="want"/> asks (a class-specifier, an interface-specifier, or either): the declarations a reference that
    /// resolves to nothing answers through on the refusal ledger (<see cref="EditionContext.NoteCauseReportedAtEntry(IEnumerable{object})"/>).</summary>
    internal IEnumerable<object> SpecifierEntries(RuleContext? site, string word, OoNameWant want)
    {
        var scope = _elements.RepositoryScopeFor(site);
        if (want is OoNameWant.Class or OoNameWant.Either && scope.SpecifierEntry(word, interfaceSpecifier: false) is { } cls) yield return cls;
        if (want is OoNameWant.Interface or OoNameWant.Either && scope.SpecifierEntry(word, interfaceSpecifier: true) is { } ifc) yield return ifc;
    }

    /// <summary>The class or interface a class-specifier or interface-specifier <paramref name="entry"/> stands for in its own
    /// scope (what <see cref="ClassSpecified"/> answers for it) without recording a use of the word (the NON-diagnosing, census-free half of
    /// <see cref="Lookup"/>). Neither when nothing answers or the word is a formal parameter-name of the definition it lies
    /// in.</summary>
    internal (OoClassSymbol? Class, OoInterfaceSymbol? Interface) ResolveSpecifier(Core.RepositoryEntryContext entry)
    {
        var scope = _elements.RepositoryScopeFor(entry);
        if (entry.className() is { } cn)
        {
            string word = cn.GetText();
            if (scope.IsFormal(word) || !scope.ClassTarget(word, out _)) return default;
            return (ClassSpecified(scope, word), null);
        }
        if (entry.interfaceName() is { } inm)
        {
            string word = inm.GetText();
            if (scope.IsFormal(word) || !scope.InterfaceTarget(word, out _)) return default;
            return (null, InterfaceSpecified(scope, word));
        }
        return default;
    }

    // ---- a name a symbol carries -------------------------------------------------------------------------------------

    /// <summary>The class an object-reference description names (its <see cref="ObjectRefDescriptor.Name"/>, the table key the
    /// description was resolved to where it was written), or null.</summary>
    internal OoClassSymbol? ClassOf(ObjectRefDescriptor described) => described.Name is { } n ? ClassKeyed(n) : null;

    /// <summary>The interface an object-reference description names, or null.</summary>
    internal OoInterfaceSymbol? InterfaceOf(ObjectRefDescriptor described) => described.Name is { } n ? InterfaceKeyed(n) : null;

    /// <summary>The class or interface a table key <paramref name="name"/> names (an object-reference description's), printed for a diagnostic: its definition's <see cref="OoClassSymbol.DisplayName"/> or
    /// <see cref="OoInterfaceSymbol.DisplayName"/>, never the key, which below 2023 may hold a private-use stand-in; the key itself
    /// when it names neither.</summary>
    internal string DisplayNameOf(string name) => ClassKeyed(name)?.DisplayName ?? InterfaceKeyed(name)?.DisplayName ?? name;

    /// <summary>The unexpanded parameterized class an ACTIVE-CLASS description written inside it names (its containing class,
    /// <see cref="ObjectRefDescriptor.ActiveClass"/>): it is in no name lookup (it creates no class), but its
    /// bodies bind as themselves and SELF there is described by it.</summary>
    internal OoClassSymbol? SkeletonOf(ObjectRefDescriptor described) =>
        described.IsActiveClass && described.Name is { } n
            ? _table.ParameterizedClasses.FirstOrDefault(c => NameKeys.Key(c.Name) == NameKeys.Key(n))
            : null;

    /// <summary>A class of the group or an imported one by its table key, or the standard class BASE (ISO §2023:16.1) by its own, which is no word's
    /// (<see cref="OoStandardClasses.BaseIdentity"/>): what the word means is its specifier's question (<see cref="Specified"/>).</summary>
    private OoClassSymbol? ClassKeyed(string name)
    {
        var key = NameKeys.Key(name);
        return _classes.GetValueOrDefault(key) ?? (key == NameKeys.Key(_table.StandardBase.Name) ? StandardBase : null);
    }

    /// <summary>An interface of the group by its table key.</summary>
    private OoInterfaceSymbol? InterfaceKeyed(string name) => _interfaces.GetValueOrDefault(NameKeys.Key(name));

    // ---- the questions that answer no symbol ---------------------------------------------------------------------------

    /// <summary>Record <paramref name="proto"/> as the prototype <paramref name="iface"/> presents for a method-name it inherits
    /// from several interfaces: §2023:11.6.3 SR5 requires "this interface conforms to all inherited interfaces", so one
    /// inherited prototype shall conform to every other; <c>OoClassTable.ResolveInheritedPrototypes</c>, its one caller, finds it.
    /// <see cref="OoInterfaceSymbol.PresentedInherited"/>, which the emitter reads, is the interface's chosen set.</summary>
    internal void ChooseInheritedPrototype(OoInterfaceSymbol iface, OoMethodSymbol proto)
    {
        if (!_conformingChoice.TryGetValue(iface, out var chosen)) _conformingChoice[iface] = chosen = [];
        chosen[proto.RosterKey] = proto;
        iface.Present([.. chosen.Values]);
    }

    /// <summary>The interface's full method surface: own prototypes + the INHERITS closure (§2023:9.3.8.2.2), one prototype per
    /// method-name, the externalized one (§2023:11.7.4 GR1b). A name the interface declares presents its own prototype, which conforms
    /// to each inherited one of the name (<c>OverrideResolver.CheckPrototypes</c>); another name
    /// inherited from several interfaces presents the prototype every other one conforms to (<see cref="ChooseInheritedPrototype"/>;
    /// §2023:11.6.3 SR5), before that pass, the nearest (<see cref="OoInterfaceSymbol.InheritedClosure"/>'s order).</summary>
    internal IReadOnlyList<OoMethodSymbol> AllPrototypes(OoInterfaceSymbol iface)
    {
        var surface = new List<OoMethodSymbol>();
        var choice = _conformingChoice.GetValueOrDefault(iface);
        var seen = new HashSet<ExternalizedMethodName>();
        foreach (var i in iface.InheritedClosure(includeSelf: true))
            foreach (var m in i.Prototypes)
                if (seen.Add(m.RosterKey))
                    surface.Add(choice?.GetValueOrDefault(m.RosterKey) ?? m);
        return surface;
    }

    /// <summary>The first of <paramref name="methods"/> that is a property
    /// accessor of the property <paramref name="property"/> (the name the declared classes know it by: a PROPERTY specifier's
    /// literal-4, or its property-name-1, §2023:12.3.8.3 SR16); null when none is. The search over a roster is the table's,
    /// so no caller applies a name equality to each method.</summary>
    internal static OoMethodSymbol? AccessorAmong(IEnumerable<OoMethodSymbol> methods, string property)
    {
        var key = NameKeys.Key(property);
        foreach (var m in methods)
            if (m.Accessor != '\0' && m.PropertyName is { } own && NameKeys.Key(own) == key) return m;
        return null;
    }

    /// <summary>Does the RETURNING reference graph lead from the class or interface named <paramref name="start"/> to the one
    /// named <paramref name="target"/> (the start itself counting, a direct reference)? ISO §2023:9.3.8.2.3's closing sentence:
    /// a class or an interface is a node by its NAME, the key this tier resolves both by; the edges are
    /// every RETURNING item of a class's methods (instance and factory) or an interface's prototypes (inherited ones included),
    /// a class's INHERITS and both IMPLEMENTS lists, an interface's INHERITS. Breadth-first with a visited set.</summary>
    internal bool ReturningReaches(string start, string target)
    {
        var goal = NameKeys.Key(target);
        var seen = new HashSet<CobolName>();
        var queue = new Queue<string>();
        queue.Enqueue(start);
        while (queue.Count > 0)
        {
            string node = queue.Dequeue();
            if (!seen.Add(NameKeys.Key(node))) continue;
            if (NameKeys.Key(node) == goal) return true;
            if (ClassKeyed(node) is { } cls)
            {
                foreach (var m in cls.Methods.Concat(cls.FactoryMethods))
                    if (ReturningReference(m) is { } r) queue.Enqueue(r);
                foreach (var b in cls.Superclasses) queue.Enqueue(b.Name);
                foreach (var i in cls.Implements.Concat(cls.FactoryImplements)) queue.Enqueue(i.Name);
            }
            else if (InterfaceKeyed(node) is { } iface)
            {
                foreach (var p in AllPrototypes(iface))
                    if (ReturningReference(p) is { } r) queue.Enqueue(r);
                foreach (var i in iface.Inherits) queue.Enqueue(i.Name);
            }
        }
        return false;
    }

    /// <summary>The class or interface a method's RETURNING item references: the name an object reference described with an
    /// object-class-name, an interface-name or ACTIVE-CLASS (whose descriptor names the containing class) carries; null for a
    /// universal reference or a returning item that is not an object reference.</summary>
    internal static string? ReturningReference(OoMethodSymbol m) =>
        m.Binding?.Returning?.Pic is { Category: PicCategory.ObjectReference, ObjectRef: { Kind: not ObjectRefKind.Universal, Name: { } n } }
            ? n : null;

    /// <summary>For each written word of <paramref name="words"/> (an INHERITS clause's operands), whether an earlier word of the
    /// list is the same name (§2023:8.3.2.2: the Annex C fold): §2023:11.3.3 SR7 and §2023:11.6.3 SR6 forbid a repeat.</summary>
    internal static bool[] RepeatsAnEarlierWord(IReadOnlyList<ParserRuleContext> words)
    {
        var seen = new HashSet<CobolName>();
        var repeats = new bool[words.Count];
        for (int i = 0; i < words.Count; i++)
            repeats[i] = !seen.Add(NameKeys.Key(words[i].GetText()));
        return repeats;
    }

    /// <summary>Is the written <paramref name="word"/> the same name as one of <paramref name="declared"/> (a parameterized class
    /// definition's parameter-names, §2023:11.3.2 `USING parameter-name-1`; or its own name)?</summary>
    internal static bool NamesOneOf(ParserRuleContext word, IEnumerable<ParserRuleContext> declared)
    {
        var key = NameKeys.Key(word.GetText());
        return declared.Any(d => NameKeys.Key(d.GetText()) == key);
    }

    /// <summary>Is <paramref name="written"/> a parameter-name a parameterized class definition bound as itself names in its
    /// INHERITS clause (<see cref="OoClassSymbol.FormalBases"/>; §2023:8.4.3.8.3 SR4 over a formal superclass)?</summary>
    internal static bool NamesFormalBase(ParserRuleContext written, OoClassSymbol cls)
    {
        var key = NameKeys.Key(written.GetText());
        return cls.FormalBases.Any(formal => NameKeys.Key(formal) == key);
    }
}
