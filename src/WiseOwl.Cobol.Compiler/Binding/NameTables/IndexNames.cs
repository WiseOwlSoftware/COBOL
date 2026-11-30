// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The index-names of ONE source element (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10) step 11): its
/// own INDEXED BY declarations and the containers' GLOBAL ones in one depth-tiered <see cref="IndexNameTable"/>, each method's in
/// its <see cref="MethodTier"/>, with the one index-name resolution and its data-name-wins rule. The element's table composes it
/// (<see cref="SymbolTable.Indexes"/>); it enters each declaration through the element's <see cref="ElementEntries"/> and writes
/// the forest slice it was made over. Two questions it asks are not its own and are handed in: the §2023:8.4.2.2.3 SR6 qualifier
/// chain of a declaration (<paramref name="qualifies"/>) and the cross-class hide, whether a nearer declaration of another class
/// takes the reference (<paramref name="nearerHides"/>, <see cref="SymbolTable.NearerNameOfAnotherClassHides"/>).</summary>
internal sealed class IndexNames(ElementEntries entries, MethodTiers tiers, ForestSlice forest, TypeNames types,
    Func<IndexDeclaration, IReadOnlyList<string>, bool> qualifies, Func<string, IReadOnlyList<string>, int, NameSetClass, bool> nearerHides)
{
    /// <summary>This element's index-names: its own INDEXED BY declarations and the GLOBAL tables' declarations of every containing
    /// program (§2023:8.4.6.2.3), inherited beside their tables' data-names (<see cref="Inherit"/>). A METHOD's own are its
    /// <see cref="MethodTier.IndexNames"/> (§2023:11.7.4 GR5 privacy: a method index has its own cell).</summary>
    private readonly IndexNameTable _indexNames = new();

    /// <summary>A container's GLOBAL index-name, <paramref name="depth"/> containment levels out, joins the table
    /// (<see cref="SymbolTable.InheritGlobalItem"/>; §2023:8.4.6.2.3).</summary>
    internal void Inherit(IndexDeclaration index, int depth) => _indexNames.Add(NameKeys.Key(index.Name), index, depth);

    /// <summary>Whether a declaration of this element's table, or a container's GLOBAL one, carries <paramref name="key"/>'s spelling
    /// (the name set's declared view).</summary>
    internal bool Declares(CobolName key) => _indexNames.Declares(key);

    /// <summary>The element's table's candidates of <paramref name="key"/> that <paramref name="admits"/> admits, at the nearest depth
    /// (<see cref="IndexNameTable.Candidates"/>; the name set's declared view, which reads no method tier).</summary>
    internal NameCandidates<IndexDeclaration> ElementCandidates(CobolName key, Func<IndexDeclaration, bool> admits, out int depth) =>
        _indexNames.Candidates(key, admits, out depth);

    /// <summary>The second and later declaration of each index-name spelling among <paramref name="declarations"/> (an element's own
    /// INDEXED BY declarations, in declaration order; one entry writing a spelling twice included): the declarations
    /// §1985:VI.5.8.3 SR14, "Index-name-1 must be a unique word within the program", refuses (<c>DataBinder.ScreenIndexNameUniqueness</c>).</summary>
    internal static IEnumerable<IndexDeclaration> RepeatedIndexNames(IReadOnlyList<IndexDeclaration> declarations)
    {
        HashSet<CobolName> seen = [];
        foreach (var declaration in declarations)
            if (!seen.Add(NameKeys.Key(declaration.Name))) yield return declaration;
    }

    /// <summary>Is the written word <paramref name="written"/> (one token of a subscript's token list, where no parse rule holds
    /// the name alone) spelled as the index-name of <paramref name="declared"/>, the declaration an INDEXED BY phrase makes? The cheap
    /// pre-filter before such a word is resolved, with its qualifiers, by the declaration it identifies (kb/Work PB919): only the table
    /// compares a written word with a declared name, and it reads the declared name off the declaration itself, so no caller hands it
    /// a name of its own choosing (docs/rearchitecture/DESIGN-listing.md section 6.7.1; step 6b-r5 review round 1).</summary>
    internal static bool SpellsIndexName(Antlr4.Runtime.IToken written, IndexDeclaration declared) => NameKeys.Key(written.Text) == NameKeys.Key(declared.Name);

    /// <summary>Declares one INDEXED BY index-name in the scope that owns its table: <paramref name="method"/>'s when the table is a
    /// method's, else this element's, whose own declarations are also the cells it emits (<see cref="ForestSlice.OwnIndexes"/>).</summary>
    internal void DeclareIndex(IndexDeclaration decl, OoMethodDataScope? method)
    {
        // The index-name's entry stands on its table's line ("an index-name stands on its table's entry", section 6.6).
        entries.Enter(NameClass.Index, decl.Name, NameKeys.PositionOf(decl.Table.ReferenceSite.DeclaredAt), decl);
        if (method is null)
        {
            forest.AddOwnIndex(decl);
            _indexNames.Add(NameKeys.Key(decl.Name), decl, 0);
        }
        else tiers.Of(method).IndexNames.Add(NameKeys.Key(decl.Name), decl, 0);
    }

    /// <summary>⛔ THE ONE INDEX-NAME RESOLUTION (kb/Work PB919): the §2023:8.4.2.2 candidate set of a WRITTEN index-name reference
    /// <c>name [OF|IN q] …</c> (§2023:8.4.2.2.2 Format 3), or <see langword="null"/> when the spelling names no index-name visible
    /// in <paramref name="scope"/> (the reference is then a data-name one). Visibility is the data-name's (§2023:8.4.6.2.3): a
    /// method-local DATA-name, condition-name, CAPACITY register or constant-name of the spelling shadows every index-name
    /// (§2023:11.7.4 GR5: the caller must not treat the reference as an index); else the method's own declarations (§2023:11.7.4 GR5
    /// privacy); else the unit's, where a nearer source element's declaration wins (§2023:8.4.6.2.1 GR3). The qualifiers are matched
    /// from the TABLE upward (§2023:8.4.2.2.3 SR6). The COUNT is the caller's verdict (<see cref="DataBinder.UniqueOrReportAmbiguous{T}"/>),
    /// so two tables' <c>INDEXED BY IX</c> referenced as a bare <c>IX</c> is §2023:8.4.2.2.3 SR1's ambiguity, never a silently shared
    /// cell. A table's OWN declared index (SEARCH's first index-name, the SET/PERFORM of a known table) is read off
    /// <see cref="DataItem.Indexes"/> directly: it is a declaration, not a reference.</summary>
    internal NameCandidates<IndexDeclaration>? IndexCandidates(CobolName key, IReadOnlyList<string> qualifiers, Scope scope)
    {
        if (scope.Method is { } m)
        {
            if (new TieredNames<List<DataItem>>(tiers, static (own, k) => own.DataNames.TryGetValue(k, out var l) && l.Count > 0 ? l : null)
                    .Find(m, key).Tier == NameTier.Method)
                return null;   // the method data-name wins
            var (tier, own) = new TieredNames<IndexNameTable>(tiers, static (t, k) => t.IndexNames.Declares(k) ? t.IndexNames : null).Find(m, key);
            if (tier == NameTier.Method)
                // A word the method declares names the method's declaration only (§2023:11.7.4 GR5 replaces, it does not rank), so
                // an empty set here stands for the refusal even when the object declares the spelling in another class.
                return types.WithLapsedTypeIndexes(key,
                    own!.Candidates(key, d => qualifies(d, qualifiers), out _),
                    d => qualifies(d, qualifiers), m);   // the method's own type declarations (kb/Work PB3192)
            // A method condition-name, CAPACITY register or constant-name of the spelling hides the object's
            // index-name too (GR5 covers every name class; kb/Work PB3165 review R2-1, PB3153 review round 3).
            if (tier == NameTier.Hidden) return null;
        }
        if (!_indexNames.Declares(key)) return null;
        var indexes = _indexNames.Candidates(key, d => qualifies(d, qualifiers), out int indexDepth);
        // §2023:8.4.6.2.1 GR3 across the name classes (kb/Work PB1047, PB5975): a declaration of the spelling in ANY other class that the
        // written qualifiers reach, declared in a NEARER source element than every such index-name, is the referenced
        // item — a contained program's `01 IX` or its `88 IX` hides its container's GLOBAL table's `INDEXED BY IX`,
        // exactly as its `01 X` hides the container's global `X` (kb/Work PB4432). At EQUAL depth the index-name keeps
        // the reference, as before. When the written qualifiers reach NO index-name, indexDepth is int.MaxValue, so ANY
        // declaration of another class they reach takes the reference: §1985:X.1.3.8.2 GR1, "Using this set of names, the normal
        // rules for qualification and any other rules for uniqueness of reference are applied", qualifies over the whole set
        // before any class claims it, so an own `INDEXED BY X` never refuses `X OF G` that a container's GLOBAL `G` reaches
        // (kb/Work PB5975 review R1-1). Only when nothing else is reached does the empty set stand, for the index-name refusal.
        if (nearerHides(key.Word, qualifiers, indexDepth, NameSetClass.IndexName)) return null;
        return types.WithLapsedTypeIndexes(key, indexes, d => qualifies(d, qualifiers), null);
    }

    /// <summary>The entry of the index-name a reference identified, the ONE candidate of its set: its declaration's
    /// (<see cref="DeclareIndex"/>; an inherited GLOBAL declaration is the container's own object, so it answers the container's
    /// entry). A member a TYPE clause's copy lapses to (§2023:8.4.2.2.1 SR4, made per lookup by <see cref="WithLapsedTypeIndexes"/>)
    /// declares no index cell and enters nothing, and it joins a set only beside a declared survivor, so it is never a set of one:
    /// asked of one, or of any candidate whose declaration entered nothing, this is an internal error that fails loudly. Asked when
    /// an occurrence is recorded (a set of one), never by the lookup itself, so a subscript's many asks allocate nothing (section 9).</summary>
    internal SymbolId IndexEntryOf(IndexDeclaration candidate) =>
        entries.EntryOf(candidate) is { IsSet: true } id ? id
        : throw new InvalidOperationException($"SymbolTable identified the index-name '{candidate.Name}', whose declaration entered no "
            + "entry: a lapsed type member is never a set of one (DESIGN-listing.md section 6.7.1, \"Step 6b, the entry ids\")");
}
