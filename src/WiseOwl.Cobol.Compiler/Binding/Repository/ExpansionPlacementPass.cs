// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

using Core = CobolParserCore;

/// <summary>
/// ⛔ WHAT THE GROUP PUBLISHES FOR PARAMETERIZED DEFINITIONS, AND WHERE EACH EXPANSION OF ONE LIVES (ISO §2023:9.3.12, §2023:9.3.13;
/// DESIGN-external-repository §10.5). It runs once the group is bound — a class's record is its surface, which exists only
/// then — and does three things in order: it states each skeleton the group writes (its source, formals, the identity every specifier of
/// its own REPOSITORY paragraph stands for, and the <see cref="CompileState"/> it was compiled under); it computes each expansion's
/// <see cref="ExpansionKey"/> from the records of everything the expansion names; and it places the expansion:
/// <list type="number">
/// <item><b>Import before expand.</b> An expansion of its name and key that the search space already holds is the class: the group
/// emits nothing for its own copy and names the existing types (the copy it bound is the same text over the same surfaces, which is
/// what the key says) — provided it was made over the assemblies THIS compilation's classes live in, which the key does not say
/// (it hashes a class's record, not its home): the <see cref="ExpansionIdentity.Homes"/> it recorded equal this compilation's. The home of
/// a class written here is this group's own output — a reference cycle the CLR and Roslyn accept when a later build imports it — and of an
/// imported class the assembly it came from.</item>
/// <item><b>Otherwise (a) an assembly of its own</b> when its code names no class or interface of THIS group — every actual and every
/// resolution lies outside it: the driver compiles the expansion's text under the skeleton's recorded state into
/// <c>&lt;externalized name&gt;.dll</c> beside the output; <b>or (b) this group's assembly</b>, because an assembly of its own would need
/// the group's NEW assembly, or because that file holds the same expansion compiled against other assemblies.</item>
/// <item><b>A stale expansion</b> — the same name and the same definition and actuals under another key — is never imported: it is named
/// by REPO-9 with the first component of its key that changed and every assembly of the search space that references it, and replaced.</item>
/// </list>
/// </summary>
internal static class ExpansionPlacementPass
{
    public static ExpansionPlacements Run(OoClassTable table, SourceElementScopes elements, SourceMap sources, IReadOnlyList<OoClassUnit> classes,
        ElementBinders binders, RepositoryIndexCache repository, EditionContext edition,
        CompileInputs inputs, ExpansionIdentity? publishAs)
    {
        var expansionFiles = new ExpansionFileInspector(repository);
        // The compilation of an expansion's own assembly: its text is the expansion's, so the one class or interface it defines IS the
        // expansion the parent asked for, published under the identity and key the parent computed.
        if (publishAs is not null)
        {
            var only = new ExpansionPlacement(publishAs, ExpansionWhere.InGroup);
            return (classes.Count, table.Interfaces.Count) switch
            {
                (1, 0) => new ExpansionPlacements(new Dictionary<ClrTypeName, ExpansionPlacement> { [new(classes[0].Symbol.ClrName)] = only }, []),
                (0, 1) => new ExpansionPlacements(new Dictionary<ClrTypeName, ExpansionPlacement> { [new(table.Interfaces[0].ClrName)] = only }, []),
                _ => ExpansionPlacements.None,
            };
        }
        if (table.Skeletons.Count == 0 && !classes.Any(c => sources.ExpansionOf(c.Symbol) is not null) && !table.Interfaces.Any(i => sources.ExpansionOf(i) is not null))
            return ExpansionPlacements.None;

        var records = new Dictionary<object, RepositoryRecord>(ReferenceEqualityComparer.Instance);
        RepositoryRecord RecordOf(object symbol)
        {
            if (records.TryGetValue(symbol, out var known)) return known;
            return records[symbol] = symbol switch
            {
                OoClassSymbol c => ClassRecordOf(classes.First(u => ReferenceEquals(u.Symbol, c))),
                OoInterfaceSymbol i => RepositoryCodec.Of(i, binders.Interfaces[i]),
                _ => throw new InvalidOperationException($"{symbol.GetType().Name} is no class or interface"),
            };
        }
        RepositoryRecord ClassRecordOf(OoClassUnit cls) => RepositoryCodec.Of(cls, binders.ObjectOf(cls).Data);

        // What a class or interface a specifier or an actual names contributes to a key: its identity and its record.
        ExpansionKey.Named NamedBy(Core.RepositoryEntryContext specifier)
        {
            var (cls, iface) = table.Names.ResolveSpecifier(specifier);
            return cls is not null ? NamedOf(cls)
                : iface is not null ? NamedOfInterface(iface)
                : new ExpansionKey.Named(CarriedDefinitions.WrittenIdentity(elements, specifier), null);
        }
        ExpansionKey.Named NamedOf(OoClassSymbol c) =>
            c.Origin switch
            {
                OoSymbolOrigin.Standard => new(c.ExternalizedName, null),
                OoSymbolOrigin.Imported => new(c.ExternalizedName, c.Record),
                _ => new(c.ExternalizedName, RecordOf(c)),
            };
        ExpansionKey.Named NamedOfInterface(OoInterfaceSymbol i) =>
            i.Origin switch
            {
                OoSymbolOrigin.Standard => new(i.ExternalizedName, null),
                OoSymbolOrigin.Imported => new(i.ExternalizedName, i.Record),
                _ => new(i.ExternalizedName, RecordOf(i)),
            };

        ResolutionRecord Resolution(Core.RepositoryEntryContext specifier) => CarriedDefinitions.Resolution(table, elements, specifier);

        var skeletons = table.Skeletons.Select(source => new PublishedSkeleton(source.Name, source.Identity, source.IsInterface,
            CsNames.WordIdentifier(source.Name), source.ToRecord(Resolution))).ToList();

        var placements = new Dictionary<object, ExpansionPlacement>(ReferenceEqualityComparer.Instance);
        var order = new List<ExpansionToWrite>();
        var inProgress = new HashSet<object>(ReferenceEqualityComparer.Instance);
        var reportedStale = new HashSet<Guid>();
        foreach (object symbol in classes.Select(c => (object)c.Symbol).Concat(table.Interfaces))
            Place(symbol);
        return new ExpansionPlacements(placements.ToDictionary(e => new ClrTypeName(LocalNameOf(e.Key)), e => e.Value), skeletons) { ToWrite = order };

        // One expansion's placement, after the placement of every expansion it names (an actual may itself be an expansion).
        ExpansionPlacement? Place(object symbol)
        {
            var origin = symbol is OoClassSymbol cs ? sources.ExpansionOf(cs) : sources.ExpansionOf((OoInterfaceSymbol)symbol);
            if (origin is null) return null;
            if (placements.TryGetValue(symbol, out var done)) return done;
            if (!inProgress.Add(symbol)) return null;   // an expansion that names itself: its text is refused elsewhere

            var skeleton = origin.Skeleton.ToRecord(Resolution);
            var resolutionEntries = origin.Skeleton.ResolutionEntries;
            var paragraph = ((Core.RepositoryParagraphContext)origin.Entry.Parent).repositoryEntry();
            var actualEntries = origin.ActualWords
                .Select(w => RepositoryScope.SpecifierDeclaring(paragraph, w)
                    ?? throw new InvalidOperationException($"no specifier of the paragraph declares '{w}'")).ToList();
            bool namesGroup = false;
            foreach (var entry in resolutionEntries.Concat(actualEntries))
            {
                var (c, i) = table.Names.ResolveSpecifier(entry);
                object? named = c is not null ? c : i;
                if (named is OoClassSymbol { Origin: OoSymbolOrigin.Source } or OoInterfaceSymbol { Origin: OoSymbolOrigin.Source })
                    namesGroup |= Place(named) is not { Where: ExpansionWhere.Imported or ExpansionWhere.OwnAssembly };
            }
            var resolutions = resolutionEntries.Select(NamedBy).ToList();
            var actuals = actualEntries.Select(NamedBy).ToList();
            var (key, parts) = ExpansionKey.Of(origin.Skeleton.Identity, skeleton, resolutions, actuals);
            string externalized = symbol is OoClassSymbol c0 ? c0.ExternalizedName : ((OoInterfaceSymbol)symbol).ExternalizedName;
            // The assemblies the classes it names live in (each resolution, then each actual), which its code is compiled against: the key
            // hashes a class's record, not its home, so an existing expansion serves this compilation only if it was made over these very
            // homes (ISO §2023:9.3.12: the expansion is the class it would have been here).
            var homes = new RecordList<string>([.. resolutionEntries.Concat(actualEntries).Select(entry =>
            {
                var (c, i) = table.Names.ResolveSpecifier(entry);
                return HomeOf(c, i, c is not null ? c : i) ?? "";
            })]);
            var identity = new ExpansionIdentity(origin.Skeleton.Identity, new RecordList<string>([.. actuals.Select(a => a.Identity)]), key,
                new RecordList<string>([.. parts]), homes, OwnAssembly: false);
            string mine = ExpansionKey.SurfaceText(RecordOf(symbol));

            // Import before expand; a stale copy is named and replaced; a same-name expansion of another definition or other actuals is
            // another class under the same name, which §2023:9.3.12 forbids to share a run unit. It is an ERROR where the two classes will
            // necessarily share one: the other lives in an assembly this group references, or is the file placement (a) would overwrite.
            ExpansionPlacement? placement = null;
            // The file placement (a) writes, beside the output; a bind with no output writes no assembly, so it has none (the expansion is
            // in the group, as when its code names the group).
            string? target = expansionFiles.OutputDirectory is { } outputDirectory
                ? Path.Combine(outputDirectory, ExternalizedNames.Form(externalized) + ".dll") : null;
            var referenced = new HashSet<string>(StringComparer.OrdinalIgnoreCase);   // not a COBOL word: file paths
            if (origin.Skeleton.From is { } definedIn) referenced.Add(definedIn.AssemblyFile);
            foreach (var entry in resolutionEntries.Concat(actualEntries))
            {
                var (c, i) = table.Names.ResolveSpecifier(entry);
                if ((c?.Imported ?? i?.Imported) is { } importedFrom) referenced.Add(importedFrom.AssemblyFile);
                object? named = c is not null ? c : i;
                if (named is not null && placements.GetValueOrDefault(named) is { HoldingFile: { } held }) referenced.Add(held);
            }
            bool OnTarget(ExpansionFileInspector.PublishedExpansion other) => target is not null &&
                string.Equals(Path.GetFullPath(other.From.AssemblyFile), Path.GetFullPath(target), StringComparison.OrdinalIgnoreCase);   // not a COBOL word: file paths
            bool targetHeldElsewhere = false;   // the file placement (a) would write holds this very expansion, compiled against other assemblies
            foreach (var other in expansionFiles.ExpansionsNamed(externalized))
            {
                var theirs = other.Identity;
                bool sameTriple = ExternalizedNames.Same(theirs.DefinitionIdentity, identity.DefinitionIdentity)
                    && theirs.ActualIdentities.SequenceEqual(identity.ActualIdentities, ExternalizedNames.Comparer);
                bool sameClass = sameTriple && theirs.Key == key && ExpansionKey.SurfaceText(other.Record) == mine;
                if (sameClass && theirs.Homes.SequenceEqual(homes, StringComparer.OrdinalIgnoreCase))   // not a COBOL word: assembly simple names
                    placement ??= new ExpansionPlacement(identity, ExpansionWhere.Imported, other.From.AssemblyFile, other.From.ClrNamespace,
                        TypesOf(symbol, other.Record.Class!.ClrName));
                else if (sameClass)
                    // The same class over the same published surfaces, but made over ANOTHER assembly's classes than the ones this
                    // compilation names (or by a compiler that recorded no homes): importing it would type this compilation's callers with classes it does not hold (CS0012, or a type
                    // no argument of this compilation converts to). It is no stale copy and no other class, so nothing is reported; this
                    // compilation makes its own, and never over the file that holds that one.
                    targetHeldElsewhere |= OnTarget(other);
                else if (sameTriple)
                {
                    if (reportedStale.Add(other.From.Mvid)) ReportStale(origin, externalized, other, identity, theirs.Key == key);
                }
                else ReportSameName(symbol, origin, externalized, other, shallNot: referenced.Contains(other.From.AssemblyFile)
                    || (!namesGroup && OnTarget(other)));
            }
            if (placement is null)
            {
                if (!namesGroup && !targetHeldElsewhere && target is not null) placement = WillWrite(symbol, origin, externalized, identity, target);
                else
                {
                    if (origin.Skeleton.From is not null && !origin.Skeleton.State.BindsAs(inputs.At(origin.Entry.Start.Line)))
                        ReportForeignState(symbol, origin, externalized, namesGroup
                            ? "its code names a class or interface of this compilation group, which an assembly of its own cannot reference"
                            : target is null ? "this compilation writes no assembly, so the expansion can have none of its own"
                            : $"the file '{target}' it would be written to holds the same expansion compiled against other assemblies than this compilation's classes");
                    placement = new ExpansionPlacement(identity, ExpansionWhere.InGroup);
                }
            }
            placements[symbol] = placement;
            // An imported expansion's text was compiled, and its warnings reported, by the compilation that made it; this one compiles
            // nothing of it and binds it only to type its callers, as it reads any class it imports (ISO §2023:9.3.12 "treated in all respects
            // the same as if it were a class that is not a parameterized class"; DiagnosticRegion).
            if (placement.Where is ExpansionWhere.Imported) edition.WithdrawWarningsOf(origin.Region);
            if (placement.Where is ExpansionWhere.OwnAssembly)
                order.Add(new ExpansionToWrite(origin.Text, origin.Skeleton.State, placement,
                    edition.LocationOf(origin.Entry.Start.Line, origin.Entry.Start.Column), origin.Region, origin.ClientWritten));
            inProgress.Remove(symbol);
            return placement;
        }

        // Placement (a): the file <externalized name>.dll beside the output. Whatever is there is replaced only when it is an expansion of
        // this name (stale, REPO-9) or an assembly of another schema or version (REPO-12); anything else is not ours to overwrite.
        ExpansionPlacement WillWrite(object symbol, ExpansionOrigin origin, string externalized, ExpansionIdentity identity, string path)
        {
            string simple = ExternalizedNames.Form(externalized);
            var (state, why) = expansionFiles.StateOfExpansionFile(path, externalized);
            switch (state)
            {
                case ExpansionFileInspector.TargetFile.Skewed:
                    edition.Warning(DiagnosticCatalog.RepositoryPreviousBuildSkew,
                        $"the expansion assembly '{path}' for \"{externalized}\" is replaced: {why} (ISO §2023:8.13)");
                    break;
                case ExpansionFileInspector.TargetFile.Foreign:
                    using (edition.At(origin.Entry))
                        edition.Error(DiagnosticCatalog.ExpandsPhraseInvalid,
                            $"{RepositoryWord(symbol)} '{externalized}' EXPANDS {origin.Skeleton.Name}: the expansion's own "
                            + $"assembly would be '{path}', which {why}; two classes with the same externalized name that are not expansions of one definition "
                            + "with the same actuals shall not share a run unit (ISO §2023:9.3.12, §2023:9.3.13)");
                    break;
            }
            var own = identity with { OwnAssembly = true };
            return new ExpansionPlacement(own, ExpansionWhere.OwnAssembly, path, CsNames.ModuleNamespaceOf(simple).ClrName,
                TypesOf(symbol, LocalNameOf(symbol)));
        }

        void ReportStale(ExpansionOrigin origin, string externalized, ExpansionFileInspector.PublishedExpansion stale, ExpansionIdentity mine,
            bool sameKey)
        {
            string changed = sameKey ? "members" : ExpansionKey.FirstDifference(mine.Parts, stale.Identity.Parts);
            var referencers = expansionFiles.ReferencersOf(stale.From.AssemblyName);
            using var at = edition.At(origin.Entry);
            edition.Warning(DiagnosticCatalog.RepositorySignatureDiffers,
                $"the expansion \"{externalized}\" of {stale.Identity.DefinitionIdentity} USING {string.Join(" ", stale.Identity.ActualIdentities)} in '{stale.From.AssemblyFile}' is stale: "
                + $"its {changed} changed since it was made, so it is not imported and this compilation makes the expansion. "
                + (referencers.Count == 0 ? "No assembly of the search space references it."
                    : $"These were compiled against the earlier class and are its stale callers, to be recompiled: {string.Join(", ", referencers.Select(r => $"'{r}'"))}.")
                + " (ISO §2023:9.3.12, §2023:8.13)");
        }

        // REPO-2 (a warning) for a same-name, different-triple expansion that is merely elsewhere in the search space; COBOL2240 where it
        // is an assembly this group references or the file placement (a) would overwrite with a different class (§2023:9.3.12's "shall not").
        void ReportSameName(object symbol, ExpansionOrigin origin, string externalized, ExpansionFileInspector.PublishedExpansion other,
            bool shallNot)
        {
            using var at = edition.At(origin.Entry);
            string what = $"the expansion \"{externalized}\" in '{other.From.AssemblyFile}' expands {other.Identity.DefinitionIdentity} USING "
                + $"{string.Join(" ", other.Identity.ActualIdentities)}, which is not what this compilation's expansion of that name is: two classes "
                + $"with different actual parameters are not the same class instance and shall not have the same externalized {edition.Edition.ObjectClassName} "
                + "within a run unit (ISO §2023:9.3.12, §2023:9.3.13)";
            if (!shallNot) edition.Warning(DiagnosticCatalog.RepositoryEntryShadowedDiffers, what);
            else
                edition.Error(DiagnosticCatalog.ExpandsPhraseInvalid,
                    $"{RepositoryWord(symbol)} '{externalized}' EXPANDS {origin.Skeleton.Name}: {what}; the two necessarily share a run unit, because that "
                    + "assembly is one this compilation references or the file this expansion would be written to");
        }

        void ReportForeignState(object symbol, ExpansionOrigin origin, string externalized, string whyNotApart)
        {
            using var at = edition.At(origin.Entry);
            edition.Error(DiagnosticCatalog.ExpandsPhraseInvalid,
                $"{RepositoryWord(symbol)} '{externalized}' EXPANDS {origin.Skeleton.Name}: the skeleton was compiled under another compile state than this "
                + $"compilation's, so its expansion must be compiled apart under that state, in an assembly of its own; but {whyNotApart} "
                + $"({edition.Edition.CiteRuleFrom2002("§2002:9.3.12, §2002:12.2.7.3 GR5", "§2023:9.3.12, §2023:12.3.8.4 GR5", y2014: "§2014:9.3.12, §2014:12.3.7.3 GR5")})");
        }

        // The simple name of the assembly the class or interface a specifier names lives in, or null for a class the standard supplies: the
        // assembly it was imported from; else the one that holds the expansion it is; else THIS compilation's output (a class written here).
        string? HomeOf(OoClassSymbol? c, OoInterfaceSymbol? i, object? named) =>
            (c?.Imported ?? i?.Imported) is { } importedFrom ? importedFrom.AssemblyName
            : named is not null && placements.GetValueOrDefault(named) is { HoldingFile: { } held } ? Path.GetFileNameWithoutExtension(held)
            : named is OoClassSymbol { Origin: OoSymbolOrigin.Source } or OoInterfaceSymbol { Origin: OoSymbolOrigin.Source } ? repository.Space.OutputAssemblyName ?? ""
            : null;
    }

    /// <summary>The REPOSITORY entry's leading words for the class or interface <paramref name="symbol"/> an expansion makes.</summary>
    private static string RepositoryWord(object symbol) => symbol is OoInterfaceSymbol ? "REPOSITORY INTERFACE" : "REPOSITORY CLASS";

    private static string LocalNameOf(object symbol) => symbol is OoClassSymbol c ? c.ClrName : ((OoInterfaceSymbol)symbol).ClrName;

    /// <summary>The types of the expansion <paramref name="symbol"/> under the names this module uses and the names they have in the assembly that holds them,
    /// where the class or interface is <paramref name="homeName"/>.</summary>
    private static IReadOnlyList<ExpansionType> TypesOf(object symbol, string homeName) =>
        symbol is OoClassSymbol c ? [.. c.ClrNamesAs(c.ClrName).Zip(c.ClrNamesAs(homeName), (local, home) => new ExpansionType(local, home))]
            : [new ExpansionType(LocalNameOf(symbol), homeName)];

}
