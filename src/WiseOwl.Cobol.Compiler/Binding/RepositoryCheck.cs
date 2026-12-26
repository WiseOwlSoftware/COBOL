// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ <c>--repository-check</c>: ISO §2023:8.13's "mechanism that allows the user to specify whether to flag differences in
/// prototypes and definitions in the compilation group from the information in the external repository"
/// (DESIGN-external-repository §9.2; §2002:8.13 and §2014:8.13 state the same mechanism). Every outermost program or function —
/// definition or prototype — and every class and interface definition of the group is compared, over the decoded record, against
/// <list type="number">
/// <item>(a) the PREVIOUS BUILD OF THIS OUTPUT — the file callers were compiled against, read once before the new build
///   replaces it (§7.5); one of another schema, runtime major or call ABI is REPO-12 and is not compared; and</item>
/// <item>(b) every entry of the search space that publishes a unit of the same externalized name
///   (<see cref="RepositoryIndexCache.Publishing"/>), whether or not a specifier of the group names it: a definition that differs from a
///   published prototype, a prototype that differs from a published definition, a definition of a name another output publishes.</item>
/// </list>
/// What is compared is the information the clause lists that decides what a caller compiled against: the parameters and the returning
/// item of a program, a function and each method, by the ONE signature comparison (<see cref="PrototypeSignatures.FirstDifference"/>), the
/// unit's other signature facts (<see cref="UnitSignatureFacts"/>), each method's RAISING phrase, and a class's or an interface's FINAL phrase, superclasses, interfaces and methods (its object properties are
/// methods: their accessors). "The type of the source unit - program, function, class, or interface" is information of the clause too, so
/// an entry of another kind than the group's unit of its name is a difference, whatever else it records: "all instances of a given name that
/// is externalized to the operating environment shall identify the same kind of entity or item" (§2023:8.3.2.2). An expansion's own staleness is <see cref="ExpansionPlacementPass"/>'s.
/// <para>A difference is REPO-9, a WARNING: a signature change is a normal event, this compilation is the update, and §2023:10.6.2
/// SR2 / SR3's "shall" is scoped to one compilation group. The cost is one prefetched read of the previous output when it
/// exists, one listing of the search space, and the records of the entries that publish a compared name (§16).</para>
/// </summary>
internal static class RepositoryCheck
{
    /// <summary>One source unit of the group the check compares. <paramref name="Difference"/> says where a decoded record of the same
    /// unit first differs from it, or null when it does not.</summary>
    private sealed record Subject(RepositoryFamily Family, string ExternalizedName, string Described, ParserRuleContext At,
        Func<RepositoryRecord, DecodedRecord, string?> Difference);

    /// <summary>Compare the group's units against the information the external repository holds for them.</summary>
    /// <param name="units">The group's programs, functions and prototypes.</param>
    /// <param name="classes">The classes the group compiles.</param>
    /// <param name="table">The group's classes and interfaces.</param>
    /// <param name="sources">Where each unit is written.</param>
    /// <param name="session">The bind.</param>
    public static void Run(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes, OoClassTable table, SourceMap sources, BindSession session)
    {
        var space = session.SearchSpace;
        if (!space.Check) return;
        var subjects = Subjects(units, classes, table, sources, session).ToLookup(s => CobolNames.Fold(s.ExternalizedName));
        if (subjects.Count == 0) return;
        var records = new List<(string Source, RepositoryRecord Record, bool Previous)>();
        // The previous build is the compilation's OWN output path, which the compilation then replaces. A finding against it
        // marks the input record as a repository read, so a result that reports one is never replayed; a result that reports
        // none is replayed only over no previous build or over its own output byte for byte (CompiledProgramCache.TryHit),
        // where a cold compile reports none either.
        if (space.OutputPath is { } output && File.Exists(output))   // not a compilation input: the compilation's own output, see above
            records.AddRange(PreviousBuild(Path.GetFullPath(output), session).Select(r => ($"the previous build '{Path.GetFullPath(output)}'", r, true)));
        records.AddRange(session.Repository.External
            .Publishing(row => FamilyOf(row.Kind) is not null && subjects.Contains(CobolNames.Fold(row.ExternalizedName)))
            .Select(e => ($"the repository entry '{e.Path}'", e.Record, false)));

        // What the records describe is compared, never joined to the group's types (a signature identity is a function of
        // the signature alone, so a decoded pointer and a group pointer of one signature compare equal, DESIGN-external-repository §6.4).
        foreach (var (source, record, previous) in records)
        {
            if (FamilyOf(record.Kind) is not { } family) continue;
            foreach (var subject in subjects[CobolNames.Fold(record.ExternalizedName)])
            {
                string? difference = subject.Family == family
                    ? Decode(record, session) is { } decoded ? subject.Difference(record, decoded) : null
                    : $"the type of the source unit (there {Described(family)})";
                if (difference is null) continue;
                if (previous) space.Inputs.RecordRepositoryRead();
                using var _ = session.Edition.At(subject.At);
                session.Edition.Warning(DiagnosticCatalog.RepositorySignatureDiffers,
                    $"{subject.Described} AS \"{subject.ExternalizedName}\" differs from "
                    + $"{(record.Kind is RepositoryUnitKind.ProgramPrototype or RepositoryUnitKind.FunctionPrototype ? "the prototype" : "the definition")} "
                    + $"{source} records, first in {difference}: "
                    + (family == subject.Family && family is RepositoryFamily.Program or RepositoryFamily.Function
                        ? "callers compiled against that entry are checked at run time "
                          + $"by {session.Edition.Edition.CiteRuleFrom2002("§2002:14.8.4.3 GR3d", "§2023:14.9.4.4 GR3d", y2014: "§2014:14.9.4.3 GR3d")} when checking is enabled in both, and adopt the arguments positionally otherwise; recompile them"
                        : "recompile the source units compiled against that entry")
                    + " (ISO §2023:8.13; --repository-check off does not compare)");
            }
        }
    }

    private static string Described(RepositoryFamily family) => family switch
    {
        RepositoryFamily.Program => "a program",
        RepositoryFamily.Function => "a function",
        RepositoryFamily.Class => "a class",
        _ => "an interface",
    };

    /// <summary>The units of the group the check compares. A class or an interface is read through the record the
    /// group would publish (<see cref="RepositoryCodec"/>), which is never written over a tree the binder refused: a group with an error
    /// compares its programs and functions only, without their RAISING phrases.</summary>
    private static IEnumerable<Subject> Subjects(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes, OoClassTable table,
        SourceMap sources, BindSession session)
    {
        bool encodes = !session.Edition.HasErrors;
        foreach (var unit in units.Where(u => u.Parent is null))
            yield return new Subject(unit.IsFunction ? RepositoryFamily.Function : RepositoryFamily.Program, unit.ExternalizedName,
                $"the {(unit.IsFunction ? "function" : "program")}{(unit.IsPrototype ? " prototype" : "")} {unit.WrittenName}", sources.NameOf(unit),
                (record, decoded) => PrototypeSignatures.FirstDifference(session.Binders.SignatureOf(unit), decoded.Signature)
                    ?? UnitSignatureFacts.FirstDifference(RepositoryCodec.SignatureFactsOf(unit, session.Binders.Of(unit).Data), UnitSignatureFacts.Of(record), raising: encodes));
        if (!encodes) yield break;
        foreach (var cls in classes.Where(c => sources.ExpansionOf(c.Symbol) is null))
            yield return OfRecord(RepositoryFamily.Class, "class", cls.Symbol.Name, cls.Symbol.ExternalizedName, sources.Of(cls.Symbol).classIdParagraph(),
                () => RepositoryCodec.Of(cls, session.Binders.ObjectOf(cls).Data));
        foreach (var iface in table.Interfaces.Where(i => sources.ExpansionOf(i) is null))
            yield return OfRecord(RepositoryFamily.Interface, "interface", iface.Name, iface.ExternalizedName, sources.Of(iface).interfaceName(0),
                () => RepositoryCodec.Of(iface, session.Binders.Interfaces[iface]));

        Subject OfRecord(RepositoryFamily family, string kind, string name, string externalizedName, ParserRuleContext at, Func<RepositoryRecord> encode) =>
            new(family, externalizedName, $"the {kind} {name}", at, (record, decoded) =>
                encode() is var mine && Decode(mine, session) is { } own ? ClassDifference(mine, own, record, decoded) : null);
    }

    /// <summary>Where a class's or an interface's record first differs from another of its name, or null. The CLR names and the
    /// superclass-search facts of a record say how the class was emitted, not what it is, and are not compared.</summary>
    private static string? ClassDifference(RepositoryRecord mine, DecodedRecord own, RepositoryRecord theirs, DecodedRecord decoded)
    {
        var (a, b) = (mine.Class!, theirs.Class!);
        if (a.Final != b.Final) return "the FINAL phrase";
        if (UnitSignatureFacts.FirstDifference(UnitSignatureFacts.Of(mine), UnitSignatureFacts.Of(theirs)) is { } fact) return fact;
        if (!a.Superclasses.Select(CobolNames.Fold).SequenceEqual(b.Superclasses.Select(CobolNames.Fold))) return "the superclasses";
        if (!SameNames(a.Implements, b.Implements))
            return mine.Kind is RepositoryUnitKind.Interface ? "the inherited interfaces" : "the interfaces the object implements";
        if (!SameNames(a.FactoryImplements, b.FactoryImplements)) return "the interfaces the factory object implements";
        // A method's identity is its externalized name in its half of the class, an accessor's its property's name and direction. Two
        // methods of one identity pair in the order they are written.
        var (ownMethods, theirMethods) = (own.Methods.ToLookup(IdentityOf), decoded.Methods.ToLookup(IdentityOf));
        foreach (var identity in ownMethods.Select(g => g.Key).Union(theirMethods.Select(g => g.Key)))
        {
            var (left, right) = (ownMethods[identity].ToList(), theirMethods[identity].ToList());
            string what = Described((left.Count > 0 ? left : right)[0].Record);
            if (left.Count != right.Count) return $"the presence of {what}";
            foreach (var (m, n) in left.Zip(right))
                if ((m.Record.Final != n.Record.Final ? "the FINAL phrase" : PrototypeSignatures.FirstDifference(m.Signature, n.Signature)
                        ?? (UnitSignatureFacts.RaisingDiffers(m.Record.Raising, n.Record.Raising) ? "the RAISING phrase" : null)) is { } difference)
                    return $"{difference} of {what}";
        }
        return null;

        static bool SameNames(IEnumerable<string> x, IEnumerable<string> y) => x.Select(CobolNames.Fold).ToHashSet().SetEquals(y.Select(CobolNames.Fold));

        static (bool, RepositoryAccessor, string) IdentityOf(DecodedMethod m) =>
            (m.Record.IsFactory, m.Record.Accessor, CobolNames.Fold(m.Record.ExternalizedName));

        static string Described(MethodRecord m) => (m.IsFactory ? "the factory " : "the ") + m.Accessor switch
        {
            RepositoryAccessor.Get => "GET accessor of the property ",
            RepositoryAccessor.Set => "SET accessor of the property ",
            _ => "method ",
        } + $"\"{m.ExternalizedName}\"";
    }

    /// <summary>The kind of unit an index row or a record describes, a definition and its prototype alike, or null for a kind the check
    /// does not compare: an expansion and a parameterized definition (§10.5).</summary>
    private static RepositoryFamily? FamilyOf(RepositoryUnitKind kind) => kind switch
    {
        RepositoryUnitKind.Program or RepositoryUnitKind.ProgramPrototype => RepositoryFamily.Program,
        RepositoryUnitKind.Function or RepositoryUnitKind.FunctionPrototype => RepositoryFamily.Function,
        RepositoryUnitKind.Class => RepositoryFamily.Class,
        RepositoryUnitKind.Interface => RepositoryFamily.Interface,
        _ => null,
    };

    /// <summary>The record bound for comparison, no class it names imported; null for one the codec cannot rebuild (the resolver's REPO-5
    /// names an entry it uses; this one is only compared).</summary>
    private static DecodedRecord? Decode(RepositoryRecord record, BindSession session)
    {
        try { return RepositoryCodec.Decode(record, RepositoryCodec.Names(record, session.OoClasses, [], import: false)); }
        catch (RepositoryRecordException) { return null; }
    }

    /// <summary>The previous build's records, or none: a file that is no WiseOwl COBOL module or carries
    /// no signatures has nothing to compare; one of another schema, runtime major or call ABI is REPO-12.</summary>
    private static IReadOnlyList<RepositoryRecord> PreviousBuild(string output, BindSession session)
    {
        RepositoryIndexOutcome opened;
        try { opened = RepositoryIndex.Open(output); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return []; }
        if (opened.Index is not { } index) return [];
        using (index)
        {
            if (RepositoryCompatibility.Skew(index.SchemaVersion, index.RuntimeVersion, index.CallAbi) is { } skew)
            {
                session.SearchSpace.Inputs.RecordRepositoryRead();
                session.Edition.Warning(DiagnosticCatalog.RepositoryPreviousBuildSkew,
                    $"the previous build '{output}' is not compared with this compilation: {skew} (ISO §2023:8.13)");
                return [];
            }
            var outcome = RepositoryReader.Read(index);
            return outcome.Failure is RepositoryReadFailure.None ? outcome.Records : [];
        }
    }
}
