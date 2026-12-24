// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;
using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

/// <summary>
/// ⛔ THE CLASS AND INTERFACE IMPORT FROM THE EXTERNAL REPOSITORY (ISO §2023:12.3.8.3 SR6, SR9, §2023:12.3.8.4 GR6, GR9;
/// DESIGN-external-repository §8.4 step 3 and DESIGN-external-repository §10.6): the group's <see cref="IOoImporter"/>. It builds the imported class, interface and
/// method symbols from the records the search (<see cref="RepositoryIndexCache"/>) answers, and decodes a class's record only when
/// the class is completed, once the class it names can be named.
/// </summary>
internal sealed class ImportedOoSymbols(RepositoryIndexCache cache) : IOoImporter
{
    private readonly RepositoryIndexCache _cache = cache;

    /// <summary>⛔ THE CLASS IMPORT (ISO §2023:12.3.8.3 SR6, §2023:12.3.8.4 GR6; DESIGN-external-repository §8.4 step 3, §2023:10.1): the class
    /// the first entry of the search space publishes under <paramref name="identity"/> (§2023:8.6), as a symbol of
    /// <see cref="OoSymbolOrigin.Imported"/> — <see cref="OoClassSymbol.ClrName"/> the TypeDef's full name under <c>global::</c> in the
    /// module's namespace (§2023:4.5), the superclass resolved by identity through the table (transitively; the standard class BASE
    /// is the table's; one nothing answers is REPO-11), one <see cref="OoMethodSymbol"/> per recorded method over the decoded
    /// <see cref="DataItem"/>s, <see cref="OoMethodSymbol.OverrideOf"/> re-linked. Downstream — INVOKE binding,
    /// <c>ActivationDescriptions.Of</c>, the universal <c>__CobolInvoke</c>, typed object references, override checks — reads the
    /// symbol as a source one. Null when nothing answers, or the entry cannot (REPO-3/-4/-5/-7/-8, REPO-6: its module's namespace
    /// is another imported module's or this compilation's own).</summary>
    public ImportedClass? Class(string identity, OoClassTable table, Core.RepositoryEntryContext? specifier)
    {
        using var _ = _cache.Edition.At(specifier);
        if (Locate(RepositoryFamily.Class, identity, table) is not { } located) return null;
        var (hit, module) = located;
        var facts = hit.Record.Class!;
        var symbol = new OoClassSymbol(OoClassTable.ImportedKey(identity), NamingConvention.ImportedTypeName(module, facts.ClrName), OoSymbolOrigin.Imported)
        {
            Imported = new ImportedFrom(hit.Origin.Path, hit.Origin.Mvid, module.ClrName, hit.Origin.AssemblyName),
            ExternalizedName = hit.Record.ExternalizedName,
            IsFinal = facts.Final,
            // Set with the symbol, before any record is decoded: a decoded reference to this class is typed by its class
            // interface when it is carried (RepositoryCodec.Names reads it), whichever record names it first.
            IsCarried = facts.Carried,
            Record = hit.Record,
        };
        return new ImportedClass(symbol, () =>
        {
            using var _ = _cache.Edition.At(specifier);   // what completing it finds, its superclass's entry included, stands at the entry that asked
            Complete(symbol, hit, _cache.Table);
        });
    }

    /// <inheritdoc/>
    public bool Publishes(RepositoryFamily family, string identity, Core.RepositoryEntryContext specifier)
    {
        using var _ = _cache.Edition.At(specifier);
        return _cache.ByName(family, identity) is not null;
    }

    /// <inheritdoc/>
    public string? IdentityOfWord(RepositoryFamily family, string word, Core.RepositoryEntryContext specifier)
    {
        using var _ = _cache.Edition.At(specifier);
        return _cache.ByWord(family, word, otherThan: null) is [var hit, ..] ? hit.Record.ExternalizedName : null;
    }

    /// <inheritdoc/>
    public (string Identity, string Description)? ShadowOfWord(RepositoryFamily family, string word, string otherThan) =>
        _cache.ByWord(family, word, otherThan) is [var hit, ..]
            ? (hit.Record.ExternalizedName, hit.Origin.Describe(RepositoryIndexCache.KindWord(family))) : null;

    /// <inheritdoc/>
    public bool Refused(string identity, string? word, bool isInterface) =>
        RefusedIn(isInterface ? RepositoryFamily.Interface : RepositoryFamily.Class, identity, word)
        || RefusedIn(isInterface ? RepositoryFamily.ParameterizedInterface : RepositoryFamily.ParameterizedClass, identity, word);

    /// <summary>A question by name, one by word, or the import of the identity the word gave drew a finding.</summary>
    private bool RefusedIn(RepositoryFamily family, string identity, string? word) =>
        _cache.Refused(family, word, identity)
        || word is not null && _cache.ByWord(family, word, otherThan: null) is [var hit, ..] && _cache.RefusedByName(family, hit.Record.ExternalizedName);

    /// <inheritdoc/>
    public string Searched(string identity, bool isInterface) =>
        _cache.Searched(isInterface ? RepositoryFamily.Interface : RepositoryFamily.Class, identity);

    /// <inheritdoc/>
    public ImportedSkeleton? Skeleton(string identity, bool isInterface)
    {
        if (_cache.ByName(isInterface ? RepositoryFamily.ParameterizedInterface : RepositoryFamily.ParameterizedClass, identity) is not { } hit) return null;
        return new ImportedSkeleton(hit.Record.Skeleton!, new ImportedFrom(hit.Origin.Path, hit.Origin.Mvid, "", hit.Origin.AssemblyName));
    }

    /// <summary>⛔ THE INTERFACE IMPORT (ISO §2023:12.3.8.3 SR9, §2023:12.3.8.4 GR9; DESIGN-external-repository §10.6): the twin of
    /// <see cref="Class"/> — <c>[CobolUnit(Kind = Interface)]</c> on the public CLR interface, its INHERITS list resolved by identity
    /// (transitively), one prototype per recorded method over the decoded forest.</summary>
    public ImportedInterface? Interface(string identity, OoClassTable table, Core.RepositoryEntryContext? specifier)
    {
        using var _ = _cache.Edition.At(specifier);
        if (Locate(RepositoryFamily.Interface, identity, table) is not { } located) return null;
        var (hit, module) = located;
        var symbol = new OoInterfaceSymbol(OoClassTable.ImportedInterfaceKey(identity),
            NamingConvention.ImportedTypeName(module, hit.Record.Class!.ClrName), OoSymbolOrigin.Imported)
        {
            Imported = new ImportedFrom(hit.Origin.Path, hit.Origin.Mvid, module.ClrName, hit.Origin.AssemblyName),
            ExternalizedName = hit.Record.ExternalizedName,
            Record = hit.Record,
        };
        return new ImportedInterface(symbol, () =>
        {
            using var _ = _cache.Edition.At(specifier);   // what completing it finds, its superclass's entry included, stands at the entry that asked
            Complete(symbol, hit, _cache.Table);
        });
    }

    /// <summary>The first entry of the search space publishing the class or interface <paramref name="identity"/> (§2023:8.6) and the
    /// namespace its types live in (the registrar type's, §2023:4.5): null — with the finding reported and the question remembered as
    /// refused — when nothing answers, the entry names no registrar (REPO-4), or its namespace is another needed module's or this
    /// compilation's own (REPO-6).</summary>
    private (RepositoryIndexCache.Hit Hit, ModuleNamespace Module)? Locate(RepositoryFamily family, string identity, OoClassTable table)
    {
        _cache.UseClassTable(table);
        if (_cache.ByName(family, identity) is not { } hit) return null;
        string kind = RepositoryIndexCache.KindWord(family);
        if (ModuleNamespace.OfRegistrar(hit.Registrar) is not { } module)
        {
            _cache.Edition.Error(DiagnosticCatalog.RepositoryEntryMalformed,
                $"the repository entry '{hit.Origin.Path}' publishes the {kind} \"{hit.Record.ExternalizedName}\" and names no registrar type, "
                + "so the namespace its types live in is unknown (ISO §2023:8.13)");
            _cache.Refuse(family, identity);
            return null;
        }
        if (NamespaceCollision(hit, module) is { } collision)
        {
            _cache.Edition.Error(DiagnosticCatalog.RepositoryAssemblyNamespaceCollision,
                $"the repository entry '{hit.Origin.Path}' publishes the {kind} \"{hit.Record.ExternalizedName}\" in the namespace "
                + $"{module.ClrName}, which {collision}; one assembly simple name names one assembly per load context (ISO §2023:8.13)");
            _cache.Refuse(family, identity);
            return null;
        }
        return (hit, module);
    }

    /// <summary>What the other module or this compilation's own output already holds that <paramref name="module"/> collides with
    /// (REPO-6), or null.</summary>
    private string? NamespaceCollision(RepositoryIndexCache.Hit hit, ModuleNamespace module)
    {
        foreach (var from in _cache.Table.ImportedClasses.Select(c => c.Imported!).Concat(_cache.Table.ImportedInterfaces.Select(i => i.Imported!)))
            if (from.ClrNamespace == module.ClrName && from.Mvid != hit.Origin.Mvid)
                return $"the entry '{from.AssemblyFile}' (another build) already holds";
        if (_cache.Space.OutputAssemblyName is { } output && CsNames.ModuleNamespaceOf(output).ClrName == module.ClrName)
            return "this compilation's own output assembly holds";
        return null;
    }

    /// <summary>The second half of the import: the superclass and the implemented interfaces by identity, the methods over the
    /// decoded forest, the overrides.</summary>
    private void Complete(OoClassSymbol symbol, RepositoryIndexCache.Hit hit, OoClassTable table)
    {
        var facts = hit.Record.Class!;
        string what = $"the repository entry '{hit.Origin.Path}', class \"{hit.Record.ExternalizedName}\", names";
        // Every superclass, in INHERITS order, so the imported class's lineage is the one its module resolved methods by
        // (§2002:9.3.5 GRL2.2); a carried class is referenced through its class interfaces.
        foreach (var identity in facts.Superclasses)
            if (table.Names.ImportClass(identity) is { } superclass) symbol.AddSuperclass(superclass);
            else _cache.Unanswered($"{what} a superclass", isInterface: false, identity);
        // The class of its lineage the imported class's type derives from, so its copies are where its module emitted them. Each superclass import completed its own lineage before it returned, so the lineage is whole here unless a
        // superclass went unanswered, which is reported above. A resolved class keeps its own spelling of its externalized name (a
        // class of this group as written), so the two are compared by the mapping rule, the Annex C fold (§2023:8.3.2.2;
        // ExternalizedNames.Same), never ordinally.
        if (facts.EmittedBase is { } emittedBase)
        {
            if (symbol.Lineage().Skip(1).FirstOrDefault(c => ExternalizedNames.Same(c.ExternalizedName, emittedBase)) is { } derived)
                symbol.DeriveFrom(derived);
            else if (symbol.Superclasses.Count == facts.Superclasses.Count)
                _cache.Edition.Error(DiagnosticCatalog.RepositoryEntryMalformed,
                    $"{what} \"{emittedBase}\" as the class its type derives from, which is no class it inherits (ISO §2023:8.13)");
        }
        // The searches whose answer depends on the runtime class, so a subclass here asks §2023:8.4.3.8.4 GR3 of them.
        foreach (var name in facts.SuperSearches) symbol.RecordUnqualifiedSuperSearch(new ExternalizedMethodName(name), factory: false);
        foreach (var name in facts.FactorySuperSearches) symbol.RecordUnqualifiedSuperSearch(new ExternalizedMethodName(name), factory: true);
        Implemented(symbol.Implements, facts.Implements);
        Implemented(symbol.FactoryImplements, facts.FactoryImplements);
        if (_cache.Decode(hit.Origin.Path, hit.Record, report: true) is not { } decoded) return;
        foreach (var dm in decoded.Methods)
        {
            var m = MethodOf(symbol, dm, what);
            if (!(dm.Record.IsFactory ? symbol.TryAddFactoryMethod(m) : symbol.TryAddMethod(m)))
                _cache.Edition.Error(DiagnosticCatalog.RepositoryEntryMalformed,
                    $"{hit.Origin.Path}: the class \"{hit.Record.ExternalizedName}\" records two {(dm.Record.IsFactory ? "factory " : "")}methods "
                    + $"externalized \"{m.ExternalizedName}\" (ISO §2023:8.13)");
            else if (dm.Record.Override)
                m.OverrideOf = MethodRoster.Of(symbol, dm.Record.IsFactory).FindInherited(m.RosterKey);
        }

        void Implemented(List<OoInterfaceSymbol> into, RecordList<string> identities)
        {
            foreach (var identity in identities)
                if (table.Names.ImportInterface(identity) is { } iface) into.Add(iface);
                else _cache.Unanswered($"{what} an implemented interface", isInterface: true, identity);
        }
    }

    /// <summary>The second half of an interface import: the interfaces it INHERITS by identity (a record's <c>Implements</c> is an
    /// interface's INHERITS list, ISO §2023:11.6.2) and its method prototypes over the decoded forest.</summary>
    private void Complete(OoInterfaceSymbol symbol, RepositoryIndexCache.Hit hit, OoClassTable table)
    {
        var facts = hit.Record.Class!;
        string what = $"the repository entry '{hit.Origin.Path}', interface \"{hit.Record.ExternalizedName}\", names";
        foreach (var identity in facts.Implements)
            if (table.Names.ImportInterface(identity) is { } inherited) symbol.Inherits.Add(inherited);
            else _cache.Unanswered($"{what} an inherited interface", isInterface: true, identity);
        if (_cache.Decode(hit.Origin.Path, hit.Record, report: true) is not { } decoded) return;
        foreach (var dm in decoded.Methods)
        {
            var proto = MethodOf(owner: null, dm, what);
            if (!symbol.TryAddPrototype(proto))
                _cache.Edition.Error(DiagnosticCatalog.RepositoryEntryMalformed,
                    $"{hit.Origin.Path}: the interface \"{hit.Record.ExternalizedName}\" records two methods externalized "
                    + $"\"{proto.ExternalizedName}\" (ISO §2023:8.13)");
        }
    }

    /// <summary>One recorded method as a symbol of the importing group (§2023:10.1): its signature is the decoded forest's, exactly the
    /// shape <c>OoStandardClasses</c> gives the standard class's methods, so every consumer that reads a method's signature —
    /// override conformance, the activation descriptions, the universal dispatch — reads it as it reads a method written in COBOL.
    /// An accessor is rostered under the pinned name its record carries (§2023:11.7.4 GR1a); its externalized name is its property's.</summary>
    private OoMethodSymbol MethodOf(OoClassSymbol? owner, DecodedMethod dm, string what)
    {
        var r = dm.Record;
        char accessor = RepositoryVocabulary.AccessorMark(r.Accessor);
        var m = new OoMethodSymbol(r.Name, hasUsing: dm.Formals.Count > 0, hasReturning: dm.Returning is not null, OoSymbolOrigin.Imported)
        {
            ClrName = r.ClrName, Owner = owner!, IsFactory = r.IsFactory, HasOverride = r.Override, IsFinal = r.Final,
            Accessor = accessor, PropertyName = r.PropertyName,
            ExternalizedName = accessor == '\0' ? r.ExternalizedName : r.Name,
        };
        var binding = new OoMethodBinding { Returning = dm.Returning };
        foreach (var f in dm.Formals)
            binding.Formals.Add(new OoFormal(f.Item, f.Position, binding.FormalName(f.Item, f.Position), f.Optional, f.ByValue, f.CarrierResident));
        m.Binding = binding;
        Passes.StorageFormPass.ClassifyImportedMethod(m);
        foreach (var raised in r.Raising)
        {
            var kind = RepositoryVocabulary.FromPersisted(raised.Kind);
            switch (kind)
            {
                case RaisingTargetKind.ExceptionName:
                    m.Raising.Add(RaisingTarget.OfException(raised.Identity));
                    break;
                case RaisingTargetKind.ObjectClass:
                    if (_cache.Table.Names.ImportClass(raised.Identity) is { } cls) m.Raising.Add(RaisingTarget.Of(cls, raised.Factory));
                    else _cache.Unanswered($"{what} RAISING", isInterface: false, raised.Identity);
                    break;
                case RaisingTargetKind.Interface:
                    if (_cache.Table.Names.ImportInterface(raised.Identity) is { } iface) m.Raising.Add(RaisingTarget.Of(iface));
                    else _cache.Unanswered($"{what} RAISING", isInterface: true, raised.Identity);
                    break;
                default:
                    throw new UnreachableException($"RaisingTargetKind.{kind} has no import arm");
            }
        }
        return m;
    }
}
