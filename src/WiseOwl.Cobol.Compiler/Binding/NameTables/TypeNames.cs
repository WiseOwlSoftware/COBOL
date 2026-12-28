// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>Which type-name a data description entry carries as written text, for <see cref="TypeNames.TypeDeclarationOf"/>: the
/// entry holds the word, and the table reads it in the scope of the element whose entry writes it.</summary>
internal enum TypeNameCarried
{
    /// <summary>The TYPE clause as written (<see cref="WrittenTypeClause"/>, §2023:13.18.57).</summary>
    TypeClause,
    /// <summary>The type the entry is typed by once its TYPE clause is expanded, which a copy of the entry keeps
    /// (<see cref="DataItem.TypeName"/>).</summary>
    Typed,
    /// <summary>A restricted pointer's <c>USAGE POINTER TO type-name</c> (<see cref="PicInfo.RestrictedTypeName"/>,
    /// the restricted data-pointer of §2023:D.9.2.2).</summary>
    RestrictedPointer,
}

/// <summary>The type-names of one source element: its
/// own type declarations, each method's (held by its <see cref="MethodTier"/>, read through <see cref="TieredNames{T}"/>'s one
/// precedence), the containers' GLOBAL ones, and the lapsed members a referenced type declaration contributes to the data-name,
/// index-name and condition-name candidates (§2023:8.4.2.2.1 SR4). The element's table composes it (<see cref="SymbolTable.Types"/>);
/// it enters each declaration through the element's <see cref="ElementEntries"/> and writes the forest slice it was made over.
/// <paramref name="scopeOf"/> and <paramref name="activeScope"/> are the binder's scope questions, so the table holds no binder;
/// <paramref name="nearerHides"/> is <see cref="SymbolTable.NearerNameHides"/>.</summary>
internal sealed class TypeNames(ElementEntries entries, MethodTiers tiers, ForestSlice forest, Func<DataItem, Scope> scopeOf,
    Func<Scope> activeScope, Func<string, IReadOnlyList<string>, int, bool> nearerHides)
{
    /// <summary>This element's own type declarations by type-name (§2023:13.18.58), the first of a spelling kept (a second is the
    /// duplicate <see cref="DeclareType"/> refuses). The declarations themselves, in source order, are the forest's
    /// (<see cref="ForestSlice.TypeDeclarations"/>).</summary>
    private readonly Dictionary<CobolName, DataItem> _ownTypeNames = [];

    // A method's own type declarations are its MethodTier.TypeNames (MethodTier.cs).

    /// <summary>The GLOBAL type declarations of every containing program, the nearest container's declaration of a name kept
    /// (§2023:13.18.58.4 GR3; §2023:8.4.6.2.2). Kept apart from <see cref="_ownTypeNames"/>: an own declaration
    /// must neither collide with an inherited one (§2023:8.4.6.2.1 GR3a) nor be walked, emitted or re-validated as this unit's.</summary>
    private readonly Dictionary<CobolName, DataItem> _inheritedTypeNames = [];

    /// <summary>Every GLOBAL type declaration of a containing program, a nearer one of its name included. "All data-names … subordinate
    /// to a global name are global names" (§2023:8.4.6.2.2), so the members of one a TYPE clause references are other definitions
    /// here too, each at its container's distance (<see cref="ForestSlice.DeclaringDepth"/>).</summary>
    private readonly List<DataItem> _inheritedDeclarations = [];

    /// <summary>The members of every type declaration of this element a TYPE clause references, by name: §2023:8.4.2.2.1 SR4's
    /// "other definitions" (<see cref="WithLapsedTypeMembers"/>). Built once, when <see cref="Passes.ExpandTypesPass.Run"/> has
    /// completed every declaration (<see cref="IndexLapsedTypeMembers"/>); null until then, when they are walked live (a SAME AS
    /// operand resolved while the declarations are being completed, whose copies are still arriving).</summary>
    private Dictionary<CobolName, List<DataItem>>? _lapsedTypeMembers;

    /// <summary>Declares a type declaration in the table of the source element <paramref name="scope"/> names (a method's
    /// type-name is local to the method, §2023:8.4.6.2.2), and the declaration joins that element's list in
    /// source order. False when the spelling is already declared there (§2023:13.18.58: a type-name shall be unique).</summary>
    internal bool DeclareType(DataItem template, string name, Scope scope)
    {
        var method = scope.Method;
        var table = method is null ? _ownTypeNames : tiers.Of(method).TypeNames;
        if (!table.TryAdd(NameKeys.Key(name), template)) return false;
        // The type declaration's entry is its type-name's (§2023:8.3.2.2 lists type-name as a word of its own): the data map lists it
        // where it is written, as the data description entry it is.
        entries.Enter(NameClass.TypeName, name, NameKeys.PositionOf(template.ReferenceSite.DeclaredAt), template);
        if (method is null) forest.AddTypeDeclaration(template);
        else method.AddTypeDeclaration(template);
        return true;
    }

    /// <summary>The container's own GLOBAL type declarations join this element's inherited ones (§2023:13.18.58.4 GR3), called for
    /// each container nearest first, so the nearest container's declaration of a name is kept.</summary>
    internal void InheritTypeDeclarations(TypeNames container)
    {
        foreach (var (name, declaration) in container._ownTypeNames)
        {
            if (!IsOffered(declaration)) continue;
            _inheritedTypeNames.TryAdd(name, declaration);
            _inheritedDeclarations.Add(declaration);
        }
    }

    /// <summary>The type declarations of this element that a program it contains can name.</summary>
    internal IEnumerable<DataItem> GlobalDeclarations => _ownTypeNames.Values.Where(IsOffered);

    private static bool IsOffered(DataItem declaration) => declaration.Writes(DataClauseKind.Global);

    /// <summary>The type declaration the type-name <paramref name="carrier"/> holds as text names (<paramref name="which"/>), in the
    /// scope of the element whose entry writes it, or null when it names none (the caller states the
    /// rule its position breaks). A name a symbol carries as text is resolved by the table from the symbol.</summary>
    internal DataItem? TypeDeclarationOf(DataItem carrier, TypeNameCarried which) =>
        (which switch
        {
            TypeNameCarried.TypeClause => carrier.Written?.Get<WrittenTypeClause>()?.TypeName,
            TypeNameCarried.Typed => carrier.TypeName,
            TypeNameCarried.RestrictedPointer => carrier.Pic?.RestrictedTypeName,
            _ => throw new ArgumentOutOfRangeException(nameof(which), which, "a type-name an entry carries"),
        }) is { } name
            ? TypeDeclarationNamed(NameKeys.Key(name), scopeOf(carrier.Root))
            : null;

    /// <summary>Record the reference the entry of <paramref name="written"/> writes, at <paramref name="at"/>, to the type-name of
    /// <paramref name="declaration"/>, which <see cref="TypeDeclarationOf"/> answered for it. An entry copied from a type declaration or
    /// a SAME AS operand wrote nothing: its clause is the one it is a copy of.</summary>
    internal void RecordTypeName(DataItem declaration, string written, Editions.DiagnosticCursor at)
    {
        if (entries.RecordsReferences && at.Line > 0) entries.Record(entries.EntryOf(declaration), NameKeys.PositionOf(at), written.Length);
    }

    /// <summary>Whether <paramref name="template"/> is the type declaration its own element's table holds under its name (a
    /// declaration refused as a duplicate is not, and is never completed).</summary>
    internal bool IsDeclaredTypeDeclaration(DataItem template)
    {
        var method = scopeOf(template).Method;
        var table = method is null ? _ownTypeNames : tiers.Find(method)?.TypeNames;
        return table is not null && table.TryGetValue(NameKeys.Key(template.CobolName!), out var own) && ReferenceEquals(own, template);
    }

    /// <summary>The one type-name lookup, in the binder's active scope: a method's own declaration first,
    /// and none of its object's when the method declares the word as anything else, since "the declaration in
    /// the containing object definition is inaccessible to this method" (§2023:11.7.4 GR5); then this element's own, else the
    /// nearest containing program's GLOBAL one, unless a nearer source element declares the word (§2023:8.4.6.2.1 GR3a): as
    /// anything else, or as a type whose declaration has not bound yet, which the caller binds
    /// (<see cref="DescriptionDemand.BindLaterTypeDeclaration"/>).</summary>
    internal DataItem? TypeDeclarationNamed(CobolName key) => TypeDeclarationNamed(key, activeScope());

    /// <summary>The type-name lookup in <paramref name="scope"/> (<see cref="TypeDeclarationNamed(CobolName)"/> asks it in the
    /// binder's active scope, for <see cref="NameClasses.TypeName"/>).</summary>
    internal DataItem? TypeDeclarationNamed(CobolName key, Scope scope)
    {
        return new TieredNames<DataItem>(tiers, static (own, k) => own.TypeNames.GetValueOrDefault(k)).Find(scope.Method, key) switch
        {
            (NameTier.Method, var declaration) => declaration,
            (NameTier.Hidden, _) => null,
            _ => DeclaredOrInherited(key) is { } declaration
                && !nearerHides(key.Word, [], forest.DeclaringDepth(declaration)) ? declaration : null,
        };
    }

    /// <summary>The name set's type-name row as declared: this element's own declaration of the spelling, else the nearest containing
    /// program's GLOBAL one, hidden or not.</summary>
    internal DataItem? DeclaredOrInherited(CobolName key) => _ownTypeNames.GetValueOrDefault(key) ?? _inheritedTypeNames.GetValueOrDefault(key);

    /// <summary>The type declarations visible in <paramref name="scope"/>, in <see cref="TypeDeclarationNamed(CobolName, Scope)"/>'s order: a method's
    /// own, this element's, a container's GLOBAL one.</summary>
    internal IEnumerable<DataItem> VisibleTypeDeclarations(Scope scope)
    {
        IEnumerable<DataItem> visible = _ownTypeNames.Values.Concat(_inheritedTypeNames.Values);
        return scope.Method is { } m && tiers.Find(m) is { } own ? own.TypeNames.Values.Concat(visible) : visible;
    }

    /// <summary>The type declarations whose members the names <paramref name="method"/>'s element sees may meet, in declaration order:
    /// the method's own, or, when null, this element's and its containers' GLOBAL ones.</summary>
    private IEnumerable<DataItem> TypeDeclarationsOf(OoMethodDataScope? method) =>
        method is null ? _inheritedDeclarations.Count == 0 ? _ownTypeNames.Values : _ownTypeNames.Values.Concat(_inheritedDeclarations) : tiers.Find(method)?.TypeNames.Values ?? Enumerable.Empty<DataItem>();

    /// <summary>Builds the index of the lapsed type-declaration members (<see cref="_lapsedTypeMembers"/>), once, when
    /// <see cref="Passes.ExpandTypesPass.Run"/> has completed every declaration of this element.</summary>
    internal void IndexLapsedTypeMembers()
    {
        if (_lapsedTypeMembers is not null)
            throw new InvalidOperationException("the lapsed type members are indexed once, by ExpandTypesPass");
        var index = new Dictionary<CobolName, List<DataItem>>();
        foreach (var declaration in TypeDeclarationsOf(null).Where(d => d.ReferencedByTypeClause))
            foreach (var member in RecordTree.DescendantsOf(declaration))
                if (member.CobolName is { } n)
                {
                    if (!index.TryGetValue(NameKeys.Key(n), out var list)) index[NameKeys.Key(n)] = list = [];
                    list.Add(member);
                }
        _lapsedTypeMembers = index;
    }

    /// <summary>ISO §2023:8.4.2.2.1 rule 4, in the one place every data-name lookup reads. "Qualification of a
    /// user-defined name is required unless … 4) Any other definition of the name is subordinate to a type declaration entry for
    /// which the type-name is not referenced in any TYPE clause in the source unit." A type declaration's members are off the
    /// name index (§2023:13.18.58.4 GR1), which is the exemption while the type is unreferenced; once any TYPE clause names it
    /// (<see cref="DataItem.ReferencedByTypeClause"/>) its members are "other definitions" again, so they join
    /// <paramref name="storage"/> (the name's storage definitions, never empty) as candidates that count for the uniqueness
    /// verdict and never resolve alone (<see cref="SymbolTable.DataNameCandidates"/>). A member a candidate is a copy of
    /// (<see cref="DataItem.ClonedFrom"/>, to its written end) is that candidate's own definition, not another one: <c>01 Z TYPE
    /// T.</c> makes a reference to T's member through Z's one copy unique, as §2023:13.18.58.4 GR1 says ("If there is more than
    /// one such group, qualification with the name of the group is necessary"). Returns <paramref name="storage"/> itself when
    /// nothing lapses, so the common lookup allocates nothing. <paramref name="method"/> is the method whose tier found
    /// <paramref name="storage"/>, whose own type declarations are the other definitions there, or null for this element's
    /// (a method's type declarations are its own source element's).</summary>
    internal List<DataItem> WithLapsedTypeMembers(CobolName name, List<DataItem> storage, OoMethodDataScope? method)
    {
        List<DataItem>? merged = null;
        foreach (var member in LapsedTypeMembers(name, method))
            if (!storage.Exists(s => IsCopyOf(s, member)))
                (merged ??= [.. storage]).Add(member);
        return merged ?? storage;
    }

    /// <summary>The index-name arm of <see cref="WithLapsedTypeMembers"/>: an INDEXED BY name written on a member of a referenced
    /// type declaration is "another definition of the name" (§2023:8.4.2.2.1 SR4) exactly as the member's data-name is, so it
    /// counts against <paramref name="declared"/> (the reference's qualified index survivors) when <paramref name="qualifies"/>
    /// reaches it, and only while at least one declared survivor exists (such a member declares no index cell to resolve to). A
    /// member a survivor's table is a copy of is that survivor's own definition, and one of a source element farther out than the
    /// survivors' is hidden by them (§2023:8.4.6.2.1 GR3).</summary>
    internal NameCandidates<IndexDeclaration> WithLapsedTypeIndexes(CobolName name, NameCandidates<IndexDeclaration> declared,
                                                                   Func<IndexDeclaration, bool> qualifies, OoMethodDataScope? method)
    {
        if (declared.Count == 0) return declared;
        int depth = declared.NearestDepth(d => forest.DeclaringDepth(d.Table));
        List<IndexDeclaration> lapsed = [];
        foreach (var declaration in TypeDeclarationsOf(method))
        {
            if (!declaration.ReferencedByTypeClause || forest.DeclaringDepth(declaration) > depth) continue;
            foreach (var table in RecordTree.DescendantsOf(declaration))
                if (table.IndexNames.Exists(n => NameKeys.Key(n) == name)
                    && !declared.Any(d => IsCopyOf(d.Table, table))
                    && new IndexDeclaration(name.Word, table, "") is var member && qualifies(member))
                    lapsed.Add(member);
        }
        return declared.Including(lapsed);
    }

    internal static bool IsCopyOf(DataItem copy, DataItem definition)
    {
        for (var from = copy.ClonedFrom; from is not null; from = from.ClonedFrom)
            if (ReferenceEquals(from, definition)) return true;
        return false;
    }

    /// <summary>The members of every type declaration a TYPE clause references, by name (<see cref="WithLapsedTypeMembers"/>): the
    /// index once it is built, else (a SAME AS operand resolved while the declarations are being completed) walked live. A
    /// method's declarations (<paramref name="method"/>) are few and always walked live.</summary>
    private IEnumerable<DataItem> LapsedTypeMembers(CobolName name, OoMethodDataScope? method)
    {
        if (method is null && _lapsedTypeMembers is { } index)
            return index.TryGetValue(name, out var hits) ? hits : [];
        return TypeDeclarationsOf(method).Where(d => d.ReferencedByTypeClause)
            .SelectMany(RecordTree.DescendantsOf).Where(m => m.CobolName is { } n && NameKeys.Key(n) == name);
    }

    /// <summary>The condition-name arm of <see cref="WithLapsedTypeMembers"/>: §2023:8.4.2.2.1 SR4 is about "the name" of any
    /// user-defined word, and a type declaration's level-88 entries are "part of the type declaration of that type"
    /// (§2023:13.18.58.4 GR1), off the condition-name index exactly as its data members are off the data-name index. Once the type
    /// is referenced by a TYPE clause they count against <paramref name="registered"/> (never empty), except one a registered
    /// condition-name is a copy of (<see cref="Condition88.ClonedFrom"/>); the condition binder lets such a member count but
    /// never resolve alone.</summary>
    internal List<Condition88> WithLapsedTypeConditions(CobolName name, List<Condition88> registered, OoMethodDataScope? method)
    {
        List<Condition88>? merged = null;
        foreach (var declaration in TypeDeclarationsOf(method))
        {
            if (!declaration.ReferencedByTypeClause) continue;
            foreach (var holder in RecordTree.DescendantsOf(declaration).Prepend(declaration))
                foreach (var member in holder.Own88s)
                {
                    if (NameKeys.Key(member.Name) != name || registered.Exists(c => IsCopyOf(c, member))) continue;
                    (merged ??= [.. registered]).Add(member);
                }
        }
        return merged ?? registered;

        static bool IsCopyOf(Condition88 copy, Condition88 definition)
        {
            for (var from = copy.ClonedFrom; from is not null; from = from.ClonedFrom)
                if (ReferenceEquals(from, definition)) return true;
            return false;
        }
    }
}
