// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

/// <summary>The data division's declaration questions:
/// is the spelling declared, as what class, how near, does a nearer declaration of another
/// class hide it. Every answer is a <see cref="DeclarationFact"/> or a <c>bool</c>, never a symbol, so no caller can turn
/// it into an operand: a reference needs a symbol, and only <see cref="SymbolTable"/>'s lookup hands one out.</summary>
internal sealed class Declarations
{
    private readonly SymbolTable _table;
    private readonly DataBinder _data;

    internal Declarations(SymbolTable table, DataBinder data)
    {
        _table = table;
        _data = data;
    }
    /// <summary>The one answer to what a name is declared as, if not a data item, asked by every
    /// site that refuses a reference for identifying no data item (ISO §2023:8.4.2.1: "a statement shall contain a reference
    /// that uniquely identifies that resource"): the procedure division's unidentified reference
    /// (<see cref="NameResolution.ReportUnidentified"/>), a file clause's data-name operand
    /// (<see cref="DataNameOperands.ResolveClauseOperand"/>) and an OCCURS DEPENDING ON object. A screen of its own subset at each site would call a
    /// type-name "not defined" at all three and an alphabet-, constant-, index- or condition-name at the two clause
    /// sites. Null when the name is declared as nothing but data (or as nothing at all) so the caller's own
    /// uniqueness verdict stands. A data-name of the same spelling the ranked lookup leaves standing (a condition-name
    /// declared nearer hides it) wins over a constant-name, a condition-name and the type declarations (§2023:8.3.2.2 exception 3 lets a constant-name and a data-name share one word; the others are
    /// a §2023:8.3.2.2 conflict reported at the declaration). A REPORT SECTION entry is
    /// <see cref="ReportSection.ReportItemReferences.ReportEntryReferenceRefused"/>'s: its refusal is a section rule (§2023:13.8.6.2.3), not this one.
    /// <para>A constant-name, an index-name, a file-name, a condition-name, a type-name, a procedure-name and the element's own name are ranked by the element that declares
    /// them: ISO
    /// §2023:8.4.6.2.1 GR3a makes the declaration of the source element B the referenced item, and b) the nearest
    /// containing one otherwise, so a contained program's own level-88 RELF is what `RELF` names there, not its
    /// container's GLOBAL file, constant-name or index-name RELF; none is asked first whatever the nesting. Each answer carries its
    /// <see cref="DeclarationFact.Depth"/> so a caller that weighs it against a declaration this query does not
    /// rank (APPLY COMMIT's GLOBAL file, <see cref="ApplyCommitBinder.ScreenEnclosingFileOperand"/>) compares like with like.</para></summary>
    public DeclarationFact? OtherThanData(string name, IReadOnlyList<string> qualifiers, Scope scope)
    {
        if (_table.DataNames.DeclaresScreenName(name)) return new(DeclarationKind.ScreenEntry);
        if (_data.SpecialNames.IsAlphabetName(name)) return new(DeclarationKind.AlphabetName);
        // An unqualified reference's data-name answer is the ranked one (§2023:8.4.6.2.1 GR3): a container's GLOBAL data item that
        // a nearer condition-name hides is no answer here, so the condition-name below is. A qualified
        // one keeps the raw answer, which the callers word as "declared, but not under the given qualifiers".
        bool dataName = qualifiers.Count == 0
            ? _table.TryResolveUnqualified(name, scope)
            : _table.DataNames.TryResolve(NameKeys.Key(name), scope, out _);
        // The non-data declarations of the spelling are ranked together, by the depth of the element that declares each
        // (§2023:8.4.6.2.1 GR3), by the one resolver of the name set in the reference's scope: the nearest wins; at
        // equal depth one element declares both, a §2023:8.3.2.2 conflict reported at the
        // declaration, and the resolver's first arm keeps the answer. A data-name the ranked lookup leaves standing answers for
        // itself, so only an index-name is ranked beside it (IndexNames.IndexCandidates has already weighed it against the
        // data-name).
        if (_table.NameSet.NearestInNameSet(name, qualifiers, dataName ? NameSetClass.IndexName : NameSet.ReferenceableOtherThanData, scope)
            is { } answer) return answer;
        if (dataName) return null;
        // §2023:13.18.58.4 GR1: "Subordinate data description entries, condition-name entries, and RENAMES clauses are part of
        // the type declaration of that type": a data-name or a condition-name such an entry declares.
        if (_table.Types.DeclarationWithMember(NameKeys.Key(name), scope) is { } member)
            return new(member.IsCondition ? DeclarationKind.TypeDeclarationCondition : DeclarationKind.TypeDeclarationMember, member.Declaration.CobolName);
        return _table.Configuration.DeclaredKind(name) is { } specialNames ? new(specialNames) : null;
    }

    /// <summary>Does the program give <paramref name="name"/> a meaning of its own where <paramref name="at"/> stands, as any type of user-defined word at all? A
    /// nonstandard extension that gives a meaning to a word no edition reserves asks it (the RETURN-CODE register, a device-name no SPECIAL-NAMES entry names): the word is the
    /// extension's only where every type answers no. This element's own declarations are its census, which every declaration of every type is recorded in
    /// (<see cref="UserWordDeclarations.DeclareUserWord(string, UserWordKind)"/>), for a method the object's as well; the containing elements' are the global names of the name set,
    /// the names of their configuration sections (§2023:12.3.4 GR1), a symbolic-character among them, and those of their REPOSITORY paragraphs. A COPY statement's text-name and
    /// library-name (COBOL-85) name a library's text and nothing a statement can refer to.</summary>
    public bool GivesMeaning(string name, Scope scope, Antlr4.Runtime.RuleContext? at)
    {
        static bool Declares(UserWordCensus? words, string name) => words?.TypeOf(name) is { } kind && !UserWordKinds.IsCopyName(kind);
        return Declares(_data.OwnWords, name)
            || scope.Method is not null && Declares(_data.Elements?.CensusOf(at), name)
            || _table.NameSet.NearestInNameSet(name, [], NameSetClass.All, referencedIn: null) is not null
            || _table.Configuration.DeclaredKind(name) is not null || _table.Configuration.IsSymbolicCharacterName(name)
            || _table.Prototypes.DeclaresPrototypeName(name, function: false) || _table.Prototypes.DeclaresPrototypeName(name, function: true)
            || _table.DataNames.RefusedScreenDeclarationOf(name) is not null || _table.Reports.RefusedEntriesOf(name).Count > 0
            || _data.Elements?.RepositoryScopeFor(at) is { } repository
               && (repository.DeclaresClass(name) || repository.DeclaresInterface(name) || repository.IsFormal(name));
    }

    /// <summary>What <paramref name="name"/> IS declared as, whatever the class: the nearest declaration of the spelling that the written
    /// <paramref name="qualifiers"/> reach, among every class of §1985:X.1.3.8.2 GR1's set (<see cref="NameSet.NearestInNameSet"/>), a
    /// data item included, which <see cref="OtherThanData"/> never answers. For a refusal of an operand of the wrong category, which
    /// must say what the operand is; null when no class declares it. In a method that declares the spelling the method's declaration is the
    /// answer, and the object's "is inaccessible to this method" (§2023:11.7.4 GR5).</summary>
    public DeclarationFact? NearestDeclaration(string name, IReadOnlyList<string> qualifiers, Scope scope)
    {
        var key = NameKeys.Key(name);
        if (scope.Method is { } method && _table.MethodTiers.Declares(method, key))
            return _table.DataNames.TryResolve(key, scope, out _) ? new(DeclarationKind.DataItem) : OtherThanData(name, qualifiers, scope);
        return _table.NameSet.NearestInNameSet(name, qualifiers, NameSetClass.All, referencedIn: null);
    }

    /// <summary>Do the written <paramref name="qualifiers"/> reach a data item or condition-name <paramref name="name"/> of the factory or object definition that the method of <paramref name="scope"/>
    /// cannot refer to, because it declares the word itself (§2023:11.7.4 GR5)? A refusal of the reference then names that and not the qualifiers.</summary>
    public bool IsInaccessibleToTheMethod(string name, IReadOnlyList<string> qualifiers, Scope scope) =>
        scope.Method is { } method && qualifiers.Count > 0 && _table.MethodTiers.Declares(method, NameKeys.Key(name))
        && _table.NameSet.NearestInNameSet(name, qualifiers, NameSetClass.DataItem | NameSetClass.ConditionName, referencedIn: null) is not null;

    /// <summary>Does the data description entry <paramref name="entry"/> declare <paramref name="word"/> (its own data-name, never a
    /// subordinate's)? Asked of the entry whose description is being bound (<c>DescriptionDemand.IsBeingDescribed</c>, §2023:13.10.3 SR4).</summary>
    public bool EntryDeclares(Core.DataDescriptionEntryContext entry, string word) =>
        entry.dataName()?.GetText() is { } own && NameKeys.Key(own) == NameKeys.Key(word);

    /// <summary>Whether a SELECT of this element already names <paramref name="name"/> (§2023:12.4.5.2 SR2: one SELECT per
    /// file-name).</summary>
    public bool IsSelected(string name) => _table.Files.IsSelected(NameKeys.Key(name));

    /// <summary>A container's GLOBAL file of the spelling, with its containment depth; hidden or not, since the question
    /// is how near the GLOBAL declaration is (<c>ApplyCommitBinder.ScreenEnclosingFileOperand</c>).</summary>
    public DeclarationFact? InheritedFile(string name) =>
        _table.Files.InheritedFileNamed(NameKeys.Key(name)) is { } file
            ? new DeclarationFact(DeclarationKind.FileName, Depth: _data.State.Inherited.FileDepth(file), Spelling: file.CobolName)
            : null;

    /// <summary>ISO §2023:8.4.6.2.1 GR3a seen from a condition-only position, for the name classes that are not data items
    /// (the class twin of <see cref="SymbolTable.ConditionNameHiddenByNearerDataItem"/>): the written
    /// qualifiers reach a level-88 of the spelling, but a constant-name, index-name, file-name, report-name, cd-name, record-key-name, type-name or procedure-name of it, or the element's own name,
    /// declared in a nearer source element is the referenced item (<see cref="NameSet.NearestInNameSet"/>).
    /// The declaration that hides it, or null. Pure: it reports nothing.</summary>
    public DeclarationFact? ConditionNameHiddenByNearerNonDataName(
        string name, IReadOnlyList<string> qualifiers, Scope scope)
    {
        var tier = _table.ConditionNames.ConditionTier(NameKeys.Key(name), qualifiers, scope);
        if (tier.Count == 0) return null;
        int depth = _data.State.Forest.DeclaringDepth(tier[0].Parent);
        return depth > 0 && _table.NameSet.NearestInNameSet(name, qualifiers,
                   NameSet.ReferenceableOtherThanData & ~NameSetClass.ConditionName, referencedIn: null) is { } hider && hider.Depth < depth
            ? hider
            : null;
    }

    /// <summary>§1985:X.1.3.8.2 GR3a for a report-name: the declaration that hides a containing program's GLOBAL
    /// report-name <paramref name="name"/> here, or null when no visible report of the spelling is hidden. "If the name is declared
    /// in program B, the object in program B is the referenced object", so `INITIATE R1` in a program that declares its own `01 R1`
    /// names that data item, and the refusal that it names no report says so (<see cref="DeclarationFact.Placed"/>) rather than
    /// reading as if the container's RD did not exist.</summary>
    public DeclarationFact? ReportNameHiddenBy(string name) =>
        _table.Reports.HiddenReportDepth(name) is { } reportDepth
        && _table.NameSet.NearestInNameSet(name, [], NameSetClass.All & ~NameSetClass.ReportName, referencedIn: null) is { } hider && hider.Depth < reportDepth
            ? hider
            : null;

    /// <summary>§1985:X.1.3.8.2 GR3a for a file-name, the file twin of <see cref="ReportNameHiddenBy"/>: the declaration
    /// that hides a containing program's GLOBAL file-name <paramref name="name"/> here (<see cref="InheritedFile"/> is the GLOBAL file,
    /// hidden or not), or null when the spelling is no inherited file or nothing nearer declares it. The OPEN, CLOSE, READ, WRITE,
    /// REWRITE, DELETE and START of a name this way hidden name the data item, and their refusal says so.</summary>
    public DeclarationFact? FileNameHiddenBy(string name) =>
        InheritedFile(name) is { } global
        && _table.NameSet.NearestInNameSet(name, [], NameSetClass.All & ~NameSetClass.FileName, referencedIn: null) is { } hider && hider.Depth < global.Depth
            ? hider
            : null;

    /// <summary>ISO §2023:8.4.6.2.1 GR3a for a type-name, the type twin of <see cref="FileNameHiddenBy"/>: the declaration that hides a
    /// containing program's GLOBAL type-name <paramref name="name"/> here, or null when no container declares it or nothing nearer
    /// does.</summary>
    public DeclarationFact? TypeNameHiddenBy(string name) =>
        _table.Types.DeclaredOrInherited(NameKeys.Key(name)) is { } type && _data.State.Forest.DeclaringDepth(type) is var depth
        && _table.NameSet.NearestInNameSet(name, [], NameSetClass.All & ~NameSetClass.TypeName, referencedIn: null) is { } hider && hider.Depth < depth
            ? hider
            : null;

    /// <summary>§1985:X.1.3.8.2 GR3a for a record-name, the record twin of <see cref="FileNameHiddenBy"/>: the declaration
    /// that hides the GLOBAL record-name <paramref name="name"/> of a containing program's file (<see cref="InheritedGlobals.FileOfRecordArea"/>)
    /// here, or null when the spelling is no inherited record area or nothing nearer declares it. The WRITE and REWRITE of a name this
    /// way hidden name the nearer data item, and their refusal says so.</summary>
    public DeclarationFact? RecordNameHiddenBy(string name)
    {
        if (_data.State.Inherited.Nearest(NameKeys.Key(name), static d => d.Items.Find(static i => i.RecordOfFile is not null)) is not { } record) return null;
        // The record's own containment distance (a GLOBAL record under a non-GLOBAL FD has no file depth, §2023:13.18.27.3 SR1b).
        int depth = _data.State.Forest.DeclaringDepth(record);
        return _table.NameSet.NearestInNameSet(name, [], NameSetClass.All, referencedIn: null) is { } hider && hider.Depth < depth ? hider : null;
    }

    // ── The REPORT SECTION's declarations ──────────

    /// <summary>The report entries a written reference, held as text by the data division's lookups, reaches (the table's one walk,
    /// <c>ReportNames.EntriesNamed</c>: every report this element can name, the written qualifiers through the §2023:8.4.2.2.3 SR4 walk, the
    /// nearest declaring source element, §2023:8.4.6.2.1 GR3), each as a fact: <see cref="DeclarationKind.ReportSumCounter"/> or
    /// <see cref="DeclarationKind.ReportEntry"/>, its depth, its data-name and its report-name. Read by the report-item refusal
    /// (<see cref="ReportSection.ReportItemReferences.ReportEntryReferenceRefused"/>, §2023:13.8.6.2.3), the ambiguity's wording
    /// (<see cref="SymbolTable.ReportEntriesInTier"/>) and APPLY COMMIT's operand.</summary>
    public List<DeclarationFact> ReportEntriesNamed(string name, IReadOnlyList<string> qualifiers) =>
        _table.Reports.EntryDeclarations(name, qualifiers);

    /// <summary>True when <paramref name="name"/> is defined in the report section and nowhere else (<see cref="SymbolTable.ReportSectionOnlyNames"/>):
    /// the test §2023:13.18.16.3 SR2 needs of a CONTROL operand and §2023:13.15.3 SR16 of a PRESENT WHEN condition.</summary>
    public bool IsReportSectionOnlyName(string name) => _table.ReportEntryNames().ContainsKey(name) && !_table.DataNames.DeclaresOwnDataName(name);

    /// <summary>Is <paramref name="word"/> one of the identifiers ISO §2023:8.4.2.3.3 SR8 bars as a report section subscript: the
    /// LINE-COUNTER or PAGE-COUNTER register, or a sum counter: the name of a report section entry (and of no ordinary-storage
    /// item, §2023:8.4.2.1) that contains a SUM clause.</summary>
    public bool IsReportSubscriptCounter(string word) =>
        CobolNames.Same(word, "LINE-COUNTER")
        || CobolNames.Same(word, "PAGE-COUNTER")
        || (_table.ReportEntryNames().GetValueOrDefault(word) && !_table.DataNames.DeclaresOwnDataName(word));

    /// <summary>Whether <paramref name="word"/> is the name of a sum counter of <paramref name="report"/>: §2023:13.18.53.3 SR4's
    /// other admitted report-section item of a SOURCE clause ("a sum counter defined in the current report").</summary>
    public bool IsSumCounterOf(ReportModel report, string word) =>
        report.SumFamiliesByName[word].Count > 0;

    /// <summary>Is a SUM addend written <paramref name="name"/> OF <paramref name="qualifiers"/> SR4's <c>data-name-1</c> (a report
    /// section item) rather than SR5's identifier-1 (ISO §2023:13.18.54.3)? A name declared in the report section and nowhere else
    /// is (<see cref="IsReportSectionOnlyName"/>: a name also declared in ordinary storage resolves there, §2023:8.4.2.1); so is
    /// one a REPORT-name qualifier points at an entry of (SR4 g): the report-name says which report description's entry is meant).</summary>
    public bool IsRolledAddendName(string name, IReadOnlyList<string> qualifiers) =>
        IsReportSectionOnlyName(name)
        || (qualifiers.Any(q => _data.State.Reports.Declared.Any(r => CobolNames.Same(r.Name, q)))
            && _data.State.Reports.Declared.Any(r => r.EntryFamiliesByName[name].Count > 0));

    /// <summary>The FD's REPORT clause against an RD: whether <paramref name="clause"/>, one report-name-1 of an
    /// FD's REPORT clause, names <paramref name="report"/>, a report description entry of this element. A declaration agreement
    /// (§2023:13.14.3 SR1: "one and only one REPORT clause specifying report-name-1"; §2023:13.18.46.4 GR1), asked of every RD the
    /// clause may describe, so two RDs a refused duplicate report-name declares both keep their file.</summary>
    public bool NamesReport(ReportClauseName clause, ReportModel report) => CobolNames.Same(clause.Name, report.Name);
}
