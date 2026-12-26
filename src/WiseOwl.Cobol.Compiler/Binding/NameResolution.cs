// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;


namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>What a written name resolved to as an INDEX-NAME.</summary>
internal enum IndexRefOutcome
{
    /// <summary>The spelling names no index-name visible here — resolve it as a data-name.</summary>
    NotAnIndexName,
    /// <summary>Exactly one declaration survives the qualification — <see cref="IndexRef.Decl"/>.</summary>
    Resolved,
    /// <summary>An index-name reference that identifies no single declaration: already REPORTED (or, in a
    /// probe, deliberately not). The caller must not re-resolve it as a data-name, which would report a
    /// second, false "not defined".</summary>
    Failed,
}

/// <summary>The outcome of <see cref="ResolveIndexName"/>.</summary>
internal readonly record struct IndexRef(IndexRefOutcome Outcome, IndexDeclaration? Decl)
{
    /// <summary>The C# read of the reference: the declaration's cell, or — for a failed reference whose error
    /// already fails the compile — an inert occurrence number, so the bind continues without a cascade.</summary>
    public string Cell => Decl?.Cell ?? "1";
}

/// <summary>
/// ⛔ <b>QUALIFICATION: THE NAME A DATA REFERENCE WRITES, RESOLVED OVER THE SYMBOLS</b> (ISO §2023:8.4.2.2,
/// DESIGN-architecture-review §8.3 (4)). "Qualification is the specification of superordinate names from the hierarchy to which a
/// user-defined name belongs" (§2023:8.4.2.2.1); a reference shall "uniquely identify" its resource, and §2023:8.4.2.2.3 SR1 makes the
/// written qualifiers establish that. This type asks the candidates of a spelling from <see cref="DataBinder"/>'s symbol tables
/// (<c>SymbolTable.IdentifyDataName</c>, <c>Symbols</c>), decides uniqueness, and says why when it cannot: the unqualified and qualified
/// data-name verdict (<see cref="DataItemNamed"/>, over <see cref="SymbolTable.IdentifyDataName"/>'s candidate set), the index-name lookup
/// (§2023:8.4.2.2.3 SR6, <see cref="ResolveIndexName"/>), the one COBOL1639 report (<see cref="ReportUnidentified"/>, with the
/// misqualified- and hidden-condition-name wordings) and the §2023:13.7.3 SR4 LINKAGE screens every identifier entry asks.
/// <para>It holds no place and no subscript: <see cref="ReferenceResolver"/>'s identification step calls it first and the place
/// half builds from the <see cref="DataItem"/> it answers. The per-resolution state it shares with the other parts
/// (<see cref="ReferenceResolver.Probing"/>, the <see cref="ReferenceReports"/> ledger <see cref="ReferenceResolver.ReportOnce"/> asks) is the funnel's.</para>
/// </summary>
internal sealed class NameResolution(ReferenceResolver refs, DataBinder data)
{
    /// <summary>The data items a written qualifier names in the active scope: the declarations a reference qualified by it answers
    /// through on the refusal ledger (<see cref="EditionContext.NoteCauseReportedAtEntry(IEnumerable{object})"/>).</summary>
    private IEnumerable<object> QualifierItems(string qualifier) =>
        data.Symbols.DataNames.TryResolve(NameKeys.Key(qualifier), data.ActiveScope, out var items) ? items : [];

    /// <summary>⛔ THE ONE §2023:8.4.3.2.3 SR4 TEST, "Function-pointer-name-1 shall be defined as a function-pointer data item": the
    /// FUNCTION-POINTER data item the word <paramref name="written"/> names in the active scope, or null. The name is the word the
    /// reference writes, identified by the symbol table (<see cref="SymbolTable.IdentifyDataName"/>, unqualified: qualification
    /// is not part of the name form); its candidates are the NEAREST declaring source element's (§2023:8.4.6.2.1 GR3), so a
    /// contained program's own FUNCTION-POINTER hides a container's GLOBAL one of the same name instead of counting it as a
    /// rival, and the function-pointers are picked from that narrowed set. A function-identifier with or without the word FUNCTION asks it
    /// (<c>IntrinsicBinder</c>), and the two readers of a '(' after a name in a list: the subscript segmenter
    /// (<c>SubscriptBinder.CannotBeSubscripted</c>) and the position walk (<c>PositionBinder.IsFunctionBearing</c>).</summary>
    internal DataItem? FunctionPointerNamed(Antlr4.Runtime.IToken written, bool report) =>
        FunctionPointerAmong(data.Symbols.IdentifyDataName(new WrittenQualifiedName(written, []), report));

    /// <summary>The one function-pointer data item among a name's <paramref name="candidates"/> that a function-identifier may be written
    /// with, or null. The storage-claim pass asks it too, in the scope of the element whose activations it reads.</summary>
    internal static DataItem? FunctionPointerAmong(NameCandidates<DataItem> candidates) =>
        candidates.SingleWhere(static c => c.Pic?.Category is PicCategory.FunctionPointer) is { IsTableElement: false } only ? only : null;

    /// <summary>The COBOL1639 report for a reference no declaration identifies (kb/Work R30): "not defined"
    /// when the bare name exists nowhere; "does not uniquely identify" when it exists but the qualifiers or an
    /// ambiguity defeat resolution (§2023:8.4.2.2 — qualification shall establish uniqueness). <paramref name="written"/> is the
    /// name <paramref name="dref"/> writes, or null for a reference that writes none (a LINAGE-COUNTER, LINE-COUNTER or PAGE-COUNTER
    /// register, whose source text as written, WrittenSource.Of(dref), the wording then quotes).</summary>
    internal void ReportUnidentified(Core.DataReferenceContext dref, WrittenQualifiedName? written)
    {
        string name = written?.Name ?? WrittenSource.Of(dref);
        IReadOnlyList<string> qualifiers = written?.QualifierWords ?? [];
        // ⛔ A NAME DECLARED AS SOMETHING OTHER THAN A DATA ITEM IS NOT UNDEFINED: the one query of
        // what it IS. "Not defined" would send the user hunting a declaration that is right there.
        var nonData = data.Symbols.Declared.OtherThanData(name, qualifiers, data.ActiveScope);
        // ⛔ A NAME WHOSE DECLARATION WAS REFUSED IS THAT ONE REFUSAL'S CONSEQUENCE (kb/Work PB7440): a screen-name of a SCREEN
        // SECTION refused where it stands (the edition's gate, screen-section-2002; a method, §2023:13.9.3 SR1) or of an entry refused
        // by its level-number (§2023:13.18.33.3 SR6), or a constant-name whose entry yielded no value (a cycle, a bad operand). The
        // declaration's own error is the one diagnostic; the reference answers for its statement through the refusal ledger
        // and reports nothing more. A refusal the ledger does not hold is left to the statement funnel's COBOL2362 net.
        // A screen-name of a bound section is no such consequence: it is reported below as a name that is no data item.
        object? refusedScreen = nonData is { Kind: DeclarationKind.ScreenEntry } ? data.Symbols.DataNames.RefusedScreenDeclarationOf(name) : null;
        if (refusedScreen is not null || nonData is { Kind: DeclarationKind.ConstantName, DeclarationRefused: true })
        {
            if (refs.ReportOnce(dref))
                data.Edition.NoteCauseReportedAtEntry(refusedScreen is not null ? [refusedScreen] : data.Symbols.Constants.DeclaredEntriesOf(name));
            return;
        }
        if (!refs.ReportOnce(dref)) return;
        if (nonData is null && data.Edition.NoteCauseReportedAtEntry(data.Symbols.Reports.RefusedEntriesOf(name))) return;
        // ⛔ A DEBUG-ITEM WORD IS NOT UNDEFINED: §1985:XV.1.3.2 reserves the register's names, so no declaration can give
        // them, and the family is activated only inside a debugging section under WITH DEBUGGING MODE. A reference
        // anywhere else is §1985:XV.3.2.3 SR11's violation ("References to the special register DEBUG-ITEM are restricted
        // to references from within a debugging section"), the same COBOL6442 the statement funnel reports over an
        // activated register — never "not defined" (kb/Work PB7396).
        if (nonData is null && NameTables.DebugRegisterNames.IsRegisterWord(WiseOwl.Cobol.Runtime.CobolNames.UpperFold(name), data.Edition.Edition.Year))
        {
            data.Edition.Error(DiagnosticCatalog.DebugItemOutsideDebuggingSection, NameTables.DebugRegisterNames.OutsideDebuggingSectionMessage);
            return;
        }
        string text = WrittenSource.Of(dref);
        // The name printed back is the programmer's spelling: `name` is the comparison key, which stands a character the edition does not fold
        // for a private-use one (CobolNames.EditionSpelling).
        string spelled = written is { } w ? WrittenSource.Of(w.Head) : name;
        IReadOnlyList<string> spelledQualifiers = written is { } wq ? [.. wq.Qualifiers.Select(WrittenSource.Of)] : qualifiers;
        // ⛔ A DECLARED INDEX-NAME (the resolver-level twin of SetBinder's screen): `ADD 1 TO IX`
        // and `CALL "P" USING IX` put an index-name in an identifier position. §2023:13.18.38.3 SR7 closes the list of
        // contexts an index-name may appear in, and this position is not one, so the reference is refused for the
        // CATEGORY — the same COBOL1637 DISPLAY / MOVE / COMPUTE already draw.
        if (nonData is { Kind: DeclarationKind.IndexName })
        {
            data.Edition.Error(DiagnosticCatalog.IndexNameContext,
                $"'{text}' is an index-name, which is not an identifier ({EditionInfo.Designated(data.Edition.Edition.NotAnIdentifier())}): {data.Edition.Edition.AdmitsIndexNameOnly()} "
                + "as a subscript, in PERFORM/SEARCH VARYING, in SET, or in a relation condition, and "
                + $"this position needs an identifier. SET a data item to the index first (SET data-item TO {text}) "
                + "and reference the data item");
            return;
        }
        // ⛔ A DECLARED REPORT SECTION ENTRY IS NOT UNDEFINED EITHER. A printable item, a group entry or a
        // report group of this source element's reports — or of a container's GLOBAL report — is in no name table the
        // lookup above reads, so `MOVE PV TO W` and `DISPLAY DL` were told "no declaration gives the name" about names
        // the REPORT SECTION declares. The reference is refused for its position (§2023:13.8.6.2.3, §2023:13.15.3 SR7); the
        // admitted ones — a sum counter, resolved before name lookup, and a DETAIL group named by GENERATE — never get here.
        // ⛔ AN AMBIGUOUS ORDINARY REFERENCE IS TOLD ITS AMBIGUITY FIRST: when the written qualifiers reach
        // SEVERAL data items, §2023:8.4.2.2.3 SR1 ("uniqueness shall be established through a sequence of qualifiers that precludes
        // any ambiguity of reference") is the rule the reference breaks whether or not a report entry spells the same, and the data-name candidates are the ones the programmer
        // can write more qualifiers to single out. The report entry is the verdict only when no ambiguity among data items
        // stands in its way: the candidates (SymbolTable.IdentifyDataName) are the ones that rank with the report entries, because
        // the lookup leaves none that a report entry of a NEARER source element hides (§2023:8.4.6.2.1 GR3a),
        // NameSet.NearestInNameSet), so the refusal still stands when the data items are ambiguous GLOBAL ones of
        // a farther element and when there is only one.
        var dataItems = written is { } named ? data.Symbols.IdentifyDataName(named, report: false) : new NameCandidates<DataItem>([]);
        if (data.ReportReferences.ReportEntryReferenceRefused(dataItems, $"'{text}'", name, qualifiers)) return;
        // A report entry of the data items' own source element is a data-name §2023:8.4.2.2.3 SR1 counts with them, so the
        // ambiguity's text counts it too.
        int reportEntries = dataItems.Count > 1 ? data.Symbols.ReportEntriesInTier(dataItems, name, qualifiers) : 0;
        static string ReportEntriesWording(int count) => count == 0
            ? ""
            : $" (counting {(count == 1 ? "a REPORT SECTION entry" : $"{count} REPORT SECTION entries")} of that spelling)";
        string msg;
        // The uniqueness rule is the edition's own: §1985:IV.4.3.8.1 SRL2.1 below COBOL-2002.
        string rule = data.Edition.Edition.CiteRule("§1985:IV.4.3.8.1 SRL2.1", "§2023:8.4.2.2", y2002: "§2002:8.4.1.1", y2014: "§2014:8.4.1.1");
        // ⛔ A DECLARED CONDITION-NAME: one qualified by a data-name it is NOT subordinate to (`IS-A OF
        // H1`, H1 an unrelated record; `IS-A OF G1 OF S`, real ancestors in reversed order) is worded by the one
        // misqualified-condition text. Every other kind — an alphabet-name (GnuCOBOL's INSPECT CONVERTING
        // alphabet is an extension no edition admits), a constant-name (`ADDRESS OF C`), a type-name or
        // a type declaration's member (§2023:13.18.58.4 GR1/GR2) — identifies no data item (§2023:8.4.2.1).
        // ⛔ BUT AT COBOL-85 A CONDITION-NAME THE QUALIFIERS ALSO REACH BESIDE A DATA ITEM IS THE AMBIGUITY ITSELF:
        // condition-names, data-names and record-names are one disjoint set (§1985:IV.4.2.2.1.1), so the reference names neither.
        if (dataItems.ConditionNameCount > 0)
            msg = $"'{text}' does not uniquely identify a data item — {dataItems.ItemCount + reportEntries} data "
                + $"declaration{(dataItems.ItemCount + reportEntries == 1 ? "" : "s")} and {dataItems.ConditionNameCount} "
                + $"condition-name{(dataItems.ConditionNameCount == 1 ? "" : "s")} of '{spelled}' match"
                + (qualifiers.Count == 0 ? "" : " the written qualifiers")
                + " (§1985:IV.4.2.2.1.1: condition-names, data-names and record-names are one disjoint set, and "
                + $"{rule} — qualification shall establish uniqueness; qualify the reference to single one out).";
        else if (nonData is { Kind: DeclarationKind.ConditionName })
            msg = MisqualifiedConditionText(text, spelled, spelledQualifiers, data.Edition.Edition);
        // ⛔ A DECLARED MNEMONIC-NAME IS NOT UNDEFINED EITHER: SPECIAL-NAMES declares it, but it names an
        // implementor switch, device or feature, never a data item, so `MOVE SW1 TO X` is refused for what SW1 is.
        else if (qualifiers.Count == 0 && dref.dataReferenceSuffix().Length == 0
                 && data.Symbols.Identify(dref.cobolWord(), NameClasses.Mnemonic, report: false)?.Symbol is { } mnemonic)
            msg = $"'{text}' is the mnemonic-name of the {ImplementorNames.KindWord(mnemonic.Kind)} '{mnemonic.Name}' that SPECIAL-NAMES declares, "
                + $"not a data item, so this reference identifies no data item ({data.Edition.Edition.Quoted()}).";
        else if (nonData is { } declared)
            msg = $"'{text}' {declared.DeclaredAs(text, spelled, data.Edition.Edition)}, so this reference identifies no data item ({data.Edition.Edition.Quoted()}).";
        // ⛔ NOR IS A PROPERTY-NAME THE REPOSITORY PARAGRAPH DECLARES: it is referenced with the object that has the property.
        else if (ConstructRegistry.IsAvailable(data.Edition.Edition, Constructs.RepositoryProperty2002)
                 && data.Symbols.Properties.DeclaresPropertySpecifier(name)
                 && data.Symbols.DataNameDeclarationCounts(name, qualifiers, data.ActiveScope) is not { Declared: > 0 })
            msg = $"'{text}' identifies no data item: '{spelled}' is a property-name the REPOSITORY paragraph declares, and "
                + (qualifiers.Count == 0
                    ? $"an object property is written '{spelled} OF' its object or class ("
                      + data.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.9.1", "§2023:8.4.3.9.2", y2014: "§2014:8.4.2.9.1") + ")."
                    : $"no object or class that '{string.Join(" OF ", spelledQualifiers)}' names has that property ("
                      + data.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.9.2 SR3, SR4", "§2023:8.4.3.9.3 SR3, SR4", y2014: "§2014:8.4.2.9.2 SR3, SR4") + ").");
        else if (data.Symbols.DataNameDeclarationCounts(name, qualifiers, data.ActiveScope) is not { Declared: > 0 } counts)
            // ⛔ NOR IS A SWITCH-STATUS CONDITION-NAME: SPECIAL-NAMES declares it, and its one format is the word alone, so a subscript or a
            // qualifier leaves the reference in no format; written alone where a data item is required, it identifies none.
            msg = written is not null && data.Symbols.Identify(dref.cobolWord(), NameClasses.SwitchCondition, report: false)?.Symbol is { } status
                ? $"'{spelled}' is the condition-name of the {(status.IsOn ? "on" : "off")} status of the switch '{status.ImplementorName}' that SPECIAL-NAMES declares, "
                  + (qualifiers.Count > 0 || dref.dataReferenceSuffix().Length > 0
                      ? $"and '{text}' is no reference to it: a switch-status condition-name is written alone, with no qualifier or subscript ("
                        + data.Edition.Edition.CiteRule("§1985:VI.6.3.1.4", "§2023:8.4.4.2", y2002: "§2002:8.4.3.1", y2014: "§2014:8.4.3.1") + ")."
                      : $"not a data item, so this reference identifies no data item ({data.Edition.Edition.Quoted()}).")
                : $"'{text}' is not defined — no declaration in this source element gives the name '{spelled}', so "
                + $"the statement's reference identifies no resource ({data.Edition.Edition.Quoted()}). Check the spelling, or declare the item.";
        else if (qualifiers.Count == 0)
            msg = $"'{text}' does not uniquely identify a data item — {counts.Declared + reportEntries} declarations share the "
                + $"name{ReportEntriesWording(reportEntries)} and no qualification distinguishes them ({rule} — "
                + "qualification shall establish uniqueness).";
        else
        {
            int matches = counts.Reached + reportEntries;
            // A qualifier whose SAME AS or TYPE clause was refused copied no subordinate for the reference to find: the reference
            // is the refusal's cascade, answered through the ledger by the items the qualifier names.
            if (matches <= 1 && data.Edition.NoteCauseReportedAtEntry(spelledQualifiers.SelectMany(QualifierItems)))
                return;
            msg = matches > 1
                ? $"'{text}' does not uniquely identify a data item — {matches} declarations of '{spelled}'"
                  + $"{ReportEntriesWording(reportEntries)} match "
                  + $"the written qualifiers ({rule} — qualification shall establish uniqueness; write "
                  + "further qualifiers to single one out)."
                : $"'{text}' does not uniquely identify a data item — '{spelled}' is declared, but not under the "
                  + $"given qualifier{(qualifiers.Count > 1 ? "s" : "")} ({string.Join(" OF ", spelledQualifiers)}) "
                  + $"({rule} — qualification shall establish uniqueness).";
        }
        data.Edition.Error(DiagnosticCatalog.UndefinedReference, msg);
    }

    /// <summary>⛔ THE ONE WORDING of a reference whose word is a DECLARED level-88 condition-name that the written
    /// qualifiers do not reach — every site that finds no condition-name under the qualifiers says
    /// this, and never "not defined". ISO §2023:13.16.3 SR23: "Each condition-name is subordinate to the data-name with
    /// which it is associated", and §2023:8.4.2.2.3 SR5: "The qualification of a condition-name may include the
    /// conditional variable with which the condition-name is associated, as well as by any name by which that
    /// conditional variable may be qualified" — in SR4's order of successively more inclusive levels. So a
    /// qualifier the conditional variable is not subordinate to, or ancestors written in reversed order, identify
    /// NO condition-name. Unqualified, the word is a condition-name written where a data item is required.</summary>
    internal static string MisqualifiedConditionText(string text, string name, IReadOnlyList<string> qualifiers, EditionInfo edition) =>
        qualifiers.Count == 0
            ? $"'{text}' is a condition-name (a level-88 entry), which identifies no data item, and this "
              + $"reference requires one ({edition.Quoted()})."
            : $"'{text}' does not identify a condition-name — '{name}' is declared as a condition-name, but none "
              + $"is subordinate to the given qualifier{(qualifiers.Count > 1 ? "s" : "")} "
              + $"({string.Join(" OF ", qualifiers)}): a condition-name is qualified only by its conditional "
              + "variable and that variable's containing groups, innermost first ("
              + edition.CiteRule("§1985:IV.4.3.8.1 SRL2.4", "§2023:13.16.3 SR23; §2023:8.4.2.2.3 SR4, SR5",
                  // 2002 states the condition-name's qualifiers inside SR4; 2014 adds SR5 as 2023 does.
                  y2002: "§2002:13.14.2 SR21; §2002:8.4.1.1.2 SR4", y2014: "§2014:13.16.2 SR23; §2014:8.4.1.1.2 SR4, SR5")
              + ").";

    /// <summary>The wording of a reference in a CONDITION-ONLY position whose word names a level-88 of a containing program
    /// that a nearer declaration of the spelling hides (<see cref="SymbolTable.ConditionNameHiddenByNearerDataItem"/>;
    /// <see cref="Declarations.ConditionNameHiddenByNearerNonDataName"/>):
    /// the reference names that item, so it is neither a misqualified condition-name nor an undeclared word, and saying
    /// either states the opposite of the facts. <paramref name="nearer"/> is what the nearer declaration is ("a data
    /// item", a CAPACITY register: <see cref="DeclarationFact.ClassPhrase"/>).</summary>
    internal static string HiddenConditionText(string text, string name, string nearer, EditionInfo edition) =>
        $"'{text}' names {nearer}, not a condition-name, and this position requires a condition-name: '{name}' is "
        + "declared in a source element nearer than the containing program whose GLOBAL condition-name "
        + $"'{name}' it hides ({NearerDeclarationRule(edition)}).";

    /// <summary>⛔ THE ONE WORDING OF "THIS NAME IS HIDDEN HERE": what <paramref name="written"/> names in this
    /// program (<see cref="DeclarationFact.Placed"/>), which GLOBAL name of a containing program it hides (<paramref name="globalKind"/>,
    /// "report-name" or "file-name") and the rule that makes the nearer declaration the referenced one. The report verbs' refusals
    /// (<c>ReportWriterBinder.HidingOfReportName</c>) and the file verbs' (<c>StatementValidation.ResolveFileWord</c>, the I-O-CONTROL
    /// clauses) each say it, so the file verbs never tell the programmer that no SELECT gave a name that one gives.</summary>
    internal static string HidingClause(DeclarationFact hider, string written, string globalKind, EditionInfo edition) =>
        $"'{written}' here names {hider.Placed(edition)}, which hides the GLOBAL {globalKind} '{written}' of a containing program "
        + $"({NearerDeclarationRule(edition)})";

    /// <summary>THE ONE CITATION of the rule a nearer declaration hides a containing program's GLOBAL name by, whatever the classes
    /// (§1985:X.1.3.8.2 GR3a; §2023:8.4.6.2.1 GR3a), quoted in <paramref name="edition"/>'s own words: the refusals that name a hiding
    /// declaration (<see cref="HiddenConditionText"/>; the report verbs') each say it.</summary>
    internal static string NearerDeclarationRule(EditionInfo edition) =>
        edition.CiteRule(
            "§1985:X.1.3.8.2 GR3a: \"If the name is declared in program B, the object in program B is the referenced object\"",
            "§2023:8.4.6.2.1 GR3a: " + DeclaredInB,
            y2002: "§2002:8.4.5.1 GR3a: " + DeclaredInB, y2014: "§2014:8.4.5.1 item 3a: " + DeclaredInB);

    /// <summary>§2023:8.4.6.2.1 GR3a's words, which §2002:8.4.5.1 GR3a and §2014:8.4.5.1 item 3a print the same.</summary>
    private const string DeclaredInB =
        "\"If the name is declared in source element B, the item in source element B is the referenced item\"";

    /// <summary>⛔ ISO §2023:13.7.3 SR4 FOR A DATA-NAME REFERENCE: the procedure division may reference a
    /// linkage item "if, and only if" it is a header operand, under one, a redefinition or renaming of one, or BASED
    /// (<see cref="LinkageBinder.UnreferenceableLinkageRecord"/> is the decision). The reference still resolves, so the
    /// statement binds without a cascade; the compile fails here, once per written reference. The condition-name and
    /// index-name legs (e) ask <see cref="ReportUnreferenceableLinkage"/> from their own resolutions.</summary>
    internal void ScreenLinkageReference(Core.DataReferenceContext dref, DataItem item)
    {
        if (data.Linkage.UnreferenceableLinkageRecord(item) is not { } record || !refs.ReportOnce(dref)) return;
        using var atReference = data.Edition.At(dref);
        ReportUnreferenceableLinkage(WrittenSource.Of(dref), record);
    }

    /// <summary>⛔ THE SAME RULE FOR AN IMPLICIT REFERENCE. A reference is explicit or implicit, and "Such an
    /// implicit reference occurs if and only if the data item contributes to the execution of the statement"
    /// (§1985:IV.4.4.1; §2002:8.4.4 the same sentence; §2023:8.4.5: "it contributes to, or is affected by, the execution of
    /// the statement"). The OCCURS DEPENDING ON object of a table on or beneath the operand contributes to every
    /// statement that identifies it, since it fixes the operand's length (§2023:13.18.38.4 GR8): so an operand whose
    /// extent is read from a LINKAGE item the header does not admit references that item within the procedure division,
    /// which §1985:X.5.1 GR4 / §2023:13.7.3 SR4 forbid, and without this screen the program would compile and read
    /// storage the caller never passed (the length taken as zero). The objects asked are the ones the operand's PLACE evaluates
    /// (<see cref="OdoDependence.ExtentObjects"/>), the reads the generated code makes; a reference already refused by
    /// <see cref="ScreenLinkageReference"/> is not refused twice. A table no statement references is not refused.</summary>
    internal void ScreenImplicitLinkageReferences(Core.DataReferenceContext dref, Place operand)
    {
        if (data.Linkage.HasUnreferenceableLinkage) ScreenImplicitLinkageObjects(dref, OdoDependence.ExtentObjects(operand));
    }

    /// <summary>The screen of <see cref="ScreenImplicitLinkageReferences"/> over the current occurrence counts a statement
    /// ranges a table by (<see cref="PlaceBuilder.CurrentOccurrenceCount"/>), beside its operand's place: the Format-2 table
    /// SORT, which sorts the table's current occurrences (§2023:14.9.40.4 GR20), and a table(ALL) argument, which stands for
    /// every current occurrence (§2023:15.3). The data-name-1 of each OCCURS DEPENDING count is the object read
    /// (a record the header does not admit is never read for it).</summary>
    internal void ScreenImplicitLinkageCounts(Core.DataReferenceContext dref, IEnumerable<AllCount> counts) =>
        ScreenImplicitLinkageObjects(dref, counts.OfType<AllCount.Odo>().Select(odo => odo.Depending));

    /// <summary>The screen of <see cref="ScreenImplicitLinkageReferences"/> over OCCURS DEPENDING ON objects a statement
    /// reads beside its operand's place: the SEARCH statement's, whose search ends at the table's current number of
    /// occurrences (<see cref="Bound.BoundSearch.DependItem"/>), and the counts of <see cref="ScreenImplicitLinkageCounts"/>.</summary>
    internal void ScreenImplicitLinkageObjects(Core.DataReferenceContext dref, IEnumerable<Place> objects)
    {
        using var atReference = data.Edition.At(dref);
        if (!data.Linkage.HasUnreferenceableLinkage) return;
        foreach (var depending in objects)
        {
            if (data.Linkage.UnreferenceableLinkageRecord(depending.Item) is not { } record || !refs.ReportOnce(dref)) continue;
            data.Edition.Error(DiagnosticCatalog.LinkageItemNotReferenceable,
                $"'{WrittenSource.Of(dref)}' implicitly references '{depending.Item.DisplayName}', its OCCURS DEPENDING ON "
                + $"object (which fixes its length or its number of occurrences), and '{depending.Item.DisplayName}' belongs to LINKAGE SECTION record '{record.DisplayName}': the "
                + $"procedure division may not reference it ({ImplicitLinkageRuleText(data.Edition.Edition)}). {HeaderAdvice(record, data.Edition.Edition)}");
            return;
        }
    }

    /// <summary>THE ONE CITATION of the rule an IMPLICIT reference to a linkage item is refused by: the edition's linkage-reference rule
    /// and the sentence that makes a contributing item referenced.</summary>
    internal static string ImplicitLinkageRuleText(EditionInfo edition) =>
        edition.Cite(
            "§1985:X.5.1 GR4; §1985:IV.4.4.1: an implicit reference \"occurs if and only if the data item "
                + "contributes to the execution of the statement\"",
            "ISO §2023:13.7.3 SR4; §2023:8.4.5: an implicit reference occurs when \"it contributes to, or is "
                + "affected by, the execution of the statement\"",
            y2002: "ISO §2002:13.6.2 SR4; §2002:8.4.4: an implicit reference \"occurs if and only if the data item "
                + "contributes to the execution of the statement\"",
            y2014: "ISO §2014:13.7.2 SR4; §2014:8.4.4: an implicit reference occurs when \"it contributes to, or is "
                + "affected by, the execution of the statement\"");

    /// <summary>The repair every refusal of a linkage reference names: put the record in the header (and from 2002 describe it BASED).</summary>
    internal static string HeaderAdvice(DataItem record, EditionInfo edition) =>
        $"Name '{record.DisplayName}' in the procedure division header" + edition.Choose(".", ", or describe it BASED.");

    /// <summary>Whether <see cref="ScreenLinkageReference"/> would refuse a reference to <paramref name="item"/>: a caller that QUEUES the screen
    /// (the subscript walk, which reports only once it commits to a position) asks this before it allocates the entry.</summary>
    internal bool IsUnreferenceableLinkage(DataItem item) => data.Linkage.UnreferenceableLinkageRecord(item) is not null;

    /// <summary>The ONE wording of COBOL2746, whichever kind of name (data-name, condition-name, index-name) the
    /// written reference is; it cites the rule of the edition compiled at (1985 has no BASED clause).</summary>
    internal void ReportUnreferenceableLinkage(string written, DataItem record) =>
        data.Edition.Error(DiagnosticCatalog.LinkageItemNotReferenceable,
            $"'{written}' belongs to LINKAGE SECTION record '{record.DisplayName}', which the procedure division may not "
            + (data.Edition.Edition.Choose(
                "reference (§1985:X.5.1 GR4): the record is not an operand of the USING phrase of the Procedure "
                    + "Division header, nor a redefinition or renaming of one. Name it in the header.",
                "reference (" + data.Edition.Edition.CiteRuleFrom2002("§2002:13.6.2 SR4", "§2023:13.7.3 SR4",
                        "§2014:13.7.2 SR4")
                    + "): the record is not an operand of the USING or RETURNING phrase of the procedure division header, "
                    + "not a redefinition or renaming of one, and not BASED. Name it in the header, or describe it BASED ("
                    + data.Edition.Edition.Cite("", "§2023:13.18.5", y2002: "§2002:13.16.5", y2014: "§2014:13.18.5") + ").")));

    /// <summary>⛔ THE ONE VERDICT OVER A WRITTEN DATA-NAME'S CANDIDATE SET (ISO §2023:8.4.2.2): the <see cref="DataItem"/>
    /// <paramref name="written"/> identifies, or null. The set is the symbol table's (<see cref="SymbolTable.IdentifyDataName"/>,
    /// the index-name's twin <see cref="ResolveIndexName"/>); this decides what its count means.
    /// <para>A QUALIFIED reference resolves only when exactly one declaration survives the qualifiers (CANDIDATE-SET matching, inner
    /// to outer, §2023:8.4.2.2.2 Format 1, the outermost qualifier optionally the owning FILE, SQ207M's <c>WRITE PRINT-REC IN
    /// PRINT-FILE</c>). ⛔ THE UNIQUENESS DEMANDED IS OF THE MATCH, NEVER OF A QUALIFIER NAME IN ISOLATION (kb/Work R31):
    /// §2023:8.4.2.2.1 — "Identical user-defined names may be specified in a source unit; however, uniqueness shall be established
    /// through qualification", so legal <c>Z IN X</c> (two Xs, exactly one holding a Z) resolves. Zero or several survivors is a
    /// resolution failure the caller reports (kb/Work R30).</para>
    /// <para>An UNQUALIFIED reference names the nearest declaring source element's items (§2023:8.4.6.2.1 GR3)), and a
    /// REPORT SECTION entry of the same spelling and element counts with them. Several is
    /// §2023:8.4.2.2.1's ambiguity (kb/Work R33): "Qualification of a user-defined name is required unless … 1) No other name has
    /// the identical spelling." Strict: null, and the caller's <see cref="ReportUnidentified"/> words it. <c>--permissive</c>: the
    /// traditional first-declared match through the ONE ambiguity verdict (<see cref="ReferenceUniqueness.UniqueOrReportAmbiguous{T}"/>), warned
    /// here once per committing resolution (R30 purity: a probe warns nothing).</para>
    /// <para>Used by every procedure-division reference (<see cref="ReferenceResolver"/>), the table(ALL) expansion (§2023:15.3) and
    /// the LENGTH OF and storage-claim operands, which read the OCCURS counts or the record before building any place.</para></summary>
    internal DataItem? DataItemNamed(WrittenQualifiedName written)
    {
        var candidates = data.Symbols.IdentifyDataName(written, report: !refs.Probing);
        if (written.QualifierWords.Count > 0 || candidates.Count <= 1) return candidates.Single;
        if (!data.Edition.Permissive) return null;
        var first = data.Uniqueness.UniqueOrReportAmbiguous(candidates, "", written.Name, out _, report: false);
        if (!refs.Probing)
            data.Edition.Warning(DiagnosticCatalog.UndefinedReference,
                $"'{written.Name}' is declared {candidates.Count} times and referenced without qualification — "
                + data.Edition.Edition.CiteRule("§1985:IV.4.3.8.1", "§2023:8.4.2.2.1", y2002: "§2002:8.4.1.1", y2014: "§2014:8.4.1.1")
                + " requires qualification when spellings collide; --permissive resolves to "
                + "the first declaration");
        return first;
    }

    /// <summary>⛔ THE LOOKUP OF A WRITTEN NAME THAT NAMES A TABLE, REPORTED: <see cref="DataItemNamed"/>, then
    /// the one §2023:8.4.2.2 report when no item is identified (<see cref="ReportUnidentified"/>) and the §2023:13.7.3 SR4 screen
    /// when one is (<see cref="ScreenLinkageReference"/>) — what <see cref="Identify"/> asks for every identifier, for the
    /// two references that name a TABLE and not a place (the SEARCH / SORT table operand and the table(ALL) intrinsic
    /// argument), which read their own subscripts. Resolving without this screen would let `SEARCH L-TABLE`
    /// and `FUNCTION SUM (L-TABLE (ALL))` over a LINKAGE table the procedure division may not reference compile clean
    /// while `MOVE L-TABLE (1) TO X` draws COBOL2746. <paramref name="written"/> is <paramref name="dref"/>'s name as the caller
    /// read it. Null having reported.</summary>
    internal DataItem? FindReportedItem(Core.DataReferenceContext dref, WrittenQualifiedName written)
    {
        if (DataItemNamed(written) is not { } item)
        {
            ReportUnidentified(dref, written);
            return null;
        }
        if (refs.Site is not null) data.State.ResolvedOperands.RecordItem(dref, item);   // as ReferenceResolver.Identify records it
        ScreenLinkageReference(dref, item);
        return item;
    }

    /// <summary>⛔ THE DECLARATION AN UNQUALIFIED DATA-NAME NAMES, IN THE REFERENCE'S OWN SCOPE —
    /// for the verbs whose operand is a <i>data-name</i> and whose rule is a predicate over the DECLARATION
    /// rather than over a storage place (SET ADDRESS OF / ALLOCATE's §2023:14.9.39.3 SR18 and §2023:14.9.3.3 SR1 based-item
    /// screen). It is <see cref="DataItemNamed"/> plus this resolver's own §2023:8.4.2.1 report, so such a verb
    /// inherits EVERY scoping rule the resolver knows — now and later — instead of restating one.
    /// <para>⛔ THE BYPASS THIS REPLACED ANSWERED A SCOPED QUESTION FROM THE FLAT MAP. <c>PtrResolveBased</c> read
    /// <c>ctx.Data.ByName</c> directly, which has no notion of a reference's scope, and the based-item verdict
    /// went wrong in BOTH directions inside a method: a legal method-local <c>01 MB BASED</c> was refused as
    /// not-BASED (the method's own declaration was invisible), and a method-local NON-based item that legally
    /// shadows an object-level BASED one was ACCEPTED for rebasing (the object declaration was visible when it
    /// must not be). §2023:11.7.4 GR5 is the rule: "If a given user-defined word is defined in the data division of this method
    /// definition and in the data division of the containing object definition, the use of that word in this method refers to the
    /// declaration in this method. The declaration in the containing object definition is inaccessible to this method" — which
    /// the symbol table's lookup (<see cref="SymbolTable.IdentifyDataName"/>) implements.</para>
    /// <para><paramref name="dref"/> is one word (the caller's own data-name screen). Returns null having REPORTED (COBOL1639) when
    /// no declaration in scope carries the name or when several do — §2023:8.4.2.2.1's ambiguity is the ordinary qualification
    /// question and gets the ordinary diagnostic, never the silent first-wins the bypass took. A caller distinguishes "reported"
    /// from "resolved to the wrong kind of item" with <see cref="WasDiagnosed"/>.</para></summary>
    internal DataItem? DeclarationOf(Core.DataReferenceContext dref)
    {
        var written = WrittenQualifiedName.Of(dref);
        if (written is { } named && DataItemNamed(named) is { } item) return item;
        // A special register names no data item: it is unidentified as written (its word is a qualifier, or none).
        if (!refs.Probing) ReportUnidentified(dref, written);
        return null;
    }

    /// <summary>⛔ THE ONE RESOLUTION OF A WRITTEN INDEX-NAME REFERENCE — <c>index-name-1 [OF|IN qualifier] …</c>
    /// (ISO §2023:8.4.2.2.2 Format 3) — for EVERY position that admits one: a subscript (the position walk) and the
    /// identifier positions of SET, PERFORM / SEARCH VARYING and the relation condition (through
    /// <c>ExpressionBinder.IndexFieldOf</c>). A lookup of the bare spelling in a
    /// <c>name → cell</c> map would call a qualified reference "not defined" and read a duplicated one silently from the
    /// cell the two tables shared.
    /// <para>The candidate set is the symbol table's (<see cref="SymbolTable.IdentifyIndexName"/>);
    /// <paramref name="writtenAt"/> is the written node each report about this reference is keyed and positioned by (the
    /// <c>dataReference</c>, or the subscript's name token); the count is §2023:8.4.2.2.3 SR1's
    /// ("For each non unique user-defined name that is explicitly referenced, uniqueness shall be established
    /// through a sequence of qualifiers that precludes any ambiguity of reference"), judged by the ONE verdict
    /// <see cref="ReferenceUniqueness.UniqueOrReportAmbiguous{T}"/> — the data-name's own diagnostic (COBOL1639) and
    /// its <c>--permissive</c> disposition. A spelling that IS an index-name but whose qualifiers name no table
    /// declaring it is the same diagnostic's "not defined" arm, citing SR6.</para></summary>
    internal IndexRef ResolveIndexName(WrittenQualifiedName reference, object writtenAt)
    {
        if (data.Symbols.IdentifyIndexName(reference, report: !refs.Probing) is not { } cands)
            return new IndexRef(IndexRefOutcome.NotAnIndexName, null);
        // A written reference that names an index-name of a table in this scope, recorded for the post-bind reader
        // (FLAG-02 e asks whether a SET receiver is an index-name).
        if (cands.Count > 0 && refs.Site is not null && writtenAt is Core.DataReferenceContext indexRef)
            data.State.ResolvedOperands.RecordIndexName(indexRef);
        string name = reference.Name;
        var qualifiers = reference.QualifierWords;
        // Every report about this written reference — the edition gate, the SR6 "not defined", the SR1 ambiguity, the
        // §2023:13.7.3 SR4e linkage refusal — stands AT the written index-name, not at the SET / SEARCH /
        // PERFORM / relation statement whose operand it is: the statement can carry several references, and the user
        // edits this one (the data-name's COBOL1639 already stands at its reference).
        using var at = data.Edition.At(WrittenStart(writtenAt));
        // ISO/IEC 1989:2002 Annex F.2 item 108: "Index-names may be qualified in the same manner as data and
        // condition-names" — a COBOL-2002 relaxation (qualified-index-name-2002). Once per written
        // reference, never from a probe (R30).
        if (qualifiers.Count > 0 && refs.ReportOnce(writtenAt, ReferenceReportRule.QualifiedIndexGate))
            ConstructRegistry.Check(data.Edition.Edition, data.Edition.Sink, Constructs.QualifiedIndexName2002,
                $"the qualified index-name '{ReferenceUniqueness.WrittenQualified(name, qualifiers)}'");
        if (cands.Single is { } one)
        {
            ScreenLinkageIndex(one, name, qualifiers, writtenAt);
            return new IndexRef(IndexRefOutcome.Resolved, one);
        }
        // R30 purity: a probe never diagnoses, and of the several asks one written reference gets
        // (SET classifies its operand, then binds it) only the first committing one reports. The OUTCOME is the
        // same at every ask — only the report is once (a second ask that answered Failed
        // handed the backend the inert "1" as a SET receiver, CS0131).
        bool report = refs.ReportOnce(writtenAt, ReferenceReportRule.IndexName);
        string written = ReferenceUniqueness.WrittenQualified(name, qualifiers);
        if (cands.Count == 0)
        {
            if (report)
                data.Edition.Error(DiagnosticCatalog.UndefinedReference, $"'{written}' is not defined — '{name}' is "
                    + "an index-name, but no table that declares it is named by the written qualifiers ("
                    + data.Edition.Edition.CiteRuleByChain("§2023:8.4.2.2.3 SR6", y2002: "§2002:8.4.1.1.1 Format 3", y2014: "§2014:8.4.1.1.2 SR6") + ")");
            return new IndexRef(IndexRefOutcome.Failed, null);
        }
        if (data.Uniqueness.UniqueOrReportAmbiguous(cands, "the index-name reference", written, out _, report) is not { } first)
            return new IndexRef(IndexRefOutcome.Failed, null);
        // --permissive: warned, and resolved to the first declaration, which is then screened like a unique one —
        // ambiguity is a fault of the WRITTEN reference and does not excuse the table it resolves to (§2023:13.7.3 SR4e):
        // an index of a linkage record outside the USING phrase is refused as it would be for a unique reference).
        ScreenLinkageIndex(first, name, qualifiers, writtenAt);
        return new IndexRef(IndexRefOutcome.Resolved, first);
    }

    /// <summary>The first token of a written index-name reference — the key <see cref="ResolveIndexName"/> is asked
    /// with: the reference's <see cref="Core.DataReferenceContext"/> or its name <see cref="IToken"/>.</summary>
    private static IToken WrittenStart(object writtenAt) => writtenAt switch
    {
        ParserRuleContext c => c.Start,
        IToken t => t,
        _ => throw new ArgumentException(
            $"a written index-name reference is a parse context or a token, not {writtenAt.GetType().Name}", nameof(writtenAt)),
    };

    /// <summary>§2023:13.7.3 SR4e: an index-name of a linkage table is referenceable exactly when the table is — the
    /// decision <see cref="ScreenLinkageReference"/> asks of a data-name, asked once per written reference (a probe
    /// never reports, R30).</summary>
    private void ScreenLinkageIndex(IndexDeclaration decl, string name, IReadOnlyList<string> qualifiers, object writtenAt)
    {
        if (data.Linkage.UnreferenceableLinkageRecord(decl.Table) is not { } record
            || !refs.ReportOnce(writtenAt, ReferenceReportRule.LinkageLeg)) return;
        using var atName = data.Edition.At(WrittenStart(writtenAt));
        ReportUnreferenceableLinkage(ReferenceUniqueness.WrittenQualified(name, qualifiers), record);
    }

    /// <summary>§2023:13.7.3 SR4 (§1985:X.5.1 GR4) for function-pointer-name-1 of a function-identifier (§2023:8.4.3.2.3 SR4),
    /// written as a word, not a <c>dataReference</c>: the pointer is a data item, referenceable exactly when its record is —
    /// the decision <see cref="ScreenLinkageReference"/> asks of a data-name, asked once per written reference (a probe never
    /// reports, R30).</summary>
    internal void ScreenLinkageFunctionPointer(IToken written, DataItem pointer)
    {
        if (data.Linkage.UnreferenceableLinkageRecord(pointer) is not { } record
            || !refs.ReportOnce(written, ReferenceReportRule.LinkageLeg)) return;
        using var atName = data.Edition.At(written);
        ReportUnreferenceableLinkage(written.Text, record);
    }
}
