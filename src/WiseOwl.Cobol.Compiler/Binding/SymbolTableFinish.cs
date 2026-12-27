// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Communication;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The finishing of the symbol table: once the data binding is frozen, the
/// entries the bind made (<see cref="EntryStore"/>: each name entered where the binder declared it) are written into one
/// <see cref="SymbolTableWriter"/>, element by element in the order the elements are written, and the plain-valued
/// <see cref="SymbolTableSnapshot"/> the listing reads is made. It is binder-side and below the backend seam: no backend input names it.
/// <para>It reads the entries the bind made, never declares a name a second time: an entry's class, name and position are the
/// bind's, and its attributes are read off its symbol once the bind is finished. Every entry of a data description entry
/// (its data-name or FILLER, its condition-names, index-names, CAPACITY register and a type declaration's type-name) is the bind's too,
/// made where the binder declares it (<c>DataNames.EnterDataItem</c>, <c>ConditionNames.EnterConditionName</c>); the
/// walk of the frozen forest only places each in the order a record is written, and a drift between the bind's position and the
/// record's fails loudly (<see cref="DeclareEntered"/>).</para>
/// </summary>
internal static class SymbolTableFinish
{
    /// <summary>The finished table of the group's program <paramref name="units"/>, the OBJECT and FACTORY halves of its
    /// <paramref name="classes"/> (each with its methods) and its <paramref name="interfaces"/>, from the group's
    /// <paramref name="entries"/>: each source element's entries (<see cref="Declarations"/>), a program unit's own entry first,
    /// then the compilation group tier's (the object-class-names, interface-names and parameter-names), the elements in the order
    /// they are written. It is made once the run unit has named each file connector (<see cref="FileNameAttributes.Connector"/>). An
    /// attribute that names another entry (a contained program's reference to its container's GLOBAL item) is read once every element
    /// has declared (<see cref="SymbolTableWriter.Snapshot"/>).</summary>
    /// <param name="units">The group's programs, functions and prototypes, contained ones included.</param>
    /// <param name="classes">The class definitions, whose OBJECT, FACTORY and methods are source elements of their
    /// own.</param>
    /// <param name="interfaces">The bound data of each interface definition.</param>
    /// <param name="binders">The binder of each source element.</param>
    /// <param name="sources">Where each symbol and entry is written.</param>
    /// <param name="entries">The entries the bind made, by id.</param>
    /// <param name="names">Every entry; false writes the program entries alone (all the program map reads).</param>
    public static SymbolTableSnapshot Of(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes,
        IReadOnlyDictionary<OoInterfaceSymbol, DataBindResult> interfaces, ElementBinders binders, SourceMap sources, EntryStore entries,
        bool names)
    {
        var into = new SymbolTableWriter(entries);
        // Every data entry's offset is read from its record's one walk, never walked again per entry.
        var offsets = new RecordOffsets();
        var elements = new List<List<(SymbolPosition At, Action Declare)>>();
        foreach (var unit in units)
        {
            var u = unit;
            var table = binders.Of(u).Data.Symbols;
            var program = entries.IdOf(u);
            if (!program.IsSet) throw new InvalidOperationException($"the program '{u.Name}' entered no entry (PrototypeNames.DeclareProgram)");
            elements.Add([(entries[program].At, () => into.Declare(program,
                    _ => new ProgramAttributes(u.IsFunction, u.Common, u.Initial, u.Recursive, u.IsPrototype, u.ExternalizedName, u.ClassName))),
                .. names ? Declarations(into, entries, offsets, table, u.Data, methods: []) : []]);
        }
        if (names)
        {
            foreach (var cls in classes)
            {
                elements.Add(Declarations(into, entries, offsets, binders.ObjectOf(cls).Data.Symbols, cls.Data, cls.Symbol.Methods));
                elements.Add(Declarations(into, entries, offsets, binders.FactoryOf(cls).Data.Symbols, cls.FactoryData, cls.Symbol.FactoryMethods));
            }
            foreach (var (iface, data) in interfaces)
                elements.Add(Declarations(into, entries, offsets, binders.Interfaces[iface].Symbols, data, iface.Prototypes));
            elements.Add(Ordered([.. entries.MadeBy(null).Select((made, order) =>
                (made.Entry.At, order, (Action)(() => into.Declare(made.Id, static _ => NameAttributes.None))))]));
        }
        foreach (var element in elements.Where(static e => e.Count > 0).OrderBy(static e => FirstLine(e)))
            foreach (var (_, declare) in element) declare();
        return into.Snapshot(names ? RepeatedEntries(classes, interfaces.Keys, binders, sources, entries) : []);

        static (int, int) FirstLine(List<(SymbolPosition At, Action Declare)> element) =>
            element.Where(static d => d.At.IsSet).Select(static d => (d.At.Line, d.At.Column)).DefaultIfEmpty((int.MaxValue, 0)).Min();
    }

    /// <summary>
    /// The entries of the expansions of a parameterized definition that declare a word an earlier expansion declared, each with the earlier
    /// one's. Every expansion binds the one text of the definition (§2023:12.3.8.4 GR5, GR8), so its names are declared once for each,
    /// and a reference written in that text is one reference: the cross-reference lists the word once (<see cref="SymbolEntry.Repeats"/>).
    /// The names of an expansion are found by where they are written, their class and their spelling, and by their order among the names one
    /// word declares there.
    /// </summary>
    private static Dictionary<SymbolId, SymbolId> RepeatedEntries(IReadOnlyList<OoClassUnit> classes, IEnumerable<OoInterfaceSymbol> interfaces,
        ElementBinders binders, SourceMap sources, EntryStore entries)
    {
        var first = new Dictionary<(SymbolPosition At, NameClass Class, CobolName Name, int Nth), SymbolId>();
        var repeated = new Dictionary<SymbolId, SymbolId>();
        foreach (var cls in classes)
            if (sources.ExpansionOf(cls.Symbol) is not null)
                Expansion([binders.ObjectOf(cls).Data.Symbols, binders.FactoryOf(cls).Data.Symbols], cls.Symbol.Methods.Concat(cls.Symbol.FactoryMethods));
        foreach (var iface in interfaces)
            if (sources.ExpansionOf(iface) is not null) Expansion([binders.Interfaces[iface].Symbols], iface.Prototypes);
        return repeated;

        void Expansion(SymbolTable[] tables, IEnumerable<OoMethodSymbol> methods)
        {
            var nth = new Dictionary<(SymbolPosition, NameClass, CobolName), int>();
            foreach (var id in tables.Distinct().SelectMany(entries.MadeBy).Select(static m => m.Id)
                .Concat(methods.Select(m => entries.IdOf(m)).Where(static id => id.IsSet)).Distinct())
            {
                var entry = entries[id];
                if (!entry.At.IsSet) continue;
                var word = (entry.At, entry.Class, NameKeys.Key(entry.Name));
                int order = nth[word] = nth.GetValueOrDefault(word) + 1;
                if (!first.TryAdd((entry.At, entry.Class, word.Item3, order), id)) repeated.Add(id, first[(entry.At, entry.Class, word.Item3, order)]);
            }
        }
    }

    /// <summary>
    /// The entries of one source element, in definition order: every
    /// entry its <paramref name="table"/> made while the element bound (its CDs, constant entries, file-names, report description entries
    /// with their report group description entries, procedure-names, configuration-section names, prototype-names, DEBUG-ITEM registers
    /// and VARYING counters), and the entries of every data description entry of every section, placed by a walk of the frozen
    /// <paramref name="data"/> (FILLER included, each level-88 and level-66 entry, each INDEXED BY index-name and each named CAPACITY
    /// register, every one made by the bind where it was declared), the own entries of each
    /// of its <paramref name="methods"/> (the class half's or the interface's own roster, <see cref="OoMethodSymbol.Binding"/>) and its
    /// type declarations. A container's GLOBAL names are the container's entries, never repeated here; compiler temporaries are no
    /// declared name and have no entry.
    /// <para>The attributes are read off each symbol when the snapshot is made (<see cref="SymbolTableWriter.Snapshot"/>), once
    /// the bind is finished: the binder records each decision on the symbol it decides it for, so the table carries no second
    /// copy of any of them.</para>
    /// </summary>
    private static List<(SymbolPosition At, Action Declare)> Declarations(SymbolTableWriter into, EntryStore entries,
        RecordOffsets offsets, SymbolTable table, DataBindResult data, IReadOnlyList<OoMethodSymbol> methods)
    {
        var written = new List<(SymbolPosition At, int Order, Action Declare)>();
        int order = 0;
        // The entries a record places (every entry of a data description entry, made where it was declared) are written by the walk
        // of the record below, so the list holds only the others, which the loops here write.
        var made = entries.MadeBy(table).Where(static m => !PlacedByARecord(m.Entry)).ToList();
        var seen = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        var roots = data.Forest.Roots.Concat(data.Linkage.Roots)
            .Concat(methods.SelectMany(static m => m.Binding is { } b ? b.LocalRoots.Concat(b.LinkageRoots) : []))
            .Concat(data.Forest.TypeDeclarations).Concat(methods.SelectMany(static m => m.DataScope.TypeDeclarations));
        // A CD entry declares its cd-name, then the implicit description of its record area (§1985:XIV.2.2, ISO/IEC
        // 1989:2002 A.1.2.3), which the binder adds to the forest as a root standing on the CD entry; the area is declared with its
        // cd-name, never a second time as a root of its own.
        foreach (var (id, entry) in made)
            if (entry.Symbol is CommunicationDescription cd)
            {
                seen.Add(cd.Area);
                written.Add((entry.At, order++, () => DeclareCommunication(into, entries, offsets, id, cd)));
            }
        foreach (var root in roots)
            if (!root.IsCompilerTemp && seen.Add(root))
            {
                var item = root;
                written.Add((WrittenAt(root), order++, () => DeclareTree(into, entries, offsets, item, implicitly: false)));
            }
        foreach (var (id, entry) in made)
            if (entry.Symbol is DeclaredConstant constant)
                written.Add((entry.At, order++, () => into.Declare(id,
                    _ => new ConstantAttributes(constant.Def?.Specification, constant.Def?.IsGlobal ?? false))));
        foreach (var (id, entry) in made)
            if (entry.Symbol is FileModel file)
                written.Add((entry.At, order++, () => into.Declare(id, ids => FileAttributesOf(file, ids))));
        foreach (var (id, entry) in made)
            if (entry.Symbol is ReportModel report)
                written.Add((entry.At, order++, () => DeclareReport(into, entries, id, report)));
        // Every other entry the element made (its procedure-names, configuration-section names, prototype-names, DEBUG-ITEM registers,
        // VARYING counters) carries no attribute a view of the listing reads yet. The ones a data description entry or a report
        // declares (an index-name, a CAPACITY register, a type-name, a report group description entry) stand where their record or
        // report places them, above.
        foreach (var (id, entry) in made)
            if (!PlacedByItsOwner(entry))
                written.Add((entry.At, order++, () => into.Declare(id, static _ => NameAttributes.None)));
        return Ordered(written);
    }

    /// <summary>Whether <paramref name="entry"/> is written by the declaration that owns it (<see cref="Declarations"/>): a CD, a
    /// constant, a file, a report and its report group description entries, and the entries of a data description entry.</summary>
    private static bool PlacedByItsOwner(NameEntry entry) =>
        entry.Symbol is CommunicationDescription or DeclaredConstant or FileModel or ReportModel or BoundUnit || PlacedByARecord(entry);

    /// <summary>Whether <paramref name="entry"/> is an entry of a data description entry or of a report group description entry, which
    /// the walk of its record or report places (<see cref="DeclareTree"/>, <see cref="DeclareReport"/>).</summary>
    private static bool PlacedByARecord(NameEntry entry) =>
        entry.Class is NameClass.Data or NameClass.Condition or NameClass.Index or NameClass.CapacityRegister or NameClass.TypeName;

    /// <summary>Definition order: by the position written, a declaration with none (an implied record, a name the standard declares
    /// implicitly) after its predecessors.</summary>
    private static List<(SymbolPosition At, Action Declare)> Ordered(List<(SymbolPosition At, int Order, Action Declare)> written) =>
        [.. written.OrderBy(static w => w.At.IsSet ? w.At.Line : int.MaxValue)
            .ThenBy(static w => w.At.IsSet ? w.At.Column : 0).ThenBy(static w => w.Order).Select(static w => (w.At, w.Declare))];

    /// <summary>Declare <paramref name="item"/>, then its condition-names and index-names, then its subordinates, then the named
    /// CAPACITY register its OCCURS clause defines, then the level-66 entries that rename within it: the order the entries are
    /// written in a record.</summary>
    /// <param name="into">Receives the entries.</param>
    /// <param name="entries">The entries the bind made, by id.</param>
    /// <param name="offsets">The offsets of the group's items, each record's read once.</param>
    /// <param name="item">The entry to declare, with its subordinates.</param>
    /// <param name="implicitly">The entry is part of a description the standard defines implicitly (a CD's record area), which no
    /// data description entry writes.</param>
    private static void DeclareTree(SymbolTableWriter into, EntryStore entries, RecordOffsets offsets, DataItem item, bool implicitly)
    {
        var at = WrittenAt(item);
        bool type = DataForests.InTypeDeclaration(item);
        DeclareEntered(into, entries, item, NameClass.Data, item.CobolName ?? "FILLER", at, ids => DataAttributesOf(item, implicitly, offsets, ids),
            required: true);
        foreach (var condition in item.Own88s)
        {
            var c = condition;
            DeclareEntered(into, entries, c, NameClass.Condition, c.Name, c.ClonedFrom is null ? PositionOf(c.DeclaredAt) : at,
                ids => new ConditionAttributes(ids(c.Parent) ?? 0,
                    [.. c.Values.Select(static v => v.High is { } high ? $"{v.Low} THRU {high}" : v.Low)], type), required: true);
        }
        foreach (var index in item.Indexes)
        {
            var ix = index;
            DeclareEntered(into, entries, ix, NameClass.Index, ix.Name, at,
                ids => new IndexAttributes(ids(ix.Table) ?? 0, type ? null : ix.Cell,
                    type ? null : IndexCellNativeType, type), required: true);
        }
        foreach (var child in item.Children) DeclareTree(into, entries, offsets, child, implicitly);
        // §2023:13.18.38.3 SR30: data-name-3 of CAPACITY IN "shall be treated as though implicitly defined at the same level as the
        // entry containing the OCCURS clause". The register is the view DynamicResolve mints for the table; a type declaration's
        // table has none (it is minted where the type is used). A register SR30 refused as a duplicate was never declared, so it has
        // no entry of the bind's (the compilation reports the refusal).
        if (item.OccursSpec is { CapacityName: { } capacity, CapacityRegister: { } register })
            DeclareEntered(into, entries, register, NameClass.CapacityRegister, capacity, at, ids => RegisterAttributesOf(register, item, ids),
                required: false);
        foreach (var alias in item.Renames66) DeclareTree(into, entries, offsets, alias, implicitly);
    }

    /// <summary>One entry of a RECORD, placed where the record places it: the entry the bind made for <paramref name="symbol"/>
    /// (its class and name are the bind's, and its position is the one the record places it at, or the drift between the two fails
    /// loudly), else, for a declaration the bind refused (a CAPACITY register §2023:13.18.38.3 SR30 refused as a duplicate), the entry
    /// declared here from <paramref name="class"/>, <paramref name="name"/> and <paramref name="at"/>. <paramref name="required"/>: the
    /// class's every declaration enters it (a data-name, FILLER, a condition-name, an index-name), so an entry missing is a defect.</summary>
    private static void DeclareEntered(SymbolTableWriter into, EntryStore entries, object symbol, NameClass @class, string name,
        SymbolPosition at, Func<Func<object, int?>, SymbolAttributes> attributes, bool required)
    {
        if (entries.IdOf(symbol) is { IsSet: true } id)
        {
            if (entries[id].At != at)
                throw new InvalidOperationException($"the symbol table's entry '{name}' stands at {entries[id].At}, its record places it at {at}");
            into.Declare(id, attributes);
        }
        else if (required)
            throw new InvalidOperationException($"the {@class} '{name}' entered no entry where it was declared");
        else
            into.Declare(symbol, @class, name, at, attributes);
    }

    /// <summary>Where a data entry is written, the one answer the table places a data entry by: the entry's own position, or, for
    /// an entry a TYPE or SAME AS clause copied in, the position of the entry that wrote that clause
    /// (<see cref="DataItem.ReferenceSite"/>): the clause's effect is as though the description had been coded in place
    /// (ISO §2023:13.18.57.4 GR1), so a copy belongs to the program, the record and the line of its reference, never to the type
    /// declaration's, whose own entries are listed where they are written. A copy's condition-names and index-names stand on the
    /// same line (<see cref="DeclareTree"/>).</summary>
    private static SymbolPosition WrittenAt(DataItem item) => PositionOf(item.ReferenceSite.DeclaredAt);

    /// <summary>The listed .NET type of an index-name's cell: the <c>long</c> the record struct
    /// and a method declare every INDEXED BY cell as (<c>IndexDeclaration.Cell</c>).</summary>
    private const string IndexCellNativeType = "long";

    private static SymbolPosition PositionOf(WiseOwl.Cobol.Editions.DiagnosticCursor at) => new(at.Line, at.Column);

    /// <summary>A data item's attributes, each read where the binder recorded it. An entry of a
    /// type declaration describes a type and has no storage (ISO §2023:13.18.58.4 GR2: "A type declaration has no storage
    /// associated with it"), so it has no offset, no bytes and no field. A LINKAGE SECTION item describes a formal parameter or
    /// returning item (ISO §2023:13.7.1), whose storage is the activating element's: the compiled code holds no field of its own
    /// for it, only an argument carrier whose form the backend picks per calling convention, so it has no field either.</summary>
    private static DataAttributes DataAttributesOf(DataItem item, bool implicitly, RecordOffsets offsets, Func<object, int?> ids)
    {
        var pic = item.Pic;
        var usage = pic?.Usage ?? item.OwnUsage;
        bool type = DataForests.InTypeDeclaration(item);
        bool ownsField = !item.OwnsNoField && !type && item.Section is not EntrySection.Linkage;
        return new DataAttributes(
            Level: item.Level,
            Parent: item.Parent is { } parent ? ids(parent) : null,
            Section: SectionOf(item.Section),
            Usage: usage is { } u ? UsageFamilies.UsageWord(u) : null,
            Picture: item.PictureText,
            Category: CategoryWord(item.IsGroup || pic is null ? PicCategory.Group : pic.Category),
            OccursMin: item.OccursSpec is { IsDynamic: true } ? null : item.OccursSpec?.Min ?? item.Occurs,
            OccursMax: item.OccursSpec is { IsDynamic: true } ? null : item.OccursSpec?.Max ?? item.Occurs,
            DependingOn: item.OccursSpec?.Depending is { } depending ? ids(depending) : null,
            Indexes: [.. item.Indexes.Select(ix => ids(ix) ?? 0)],
            Redefines: item.RedefinesTarget is { } target ? ids(target) : null,
            RenamesFrom: item.Renames?.From is { } from ? ids(from) : null,
            RenamesThru: item.Renames?.Thru is { } thru ? ids(thru) : null,
            Global: item.Writes(DataClauseKind.Global),
            External: item.IsDescribedExternal,
            Based: item.IsBased,
            Offset: type || item.IsDynamicTable || item.Parent is { IsDynamicTable: true } ? null : offsets.OffsetInRootWithEveryIndexOne(item),
            Length: ItemLength.Positions(item),
            Bytes: type ? null : RecordLayout.OccupiedBytes(item),
            NativeField: ownsField ? item.ClrName : null,
            NativeType: ownsField ? item.ListedFieldType : null,
            TypeDeclaration: type,
            Implicit: implicitly,
            DynamicCapacity: item.OccursSpec is { IsDynamic: true } dynamic
                ? new DynamicCapacityAttributes(dynamic.InitialCap, dynamic.ExpectedMax, dynamic.Initialized,
                    dynamic.CapacityRegister is { } capacityRegister ? ids(capacityRegister) : null)
                : null,
            CapacityOf: null,
            Property: item.Property is { PlacementRefused: false });
    }

    /// <summary>Declare the communication description entry <paramref name="cd"/>: its cd-name (§1985:XIV.2.2), then the implicit
    /// description of its record area, each entry of it marked implicit. The level-1 entries written after the CD are roots of their
    /// own (<see cref="Declarations"/>).</summary>
    private static void DeclareCommunication(SymbolTableWriter into, EntryStore entries, RecordOffsets offsets, SymbolId id,
        CommunicationDescription cd)
    {
        into.Declare(id, ids => new CommunicationAttributes(
            cd.Format switch
            {
                CommunicationFormat.Input => "INPUT",
                CommunicationFormat.Output => "OUTPUT",
                CommunicationFormat.InputOutput => "I-O",
                _ => throw new ArgumentOutOfRangeException(nameof(cd), cd.Format, "a CD format with no word"),
            },
            cd.IsInitial, ids(cd.Area) ?? 0, [.. cd.Records.Select(ids).OfType<int>()]));
        DeclareTree(into, entries, offsets, cd.Area, implicitly: true);
    }

    /// <summary>A named CAPACITY register's attributes: an implicit item at the level of its <paramref name="table"/>
    /// (§2023:13.18.38.3 SR30), whose value is the table's capacity; it is a view of the table, so it has no storage of its own.</summary>
    private static DataAttributes RegisterAttributesOf(DataItem register, DataItem table, Func<object, int?> ids) => new(
        Level: table.Level,
        Parent: table.Parent is { } parent ? ids(parent) : null,
        Section: SectionOf(table.Section),
        Usage: register.Pic is { } pic ? UsageFamilies.UsageWord(pic.Usage) : null,
        Picture: null,
        Category: CategoryWord(register.Pic?.Category ?? PicCategory.Numeric),
        OccursMin: null, OccursMax: null, DependingOn: null, Indexes: [], Redefines: null, RenamesFrom: null, RenamesThru: null,
        Global: false, External: false, Based: false,
        Offset: null,
        Length: ItemLength.Positions(register),
        Bytes: null, NativeField: null, NativeType: null,
        TypeDeclaration: false,
        Implicit: true,
        DynamicCapacity: null,
        CapacityOf: ids(table),
        Property: false);

    /// <summary>The section of the data division an entry is described in.</summary>
    private static DataSection SectionOf(EntrySection? section) => section switch
    {
        EntrySection.File => DataSection.File,
        EntrySection.WorkingStorage => DataSection.WorkingStorage,
        EntrySection.LocalStorage => DataSection.LocalStorage,
        EntrySection.Linkage => DataSection.Linkage,
        EntrySection.Communication => DataSection.Communication,
        _ => DataSection.Other,
    };

    /// <summary>A category as the standard names it (ISO §2023:8.5.2): the enum member's words, hyphenated and in upper case.</summary>
    private static string CategoryWord(PicCategory category)
    {
        string name = category.ToString();
        var word = new System.Text.StringBuilder(name.Length + 4);
        for (int i = 0; i < name.Length; i++)
        {
            if (i > 0 && char.IsUpper(name[i])) word.Append('-');
            word.Append(char.ToUpperInvariant(name[i]));
        }
        return word.ToString();
    }

    /// <summary>Declare the report description entry <paramref name="report"/>, then each of its report group description entries
    /// in the order written (ISO §2023:13.15): an entry's owner is the nearest entry before it of a lower level-number, a level-1
    /// entry's the report. Each entry is described by the item its data-name names (<see cref="ReportEntry.Item"/>): a SUM
    /// entry's sum counter (ISO §2023:13.18.54.4 GR5), another entry's printable or unprintable item, and a group entry by none.
    /// Each entry is the bind's (<c>ReportNames.EnterReportEntries</c>, keyed by the written entry), and the item it describes answers the
    /// same entry, so an attribute naming the item (a COBOL-85 DEPENDING ON a sum counter) names the entry.</summary>
    private static void DeclareReport(SymbolTableWriter into, EntryStore entries, SymbolId id, ReportModel report)
    {
        into.Declare(id, ids => new ReportAttributes(report.File is { } file ? ids(file) : null, report.IsGlobal));
        var counters = report.SumFamilies.Select(static f => f.Register).ToHashSet(ReferenceEqualityComparer.Instance);
        var chain = new List<(int Level, object Symbol)>();
        foreach (var entry in report.WrittenEntries)
        {
            int level = entry.Level;
            while (chain.Count > 0 && chain[^1].Level >= level) chain.RemoveAt(chain.Count - 1);
            object owner = chain.Count > 0 ? chain[^1].Symbol : report;
            var item = entry.Item;
            bool counter = item is not null && counters.Contains(item);
            var entryId = entries.IdOf(entry);
            if (!entryId.IsSet) throw new InvalidOperationException($"the report group description entry at line {entry.At.Line} entered no entry");
            into.Declare(entryId, ids => ReportEntryAttributesOf(level, ids(owner), item, counter));
            object symbol = entries[entryId].Symbol;   // the written entry, which the report's own answers
            if (item is not null) into.Alias(item, symbol);
            chain.Add((level, symbol));
        }
    }

    /// <summary>A report group description entry's attributes (<see cref="DeclareReport"/>). A report group entry is composed into a
    /// report line when the report is generated and is stored nowhere else, so it has no offset, bytes or field. A sum counter
    /// (<paramref name="counter"/>) is "a conceptual data item that behaves as a data item of the category numeric", whose digits
    /// are derived from the entry's PICTURE (ISO §2023:13.18.54.4 GR1): it has that category and that many positions, and no
    /// PICTURE or USAGE of its own.</summary>
    private static DataAttributes ReportEntryAttributesOf(int level, int? owner, DataItem? item, bool counter) => new(
        Level: level,
        Parent: owner,
        Section: DataSection.Report,
        Usage: !counter && item?.Pic is { } pic ? UsageFamilies.UsageWord(pic.Usage) : null,
        Picture: counter ? null : item?.PictureText,
        Category: CategoryWord(item?.Pic?.Category ?? PicCategory.Group),
        OccursMin: null, OccursMax: null, DependingOn: null, Indexes: [], Redefines: null, RenamesFrom: null, RenamesThru: null,
        Global: false, External: false, Based: false,
        Offset: null,
        Length: item is null ? null : ItemLength.Positions(item),
        Bytes: null, NativeField: null, NativeType: null,
        TypeDeclaration: false,
        Implicit: false,
        DynamicCapacity: null,
        CapacityOf: null,
        Property: false);

    private static FileNameAttributes FileAttributesOf(FileModel file, Func<object, int?> ids) =>
        new(file.IsSortMerge,
            file.Organization switch
            {
                FileOrganization.Sequential => "SEQUENTIAL",
                FileOrganization.LineSequential => "LINE SEQUENTIAL",
                FileOrganization.Relative => "RELATIVE",
                FileOrganization.Indexed => "INDEXED",
                _ => throw new ArgumentOutOfRangeException(nameof(file), file.Organization, "a file organization with no word"),
            },
            file.AccessMode switch
            {
                FileAccessMode.Sequential => "SEQUENTIAL",
                FileAccessMode.Random => "RANDOM",
                FileAccessMode.Dynamic => "DYNAMIC",
                _ => throw new ArgumentOutOfRangeException(nameof(file), file.AccessMode, "an access mode with no word"),
            },
            [.. file.Records.Select(ids).OfType<int>()],
            file.IsExternal, file.IsGlobal,
            file.PrimeKey is { } prime ? KeyOf(prime, duplicates: false, ids) : null,
            [.. file.AlternateKeys.Select(alternate => KeyOf(alternate.Key, alternate.Duplicates, ids))],
            file.RelativeKeyItem is { } relative ? ids(relative) : null,
            file.ConnectorKey.Text,
            NamingConvention.InstanceFileKeyName(file));

    /// <summary>A key as the file control entry writes it (<see cref="RecordKey.Face"/>) and the entries it is made of.</summary>
    private static FileKey KeyOf(RecordKey key, bool duplicates, Func<object, int?> ids) =>
        new(key.Face, [.. key.Segments.Select(ids).OfType<int>()], duplicates);

}

/// <summary>
/// The writer of the finished symbol table: each element's table
/// declares its names into it (<see cref="SymbolTableFinish"/>), and <see cref="Snapshot"/> makes the plain-valued
/// <see cref="SymbolTableSnapshot"/> the listing reads. An entry's id is its 1-based declaration order; an attribute that names
/// another symbol (a parent, a REDEFINES object, a DEPENDING ON object) names that symbol's id, which every element's
/// declarations have been made before any attribute is read.
/// </summary>
internal sealed class SymbolTableWriter(EntryStore bound)
{
    private readonly List<(NameClass Class, string Name, string Written, SymbolPosition At, Func<Func<object, int?>, SymbolAttributes> Attributes,
        object Symbol)> _entries = [];
    private readonly Dictionary<object, int> _ids = new(ReferenceEqualityComparer.Instance);

    /// <summary>Write the entry <paramref name="id"/> the bind made (once) as the next entry, with its class, name and position.</summary>
    public void Declare(SymbolId id, Func<Func<object, int?>, SymbolAttributes> attributes)
    {
        var entry = bound[id];
        Declare(entry.Symbol, entry.Class, entry.Name, entry.At, attributes, entry.Written);
    }

    /// <summary>Declare <paramref name="symbol"/> (once) as the next entry: a name whose declaration enters no entry of the bind's
    /// yet (<c>SymbolTableFinish.DeclareEntered</c>).</summary>
    public void Declare(object symbol, NameClass nameClass, string name, SymbolPosition at,
        Func<Func<object, int?>, SymbolAttributes> attributes, string? written = null)
    {
        if (!_ids.TryAdd(symbol, _entries.Count + 1))
            throw new InvalidOperationException($"the symbol table declared '{name}' twice");
        _entries.Add((nameClass, name, written ?? name, at, attributes, symbol));
    }

    /// <summary>Make <paramref name="other"/> name the entry <paramref name="symbol"/> was written as (the item a report group
    /// description entry describes names the entry).</summary>
    public void Alias(object other, object symbol) => _ids.TryAdd(other, _ids[symbol]);

    /// <summary>The finished table: every entry with its attributes, each read now, and the occurrences the bind recorded of it,
    /// joined by the bind's entry id. <paramref name="repeated"/> gives each entry of a later expansion the first expansion's of the same word.</summary>
    public SymbolTableSnapshot Snapshot(IReadOnlyDictionary<SymbolId, SymbolId> repeated)
    {
        int? IdOf(object symbol) => _ids.TryGetValue(symbol, out int id) ? id : null;
        var occurrences = bound.RecordsReferences
            ? bound.Occurrences().ToLookup(static o => o.Entry, static o => o.Occurrence)
            : null;
        IReadOnlyList<SymbolOccurrence> OccurrencesOf(object symbol) =>
            occurrences is not null && bound.IdOf(symbol) is { IsSet: true } id && occurrences.Contains(id) ? [.. occurrences[id]] : [];
        return new SymbolTableSnapshot([.. _entries.Select((e, i) =>
            new SymbolEntry(i + 1, e.Class, e.Written, e.At, e.Attributes(IdOf), OccurrencesOf(e.Symbol), CobolNames.UpperFold(e.Name),
                repeated.TryGetValue(bound.IdOf(e.Symbol), out var first) ? IdOf(bound[first].Symbol) : null))]);
    }
}
