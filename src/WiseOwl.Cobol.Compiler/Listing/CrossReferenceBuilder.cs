// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Listing;
using WiseOwl.Cobol.Listing.Text;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Listing;

/// <summary>
/// The cross-reference: a view of the finished symbol table's entries
/// and the occurrences the bind recorded of them, each placed on its listing line through the one index, and of the inclusions (the
/// copy members). It derives no reference: every position and use is the table's. The PERFORM and CALL graphs are views of the
/// procedure and program references. The joins onto the source lines (each line's names, a statement line's margin) are made here
/// once (<see cref="MarkLines"/>), so no renderer joins two sections.
/// </summary>
internal static class CrossReferenceBuilder
{
    /// <summary>The cross-reference of <paramref name="symbols"/> and <paramref name="inclusions"/>, each of which <paramref name="members"/> gives
    /// its copy member's name and sort key by <see cref="ListingInclusion.Id"/>; <paramref name="dataItems"/> is the
    /// data map's numbering when the listing holds the data map (each symbol it lists links to its entry), else null.</summary>
    public static ListingCrossReference Build(SymbolTableSnapshot symbols, IReadOnlyList<ListingInclusion> inclusions,
        IReadOnlyDictionary<int, (string Name, string Fold)> members, ListingLineIndex index, FrontendFacts frontend, IReadOnlyList<LineDraft> drafts, IReadOnlyDictionary<int, int>? dataItems,
        IReadOnlyList<ListingProgram> units)
    {
        // The symbols in their final order first, then each symbol's references made once with its id (a reference is immutable, so
        // none is copied to take the id).
        var drafted = new List<Draft>(symbols.Entries.Count);
        var repeats = symbols.Entries.Where(static e => e.Repeats is not null).ToLookup(static e => e.Repeats!.Value);
        foreach (var declared in symbols.Entries)
        {
            // A word of a parameterized definition is one symbol, whose references are those every expansion of the definition makes.
            if (declared.Repeats is not null) continue;
            var entry = repeats.Contains(declared.Id)
                ? declared with { Occurrences = [.. declared.Occurrences, .. repeats[declared.Id].SelectMany(static e => e.Occurrences)] } : declared;
            // A FILLER entry has no name to cross-reference (no reference can name it).
            if (entry.Class == NameClass.Data && entry.Occurrences.Count == 0 && entry.Fold == Filler) continue;
            var defined = DataMapBuilder.Place(entry.DeclaredAt, index, frontend, drafts);
            drafted.Add(new Draft(entry.Fold, defined.Line, entry.Name, KindOf(entry.Class), defined.Program,
                dataItems is not null && dataItems.TryGetValue(entry.Id, out int item) ? item : null, entry, null,
                // An INVOKE statement can name its method by the content of an identifier, and it can select a method that implements a
                // prototype or overrides the method it names, so a method without a written reference is not one nothing invokes.
                // The same holds for the property methods a PROPERTY clause defines.
                entry.DeclaredAt.IsSet && entry.Occurrences.Count == 0 && entry.Class is not (NameClass.Method or NameClass.Property)
                    && entry.Attributes is not DataAttributes { Property: true }, drafted.Count));
        }
        // The copy members: a library text each COPY statement names, its references the COPY lines.
        // A member is the library text the compiler read (its file), or, when none was found, the text-name and library as written.
        foreach (var member in inclusions.GroupBy(static i => (i.File, Written: i.File is null ? (i.TextName, i.LibraryName) : default)))
        {
            var first = member.First();
            // Its sort key is the fold of its text-name like every symbol's (ISO §2023 Annex C): `payrec` and `PAYREC` are one text-name.
            var (name, fold) = members[first.Id];
            drafted.Add(new Draft(fold, null, name, ListingSymbolKind.CopyMember, null, null, null, [.. member], false, drafted.Count));
        }
        drafted.Sort(static (a, b) =>
        {
            int byFold = string.CompareOrdinal(a.Fold, b.Fold);
            if (byFold != 0) return byFold;
            int byLine = (a.DefinedLine ?? int.MaxValue).CompareTo(b.DefinedLine ?? int.MaxValue);
            return byLine != 0 ? byLine : a.Order.CompareTo(b.Order);   // a stable order: names of one fold and line stay as declared
        });
        var listed = new List<ListingSymbol>(drafted.Count);
        foreach (var d in drafted)
        {
            int id = listed.Count + 1;
            listed.Add(new ListingSymbol(id, d.Name, d.Kind, d.Program, d.DataItem, d.Entry is { } e
                ? ReferencesOf(e, id, index, frontend, drafts) : [.. d.Copies!.Select(i => new ListingReference(id, i.CopyLine, null, 0, ListingUse.Read, "COPY"))],
                d.Unreferenced));
        }
        return new ListingCrossReference(listed,
            Performs(listed, ProcedureAt(listed), line => drafts[line - 1].Program), Calls(listed, drafts, units));
    }

    /// <summary>A symbol before its id: what orders it, and what makes its references (an entry's, or a copy member's inclusions).</summary>
    private readonly record struct Draft(string Fold, int? DefinedLine, string Name, ListingSymbolKind Kind, int? Program, int? DataItem,
        SymbolEntry? Entry, ListingInclusion[]? Copies, bool Unreferenced, int Order);

    /// <summary>An entry's definition and occurrences as the references of symbol <paramref name="id"/>, in listing order.</summary>
    private static ListingReference[] ReferencesOf(SymbolEntry entry, int id, ListingLineIndex index, FrontendFacts frontend,
        IReadOnlyList<LineDraft> drafts)
    {
        int definition = entry.DeclaredAt.IsSet ? 1 : 0;
        var references = new ListingReference[definition + entry.Occurrences.Count];
        if (definition == 1)
        {
            var defined = DataMapBuilder.Place(entry.DeclaredAt, index, frontend, drafts);
            references[0] = new ListingReference(id, defined.Line, defined.Column, entry.Name.Length, ListingUse.Defined, null);
        }
        for (int i = 0; i < entry.Occurrences.Count; i++)
        {
            var occurrence = entry.Occurrences[i];
            var at = DataMapBuilder.Place(occurrence.At, index, frontend, drafts);
            references[definition + i] = new ListingReference(id, at.Line, at.Column, occurrence.Length, UseOf(occurrence.Use), occurrence.Verb);
        }
        Array.Sort(references, static (a, b) => (a.Line ?? int.MaxValue, a.Column ?? 0).CompareTo((b.Line ?? int.MaxValue, b.Column ?? 0)));
        return references;
    }

    /// <summary>The one map from the symbol table's class to the listing's kind, total both ways (<c>CrossReferenceKindDriftTests</c>).</summary>
    internal static ListingSymbolKind KindOf(NameClass @class) => @class switch
    {
        NameClass.Program => ListingSymbolKind.Program,
        NameClass.Data => ListingSymbolKind.Data,
        NameClass.Condition => ListingSymbolKind.Condition,
        NameClass.Index => ListingSymbolKind.Index,
        NameClass.Constant => ListingSymbolKind.Constant,
        NameClass.File => ListingSymbolKind.File,
        NameClass.Report => ListingSymbolKind.Report,
        NameClass.CommunicationDescription => ListingSymbolKind.CommunicationDescription,
        NameClass.Procedure => ListingSymbolKind.Procedure,
        NameClass.SwitchCondition => ListingSymbolKind.SwitchCondition,
        NameClass.ClassName => ListingSymbolKind.ClassName,
        NameClass.Alphabet => ListingSymbolKind.Alphabet,
        NameClass.NationalAlphabet => ListingSymbolKind.NationalAlphabet,
        NameClass.SymbolicCharacter => ListingSymbolKind.SymbolicCharacter,
        NameClass.OrderingName => ListingSymbolKind.OrderingName,
        NameClass.DynamicLengthStructure => ListingSymbolKind.DynamicLengthStructure,
        NameClass.Locale => ListingSymbolKind.Locale,
        NameClass.Mnemonic => ListingSymbolKind.Mnemonic,
        NameClass.ReportGroup => ListingSymbolKind.ReportGroup,
        NameClass.SumCounter => ListingSymbolKind.SumCounter,
        NameClass.ReportVarying => ListingSymbolKind.ReportVarying,
        NameClass.ReportEntry => ListingSymbolKind.ReportEntry,
        NameClass.ReportSumOperand => ListingSymbolKind.ReportSumOperand,
        NameClass.ProgramPrototype => ListingSymbolKind.ProgramPrototype,
        NameClass.ExternalProgram => ListingSymbolKind.ExternalProgram,
        NameClass.FunctionPrototype => ListingSymbolKind.FunctionPrototype,
        NameClass.DebugRegister => ListingSymbolKind.DebugRegister,
        NameClass.SpecialRegister => ListingSymbolKind.SpecialRegister,
        NameClass.PredefinedObject => ListingSymbolKind.PredefinedObject,
        NameClass.RecordKeyName => ListingSymbolKind.RecordKeyName,
        NameClass.ScreenName => ListingSymbolKind.ScreenName,
        NameClass.TypeName => ListingSymbolKind.TypeName,
        NameClass.CapacityRegister => ListingSymbolKind.CapacityRegister,
        NameClass.ObjectClass => ListingSymbolKind.ObjectClass,
        NameClass.Interface => ListingSymbolKind.Interface,
        NameClass.Method => ListingSymbolKind.Method,
        NameClass.Property => ListingSymbolKind.Property,
        NameClass.ParameterName => ListingSymbolKind.ParameterName,
        _ => throw new ArgumentOutOfRangeException(nameof(@class), @class, "a name class with no cross-reference kind"),
    };

    /// <summary>The one map from the symbol table's use to the listing's.</summary>
    internal static ListingUse UseOf(SymbolUse use) => use switch
    {
        SymbolUse.Defined => ListingUse.Defined,
        SymbolUse.Read => ListingUse.Read,
        SymbolUse.Written => ListingUse.Written,
        SymbolUse.Modified => ListingUse.Modified,
        _ => throw new ArgumentOutOfRangeException(nameof(use), use, "not a use"),
    };

    /// <summary>The fold of FILLER, which names no entry a reference can name.</summary>
    private const string Filler = "FILLER";

    /// <summary>The procedure a listing line stands in: the procedure defined last at or before it in the same program.</summary>
    private static Func<int?, int?, int?> ProcedureAt(IReadOnlyList<ListingSymbol> symbols)
    {
        var procedures = new List<(int Id, int? Program, int Line)>();
        foreach (var symbol in symbols)
            if (symbol.Kind == ListingSymbolKind.Procedure && CrossReferenceText.DefinedLine(symbol) is { } line)
                procedures.Add((symbol.Id, symbol.Program, line));
        procedures.Sort(static (a, b) => (a.Line, a.Id).CompareTo((b.Line, b.Id)));
        return (line, program) =>
        {
            int? found = null;
            foreach (var p in procedures)
            {
                if (p.Line > line) break;
                if (p.Program == program) found = p.Id;
            }
            return found;
        };
    }

    /// <summary>The PERFORM graph: an edge for each reference of a procedure-name written in a PERFORM statement, from the procedure
    /// <paramref name="procedureAt"/> answers for the reference's line in the program <paramref name="programOf"/> answers for it, in
    /// listing order.</summary>
    private static List<ListingEdge> Performs(IReadOnlyList<ListingSymbol> symbols, Func<int?, int?, int?> procedureAt,
        Func<int, int?> programOf)
    {
        var edges = new List<ListingEdge>();
        foreach (var symbol in symbols)
        {
            if (symbol.Kind != ListingSymbolKind.Procedure) continue;
            for (int i = 0; i < symbol.References.Count; i++)
                if (symbol.References[i] is { Verb: "PERFORM", Line: { } line })
                    edges.Add(new ListingEdge(procedureAt(line, programOf(line)), symbol.Id, line, "PERFORM", null));
        }
        edges.Sort(static (a, b) => (a.Line ?? int.MaxValue).CompareTo(b.Line ?? int.MaxValue));
        return edges;
    }

    /// <summary>The CALL graph: each reference to a program (one of the compilation group's, or the external program a literal names),
    /// program-prototype or function-prototype name written in a CALL or CANCEL statement or activating a function, from the source unit
    /// the line stands in: a program's own symbol, else (a method, a function: units that are no cross-reference symbol) the unit's name
    /// as <see cref="ListingEdge.FromUnit"/>. A literal target is the occurrence the bind recorded at the program-name
    /// literal.</summary>
    private static List<ListingEdge> Calls(IReadOnlyList<ListingSymbol> symbols, IReadOnlyList<LineDraft> drafts,
        IReadOnlyList<ListingProgram> units)
    {
        var unitSymbol = new Dictionary<int, int>();
        var unitName = new Dictionary<int, string>(units.Count);
        foreach (var u in units) unitName.Add(u.Id, u.Name);
        foreach (var s in symbols)
            if (s.Kind == ListingSymbolKind.Program && s.Program is { } program) unitSymbol.TryAdd(program, s.Id);
        var edges = new List<ListingEdge>();
        foreach (var symbol in symbols)
            if (symbol.Kind is ListingSymbolKind.Program or ListingSymbolKind.ExternalProgram or ListingSymbolKind.ProgramPrototype
                or ListingSymbolKind.FunctionPrototype)
                for (int i = 0; i < symbol.References.Count; i++)
                    if (symbol.References[i] is { Use: not ListingUse.Defined, Line: { } line, Verb: { } verb }
                        && (symbol.Kind == ListingSymbolKind.FunctionPrototype || verb is "CALL" or "CANCEL"))
                    {
                        int? at = drafts[line - 1].Program;
                        int? from = at is { } p && unitSymbol.TryGetValue(p, out int unit) ? unit : null;
                        edges.Add(new ListingEdge(from, symbol.Id, line, verb,
                            from is null && at is { } u ? unitName[u] : null));
                    }
        edges.Sort(static (a, b) => (a.Line ?? int.MaxValue).CompareTo(b.Line ?? int.MaxValue));
        return edges;
    }

    /// <summary>
    /// The joins of the cross-reference onto the source lines: each line's names
    /// (<see cref="ListingLine.Names"/>, every reference placed on it, in column order; a definition is the line's own and stands at its
    /// entry, so it is no name of the line) and, on a line that declares no data item and
    /// writes references, its margin: the listing lines that define the names it uses.
    /// </summary>
    public static void MarkLines(ListingCrossReference xref, IReadOnlyList<LineDraft> drafts)
    {
        var definedOn = new int?[xref.Symbols.Count + 1];
        foreach (var symbol in xref.Symbols)
        {
            definedOn[symbol.Id] = CrossReferenceText.DefinedLine(symbol);
            if (symbol.Kind == ListingSymbolKind.CopyMember) continue;
            for (int i = 0; i < symbol.References.Count; i++)
                if (symbol.References[i] is { Line: { } line, Column: { } column, Use: not ListingUse.Defined } reference)
                    drafts[line - 1].AddName(new ListingNameUse(column, reference.Length, symbol.Id, reference.Use));
        }
        foreach (var draft in drafts)
        {
            if (draft.Names is not { Count: > 0 } names) continue;
            names.Sort(static (a, b) => a.Column.CompareTo(b.Column));
            if (draft.Margin is not null) continue;
            List<int>? definitions = null;
            foreach (var name in names)
                if (name.Use != ListingUse.Defined && definedOn[name.Symbol] is { } at && at != draft.Number
                    && (definitions is null || !definitions.Contains(at)))
                    (definitions ??= []).Add(at);
            if (definitions is not null) draft.Margin = new ListingMargin(null, null, null, null, definitions);
        }
    }
}
