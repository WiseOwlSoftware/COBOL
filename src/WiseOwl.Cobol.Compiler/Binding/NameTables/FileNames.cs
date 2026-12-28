// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

/// <summary>How far a file-name lookup reaches: <see cref="Visible"/>, the element's own file-names and its containers'
/// GLOBAL ones (§2023:13.18.27.4 GR1); <see cref="Own"/>, the element's own alone, for a position that names an entry of
/// this element's own FILE-CONTROL (an FD or SD's file-name, §2023:13.4.5.3 SR1, §2023:13.4.6.3 SR1; the I-O-CONTROL
/// clauses and APPLY COMMIT's file-names); <see cref="Qualifier"/>, Visible's names hidden or not, for a position where the name
/// is a qualifier of another reference (LINAGE-COUNTER OF file-name, LINE-COUNTER and PAGE-COUNTER OF report-name): "the normal
/// rules for qualification ... are applied until one or more objects is identified" over the whole set of names (§1985:X.1.3.8.2
/// GR1) before a nearer declaration of another class is preferred (GR3a), so a contained program's own data-name R1 hides its
/// container's GLOBAL report R1 as a reference to the report but not as the qualifier of that report's counters.</summary>
internal enum NameReach
{
    Visible,
    Own,
    Qualifier,
}

/// <summary>The file-names of one source element: its
/// own, the containers' GLOBAL ones with the nearer declarations that hide them (<see cref="InheritedGlobals.Declarations"/>), the SELECTed files
/// §2023:12.4.5.2 SR2 and SR3 screen, the first description of each file-name, and the record-key-names its file control entries
/// declare. The element's table composes it (<see cref="SymbolTable.Files"/>); it enters each declaration through the
/// element's <see cref="ElementEntries"/> and writes the file and inheritance slices it was made over, never the
/// <c>DataBinder</c>. <paramref name="nearerHides"/> is <see cref="SymbolTable.NearerNameHides"/>.</summary>
internal sealed class FileNames(ElementEntries entries, FileSlice files, InheritedGlobals inherited,
    Func<string, IReadOnlyList<string>, int, bool> nearerHides)
{
    /// <summary>This element's own file-names: every SELECT's, and the model an FD or SD with no SELECT synthesizes (the last
    /// declaration of a spelling is the one a reference finds).</summary>
    private readonly Dictionary<CobolName, FileModel> _ownFiles = [];

    /// <summary>The files this element's OWN file control entries select, by file-name: the subjects of §2023:12.4.5.2 SR2 (one
    /// SELECT per file-name) and SR3 (each needs an FD or SD). Not <see cref="_ownFiles"/>, which also holds the models an FD
    /// or SD synthesizes; a class-level FILE-CONTROL, which §2023:12.4.3 SR1 forbids, is not screened.</summary>
    private readonly Dictionary<CobolName, FileModel> _selectedFiles = [];

    /// <summary>Whether a SELECT of this element names <paramref name="key"/> (<see cref="Declarations.IsSelected"/>).</summary>
    internal bool IsSelected(CobolName key) => _selectedFiles.ContainsKey(key);

    /// <summary>The containers' GLOBAL file of <paramref name="key"/>'s spelling, hidden or not, or null
    /// (<see cref="Declarations.InheritedFile"/>).</summary>
    internal FileModel? InheritedFileNamed(CobolName key) => inherited.Nearest(key, static d => d.Files.FirstOrDefault());

    /// <summary>Declares a file-name of this element: the file joins the slice in the order written and the table under
    /// <paramref name="name"/>; <paramref name="selected"/> marks a SELECT that §2023:12.4.5.2 SR2 and SR3 screen.</summary>
    internal void Declare(FileModel file, string name, bool selected)
    {
        // The entry stands at the file control entry (FileModel.EntryAt; none for the model an FD or SD with no SELECT synthesizes).
        entries.Enter(NameClass.File, file.CobolName, NameKeys.PositionOf(file.EntryAt), file, file.WrittenName);
        // record-key-name-1 stands where its SOURCE phrase defines it, inside the entry (§2023:8.3.2.2.24).
        if (file.RecordKeySource is { } prime) entries.Enter(NameClass.RecordKeyName, prime.Name, NameKeys.PositionOf(file.RecordKeyAt), prime);
        foreach (var clause in file.AlternateKeyNames)
            if (clause.Source is { } alternate) entries.Enter(NameClass.RecordKeyName, alternate.Name, NameKeys.PositionOf(clause.At), alternate);
        files.Declare(file);
        foreach (var key in RecordKeyNamesDeclared(file))
            (_ownKeyedFiles.TryGetValue(key, out var keyed) ? keyed : _ownKeyedFiles[key] = []).Add(file);
        _ownFiles[NameKeys.Key(name)] = file;
        if (selected) _selectedFiles[NameKeys.Key(name)] = file;
    }

    /// <summary>The file a file-name denotes here: the element's own, which hides a container's of the same spelling
    /// (§2023:8.4.6.2.1 GR3a), else the nearest container's GLOBAL file unless a nearer declaration of the spelling hides it, whatever
    /// its class (§1985:X.1.3.8.2 GR3a; a qualifier position, <see cref="NameReach.Qualifier"/>, reaches it hidden or not, since it stays a
    /// qualifier of its records, <see cref="FileQualifies"/>).</summary>
    internal FileModel? FileNamed(CobolName name, NameReach reach) =>
        _ownFiles.TryGetValue(name, out var own) ? own
        : reach != NameReach.Own && InheritedFileNamed(name) is { } container
            && (reach == NameReach.Qualifier || !nearerHides(name.Word, [], inherited.FileDepth(container))) ? container
        : null;

    /// <summary>The file that holds <paramref name="record"/> (<see cref="FileModel.HoldsRecord"/>: reference identity, never its
    /// spelling): this element's own files in the order declared, then every container's GLOBAL one, so a contained program's
    /// WRITE or REWRITE of a container's record resolves to the container's one connector (§2023:13.18.27.4 GR1 and GR2: the
    /// record-names of a GLOBAL FD are global names). A container's file whose file-name is declared again here, or in a
    /// nearer container, stays the record's file: the record is the item the data-name lookup chose
    /// (§2023:8.4.6.2.1 GR1-GR3; §1985:X.1.3.8.2), and the declaration of a file-name hides a file-name alone. The one
    /// record-to-file question: the binder's record-name-1 rule (<c>FileOperandResolution.ResolveRecordName</c>) and the flag
    /// pass's probe of the same WRITE both ask it here, in the element's scope, a method's included.</summary>
    internal FileModel? FileWhoseRecordIs(DataItem record)
    {
        return record.RecordOfFile is { } file && (files.Declares(file) || inherited.FileDepth(file) > 0) ? file : null;
    }

    /// <summary>The files whose LINAGE-COUNTER an unqualified reference here can name, up to two of them (the register is named only when one is there): of each file-name's files in the set of names,
    /// the nearest that has the register. A declaration of the file-name with no LINAGE
    /// clause declares no LINAGE-COUNTER, so it hides none of a container's GLOBAL one (§2023:8.4.6.2.1 GR1-GR3, §2023:8.4.6.2.6;
    /// §1985:X.1.3.8.2). With <paramref name="everyVisible"/> false the nearest source element that has such a file is asked alone.</summary>
    internal IReadOnlyList<FileModel> LinageCounterFiles(bool everyVisible)
    {
        List<FileModel> counted = [.. _ownFiles.Values.Where(static f => f.Linage is not null)];
        if (!everyVisible) return counted.Count > 0 ? counted : inherited.Container?.LinageFiles?.Members ?? [];
        foreach (var file in GlobalTier<FileModel>.All(inherited.Container?.LinageFiles))
        {
            if (counted.Count > 1) break;
            if (!counted.Exists(f => NameKeys.Key(f.CobolName) == NameKeys.Key(file.CobolName))) counted.Add(file);
        }
        return counted;
    }

    /// <summary>The file with a LINAGE-COUNTER that the file-name <paramref name="qualifier"/> qualifies, the nearest of the spelling that has the register, or null.</summary>
    internal FileModel? LinageCounterFileNamed(string qualifier)
    {
        var key = NameKeys.Key(qualifier);
        return _ownFiles.TryGetValue(key, out var own) && own.Linage is not null ? own
            : inherited.Nearest(key, static d => d.Files.Find(static f => f.Linage is not null));
    }

    /// <summary>Whether the LINAGE clause <paramref name="file"/>'s entry writes was refused there.</summary>
    internal static bool IsLinageRefused(FileModel file) => file is { LinageWritten: true, Linage: null };

    /// <summary>The files of this element and of each containing program, GLOBAL or not, whose LINAGE clause was refused where it is written.</summary>
    internal IEnumerable<FileModel> RefusedLinageFiles =>
        files.Declared.Where(IsLinageRefused).Concat(GlobalTier<FileModel>.All(inherited.Container?.RefusedLinageFiles));

    /// <summary>Whether the FILE STATUS clause of a file of this element or of a containing program, GLOBAL or not, names an item.</summary>
    internal bool HasFileStatusItems => OwnFileStatusItems.Count != 0 || inherited.Container is { FileStatusItems.IsEmpty: false };

    /// <summary>Whether the FILE STATUS clause of a file of this element or of a containing program names <paramref name="item"/>. A container's file need not be GLOBAL for its status
    /// item, made visible by the item's own GLOBAL clause, to be referenced here.</summary>
    internal bool IsFileStatusItem(DataItem item) => OwnFileStatusItems.Contains(item) || inherited.Container?.FileStatusItems.Contains(item) == true;

    /// <summary>The items this element's FILE STATUS clauses name, asked of the procedure division's statements, when every clause is resolved.</summary>
    private HashSet<DataItem> OwnFileStatusItems =>
        field ??= files.Declared.Select(static f => f.FileStatusItem).OfType<DataItem>().ToHashSet<DataItem>(ReferenceEqualityComparer.Instance);

    /// <summary>The containers' GLOBAL files under commit control that a file-name of this element's can name: no nearer file of the spelling hides them.</summary>
    internal IEnumerable<FileModel> InheritedCommitFiles =>
        GlobalTier<FileModel>.All(inherited.Container?.CommitFiles)
            .Where(f => NameKeys.Key(f.CobolName) is var key && !_ownFiles.ContainsKey(key) && ReferenceEquals(InheritedFileNamed(key), f));

    /// <summary>The element's own files, one per file-name (the last declared of a spelling).</summary>
    internal IEnumerable<FileModel> OwnFiles => _ownFiles.Values;

    /// <summary>The source position of each file-name's first file description entry or sort-merge file description entry,
    /// across both kinds (<see cref="DeclareFileDescriptions"/>): the entry at that position is the one that stands.</summary>
    private readonly Dictionary<CobolName, int> _firstFileDescriptions = [];

    /// <summary>Declare where each file-name of the FILE SECTION <paramref name="fs"/> is first described, before any of its entries
    /// binds (<c>FileSectionBinder.BindFileSection</c>).</summary>
    internal void DeclareFileDescriptions(Core.FileSectionContext fs)
    {
        void Note(Core.FileNameContext? name, Antlr4.Runtime.IToken start)
        {
            if (name is null) return;
            var key = NameKeys.Key(name.GetText());
            if (!_firstFileDescriptions.TryGetValue(key, out var at) || start.StartIndex < at) _firstFileDescriptions[key] = start.StartIndex;
        }
        foreach (var fd in fs.fileDescriptionEntry()) Note(fd.fileName(), fd.Start);
        foreach (var sd in fs.sortMergeDescriptionEntry()) Note(sd.fileName(), sd.Start);
    }

    /// <summary>Is the entry starting at <paramref name="entryStart"/> a second description of the file-name it writes,
    /// <paramref name="name"/>? No qualifier can tell two descriptions of one file-name apart (a declaration question; the first
    /// stands).</summary>
    internal bool DescribedEarlier(Core.FileNameContext name, Antlr4.Runtime.IToken entryStart) =>
        _firstFileDescriptions[NameKeys.Key(name.GetText())] != entryStart.StartIndex;

    /// <summary>How many distinct file-names the SAME clause <paramref name="same"/> writes, whatever each identifies: the
    /// clause is defined over two or more files (§2023:12.4.6.4.2, §2023:12.4.6.4.4 GR1).</summary>
    internal static int DistinctFileNamesWritten(Core.SameClauseContext same) =>
        same.fileName().Select(f => NameKeys.Key(f.GetText())).Distinct().Count();

    /// <summary>The SELECTed files SR3 screens, with the file-name as the SELECT wrote it.</summary>
    internal IEnumerable<(string Name, FileModel File)> SelectedFiles => _selectedFiles.Select(p => (p.Key.Word, p.Value));

    /// <summary>The file of a containing source element, described with no GLOBAL clause, that an unqualified clause operand spells
    /// (§2023:12.4.6.3.3 SR1: the APPLY COMMIT clause's file-name-1 "shall be specified in the FILE-CONTROL paragraph of the source
    /// element that contains this clause"), or null. Such a file is not visible here (§2023:8.4.6.2.2), so it names nothing: the
    /// question only words the refusal of an operand that reached no data item.</summary>
    internal FileModel? ContainerLocalFileSpelled(WrittenDataName operand)
    {
        if (operand.Qualifiers.Count != 0) return null;
        return inherited.Nearest(NameKeys.Key(operand.Name), static d => d.LocalFiles.FirstOrDefault());
    }

    /// <summary>Whether <paramref name="qualifier"/>, the outermost qualifier of a data reference, is the file-name of the file that
    /// holds the record <paramref name="root"/> (the file-report-qualifier, §2023:8.4.2.2.2 Format 1): this element's own file of the
    /// spelling, or any container's GLOBAL one, hidden or not. Qualification is applied over the whole set of
    /// names "until one or more objects is identified" (§1985:X.1.3.8.2 GR1) before the nearer one is chosen (GR3a), so a contained
    /// program's own FD FA hides its container's GLOBAL FA as a reference to the file but not as the qualifier of that file's record:
    /// `FX OF FREC OF FA`, which only the container's FX answers, names it (GR2).</summary>
    internal bool FileQualifies(string qualifier, DataItem root)
    {
        var key = NameKeys.Key(qualifier);
        if (_ownFiles.TryGetValue(key, out var own) && own.HoldsRecord(root)) return true;
        return root.RecordOfFile is { } file && inherited.FileDepth(file) > 0 && NameKeys.Key(file.CobolName) == key;
    }

    /// <summary>Whether <paramref name="word"/> is a file-name <see cref="FileQualifies"/> asks a record of.</summary>
    internal bool IsQualifyingFileName(string word)
    {
        var key = NameKeys.Key(word);
        return _ownFiles.ContainsKey(key) || InheritedFileNamed(key) is not null;
    }

    /// <summary>Does the file-name a <c>&gt;&gt;TURN</c> directive's FILE phrase writes name <paramref name="file"/>, the file a
    /// statement references (§2023:7.3.25.4 GR6, GR8: a file-scoped directive enables or disables checking for the statements that
    /// reference that file)? The directive stands outside every source element, so its word is no reference this element's table
    /// identifies; the statement's file is already identified, and the question is answered with the table's one name equality
    /// .</summary>
    internal static bool DirectiveNamesFile(string directiveWord, FileModel file) => NameKeys.Key(directiveWord) == NameKeys.Key(file.CobolName);

    /// <summary>The files whose entries declare the record-key-name <paramref name="name"/>: this
    /// element's own, then every container's GLOBAL ones, nearest first, one whose file-name a nearer declaration hides included, since its keys' names are in the set §2023:8.4.6.2.1 GR1 draws on
    /// (each name of the set is ranked at its own depth, <see cref="InheritedGlobals.FileDepth"/>).</summary>
    internal IEnumerable<FileModel> FilesDeclaringRecordKey(CobolName name)
    {
        if (_ownKeyedFiles.TryGetValue(name, out var own))
            foreach (var file in own)
                if (ReferenceEquals(_ownFiles.GetValueOrDefault(NameKeys.Key(file.CobolName)), file)) yield return file;
        for (var declared = inherited.Declarations(name); declared is not null; declared = declared.Outer)
            foreach (var file in declared.KeyedFiles) yield return file;
    }

    /// <summary>This element's files by each record-key-name their entries declare.</summary>
    private readonly Dictionary<CobolName, List<FileModel>> _ownKeyedFiles = [];

    /// <summary>The record-key-names <paramref name="file"/>'s entry declares, each once: a key clause with the SOURCE phrase defines one (§2023:8.3.2.2.24).</summary>
    internal static IEnumerable<CobolName> RecordKeyNamesDeclared(FileModel file) =>
        file.AlternateKeyNames.Where(static a => a.Source is not null).Select(static a => a.Operand.Name)
            .Concat(file is { RecordKeySource: not null, RecordKeyOperand: { } prime } ? [prime.Name] : []).Select(static n => NameKeys.Key(n)).Distinct();

    /// <summary>Whether a key clause of <paramref name="file"/>'s entry declares the record-key-name <paramref name="key"/>, reached by
    /// the written <paramref name="qualifiers"/> (§2023:8.4.2.2.2 Format 6). A declaration question, answered from the clauses as
    /// written: a SOURCE phrase whose operands did not resolve declares its name all the same.</summary>
    internal static bool DeclaresRecordKeyName(FileModel file, CobolName key, IReadOnlyList<string> qualifiers) =>
        (file is { RecordKeySource: not null, RecordKeyOperand: { } prime } && NameKeys.Key(prime.Name) == key
            || file.AlternateKeyNames.Exists(a => a.Source is not null && NameKeys.Key(a.Operand.Name) == key))
        && RecordKeyNameQualifiersAdmit(file, qualifiers);

    /// <summary>The SOURCE-form keys of <paramref name="file"/> that the written reference <paramref name="written"/> names: the one
    /// answer to ISO §2023:14.9.30.3 SR11 / §2023:14.9.41.3 SR7 / §2023:12.4.5.7.3 SR5's "specified as a record-key-name … in the
    /// file control entry", as a counted set (prime key first, then the alternates in declaration order). A record-key-name is its
    /// own name class (§2023:8.3.2.2.24), scoped by its file control entry (§2023:8.4.6.2.4), and its declarations are the entry's
    /// key clauses, so the table reads them off the file that carries them. The reference's IN/OF list:
    /// §2023:8.4.2.2.2 Format 6 (qualified-record-key-name) qualifies a record-key-name by one file-name, so a reference qualified
    /// by anything but this file's own name names no key of it.
    /// <para>The answer is a set, never the first match. Nothing forbids two of this entry's clauses declaring
    /// the same record-key-name (§2023:8.3.2.2), and Format 6's only qualifier is the file-name both share, so no reference can
    /// single either out: §2023:8.4.2.2.3 SR1's error, reported by the caller's one ambiguity verdict. Returning the first match
    /// would bind such a reference silently to the prime key.</para></summary>
    internal NameCandidates<KeyNameReading> RecordKeyNamesOf(FileModel file, WrittenDataName written)
    {
        List<KeyNameReading> named = [];
        if (!RecordKeyNameQualifiersAdmit(file, written.Qualifiers)) return new(named);
        var key = NameKeys.Key(written.Name);
        if (file.PrimeKey is { IsSourceForm: true } pk && NameKeys.Key(pk.RecordKeyName!) == key)
            named.Add(new KeyNameReading.RecordKeyName(file, -1));
        for (int i = 0; i < file.AlternateKeys.Count; i++)
            if (file.AlternateKeys[i].Key is { IsSourceForm: true } alt && NameKeys.Key(alt.RecordKeyName!) == key)
                named.Add(new KeyNameReading.RecordKeyName(file, i));
        return new(named);
    }

    /// <summary>Record the reference <paramref name="written"/> to the record-key-name <paramref name="key"/>, once the caller's
    /// uniqueness verdict chose it.</summary>
    internal void RecordRecordKeyName(KeyNameReading.RecordKeyName key, WrittenDataName written)
    {
        if (!entries.RecordsReferences || written.Line == 0) return;
        var source = key.KeyIndex < 0 ? key.File.RecordKeySource : key.File.AlternateKeys[key.KeyIndex].Clause.Source;
        entries.Record(entries.EntryOf(source!), new SymbolPosition(written.Line, written.Column), written.Length);
    }

    /// <summary>Whether a key clause of <paramref name="file"/>'s entry that did not resolve (an operand referencing nothing
    /// describable, already reported by that clause's own SR2 row) is the one a key-level COLLATING SEQUENCE operand
    /// <paramref name="written"/> was written to name, so the operand is not reported a second time as "not a key of this file"
    /// (one fault, one verdict). A data-name-1 clause matches by spelling (its operand names nothing, so no qualification can be
    /// judged); a SOURCE-form clause matches its record-key-name under Format 6's qualifier rule. A SOURCE-form clause is
    /// unresolved when one of its operands is, never because <see cref="AlternateKeyClause.Item"/> is null, which it always is for
    /// that form (reading it that way would treat every SOURCE alternate as unresolved, and <c>COLLATING SEQUENCE OF AK IN
    /// another-file</c> would be dropped unreported). A declaration question: no symbol answers.</summary>
    internal bool DeclaresUnresolvedKeyNamed(FileModel file, WrittenDataName written)
    {
        var key = NameKeys.Key(written.Name);
        bool Matches(WrittenDataName clauseName, RecordKeySource? source) =>
            NameKeys.Key(clauseName.Name) == key && (source is null || RecordKeyNameQualifiersAdmit(file, written.Qualifiers));
        static bool Unresolved(DataItem? item, RecordKeySource? source) =>
            source is null ? item is null : source.Operands.Any(o => o.Item is null);
        return file.RecordKeyOperand is { } rk && file.PrimeKey is null && Matches(rk, file.RecordKeySource)
            || file.AlternateKeyNames.Any(a => Unresolved(a.Item, a.Source) && Matches(a.Operand, a.Source));
    }

    /// <summary>Whether a record-key-name reference's IN/OF list can name a key of <paramref name="file"/>: none, or §2023:8.4.2.2.2
    /// Format 6's one file-name qualifier naming this file.</summary>
    private static bool RecordKeyNameQualifiersAdmit(FileModel file, IReadOnlyList<string> qualifiers) =>
        qualifiers.Count == 0
        || qualifiers.Count == 1 && NameKeys.Key(qualifiers[0]) == NameKeys.Key(file.CobolName);
}
