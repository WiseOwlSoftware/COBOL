// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.ScreenSection;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The name classes of §1985:X.1.3.8.2 GR1's set as the rows of <see cref="NameSet"/> read them, a set of
/// them being a question's classes. Each member is named after the <see cref="DeclarationKind"/> its declarations are answered as.</summary>
[Flags]
internal enum NameSetClass
{
    /// <summary>No class.</summary>
    None = 0,
    /// <summary>An ordinary data description entry's data-name (a record-name among them).</summary>
    DataItem = 1 << 0,
    /// <summary>The data-name of a report group description entry, a SUM entry's included.</summary>
    ReportEntry = 1 << 1,
    /// <summary>A sum counter, held off the data-names in the table's own counters.</summary>
    ReportSumCounter = 1 << 2,
    /// <summary>A level-88 condition-name.</summary>
    ConditionName = 1 << 3,
    /// <summary>A constant-name.</summary>
    ConstantName = 1 << 4,
    /// <summary>An index-name.</summary>
    IndexName = 1 << 5,
    /// <summary>A file-name.</summary>
    FileName = 1 << 6,
    /// <summary>A report-name.</summary>
    ReportName = 1 << 7,
    /// <summary>A cd-name (this element's own only).</summary>
    CdName = 1 << 8,
    /// <summary>A named CAPACITY register.</summary>
    CapacityRegister = 1 << 9,
    /// <summary>A record-key-name.</summary>
    RecordKeyName = 1 << 10,
    /// <summary>A type-name.</summary>
    TypeName = 1 << 11,
    /// <summary>A paragraph-name or section-name (this element's own only).</summary>
    ProcedureName = 1 << 12,
    /// <summary>The source element's own name: its program-name, user-function-name or method-name (this element's own only).</summary>
    ElementName = 1 << 13,
    /// <summary>A screen-name.</summary>
    ScreenName = 1 << 14,
    /// <summary>Every class.</summary>
    All = (1 << 15) - 1,
}

/// <summary>⛔ THE NAME SET OF ONE SOURCE ELEMENT: §1985:X.1.3.8.2 GR1's set of names across every class, as ONE ordered list of rows
/// (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10) step 13). Each row is a
/// <see cref="NameSetClass"/> flag and the arm that answers, from that class's table, the declarations of a spelling it holds, in
/// both views (as declared, and as a reference in a scope can name it); <see cref="NearestInNameSet"/> walks the rows in their order,
/// so the arm order and the tie rule are written once. The element's table composes it (<see cref="SymbolTable.NameSet"/>), and a
/// new name class is one table, one token and one row.</summary>
internal sealed class NameSet(SymbolTable table, ForestSlice forest, ReportScope reports, ScreenScope screens, InheritedGlobals inherited)
{
    /// <summary>The classes of the name set a reference can be refused as naming when it names no data item, the ones
    /// <see cref="Declarations.OtherThanData"/> asks <see cref="NearestInNameSet"/> for in a reference's scope. The
    /// other classes are answered by the data-name lookup itself (a data item, a report entry, a sum counter) or by their own one
    /// lookup (a CAPACITY register, <c>ReferenceResolver.CapacityRegisterFor</c>).</summary>
    internal const NameSetClass ReferenceableOtherThanData = NameSetClass.ConstantName | NameSetClass.IndexName
        | NameSetClass.FileName | NameSetClass.ReportName | NameSetClass.CdName | NameSetClass.ConditionName | NameSetClass.RecordKeyName
        | NameSetClass.TypeName | NameSetClass.ProcedureName | NameSetClass.ElementName;

    /// <summary>One row's arm: it offers each declaration of <paramref name="key"/> its class holds that the written
    /// <paramref name="qualifiers"/> reach, in the view <paramref name="referencedIn"/> names (null: as declared), to
    /// <paramref name="nearest"/> by <see cref="Offer"/>.</summary>
    private delegate void Arm(NameSet set, string name, CobolName key, IReadOnlyList<string> qualifiers, Scope? referencedIn,
        ref DeclarationFact? nearest);

    /// <summary>One class of the set and the arm that answers it.</summary>
    private readonly record struct Row(NameSetClass Class, Arm Answer);

    /// <summary>⛔ THE ONE ENUMERATION OF THE CLASSES, IN THE ARM ORDER (at a tie the first row keeps the
    /// answer): data item, report entry, sum counter, constant-name, index-name, file-name, report-name, cd-name, condition-name,
    /// CAPACITY register, record-key-name (which one file-name may qualify), type-name, procedure-name (which one section-name may qualify), the element's own
    /// name, screen-name. A class that takes no qualifier (a file-name, report-name, constant-name, cd-name, type-name, the element's own name, sum counter or CAPACITY
    /// register held by spelling) is in the set only for an unqualified reference: qualification is applied first, and a qualified
    /// reference does not identify it. A type declaration's condition-name identifies nothing alone (§2023:13.18.58.4 GR1), so it is
    /// not in the set.</summary>
    private static readonly Row[] Rows =
    [
        new(NameSetClass.DataItem, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (s.Table.DataNames.ElementItems(key) is { } items)
                foreach (var item in items)
                    if (s.Table.QualifierChains.QualifierChainMatches(item, qualifiers))
                        Offer(ref nearest, new(DeclarationKind.DataItem, Depth: s.Forest.DeclaringDepth(item), Line: item.ReferenceSite.DeclaredAt.Line));
        }),
        new(NameSetClass.ReportEntry, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (s.Reports.Visible.Count != 0 && s.Table.Reports.NearestEntryDeclaration(name, qualifiers) is var (sumCounter, entryDepth))
                Offer(ref nearest, new(sumCounter ? DeclarationKind.ReportSumCounter : DeclarationKind.ReportEntry, Depth: entryDepth));
        }),
        new(NameSetClass.ReportSumCounter, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (qualifiers.Count == 0 && s.Table.Reports.SumCountersOf(key) is { } counters)
                foreach (var (counterReport, _) in counters)
                    Offer(ref nearest, new(DeclarationKind.ReportSumCounter, Depth: s.Reports.Depth(counterReport)));
        }),
        new(NameSetClass.ConstantName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (qualifiers.Count != 0) return;
            if (referencedIn is null)
            {
                if (s.Table.Constants.DeclaredConstantDepth(key) is { } depth)
                    Offer(ref nearest, new(DeclarationKind.ConstantName, DeclarationRefused: depth == 0 && s.Table.Constants.IsRefusedConstantName(name), Depth: depth));
            }
            else if (s.Table.Constants.IsConstantName(name))
                Offer(ref nearest, new(DeclarationKind.ConstantName, DeclarationRefused: s.Table.Constants.IsRefusedConstantName(name),
                    Depth: s.Table.Constants.InheritedConstantDepthOf(name)));
        }),
        new(NameSetClass.IndexName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (referencedIn is { } scope)
            {
                // The index-name lookup itself (§2023:8.4.2.2.2 Format 3), which has weighed a nearer declaration of every other class.
                // One that the written qualifiers reach NONE of is still the declaration a refusal words ("declared, but not under the
                // given qualifiers"), but the reference does not name it: it ranks behind every other class (int.MaxValue), so a
                // qualified `RELF OF X` that only a container's GLOBAL level-88 satisfies is not hidden by an own `INDEXED BY RELF`
                // (§2023:8.4.6.2.1 GR1: qualification is applied over the whole set before GR3 ranks it).
                if (s.Table.Indexes.IndexCandidates(key, qualifiers, scope) is { } named)
                    Offer(ref nearest, new(DeclarationKind.IndexName,
                        Depth: named.Count > 0 ? named.NearestDepth(i => s.Forest.DeclaringDepth(i.Table)) : int.MaxValue,
                        Line: IndexLine(named)));
            }
            else if (s.Table.Indexes.Declares(key)
                && s.Table.Indexes.ElementCandidates(key, d => s.Table.QualifierChains.IndexQualifierChainMatches(d, qualifiers), out int indexDepth)
                    is { Count: > 0 } indexes)
                Offer(ref nearest, new(DeclarationKind.IndexName, Depth: indexDepth, Line: IndexLine(indexes)));
        }),
        // A file-name: this element's own SELECT, else a containing element's GLOBAL file (§2023:13.18.27.4 GR1), as declared hidden
        // or not (the qualifier reach), as named only when no nearer declaration hides it.
        new(NameSetClass.FileName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (qualifiers.Count == 0 && s.Table.Files.FileNamed(key, referencedIn is null ? NameReach.Qualifier : NameReach.Visible) is { } file)
                Offer(ref nearest, new(DeclarationKind.FileName, Depth: s.Inherited.FileDepth(file), Line: file.EntryAt.Line));
        }),
        // A report-name: this element's own RD, or a containing element's GLOBAL one, as named only when no nearer declaration hides it
        // (§1985:X.1.3.8.2 GR3a).
        new(NameSetClass.ReportName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (qualifiers.Count == 0
                && s.Table.Reports.ReportNamed(key, referencedIn is null ? NameReach.Qualifier : NameReach.Visible) is { } report)
                Offer(ref nearest, new(DeclarationKind.ReportName, Depth: s.Reports.Depth(report), Line: report.At.Line));
        }),
        new(NameSetClass.CdName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (qualifiers.Count == 0 && s.Table.Communication.Declares(key))
                Offer(ref nearest, new(DeclarationKind.CdName));   // a cd-name is this element's own (§1985:X.1.3.8), never inherited
        }),
        new(NameSetClass.ConditionName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (referencedIn is { } scope)
            {
                // The condition-name lookup itself, the method tier first (§2023:11.7.4 GR5); a data-name it leaves standing is the
                // caller's, which never asks this class beside one (Declarations.OtherThanData).
                if (s.Table.ConditionNames.TryResolveCondition(key, scope, out var resolved))
                    foreach (var c in resolved)
                        Offer(ref nearest, new(DeclarationKind.ConditionName, Depth: s.Forest.DeclaringDepth(c.Parent), Line: c.DeclaredAt.Line));
            }
            else if (s.Table.ConditionNames.ElementConditions(key) is { } conditions)
                foreach (var c in conditions)
                    if (!DataForests.IsTypeDeclarationCondition(c) && s.Table.QualifierChains.ConditionQualifierChainMatches(c, qualifiers))
                        Offer(ref nearest, new(DeclarationKind.ConditionName, Depth: s.Forest.DeclaringDepth(c.Parent), Line: c.DeclaredAt.Line));
        }),
        new(NameSetClass.CapacityRegister, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (qualifiers.Count == 0 && s.Table.CapacityRegisters.NearestCapacityRegisterTable(name) is { } register)
                Offer(ref nearest, new(DeclarationKind.CapacityRegister, Depth: register.Depth, Line: register.Line));
        }),
        // A record-key-name: this element's own file control entries', and every containing element's GLOBAL files' (§2023:8.4.6.2.4), in
        // both views, each at its file's depth (SymbolTable.IdentifyRecordKeyName is its lookup).
        new(NameSetClass.RecordKeyName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            foreach (var file in s.Table.Files.FilesInNameSet)
                if (FileNames.DeclaresRecordKeyName(file, key, qualifiers))
                    Offer(ref nearest, new(DeclarationKind.RecordKeyName, Depth: s.Inherited.FileDepth(file), Line: file.EntryAt.Line));
        }),
        // A type-name: this element's own TYPEDEF entry, else the nearest container's GLOBAL one (§2023:13.18.58.4 GR3), as named only
        // when no nearer declaration hides it (TypeNames.TypeDeclarationNamed).
        new(NameSetClass.TypeName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (qualifiers.Count == 0
                && (referencedIn is { } scope ? s.Table.Types.TypeDeclarationNamed(key, scope) : s.Table.Types.DeclaredOrInherited(key)) is { } type)
                Offer(ref nearest, new(DeclarationKind.TypeName, Depth: s.Forest.DeclaringDepth(type), Line: type.ReferenceSite.DeclaredAt.Line));
        }),
        // A paragraph-name or section-name "may be referenced only by statements in the source element in which" it is declared
        // (§2023:8.4.6.1), so it is never inherited; there it is what the word names, "even when it is a different type of user-defined
        // word". In a method's scope, the method's own.
        new(NameSetClass.ProcedureName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            var headers = referencedIn is { Method: { } method } ? s.Table.MethodTiers.Find(method)?.ProcedureHeaders : s.Table.Procedures.Headers;
            if (headers?.LineOf(key, qualifiers) is { } line) Offer(ref nearest, new(DeclarationKind.ProcedureName, Line: line));
        }),
        // The element's own name, declared in its PROGRAM-ID, FUNCTION-ID or METHOD-ID paragraph (§2023:8.4.6.3, §2023:8.4.6.5, §2023:8.4.6.7).
        new(NameSetClass.ElementName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (qualifiers.Count != 0) return;
            var own = referencedIn is { Method: { } method } ? s.Table.MethodTiers.Find(method)?.ElementName : s.Table.Prototypes.OwnUnitName;
            if (own is var (word, line) && word == key) Offer(ref nearest, new(DeclarationKind.ElementName, Line: line));
        }),
        // A screen-name: this element's own, else the nearest container's GLOBAL record's (§2023:8.4.6.2.2).
        new(NameSetClass.ScreenName, static (s, name, key, qualifiers, referencedIn, ref nearest) =>
        {
            if (ScreenNames.NearestDepth(s.Screens, name, qualifiers) is { } depth) Offer(ref nearest, new(DeclarationKind.ScreenEntry, Depth: depth));
        }),
    ];

    private SymbolTable Table => table;
    private ForestSlice Forest => forest;
    private ReportScope Reports => reports;
    private ScreenScope Screens => screens;
    private InheritedGlobals Inherited => inherited;

    /// <summary>⛔ THE ONE RESOLVER OF §1985:X.1.3.8.2 ACROSS NAME CLASSES (§2023:8.4.6.2.1 is its successor). GR1:
    /// "The set of names to be used for determination of a referenced object consists of all names which are defined in program B
    /// and all global names which are defined in program A and in any programs which directly or indirectly contain program A. Using
    /// this set of names, the normal rules for qualification and any other rules for uniqueness of reference are applied until one or
    /// more objects is identified." GR3a: "If the name is declared in program B, the object in program B is the referenced object",
    /// whatever class it is declared as (§1985:X.1.3.8: a reference "even when it is a different type of user-defined word, is to the
    /// object which that program describes"). So the question every lookup asks of its own nearest tier, "is the spelling declared
    /// NEARER, in another class?", is ONE question over the whole set: the nearest declaration of <paramref name="name"/> of the
    /// <paramref name="classes"/> asked, that the written <paramref name="qualifiers"/> reach, as a fact (its kind, its depth, its
    /// entry's line, and for a constant whether its entry was refused), or null when the set holds none.
    /// <para>⛔ ONE ENUMERATION, TWO VIEWS OF IT. With <paramref name="referencedIn"/> null the answer ranks every
    /// declaration of the set AS DECLARED: a declaration that its own nearer declaration hides is still in the set at its own depth
    /// (whatever hides it is nearer still, so no "nearer than" answer changes). Every narrowing asks it so — the data-name and
    /// condition-name tiers (<c>SymbolTable.NearestDeclaringData</c>, <c>SymbolTable.NearestDeclaringConditions</c>), the inherited names
    /// a nearer declaration hides (<see cref="SymbolTable.NearerNameHides"/>), and the refusals that say what hides a name
    /// (<see cref="Declarations.ConditionNameHiddenByNearerNonDataName"/>, <see cref="Declarations.ReportNameHiddenBy"/>). With a
    /// scope, it ranks only what a reference written in that scope can still NAME, each class read through its own lookup there (the
    /// method tier of an index-name and a condition-name, §2023:11.7.4 GR5; a hidden GLOBAL file or report is no answer; an index-name
    /// its qualifiers reach none of ranks behind every other class): <see cref="Declarations.OtherThanData"/>'s question, asked of
    /// <see cref="ReferenceableOtherThanData"/> only. Each class is ONE row holding both views, so a class added here is ranked against
    /// every other class in both at once, and no class pair is remembered by hand. In the declared view the element's own words count
    /// from before their entries bind (<see cref="DeclaredWords"/>), so the answer is the same while the divisions bind and after; an
    /// unqualified question only, since what qualifies an entry is known when it binds. At a tie the first row keeps the answer (at one
    /// depth one element declares both, a §2023:8.3.2.2 conflict reported at the declaration).</para></summary>
    internal DeclarationFact? NearestInNameSet(string name, IReadOnlyList<string> qualifiers, NameSetClass classes, Scope? referencedIn)
    {
        if (referencedIn is not null && (classes & ~ReferenceableOtherThanData) != 0)
            throw new ArgumentException($"the name set's referenceable view has no arm for {classes & ~ReferenceableOtherThanData}", nameof(classes));
        DeclarationFact? nearest = null;
        var key = NameKeys.Key(name);
        foreach (var row in Rows)
            if ((classes & row.Class) != 0) row.Answer(this, name, key, qualifiers, referencedIn, ref nearest);
        if (referencedIn is null && qualifiers.Count == 0 && Table.Words.DeclarationOf(key, classes) is { } written) Offer(ref nearest, written);
        return nearest;
    }

    /// <summary>Is <paramref name="name"/> declared, in one of <paramref name="classes"/> and reached by the written
    /// <paramref name="qualifiers"/>, in a source element NEARER than <paramref name="depth"/> (<see cref="NearestInNameSet"/>)? A tie
    /// is not nearer: at one depth one element declares both, a conflict of its own (§2023:8.3.2.2). Free at depth 0, where nothing
    /// is nearer.</summary>
    internal bool DeclaredNearerInNameSet(string name, IReadOnlyList<string> qualifiers, int depth, NameSetClass classes) =>
        depth > 0 && NearestInNameSet(name, qualifiers, classes, referencedIn: null) is { } nearer && nearer.Depth < depth;

    /// <summary>The one tie rule: a candidate replaces the answer only when it is strictly nearer.</summary>
    private static void Offer(ref DeclarationFact? nearest, DeclarationFact candidate)
    {
        if (nearest is not { } best || candidate.Depth < best.Depth) nearest = candidate;
    }

    private static int IndexLine(NameCandidates<IndexDeclaration> indexes) =>
        indexes.Single is { } index ? index.Table.ReferenceSite.DeclaredAt.Line : 0;
}
