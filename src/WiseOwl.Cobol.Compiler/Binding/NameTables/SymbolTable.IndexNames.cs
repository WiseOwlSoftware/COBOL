// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

public sealed partial class SymbolTable
{
    /// <summary>⛔ THE INDEX-NAME NAMESPACE OF ONE SCOPE (an element, or a method's §2023:11.7.4 GR5 tables) — every declaration
    /// VISIBLE there, each tagged with the nesting distance of the source element that declares it (0 = this one; n = the n-th
    /// containing program, whose GLOBAL tables §2023:8.4.6.2.3 makes visible: "the scope of an index-name is identical to that of
    /// the data-name that names the table"). Keyed by the declaration (the pair name and table, <see cref="IndexDeclaration"/>),
    /// never by spelling alone: two tables that each declare <c>INDEXED BY IX</c> are two declarations (kb/Work PB919).</summary>
    internal sealed class IndexNameTable
    {
        private readonly Dictionary<CobolName, List<(IndexDeclaration Decl, int Depth)>> _byName = [];

        /// <summary>Records a declaration <paramref name="depth"/> containment levels out (0 for this scope's own).</summary>
        public void Add(CobolName name, IndexDeclaration decl, int depth)
        {
            if (!_byName.TryGetValue(name, out var list)) _byName[name] = list = [];
            list.Add((decl, depth));
        }

        /// <summary>True when some visible declaration carries the spelling: the reference IS an index-name reference (qualified
        /// correctly or not), never a data-name one.</summary>
        public bool Declares(CobolName name) => _byName.ContainsKey(name);

        /// <summary>The §2023:8.4.2.2 candidate set of a written index-name reference: the visible declarations of
        /// <paramref name="name"/> that <paramref name="qualifies"/> admits, then ISO §2023:8.4.6.2.1's rule for a name duplicated
        /// across nested source elements ("3) If more than one item is identified, no more than one of them may have a name local
        /// to source element B … a) If the name is declared in source element B, the item in source element B is the referenced
        /// item", else the nearest containing element that declares it, 3 b). So the survivors at the NEAREST depth are the set
        /// (two there are still ambiguous), and <paramref name="nearestDepth"/> is that depth (<see cref="int.MaxValue"/> when none
        /// survive), which <see cref="IndexCandidates"/> weighs against a same-spelled DATA-name's (kb/Work PB1047).</summary>
        public NameCandidates<IndexDeclaration> Candidates(CobolName name, Func<IndexDeclaration, bool> qualifies, out int nearestDepth)
        {
            nearestDepth = int.MaxValue;
            if (!_byName.TryGetValue(name, out var list)) return new([]);
            int nearest = int.MaxValue;
            foreach (var (d, depth) in list)
                if (depth < nearest && qualifies(d)) nearest = depth;
            List<IndexDeclaration> hits = [];
            foreach (var (d, depth) in list)
                if (depth == nearest && qualifies(d)) hits.Add(d);
            nearestDepth = nearest;
            return new(hits);
        }
    }

    /// <summary>This element's index-names: its own INDEXED BY declarations and the GLOBAL tables' declarations of every containing
    /// program (§2023:8.4.6.2.3), inherited beside their tables' data-names (<see cref="InheritGlobalItem"/>). A METHOD's own are its
    /// <see cref="MethodTier.IndexNames"/> (§2023:11.7.4 GR5 privacy: a method index has its own cell).</summary>
    private readonly IndexNameTable _indexNames = new();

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
        Entries.Enter(NameClass.Index, decl.Name, NameKeys.PositionOf(decl.Table.ReferenceSite.DeclaredAt), decl);
        if (method is null)
        {
            _data.State.Forest.AddOwnIndex(decl);
            _indexNames.Add(NameKeys.Key(decl.Name), decl, 0);
        }
        else MethodTiers.Of(method).IndexNames.Add(NameKeys.Key(decl.Name), decl, 0);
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
    private NameCandidates<IndexDeclaration>? IndexCandidates(string name, IReadOnlyList<string> qualifiers, Scope scope)
    {
        var key = NameKeys.Key(name);
        if (scope.Method is { } m)
        {
            if (new TieredNames<List<DataItem>>(MethodTiers, static (own, k) => own.DataNames.TryGetValue(k, out var l) && l.Count > 0 ? l : null)
                    .Find(m, key).Tier == NameTier.Method)
                return null;   // the method data-name wins
            var (tier, own) = new TieredNames<IndexNameTable>(MethodTiers, static (t, k) => t.IndexNames.Declares(k) ? t.IndexNames : null).Find(m, key);
            if (tier == NameTier.Method)
                // A word the method declares names the method's declaration only (§2023:11.7.4 GR5 replaces, it does not rank), so
                // an empty set here stands for the refusal even when the object declares the spelling in another class.
                return WithLapsedTypeIndexes(key,
                    own!.Candidates(key, d => IndexQualifierChainMatches(d, qualifiers), out _),
                    d => IndexQualifierChainMatches(d, qualifiers), m);   // the method's own type declarations (kb/Work PB3192)
            // A method condition-name, CAPACITY register or constant-name of the spelling hides the object's
            // index-name too (GR5 covers every name class; kb/Work PB3165 review R2-1, PB3153 review round 3).
            if (tier == NameTier.Hidden) return null;
        }
        if (!_indexNames.Declares(key)) return null;
        var indexes = _indexNames.Candidates(key, d => IndexQualifierChainMatches(d, qualifiers), out int indexDepth);
        // §2023:8.4.6.2.1 GR3 across the name classes (kb/Work PB1047, PB5975): a declaration of the spelling in ANY other class that the
        // written qualifiers reach, declared in a NEARER source element than every such index-name, is the referenced
        // item — a contained program's `01 IX` or its `88 IX` hides its container's GLOBAL table's `INDEXED BY IX`,
        // exactly as its `01 X` hides the container's global `X` (kb/Work PB4432). At EQUAL depth the index-name keeps
        // the reference, as before. When the written qualifiers reach NO index-name, indexDepth is int.MaxValue, so ANY
        // declaration of another class they reach takes the reference: §1985:X.1.3.8.2 GR1, "Using this set of names, the normal
        // rules for qualification and any other rules for uniqueness of reference are applied", qualifies over the whole set
        // before any class claims it, so an own `INDEXED BY X` never refuses `X OF G` that a container's GLOBAL `G` reaches
        // (kb/Work PB5975 review R1-1). Only when nothing else is reached does the empty set stand, for the index-name refusal.
        if (NearerNameOfAnotherClassHides(name, qualifiers, indexDepth, NameSetClass.IndexName)) return null;
        return WithLapsedTypeIndexes(key, indexes, d => IndexQualifierChainMatches(d, qualifiers), null);
    }

    /// <summary>The entry of the index-name a reference identified, the ONE candidate of its set: its declaration's
    /// (<see cref="DeclareIndex"/>; an inherited GLOBAL declaration is the container's own object, so it answers the container's
    /// entry). A member a TYPE clause's copy lapses to (§2023:8.4.2.2.1 SR4, made per lookup by <see cref="WithLapsedTypeIndexes"/>)
    /// declares no index cell and enters nothing, and it joins a set only beside a declared survivor, so it is never a set of one:
    /// asked of one, or of any candidate whose declaration entered nothing, this is an internal error that fails loudly. Asked when
    /// an occurrence is recorded (a set of one), never by the lookup itself, so a subscript's many asks allocate nothing (section 9).</summary>
    internal SymbolId IndexEntryOf(IndexDeclaration candidate) =>
        Entries.EntryOf(candidate) is { IsSet: true } id ? id
        : throw new InvalidOperationException($"SymbolTable identified the index-name '{candidate.Name}', whose declaration entered no "
            + "entry: a lapsed type member is never a set of one (DESIGN-listing.md section 6.7.1, \"Step 6b, the entry ids\")");
}
