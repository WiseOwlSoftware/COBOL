// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>
/// The OBJECT-CLASS-NAMES and INTERFACE-NAMES, THE COMPILATION GROUP'S TIER of the table (docs/rearchitecture/DESIGN-listing.md
/// section 6.7.1, "Step 6b, the OO names"; kb/Work PB5932). A class or interface definition is a source unit of the group, built
/// before any source element binds so that a reference resolves a class defined later in the file (OO deep-dive D1), and one
/// element's REPOSITORY paragraph names classes of other units (§2023:8.4.6.4), so the names are the group's, not one
/// element's: one <see cref="ObjectClassNames"/> per <see cref="OoClassTable"/>, which builds the symbols and owns their order and the
/// skeletons; the §2023:8.3.2.2 censuses and the scopes are the group's <see cref="SourceElementScopes"/>. Every table here is
/// keyed by <see cref="CobolName"/> and private:
/// <list type="bullet">
/// <item>a WRITTEN object-class-name or interface-name resolves through <see cref="Resolve"/> or its non-diagnosing half
/// <see cref="Lookup"/>, in the referring source element's §2023:8.4.6.4 scope (<see cref="RepositoryScope"/>);</item>
/// <item>a name a SYMBOL carries as text (an object-reference description's class) is resolved here from the
/// carrier (<see cref="ClassOf"/> and its siblings), as slice 6 resolves a restricted program-pointer's
/// prototype; a RAISING element carries the symbol itself (<see cref="RaisingTarget"/>);</item>
/// <item>an identity the external repository publishes (§2023:8.13; DESIGN-external-repository §8.4) is looked up or imported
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
    /// IMPORTED class under its table key (<see cref="OoClassTable.ImportedKey"/>). Classes and interfaces share ONE name namespace (§2023:8.3.2.2).</summary>
    private readonly Dictionary<CobolName, OoClassSymbol> _classes = [];

    /// <summary>The interfaces of the group, and each imported interface under its table key.</summary>
    private readonly Dictionary<CobolName, OoInterfaceSymbol> _interfaces = [];

    /// <summary>The imported classes by their externalized identity (DESIGN-external-repository §10.1).</summary>
    private readonly Dictionary<CobolName, OoClassSymbol> _importedClasses = [];

    /// <summary>The imported interfaces by their externalized identity (DESIGN-external-repository §10.6).</summary>
    private readonly Dictionary<CobolName, OoInterfaceSymbol> _importedInterfaces = [];

    /// <summary>The identities already asked of the importer (a refusal is remembered).</summary>
    private readonly HashSet<CobolName> _classImportsAsked = [];
    private readonly HashSet<CobolName> _interfaceImportsAsked = [];

    /// <summary>Per interface, the prototype it PRESENTS for a method-name it inherits from several interfaces
    /// (§2023:11.6.3 SR5, <see cref="ChooseInheritedPrototype"/>), keyed by method-name as <see cref="AllPrototypes"/> is.</summary>
    private readonly Dictionary<OoInterfaceSymbol, Dictionary<CobolName, OoMethodSymbol>> _conformingChoice = [];

    internal ObjectClassNames(OoClassTable table, SourceElementScopes elements) => (_table, _elements) = (table, elements);

    /// <summary>The standard class BASE, entered the first time the group names it: the standard declares it, not the source, so
    /// its entry stands at no position, and a group that never names it has none (as an imported class is entered when it is
    /// imported).</summary>
    private OoClassSymbol StandardBase
    {
        get
        {
            if (!_elements.Entries.IdOf(_table.StandardBase).IsSet)
                _elements.Entries.Enter(null, NameClass.ObjectClass, _table.StandardBase.Name, default, _table.StandardBase);
            return _table.StandardBase;
        }
    }

    /// <summary>The interface of the standard class BASE whose externalized name is <paramref name="identity"/> (§2023:16.2), entered
    /// the first time the group names it, as <see cref="StandardBase"/> is; null when it is neither.</summary>
    private OoInterfaceSymbol? StandardInterface(CobolName identity)
    {
        var found = _table.StandardBase.Implements.Concat(_table.StandardBase.FactoryImplements)
            .FirstOrDefault(i => NameKeys.Key(i.ExternalizedName) == identity);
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

    /// <summary>Declare a class of the group under its object-class-name, written at <paramref name="word"/> (its CLASS-ID's), where
    /// its entry stands; false (and no entry) when one is already declared.</summary>
    internal bool TryDeclareClass(OoClassSymbol symbol, IToken word)
    {
        if (!_classes.TryAdd(NameKeys.Key(symbol.Name), symbol)) return false;
        _elements.Entries.Enter(null, NameClass.ObjectClass, symbol.DeclaredName, new(word.Line, word.Column), symbol,
            Frontend.Common.CobolWordRule.WrittenSpelling(word, symbol.DeclaredName));
        return true;
    }

    /// <summary>Declare an interface of the group under its interface-name, written at <paramref name="word"/> (its INTERFACE-ID's),
    /// where its entry stands (the caller has refused a duplicate).</summary>
    internal void DeclareInterface(OoInterfaceSymbol symbol, IToken word)
    {
        _interfaces.Add(NameKeys.Key(symbol.Name), symbol);
        _elements.Entries.Enter(null, NameClass.Interface, symbol.DeclaredName, new(word.Line, word.Column), symbol,
            Frontend.Common.CobolWordRule.WrittenSpelling(word, symbol.DeclaredName));
    }

    /// <summary>Declare the parameter-names of a parameterized class or interface definition bound as itself (§2023:11.3.2 /
    /// §2023:11.6.2 <c>USING parameter-name-1</c>): each is an entry at its word, which a reference to the formal answers
    /// (<see cref="Lookup"/>'s third outcome).</summary>
    internal void DeclareParameterNames(IEnumerable<Core.OoParameterNameContext> formals)
    {
        foreach (var formal in formals)
            if (!_elements.Entries.IdOf(formal).IsSet)
                _elements.Entries.Enter(null, NameClass.ParameterName, formal.GetText(), new(formal.Start.Line, formal.Start.Column), formal,
                    Frontend.Common.CobolWordRule.WrittenSpelling(formal, formal.GetText()));
    }

    // ---- the external repository's identities ------------------------------------------------------------------------

    /// <summary>The class whose EXTERNALIZED name (its CLASS-ID's <c>AS literal-1</c>, or its name) is
    /// <paramref name="externalized"/>: what a REPOSITORY class-specifier's <c>AS literal-1</c> names (ISO §2023:12.3.8.4 GR2). The standard class BASE is externalized as its own name, and answers only when no definition of the group
    /// claims it; then a class already imported under that identity.</summary>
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
        return _table.Interfaces.FirstOrDefault(i => NameKeys.Key(i.ExternalizedName) == key) ?? StandardInterface(key)
            ?? _importedInterfaces.GetValueOrDefault(key);
    }

    /// <summary>⛔ THE IMPORT (DESIGN-external-repository §8.4 step 3; DESIGN-external-repository §10.1): the class whose EXTERNALIZED name is
    /// <paramref name="identity"/> — the group's own definition, else the standard class BASE, else one already imported —
    /// and otherwise the one the external repository publishes, registered here by that identity so the whole group shares
    /// one symbol per identity. Null when nothing answers; the importer has reported a finding of its own when it refused
    /// one. Each identity is asked of the importer once (a refusal is remembered), and a table with no importer answers
    /// only the first three. <paramref name="specifier"/> is the REPOSITORY entry that names it, where the importer's findings stand
    /// whichever reference asks first; null for a class only another import names.</summary>
    internal OoClassSymbol? ImportClass(string identity, Core.RepositoryEntryContext? specifier = null)
    {
        if (FindByExternalizedName(identity) is { } known) return known;
        if (_table.Importer is not { } importer || !_classImportsAsked.Add(NameKeys.Key(identity))) return null;
        if (importer.Class(identity, _table, specifier) is not { } found) return null;
        // Registered BEFORE it is completed: a method of the class that takes the class itself, or a class that takes it,
        // names this identity, which must answer with the symbol under construction rather than ask again.
        var symbol = found.Symbol;
        // Imported from the external repository: declared by no source text of this group, so its entry stands at no position.
        _elements.Entries.Enter(null, NameClass.ObjectClass, symbol.Name, default, symbol);
        _importedClasses[NameKeys.Key(symbol.ExternalizedName)] = symbol;
        _table.AddImported(symbol);
        _classes[NameKeys.Key(symbol.Name)] = symbol;
        found.Complete();
        return symbol;
    }

    /// <summary>The interface twin of <see cref="ImportClass"/> (ISO §2023:12.3.8.3 SR9; DESIGN-external-repository §10.6),
    /// registered here by identity and BEFORE it is completed (its INHERITS list and its prototypes name other interfaces, and
    /// a prototype may name its own). A standard interface (§2023:16.2) answers before the repository is asked, as BASE does.</summary>
    internal OoInterfaceSymbol? ImportInterface(string identity, Core.RepositoryEntryContext? specifier = null)
    {
        if (FindInterfaceByExternalizedName(identity) is { } known) return known;
        if (_table.Importer is not { } importer || !_interfaceImportsAsked.Add(NameKeys.Key(identity))) return null;
        if (importer.Interface(identity, _table, specifier) is not { } found) return null;
        var symbol = found.Symbol;
        _elements.Entries.Enter(null, NameClass.Interface, symbol.Name, default, symbol);
        _importedInterfaces[NameKeys.Key(symbol.ExternalizedName)] = symbol;
        _table.AddImported(symbol);
        _interfaces[NameKeys.Key(symbol.Name)] = symbol;
        found.Complete();
        return symbol;
    }

    // ---- a written name ------------------------------------------------------------------------------------------------

    /// <summary>⛔ THE ONE STATEMENT OF WHY A PARAMETERIZED NAME IS REFUSED OUTSIDE THE REPOSITORY PARAGRAPH,
    /// or null when <paramref name="name"/> names no parameterized definition. A parameterized definition is a skeleton, never a
    /// class or interface, so a reference to it can never resolve, and the message says which rule rather than "not defined":
    /// §2023:12.3.8.4 GR1 (class) and GR7 (interface), §2014:12.3.7.3 GR1 and GR7, confine the name to the REPOSITORY paragraph;
    /// at COBOL-2002, whose text gives an unexpanded name no meaning (§2002:9.3.12, §2002:9.3.13), the refusal is the
    /// determination D-PARAMETERIZED-UNEXPANDED (<c>docs/conformance/3/</c>). Every reference site asks it: the funnel
    /// (<see cref="Compiler.Oo.OoNameResolution.Resolve"/>) and the INVOKE receiver's class-name-1 reading.</summary>
    /// <param name="ruleCitation">The referencing construct's own rule, or null when the ground alone is cited.</param>
    internal string? ParameterizedGround(EditionInfo edition, string name, string nameWritten, string? ruleCitation) =>
        !_table.IsParameterized(name) ? null
        : $"'{nameWritten}' is a parameterized class or interface (its CLASS-ID / INTERFACE-ID paragraph has a USING clause), "
          + "which may be specified only in the REPOSITORY paragraph — reference an expansion of it, declared with the EXPANDS "
          + $"phrase ({(ruleCitation is null ? "" : ruleCitation + "; ")}"
          + EditionInfo.Designated(edition.CiteFrom2002("§2002:9.3.12; §2002:9.3.13; determination D-PARAMETERIZED-UNEXPANDED", "§2023:12.3.8.4 GR1/GR7",
              "§2014:12.3.7.3 GR1/GR7"))
          + ")";

    /// <summary>WHY a written <paramref name="name"/> that <see cref="Lookup"/> did not resolve and that names no parameterized
    /// definition (<see cref="ParameterizedGround"/>) is refused (§2023:8.4.6.4): the standard class not declared in the REPOSITORY
    /// paragraph, a definition of the group not declared there, or no definition. The one reporter,
    /// <see cref="Compiler.Oo.OoNameResolution.Resolve"/>, words each with its caller's site, code and rule; the table reports
    /// nothing (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10) step 7).</summary>
    /// <summary>The interface of the compilation group named <paramref name="name"/>, whatever source element asks: the recovery of
    /// a refused INHERITS or IMPLEMENTS operand that names an interface the group defines but the element's REPOSITORY does not
    /// declare (<see cref="OoNameUnresolved.DefinedNotDeclared"/>). The refusal was reported; the definition takes the interface the
    /// programmer wrote, so no conformance rule refuses the same mistake again at each use of the class (kb/Work PB7362).</summary>
    internal OoInterfaceSymbol? DefinedInterface(string name) => InterfaceKeyed(name);

    internal OoNameUnresolved WhyUnresolved(string name, OoNameWant want)
    {
        var cls = want is OoNameWant.Class or OoNameWant.Either ? ClassKeyed(name) : null;
        if (cls is { Origin: OoSymbolOrigin.Standard }) return OoNameUnresolved.StandardClassNotDeclared;
        bool wantsInterface = want is OoNameWant.Interface or OoNameWant.Either;
        if (cls is not null || wantsInterface && InterfaceKeyed(name) is not null) return OoNameUnresolved.DefinedNotDeclared;
        return wantsInterface && StandardInterface(NameKeys.Key(name)) is not null
            ? OoNameUnresolved.StandardInterfaceNotDeclared : OoNameUnresolved.NotDefined;
    }

    /// <summary>The NON-DIAGNOSING half of <see cref="Compiler.Oo.OoNameResolution.Resolve"/>, for the sites that PARTITION on "is this word a class-name
    /// here?" — the PROCEDURE DIVISION / METHOD-ID RAISING word that may instead be an exception-name (§2023:14.2.2 SR7 vs SR8 and
    /// SR9), and INVOKE's receiver, which may instead be an identifier. The partition uses the SAME scoped set: a class the
    /// source element cannot reference is not a class-name in that position. A name of several words names nothing.
    /// <para>A name that resolves is a USE of the word as that type in the referring source element, which that element's
    /// §2023:8.3.2.2 census records (<see cref="SourceElementScopes.RecordReferenceUse"/>): the one thing this half
    /// reports, and only for a word the element has made two types. A parameter-name is recorded as the type its own
    /// definition's REPOSITORY specifier declares it (§2023:11.3.3 SR8 / §2023:11.6.3 SR4 require that specifier), so the
    /// definition's own references to its formal agree with its declaration of it. The census records the word as written,
    /// as the declaration funnel does, so a conflict is worded in the programmer's spelling.</para>
    /// <para>This is the compilation group tier's RECORDING POINT, the twin of <see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/> (docs/rearchitecture/DESIGN-listing.md section 6.7.1): only the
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
                    ? UserWordKind.ObjectClassName : UserWordKind.InterfaceName);
            // The answer carries the entry its declaration made (section 6.7.1, "Step 6b, the entry ids").
            found = found with
            {
                Entry = _elements.Entries.IdOf(found.Class ?? (object?)found.Interface
                    ?? _elements.RepositoryScopeFor(site).FormalDeclaration(key.Word)
                    ?? throw new InvalidOperationException($"the formal '{key.Word}' has no declaration")),
            };
            if (!found.Entry.IsSet)
                throw new InvalidOperationException($"ObjectClassNames.Lookup answered '{key.Word}', whose declaration entered no "
                    + "entry: every declaring path enters its name (DESIGN-listing.md section 6.7.1, \"Step 6b, the entry ids\")");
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
        // declares (§2023:11.3.3 SR8 / §2023:11.6.3 SR4 make that declaration mandatory). Asked FIRST: inside the definition
        // the word names the formal even when some class of the group is spelled the same, since every expansion replaces it
        // (§2023:12.3.8.4 GR5 / GR8).
        if (scope.IsFormal(name)
            && (want is OoNameWant.Class or OoNameWant.Either && scope.DeclaresClass(name)
                || want is OoNameWant.Interface or OoNameWant.Either && scope.DeclaresInterface(name)))
            return new OoNameResult(null, null, IsFormal: true);
        if (want is OoNameWant.Class or OoNameWant.Either && scope.ClassTarget(name, out var clsExt)
            && ClassSpecified(key, clsExt, scope.SpecifierEntry(name, interfaceSpecifier: false)) is { } cls)
            return new OoNameResult(cls, null);
        if (want is OoNameWant.Interface or OoNameWant.Either && scope.InterfaceTarget(name, out var ifcExt)
            && InterfaceSpecified(key, ifcExt, scope.SpecifierEntry(name, interfaceSpecifier: true)) is { } ifc)
            return new OoNameResult(null, ifc);
        return default;
    }

    /// <summary>⛔ THE ONE WORD-TO-SYMBOL RULE OF A REPOSITORY SPECIFIER: the class a class-specifier declaring
    /// <paramref name="word"/> names (<see cref="InterfaceSpecified"/> is its interface twin, the same rule over the interfaces), by
    /// determination D-R3 (<see cref="RepositoryNameRule"/>): the class whose EXTERNALIZED name is <paramref name="externalized"/>, its
    /// AS phrase's literal-1 or literal-2, or the word when it writes none (§2023:12.3.8.4 GR2, GR6) — the group's, the standard class
    /// BASE, or the external repository's (<see cref="ImportClass"/>, <see cref="ImportInterface"/>; the group's definition wins a tie
    /// with the repository, DESIGN-external-repository §8.4) — and, when none has it and no literal is written, the class whose
    /// definition declares the word (<see cref="ClassOfWord"/>). A <paramref name="specifier"/> of null is the containing definition's
    /// own name, whose own specifier "is ignored" (§2023:12.3.8.3 SR5, SR8): it is that definition's, whatever else is externalized so.
    /// Null when nothing answers. Every asker asks this, and keeps only its own question: <see cref="Find"/> (a reference) and
    /// <see cref="ResolveSpecifier"/> (the specifier itself), which the §2023:12.3.8.3 SR6 and SR9 screens, the SR16 property check
    /// and the expansion placement ask.</summary>
    private OoClassSymbol? ClassSpecified(CobolName word, string? externalized, Core.RepositoryEntryContext? specifier) =>
        specifier is null ? ClassKeyed(word.Word)
        : RepositoryNameRule.Answer(externalized is not null, () => ImportClass(externalized ?? word.Word, specifier), () => ClassOfWord(word, specifier));

    /// <summary>The interface twin of <see cref="ClassSpecified"/>, over the group's interfaces, the standard class BASE's (§2023:16.2)
    /// and the external repository's.</summary>
    private OoInterfaceSymbol? InterfaceSpecified(CobolName word, string? externalized, Core.RepositoryEntryContext? specifier) =>
        specifier is null ? InterfaceKeyed(word.Word)
        : RepositoryNameRule.Answer(externalized is not null, () => ImportInterface(externalized ?? word.Word, specifier), () => InterfaceOfWord(word, specifier));

    /// <summary>D-R3 step 2 for a class: the group's class whose CLASS-ID declares <paramref name="word"/>, else the one of the external
    /// repository, imported under its own externalized name.</summary>
    private OoClassSymbol? ClassOfWord(CobolName word, Core.RepositoryEntryContext specifier) =>
        ClassKeyed(word.Word)
        ?? (_table.Importer?.IdentityOfWord(RepositoryFamily.Class, word.Word, specifier) is { } identity ? ImportClass(identity, specifier) : null);

    /// <summary>The interface twin of <see cref="ClassOfWord"/>.</summary>
    private OoInterfaceSymbol? InterfaceOfWord(CobolName word, Core.RepositoryEntryContext specifier) =>
        InterfaceKeyed(word.Word)
        ?? (_table.Importer?.IdentityOfWord(RepositoryFamily.Interface, word.Word, specifier) is { } identity ? ImportInterface(identity, specifier) : null);

    /// <summary>D-R3 step 3 for the class-specifier or interface-specifier <paramref name="entry"/>: when the class or interface it names has
    /// the externalized name the specifier states, a DIFFERENT one whose definition declares the specifier's word, in the group or in
    /// the external repository, as a diagnostic names it and with its externalized name; null when there is none.</summary>
    internal (string Selected, string Other, string OtherExternalized)? ShadowedBy(Core.RepositoryEntryContext entry)
    {
        bool isInterface = entry.INTERFACE() is not null;
        string word = (isInterface ? (ParserRuleContext)entry.interfaceName() : entry.className()).GetText();
        var scope = _elements.RepositoryScopeFor(entry);
        if (scope.SpecifierEntry(word, isInterface) is not { } specifier) return null;   // the containing definition's own name
        string? externalized;
        if (isInterface) scope.InterfaceTarget(word, out externalized); else scope.ClassTarget(word, out externalized);
        var (cls, ifc) = ResolveSpecifier(entry);
        if ((cls?.ExternalizedName ?? ifc?.ExternalizedName) is not { } selected || !Runtime.ExternalizedNames.Same(selected, externalized ?? word)) return null;
        var (display, own) = isInterface
            ? InterfaceKeyed(word) is { } ownInterface ? (ownInterface.DisplayName, ownInterface.ExternalizedName) : default((string?, string?))
            : ClassKeyed(word) is { } ownClass ? (ownClass.DisplayName, ownClass.ExternalizedName) : default;
        if (own is not null && !Runtime.ExternalizedNames.Same(own, selected))
            return (selected, GroupUnitOrigin.DescribeGroupUnit(isInterface ? "the interface" : "the class", display!, own), own);
        return _table.Importer?.ShadowOfWord(isInterface ? RepositoryFamily.Interface : RepositoryFamily.Class, word, selected) is { } shadow
            ? (selected, shadow.Description, shadow.Identity) : null;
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
    /// scope — what <see cref="ClassSpecified"/> answers for it — without recording a use of the word (the NON-diagnosing, census-free half of
    /// <see cref="Lookup"/>). Neither when nothing answers or the word is a formal parameter-name of the definition it lies
    /// in.</summary>
    internal (OoClassSymbol? Class, OoInterfaceSymbol? Interface) ResolveSpecifier(Core.RepositoryEntryContext entry)
    {
        var scope = _elements.RepositoryScopeFor(entry);
        if (entry.className() is { } cn)
        {
            string word = cn.GetText();
            if (scope.IsFormal(word) || !scope.ClassTarget(word, out var ext)) return default;
            return (ClassSpecified(NameKeys.Key(word), ext, scope.SpecifierEntry(word, interfaceSpecifier: false)), null);
        }
        if (entry.interfaceName() is { } inm)
        {
            string word = inm.GetText();
            if (scope.IsFormal(word) || !scope.InterfaceTarget(word, out var ext)) return default;
            return (null, InterfaceSpecified(NameKeys.Key(word), ext, scope.SpecifierEntry(word, interfaceSpecifier: true)));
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

    /// <summary>A class of the group by its table key, or the standard class BASE (ISO §2023:16.1), whose information the
    /// implementation's external repository always holds (§2023:12.3.8.3 SR6). A class DEFINED in the group wins.</summary>
    private OoClassSymbol? ClassKeyed(string name)
    {
        var key = NameKeys.Key(name);
        return _classes.GetValueOrDefault(key) ?? (key == NameKeys.Key(OoStandardClasses.BaseName) ? StandardBase : null);
    }

    /// <summary>An interface of the group by its table key.</summary>
    private OoInterfaceSymbol? InterfaceKeyed(string name) => _interfaces.GetValueOrDefault(NameKeys.Key(name));

    // ---- the questions that answer no symbol ---------------------------------------------------------------------------

    /// <summary>Record <paramref name="proto"/> as the prototype <paramref name="iface"/> PRESENTS for a method-name it inherits
    /// from several interfaces: §2023:11.6.3 SR5 requires "this interface conforms to all inherited interfaces", so one
    /// inherited prototype shall conform to every other; <c>OoClassTable.ResolveInheritedPrototypes</c>, its one caller, finds it.
    /// <see cref="OoInterfaceSymbol.PresentedInherited"/>, which the emitter reads, is the interface's chosen set.</summary>
    internal void ChooseInheritedPrototype(OoInterfaceSymbol iface, OoMethodSymbol proto)
    {
        if (!_conformingChoice.TryGetValue(iface, out var chosen)) _conformingChoice[iface] = chosen = [];
        chosen[NameKeys.Key(proto.Name)] = proto;
        iface.Present([.. chosen.Values]);
    }

    /// <summary>The interface's FULL method surface: own prototypes + the INHERITS closure (§2023:9.3.8.2.2), ONE prototype per
    /// method-name. An inherited name cannot also be an own prototype (§2023:11.7.3 SR4b, refused at Build), and a name
    /// inherited from several interfaces presents the prototype every other one conforms to (<see cref="ChooseInheritedPrototype"/>;
    /// §2023:11.6.3 SR5) — before that pass, the nearest (<see cref="OoInterfaceSymbol.InheritedClosure"/>'s order).</summary>
    internal IReadOnlyList<OoMethodSymbol> AllPrototypes(OoInterfaceSymbol iface)
    {
        var surface = new List<OoMethodSymbol>();
        var choice = _conformingChoice.GetValueOrDefault(iface);
        var seen = new HashSet<CobolName>();
        foreach (var i in iface.InheritedClosure(includeSelf: true))
            foreach (var m in i.Prototypes)
                if (NameKeys.Key(m.Name) is var name && seen.Add(name))
                    surface.Add(choice?.GetValueOrDefault(name) ?? m);
        return surface;
    }

    /// <summary>The accessor kind (<c>'G'</c> get, <c>'S'</c> set) of the first of <paramref name="methods"/> that is a property
    /// accessor of the property <paramref name="property"/> (the name the declared classes know it by: a PROPERTY specifier's
    /// literal-4, or its property-name-1, §2023:12.3.8.3 SR16); <c>'\0'</c> when none is. The search over a roster is the table's,
    /// so no caller applies a name equality to each method.</summary>
    internal static char AccessorAmong(IEnumerable<OoMethodSymbol> methods, string property)
    {
        var key = NameKeys.Key(property);
        foreach (var m in methods)
            if (m.Accessor != '\0' && m.PropertyName is { } own && NameKeys.Key(own) == key) return m.Accessor;
        return '\0';
    }

    /// <summary>Does the RETURNING reference graph lead from the class or interface named <paramref name="start"/> to the one
    /// named <paramref name="target"/> (the start itself counting — a DIRECT reference)? ISO §2023:9.3.8.2.3's closing sentence:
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

    /// <summary>The class or interface a method's RETURNING item references — the name an object reference described with an
    /// object-class-name, an interface-name or ACTIVE-CLASS (whose descriptor names the containing class) carries; null for a
    /// universal reference or a returning item that is not an object reference.</summary>
    internal static string? ReturningReference(OoMethodSymbol m) =>
        m.Binding?.Returning?.Pic is { Category: PicCategory.ObjectReference, ObjectRef: { Kind: not ObjectRefKind.Universal, Name: { } n } }
            ? n : null;

    /// <summary>For each written word of <paramref name="words"/> (an INHERITS clause's operands), whether an EARLIER word of the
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

    /// <summary>Is <paramref name="written"/> the parameter-name a parameterized class definition bound as itself names in its
    /// INHERITS clause (<see cref="OoClassSymbol.FormalBaseName"/>; §2023:8.4.3.8.3 SR4 over a formal superclass)?</summary>
    internal static bool NamesFormalBase(ParserRuleContext written, OoClassSymbol cls) =>
        cls.FormalBaseName is { } formal && NameKeys.Key(written.GetText()) == NameKeys.Key(formal);
}
