// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>Where one data description entry stands, a place in the source and never a symbol: the section run it belongs to (the
/// same entry list the section's walk binds), its index there, and the section. It carries no symbol.</summary>
internal readonly record struct DataEntryPlace(IReadOnlyList<Core.DataDescriptionEntryContext> Run, int Index, EntrySection Section)
{
    /// <summary>The entry itself.</summary>
    public Core.DataDescriptionEntryContext Entry => Run[Index];
}

/// <summary>The data-names of ONE source element (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10) step 12): its
/// own and the containers' GLOBAL ones (a multimap), each method's in its <see cref="MethodTier"/>, the screen-names of the refused
/// SCREEN SECTION and the data description entries by name, with the tiered lookup (<see cref="TryResolve"/>, the lapsed type
/// members added) and the §2023:8.4.6.2.1 GR3 nearest-declaring narrowing (<see cref="NearestDeclaring{T}"/>). The element's table
/// composes it (<see cref="SymbolTable.DataNames"/>); its typed funnels (<see cref="SymbolTable.IdentifyDataName(WrittenQualifiedName, bool)"/>
/// and its siblings) ask it, and it enters each entry through the element's <see cref="ElementEntries"/>.</summary>
internal sealed class DataNames(ElementEntries entries, MethodTiers tiers, ForestSlice forest, TypeNames types)
{
    /// <summary>
    /// Every named data item of this source element and every GLOBAL one a container offered, keyed by data-name → the items
    /// of that name (docs/rearchitecture/DESIGN-listing.md section 6.7.1; kb/Work PB5932, the closing slice of step 6b). COBOL
    /// permits duplicate data-names told apart only by qualification (§2023:8.4.2.2.1), so this is a MULTIMAP: a single-valued
    /// table would silently drop all but the last (DESIGN §3.5). The element's own entries first, in declaration order, then the
    /// containers' items, nearest container first: the insert keeps that order (<see cref="InsertNearestFirst{T}"/>), since the
    /// containers' are here before the element's own bind (<see cref="InheritGlobalItem"/>). A METHOD's own data-names are its <see cref="MethodTier"/>'.
    /// </summary>
    private readonly Dictionary<CobolName, List<DataItem>> _dataNames = [];

    /// <summary>The screen-names the SCREEN SECTION declares, also at an edition whose gate refuses the section
    /// (screen-section-2002). Two questions need them: a reference to such a name is no §2023:8.4.2.1 UNDEFINED name
    /// (kb/Work R32), and <c>ACCEPT screen-name-1</c> / <c>DISPLAY screen-name-1</c> are told from their token-identical device
    /// formats only by the operand's declaration (<see cref="DeclaresScreenName"/>).</summary>
    private readonly HashSet<CobolName> _screenNames = [];

    /// <summary>The data-name table of the source element <paramref name="method"/> names: the method's own, else this element's.</summary>
    private Dictionary<CobolName, List<DataItem>> DataNamesOf(OoMethodDataScope? method) =>
        method is null ? _dataNames : tiers.Of(method).DataNames;

    /// <summary>Index a named data item in the data-name table of the source element that owns its record:
    /// <paramref name="method"/>'s own when its record is a method's (§2023:11.7.4 GR5), else this element's.
    /// The one insert of a bound entry and of a TYPE copy alike.</summary>
    internal void DeclareDataName(DataItem item, string name, OoMethodDataScope? method)
    {
        var table = DataNamesOf(method);
        var key = NameKeys.Key(name);
        if (!table.TryGetValue(key, out var list)) table[key] = list = [];
        InsertNearestFirst(list, item, static i => i);
    }

    /// <summary>Adds <paramref name="added"/> after the last of <paramref name="list"/> that its own source element or a nearer one
    /// declares, whatever the order of the calls (<paramref name="declarationOf"/> gives the item that places a candidate).</summary>
    internal void InsertNearestFirst<T>(List<T> list, T added, Func<T, DataItem> declarationOf)
    {
        int at = list.Count;
        if (forest.InheritsGlobalData)
            for (int depth = forest.DeclaringDepth(declarationOf(added)); at > 0 && forest.DeclaringDepth(declarationOf(list[at - 1])) > depth;) at--;
        list.Insert(at, added);
    }

    /// <summary>
    /// ⛔ THE ENTRY OF A DATA DESCRIPTION ENTRY, made where the binder declares it (docs/rearchitecture/DESIGN-listing.md section 6.7.1,
    /// "Step 6b, the entry ids" and "Step 6b, remainder slice 5"): every entry the data division writes (FILLER included: the data map
    /// lists it), every entry a TYPE or SAME AS clause copies in (§2023:13.18.57.4 GR1: as though coded in place) and every entry of a
    /// description the standard defines implicitly (a CD's record area), each at the position the record places it
    /// (<see cref="DataItem.ReferenceSite"/>'s entry). It enters an entry whether or not the name joins the data-name table (a type
    /// declaration's subordinate names are referenceable only through the type, §2023:13.18.58.4 GR1, yet the declaration is listed
    /// where it is written). A type declaration's root is its type-name's entry already (<see cref="DeclareType"/>), never a second.
    /// </summary>
    internal void EnterDataItem(DataItem item)
    {
        if (item.IsTypedef && entries.EntryOf(item).IsSet) return;
        entries.Enter(NameClass.Data, item.CobolName ?? "FILLER", NameKeys.PositionOf(item.ReferenceSite.DeclaredAt), item, item.WrittenName);
    }

    /// <summary>The entry of the data-name or the condition-name a reference identified, the ONE candidate of its set
    /// (<see cref="IdentifyDataName(WrittenQualifiedName, bool)"/>, <see cref="IdentifyConditionName"/>): its declaration's
    /// (<see cref="EnterDataItem"/>, <see cref="EnterConditionName"/>; an inherited GLOBAL item is the container's own object, so it
    /// answers the container's entry). A member a TYPE clause's copy lapses to (§2023:8.4.2.2.1 SR4) stands in a type declaration,
    /// whose entries are its own. Asked when an occurrence is recorded (a set of one), never by the lookup itself, as
    /// <see cref="IndexEntryOf"/> is (section 9); a candidate whose declaration entered nothing fails loudly.</summary>
    internal SymbolId DataEntryOf(object candidate) =>
        candidate is DataItem or Condition88 && entries.EntryOf(candidate) is { IsSet: true } id ? id
        : throw new InvalidOperationException($"SymbolTable identified a data-name or condition-name candidate ({candidate}) whose "
            + "declaration entered no entry (DESIGN-listing.md section 6.7.1, \"Step 6b, remainder slice 5\")");

    /// <summary>The refused declaration that gives the screen-name <paramref name="name"/>: a SCREEN SECTION refused where it
    /// stands, or one screen description entry refused by its level-number; null for the name of a bound entry and for a name
    /// the section does not declare. It is the entry a reference to the name answers through on the refusal ledger
    /// (<see cref="EditionContext.NoteCauseReportedAtEntry(object)"/>).</summary>
    internal object? RefusedScreenDeclarationOf(string name) => _refusedScreenDeclarations.GetValueOrDefault(NameKeys.Key(name));

    private readonly Dictionary<CobolName, object> _refusedScreenDeclarations = [];

    /// <summary>Record screen-names of the SCREEN SECTION as written in source order (<paramref name="refusedBy"/> is the refused
    /// section or entry that declares them, null for the names of bound entries), and answer each distinct name once, as first
    /// written, for the declaration funnel (§2023:8.3.2.2).</summary>
    internal List<string> DeclareScreenNames(object? refusedBy, IEnumerable<string> names)
    {
        List<string> declared = [];
        foreach (var n in names)
        {
            var key = NameKeys.Key(n);
            if (!_screenNames.Add(key)) continue;
            declared.Add(n);
            if (refusedBy is not null) _refusedScreenDeclarations[key] = refusedBy;
        }
        return declared;
    }

    /// <summary>Whether the SCREEN SECTION declares <paramref name="word"/> (a declaration question: no symbol answers).</summary>
    internal bool DeclaresScreenName(string word) => _screenNames.Count != 0 && _screenNames.Contains(NameKeys.Key(word));

    /// <summary>Whether the SCREEN SECTION declared any name (so a caller asks nothing of an element that has none).</summary>
    internal bool HasScreenNames => _screenNames.Count != 0;

    /// <summary>⛔ THE ONE QUESTION "IS THIS WORD A DATA-NAME THIS SOURCE ELEMENT ITSELF DEFINES?" — the test behind every rule
    /// that reads "shall not be defined elsewhere in the source element" (§2023:13.18.38.3 SR30 for a CAPACITY register,
    /// §2023:13.18.64.3 SR2 for a report VARYING counter) and behind the report section's "also declared in ordinary storage"
    /// screens (§2023:8.4.2.1). A container's GLOBAL data-name is inherited into the table before the resolve passes run
    /// (<see cref="InheritGlobalItem"/>), but it is defined in ANOTHER source element: this element's own declaration of the
    /// spelling hides it (§2023:8.4.6.2.1 GR3), so it can neither duplicate nor be duplicated by it. Asking whether the table holds
    /// the spelling at all refuses a legal program.</summary>
    internal bool DeclaresOwnDataName(string name) =>
        _dataNames.TryGetValue(NameKeys.Key(name), out var items) && items.Any(i => forest.DeclaringDepth(i) == 0);

    /// <summary>The data-name half of §2023:13.18.38.3 SR30's duplicate (<see cref="SymbolTable.DuplicatesCapacityRegister"/>): whether the
    /// source element of <paramref name="method"/> (this element when null) itself defines the data-name <paramref name="name"/>: a question of the data-name class alone, never the §2023:11.7.4 GR5 hide
    /// (<see cref="MethodTiers.Declares(OoMethodDataScope, CobolName)"/>, which asks every class).</summary>
    internal bool DeclaresInElement(string name, OoMethodDataScope? method) =>
        method is null ? DeclaresOwnDataName(name) : tiers.Find(method) is { } own && own.DataNames.ContainsKey(NameKeys.Key(name));

    /// <summary>The element's own and inherited items of <paramref name="key"/>'s spelling, the method tiers not read, or null (the
    /// name set's data-item row).</summary>
    internal List<DataItem>? ElementItems(CobolName key) => _dataNames.GetValueOrDefault(key);

    /// <summary>Whether a data item of <paramref name="word"/> has been bound SO FAR in this element (own or inherited): a
    /// diagnostic's positive hint only, never a verdict (a later sibling is not registered yet).</summary>
    internal bool HasBoundDataName(string word) => _dataNames.ContainsKey(NameKeys.Key(word));

    /// <summary>Every data-name of this element (own and inherited, the TYPE copies included) with the items it names, in the
    /// order each name was first declared: an enumeration of declarations, no lookup by name, for the screens that judge every
    /// declaration of a spelling together (§2023:8.4.2.1).</summary>
    internal IEnumerable<(string Name, IReadOnlyList<DataItem> Items)> DataNameDeclarations()
    {
        foreach (var (name, items) in _dataNames) yield return (name.Word, items);
    }

    /// <summary>Resolve a DATA-name in <paramref name="scope"/>: the method overlay first (§2023:8.4.6.2.1 rule 3a),
    /// else the unit's global multimap. False when the name is unknown in both. (← <c>LookupData</c> /
    /// <c>LookupDataInScopeOf</c> — the anchor-root-vs-active-method decision is now the caller's explicit
    /// <see cref="Scope"/>.) A method that declares the spelling in ANOTHER name class (a condition-name, an
    /// index-name, a CAPACITY register, a constant-name — <see cref="MethodTiers.Declares(OoMethodDataScope, CobolName)"/>) makes the object's data-name of it
    /// inaccessible (§2023:11.7.4 GR5 "the use of that word in this method refers to the declaration in this method"), so
    /// the lookup is false rather than the object's item.</summary>
    internal bool TryResolve(CobolName key, Scope scope, out List<DataItem> items)
    {
        bool declared = Nearest(key, scope, new(tiers, static (own, k) => own.DataNames.TryGetValue(k, out var l) && l.Count > 0 ? l : null), _dataNames, out var found, out var tier);
        items = declared ? types.WithLapsedTypeMembers(key, found, tier) : found;   // the tier's own type declarations
        return declared;
    }

    /// <summary>A multimap class's answer by <see cref="TieredNames{T}"/>'s one precedence: the method's
    /// own entry of <paramref name="key"/>, nothing when the method declares the spelling in another class, else the element's
    /// <paramref name="elementTable"/> entry. <paramref name="tier"/> is the method whose table answered, or null for the
    /// element's, so the caller adds that tier's lapsed type members. False, with an empty <paramref name="found"/>, when neither
    /// tier holds the name.</summary>
    internal static bool Nearest<T>(CobolName key, Scope scope, TieredNames<List<T>> names, Dictionary<CobolName, List<T>> elementTable,
        out List<T> found, out OoMethodDataScope? tier)
    {
        switch (names.Find(scope.Method, key))
        {
            case (NameTier.Method, { } own):
                (found, tier) = (own, scope.Method);
                return true;
            case (NameTier.Hidden, _):
                (found, tier) = ([], null);
                return false;
        }
        tier = null;
        if (elementTable.TryGetValue(key, out var list) && list.Count > 0)
        {
            found = list;
            return true;
        }
        found = [];
        return false;
    }

    /// <summary>⛔ ISO §2023:8.4.6.2.1 GR3 — THE NEAREST-DECLARING-ELEMENT RULE for data-names and condition-names
    /// It is the data-name twin of the index-name table's depth tiers (<see cref="IndexNameTable.Candidates"/>). A
    /// contained program's name set holds its own names AND every container's global names (rule 1), so after the
    /// reference's qualifiers have been applied over that WHOLE set (rule 1: "the normal rules for qualification …
    /// are applied until one or more items is identified"), a plural survivor set is narrowed to the survivors
    /// declared in the NEAREST source element: "a) If the name is declared in source element B, the item in source
    /// element B is the referenced item. b) Otherwise … 1. The item in source element A if the name is declared in
    /// source element A. 2. The item in the containing source element …". Two survivors in that one element are still
    /// ambiguous — the count stays the caller's verdict. <paramref name="declarationOf"/> maps a candidate to the data
    /// item that places it (a condition-name is placed by its conditional variable). Returns
    /// <paramref name="candidates"/> itself when there is nothing to narrow — one survivor, or a unit that inherits
    /// no global data — so the common reference allocates nothing.</summary>
    internal List<T> NearestDeclaring<T>(List<T> candidates, Func<T, DataItem> declarationOf)
    {
        if (candidates.Count < 2 || !forest.InheritsGlobalData) return candidates;
        int nearest = int.MaxValue;
        bool mixed = false;
        foreach (var c in candidates)
        {
            int depth = forest.DeclaringDepth(declarationOf(c));
            if (nearest != int.MaxValue && depth != nearest) mixed = true;
            if (depth < nearest) nearest = depth;
        }
        if (!mixed) return candidates;
        List<T> tier = [];
        foreach (var c in candidates)
            if (forest.DeclaringDepth(declarationOf(c)) == nearest) tier.Add(c);
        return tier;
    }

    /// <summary>Every data description entry of this unit that declares a data-name (levels 01-49, 66 and 77; never a constant
    /// entry, a condition-name or FILLER), keyed by that name, and by the data-name-3 its CAPACITY IN phrase defines (§2023:13.18.38.3 SR30), each list in the order the entries were declared, BEFORE any of
    /// them binds: how a constant entry that measures an item described after it finds the entry to bind first (the entry order of
    /// <c>DataBinder.EntryOrder.cs</c>). A table keyed by a COBOL name, so the symbol table's
    /// (docs/rearchitecture/DESIGN-listing.md section 6.7.1); its values are places in the source, never a symbol.</summary>
    private readonly Dictionary<CobolName, List<DataEntryPlace>> _dataEntries = [];

    /// <summary>Declare the entry at <paramref name="place"/>, which writes the data-name <paramref name="name"/>, before the data
    /// division binds (<c>DataBinder.DeclareDataEntryRuns</c>). An entry declared twice (a scope declared twice) adds nothing.</summary>
    internal void DeclareDataEntry(string name, DataEntryPlace place)
    {
        var key = NameKeys.Key(name);
        if (!_dataEntries.TryGetValue(key, out var places)) _dataEntries[key] = places = [];
        foreach (var declared in places)
            if (ReferenceEquals(declared.Entry, place.Entry)) return;
        places.Add(place);
    }

    /// <summary>Where each data description entry that declares <paramref name="word"/> as a data-name stands, in declaration order
    /// (the binder knows which have bound). Empty when no entry declares it.</summary>
    internal IReadOnlyList<DataEntryPlace> DataEntriesDeclaring(string word) =>
        _dataEntries.TryGetValue(NameKeys.Key(word), out var places) ? places : [];
}
