// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE EXTERNAL HALF OF THE DATA-NAME UNIQUENESS RULE, ASKED OF THE COMPILATION GROUP. §2023:8.4.2.1: "The
/// same name shall not be used both as the name of an external record and as the name of any other external data item
/// described in the run unit." The 1985 text bounds the reach to the programs a program is nested with: "the same data-name must
/// not be used as the name of an external record and as the name of any other external data item described in any program
/// contained within or containing the program which describes that external data record" (§1985:IV.4.3.8.1 p2).
/// <para>⛔ WHAT "ANY OTHER EXTERNAL DATA ITEM" IS. An item SUBORDINATE to an external record, and also ANOTHER EXTERNAL RECORD: a
/// record is a data item (the 1985 glossary: "Record. The most inclusive data item"), and the sentence counts it as one by saying
/// "any other". So two external files each with a record R, or an external file's record R beside a working-storage record R, break
/// the rule though a qualifier would tell the references apart: the rule is about the names, not the references.</para>
/// <para>⛔ WHAT ONE EXTERNAL RECORD IS (<see cref="SameRecord"/>). Two descriptions of ONE external record share its name (that
/// sharing is what the EXTERNAL clause is for) and are legal: records of one external file connector, known by the file's
/// externalized name (§2023:13.18.22.4 GR5), and working-storage records of one externalized name. The name compared is the
/// data-name, the word the source refers by (the clause opens "Every user-defined name in a source element"; §2002:8.4.1.1 says "the
/// same data-name"), so one data-name given to two records by different <c>AS</c> literals is refused, and one record known by
/// different data-names under one literal is not.</para>
/// <para>The GLOBAL half is <see cref="DataBinder.ScreenGlobalNameUniqueness"/> (COBOL6862), asked of one source element; this
/// half crosses source elements, so it can only be asked once every element's data has bound, beside the other run-unit
/// rules (<see cref="ExternalFileConnectorRules"/>).</para>
/// <para>⛔ THE REACH IS THE EDITION'S, NOT A CHOICE. From COBOL-2002 the standard says "the run unit", and a compilation group
/// is the part of it a compiler sees, so every source element of the group is compared with every other (and a class's
/// object and factory halves are source elements). At COBOL-85 only a program and the programs it contains or is contained
/// by are compared. Separately compiled programs are the run time's: <c>ExternalTable</c>.</para>
/// </summary>
internal static class ExternalRecordNameRules
{
    /// <summary>One source element's data: the program it is when it is one (the containment relation is the programs'),
    /// null for a class's object or factory half, which has no container.</summary>
    internal readonly record struct Element(BoundUnit? Unit, DataBindResult Data, SymbolTable Symbols);

    public static void Check(IReadOnlyList<Element> elements, EditionContext edition)
    {
        // The external records (root entries) of every element, by name. Most groups declare none, and then there is nothing to compare.
        Dictionary<string, List<Record>>? records = null;
        foreach (var e in elements)
            foreach (var root in e.Data.Forest.Roots)
                if (root.CobolName is { } n && IsExternalItemOf(e, root))
                {
                    records ??= new Dictionary<string, List<Record>>(CobolNames.Comparer);
                    if (!records.TryGetValue(n, out var list)) records[n] = list = [];
                    list.Add(new Record(e, root));
                }
        if (records is null) return;

        bool runUnit = edition.Edition.ExternalRecordNameIsUniqueInRunUnit;
        foreach (var e in elements)
            foreach (var (name, items) in e.Symbols.DataNames.DataNameDeclarations())
            {
                if (!records.TryGetValue(name, out var owners)) continue;
                foreach (var item in items)
                {
                    if (!IsExternalItemOf(e, item)) continue;
                    bool isRecord = item.Parent is null;
                    var described = new Record(e, item);
                    // Two records break the rule once, so the pair is reported at the later of the two.
                    int before = isRecord ? owners.FindIndex(o => o.Item == item) : owners.Count;
                    if (before <= 0) continue;
                    int at = owners.FindIndex(0, before,
                        o => (runUnit || Nested(e.Unit, o.Element.Unit)) && !(isRecord && SameRecord(o, described)));
                    if (at < 0) continue;
                    var owner = owners[at].Element;
                    using var _ = edition.At(item.DeclaredAt);
                    edition.Error(DiagnosticCatalog.ExternalRecordNameNotUnique,
                        $"data-name '{name}' names "
                        + (isRecord ? "an external record and is also the name of another external record"
                            : "an item subordinate to an external record and is also the name of an external record")
                        + (owner.Unit is { } u ? $" described in {(u.IsFunction ? "function" : "program")} '{u.WrittenName}'" : " described in a class")
                        + edition.Edition.Cite(
                            "; the same data-name must not be used as the name of an external record and as the name of any other external data item described in any program contained within or containing the program which describes that external data record (§1985:IV.4.3.8.1 p2)",
                            "; the same name shall not be used both as the name of an external record and as the name of any other external data item described in the run unit (ISO §2023:8.4.2.1)",
                            y2002: "; the same data-name shall not be used as the name of an external record and as the name of any other external data item described in the run unit (ISO §2002:8.4.1.1)",
                            y2014: "; the same name shall not be used both as the name of an external record and as the name of any other external data item described in the run unit (ISO §2014:8.4.1)"));
                }
            }
    }

    /// <summary>One external record's description: the source element that writes it and its record description entry.</summary>
    private readonly record struct Record(Element Element, DataItem Item);

    /// <summary>Whether <paramref name="item"/> is an external data item <paramref name="e"/> itself describes: an inherited GLOBAL
    /// item is its container's own, and a type declaration's entries describe no item (an external type's record is the one written
    /// with the TYPE clause, §2023:13.18.22.4 GR3).</summary>
    private static bool IsExternalItemOf(Element e, DataItem item) =>
        item.HasExternalAttribute && !item.Root.IsTypedef && e.Data.Forest.DeclaringDepth(item) == 0;

    /// <summary>Whether two record description entries of one data-name describe one external record: in different source elements,
    /// records of one external file connector; working-storage records of one externalized name. In ONE source element two entries
    /// are two records, except that two working-storage entries of one externalized name are the EXTERNAL clause's own error
    /// (COBOL2159, §2023:13.18.22.3 SR2), reported where it is written and not again here.</summary>
    private static bool SameRecord(Record a, Record b) =>
        (a.Item.RecordOfFile, b.Item.RecordOfFile) switch
        {
            (null, null) => ExternalizedNames.Same(a.Item.ExternalizedRecordName(), b.Item.ExternalizedRecordName()),
            ({ ExternalName: { } f }, { ExternalName: { } g }) => a.Element != b.Element && ExternalizedNames.Same(f, g),
            _ => false,
        };

    /// <summary>Whether two programs are one program or one contains the other, directly or indirectly (§1985:IV.4.3.8.1 p2's
    /// "contained within or containing"). A class half has no container, so it is nested with nothing but its own program-less self.</summary>
    private static bool Nested(BoundUnit? a, BoundUnit? b)
    {
        if (a is null || b is null) return false;
        return a == b || Contains(a, b) || Contains(b, a);
        static bool Contains(BoundUnit outer, BoundUnit inner)
        {
            for (var p = inner.Parent; p is not null; p = p.Parent)
                if (p == outer) return true;
            return false;
        }
    }
}
