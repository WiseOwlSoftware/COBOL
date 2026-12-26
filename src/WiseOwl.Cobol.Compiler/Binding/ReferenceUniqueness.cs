// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE ONE VERDICT on whether a written reference is unique (ISO §2023:8.4.2.1): of the items the symbol table finds for it, one is the answer,
/// and more than one is an ambiguous reference reported here, whatever kind of name it is and wherever it is written.
/// </summary>
internal sealed class ReferenceUniqueness(DataBinder data)
{
    private readonly DataBinder _d = data;
    private readonly EditionContext Edition = data.Edition;

    /// <summary>⛔ THE ONE ISO §2023:8.4.2.2.3 SR1 AMBIGUITY VERDICT (every name class). Exactly
    /// one survivor is the declaration. Several is SR1's failure — "For each non unique user-defined name that is explicitly
    /// referenced, uniqueness shall be established through a sequence of qualifiers that precludes any ambiguity
    /// of reference" — reported HERE, at the caller's cursor, under the procedure division's own descriptor
    /// (COBOL1639) and with its disposition: an error, or under <c>--permissive</c> a warning and the
    /// first-declared survivor (as <c>NameResolution.DataItemNamed</c> does, kb/Work R33). None returns null WITHOUT a
    /// report: an operand that names nothing breaks the CLAUSE's own rule, which the caller states
    /// (<paramref name="ambiguityReported"/> says which of the two a null is).
    /// <para>⛔ A NAME CLASS SUPPLIES WORDS, NEVER ITS OWN VERDICT. The report-group funnel
    /// (<c>ReportGroupResolution.Resolve</c>) and the sum-counter resolution (<c>CounterResolver.SumCounterFamilyFor</c>) do not count
    /// their candidates and word the ambiguity themselves, which would give an error at every option setting, a citation of their own, and a
    /// <c>--permissive</c> reference two WORKING-STORAGE items share resolving while one a report group shared stays refused. Each
    /// builds its candidate set and hands it here with an <paramref name="wording"/> (its descriptor, its noun, the homonyms it names
    /// and the qualifier that resolves them); the count, the edition's rule and the disposition are this method's alone, and
    /// <c>QualifiedNameClassDriftTests</c> holds every site the register names to calling it.</para>
    /// <para>⛔ THE VERDICT DOES NOT DEPEND ON WHETHER IT IS REPORTED. <paramref name="report"/> false asks the same
    /// question silently — a probe (R30 purity), or a written reference whose report another binder
    /// already made (SET classifies its operand, then binds it) — and returns exactly what the reporting ask
    /// returns. Otherwise the index-name resolver would answer a
    /// SECOND ask of an ambiguous <c>--permissive</c> reference "failed" instead of the first-declared index, so the
    /// backend would receive an inert occurrence number as an assignment target (CS0131).</para></summary>
    internal T? UniqueOrReportAmbiguous<T>(NameCandidates<T> candidates, string clauseFace, string written,
                                           out bool ambiguityReported, bool report = true, AmbiguityWording? wording = null)
        where T : class
    {
        ambiguityReported = false;
        if (candidates.Count <= 1) return candidates.Single;
        ambiguityReported = true;
        T? verdict = Edition.Permissive ? candidates.FirstDeclaredForPermissive : null;
        if (!report) return verdict;
        // One verdict for every name class §2023:8.4.2.2.3 SR1 covers: only the words differ.
        string what = wording?.What
            ?? (typeof(T) == typeof(IndexDeclaration) ? "an index-name"
                : typeof(T) == typeof(KeyNameReading) ? "a record key or data item" : "a data item");
        string homonyms = wording?.Homonyms ?? $"{candidates.Count} declarations match the written reference";
        // The rule is the edition's own: COBOL-85 prints "uniqueness must then be established through qualification
        // for each user-defined name explicitly referenced" (§1985:IV.4.3.8.1 SR3), and §2023:8.4.2.2.3 SR1 is the later text.
        string rule = Edition.Edition.Cite(
            "§1985:IV.4.3.8.1 SR3: \"uniqueness must then be established through qualification for each user-defined "
                + "name explicitly referenced\"",
            "ISO " + Edition.Edition.CiteFrom2002("§2002:8.4.1.1.2 SR1", "§2023:8.4.2.2.3 SR1", y2014: "§2014:8.4.1.1.2 SR1") + ": \"For each non unique user-defined name that is explicitly referenced, uniqueness "
                + "shall be established through a sequence of qualifiers that precludes any ambiguity of reference\"",
            y2002: "ISO §2002:8.4.1.1.2 SR1: \"For each nonunique user-defined name that is explicitly referenced, uniqueness "
                + "shall be established through a sequence of qualifiers that precludes any ambiguity of reference\"",
            y2014: "ISO §2014:8.4.1.1.2 SR1: \"For each nonunique user-defined name that is explicitly referenced, uniqueness "
                + "shall be established through a sequence of qualifiers that precludes any ambiguity of reference\"");
        string msg = $"{clauseFace} '{written}'".TrimStart() + $" does not uniquely identify {what} — {homonyms} ({rule})"
            + (wording is { Remedy: var remedy } ? "; " + remedy : "");
        var code = wording?.Code ?? DiagnosticCatalog.UndefinedReference;
        if (verdict is null)
            Edition.Error(code, msg);
        else
            Edition.Warning(code, msg + "; --permissive resolves to the first declaration");
        return verdict;
    }

    /// <summary>The written form of a qualified data-name, for a diagnostic: <c>K OF G OF R</c>.</summary>
    internal static string WrittenQualified(string name, IReadOnlyList<string> quals) =>
        quals.Count == 0 ? name : name + " OF " + string.Join(" OF ", quals);

    /// <summary>⛔ THE OTHER HALF OF THE §2023:8.4.2.2.1 UNIQUENESS COUNT OF A CONDITION-NAME REFERENCE: does
    /// the written reference ALSO name a switch-status condition-name (§2023:12.3.7.4 GR2) declared in the SAME source element
    /// as the level-88 <paramref name="matches"/> it reaches? A switch's condition-name and a level-88 are the same type
    /// of user-defined word (§2023:8.3.2.2.4), so declaring both is legal, but two items of one element sharing a spelling
    /// are non-unique: "Qualification of a user-defined name is required unless … No other name has the identical
    /// spelling" (§2023:8.4.2.2.1 1). The switch condition-name has no hierarchy and takes no qualifier (§2023:8.8.4.6.2), so only
    /// a reference with NO suffix at all — no qualifier, subscript or reference modifier — can mean it, and such a
    /// reference counts it as one more candidate beside the level-88s (§2023:8.4.2.2.3 SR1).
    /// <para>"Same source element" is a TIER comparison (§2023:8.4.6.2.1 GR3): <see cref="ForestSlice.DeclaringDepth"/> places the 88
    /// (this element's own, or a container's GLOBAL one n levels out) and
    /// <see cref="ConfigurationNames.SwitchConditionDepth"/> places the switch, so a container's switch beside a
    /// container's GLOBAL 88 is the same pair, and an 88 NEARER than the switch is the item the reference names
    /// (§2023:8.4.6.1 "to the item which that source element describes"). The switch is never the nearer
    /// one: only the outermost program of a unit declares a configuration section (COBOL1643, §2023:12.3.3 SR1) and every
    /// other element reads it from there. Pure: it reports nothing.</para></summary>
    internal bool SwitchConditionCompetes(Core.DataReferenceContext dref, IReadOnlyList<Condition88> matches) =>
        matches.Count != 0 && dref.dataReferenceSuffix().Length == 0
        && dref.cobolWord()?.GetText() is { } name
        && _d.Symbols.Configuration.SwitchConditionDepth(name) == _d.Forests.State.Forest.DeclaringDepth(matches[0].Parent);   // matches is one tier (NearestDeclaring)

    /// <summary>⛔ THE ONE REFUSAL OF A SWITCH CONDITION-NAME REFERENCE A DATA ITEM RIVALS, AT COBOL-85: condition-names,
    /// data-names and record-names are one disjoint set (§1985:IV.4.2.2.1.1) and a switch's status name takes no qualifier, so a reference
    /// <paramref name="written"/> to a spelling that <paramref name="rivals"/> data items also bear (<see cref="SymbolTable.DataItemsRivalingSwitch"/>,
    /// zero at every later edition, where the pair is refused at declaration, COBOL2692) is nonunique (§1985:IV.4.3.8.1 SRL2.1). Every
    /// reader of a switch condition-name reports through here once it has identified the switch: <c>SetAlterBinder.SwitchCondOf</c> (IF,
    /// PERFORM UNTIL, EVALUATE, SET's diagnostic; once per reference) and the I-O-CONTROL RERUN clause's condition-name-1
    /// (<c>FileControlBinder.ResolveRerunConditions</c>). An error at the current diagnostic position, a warning under --permissive.</summary>
    internal void ReportSwitchConditionRivalry(string written, int rivals)
    {
        string others = $"{rivals} data item{(rivals == 1 ? "" : "s")}";
        if (Edition.Permissive)
            Edition.Warning(DiagnosticCatalog.UndefinedReference,
                $"the condition-name '{written}' names a SPECIAL-NAMES switch condition-name and {others} "
                + "(§1985:IV.4.3.8.1 SRL2.1 — qualification shall establish uniqueness); --permissive resolves to the switch");
        else
            Edition.Error(DiagnosticCatalog.UndefinedReference,
                $"the condition-name '{written}' does not uniquely identify a name — a SPECIAL-NAMES switch condition-name, which takes "
                + $"no qualifier, and {others}: condition-names, data-names and record-names are one disjoint set, §1985:IV.4.2.2.1.1 "
                + "(§1985:IV.4.3.8.1 SRL2.1 — qualification shall establish uniqueness)");
    }
}
