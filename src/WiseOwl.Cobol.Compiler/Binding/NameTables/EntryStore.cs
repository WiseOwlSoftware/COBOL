// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// An ENTRY of the symbol table: an opaque number, never an entry or a symbol,
/// made when the binder declares the name (<see cref="EntryStore.Enter"/>) and handed back with every identification of it
/// (<see cref="IdentifiedName{T}.Id"/>), so an occurrence joins its entry by id for every class. 1-based within the
/// compilation group; <c>default</c> is no entry.
/// </summary>
internal readonly record struct SymbolId(int Value)
{
    /// <summary>Whether this is an entry (the default is none).</summary>
    public bool IsSet => Value > 0;
}

/// <summary>A candidate set an identification may answer instead of one symbol (a report-section name that reaches several entries,
/// a CAPACITY register several tables name, a procedure-name several procedures carry): the entry of each candidate, in the order of
/// its candidates. An occurrence is recorded for the listing when the set references one entry
/// (<see cref="ElementEntries.ReferencedEntry"/>).</summary>
internal interface ICandidateEntries
{
    /// <summary>Each candidate's entry, in the order of the candidates.</summary>
    IReadOnlyList<SymbolId> Ids { get; }
}

/// <summary>An occurrence of the symbol table: an opaque number, 1-based in the
/// compilation group, made when an identification funnel records a reference the program wrote; <c>default</c> is none.</summary>
internal readonly record struct OccurrenceId(int Value)
{
    /// <summary>Whether this is an occurrence (the default is none).</summary>
    public bool IsSet => Value > 0;
}

/// <summary>
/// The entries of one compilation group: every
/// name the group's source elements declare, entered once where the binder declares it, in the order declared, with its class,
/// its name as written, where it stands and the symbol the binder made for it. One per group: the elements' tables and the
/// compilation group's tier (<see cref="ObjectClassNames"/>) enter into the same one (<see cref="SourceElementScopes.Entries"/>), so
/// an entry's id is unique in the group and a contained element that identifies its container's GLOBAL name answers the
/// container's entry.
/// <para>The id stands beside the symbol in one place for every class: an identity index from the symbol the declaration made (a
/// <c>FileModel</c>, a <c>ReportModel</c>, a <c>DataItem</c>, an <c>IndexDeclaration</c>, an <c>OoClassSymbol</c>, ...) to its
/// entry. A name an element inherits holds its container's symbol, so it answers the container's entry with nothing copied; and a
/// class whose answer is no object of its own declaration (a paragraph's pc, a configuration-section value, an implementor-name
/// row a mnemonic-name shares) enters a declaration object of its own (<see cref="NameDeclaration{T}"/>) that its table keeps.</para>
/// <para>Every compilation makes them (the table is the binder's one store of names); the finished snapshot reads them
/// (<c>SymbolTableFinish.Of</c>) only when a listing asks for the symbol table.</para>
/// </summary>
internal sealed class EntryStore
{
    private readonly List<NameEntry> _entries = [];
    private readonly Dictionary<object, SymbolId> _bySymbol = new(ReferenceEqualityComparer.Instance);

    /// <summary>Enter the declaration of <paramref name="name"/> of class <paramref name="class"/> at <paramref name="at"/>, whose
    /// symbol is <paramref name="symbol"/>, made by <paramref name="element"/>'s table (null for the compilation group's tier).
    /// A symbol is entered once: a second declaration of one symbol is an internal error. <paramref name="written"/> is the spelling the
    /// declaring token wrote (<see cref="NameEntry.Written"/>), given where the lexer's edition spelling in <paramref name="name"/>
    /// differs from it; none means the two are one.</summary>
    internal SymbolId Enter(SymbolTable? element, NameClass @class, string name, SymbolPosition at, object symbol, string? written = null)
    {
        var id = new SymbolId(_entries.Count + 1);
        if (!_bySymbol.TryAdd(symbol, id))
            throw new InvalidOperationException($"the symbol table entered '{name}' ({@class}) twice");
        _entries.Add(new NameEntry(element, @class, name, at, symbol, written ?? name));
        return id;
    }

    // The external programs a CALL or CANCEL literal named, one entry per externalized name (the Annex C fold, §2023:8.3.2.2 2)).
    private readonly Dictionary<ExternalizedProgramName, SymbolId> _external = [];

    /// <summary>The entry of the program <paramref name="name"/>, which no source element of the group defines (a program compiled
    /// elsewhere that a literal names), made by <paramref name="element"/>'s table where its first literal is bound; it is declared
    /// nowhere, so it stands at no position.</summary>
    internal SymbolId ExternalProgram(SymbolTable element, ExternalizedProgramName name)
    {
        if (_external.TryGetValue(name, out var known)) return known;
        var id = Enter(element, NameClass.ExternalProgram, name.ToString(), default, new object());
        _external.Add(name, id);
        return id;
    }

    // The registers the program's references named, one entry per register of each file or report description entry.
    private readonly Dictionary<(SymbolId Owner, SpecialRegister Register), SymbolId> _registers = [];

    /// <summary>The entry of the <paramref name="register"/> that the description of <paramref name="owner"/> (a file with a LINAGE clause,
    /// §2023:13.18.34.4 GR7, or a report, §2023:8.4.3.15) describes implicitly at <paramref name="at"/>, made where its first reference
    /// is identified: it is the owner's element's, whichever element refers to it.</summary>
    internal SymbolId Register(SymbolId owner, SpecialRegister register, SymbolPosition at)
    {
        if (!owner.IsSet) return default;
        if (_registers.TryGetValue((owner, register), out var known)) return known;
        string name = register switch
        {
            SpecialRegister.LinageCounter => "LINAGE-COUNTER",
            SpecialRegister.LineCounter => "LINE-COUNTER",
            SpecialRegister.PageCounter => "PAGE-COUNTER",
            _ => throw new ArgumentOutOfRangeException(nameof(register), register, "no register"),
        };
        var id = Enter(this[owner].Element, NameClass.SpecialRegister, name, at, new object());
        _registers.Add((owner, register), id);
        return id;
    }

    private SymbolId _exceptionObject;

    /// <summary>The entry of the predefined object reference EXCEPTION-OBJECT (§2023:8.4.3.6), made where its first reference is
    /// identified: the run unit has one, no source element describes it, and it stands at no position.</summary>
    internal SymbolId ExceptionObject =>
        _exceptionObject.IsSet ? _exceptionObject : _exceptionObject = Enter(null, NameClass.PredefinedObject, "EXCEPTION-OBJECT", default, new object());

    /// <summary>The entry the declaration of <paramref name="symbol"/> made, or none.</summary>
    internal SymbolId IdOf(object symbol) => _bySymbol.GetValueOrDefault(symbol);

    /// <summary>Make <paramref name="answer"/>, an object the binder made later for a name already entered (a constant entry's
    /// bound value, a program prototype a specifier resolved to), answer the entry <paramref name="id"/>.</summary>
    internal void Answer(object answer, SymbolId id)
    {
        if (!id.IsSet) throw new InvalidOperationException("an answer joins an entry that exists");
        _bySymbol.TryAdd(answer, id);
    }

    /// <summary>The entry <paramref name="id"/>.</summary>
    internal NameEntry this[SymbolId id] => _entries[id.Value - 1];

    /// <summary>The number of entries.</summary>
    internal int Count => _entries.Count;

    /// <summary>The entries <paramref name="element"/>'s table made (null: the compilation group tier's), in the order entered.</summary>
    internal IEnumerable<(SymbolId Id, NameEntry Entry)> MadeBy(SymbolTable? element)
    {
        for (int i = 0; i < _entries.Count; i++)
            if (ReferenceEquals(_entries[i].Element, element))
                yield return (new SymbolId(i + 1), _entries[i]);
    }

    /// <summary>One recorded occurrence, mutable only while its statement is classified (<see cref="Classify"/>).</summary>
    private sealed class Occurrence(SymbolId entry, SymbolPosition at, int length)
    {
        public SymbolId Entry { get; } = entry;
        public SymbolPosition At { get; } = at;
        public int Length { get; } = length;
        public SymbolUse Use { get; set; } = SymbolUse.Read;
        public SymbolPosition Statement { get; set; }
        public string? Verb { get; set; }
        public bool Classified { get; set; }
    }

    // The one store of references: null unless the listing asked for the cross-reference, so a compilation without one
    // allocates nothing here.
    private List<Occurrence>? _occurrences;
    private Dictionary<SymbolPosition, OccurrenceId>? _byPosition;
    private Dictionary<object, OccurrenceId>? _linked;     // by the instance of the site the bound tree holds: a place, or an index-name receiver
    private List<object>? _linkOrder;   // the linked sites in the order linked: a statement's are those since its mark

    /// <summary>The end of the order places are linked in: a statement holds it as its mark, and the pairing check reads the sites
    /// linked since it (<see cref="VerifyPairing"/>).</summary>
    internal int LinkMark => _linkOrder?.Count ?? 0;

    /// <summary>Whether the statement funnel also checks that every store position pairs with an occurrence
    /// (<see cref="VerifyPairing"/>); only the completeness oracle asks (<c>EditionContext.VerifiesStorePairing</c>).</summary>
    internal bool VerifiesPairing { get; private set; }

    /// <summary>Whether the group's identifications record occurrences (<c>EditionContext.RecordsReferences</c>).</summary>
    internal bool RecordsReferences => _occurrences is not null;

    /// <summary>Record occurrences from now on: the bind sets it once, before any element binds, when the listing reads the
    /// cross-reference.</summary>
    internal void RecordReferences(bool verifyPairing = false)
    {
        VerifiesPairing = verifyPairing;
        _occurrences ??= [];
        _byPosition ??= [];
        _linked ??= new(ReferenceEqualityComparer.Instance);
        _linkOrder ??= [];
    }

    /// <summary>The global append order's current end: a statement holds it as its mark and classifies exactly the occurrences
    /// appended since (<see cref="Classify"/>).</summary>
    internal int OccurrenceMark => _occurrences?.Count ?? 0;

    /// <summary>Record that the program wrote a reference to <paramref name="entry"/> at <paramref name="at"/>, of
    /// <paramref name="length"/> characters. One occurrence per written reference, keyed by where it is written: a site that
    /// identifies one written word twice (a probe and its resolution both committing, a funnel asked twice for a re-asked formal)
    /// records it once, so the occurrence of a position is the first identification's. Nothing is recorded when the
    /// group does not record references, for a name of no entry, or at no position.</summary>
    internal OccurrenceId Record(SymbolId entry, SymbolPosition at, int length)
    {
        if (_occurrences is null || !entry.IsSet || !at.IsSet) return default;
        if (_byPosition!.TryGetValue(at, out var known)) return known;
        _occurrences.Add(new Occurrence(entry, at, length));
        var id = new OccurrenceId(_occurrences.Count);
        _byPosition.Add(at, id);
        return id;
    }

    /// <summary>Say how the reference written at <paramref name="at"/> uses its name where no store position of its statement does: a
    /// screen-name, which names no data item, and the operand of a clause whose item the statements of its file or screen store into.
    /// The statement's classification keeps it (<see cref="Classify"/>).</summary>
    internal void Use(SymbolPosition at, SymbolUse use)
    {
        if (OccurrenceAt(at) is { IsSet: true } id) _occurrences![id.Value - 1].Use = use;
    }

    /// <summary>The occurrence recorded at <paramref name="at"/>, or none.</summary>
    internal OccurrenceId OccurrenceAt(SymbolPosition at) =>
        _byPosition is not null && _byPosition.TryGetValue(at, out var id) ? id : default;

    /// <summary>Link the place instance a builder made for a written reference to its occurrence, so the statement
    /// funnel finds the occurrence of each store position by walking from the stored place inward to the first linked
    /// instance. A place already linked (a builder may hand back a shared instance) is copied first: a new reference, equal by
    /// value, so value comparisons of places elsewhere are unchanged.</summary>
    internal T Link<T>(T place, OccurrenceId occurrence) where T : Place
    {
        if (_linked is null || !occurrence.IsSet) return place;
        if (_linked.ContainsKey(place)) place = place with { };
        _linked[place] = occurrence;
        _linkOrder!.Add(place);
        return place;
    }

    /// <summary>The link of a rebuilt place (an identified place, <c>OperandIdentification</c>): <paramref name="to"/>, made from <paramref name="from"/> with its run-time address
    /// fragments identified, stands for the same written reference, so it takes the occurrence <paramref name="from"/> was linked to (walking inward as
    /// <see cref="LinkedOccurrence"/> does) and the statement funnel classifies it by the store position it stands at. A place linked to nothing stays unlinked.</summary>
    internal T Relink<T>(Place from, T to) where T : Place
    {
        if (_linked is null || ReferenceEquals(from, to) || LinkedOccurrence(from) is not { IsSet: true } occurrence) return to;
        _linked[to] = occurrence;
        _linkOrder!.Add(to);
        return to;
    }

    /// <summary>Link the index-name receiver node a binder made for a written index-name (an index-name's cell is held by its field
    /// name, no place stands for it) to its occurrence, as <see cref="Link{T}"/> links a place. The node is
    /// made for the one reference, so it is never already linked.</summary>
    internal SetIndexTarget Link(SetIndexTarget target, OccurrenceId occurrence)
    {
        if (_linked is null || !occurrence.IsSet) return target;
        _linked[target] = occurrence;
        _linkOrder!.Add(target);
        return target;
    }

    /// <summary>The occurrence of the reference <paramref name="site"/> was built for: the first site linked to an occurrence, walking
    /// inward from <paramref name="site"/> through the places it decorates.</summary>
    internal OccurrenceId LinkedOccurrence(object? site)
    {
        if (_linked is null) return default;
        for (var p = site; p is not null; p = (p as PlaceDecorator)?.Inner)
            if (_linked.TryGetValue(p, out var id)) return id;
        return default;
    }

    /// <summary>Whether the statement that took <paramref name="mark"/> has an occurrence to classify: one appended since that no
    /// nested statement classified.</summary>
    internal bool AnyToClassify(int mark)
    {
        if (_occurrences is null) return false;
        for (int i = mark; i < _occurrences.Count; i++)
            if (!_occurrences[i].Classified) return true;
        return false;
    }

    /// <summary>Whether <paramref name="site"/> (a place or an index-name receiver) stands for an occurrence still to classify: its linked occurrence was appended since
    /// <paramref name="mark"/> and no nested statement classified it.</summary>
    internal bool Awaits(object site, int mark) =>
        LinkedOccurrence(site) is { IsSet: true } id && id.Value > mark && !_occurrences![id.Value - 1].Classified;

    /// <summary>
    /// The statement funnel's classification: every occurrence appended since
    /// <paramref name="mark"/> and not yet classified (a nested statement classified its own first) is
    /// <paramref name="statement"/>'s, written in it with its <paramref name="verb"/>; an occurrence whose linked place stands at
    /// one of <paramref name="storePositions"/> takes that position's kind (<c>Write</c> and <c>WriteInPart</c> written,
    /// <c>ReadWrite</c> modified), and every other keeps the use it was recorded with (<see cref="Use"/>), read unless said.
    /// </summary>
    internal void Classify(int mark, WiseOwl.Cobol.Editions.DiagnosticCursor statement, string verb,
        IEnumerable<(object Site, StoreKind Kind)> storePositions)
    {
        if (_occurrences is null) return;
        foreach (var (site, kind) in storePositions)
            if (LinkedOccurrence(site) is { IsSet: true } id && id.Value > mark && _occurrences[id.Value - 1] is { Classified: false } o)
                o.Use = kind switch
                {
                    StoreKind.Write or StoreKind.WriteInPart => SymbolUse.Written,
                    StoreKind.ReadWrite => SymbolUse.Modified,
                    _ => o.Use,
                };
        for (int i = mark; i < _occurrences.Count; i++)
            if (_occurrences[i] is { Classified: false } o)
            {
                o.Statement = NameKeys.PositionOf(statement);
                o.Verb = verb;
                o.Classified = true;
            }
    }

    /// <summary>The pairing test's check (only when <see cref="VerifiesPairing"/>): each store position of <paramref name="bound"/>
    /// (<see cref="BoundStores.StorePositionsOf"/>, over the places the statement's own operands hold and the sites linked since
    /// <paramref name="linkMark"/>, the places and index-name receivers its references were built as) must pair with an occurrence of
    /// the statement (<see cref="Awaits"/>); one that does not is a written operand whose place a binder rebuilt by value or built with
    /// no link, kept in <see cref="UnpairedStorePositions"/>. Asked before the statement classifies.</summary>
    internal void VerifyPairing(int mark, int linkMark, WiseOwl.Cobol.Editions.DiagnosticCursor statement, string verb, BoundStatement bound)
    {
        foreach (var (site, _) in BoundStores.StorePositionsOf(bound, _linkOrder?.Skip(linkMark)))
            if (!Awaits(site, mark))
                _unpaired.Add((NameKeys.PositionOf(statement), verb, site switch
                {
                    Place place => place.NamedItem?.CobolName ?? place.GetType().Name,
                    SetIndexTarget index => index.Index?.DisplayName ?? "an index-name that identifies no declaration",
                    _ => site.GetType().Name,
                }));
    }

    private readonly List<(SymbolPosition Statement, string Verb, string Operand)> _unpaired = [];

    /// <summary>Each store position a classified statement's written operands occupy that pairs with no occurrence of the statement
    /// (the pairing test): the statement's position and verb and the operand's name. Empty when every
    /// store position's place is linked to its reference's occurrence; filled only when <see cref="VerifiesPairing"/>.</summary>
    internal IReadOnlyList<(SymbolPosition Statement, string Verb, string Operand)> UnpairedStorePositions => _unpaired;

    /// <summary>Every occurrence, in the order recorded, with its entry: the completeness oracle's view (the
    /// <c>ReferenceOccurrenceDriftTests</c> unit test) and the finish's.</summary>
    internal IEnumerable<(SymbolId Entry, SymbolOccurrence Occurrence)> Occurrences()
    {
        foreach (var o in _occurrences ?? [])
            yield return (o.Entry, new SymbolOccurrence(o.At, o.Length, o.Use, o.Statement, o.Verb));
    }
}

/// <summary>One entry: the table that made it (null for the group tier), its class, its name (the spelling the one comparer reads: the
/// lexer's edition spelling, <c>CobolNames.EditionSpelling</c>), where it stands (the position the listing places it at; line 0 for a
/// name the standard declares implicitly), the declaration's symbol, whose attributes the finish reads once the bind is finished,
/// and the name as the declaring token wrote it, which a listing prints (<paramref name="Written"/>; the name itself
/// for every word the edition spells as written).</summary>
internal readonly record struct NameEntry(SymbolTable? Element, NameClass Class, string Name, SymbolPosition At, object Symbol, string Written);

/// <summary>The declaration object of a name whose answer is no object of its own (a configuration-section value, a mnemonic's
/// implementor-name row, a paragraph's pc): the class table keeps it, and its identity is the entry's.</summary>
internal sealed class NameDeclaration<T>(T value)
{
    public T Value { get; } = value;
}
