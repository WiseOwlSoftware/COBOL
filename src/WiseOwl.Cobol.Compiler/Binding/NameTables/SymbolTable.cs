// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

/// <summary>
/// The one scope-aware name resolver. Its semantics:
/// <list type="bullet">
/// <item>§2023:8.4.6.2.1 rule 3a / §2023:11.7.4 GR5, a method-local name replaces (never unions with) the object/program
/// name: a lookup consults the scope's method overlay first and falls through to the global maps only when the
/// overlay has no entry for the name. §2023:11.7.4 GR5 reads: "If a given user-defined word is defined in the data division
/// of this method definition and in the data division of the containing object definition, the use of that word
/// in this method refers to the declaration in this method. The declaration in the containing object definition
/// is inaccessible to this method."</item>
/// <item>§2023:8.4.6.2.3, a method-local data-name shadows an object-level index-name of the same spelling
/// (<c>IndexCandidates</c> returns null; without this every index-first consumer would silently
/// bind the subscript/SET target to the object's index cell, a torn read/write of the wrong storage).</item>
/// <item>§2023:11.7.4 GR5 index privacy, a method-local index-name has its own cell, never the shared global one.</item>
/// <item>§2023:8.4.6.2.1 GR3 for a contained program, the unit map holds its own names and every container's global
/// names, each at its nesting depth, and <see cref="NameTables.DataNames.NearestDeclaring{T}(List{T}, Func{T, DataItem})"/> narrows a qualified candidate set to the
/// nearest declaring source element.</item>
/// </list>
/// <para>The names are held by the per-class tables this type creates (<see cref="DataNames"/>, <see cref="ConditionNames"/>,
/// <see cref="Indexes"/>, ...) over the owning <see cref="DataBinder"/>'s state. One table per binder:
/// COBOL name scopes are per-unit (each program/class forest has its own namespace), so the table lives on
/// <see cref="DataBinder.Symbols"/> rather than on the compilation record.</para>
/// </summary>
public sealed class SymbolTable
{
    private readonly DataBinder _data;

    internal SymbolTable(DataBinder data)
    {
        _data = data;
        // The group's entries; a binder outside every compilation
        // group (a unit test's, the parameter-name screen of OoExpansion) is a group of its own.
        Entries = new ElementEntries(data.Elements?.Entries ?? new EntryStore(), this);
        MethodTiers = new MethodTiers(NewDeclaredWords);
        Words = NewDeclaredWords();
        Configuration = new ConfigurationNames(Entries, NearerNameHides);
        Communication = new CommunicationNames(Entries, data.State.Communication);
        DebugRegisters = new DebugRegisterNames(Entries, data.State.Implicit, data.TakeUid);
        Procedures = new ProcedureNames(Entries);
        Prototypes = new PrototypeNames(Entries);
        Files = new FileNames(Entries, data.State.Files, data.State.Inherited, NearerNameHides);
        Reports = new ReportNames(Entries, data.ClauseSyntax, data.State.Reports, data.State.Require, data.Edition.DialectLevel, NearerNameHides);
        Constants = new ConstantNames(Entries, MethodTiers, () => data.Oo.CurrentMethodScope,
            d => data.Constants.BindDeclaredConstant(d, demanded: true), NearerNameHides);
        Types = new TypeNames(Entries, MethodTiers, data.State.Forest, data.ScopeOf, () => data.ActiveScope, NearerNameHides);
        QualifierChains = new QualifierChains(Communication, Files);
        DataNames = new DataNames(Entries, MethodTiers, data.State.Forest, Types);
        ConditionNames = new ConditionNames(Entries, MethodTiers, Types, DataNames, QualifierChains);
        Indexes = new IndexNames(Entries, MethodTiers, data.State.Forest, Types, QualifierChains.IndexQualifierChainMatches, NearerNameHides);
        CapacityRegisters = new CapacityRegisterNames(Entries, MethodTiers, data.State.Forest, () => data.ActiveScope, data.State.Require,
            () => data.Oo.BoundMethods.Select(static m => m.DataScope));
        NameSet = new NameSet(this, data.State.Forest, data.State.Reports, data.State.Screens, data.State.Inherited);
        Declared = new Declarations(this, data);
    }

    /// <summary>This element's handle on the group's entries (<see cref="ElementEntries"/>): every class table enters and records
    /// through it.</summary>
    internal ElementEntries Entries { get; }

    /// <summary>The CONFIGURATION SECTION names of this element (<see cref="ConfigurationNames"/>).</summary>
    internal ConfigurationNames Configuration { get; }

    /// <summary>The cd-names of this element (<see cref="CommunicationNames"/>).</summary>
    internal CommunicationNames Communication { get; }

    /// <summary>The REPOSITORY paragraph's PROPERTY specifiers in scope (<see cref="PropertyNames"/>).</summary>
    internal PropertyNames Properties { get; } = new();

    /// <summary>The DEBUG-ITEM register names of this element (<see cref="DebugRegisterNames"/>).</summary>
    internal DebugRegisterNames DebugRegisters { get; }

    /// <summary>The paragraph-names and section-names of this element and its methods (<see cref="ProcedureNames"/>).</summary>
    internal ProcedureNames Procedures { get; }

    /// <summary>The REPOSITORY paragraph's program and function specifiers in scope, their prototypes and the containing
    /// definitions (<see cref="PrototypeNames"/>).</summary>
    internal PrototypeNames Prototypes { get; }

    /// <summary>The file-names and record-key-names of this element (<see cref="FileNames"/>).</summary>
    internal FileNames Files { get; }

    /// <summary>The REPORT SECTION's names of this element (<see cref="ReportNames"/>).</summary>
    internal ReportNames Reports { get; }

    /// <summary>The constant-names of this element and its methods, and the containers' GLOBAL ones (<see cref="ConstantNames"/>).</summary>
    internal ConstantNames Constants { get; }

    /// <summary>The type-names of this element and its methods, and the containers' GLOBAL ones (<see cref="TypeNames"/>).</summary>
    internal TypeNames Types { get; }

    /// <summary>The one qualification walk the data-name, condition-name and index-name candidates share (<see cref="NameTables.QualifierChains"/>).</summary>
    internal QualifierChains QualifierChains { get; }

    /// <summary>The data-names, screen-names and data entries of this element and its methods (<see cref="NameTables.DataNames"/>).</summary>
    internal DataNames DataNames { get; }

    /// <summary>The condition-names of this element and its methods (<see cref="NameTables.ConditionNames"/>).</summary>
    internal ConditionNames ConditionNames { get; }

    /// <summary>The index-names of this element and its methods, and the containers' GLOBAL ones (<see cref="IndexNames"/>).</summary>
    internal IndexNames Indexes { get; }

    /// <summary>The named CAPACITY registers of this element and its methods (<see cref="CapacityRegisterNames"/>).</summary>
    internal CapacityRegisterNames CapacityRegisters { get; }

    /// <summary>Is <paramref name="name"/> declared as a name of the configuration-section class <paramref name="class"/> (this
    /// element's own or inherited)? Records nothing: the question a disambiguation or a declaration asks, never a reference's
    /// resolution.</summary>
    internal bool DeclaresConfigurationName(NameClassOf @class, string name) => @class.Declares(this, NameKeys.Key(name));

    /// <summary>Takes the containing element's configuration-section names and REPOSITORY specifiers (§2023:12.3.4 GR1;
    /// <see cref="ConfigurationNames.InheritFrom"/>), each table in turn. <see cref="ConfigurationStep"/> only.</summary>
    internal void InheritConfigurationNames(SymbolTable container)
    {
        Configuration.InheritFrom(container.Configuration);
        Prototypes.InheritFrom(container.Prototypes); // §2023:12.3.8.4 GR10, §2023:12.3.4 GR1: the REPOSITORY's program and function specifiers
        Properties.InheritFrom(container.Properties); // §2023:12.3.4 GR1: and its PROPERTY specifiers
    }

    /// <summary>Each METHOD's own tables of every name class, by its name scope, and the one answer to whether a method declares
    /// a word (<see cref="NameTables.MethodTiers"/>).</summary>
    internal MethodTiers MethodTiers { get; }

    /// <summary>The words this element's own divisions declare, known before anything binds (<see cref="DeclaredWords"/>).</summary>
    internal DeclaredWords Words { get; }

    private DeclaredWords NewDeclaredWords() => new(key => Types.DeclaredOrInherited(key),
        (key, qualifiers) => (DataNames.ElementItems(key) ?? []).Where(item => QualifierChains.QualifierChainMatches(item, qualifiers)));

    /// <summary>The words <paramref name="method"/>'s data division declares (null: this element's own divisions).</summary>
    internal DeclaredWords WordsOf(OoMethodDataScope? method) => method is null ? Words : MethodTiers.Of(method).Words;

    /// <summary>The one enumeration of the name set's classes and its resolver (<see cref="NameTables.NameSet"/>).</summary>
    internal NameSet NameSet { get; }

    /// <summary>The data division's declaration questions, answered as facts (<see cref="Declarations"/>).</summary>
    internal Declarations Declared { get; }

    /// <summary>The declaration funnel's report-once sets of this element (<see cref="DeclarationRefusals"/>).</summary>
    internal DeclarationRefusals Refusals { get; } = new();

    /// <summary>ISO §2023:8.4.6.2.1 GR3 for a data-name reference, the one narrowing of a qualified SET, in every lookup that has one
    /// (<see cref="TryResolveUnqualified"/>; <see cref="DataNameCandidates"/>, which applies the qualifier walk and passes the
    /// survivors): <see cref="NameTables.DataNames.NearestDeclaring{T}(List{T}, Func{T, DataItem})"/> keeps the survivors of the nearest declaring source element, and that tier
    /// stands only when no declaration of §1985:X.1.3.8.2 GR1's set, reached by the written
    /// <paramref name="qualifiers"/>, is nearer (<see cref="NearerNameHides"/>): "If the name is declared in
    /// program B, the object in program B is the referenced object" (GR3a), whatever class B declares it as. A nearer report entry,
    /// condition-name, file-name or report-name, index-name, cd-name,
    /// constant-name or CAPACITY register leaves no survivor; the caller then meets an unidentified reference and its own verdict
    /// says what the name is declared as (<see cref="Declarations.OtherThanData"/>, or the report entry's refusal,
    /// §2023:13.8.6.2.3), instead of using a container's GLOBAL item the nearer declaration hides.</summary>
    private List<DataItem> NearestDeclaringData(List<DataItem> candidates, string name, IReadOnlyList<string> qualifiers)
    {
        var tier = DataNames.NearestDeclaring(candidates, static i => i);
        if (tier.Count == 0) return tier;
        return NearerNameHides(name, qualifiers, _data.State.Forest.DeclaringDepth(tier[0])) ? [] : tier;
    }

    /// <summary>The condition-name twin of <see cref="NearestDeclaringData"/>: the nearest declaring source element's
    /// condition-names, or none when a declaration of the spelling is declared nearer
    /// (<see cref="NameTables.NameSet.DeclaredNearerInNameSet"/>). The CAPACITY register is the one class not asked
    /// here: it has one lookup, which judges the written reference, and
    /// <c>ConditionBinder.ConditionOf</c> asks that one of a condition-name. The caller's own verdict then says what the name is
    /// declared as.</summary>
    private List<Condition88> NearestDeclaringConditions(List<Condition88> candidates, string name, IReadOnlyList<string> qualifiers)
    {
        var tier = DataNames.NearestDeclaring(candidates, static c => c.Parent);
        if (tier.Count == 0) return tier;
        return NameSet.DeclaredNearerInNameSet(name, qualifiers, _data.State.Forest.DeclaringDepth(tier[0].Parent),
                NameSetClass.All & ~NameSetClass.CapacityRegister)
            ? []
            : tier;
    }

    /// <summary>Is <see cref="NearestDeclaringConditions"/>' empty answer for <paramref name="candidates"/> (the
    /// level-88s the written <paramref name="qualifiers"/> reach) the work of an ordinary data item of the spelling
    /// declared in a nearer source element (ISO §2023:8.4.6.2.1 GR3a)? A condition-only position then meets a reference that
    /// names a data item, which is neither a misqualified condition-name nor an undeclared one.</summary>
    private bool NearerDataItemHidesConditions(List<Condition88> candidates, string name, IReadOnlyList<string> qualifiers)
    {
        var tier = DataNames.NearestDeclaring(candidates, static c => c.Parent);
        return tier.Count != 0
            && NameSet.DeclaredNearerInNameSet(name, qualifiers, _data.State.Forest.DeclaringDepth(tier[0].Parent), NameSetClass.DataItem);
    }

    /// <summary>Whether an unqualified data-name reference names any data item: <see cref="NameTables.DataNames.TryResolve"/>'s set narrowed
    /// by <see cref="NearestDeclaringData"/> (ISO §2023:8.4.6.2.1 GR3; with no qualifier to apply, the nearest declaring
    /// source element's items are the whole set, and a report entry of a nearer one hides them all). False when the
    /// word names no data item here, or only items a nearer report entry hides. A caller that picks among the
    /// candidates by kind (the FUNCTION-POINTER of §2023:8.4.3.2.3 SR4, a dynamic-capacity table) filters this set, never the
    /// raw one: filtering first skips a nearer declaration of another kind (or counts a container's hidden global of
    /// the same kind as a rival) and so resolves the name to an item §2023:8.4.6.2.1 GR3a makes inaccessible.</summary>
    internal bool TryResolveUnqualified(string name, Scope scope)
    {
        if (!DataNames.TryResolve(NameKeys.Key(name), scope, out var items)) return false;
        return NearestDeclaringData(items, name, []).Count != 0;
    }

    /// <summary>The one hide of a container's GLOBAL name, of any class (ISO §2023:8.4.6.2.1 GR3; §1985:X.1.3.8.2 GR3): is the
    /// spelling, reached by the written <paramref name="qualifiers"/>, declared as anything in a source element nearer than
    /// <paramref name="depth"/>, the containment distance of the element that declares the inherited name (1 = the direct container)?
    /// "a) If the name is declared in source element B, the item in source element B is the referenced item. b) ... 1. The item in
    /// source element A if the name is declared in source element A. 2. The item in the containing source element if the name is not
    /// declared in source element A and is declared in the source element containing source element A." Every class table asks it at its
    /// own lookup (the constant-names, symbolic-characters, file-names, report-names, type-names, index-names, CAPACITY registers,
    /// record-key-names and data-names here, a container's sum counter in <c>CounterResolver</c>, a GLOBAL screen in <see cref="WritesScreenName"/>),
    /// so the answer never depends on when it is asked: an entry of this element still to bind declares its name already
    /// (<see cref="Words"/>). At equal depth nothing is nearer and the asking class keeps the reference. A method's own names are the one
    /// tier nearer still, asked at reference time (<see cref="OoDataBinder.ActiveMethodDeclares"/>).</summary>
    internal bool NearerNameHides(string name, IReadOnlyList<string> qualifiers, int depth) =>
        NameSet.DeclaredNearerInNameSet(name, qualifiers, depth, NameSetClass.All);

    /// <summary>Whether a reference of this element writes <paramref name="name"/>, reached by <paramref name="qualifiers"/>, as a
    /// screen-name: a screen section it can name declares the word, and no nearer declaration of any class takes the reference
    /// (<see cref="NearerNameHides"/>; a method's own names are nearer than its definition's screen section). A name whose screen entry
    /// was refused is bound to no record and still is one.</summary>
    internal bool WritesScreenName(string name, IReadOnlyList<string> qualifiers) =>
        DataNames.DeclaresScreenName(name) && !_data.Oo.ActiveMethodDeclares(name)
        && !(ScreenSection.ScreenNames.NearestDepth(_data.State.Screens, name, qualifiers) is { } depth
            && NearerNameHides(name, qualifiers, depth));

    /// <summary>The screen items a reference of this element names (<see cref="ScreenSection.ScreenNames.Resolve"/>), none when the word
    /// is not written as a screen-name here (<see cref="WritesScreenName"/>).</summary>
    internal IReadOnlyList<Bound.Screens.ScreenItemModel> ScreenItemsNamed(string name, IReadOnlyList<string> qualifiers) =>
        WritesScreenName(name, qualifiers) ? ScreenSection.ScreenNames.Resolve(_data.State.Screens, name, qualifiers) : [];

    /// <summary>Makes one container GLOBAL item (no recursion: <c>DataBinder.InheritGlobalSubtree</c> walks the subtree) visible here,
    /// <paramref name="depth"/> containment levels out (ISO §2023:13.18.27.4 GR2, "may reference that name without describing it
    /// again"): its declaring depth (<see cref="ForestSlice.Inherit"/>), its data-name and the condition-names associated with it, its index-names and
    /// its CAPACITY register. A register the container refused (SR30's COBOL1523) failed that compile and has none to inherit.</summary>
    internal void InheritGlobalItem(DataItem item, int depth)
    {
        _data.State.Forest.Inherit(item, depth);
        if (item.CobolName is { } name) DataNames.DeclareDataName(item, name, null);
        foreach (var cond in item.Own88s) ConditionNames.DeclareConditionName(cond, null);
        foreach (var index in item.Indexes) Indexes.Inherit(index, depth);
        if (item.OccursSpec is { CapacityName: { } cap, CapacityRegister: not null }) CapacityRegisters.DeclareCapacityRegister(null, cap, item);
    }

    /// <summary>The names the reports of this element declare: the data-name of every report group description entry
    /// (the group's own, an intermediate group entry's, a printable entry's, a sum counter's, an unprintable SOURCE entry's), each spelling once, the first written, and whether an entry
    /// of the name holds a SUM clause. Read off the written entries (<see cref="ReportModel.NamedEntries"/>). A report is asked for its names by every word of every operand of its entries, so they
    /// are one table; it is made again when an entry has been added.</summary>
    internal IReadOnlyDictionary<string, bool> ReportEntryNames()
    {
        var reports = _data.State.Reports.Declared;
        int entries = reports.Sum(r => r.NamedEntries.Count);
        if (_reportEntryNames is { } known && known.Reports == reports.Count && known.Entries == entries) return known.Names;
        var names = new Dictionary<string, bool>(CobolNames.Comparer);
        foreach (var entry in reports.SelectMany(r => r.NamedEntries))
            if (entry.Name is { } name)
                names[name] = entry.IsSumCounter || names.GetValueOrDefault(name);
        _reportEntryNames = (reports.Count, entries, names);
        return names;
    }

    private (int Reports, int Entries, IReadOnlyDictionary<string, bool> Names)? _reportEntryNames;

    /// <summary>The report-section-exclusive names of this element, in the order written: those of <see cref="ReportEntryNames"/> that no data description entry of this element also declares: a name also
    /// declared in ordinary storage resolves there (§2023:8.4.2.1), so it is no report-section reference. The set §2023:13.18.16.3 SR2 asks of a CONTROL operand and
    /// §2023:13.15.3 SR16 of a PRESENT WHEN condition.</summary>
    internal List<string> ReportSectionOnlyNames() => [.. ReportEntryNames().Keys.Where(name => !DataNames.DeclaresOwnDataName(name))];

    /// <summary>The words of <paramref name="words"/> that are ISO §2023:8.4.2.3.3 SR8's report section counters
    /// (<see cref="Declarations.IsReportSubscriptCounter"/>), each spelling once, in the order first written.</summary>
    internal IEnumerable<string> ReportSubscriptCountersIn(IEnumerable<string> words)
    {
        var seen = new HashSet<CobolName>();
        foreach (var word in words)
            if (Declared.IsReportSubscriptCounter(word) && seen.Add(NameKeys.Key(word)))
                yield return word;
    }

    /// <summary>The one answer to "is this data-name defined elsewhere in the source element?", for the data-names a clause defines
    /// implicitly: a VARYING clause's data-name-1 (§2023:13.18.64.3 SR2, in a report group description entry and in a data description entry)
    /// and a CAPACITY phrase's data-name-3 (§2023:13.18.38.3 SR30). What defines <paramref name="name"/>, as the message says it, in the
    /// source element of <paramref name="method"/> (this element when null), or null: a data item, a report section entry, or one of the
    /// types that §2023:8.3.2.2 exception 3 lets share a data-name's word (a constant-name, record-key-name or property-name), which is a
    /// definition of the word all the same. A word of any OTHER type is §2023:8.3.2.2's conflict, which the declaration funnel refuses
    /// (<see cref="UserWordDeclarations.DeclareUserWord(string, UserWordKind)"/>), so the clause announces its data-name there too. A container's GLOBAL name is
    /// defined in another source element, which this element's declaration hides (§2023:8.4.6.2.1 GR3). Asked once every entry and
    /// constant of the element is bound. The registers of the CAPACITY phrases are <see cref="CapacityRegisterNames"/>'.</summary>
    internal string? DefinedElsewhere(OoMethodSymbol? method, string name)
    {
        if (DataNames.DeclaresInElement(name, method?.DataScope)) return "a data item";
        if (method is null && Declared.IsReportSectionOnlyName(name)) return "a report group description entry";
        var words = method is null ? _data.OwnWords : _data.Elements?.CensusOf(method);
        return words?.DefinedBesideDataNames(name) is { } kind ? $"a {kind.Spelling(_data.Edition.Edition)}" : null;
    }

    /// <summary>§2023:13.18.38.3 SR30, "Data-name-3 shall not be defined elsewhere in the source element": whether a register named
    /// <paramref name="name"/> on <paramref name="table"/> is defined elsewhere (<see cref="DefinedElsewhere"/>, in this element or in
    /// <paramref name="method"/> when the table is a method's) or is the register of another written entry
    /// (<see cref="CapacityRegisterNames.DuplicatesRegister"/>).</summary>
    internal bool DuplicatesCapacityRegister(OoMethodSymbol? method, string name, DataItem table) =>
        DefinedElsewhere(method, name) is not null || CapacityRegisters.DuplicatesRegister(method?.DataScope, name, table);

    /// <summary>
    /// The lookup from a written name to a symbol of an element's tables (an
    /// object-class-name or interface-name is the compilation group's, identified by its twin <see cref="ObjectClassNames.Lookup"/>):
    /// <paramref name="written"/>
    /// is the name as the parser read it, <paramref name="wanted"/> the class its position admits, whose token fixes the type of
    /// the answer (<see cref="NameClasses"/>). Null when the name denotes no symbol of that class here. <paramref name="report"/>
    /// says whether this is the reference itself (true) or a probe that classifies a word before the reference is resolved
    /// (false); an occurrence is recorded (for the listing) for a reference and none for a probe, so a probe followed by its resolution
    /// is one occurrence. <paramref name="reach"/> narrows a file-name position that names only this element's own entries
    /// (<see cref="NameReach.Own"/>). <paramref name="reportSite"/> is where a REPORT SECTION clause's name is written (its report
    /// and the VARYING counters in scope, <see cref="ReportSite"/>), read only by the sum-counter and VARYING classes. A
    /// report-section reference that may reach several entries (a report group, a sum counter, a report entry) answers every
    /// candidate (<see cref="ReportCandidates{T}"/>), and the class's own funnel words two or more. A procedure-name is
    /// <see cref="IdentifyProcedure"/>'s.
    /// <para>A function-prototype-name (<see cref="NameClasses.FunctionPrototype"/>) is keyed by the word the &gt;&gt;COBOL-WORDS
    /// directive made of its token (<see cref="FunctionWord"/>, §2023:7.3.10.4 GR2 to GR4), the name every function-name lookup
    /// reads, never the token's text a second time.</para>
    /// <para>A name is one word, and a COBOL word is one token (<c>cobolWord</c> in CobolWords.g4), so the key is that token's
    /// text. A context of several tokens is no name and denotes nothing: its <c>GetText()</c> glues the tokens, so
    /// <c>A - B</c> would read as the file-name <c>A-B</c> and <c>F OF G</c> as <c>FOFG</c>. The rule lives here, once, so no caller can hand the table a glued text. A reference rule's context is the
    /// exception, and its class reads the words from its children: a REPORT SECTION name (<see cref="NameReading.Context"/>), and
    /// a procedure-name (<c>ProcedureNames.ProcedureWords</c>).</para>
    /// </summary>
    internal IdentifiedName<T>? Identify<T>(ParserRuleContext written, NameClassOf<T> wanted, bool report,
        NameReach reach = NameReach.Visible, ReportSite reportSite = default) where T : class
    {
        CobolName key = default;
        (T? Symbol, SymbolId Id) answer = wanted.Reading switch
        {
            NameReading.Context => wanted.Resolve(this, written, key, reach, reportSite),
            NameReading.FunctionWord => written.Start is { } only && written.Stop is { } last && only.TokenIndex == last.TokenIndex
                ? wanted.Resolve(this, written, key = FunctionKey(WrittenWord.Of(only)), reach, reportSite)
                : default,
            _ => NameKeys.WordOf(written) is { } word ? wanted.Resolve(this, written, key = word, reach, reportSite) : default,
        };
        if (answer.Symbol is null) return null;
        // A configuration-section name's reference is a §2023:8.3.2.2 USE of the word in the element it is written in;
        // a probe uses nothing, and records no occurrence (below).
        if (wanted.Use is { } use && report) _data.Words.RecordConfigurationNameUse(written, key.Word, use);
        Entries.Record(ElementEntries.ReferencedEntry(answer.Symbol, answer.Id, _data.Edition.Permissive), written, report);
        return new IdentifiedName<T>(wanted.Class, answer.Symbol, answer.Id);
    }

    /// <summary>
    /// The lookup of a written procedure-name from <paramref name="site"/>, where it is written (its method and its containing
    /// section), which scopes its resolution (<see cref="ProcedureNames.ProcedureNamed"/>): a paragraph, a section, or, when the name denotes
    /// several, their candidates (the reference reports them, and records no occurrence), as the closed answer
    /// <see cref="ProcedureIdentification"/>. <paramref name="report"/> is
    /// <see cref="Identify{T}(ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>'s.
    /// </summary>
    internal ProcedureIdentification? IdentifyProcedure(ParserRuleContext written, bool report, ProcedureSite site)
    {
        var answer = Procedures.ProcedureNamed(written, site);
        if (answer is null) return null;
        Entries.Record(answer.Entry, written, report);
        return answer;
    }

    /// <summary>Is <paramref name="name"/> a paragraph-name or section-name of the scope a reference is written in (the method's, else the
    /// program's)? The procedure-names are a disjoint set of their own, so <see cref="Declarations.NearestDeclaration"/> never answers one.
    /// A declaration question that chooses between two messages: no symbol answers.</summary>
    internal bool DeclaresProcedureName(string name) => Procedures.Declares(name, _data.ActiveScope.Method);

    /// <summary>The key of a function-prototype-name written as <paramref name="written"/>: the word the &gt;&gt;COBOL-WORDS directive
    /// made of the token (<see cref="FunctionWord.Name"/>: resolved once, from the token, never from its text a second
    /// time), or of the text for a word inside a token.</summary>
    private CobolName FunctionKey(WrittenWord written) =>
        NameKeys.Key((written.Start == 0 && written.Length == written.Token.Text.Length
            ? FunctionWord.OfToken(written.Token, _data.CobolWords)
            : FunctionWord.OfWrittenWord(written.Text, _data.CobolWords)).Name);

    /// <summary>
    /// The same lookup for a name no parse rule holds alone:
    /// a whole token the binder reads from a token list (a constant-name subscript of a LENGTH OF operand, §2023:13.10.3
    /// SR3), or a word inside one token (an integer constant-name in a PICTURE character-string's repetition, §2023:13.10.3 SR2,
    /// which the scanner reads as part of the PICTURE string). <see cref="WrittenWord"/> carries the token and the word's span
    /// in it, so the position the listing records is exact. A function-name the binder reads off a token (the reserved
    /// intrinsic-function words, a keyword-omitted reference's head) is identified so too. A procedure-name is a reference rule and
    /// is never written so, and neither is a configuration-section name or a REPORT SECTION name (each is written in a context).
    /// </summary>
    internal IdentifiedName<T>? Identify<T>(WrittenWord written, NameClassOf<T> wanted, bool report, NameReach reach = NameReach.Visible)
        where T : class
    {
        CobolName key = wanted.Reading switch
        {
            NameReading.Word => NameKeys.Key(written.Text),
            NameReading.FunctionWord => FunctionKey(written),
            _ => throw new ArgumentOutOfRangeException(nameof(wanted), wanted, "a configuration-section or report-section name is written in a context: identify it"),
        };
        var (symbol, id) = wanted.Resolve(this, null, key, reach, default);
        if (symbol is null) return null;
        Entries.Record(ElementEntries.ReferencedEntry(symbol, id, _data.Edition.Permissive), written, report);
        return new IdentifiedName<T>(wanted.Class, symbol, id);
    }

    /// <summary>
    /// The lookup of a written index-name (§2023:8.4.2.2.2 Format 3), a qualified name no parse rule holds with its qualifiers (a
    /// token of a subscript's token list, or read off a <c>dataReference</c>): its §2023:8.4.2.2 candidate set, whose count is the
    /// caller's verdict (<c>NameResolution.ResolveIndexName</c>), or null when the spelling names no index-name visible here (the
    /// reference is then a data-name one). A qualifiable name's identification is its candidate set, typed and unboxed: an
    /// index-name is read at every subscript name, several times per reference, so it answers no <see cref="IdentifiedName{T}"/>
    /// around a boxed set (that would allocate on every such read). <paramref name="report"/> is <see cref="Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>'s:
    /// the occurrence is recorded here when it is true and the set references one (<c>ReferenceUniqueness.Referenced</c>).
    /// </summary>
    internal NameCandidates<IndexDeclaration>? IdentifyIndexName(WrittenQualifiedName written, bool report)
    {
        var candidates = Indexes.IndexCandidates(NameKeys.Key(written.Name), written.QualifierWords, _data.ActiveScope);
        if (report && Entries.RecordsReferences && candidates is { } set && _data.Uniqueness.Referenced(set) is { } one) Entries.Record(Indexes.IndexEntryOf(one), written, report);
        return candidates;
    }

    /// <summary>The file the written file-name identifies at <paramref name="reach"/>, or null: <see cref="Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/> asked for the file-name class, its occurrence recorded when
    /// <paramref name="report"/> is true. The typed file-name question, so a caller outside the binding layer (the flag pass of
    /// compiler.validation) names no compiler.symbols type.</summary>
    internal FileModel? IdentifyFile(Antlr4.Runtime.ParserRuleContext written, bool report, NameReach reach = NameReach.Visible)
        => Identify(written, NameClasses.File, report, reach)?.Symbol;

    /// <summary>The level-01 record among <paramref name="records"/> (<see cref="DataRecordsByName"/>) that the DATA RECORDS clause's
    /// data-name-1 <paramref name="written"/> names (§1985:VII.3.5.3 SR1); null when none does. The clause is the reference itself,
    /// so its occurrence is recorded.</summary>
    internal DataItem? IdentifyDataRecord(ILookup<CobolName, DataItem> records, Frontend.Parsing.CobolParserCore.CobolWordContext written)
    {
        var item = records[NameKeys.Key(written.GetText())].FirstOrDefault();
        if (item is not null) RecordData(item, written, report: true);
        return item;
    }

    /// <summary>The named level-01 records of one file description entry by their names, for <see cref="IdentifyDataRecord"/>.</summary>
    internal ILookup<CobolName, DataItem> DataRecordsByName(IEnumerable<DataItem> records) =>
        records.Where(r => r is { Level: 1, CobolName: not null }).ToLookup(r => NameKeys.Key(r.CobolName!));

    /// <summary>The report the written report-name identifies at <paramref name="reach"/>, or null: <see cref="Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/> asked for the report-name class, its occurrence recorded when
    /// <paramref name="report"/> is true. The typed report-name question, the twin of <see cref="IdentifyFile"/>.</summary>
    internal ReportModel? IdentifyReport(ParserRuleContext written, bool report, NameReach reach = NameReach.Visible)
        => Identify(written, NameClasses.Report, report, reach)?.Symbol;

    /// <summary>Every REPORT SECTION sum counter the written reference may reach within the report it is written in
    /// (<paramref name="within"/>, null outside a report section clause), or null when the name is no counter's
    /// (<see cref="ReportNames.SumCountersReached"/>): the typed sum-counter question, asked of the reference as decomposed, whose
    /// qualifiers are its report group entries and its report-name. It records no occurrence: a nearer or a rival data item may be what
    /// the reference references (<see cref="RecordSumCounter"/>).</summary>
    internal IdentifiedName<ReportCandidates<(ReportModel Report, ReportSumFamily Family)>>? IdentifySumCounter(WrittenReference written,
        ReportModel? within)
    {
        if (Reports.SumCountersReached(written, within) is not { } counters) return null;
        return new(NameClass.SumCounter, counters, default);
    }

    /// <summary>Record the reference <paramref name="written"/> as one to the sum counter of <paramref name="family"/>, once
    /// <c>CounterResolver.SumCounterFamilyFor</c> has decided that a counter is what it references.</summary>
    internal void RecordSumCounter(ReportSumFamily family, WrittenReference written, bool report) =>
        Entries.Record(Entries.EntryOf(family.Entry), written, report);

    // The §2023:8.4.2.2 candidate sets of a written data-name, private to the table.
    // The qualification walk (§2023:8.4.2.2.3 SR4), the one candidate set of a spelling in a
    // scope, the set within one record or region, and the data description entry clause's implicit qualification (§2023:8.4.2.2.1 SR5)
    // are the table's, and a caller hands it the written words: the
    // procedure division a WrittenQualifiedName, a data division clause the WrittenDataName its model keeps.
    // The questions that answer no symbol (whether a spelling is declared, how many declarations the qualifiers reach, whether a
    // candidate's chain carries the written qualifiers) take the words as text: a bool or a count names nothing a caller could
    // use as an operand.

    /// <summary>The written data-name's candidate set in <paramref name="scope"/> (the procedure division's
    /// <see cref="IdentifyDataName(WrittenQualifiedName, bool)"/> asks it in the active scope; the storage-claim scan in the scope of
    /// the method whose procedure division it reads).</summary>
    internal NameCandidates<DataItem> IdentifyDataName(WrittenQualifiedName written, Scope scope, bool report)
    {
        var candidates = DataNameCandidates(written.Name, written.QualifierWords, scope);
        if (report && _data.Uniqueness.Referenced(candidates) is { } one) RecordData(one, written, report);
        return candidates;
    }

    /// <summary>
    /// The candidate set of a data-name referenced in a data description entry clause of <paramref name="subject"/> (OCCURS ...
    /// DEPENDING ON, SAME AS), with §2023:8.4.2.2.1 SR5's implicit qualification applied (from 2002,
    /// <see cref="ClauseOperandsTakeImplicitQualifiers"/>): "The name is a data-name referenced in a data description entry clause whose
    /// subject is subordinate to the same group item as that data-name. In this case, the names of any group items superordinate to
    /// both the data-name and the subject of the data description entry clause are used as implicit qualifiers for the reference, in
    /// addition to any explicit qualifiers needed to establish uniqueness within that group." So the set is the one under the
    /// innermost group superordinate to the subject that holds any candidate (every candidate there shares exactly the same implicit
    /// qualifiers, so two of them are still ambiguous), and the scope-wide set only when no group of the subject's holds one. This is
    /// also the rule behind a TYPEDEF clone's own DEPENDING ON counter (a tree walk, so a clone's members off the name index are
    /// found). Counted like every candidate set.
    /// </summary>
    internal NameCandidates<DataItem> IdentifyEntryClauseOperand(DataItem subject, WrittenDataName operand, Scope scope) =>
        Recorded(EntryClauseCandidates(subject, operand.Name, operand.Qualifiers, scope), operand);

    /// <summary>The one walk of §2023:8.4.2.2.1 SR5 (<see cref="IdentifyEntryClauseOperand"/> states it), for a clause operand the model keeps and
    /// for a name in a clause the procedure phase binds (<see cref="IdentifyDataName(WrittenQualifiedName, bool)"/>).</summary>
    private NameCandidates<DataItem> EntryClauseCandidates(DataItem subject, string name, IReadOnlyList<string> qualifiers, Scope scope)
    {
        if (ClauseOperandsTakeImplicitQualifiers)
            for (DataItem? group = subject.Parent; group is not null; group = group.Parent)
                if (SubtreeCandidates(group, name, qualifiers) is { Count: > 0 } within) return within;
        return DataNameCandidates(name, qualifiers, scope);
    }

    /// <summary>The candidate set of data-name-1 of <paramref name="table"/>'s OCCURS ... DEPENDING ON phrase:
    /// <see cref="IdentifyEntryClauseOperand"/>'s, or the CAPACITY register the operand names (§2023:13.18.38.4 GR15, "a numeric data
    /// item"; the phrase only reads it, which SR32 leaves legal). The implicit qualifiers of §2023:8.4.2.2.1 SR5 reach a register as
    /// they reach a data item, for SR30 defines it "at the same level as the entry containing the OCCURS clause".</summary>
    internal NameCandidates<DataItem> IdentifyDependingOperand(DataItem table, WrittenDataName operand, Scope scope) =>
        CapacityRegisterOperand(operand, scope, table) is { Count: > 0 } registers ? Recorded(registers, operand)
            : IdentifyEntryClauseOperand(table, operand, scope);

    /// <summary>The CAPACITY registers a data division clause's data-name names (§2023:13.18.38.3 SR30: data-name-3 is a data-name,
    /// implicitly defined beside its table): the registers its qualifiers reach in the nearest declaring source element, none when they
    /// reach none or a nearer declaration of another class takes the name (<see cref="NearestCapacityRegister"/>, the procedure
    /// division's own choice). With a <paramref name="subject"/> (the entry the clause is written in), the registers of the innermost
    /// group superordinate to both are the set (§2023:8.4.2.2.1 SR5).</summary>
    private NameCandidates<DataItem> CapacityRegisterOperand(WrittenDataName operand, Scope scope, DataItem? subject = null)
    {
        if (CapacityRegisters.CapacityRegisterNamed(NameKeys.Key(operand.Name), scope) is not { Tables: var tables }
            || NearestCapacityRegister(tables, operand.Name, operand.Qualifiers) is not { Reached: { Count: > 0 } reached }) return default;
        if (subject is not null)
            for (DataItem? group = subject.Parent; group is not null; group = group.Parent)
                if (reached.FindAll(t => OdoModel.IsWithin(t, group)) is { Count: > 0 } within) { reached = within; break; }
        return new([.. reached.Select(static t => t.OccursSpec!.CapacityRegister!)]);
    }

    /// <summary>The one choice among the dynamic tables whose CAPACITY register carries a written name
    /// (<see cref="CapacityRegisterNames.CapacityRegisterNamed(CobolName, Scope)"/>'s list, nearest declaring element first): the
    /// nearest table whose register <paramref name="qualifiers"/> reach (§2023:8.4.6.2.1 GR1 applies the rules for qualification over
    /// the whole set, then GR3 picks the nearest declaring element), or the nearest table at all when they reach none, with the tables
    /// reached in that element. Null when a nearer declaration of the name in another class takes the reference.</summary>
    internal (DataItem Table, List<DataItem> Reached)? NearestCapacityRegister(IReadOnlyList<DataItem> tables, string name,
        IReadOnlyList<string> qualifiers)
    {
        var reached = tables.Where(t => t.OccursSpec?.CapacityRegister is { } register
                                        && QualifierChains.QualifierChainMatches(register, qualifiers)).ToList();
        var table = reached.Count > 0 ? reached[0] : tables[0];
        int depth = _data.State.Forest.DeclaringDepth(table);
        reached.RemoveAll(t => _data.State.Forest.DeclaringDepth(t) != depth);
        return NearerNameHides(name, qualifiers, depth) ? null : (table, reached);
    }

    /// <summary>The candidate set of a data-name an entry clause confines to one region (OCCURS KEY's data-name-2 to the table,
    /// §2023:13.18.38.3 SR3; RENAMES' data-name-2 and data-name-3 to the record, §2023:13.18.45.3 SR4), with the same edition step as
    /// <see cref="IdentifyEntryClauseOperand"/>. From 2002 the region's own subtree is the set, the superordinate
    /// groups acting as implicit qualifiers; below 2002 nothing narrows, the whole scope's candidates are counted, and the caller asks
    /// <see cref="DataForests.IsWithinRegion"/> of the one that survives. One name declared in the region and in another record is then
    /// §2023:8.4.2.2.3 SR1's ambiguity (COBOL1639), as in the procedure division.</summary>
    internal NameCandidates<DataItem> IdentifyRegionOperand(RegionNames region, WrittenDataName operand) =>
        Recorded(ClauseOperandsTakeImplicitQualifiers
            ? RegionCandidates(region, operand.Name, operand.Qualifiers)
            : DataNameCandidates(operand.Name, operand.Qualifiers, _data.ScopeOf(region.Region.Root)), operand);

    /// <summary>The level-number, 66 or 88, of the entry of <paramref name="region"/> the written <paramref name="operand"/> refers to
    /// when no data item of the region's tree answers it (<see cref="IdentifyRegionOperand"/>), or null when neither kind does: a
    /// RENAMES alias rides its record's list and a condition-name its conditional variable, so neither is a candidate of the tree.
    /// §2023:13.18.45.3 SR5 names both among the entries data-name-2 and data-name-3 shall not refer to. The tree is walked as
    /// <see cref="SubtreeCandidates"/> walks it, a TYPEDEF template's members being off the name index.</summary>
    internal int? RegionEntryOffTree(DataItem region, WrittenDataName operand)
    {
        if (region.Renames66.Any(r => CobolNames.Same(r.CobolName, operand.Name) && QualifierChains.QualifierChainMatches(r, operand.Qualifiers)))
            return 66;
        return RecordTree.DescendantsOf(region).Prepend(region).SelectMany(static d => d.Own88s)
            .Any(c => CobolNames.Same(c.Name, operand.Name) && QualifierChains.ConditionQualifierChainMatches(c, operand.Qualifiers)) ? 88 : null;
    }

    /// <summary>The entries of the name in <paramref name="region"/> whose ancestor chain carries the written qualifiers (<see cref="QualifierChains.QualifierChainMatches"/>), counted like every candidate set.</summary>
    private NameCandidates<DataItem> RegionCandidates(RegionNames region, string name, IReadOnlyList<string> qualifiers) =>
        new([.. region.Named(name).Where(n => QualifierChains.QualifierChainMatches(n, qualifiers))]);

    /// <summary>A data division clause operand's candidate set, its occurrence recorded when the set references one
    /// (<c>ReferenceUniqueness.Referenced</c>): a clause operand
    /// is the reference itself (the clause binders ask no probe of it), and the position it is written at is the operand's
    /// (<see cref="WrittenDataName.Line"/>), none for an operand no source wrote.</summary>
    private NameCandidates<DataItem> Recorded(NameCandidates<DataItem> candidates, WrittenDataName operand)
    {
        if (_data.Uniqueness.Referenced(candidates) is { } one) RecordClauseOperand(one, operand);
        return candidates;
    }

    /// <summary>Record the occurrence a clause operand writes of the data item or condition-name it references, when references are recorded.</summary>
    private void RecordClauseOperand(object referenced, WrittenDataName operand)
    {
        if (Entries.RecordsReferences && operand.Line > 0)
            Entries.Record(DataNames.DataEntryOf(referenced), new SymbolPosition(operand.Line, operand.Column), operand.Length);
    }

    /// <summary>The candidate set of a written data-name within the record or table of <paramref name="root"/> (itself included): a SORT
    /// table key, §2023:14.9.40.3 SR14a) ("The data item identified by a key data-name shall be the same as, or subordinate to, the data
    /// item referenced by data-name-2"), narrowed by the written qualifiers and counted.</summary>
    internal NameCandidates<DataItem> IdentifyWithin(RegionNames root, WrittenQualifiedName written, bool report)
    {
        var candidates = RegionCandidates(root, written.Name, written.QualifierWords);
        if (report && _data.Uniqueness.Referenced(candidates) is { } one) RecordData(one, written, report);
        return candidates;
    }

    /// <summary>Whether a data item of <paramref name="word"/> is visible in <paramref name="scope"/> at all, its qualifiers not
    /// applied: the procedure division's word-class probes (is the word a data-name here before it is read as an alphabet-name, a
    /// keyword, a type-name, a function or a file), and the diagnostic hint that a procedure-name is a data-name. A declaration
    /// question: no symbol answers, and a probe records no occurrence.</summary>
    internal bool DeclaresDataName(string word, Scope scope) => DataNames.TryResolve(NameKeys.Key(word), scope, out _);

    /// <summary>How many data items of <paramref name="name"/> are visible in <paramref name="scope"/> (<c>Declared</c>, 0 when the
    /// spelling names none) and how many of them the written <paramref name="qualifiers"/> reach (<c>Reached</c>), before the
    /// §2023:8.4.6.2.1 GR3 narrowing: the counts the unidentified-reference wording quotes (<c>NameResolution.ReportUnidentified</c>).</summary>
    internal (int Declared, int Reached) DataNameDeclarationCounts(string name, IReadOnlyList<string> qualifiers, Scope scope)
    {
        if (!DataNames.TryResolve(NameKeys.Key(name), scope, out var candidates)) return (0, 0);
        if (qualifiers.Count == 0) return (candidates.Count, candidates.Count);
        int reached = 0;
        foreach (var c in candidates) if (QualifierChains.QualifierChainMatches(c, qualifiers)) reached++;
        return (candidates.Count, reached);
    }

    /// <summary>The entry the REDEFINES clause of <paramref name="redefiner"/> names, read off the redefiner, which carries its
    /// data-name-2 as written (<see cref="DataItem.RedefinesTargetName"/>), or null: among the entries of <paramref name="scope"/> that
    /// precede it and are so named, the one <see cref="DataItem.RedefinedEntry"/> picks. Data-name-2 is an entry of the subject's
    /// level-number (§2023:13.18.44.3 SR2) that the subject follows
    /// (SR10), and "Data-name-2 shall not be qualified" (SR6), whose NOTE 1 says that when the name is not unique "no ambiguity of
    /// reference exists because of the required placement", so it is picked by placement, never by a qualifier. A name a symbol
    /// carries is resolved by the table from the symbol, so no caller compares it.</summary>
    internal DataItem? RedefinedEntryOf(DataItem redefiner, RedefinitionScope scope) =>
        redefiner.RedefinesTargetName is { } written ? DataItem.RedefinedEntry(scope.PrecedingNamed(redefiner, written)) : null;

    /// <summary>Whether <paramref name="entry"/> has the name the REDEFINES clause of <paramref name="redefiner"/> writes.</summary>
    internal bool IsNamedByRedefinition(DataItem redefiner, DataItem entry) =>
        redefiner.RedefinesTargetName is { } written && !ReferenceEquals(entry, redefiner) && CobolNames.Same(entry.CobolName, written)
        && RedefinitionScope.Shares(redefiner, entry);

    /// <summary>
    /// The one ISO §2023:8.4.2.2 qualification resolver. Every in-scope declaration of <paramref name="name"/> whose
    /// ancestor chain carries each written qualifier in order (inner -> outer, §2023:8.4.2.2.2 Format 1: qualifiers need not name
    /// consecutive levels), with the outermost qualifier optionally naming the owning FILE instead: Format 1 is <c>data-name-1 [
    /// data-qualifier ] ... [ file-report-qualifier ]</c>, so the FD/SD is the highest permissible qualifier (SQ207M's <c>WRITE
    /// PRINT-REC IN PRINT-FILE</c>).
    /// <para>It returns the candidate SET, not a winner, because §2023:8.4.2.2.1 makes the number of survivors the whole answer:
    /// "uniqueness shall be established through qualification for each user-defined name explicitly referenced". One survivor
    /// resolves; zero or several is a resolution failure the caller reports. A caller that took the first survivor would be
    /// substituting declaration order for the standard's uniqueness requirement, which is exactly what a
    /// bare <c>ByName[n][0]</c> lookup does.</para>
    /// <para>One rule for the unqualified and the qualified reference. A separate candidate set for an unqualified name
    /// would differ from this walk's, which also drops a set of lapsed type-declaration members alone and drops a repeated candidate. The two answers are one: with no
    /// qualifier the walk keeps every candidate, a candidate list is never a lapsed member alone (<see cref="NameTables.DataNames.TryResolve"/>'s list is the
    /// spelling's storage definitions, never empty, with the members that lapse beside them, <see cref="TypeNames.WithLapsedTypeMembers"/>), and
    /// the multimap holds each item once. So an unqualified reference reads the table's list as it stands (no copy, which
    /// would allocate: every data reference is identified here) and both arms are this method.</para>
    /// </summary>
    private NameCandidates<DataItem> DataNameCandidates(string name, IReadOnlyList<string> quals, Scope scope)
    {
        if (!DataNames.TryResolve(NameKeys.Key(name), scope, out var candidates)) return new([]);
        List<DataItem> survivors;
        if (quals.Count == 0)
            survivors = candidates;
        else
        {
            survivors = [];
            foreach (var cand in QualifierChains.Under(candidates, quals[0]))
                if (QualifierChains.QualifierChainMatches(cand, quals) && !survivors.Contains(cand))
                    survivors.Add(cand);
        }
        // §2023:8.4.6.2.1 GR3 after qualification (§2023:8.4.6.2.1 GR1 applies "the normal rules for qualification" over the whole set first): the
        // survivors of the nearest declaring source element, and none when a report entry of a nearer source
        // element is the referenced item.
        var tier = NearestDeclaringData(survivors, name, quals);
        // A lapsed type-declaration member (TypeNames.WithLapsedTypeMembers) only ever counts against a storage item of its own tier the
        // qualifiers also reach; alone it identifies nothing: a type declaration has no storage (§2023:13.18.58.4 GR2), and its
        // members are referenced "only as subordinate items of groups defined using the type-name" (GR1), so `X OF T` naming the
        // type itself, or an X that this element's type declares and only a container's group stores, is an invalid reference.
        if (tier.Count != 0 && tier.TrueForAll(DataForests.InTypeDeclaration)) return new([]);
        // A report section entry of the same spelling and SOURCE element is another declaration of the name: its
        // data-name is a user-defined name, so "uniqueness must then be established through qualification for each user-defined name
        // explicitly referenced" (§1985:IV.4.3.8.1 SRL2.1; §2023:8.4.2.2.3 SR1) counts it, and `MOVE "Z" TO DA` over a Working-Storage
        // DA and a report group DA is nonunique, never the storage item (the report entry is named by DA OF the-report). It counts
        // with the items and resolves to none, and only beside one: a name the report section alone declares is the report-item
        // refusal's (ReportItemReferences.ReportEntryReferenceRefused).
        int reportEntries = tier.Count == 0 ? 0 : ReportEntriesInTier(new NameCandidates<DataItem>(tier), name, quals);
        // At COBOL-85 a condition-name of the same spelling and SOURCE element is another name of the same disjoint set (§1985:IV.4.2.2.1.1): counted with the items as the report entries are, so `DISPLAY X` over a data item X and a
        // level-88 X is nonunique (SRL2.1); `X OF R2` that reaches the data item alone is not.
        int conditionNames = tier.Count == 0 ? 0 : ConditionNamesRivalingData(name, quals, scope, _data.State.Forest.DeclaringDepth(tier[0]));
        return new NameCandidates<DataItem>(tier, reportEntries, conditionNames);
    }

    /// <summary>How many report entries the written reference also reaches in the same source element as
    /// <paramref name="dataItems"/> (the tier the data-name lookup leaves standing, <c>NameSet.NearestInNameSet</c>): a
    /// report entry is a data-name §2023:8.4.2.2.3 SR1 counts with the ordinary ones ("uniqueness shall be established through a
    /// sequence of qualifiers"), so the ambiguity's wording counts it too. It answers and
    /// reports nothing, so it is the table's: <see cref="DataNameCandidates"/> and
    /// <c>NameResolution.ReportUnidentified</c> ask it here.</summary>
    internal int ReportEntriesInTier(NameCandidates<DataItem> dataItems, string name, IReadOnlyList<string> qualifiers)
    {
        // Free for a unit with no report: the data-name lookup (IdentifyDataName) asks it for every reference.
        if (_data.State.Reports.Visible.Count == 0) return 0;
        var entries = Declared.ReportEntriesNamed(name, qualifiers);
        return entries.Count != 0 && dataItems.Any(item => _data.State.Forest.DeclaringDepth(item) == entries[0].Depth)
            ? entries.Count
            : 0;
    }

    private readonly Dictionary<DataItem, (int MembersAdded, RegionNames? Names)> _subtreeNames = new(ReferenceEqualityComparer.Instance);

    /// <summary>The §2023:8.4.2.2 candidate set of <paramref name="name"/> within one record: every entry of <paramref name="root"/>'s
    /// subtree (itself included) so named whose ancestor chain carries the written qualifiers (<see cref="QualifierChains.QualifierChainMatches"/>).
    /// For an operand that takes the groups above its subject as implicit qualifiers, a
    /// TYPEDEF clone's own OCCURS DEPENDING ON counter among them; the operands confined to one record or table have its names in a table (<see cref="RegionNames"/>). The tree walk, not the name index, because a TYPEDEF
    /// template's members are off the name index (§2023:13.18.58.4 GR1). Counted like every other candidate set.</summary>
    private NameCandidates<DataItem> SubtreeCandidates(DataItem root, string name, IReadOnlyList<string> quals)
    {
        // The second question of a group that has not grown since the first is answered from its table of names, which each group a long record's
        // entries ask of, one after another, makes once.
        if (_subtreeNames.TryGetValue(root, out var known) && known.MembersAdded == root.MembersAdded)
        {
            var names = known.Names ?? new RegionNames(root);
            _subtreeNames[root] = (root.MembersAdded, names);
            return RegionCandidates(names, name, quals);
        }
        _subtreeNames[root] = (root.MembersAdded, null);
        List<DataItem> hits = [];
        void Walk(DataItem n)
        {
            if (CobolNames.Same(n.CobolName, name) && QualifierChains.QualifierChainMatches(n, quals))
                hits.Add(n);
            foreach (var c in n.Children) Walk(c);
        }
        Walk(root);
        return new NameCandidates<DataItem>(hits);
    }

    /// <summary>Whether a name referenced in a data description entry clause takes the groups above its subject as implicit
    /// qualifiers: the one edition test of that rule, asked by <see cref="EntryClauseCandidates"/> (OCCURS ...
    /// DEPENDING ON, SAME AS, the validation-clauses) and <see cref="IdentifyRegionOperand"/> (OCCURS KEY, RENAMES). It is ISO/IEC 1989:2002's change
    /// (§2002:F.2, item 67: "Data-names referenced in a data description entry need not be qualified when they are defined in the same
    /// group as the subject of the entry"), carried on by §2023:8.4.2.2.1 SR5. §1985:IV.4.3.8.1 SR3 has only the exception "in the case
    /// of redefinition": every other explicitly referenced name must be made unique by qualification, so below 2002 the whole scope's
    /// candidates are counted (§1985:VI.5.8.3 SR2 and §1985:VI.5.11.3 SR5 give these clauses the qualifier to say it with).</summary>
    private bool ClauseOperandsTakeImplicitQualifiers => DialectBehaviors.IsActive(DialectBehavior.EntryClauseImplicitQualifiers, _data.Edition.DialectLevel);

    /// <summary>
    /// The lookup of a written data-name (§2023:8.4.2.2.2 Format 1):
    /// its §2023:8.4.2.2 candidate set in the active scope, whose count is the caller's uniqueness verdict
    /// (<c>NameResolution.DataItemNamed</c>, the procedure division's; the data division's clause operands meet
    /// <see cref="ReferenceUniqueness.UniqueOrReportAmbiguous{T}"/>). Every written qualifier is applied over the whole visible set, then the
    /// nearest declaring source element's survivors are kept (§2023:8.4.6.2.1 GR3), counted with the REPORT SECTION entries of that
    /// element; an unqualified name is the same walk with no qualifier to apply (<see cref="DataNameCandidates"/>,
    /// one rule for both arms). A qualifiable name's identification is its candidate set, typed and unboxed
    /// (the index-name's <see cref="IdentifyIndexName"/>, the condition-name's <see cref="IdentifyConditionName"/>).
    /// <paramref name="report"/> is <see cref="Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>'s:
    /// the occurrence is recorded here when it is true and the set references one (<c>ReferenceUniqueness.Referenced</c>). Pure: it reports nothing.
    /// <para>A name in a data description entry clause the procedure phase binds (<see cref="ProcedureBindState.ActiveClauseSubject"/>) takes the
    /// groups above the clause's subject as implicit qualifiers first (<see cref="EntryClauseCandidates"/>).</para>
    /// </summary>
    internal NameCandidates<DataItem> IdentifyDataName(WrittenQualifiedName written, bool report)
    {
        if (_data.Procedure.ActiveClauseSubject.Current is not { } subject) return IdentifyDataName(written, _data.ActiveScope, report);
        var candidates = EntryClauseCandidates(subject, written.Name, written.QualifierWords, _data.ActiveScope);
        if (report && _data.Uniqueness.Referenced(candidates) is { } one) RecordData(one, written, report);
        return candidates;
    }

    /// <summary>
    /// The lookup of a data division clause's written data-name (§2023:8.4.2.2.2 Format 1):
    /// the §2023:8.4.2.2 candidate set of <paramref name="operand"/>, the clause's
    /// data-name-n as the model keeps it (<see cref="WrittenDataName"/>), in <paramref name="scope"/>. Every written qualifier is
    /// applied over the whole visible set, then the nearest declaring source element's survivors are kept (§2023:8.4.6.2.1 GR3),
    /// counted with the REPORT SECTION entries of that element, so the count is the caller's uniqueness verdict
    /// (<see cref="ReferenceUniqueness.UniqueOrReportAmbiguous{T}"/>, <c>DataNameOperands.ResolveClauseOperand</c>). A clause operand is resolved
    /// after the data division is declared, from the model, which holds no parse tree: the written words are the operand's.
    /// A CAPACITY register is a data-name too (<see cref="CapacityRegisterOperand"/>): a clause that only reads its operand takes it, and
    /// one that stores into it refuses it (<c>DataNameOperands.ResolveClauseOperand</c>). Pure: it reports nothing.
    /// </summary>
    internal NameCandidates<DataItem> IdentifyDataName(WrittenDataName operand, Scope scope) =>
        Recorded(CapacityRegisterOperand(operand, scope) is { Count: > 0 } registers ? registers
            : DataNameCandidates(operand.Name, operand.Qualifiers, scope), operand);

    /// <summary>
    /// The lookup of a written record-key-name (§2023:8.4.2.2.2 Format 6): the keys the reference <paramref name="written"/> names
    /// where a statement admits record-key-name-1, over every file of §2023:8.4.6.2.1 GR1's set of names (this element's own and
    /// its containers' GLOBAL ones, §2023:8.4.6.2.4). The qualifier is applied first, then the nearest declaring source element's keys
    /// are kept (GR3), and none when a declaration of the spelling is nearer (<see cref="NearerNameHides"/>)
    /// or the method of <paramref name="scope"/> declares it (§2023:11.7.4 GR5). Two keys of one element are both answered: the caller
    /// counts them with the data items of the same element (<see cref="KeyNameReading"/>).
    /// </summary>
    internal NameCandidates<KeyNameReading> IdentifyRecordKeyName(WrittenDataName written, Scope scope)
    {
        var none = new NameCandidates<KeyNameReading>([]);
        if (scope.Method is { } method && MethodTiers.Declares(method, NameKeys.Key(written.Name))) return none;
        var named = none;
        int nearest = int.MaxValue;
        foreach (var file in Files.FilesWithRecordKeyName(NameKeys.Key(written.Name)))
        {
            int depth = _data.State.Inherited.FileDepth(file);
            if (depth > nearest || Files.RecordKeyNamesOf(file, written) is not { Count: > 0 } keys) continue;
            named = depth < nearest ? keys : named.Plus(keys);
            nearest = depth;
        }
        return named.Count == 0 || NearerNameHides(written.Name, written.Qualifiers, nearest) ? none : named;
    }

    /// <summary>Whether a data item of <paramref name="operand"/>'s spelling is visible in <paramref name="scope"/> at all, its
    /// qualifiers not applied: the question a clause's unidentified-operand diagnostic asks to say "declared, but not under the
    /// given qualifiers" rather than "no declaration" (a declaration question: no symbol answers).</summary>
    internal bool DeclaresDataNameSpelled(WrittenDataName operand, Scope scope) =>
        DeclaresDataName(operand.Name, scope) || CapacityRegisters.CapacityRegisterNamed(NameKeys.Key(operand.Name), scope) is not null;

    /// <summary>The presence fact of the formal parameter <paramref name="written"/> spells (§2023:8.8.4.8.3 SR1: data-name-1 of an
    /// omitted-argument condition "shall be a formal parameter defined in the source element in which this condition is
    /// specified"), or null when it spells none: inside a METHOD the method's own formals (<paramref name="methodFormals"/>,
    /// §2023:14.9.23.4 GR9), elsewhere the program's or function's (<c>LinkageBinder.Formals</c>). The formals are the source
    /// element's USING operands, so the condition's word is matched against their data-names here, where every comparison of
    /// names is the table's. The condition names the formal without reading it, so its occurrence is recorded here.</summary>
    internal OmittedProbe? FormalSpelled(Antlr4.Runtime.ParserRuleContext written, IReadOnlyList<OoFormal>? methodFormals,
        out DataItem? item)
    {
        item = null;
        var key = NameKeys.Key(written.GetText().Trim());
        var formals = methodFormals?.Select(static f => (f.Item, f.Probe)) ?? _data.Linkage.Formals.Select(static f => (f.Item, f.Probe));
        foreach (var (formal, probe) in formals)
            if (formal.CobolName is { } name && NameKeys.Key(name) == key)
            {
                item = formal;
                if (Entries.RecordsReferences) Entries.Record(DataNames.DataEntryOf(formal), written, report: true);
                return probe;
            }
        return null;
    }

    /// <summary>
    /// The lookup of a written condition-name (§2023:8.4.2.2.2 Format 2):
    /// its §2023:8.4.2.2 candidate set, whose count is the caller's uniqueness verdict
    /// (<c>ConditionBinder.ConditionOf</c> reports it, and records the level-88 a unique reference names for the post-bind
    /// reader). Every level-88 of the spelling visible in the active scope (the
    /// method's own first, §2023:11.7.4 GR5) whose conditional-variable chain carries each written qualifier (§2023:8.4.2.2.3 SR4
    /// and SR5), narrowed to the nearest declaring source element (§2023:8.4.6.2.1 GR3), and none when a declaration of
    /// the spelling in another class of the name set is declared nearer (<see cref="NameTables.NameSet.NearestInNameSet"/>),
    /// or when every survivor is a lapsed type-declaration condition (§2023:8.4.2.2.1 SR4: alone it names nothing to test).
    /// <para>A qualifiable name's identification is its candidate set, typed and unboxed, as the index-name's is
    /// (<see cref="IdentifyIndexName"/>): the data-names' twin is <see cref="IdentifyDataName(WrittenQualifiedName, bool)"/>. It records no occurrence: a nearer CAPACITY register
    /// may be what the reference references (<see cref="RecordConditionName"/>). Pure: it reports nothing.</para>
    /// </summary>
    internal List<Condition88> IdentifyConditionName(WrittenQualifiedName written) =>
        ConditionNameCandidates(written.Name, written.QualifierWords, _data.ActiveScope);

    /// <summary>Record the reference <paramref name="written"/> as one to the condition-name it references among
    /// <paramref name="matches"/>: the one there is, or under <c>--permissive</c> the first-declared of several.</summary>
    internal void RecordConditionName(List<Condition88> matches, WrittenQualifiedName written)
    {
        if (_data.Uniqueness.Referenced(new NameCandidates<Condition88>(matches)) is { } one) RecordData(one, written, report: true);
    }

    /// <summary>The candidate set of the condition-name a SELECT WHEN clause of <paramref name="record"/> writes, by the lookup of every
    /// other condition-name reference (<see cref="IdentifyConditionName"/>), in the scope that owns the record: a method's own
    /// LOCAL-STORAGE or LINKAGE record names the method's own level-88, which hides the object's of the spelling (§2023:11.7.4 GR5). The
    /// clause is the reference itself, so its occurrence is recorded here when the set has one member. The clause of a type declaration
    /// names a condition-name of that declaration when it has one of the spelling: no other reference reaches those (§2023:8.4.2.2.1 SR4).</summary>
    internal List<Condition88> IdentifySelectWhenCondition(DataItem record, WrittenDataName operand)
    {
        var scope = _data.ScopeOf(record.Root);
        List<Condition88> matches = DataForests.InTypeDeclaration(record)
            ? [.. RecordTree.SelfAndDescendantsOf(record).SelectMany(static d => d.Own88s)
                .Where(c => CobolNames.Same(c.Name, operand.Name) && QualifierChains.ConditionQualifierChainMatches(c, operand.Qualifiers))]
            : [];
        if (matches.Count == 0) matches = ConditionNameCandidates(operand.Name, operand.Qualifiers, scope);
        if (matches is [var one]) RecordClauseOperand(one, operand);
        return matches;
    }

    /// <summary>The §2023:8.4.2.2 candidate set of a condition-name in <paramref name="scope"/>, whoever wrote it.</summary>
    private List<Condition88> ConditionNameCandidates(string name, IReadOnlyList<string> qualifiers, Scope scope)
    {
        var matches = NearestDeclaringConditions(ConditionNames.ConditionsUnderQualifiers(NameKeys.Key(name), qualifiers, scope), name, qualifiers);
        return matches.TrueForAll(DataForests.IsTypeDeclarationCondition) ? [] : matches;
    }

    /// <summary>Whether a level-88 condition-name of <paramref name="written"/>'s spelling is visible in the active scope at all,
    /// whatever its qualifiers reach: the question that chooses between two messages (a misqualified condition-name, a word that
    /// is no condition-name), never which declaration a reference names. A declaration question: no symbol answers.</summary>
    internal bool DeclaresConditionName(WrittenQualifiedName written) =>
        ConditionNames.TryResolveCondition(NameKeys.Key(written.Name), _data.ActiveScope, out var conditions) && conditions.Count > 0;

    /// <summary>The nearest declaring source element's level-88s that <paramref name="written"/>'s qualifiers reach, before a nearer
    /// declaration of another name class hides them: the tier the §2023:8.4.6.2.1 GR3a question "is a nearer element's declaration
    /// the referenced item?" is asked of (<c>ConditionBinder</c>'s CAPACITY register arm).</summary>
    internal List<Condition88> ConditionTier(WrittenQualifiedName written) =>
        ConditionNames.ConditionTier(NameKeys.Key(written.Name), written.QualifierWords, _data.ActiveScope);

    /// <summary>ISO §2023:8.4.6.2.1 GR3a seen from a condition-only position: the written qualifiers
    /// reach a level-88 of the spelling, but an ordinary data item of the spelling declared in a nearer source element hides it, and
    /// that data item is what the reference names (it survives <see cref="DataNameCandidates"/>, so no report entry or
    /// condition-name nearer still takes the reference from it). "If the name is declared in source element B, the item in source
    /// element B is the referenced item." Pure: it reports nothing.</summary>
    internal bool ConditionNameHiddenByNearerDataItem(WrittenQualifiedName written)
    {
        var scope = _data.ActiveScope;
        return NearerDataItemHidesConditions(ConditionNames.ConditionsUnderQualifiers(NameKeys.Key(written.Name), written.QualifierWords, scope), written.Name,
                   written.QualifierWords)
               && DataNameCandidates(written.Name, written.QualifierWords, scope).Count != 0;
    }

    // COBOL-85's fourth disjoint set: condition-names, data-names and record-names are one set of names.
    // §1985:IV.4.2.2.1.1 groups the user-defined words of a source program into disjoint sets, the fourth "condition-names, data-names,
    // and record-names", and "all user-defined words within a given disjoint set must be unique, except as specified in the rules for
    // uniqueness of reference"; §1985:IV.4.3.8.1 SRL2.1: "For each nonunique user-defined name that is explicitly referenced, uniqueness
    // must be established through a sequence of qualifiers which precludes any ambiguity of reference." So at COBOL-85 a level-88
    // X and a data item X of one source program may both be declared (UserWordKinds.MayBeOneWord), and a
    // reference to X is unique only when its qualifiers reach one of them, counted over both classes. From COBOL-2002 the two are
    // different types of user-defined word that one source element shall not share (§2023:8.3.2.2, COBOL2692), so no pair of one tier
    // exists to count and these questions answer nothing.
    // The data-name lookup counts the condition-names (ConditionNamesRivalingData, in DataNameCandidates)
    // and the condition-name lookup the data items (DataItemsRivalingCondition, asked by ConditionBinder.ConditionOf; DataItemsRivalingSwitch, asked by SetAlterBinder.SwitchCondOf and IoControlBinder.ResolveRerunConditions, for a switch's),
    // each in the tier its own survivors stand in: across tiers the nearer declaration is the referenced one (§1985:X.1.3.8.2 GR3a), which
    // NearestDeclaringData and NearestDeclaringConditions already decide.

    /// <summary>Whether the edition puts condition-names in the data-names' disjoint set (COBOL-85 only).</summary>
    private bool ConditionNamesShareTheDataNameSet => _data.Edition.Edition.ConditionNamesShareTheDataNameSet;

    /// <summary>How many condition-names of <paramref name="name"/> the written <paramref name="quals"/> also reach in the source element
    /// <paramref name="depth"/> containment levels out, at COBOL-85: the level-88s (a type declaration's identify nothing alone,
    /// §2023:13.18.58.4 GR1) and, for an unqualified reference, a SPECIAL-NAMES switch's condition-name of that tier, which takes no
    /// qualifier. Zero at every later edition.</summary>
    private int ConditionNamesRivalingData(string name, IReadOnlyList<string> quals, Scope scope, int depth)
    {
        if (!ConditionNamesShareTheDataNameSet) return 0;
        int rivals = 0;
        foreach (var c in ConditionNames.ConditionsUnderQualifiers(NameKeys.Key(name), quals, scope))
            if (!DataForests.IsTypeDeclarationCondition(c) && _data.State.Forest.DeclaringDepth(c.Parent) == depth) rivals++;
        if (quals.Count == 0 && Configuration.SwitchConditionDepth(name) == depth) rivals++;
        return rivals;
    }

    /// <summary>How many data items of <paramref name="written"/>'s spelling its qualifiers also reach in the tier of the level-88s
    /// <paramref name="matches"/> it names (one tier: <see cref="IdentifyConditionName"/> narrowed them), at COBOL-85. Zero at every
    /// later edition. Pure: it reports nothing.</summary>
    internal int DataItemsRivalingCondition(WrittenQualifiedName written, IReadOnlyList<Condition88> matches)
    {
        if (!ConditionNamesShareTheDataNameSet || matches.Count == 0
            || !DataNames.TryResolve(NameKeys.Key(written.Name), _data.ActiveScope, out var items)) return 0;
        int depth = _data.State.Forest.DeclaringDepth(matches[0].Parent);
        int rivals = 0;
        foreach (var item in items)
            if (!DataForests.InTypeDeclaration(item) && _data.State.Forest.DeclaringDepth(item) == depth
                && QualifierChains.QualifierChainMatches(item, written.QualifierWords))
                rivals++;
        return rivals;
    }

    /// <summary>How many data items of <paramref name="name"/> stand in the source element that declares the SPECIAL-NAMES switch
    /// condition-name of that spelling, at COBOL-85 (§1985:IV.4.2.2.1.1: condition-names, data-names and record-names are one disjoint
    /// set, and a switch's status name is a condition-name, §1985:IV.4.2.2.1.1.1). A switch name takes no qualifier, so each such item
    /// makes a bare reference nonunique (§1985:IV.4.3.8.1 SR1, SRL2.1): the third direction beside <see cref="ConditionNamesRivalingData"/>
    /// and <see cref="DataItemsRivalingCondition"/>. A data item of a nearer element is the item the reference names and is not counted
    /// (the caller asks <c>ReferenceResolver.DescribesOwnItem</c> first). Zero at every later edition. Pure: it reports nothing.</summary>
    internal int DataItemsRivalingSwitch(string name)
    {
        if (!ConditionNamesShareTheDataNameSet || Configuration.SwitchConditionDepth(name) is not (>= 0 and var depth)
            || !DataNames.TryResolve(NameKeys.Key(name), _data.ActiveScope, out var items)) return 0;
        int rivals = 0;
        foreach (var item in items)
            if (!DataForests.InTypeDeclaration(item) && _data.State.Forest.DeclaringDepth(item) == depth) rivals++;
        return rivals;
    }

    /// <summary>No listing asked, no listing work: record the reference <paramref name="written"/> to the data-name or condition-name
    /// <paramref name="candidate"/>, which asks for its entry (<see cref="NameTables.DataNames.DataEntryOf"/>, a lookup that fails loudly for a candidate with none)
    /// only when the group records references. Every funnel that identifies a data item or condition-name records through here, never by
    /// <c>Record(DataEntryOf(...))</c>, so a compilation that asked for no listing does no entry lookup and cannot fail on one
    /// (<c>ListingOffDoesNoWorkDriftTests</c>).</summary>
    private OccurrenceId RecordData(object candidate, ParserRuleContext written, bool report) =>
        report && Entries.RecordsReferences ? Entries.Record(DataNames.DataEntryOf(candidate), written, report) : default;

    /// <summary><see cref="RecordData(object, ParserRuleContext, bool)"/> for a qualified reference.</summary>
    private OccurrenceId RecordData(object candidate, WrittenQualifiedName written, bool report) =>
        report && Entries.RecordsReferences ? Entries.Record(DataNames.DataEntryOf(candidate), written, report) : default;

    // Each written REDEFINES clause's data-name-2, by its redefiner, while the forest is built: the clause is resolved by its placement
    // after the forest is composed (LinkRedefinitionsPass, §2023:13.18.44.3 SR4), and only then is its occurrence's entry known.
    private Dictionary<DataItem, Frontend.Parsing.CobolParserCore.DataReferenceContext>? _redefinesWritten;

    /// <summary>Note where <paramref name="redefiner"/>'s REDEFINES clause writes data-name-2, for its occurrence once it is linked.</summary>
    internal void NoteRedefinesWritten(DataItem redefiner, Frontend.Parsing.CobolParserCore.DataReferenceContext written)
    {
        if (Entries.RecordsReferences) (_redefinesWritten ??= new(ReferenceEqualityComparer.Instance))[redefiner] = written;
    }

    /// <summary>Record the occurrence of <paramref name="redefiner"/>'s data-name-2 at the entry the link made its target.</summary>
    internal void RecordRedefinition(DataItem redefiner)
    {
        if (_redefinesWritten is not null && _redefinesWritten.TryGetValue(redefiner, out var written) && redefiner.RedefinesTarget is { } target)
            RecordData(target, written, report: true);
    }

    // The names the procedure division header and the LINKAGE SECTION's entry rules ask of an element's linkage records,
    // before the bind's name tables are complete: the header runs inside the data division's bind (LinkageBinder.CallBindLinkage,
    // OoDataBinder.BindMethodData), so each answer reads the records it is handed, by the table's one name equality.

    /// <summary>The level-01 or level-77 LINKAGE SECTION record among <paramref name="linkageRoots"/> that a procedure division
    /// header's USING operand or RETURNING item <paramref name="written"/> names (§2023:14.2.2 SR1: each shall be such an entry);
    /// null when none does, which the header reports. The header is the reference itself, so its occurrence is recorded.</summary>
    internal DataItem? IdentifyHeaderOperand(IEnumerable<DataItem> linkageRoots, Core.DataReferenceContext written)
    {
        var key = NameKeys.Key(written.GetText());
        var item = linkageRoots.FirstOrDefault(r => r.CobolName is { } n && NameKeys.Key(n) == key);
        if (item is not null) RecordData(item, written, report: true);
        return item;
    }
}
