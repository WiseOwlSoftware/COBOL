// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The one qualification walk: the
/// §2023:8.4.2.2.3 SR4 walk of written qualifiers over an item's ancestors (<see cref="QualifierWalk"/>) and its three starts, a
/// data item's, an index-name's (SR6) and a condition-name's (SR5), which the data-name, index-name and condition-name candidates
/// share. The outermost qualifier may be the file or the cd-name of the record, so it reads the element's file-name and cd-name
/// tables it was made over. The element's table composes it (<see cref="SymbolTable.QualifierChains"/>).</summary>
internal sealed class QualifierChains(CommunicationNames communication, FileNames files)
{
    /// <summary>So many declarations of one name are each asked for the written qualifiers; more are first found by the one that is above the fewest.</summary>
    private const int FewDeclarations = 16;

    /// <summary>The places of the declarations of one name by the names of the levels above each, per list of declarations, with the length it was read at.</summary>
    private readonly System.Runtime.CompilerServices.ConditionalWeakTable<object, Tuple<int, Dictionary<CobolName, List<int>>>> _above = [];

    /// <summary>The declarations of <paramref name="declarations"/> that the qualifier of <paramref name="written"/> that is above the fewest of them can qualify, in their order. Each written
    /// qualifier is the name of a level above the declaration, except that the last may be the name of a file or a communication description, which qualify the record itself and leave the
    /// others to choose from. Whether the whole chain qualifies a declaration is the question of <see cref="QualifierChainMatches"/> and its twins; this keeps a reference to one of thousands
    /// of declarations of a name from asking it of each.</summary>
    /// <param name="declarations">Every declaration of one name; a list that only grows.</param>
    /// <param name="written">The written qualifiers, the innermost first.</param>
    /// <param name="firstQualifiable">The innermost entry a qualifier of the declaration may name, where the twin's chain starts.</param>
    internal IEnumerable<T> Under<T>(List<T> declarations, IReadOnlyList<string> written, Func<T, DataItem?> firstQualifiable)
    {
        if (written.Count == 0 || declarations.Count <= FewDeclarations) return declarations;
        if (!_above.TryGetValue(declarations, out var read) || read.Item1 != declarations.Count)
        {
            var above = new Dictionary<CobolName, List<int>>();
            for (int at = 0; at < declarations.Count; at++)
                for (var level = firstQualifiable(declarations[at]); level is not null; level = level.Parent)
                {
                    if (level.CobolName is not { } word) continue;
                    if (!above.TryGetValue(NameKeys.Key(word), out var under)) above[NameKeys.Key(word)] = under = [];
                    if (under.Count == 0 || under[^1] != at) under.Add(at);
                }
            _above.AddOrUpdate(declarations, read = new(declarations.Count, above));
        }
        List<int>? fewest = null;
        for (int q = 0; q < written.Count; q++)
        {
            if (q == written.Count - 1 && (communication.IsCdName(written[q]) || files.IsQualifyingFileName(written[q]))) break;
            if (!read.Item2.TryGetValue(NameKeys.Key(written[q]), out var found)) return [];
            if (fewest is null || found.Count < fewest.Count) fewest = found;
        }
        return fewest is null ? declarations : fewest.Select(at => declarations[at]);
    }

    /// <summary>The data items of <paramref name="items"/> that the <paramref name="written"/> qualifiers reach.</summary>
    internal IEnumerable<DataItem> Qualified(List<DataItem> items, IReadOnlyList<string> written) =>
        Under(items, written, static i => i.Parent).Where(i => QualifierChainMatches(i, written));

    /// <summary>The condition-names of <paramref name="conditions"/> that the <paramref name="written"/> qualifiers reach.</summary>
    internal IEnumerable<Condition88> Qualified(List<Condition88> conditions, IReadOnlyList<string> written) =>
        Under(conditions, written, static c => c.Parent).Where(c => ConditionQualifierChainMatches(c, written));

    /// <summary>True when every qualifier names strictly-superordinate context of <paramref name="cand"/>, consumed inner -> outer with
    /// gaps allowed (ISO §2023:8.4.2.2.3 SR4: "Qualifiers shall be specified in the order of successively more inclusive levels in the
    /// hierarchy"); when the data ancestors are exhausted, the outermost remaining qualifier may instead name the file whose FD/SD owns
    /// the candidate's record (§2023:8.4.2.2.2 Format 1's <i>file-report-qualifier</i>). A question over a candidate already in hand: it
    /// answers no symbol.</summary>
    internal bool QualifierChainMatches(DataItem cand, IReadOnlyList<string> qualifiers) =>
        QualifierChainMatchesFrom(cand.Parent, cand, qualifiers);

    /// <summary>The §2023:8.4.2.2.2 Format 3 (qualified-index-name) twin of <see cref="QualifierChainMatches"/>: <c>index-name-1 [
    /// data-qualifier ] ... [ file-report-qualifier ]</c>, whose hierarchy §2023:8.4.2.2.3 SR6 gives: "The qualification of an
    /// index-name may include the name of the table with which the index-name is associated, as well as any name by which that table
    /// may be qualified." So the chain starts at the table, not above it; the matching itself is the same one
    /// walk.</summary>
    internal bool IndexQualifierChainMatches(IndexDeclaration decl, IReadOnlyList<string> qualifiers) =>
        QualifierChainMatchesFrom(decl.Table, decl.Table, qualifiers);

    /// <summary>The §2023:8.4.2.2.2 Format 2 (qualified-condition-name) twin of <see cref="QualifierChainMatches"/>: §2023:8.4.2.2.3
    /// SR4, "For purposes of item qualification, the hierarchy of an item declared at level 88 includes the conditional variable with
    /// which it is associated", and SR5, "The qualification of a condition-name may include the conditional variable ... as well as by
    /// any name by which that conditional variable may be qualified". So the chain starts at the conditional variable, and the
    /// shared walk's file-name arm lets a condition-name be qualified by the file of its record.</summary>
    internal bool ConditionQualifierChainMatches(Condition88 cond, IReadOnlyList<string> qualifiers) =>
        QualifierChainMatchesFrom(cond.Parent, cond.Parent, qualifiers);

    /// <summary>The one qualifier walk of a data item: <paramref name="firstQualifiable"/> is the innermost entry a qualifier may
    /// name; <paramref name="member"/> locates the record for the file-name qualifier.</summary>
    private bool QualifierChainMatchesFrom(DataItem? firstQualifiable, DataItem member, IReadOnlyList<string> qualifiers)
    {
        if (qualifiers.Count == 0) return true;
        return QualifierWalk(NamesFrom(firstQualifiable), qualifiers, q =>
        {
            // Data ancestors exhausted: the outermost remaining qualifier may be the file name: any file-name visible here, a
            // container's GLOBAL one included.
            DataItem root = member.Root;
            // A record of a communication description entry is qualified by its cd-name (ISO/IEC 1989:2002 8.4.1.1.1's
            // file-cd-report-qualifier).
            if (communication.CdQualifies(q, root) is { } describes) return describes;
            return files.FileQualifies(q, root);
        });

        static IEnumerable<string?> NamesFrom(DataItem? anc)
        {
            for (; anc is not null; anc = anc.Parent) yield return anc.CobolName;
        }
    }

    /// <summary>The one §2023:8.4.2.2.3 SR4 qualifier walk: the written qualifiers are consumed inner -> outer against
    /// <paramref name="ancestorNames"/> (the names of the successively more inclusive levels above the item, innermost first; a level
    /// with no name is a null), with gaps allowed, and when the ancestors are exhausted the outermost remaining qualifier may instead be
    /// the container <paramref name="isOutermostContainer"/> accepts (§2023:8.4.2.2.2 Format 1's <i>file-report-qualifier</i>: the
    /// owning file of a data record, the owning report of a report-section sum counter or entry). The hierarchy differs
    /// by item kind; the rule does not, so it is written once and each kind supplies its own ancestors and its own outermost
    /// container.</summary>
    internal static bool QualifierWalk(
        IEnumerable<string?> ancestorNames, IReadOnlyList<string> qualifiers, Func<string, bool> isOutermostContainer)
    {
        using var ancestors = ancestorNames.GetEnumerator();
        for (int qi = 0; qi < qualifiers.Count; qi++)
        {
            string q = qualifiers[qi];
            bool found = false;
            while (!found && ancestors.MoveNext())
                found = CobolNames.Same(ancestors.Current, q);
            if (found) continue;
            return qi == qualifiers.Count - 1 && isOutermostContainer(q);
        }
        return true;
    }
}
