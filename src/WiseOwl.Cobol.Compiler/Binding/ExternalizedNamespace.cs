// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE ONE NAMESPACE OF THE NAMES A COMPILATION GROUP EXTERNALIZES TO THE OPERATING ENVIRONMENT (§2023:8.3.2.2, §2014:8.3.1.1.1,
/// §2002:8.3.1.1.1; COBOL2213). Its population is the clause's own two-item list: "program-names of outermost programs,
/// object-class-names, function-prototype-names, interface-names, method-names, program-prototype-names, property-names, and
/// user-function-names", and the "data-names, file-names, and record-names of items described with the EXTERNAL attribute". A
/// name with an AS phrase enters as the literal's content, any other as the word (<see cref="ExternalizedNames"/>, the mapping
/// rule of DOC-A.1-68); a contained program's name is not externalized and is never here.
/// <para>The clause states two rules over that population. <i>"all instances of a given name that is externalized to the
/// operating environment shall identify the same kind of entity or item"</i> refuses every pair of DIFFERENT kinds
/// (<see cref="ExternalizedKind"/>), method-names and property-names included. <i>"Except for method-names and property-names,
/// when two or more source elements identify something with the same externalized name, they refer to the same instance"</i>
/// refuses a pair of ONE kind that cannot be one instance: two definitions. Two methods of one name, two properties of one name,
/// two descriptions of one EXTERNAL item, and a prototype or REPOSITORY specifier beside the definition it names are no
/// conflict (§2023:10.6.2 SR2 and SR3 legislate for the prototype beside its definition).</para>
/// <para>Only words the group writes take part, because the clause externalizes "user-defined words": the methods of the standard
/// class BASE (New, FactoryObject) and of a class read from the external repository never do, so a class whose source the user
/// does not write makes no program illegal by its own method-names (docs/conformance/3/D-EXTERNALIZED-KINDS.md).</para>
/// </summary>
internal sealed class ExternalizedNamespace(BindSession session)
{
    /// <summary>The kinds of entity or item an externalized name can identify (§2023:8.3.2.2's list, a prototype-name being a name of
    /// the program or function it is a prototype of).</summary>
    private enum ExternalizedKind { Program, Function, Class, Interface, Method, Property, ExternalDataItem, ExternalFile }

    /// <summary>One instance of an externalized name in the group.</summary>
    /// <param name="Kind">What the name identifies.</param>
    /// <param name="Word">The user-defined word that is externalized.</param>
    /// <param name="Name">The externalized name: the key.</param>
    /// <param name="Spelling">How a message names the instance to the user.</param>
    /// <param name="At">Where the word is written.</param>
    /// <param name="IsDefinition">A definition of its own (an outermost program, a function, a class or an interface), which no other
    /// definition can be the same instance as.</param>
    private readonly record struct Instance(ExternalizedKind Kind, string Word, string Name, string Spelling, DiagnosticCursor At,
        bool IsDefinition = false);

    /// <summary>What the group has said of one externalized name so far: the instance a later one is compared with, and the kinds
    /// already reported as not its own.</summary>
    private sealed class Entry(Instance first)
    {
        public Instance First { get; set; } = first;
        public HashSet<ExternalizedKind> Reported { get; } = [];
    }

    /// <summary>Report every externalized name of the group whose instances are of two kinds, or are two definitions. Run once every
    /// unit's and class's data has bound (the EXTERNAL items and the PROPERTY clauses are then known) and before any table of the
    /// group's definitions is built, because each keeps the first definition of a name and drops the second.</summary>
    public void Check(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes)
    {
        var names = new Dictionary<string, Entry>(ExternalizedNames.Comparer);
        foreach (var instance in Instances(units, classes))
        {
            if (!names.TryGetValue(instance.Name, out var entry))
            {
                names.Add(instance.Name, new Entry(instance));
                continue;
            }
            var first = entry.First;
            if (IsReportedByItsWord(first, instance)) continue;
            if (first.Kind != instance.Kind)
            {
                // Every overriding method and every GET and SET pair repeats its name legally, so a name of another kind is
                // reported at its first instance alone.
                if (entry.Reported.Add(instance.Kind)) ReportTwoKinds(first, instance);
            }
            else if (!instance.IsDefinition) continue;
            else if (first.IsDefinition) ReportTwoDefinitions(first, instance);   // the FIRST stays the survivor
            else entry.First = instance;   // the definition a later definition is compared with
        }
    }

    /// <summary>§2023:8.4.6.4 states its own compilation-group uniqueness for object-class-names and interface-names, and the
    /// group tier enforces it on the declared WORD, parameterized definitions included (COBOL0820). What is left for this
    /// namespace is a pair whose words differ and whose externalized names coincide.</summary>
    private static bool IsReportedByItsWord(Instance first, Instance second) =>
        first.Kind is ExternalizedKind.Class or ExternalizedKind.Interface
        && second.Kind is ExternalizedKind.Class or ExternalizedKind.Interface
        && ExternalizedNames.Same(first.Word, second.Word);

    /// <summary>The first sentence: one name, two kinds. A method-name or property-name is refused strictly and, under
    /// <c>--permissive</c>, accepted with a warning: nothing locates a method or a property by a name alone, so the program still has
    /// one meaning. Two kinds the operating environment does locate by name leave it none, so that pair is an error under either.</summary>
    private void ReportTwoKinds(Instance first, Instance second)
    {
        var edition = session.Edition;
        using var _ = edition.At(second.At);
        string message = $"{second.Spelling} and {first.Spelling} both externalize the name '{second.Name}' in this compilation group — "
            + $"{Noun(second.Kind)} and {Noun(first.Kind)} are not the same kind of entity or item ("
            + edition.Edition.Cite("§1985:IV.4.2.2.1.1: \"All user-defined words, except segment-numbers and level-numbers, "
                + "can belong to one and only one of these disjoint sets\"",
                "§2023:8.3.2.2: \"all instances of a given name that is externalized to the operating "
                + "environment shall identify the same kind of entity or item\"",
                y2002: "§2002:8.3.1.1.1: \"all instances of a given name that is externalized to the operating "
                + "environment shall identify the same kind of entity or item\"",
                y2014: "§2014:8.3.1.1.1: \"all instances of a given name that is externalized to the operating "
                + "environment shall identify the same kind of entity or item\"") + ")";
        if (IsMember(first.Kind) || IsMember(second.Kind)) edition.Removed(DiagnosticCatalog.DuplicateExternalizedDefinition.Code, message);
        else edition.Error(DiagnosticCatalog.DuplicateExternalizedDefinition, message);

        static bool IsMember(ExternalizedKind kind) => kind is ExternalizedKind.Method or ExternalizedKind.Property;
    }

    /// <summary>The second sentence: one name, two definitions of one kind.</summary>
    private void ReportTwoDefinitions(Instance first, Instance second)
    {
        var edition = session.Edition;
        using var _ = edition.At(second.At);
        edition.Error(DiagnosticCatalog.DuplicateExternalizedDefinition,
            $"{second.Spelling} and {first.Spelling} both externalize the name '{second.Name}' in this compilation group — "
            + $"two {IdParagraph(second.Kind)} definitions cannot be one instance ("
            + edition.Edition.Cite("§1985:X.1.3.8.1: \"when two programs in a run unit are identically named, at least one of "
                + "those two programs must be directly or indirectly contained within another separately compiled program "
                + "which does not contain the other\"",
                "§2023:8.3.2.2: \"when two or more source elements identify something with the same externalized name, "
                + "they refer to the same instance\"",
                y2002: "§2002:8.3.1.1.1: \"when two or more source elements identify something with the same externalized name, "
                + "they refer to the same instance\"",
                y2014: "§2014:8.3.1.1.1: \"when two or more source elements identify something with the same externalized name, "
                + "they refer to the same instance\"") + ")");
    }

    // ---- the population ------------------------------------------------------------------------------------------------------

    /// <summary>Every instance, the definitions first: a message then names the definition as what the name already identifies.</summary>
    private IEnumerable<Instance> Instances(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes) =>
        Definitions(units).Concat(ExternalItems(units, classes)).Concat(PrototypesAndSpecifiers(units)).Concat(Members());

    /// <summary>The outermost programs, the functions, and the class and interface definitions, a parameterized one included: its name
    /// is an object-class-name or interface-name whether or not anything expands it.</summary>
    private IEnumerable<Instance> Definitions(IReadOnlyList<BoundUnit> units)
    {
        foreach (var u in units)
            if (u is { IsPrototype: false, Parent: null })
                yield return Unit(u, "");
        foreach (var c in session.OoClasses.Classes)
            yield return Definition(ExternalizedKind.Class, c.Name, c.DisplayName, c.ExternalizedName, CursorOf(session.Sources.NameOf(c)));
        foreach (var i in session.OoClasses.Interfaces)
            yield return Definition(ExternalizedKind.Interface, i.Name, i.DisplayName, i.ExternalizedName, CursorOf(session.Sources.NameOf(i)));
        foreach (var s in session.OoClasses.Skeletons)
            if (s.From is null)
                yield return Definition(s.IsInterface ? ExternalizedKind.Interface : ExternalizedKind.Class, s.Name, s.Name, s.Identity, CursorOf(s.Ctx));
    }

    private Instance Unit(BoundUnit unit, string tail) =>
        Definition(unit.IsFunction ? ExternalizedKind.Function : ExternalizedKind.Program, unit.Name, unit.WrittenName, unit.ExternalizedName,
            CursorOf(session.Sources.NameOf(unit)), tail) with { IsDefinition = !unit.IsPrototype };

    private static Instance Definition(ExternalizedKind kind, string word, string written, string externalized, DiagnosticCursor at,
        string tail = "") =>
        new(kind, word, externalized, Spell(IdParagraph(kind), written, word, externalized) + tail, at, IsDefinition: true);

    /// <summary>The EXTERNAL data items, records and files of EVERY source element: a contained program's and a class's (object and
    /// factory halves) included, since the clause names the item, not the unit that holds it. One producer per source element
    /// (<see cref="LinkageBinder.ExternalizedSubjects"/>), the same one its own §2023:13.18.22.3 SR2 screen reads.</summary>
    private IEnumerable<Instance> ExternalItems(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes)
    {
        foreach (var data in units.Where(u => !u.IsPrototype).Select(u => session.Binders.Of(u).Data)
                     .Concat(classes.SelectMany(c => new[] { session.Binders.ObjectOf(c).Data, session.Binders.FactoryOf(c).Data })))
            foreach (var s in data.Linkage.ExternalizedSubjects())
                yield return new Instance(s.Kind == ExternalizedSubjectKind.File ? ExternalizedKind.ExternalFile : ExternalizedKind.ExternalDataItem,
                    s.Name, s.Name, $"EXTERNAL {s.Spelling}", s.At);
    }

    /// <summary>The program and function prototypes, and the REPOSITORY specifiers of every source element: a specifier declares its
    /// word as a class-name, interface-name, program-prototype-name, function-prototype-name or property-name (§2023:12.3.8.4 GR2, GR10,
    /// GR11), and each of those is on the list. An intrinsic-function-name is not, and neither is the formal parameter-name an
    /// unexpanded parameterized definition's specifier declares, which stands for the actual parameter's name.</summary>
    private IEnumerable<Instance> PrototypesAndSpecifiers(IReadOnlyList<BoundUnit> units)
    {
        foreach (var u in units)
            if (u.IsPrototype)
                yield return Unit(u, " IS PROTOTYPE");
        foreach (var (environment, formals) in units.Select(u => (session.Sources.Of(u).environmentDivision(), Formals([])))
                     .Concat(session.OoClasses.ClassDefinitions.Select(c => session.Sources.Of(c))
                         .Select(c => (c.environmentDivision(), Formals(c.classIdParagraph()?.ooParameterName()))))
                     .Concat(session.OoClasses.InterfaceDefinitions.Select(i => session.Sources.Of(i))
                         .Select(i => (i.environmentDivision(), Formals(i.ooParameterName())))))
            foreach (var entry in RepositoryScope.RepositoryEntries(environment))
                if (Specified(entry) is { } specified && !ExpansionNames.IsFormal(formals, specified.Word.GetText()))
                {
                    var (kind, clause, word) = specified;
                    string declared = word.GetText();
                    string externalized = RepositoryScope.ExternalizedLiteralOf(entry, session.CompilationVariables, session.Edition.DialectLevel)
                        ?? declared;
                    yield return new Instance(kind, declared, externalized,
                        Spell($"REPOSITORY {clause}", CobolWordRule.WrittenSpelling(word, declared), declared, externalized), CursorOf(word));
                }

        static IReadOnlyList<Core.OoParameterNameContext> Formals(Core.OoParameterNameContext[]? written) => written ?? [];
    }

    /// <summary>What a REPOSITORY specifier declares, or null for the intrinsic format of a function-specifier.</summary>
    private static (ExternalizedKind Kind, string Clause, ParserRuleContext Word)? Specified(Core.RepositoryEntryContext entry) =>
        entry.className() is { } c ? (ExternalizedKind.Class, "CLASS", c)
        : entry.interfaceName() is { } i ? (ExternalizedKind.Interface, "INTERFACE", i)
        : entry.programPrototypeName() is { } p ? (ExternalizedKind.Program, "PROGRAM", p)
        : entry.propertyName() is { } n ? (ExternalizedKind.Property, "PROPERTY", n)
        : entry.INTRINSIC() is null && entry.functionName() is [var f] ? (ExternalizedKind.Function, "FUNCTION", f)
        : null;

    /// <summary>The method-names and property-names of the group's own class and interface definitions.</summary>
    private IEnumerable<Instance> Members()
    {
        foreach (var c in session.OoClasses.ClassDefinitions)
            foreach (var m in c.Methods.Concat(c.FactoryMethods))
                if (Member(m, $"class '{c.DisplayName}'") is { } member)
                    yield return member;
        foreach (var i in session.OoClasses.InterfaceDefinitions)
            foreach (var m in i.Prototypes)
                if (Member(m, $"interface '{i.DisplayName}'") is { } member)
                    yield return member;
    }

    /// <summary>The name one method definition externalizes: its method-name, or for a property method the property-name (the method's own
    /// name is then implementor-defined, §2023:11.7.4 GR1a), which a PROPERTY clause makes of its entry's data-name (§2023:13.18.42.4
    /// GR1). Null for the clause of an EXTERNAL record: "this data item is a property of the object" (§2023:13.18.42.1), so the one name
    /// identifies the one item <see cref="ExternalItems"/> already holds.</summary>
    private Instance? Member(OoMethodSymbol method, string owner)
    {
        if (method.PropertySubject is { } subject)
            return subject.HasExternalAttribute && ReferenceEquals(subject.Root, subject) && ExternalizedNames.Same(subject.ExternalizedRecordName(), method.PropertyName) ? null
                : new Instance(ExternalizedKind.Property, method.PropertyName!, method.PropertyName!, $"property '{method.WrittenName}' of {owner}",
                    subject.DeclaredAt);
        var definition = session.Sources.Of(method);
        return method.PropertyName is { } property
            ? new Instance(ExternalizedKind.Property, property, property, $"METHOD-ID {method.SourceName} of {owner}",
                CursorOf(definition.methodPropertySelector().propertyName()))
            : new Instance(ExternalizedKind.Method, method.Name, method.ExternalizedName,
                $"{Spell("METHOD-ID", method.DisplayName, method.Name, method.ExternalizedName)} of {owner}",
                CursorOf(definition.methodName().FirstOrDefault()));
    }

    // ---- the words of the messages -------------------------------------------------------------------------------------------

    /// <summary>A parse node's first token as a diagnostic position (an unset cursor leaves the current one standing).</summary>
    private static DiagnosticCursor CursorOf(ParserRuleContext? node) => ExpansionToken.CursorOf(node?.Start);

    /// <summary>The identification paragraph a definition of <paramref name="kind"/> is written with.</summary>
    private static string IdParagraph(ExternalizedKind kind) => kind switch
    {
        ExternalizedKind.Program => "PROGRAM-ID",
        ExternalizedKind.Function => "FUNCTION-ID",
        ExternalizedKind.Class => "CLASS-ID",
        ExternalizedKind.Interface => "INTERFACE-ID",
        _ => throw new InvalidOperationException($"a {kind} is no definition of a compilation group"),
    };

    /// <summary>How a kind reads in the sentence about two kinds.</summary>
    private static string Noun(ExternalizedKind kind) => kind switch
    {
        ExternalizedKind.Program => "a program",
        ExternalizedKind.Function => "a function",
        ExternalizedKind.Class => "a class",
        ExternalizedKind.Interface => "an interface",
        ExternalizedKind.Method => "a method",
        ExternalizedKind.Property => "a property",
        ExternalizedKind.ExternalDataItem => "an EXTERNAL data item",
        ExternalizedKind.ExternalFile => "an EXTERNAL file",
        _ => throw new InvalidOperationException($"{kind} names no kind of entity"),
    };

    /// <summary>How an instance is named back to the user: the DECLARED word as written, plus the AS literal whenever one gave the
    /// externalized name a different spelling (§2023:11.10.4 GR1, §2023:11.5.4 GR1, §2023:11.3.4 GR1, §2023:11.6.4 GR1,
    /// §2023:11.7.4 GR1b): without it a clash between two different words reads as a message about one word written twice. Whether the
    /// literal differs is asked of the word's edition spelling (<paramref name="word"/>), which an externalized name without the
    /// phrase is.</summary>
    private static string Spell(string clause, string written, string word, string externalized) =>
        string.Equals(word, externalized, StringComparison.Ordinal) ? $"{clause} '{written}'" : $"{clause} '{written}' AS \"{externalized}\"";
}
