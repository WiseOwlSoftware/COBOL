// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using System.Security.Cryptography;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The strong-typing model over the <see cref="DataItem"/> tree (ISO/IEC 1989:2023 §2023:8.5.3 / §2023:13.18.58 STRONG
/// TYPEDEF): §2023:8.5.3.1's same-type test and the tree-walking predicates behind the MOVE /
/// relation / class-condition / argument / RETURNING / REDEFINES / RENAMES gates. It is kept off
/// <c>DataItem</c> because strong typing is a use-restriction overlay consulted at a
/// handful of check sites, not core record shape; <c>DataItem</c> keeps only the stored facts
/// (<see cref="DataItem.StrongType"/>, <see cref="DataItem.TypeName"/>) that <c>ExpandTypes</c> writes.
/// <para>There is one "same type" in the standard and one predicate here. §2023:8.5.3.1 defines it, and eight
/// separate rules spend it: §2023:14.9.25.3 SR2 (MOVE), §2023:8.8.4.2.3 SR1 + §2023:8.8.4.2.12 (comparison), §2023:14.8.2.2
/// (arguments), §2023:14.8.3.2 (returning items), §2023:9.3.8.2.3 GR7 (interface conformance), §2023:8.5.1.12.1's
/// fixed-length sentence, §2023:14.9.30.3 SR2 / §2023:14.9.34.3 SR3 (the record area). Every one of them asks
/// <see cref="SameType"/>; none of them re-derives the test (a predicate comparing a
/// type-NAME string plus a member-NAME path is neither of §2023:8.5.3.1's two halves and is wrong in both
/// directions).</para>
/// </summary>
public static class StrongTypeModel
{
    /// <summary>The outermost enclosing item (the item itself or an ancestor) whose data description is strongly
    /// typed: i.e. carries, or is subordinate to, a TYPE clause referencing a STRONG type declaration (ISO
    /// §2023:8.5.3.1). Null when the item is not part of any strongly-typed subtree. Backs the §2023:8.5.3.3
    /// use-restriction gates and the §2023:8.5.3.1 same-type test.</summary>
    public static DataItem? StrongRoot(DataItem item)
    {
        DataItem? root = null;
        for (DataItem? cur = item; cur is not null; cur = cur.Parent)
            if (cur.StrongType) root = cur;
        return root;
    }

    /// <summary>True when the item is a strongly-typed group, the operand form the MOVE / comparison /
    /// class-condition same-type gates restrict (ISO §2023:8.5.3.3: only group items may be strongly typed;
    /// §2023:14.9.25.3 SR2 / §2023:8.8.4.2.3 SR1 / §2023:8.8.4.4.3 SR1). An elementary leaf subordinate to a strong group is
    /// not strongly typed, so its individual MOVE / comparison is unrestricted (a strong record is still built
    /// up field by field). Asked of the entry's own form (<see cref="DataItem.IsGroupEntry"/>) so it agrees with
    /// <c>ItemCategory.GroupKindsOf</c>, which reads it, before the usage walk too.</summary>
    public static bool IsStrongGroup(DataItem item) => item.IsGroupEntry && StrongRoot(item) is not null;

    /// <summary>True when the item is part of any strongly-typed subtree (a strong group or a leaf subordinate
    /// to one): backs the §2023:13.18.57.3 SR3/SR4 "in whole or in part" declaration checks (a RENAMES / REDEFINES
    /// touching any part of a strong item is prohibited).</summary>
    public static bool IsStronglyTyped(DataItem item) => StrongRoot(item) is not null;

    /// <summary>The nearest enclosing item (the item itself or an ancestor) that directly carries a TYPE clause:
    /// the item whose <see cref="DataItem.TypeName"/> it acquired. This is the item's TYPE declaration for the
    /// §2023:8.5.3.1 same-type test: a nested <c>TYPE INNER-T</c> subgroup is anchored by INNER-T (itself), not by the
    /// outermost strong record. Null when the item is not part of any typed subtree.</summary>
    public static DataItem? TypeAnchor(DataItem item)
    {
        for (DataItem? cur = item; cur is not null; cur = cur.Parent)
            if (cur.TypeName is not null) return cur;
        return null;
    }

    // ── §2023:8.5.3.1: the same-type test ─────────────────────────────────────────────────────────────────────────
    //
    // The standard states it as two alternatives over typed items, both resting on one relation over type
    // declarations:
    //
    //   "Two typed items are of the same type when:
    //    — The items are described with TYPE clauses that reference equivalent type declarations; or
    //    — The items are described as subordinate items in equivalent type declarations, starting at the same
    //      relative byte or bit position and having the same length in bytes or bits."
    //                                        ^ "pr" is a misprint for "or", quoted verbatim.
    //
    //   "Two type declarations are considered equivalent when they have the same type-name, both have the same
    //    presence or absence of the EXTERNAL clause and the STRONG phrase, and for each elementary item in one
    //    type declaration there is a corresponding elementary item in the other type declaration, starting at
    //    the same relative byte or bit position and having the same length in bytes or bits. Each pair of
    //    corresponding elementary items shall have the same ALIGNED, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED,
    //    PICTURE, SIGN, SYNCHRONIZED, and USAGE clauses …"
    //
    // The STRONG / EXTERNAL conjunct is COBOL-2023's. §2002:8.5.3 p6 and §2014:8.5.3 state the equivalence without it
    // ("Two type declarations are considered equivalent when they have the same type-name, and for each elementary
    // item …"), so the relation and its key take the edition and ask IdentityPhrases, the conjunct's one home.
    //
    // A type-name match is one conjunct of one half. It is not the test, and neither is a member-NAME path:
    // §2023:8.5.3.1's own NOTE ("either both items are described with the same TYPE clause or both items are
    // described as the same subordinate item in the same type declaration") describes what the rules MEAN
    // within one source element, it is informative, it is not the criterion, and reading it as one would
    // admit a MOVE between two non-equivalent same-named declarations in different source elements
    // (alphabetic characters deposited into two PIC 9(3) items, silently) and refuse a legal move between two
    // differently-named subgroups at the same relative position.

    /// <summary>ISO §2023:8.5.3.1: "Two typed items are of the same type when …". The one same-type predicate:
    /// every rule in the standard that says "of the same type" of two typed items asks this.
    /// <para>The two alternatives are joined by "or", and an item may meet both. An item with a TYPE
    /// clause of its own is "described with [a] TYPE clause" (alternative 1), and when it stands inside another type
    /// declaration it is also a "subordinate item" of that one (alternative 2), as an item below it is a subordinate item of
    /// every declaration that encloses it. So each item has one or more <see cref="Typings"/>, and two items are of the same
    /// type when a typing of the one and a typing of the other agree: both with equivalent declarations, and either both the
    /// declaration's subject or both subordinate at the same relative position and length. A whole typed item and
    /// another's subordinate item meet neither alternative. The relation is therefore not transitive.</para></summary>
    public static bool SameType(DataItem a, DataItem b, EditionInfo edition)
    {
        foreach (var (declA, memberA) in Typings(a))
            foreach (var (declB, memberB) in Typings(b))
                if ((memberA is null) == (memberB is null)
                    && (memberA is null || memberB is null || SamePosition(declA, memberA, declB, memberB))
                    && EquivalentTypeDeclarations(declA, declB, edition))
                    return true;
        return false;
    }

    /// <summary>Every way §2023:8.5.3.1 describes <paramref name="item"/> as a typed item, nearest declaration first: the
    /// declaration its own TYPE clause references (no member), then each type declaration it is a subordinate item of, with the
    /// item as the member. A TYPEDEF template stands for the declaration itself. Empty for an untyped item.</summary>
    private static IEnumerable<(DataItem Declaration, DataItem? Member)> Typings(DataItem item)
    {
        if (item.IsTypedef) { yield return (item, null); yield break; }
        for (DataItem? cur = item; cur is not null; cur = cur.Parent)
            if (cur.TypeName is not null) yield return (cur, ReferenceEquals(cur, item) ? null : item);
    }

    /// <summary>§2023:8.5.3.1's second alternative past the equivalence of the declarations: "starting at the same
    /// relative byte or bit position and having the same length in bytes or bits". Bits is the unit that expresses
    /// both (§2023:8.5.1.6.3 places bit items at bit positions), and the placement walk is BitLayout's one §2023:8.5.1.6.3
    /// cursor, never a second geometry here. An item whose entry has an OCCURS clause is measured at one occurrence, the first:
    /// the occurrences are the items (§2023:13.18.38.4 GR1), as <see cref="ElementaryLayout"/> has them. Asked by <see cref="SameType"/> of two operands and by
    /// <see cref="SameRestriction(TypeRestriction, TypeRestriction, EditionInfo)"/> of the two subordinate members a pair of restrictions name.</summary>
    private static bool SamePosition(DataItem declA, DataItem a, DataItem declB, DataItem b)
    {
        int pa = BitLayout.StartBitOf(declA, a), pb = BitLayout.StartBitOf(declB, b);
        return pa >= 0 && pa == pb && BitLayout.WidthBits(a) == BitLayout.WidthBits(b);
    }

    /// <summary>ISO §2023:8.5.3.1: "Two type declarations are considered equivalent when …". Takes either form the
    /// model has of a declaration: a TYPE-clause subject (whose subtree <c>TypeExpansion.ExpandType</c> cloned
    /// from the template through the one <c>DescriptionCopier</c>, so it is the declaration)
    /// or the TYPEDEF template itself (a <c>ForestSlice.TypeDeclarations</c> entry, also fully expanded, because
    /// <c>ExpandTypes</c> walks the templates too). <see cref="DeclaredTypeName"/> /
    /// <see cref="DeclaredStrong"/> / <see cref="DeclaredExternal"/> read the three level-1 identity facts from
    /// whichever form it is, so a restricted data-pointer's resolved declaration and a TYPE subject's anchor
    /// compare through the same walk.</summary>
    public static bool EquivalentTypeDeclarations(DataItem a, DataItem b, EditionInfo edition) =>
        EquivalentDeclarations(a, b, new Comparison(edition));

    private static bool EquivalentDeclarations(DataItem a, DataItem b, Comparison within)
    {
        if (ReferenceEquals(a, b)) return true;
        if (!CobolNames.Same(DeclaredTypeName(a), DeclaredTypeName(b))
            || DeclaredTypeName(a) is null)
            return false;
        if (IdentityPhrases(a, within.Edition) != IdentityPhrases(b, within.Edition)) return false;
        return SameLayout(a, b, within);
    }

    /// <summary>ISO §2023:8.5.3.1's structural half, "for each elementary item in one type declaration there is a
    /// corresponding elementary item in the other type declaration, starting at the same relative byte or bit
    /// position and having the same length in bytes or bits", each pair with the same ALIGNED, BLANK WHEN ZERO,
    /// DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, SYNCHRONIZED and USAGE clauses, asked of two data description
    /// entries whatever their type identity. <see cref="EquivalentTypeDeclarations"/> is this plus the type-name
    /// conjunct and, from COBOL-2023, the STRONG and EXTERNAL one (<see cref="IdentityPhrases"/>); the prototype-versus-definition signature compare
    /// (<c>PrototypeSignatures.Same</c>, ISO §2023:13.7.3 SR2 / §2023:10.6.2 SR2-SR3) asks it of two
    /// untyped group formals, because a group's description is its subordinate entries' descriptions.
    /// <para>The correspondence is position-and-length (<see cref="ElementaryLayout"/>, where each occurrence of a table is an item of its
    /// own), and §2023:13.18.44.3 SR12/SR14 keep REDEFINES out of a
    /// strongly-typed declaration, so the elementary items of an equivalent pair tile their declaration
    /// identically and declaration order is position order: the two sequences are walked pairwise. Grouping is
    /// deliberately not compared: §2023:8.5.3.1's first paragraph makes the essential characteristics "the relative
    /// positions and lengths of the elementary items … and the ALIGNED, BLANK WHEN ZERO, DYNAMIC LENGTH,
    /// JUSTIFIED, PICTURE, SIGN, SYNCHRONIZED, and USAGE clauses specified for each of these elementary items",
    /// and an intermediate group level is none of those.</para>
    /// <para>A group's elementary items may be restricted program- or function-pointers, whose USAGE clauses are the same
    /// when their TO phrases name one prototype (<see cref="SameAnalyzedProfile"/>; docs/conformance D-RP1), never
    /// asked what the pointer may contain, so the answer is the same in every compilation and before
    /// <c>PrototypeSignatures.StampContentRestrictions</c> has run, as the elementary pointer formal's
    /// is.</para></summary>
    public static bool SameElementaryLayout(DataItem a, DataItem b, EditionInfo edition) =>
        SameLayout(a, b, new Comparison(edition));

    /// <summary><see cref="SameElementaryLayout"/> as a KEY: each
    /// elementary item's relative bit position, length in bits and §2023:8.5.3.1 essential characteristics, in order (what
    /// <see cref="TypeIdentityKey(DataItem)"/> keys a declaration's leaves by) so two groups whose layouts are the same have equal
    /// keys and two whose layouts differ do not. A group whose items cannot be placed is the same as no group (the relation
    /// answers false even of itself), keyed apart by its name.</summary>
    public static string ElementaryLayoutKey(DataItem group)
    {
        var locales = new LocaleRuns();
        return (LayoutKey(group, open: [], everyFact: true, locales) ?? "UNPLACED " + group.CobolName) + locales.Block();
    }

    private static bool SameLayout(DataItem a, DataItem b, Comparison within) =>
        ElementaryLayout.Of(a) is { } x && ElementaryLayout.Of(b) is { } y
        && x.CorrespondsTo(y, (m, n) => SameEssentialCharacteristics(m, n, within));

    /// <summary>The most runs of elementary items a key spells; the rest are in it as one digest.</summary>
    private const int SpelledRuns = 64;

    /// <summary>The elementary items of <paramref name="description"/> as a key (<see cref="ElementaryLayout"/>), equal for two descriptions
    /// exactly when they correspond, or null when an item cannot be placed. It is a function of the sequence of items alone, never of the
    /// entries or the OCCURS clauses that made them: consecutive items of one length, one distance apart and with the same characteristics are
    /// written as one run, and characteristics met before are written by their number. Past <see cref="SpelledRuns"/> runs the rest is one
    /// SHA-256 digest, so the key of a large table of groups stays short.</summary>
    /// <param name="description">The type declaration or group whose leaves are keyed.</param>
    /// <param name="open">The declarations whose keys are being built, innermost last, as
    /// <see cref="TypeIdentityKey(DataItem, List{DataItem}, bool, LocaleRuns)"/> has them.</param>
    /// <param name="everyFact">Whether the key states the facts that COBOL-2023 alone compares, the ALIGNED clause
    /// here.</param>
    /// <param name="locales">Receives the LOCALE identifications of the items, in their order, which <see cref="TypeIdentityText.Same(string?, string?)"/> compares.</param>
    private static string? LayoutKey(DataItem description, List<DataItem> open, bool everyFact, LocaleRuns locales) =>
        ElementaryLayout.Of(description) is { } layout ? LayoutKey(layout, open, everyFact, locales) : null;

    private static string LayoutKey(ElementaryLayout layout, List<DataItem> open, bool everyFact, LocaleRuns locales)
    {
        var characteristics = new Dictionary<DataItem, (string Text, LocaleRuns Locales)>(ReferenceEqualityComparer.Instance);
        var numbers = new Dictionary<string, int>(StringComparer.Ordinal);
        var key = new System.Text.StringBuilder();
        using var rest = IncrementalHash.CreateHash(HashAlgorithmName.SHA256);
        long written = 0;
        string text = "";
        ElementaryRun run = default;

        foreach (var next in layout.Runs())
        {
            var (nextText, own) = CharacteristicsOf(next);
            locales.Append(own, next.Count);
            var left = next;
            while (left.Count > 0)
            {
                bool alike = run.Count > 0 && run.Bits == left.Bits && string.Equals(text, nextText, StringComparison.Ordinal);
                long taken = 1;
                if (alike && (run.Count == 1 || run.Start + run.Count * run.Stride == left.Start))
                {
                    long stride = run.Count == 1 ? left.Start - run.Start : run.Stride;
                    if (left.Stride == stride) taken = left.Count;
                    run = run with { Stride = stride, Count = run.Count + taken };
                }
                else
                {
                    Write();
                    (run, text) = (left with { Stride = 0, Count = 1 }, nextText);
                }
                left = left with { Start = left.Start + taken * left.Stride, Count = left.Count - taken };
            }
        }
        Write();
        return written <= SpelledRuns ? key.ToString()
            : key.Append(CultureInfo.InvariantCulture, $"|+{written - SpelledRuns}:{Convert.ToHexString(rest.GetHashAndReset())}").ToString();

        void Write()
        {
            if (run.Count == 0) return;
            string of = numbers.TryGetValue(text, out int number) ? string.Create(CultureInfo.InvariantCulture, $"#{number}") : text;
            numbers.TryAdd(text, numbers.Count);
            string times = run.Count == 1 ? "" : string.Create(CultureInfo.InvariantCulture, $"*{run.Count}/{run.Stride}");
            string spelled = string.Create(CultureInfo.InvariantCulture, $"|{run.Start}:{run.Bits}{times}:{of}");
            if (written++ < SpelledRuns) key.Append(spelled);
            else rest.AppendData(System.Text.Encoding.UTF8.GetBytes(spelled));
        }

        (string Text, LocaleRuns Locales) CharacteristicsOf(ElementaryRun of)
        {
            if (characteristics.TryGetValue(of.Item, out var known)) return known;
            var own = new LocaleRuns();
            string spelled = of.Table is { } table ? $"DYNAMIC({LayoutKey(table.Element, open, everyFact, own)})"
                : EssentialCharacteristicsKey(of.Item, open, everyFact, own);
            return characteristics[of.Item] = (spelled, own);
        }
    }

    /// <summary>The external identifications of the LOCALE phrases of a layout's items, in the items' order: the part of a type identity
    /// that is compared by a relation of its own (<see cref="TypeIdentityText"/>). Equal neighbours are counted together.</summary>
    private sealed class LocaleRuns
    {
        private readonly List<(string External, bool FromLiteral, long Count)> _runs = [];

        public void Add(string external, bool fromLiteral, long count = 1)
        {
            if (_runs is [.., var last] && last.External == external && last.FromLiteral == fromLiteral)
                _runs[^1] = last with { Count = last.Count + count };
            else _runs.Add((external, fromLiteral, count));
        }

        /// <summary><paramref name="one"/>'s identifications, <paramref name="times"/> times over.</summary>
        public void Append(LocaleRuns one, long times)
        {
            if (one._runs is [var only]) Add(only.External, only.FromLiteral, only.Count * times);
            else if (one._runs.Count > 1)
                for (long i = 0; i < times; i++)
                    foreach (var (external, fromLiteral, count) in one._runs) Add(external, fromLiteral, count);
        }

        public string Block() => TypeIdentityText.LocaleBlock(_runs);
    }

    /// <summary>ISO §2023:8.5.3.1's same-type relation as one KEY, for an operand whose counterpart is described only at run
    /// time: a strongly-typed group crossing a UNIVERSAL object-reference dispatch, where §2023:14.8.2.2 / §2023:14.8.3.2 ("both
    /// shall be of the same type") is asked of two independently compiled descriptions. Built from
    /// exactly what <see cref="SameType"/> reads: the type-name, the STRONG and EXTERNAL presence of the declaration, which COBOL-2023 alone
    /// compares (<see cref="TypeIdentityText.Of"/> marks them and the ALIGNED clauses, so one text answers the statements of every edition),
    /// the alternative (a TYPE subject, or a subordinate item at its relative bit position and length), and each
    /// elementary item's relative bit position, length in bits and §2023:8.5.3.1 essential characteristics (the
    /// <see cref="SameEssentialCharacteristics"/> list: ALIGNED, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED,
    /// SYNCHRONIZED and the analyzed PICTURE / SIGN / USAGE profile).
    /// <para>The KEY is the item's nearest typing, and every comparison of keys has a level-1 entry on one side: a formal
    /// parameter, a returning item, an external record, or the declaration a data-pointer is restricted to. Such a side is
    /// typed by its own TYPE clause alone, so only §2023:8.5.3.1's first alternative can hold, and the other side meets it only
    /// through its own TYPE clause, which is its nearest typing. There equal keys ⇔ <see cref="SameType"/>. Two subordinate
    /// items can be of one type through an outer declaration (<see cref="Typings"/>), which no single key says, so
    /// they are never compared by key.</para>
    /// <para>Two keys are compared by <see cref="TypeIdentityText.Same(string?, string?)"/>, never as strings: it compares the LOCALE phrases' external
    /// identifications, which the key carries in a block at its end, by §2023:8.5.3.1's own relation, and everything else as text.</para>
    /// <para>Pinned
    /// end to end by <c>conformance:cases/9.3.6-Method-invocation/pb480_universal_match_relations</c> (two equivalent declarations of one
    /// type-name in two source elements cross) and, for an external record,
    /// <c>conformance:cases/14.8.4-External-items/pb7957_external_strong_type_equivalence</c>.</para></summary>
    public static string TypeIdentityKey(DataItem item)
    {
        var locales = new LocaleRuns();
        string common = TypeIdentityKey(item, open: [], everyFact: false, locales);
        return TypeIdentityText.Of(common, TypeIdentityKey(item, open: [], everyFact: true, new LocaleRuns())) + locales.Block();
    }

    /// <param name="everyFact">Whether the text states the facts that COBOL-2023 alone compares: the STRONG phrase and the EXTERNAL clause of a
    /// declaration and the ALIGNED clause of an elementary item.</param>
    /// <param name="item">The item keyed, through its nearest TYPE clause, or by its own description when no TYPE clause
    /// governs it.</param>
    /// <param name="open">The declarations whose keys are being built, innermost last: a restricted data-pointer member
    /// keys the declaration it is restricted to (as <see cref="SameAnalyzedProfile"/> compares it), and one restricted
    /// back to a declaration still open is keyed as the back-reference <c>@depth</c>, so the key of a self-referential
    /// type terminates.</param>
    /// <param name="locales">Receives the identifications the public key carries at its end.</param>
    private static string TypeIdentityKey(DataItem item, List<DataItem> open, bool everyFact, LocaleRuns locales)
    {
        var anchor = TypeAnchor(item) ?? item;
        var key = new System.Text.StringBuilder();
        key.Append(CobolNames.Fold(DeclaredTypeName(anchor) ?? ""));
        if (everyFact && DeclaredStrong(anchor)) key.Append("|STRONG");
        if (everyFact && DeclaredExternal(anchor)) key.Append("|EXTERNAL");
        if (!ReferenceEquals(anchor, item))
            key.Append(CultureInfo.InvariantCulture, $"|SUBORDINATE {BitLayout.StartBitOf(anchor, item)}:{BitLayout.WidthBits(item)}");
        open.Add(anchor);
        key.Append(LayoutKey(anchor, open, everyFact, locales) ?? "|UNPLACED " + anchor.CobolName);
        open.RemoveAt(open.Count - 1);
        return key.ToString();
    }

    /// <summary>True when <paramref name="decl"/>, the TYPEDEF template a restricted data-pointer member resolved to
    /// (<c>ExpandTypesPass.ResolveRestrictedTypes</c>), is the declaration <paramref name="open"/> is the key of: the
    /// template itself, or a TYPE subject of it. A subject's subtree is a clone of its template, so the two are one
    /// type declaration (§2023:8.5.3.1: the type of an item described with a TYPE clause is the declaration that clause
    /// references) held by the model in two forms, and a key built from either form must be the same string. The
    /// back-reference is therefore recognized across the forms by the type-name, which §2023:8.3.2.2 restricts to one type of user-defined word within
    /// a source element and which is what the member's declaration was resolved by.</summary>
    private static bool IsOpenDeclaration(DataItem open, DataItem decl) =>
        ReferenceEquals(open, decl) || (decl.IsTypedef && !open.IsTypedef && CobolNames.Same(open.TypeName, decl.CobolName));

    /// <summary><see cref="SameEssentialCharacteristics"/> as a key: the entry clauses, then the analyzed profile
    /// (<see cref="AnalyzedProfileKey"/>, the <see cref="AnalyzedProfile"/> members the relation compares, with the members
    /// <see cref="SameAnalyzedProfile"/> handles apart rendered apart, a restricted prototype-pointer by its USAGE
    /// clause's TO phrase, the prototype it names (<see cref="PointerRestrictions.NamedRestriction(DataItem)"/>), never
    /// the prototype's signature class, which only a compilation that holds the signature can compute;
    /// a restricted data-pointer by its type-name under the fold <see cref="SameRestriction(TypeRestriction, TypeRestriction, EditionInfo)"/> compares with, and the
    /// declaration it resolves to).
    /// <para>The KEY is the same text on every host. It is compiled into the program and compared
    /// ordinally at run time against a key another compilation built (<c>ArgumentConformance</c>, <c>ReturningConformance</c>), so a number in it
    /// is formatted with the invariant culture: a negative <see cref="PicInfo.Scale"/> (<c>PIC 99P</c>) would print U+2212
    /// under sv-SE, and two compilations of one type on two hosts would key apart. <see cref="AnalyzedProfileKey"/> renders
    /// under the invariant culture for that reason.</para></summary>
    private static string EssentialCharacteristicsKey(DataItem x, List<DataItem> open, bool everyFact, LocaleRuns locales)
    {
        string entry = string.Create(CultureInfo.InvariantCulture,
            $"{(x.IsAligned && everyFact ? "A" : "-")}{(x.BlankWhenZero ? "B" : "-")}{(x.Justified ? "J" : "-")}{SynchronizedKey(x.Synchronized)}")
            + (x.IsDynamicLength ? string.Create(CultureInfo.InvariantCulture, $"D{x.DynMaxSize}/{DynamicLengthStructure.KeyOf(x.DynStructure)}") : "");
        if (x.Pic is not { } p) return entry;
        string locale = "";
        if (p.LocaleEdit is { } le)
        {
            locale = string.Create(CultureInfo.InvariantCulture, $"{le.Size}/{le.Picture}/{(le.Locale.IsCurrent ? "-" : "named")}");
            if (le.Locale.Named is { } named) locales.Add(named.External, named.FromLiteral);
        }
        string rules = p.EditingRules is null ? "" : string.Join(";", p.EditingRules);   // char, string and bool members only
        string restricted = p.RestrictedTypeName is null ? ""
            : CobolNames.Fold(p.RestrictedTypeName)
              + (p.RestrictedTypeDecl is not { } decl ? ""
                 : open.FindIndex(o => IsOpenDeclaration(o, decl)) is var at and >= 0
                     ? string.Create(CultureInfo.InvariantCulture, $"@{open.Count - at}")
                     : $"[{TypeIdentityKey(decl, open, everyFact, locales)}]");
        return $"{entry}|{AnalyzedProfileKey(p)}|{rules}|{locale}|{PointerRestrictions.NamedRestriction(x)}|{restricted}";
    }

    /// <summary>How <see cref="SameAnalyzedProfile"/> compares one <see cref="AnalyzedProfile"/> member.</summary>
    internal enum ProfileCompare
    {
        /// <summary>By value (<see cref="object.Equals(object, object)"/>, the record's own member equality).</summary>
        Value,
        /// <summary>By an arm of its own in <see cref="SameAnalyzedProfile"/> (element-wise, or by what it names).</summary>
        OwnArm,
        /// <summary>Not compared: a computed property (a function of the compared members), or a member §2023:8.5.3.1
        /// does not make essential.</summary>
        Not,
    }

    /// <summary>What one <see cref="AnalyzedProfile"/> member contributes to <see cref="AnalyzedProfileKey"/>.</summary>
    internal enum ProfileKeySlot
    {
        /// <summary><c>Name = value</c>, the value under the invariant culture.</summary>
        Value,
        /// <summary><c>Name = </c> with no value: the member is keyed by a segment of its own in
        /// <see cref="EssentialCharacteristicsKey"/>, or is not essential. The empty slot is kept so the key text stays
        /// the one that separately compiled programs compare.</summary>
        Empty,
        /// <summary>No slot at all.</summary>
        None,
    }

    /// <summary>The one list of the analyzed profile's members, read by both the relation and the key:
    /// each value names the <see cref="PicInfo"/> member it stands for, and <see cref="ProfileMemberOf"/> says how the
    /// relation compares it and how the key renders it. <see cref="SameAnalyzedProfile"/> compares each
    /// <see cref="ProfileCompare.Value"/> member and <see cref="AnalyzedProfileKey"/> renders each slot from the same
    /// answers, so a member joins the relation and the key together or not at all; a new <see cref="PicInfo"/> property
    /// cannot join every emitted key silently, and <c>AnalyzedProfileMembersDriftTests</c> fails until it is listed
    /// here or in that test's not-essential list.
    /// <para>The values are in <see cref="PicInfo"/>'s declaration order and spell the key text in the form the record's synthesized
    /// <c>ToString</c> prints, the computed properties included, so the type-identity keys that separately compiled
    /// programs carry match (§2023:14.8.2.2 compares them). The
    /// computed properties are functions of the compared members, so keying them keeps equal keys ⇔ equal relations.
    /// <see cref="PicInfo.DigitPositions"/>, the digit-position count (the stored one, else <see cref="PicInfo.Digits"/>), is
    /// both compared and keyed; <see cref="PicInfo.WrittenDigitPositions"/>, its backing, is neither.</para></summary>
    internal enum ProfileMember
    {
        Category, Usage, Length, Digits, Scale, Signed, SignKind, IsRecovery, BlankWhenZeroSigned, PictureIsSignedNumeric,
        AnalyzedCategory, RestrictedTypeName, RestrictedTypeDecl, RestrictedPrototypeName, PackedNoSign, FloatLittleEndian,
        IsFloatEdited, LocaleEdit, EditMask, CurrencyString, CurrencyClass, Clause, DecimalPointIsComma, EditingRules,
        IsCharacterEdited, IsAlphabetic, IsWide, IsIntegerDescription, IsUnscaledInteger, TrailingPScaling, LeadingPScaling,
        HasPScaling, IsClassNumericFixedPoint, IsClassNumeric, IsUnsignedWideBinary, IsUnsignedLongBinary, UnscaledDigitBound,
        DigitPositions, WrittenDigitPositions, HoldsSign, ObjectRef, IsStringCarrier, Carrier, IsFloat, IsSingle, InitialState, ByteForm,
        HasImageByteForm, IsCharacterFormNumeric, Truncation, BytesPerPosition, StorageWidth, HasSeparateSign, ZonedWidth,
        IsBinaryFloat, RefusingGate, PointerOfAnyGroup, NonstandardUsage,
    }

    /// <summary>Every <see cref="ProfileMember"/>, in key-slot order.</summary>
    internal static readonly IReadOnlyList<ProfileMember> AnalyzedProfile = Enum.GetValues<ProfileMember>();

    /// <summary>How the relation compares member <paramref name="m"/> of <paramref name="p"/>, how the key renders it, and
    /// its value.</summary>
    internal static (ProfileCompare Compare, ProfileKeySlot Key, object? Value) ProfileMemberOf(PicInfo p, ProfileMember m) => m switch
    {
        ProfileMember.Category => (ProfileCompare.Value, ProfileKeySlot.Value, p.Category),
        // the usage under this implementation's identifications, so a type declared COMP and one declared BINARY are equivalent
        // as an activation's descriptions are (ActivationDescriptions)
        ProfileMember.Usage => (ProfileCompare.Value, ProfileKeySlot.Value, UsageFamilies.Representation(p.Usage)),
        ProfileMember.Length => (ProfileCompare.Value, ProfileKeySlot.Value, p.Length),
        ProfileMember.Digits => (ProfileCompare.Value, ProfileKeySlot.Value, p.Digits),
        ProfileMember.Scale => (ProfileCompare.Value, ProfileKeySlot.Value, p.Scale),
        ProfileMember.Signed => (ProfileCompare.Value, ProfileKeySlot.Value, p.Signed),
        ProfileMember.SignKind => (ProfileCompare.Value, ProfileKeySlot.Value, p.SignKind),
        ProfileMember.IsRecovery => (ProfileCompare.Value, ProfileKeySlot.Value, p.IsRecovery),
        ProfileMember.BlankWhenZeroSigned => (ProfileCompare.Not, ProfileKeySlot.Value, p.BlankWhenZeroSigned),
        ProfileMember.PictureIsSignedNumeric => (ProfileCompare.Not, ProfileKeySlot.Value, p.PictureIsSignedNumeric),
        ProfileMember.AnalyzedCategory => (ProfileCompare.Not, ProfileKeySlot.Value, p.AnalyzedCategory),
        // a restricted data-pointer: compared by SameRestriction, keyed by EssentialCharacteristicsKey's restricted segment
        ProfileMember.RestrictedTypeName => (ProfileCompare.OwnArm, ProfileKeySlot.Empty, p.RestrictedTypeName),
        ProfileMember.RestrictedTypeDecl => (ProfileCompare.OwnArm, ProfileKeySlot.Empty, p.RestrictedTypeDecl),
        // a restricted program- or function-pointer: compared and keyed by the prototype it names
        ProfileMember.RestrictedPrototypeName => (ProfileCompare.OwnArm, ProfileKeySlot.Empty, p.RestrictedPrototypeName),
        ProfileMember.PackedNoSign => (ProfileCompare.Value, ProfileKeySlot.Value, p.PackedNoSign),
        ProfileMember.FloatLittleEndian => (ProfileCompare.Value, ProfileKeySlot.Value, p.FloatLittleEndian),
        ProfileMember.IsFloatEdited => (ProfileCompare.Value, ProfileKeySlot.Value, p.IsFloatEdited),
        // compared by value (LocaleEditSpec's equality is the "Additionally" rule), keyed by its own segment
        ProfileMember.LocaleEdit => (ProfileCompare.Value, ProfileKeySlot.Empty, p.LocaleEdit),
        ProfileMember.EditMask => (ProfileCompare.Value, ProfileKeySlot.Value, p.EditMask),
        ProfileMember.CurrencyString => (ProfileCompare.Value, ProfileKeySlot.Value, p.CurrencyString),
        // not essential: exception 1 compares currency strings, which Clause carries
        ProfileMember.CurrencyClass => (ProfileCompare.Not, ProfileKeySlot.Empty, p.CurrencyClass),
        ProfileMember.Clause => (ProfileCompare.Value, ProfileKeySlot.Value, p.Clause),
        ProfileMember.DecimalPointIsComma => (ProfileCompare.Not, ProfileKeySlot.Value, p.DecimalPointIsComma),
        // an IReadOnlyList, whose record equality is reference equality: compared element-wise, keyed by its own segment
        ProfileMember.EditingRules => (ProfileCompare.OwnArm, ProfileKeySlot.Empty, p.EditingRules),
        ProfileMember.IsCharacterEdited => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsCharacterEdited),
        ProfileMember.IsAlphabetic => (ProfileCompare.Value, ProfileKeySlot.Value, p.IsAlphabetic),
        ProfileMember.IsWide => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsWide),
        ProfileMember.IsIntegerDescription => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsIntegerDescription),
        ProfileMember.IsUnscaledInteger => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsUnscaledInteger),
        ProfileMember.TrailingPScaling => (ProfileCompare.Not, ProfileKeySlot.Value, p.TrailingPScaling),
        ProfileMember.LeadingPScaling => (ProfileCompare.Not, ProfileKeySlot.Value, p.LeadingPScaling),
        ProfileMember.HasPScaling => (ProfileCompare.Not, ProfileKeySlot.Value, p.HasPScaling),
        ProfileMember.IsClassNumericFixedPoint => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsClassNumericFixedPoint),
        ProfileMember.IsClassNumeric => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsClassNumeric),
        ProfileMember.IsUnsignedWideBinary => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsUnsignedWideBinary),
        ProfileMember.IsUnsignedLongBinary => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsUnsignedLongBinary),
        ProfileMember.UnscaledDigitBound => (ProfileCompare.Not, ProfileKeySlot.Value, p.UnscaledDigitBound),
        // the count the key renders is the count the relation compares: the resolved count, so a profile whose
        // analyzer wrote no count and one that wrote a count equal to Digits are one PICTURE (§2023:13.18.40.3 SR14) and key alike
        ProfileMember.DigitPositions => (ProfileCompare.Value, ProfileKeySlot.Value, p.DigitPositions),
        // the backing of DigitPositions, a representation detail the codec persists: neither compared nor keyed
        ProfileMember.WrittenDigitPositions => (ProfileCompare.Not, ProfileKeySlot.None, p.WrittenDigitPositions),
        ProfileMember.HoldsSign => (ProfileCompare.Not, ProfileKeySlot.Value, p.HoldsSign),
        ProfileMember.ObjectRef => (ProfileCompare.Value, ProfileKeySlot.Value, p.ObjectRef),   // keyed by its KeyText
        // a function of Category alone (the carrier decision Carrier reads): neither compared nor keyed,
        // so it is not part of the emitted type-identity key
        ProfileMember.IsStringCarrier => (ProfileCompare.Not, ProfileKeySlot.None, p.IsStringCarrier),
        ProfileMember.Carrier => (ProfileCompare.Not, ProfileKeySlot.Value, p.Carrier),
        ProfileMember.IsFloat => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsFloat),
        ProfileMember.IsSingle => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsSingle),
        ProfileMember.InitialState => (ProfileCompare.Not, ProfileKeySlot.Value, p.InitialState),
        ProfileMember.ByteForm => (ProfileCompare.Not, ProfileKeySlot.Value, p.ByteForm),
        ProfileMember.HasImageByteForm => (ProfileCompare.Not, ProfileKeySlot.Value, p.HasImageByteForm),
        ProfileMember.IsCharacterFormNumeric => (ProfileCompare.Not, ProfileKeySlot.Value, p.IsCharacterFormNumeric),
        ProfileMember.Truncation => (ProfileCompare.Not, ProfileKeySlot.Value, p.Truncation),
        ProfileMember.BytesPerPosition => (ProfileCompare.Not, ProfileKeySlot.Value, p.BytesPerPosition),
        ProfileMember.StorageWidth => (ProfileCompare.Not, ProfileKeySlot.Value, p.StorageWidth),
        // functions of SignKind, Signed, Digits and Usage: neither compared nor keyed, so they are not part of the
        // emitted type-identity key
        ProfileMember.HasSeparateSign => (ProfileCompare.Not, ProfileKeySlot.None, p.HasSeparateSign),
        ProfileMember.ZonedWidth => (ProfileCompare.Not, ProfileKeySlot.None, p.ZonedWidth),
        ProfileMember.IsBinaryFloat => (ProfileCompare.Not, ProfileKeySlot.None, p.IsBinaryFloat),
        // the gate a refused description names (PicInfo.RefusedByGate): no compiling program holds one, so neither compared nor keyed
        ProfileMember.RefusingGate => (ProfileCompare.Not, ProfileKeySlot.None, p.RefusingGate),
        // how the usage was written and which rules the compilation relaxes: the item described is the same one
        ProfileMember.PointerOfAnyGroup => (ProfileCompare.Not, ProfileKeySlot.None, p.PointerOfAnyGroup),
        ProfileMember.NonstandardUsage => (ProfileCompare.Not, ProfileKeySlot.None, p.NonstandardUsage),
        _ => throw new ArgumentOutOfRangeException(nameof(m), m, "a profile member with no compare, key slot or value"),
    };

    /// <summary>The analyzed profile's segment of <see cref="EssentialCharacteristicsKey"/>: each
    /// <see cref="AnalyzedProfile"/> slot as <c>Name = value</c> inside <c>PicInfo { … }</c>, the form the record's
    /// synthesized <c>ToString</c> prints, which separately compiled programs compare. Rendered under
    /// the invariant culture: <c>StringBuilder.Append(object)</c>, and the nested records'
    /// own <c>ToString</c>, format numbers with the current culture and take no format provider.</summary>
    private static string AnalyzedProfileKey(PicInfo p)
    {
        using var invariant = InvariantCultureScope.Enter();
        var text = new System.Text.StringBuilder("PicInfo { ");
        bool first = true;
        foreach (var m in AnalyzedProfile)
        {
            var (_, slot, value) = ProfileMemberOf(p, m);
            if (slot is ProfileKeySlot.None) continue;
            if (!first) text.Append(", ");
            first = false;
            // The carrier and the initial state are labelled ClrType and DefaultInitializer in the key text, and their KeyText is the value: the key is
            // compared across separately compiled programs (§2023:14.8.2.2), so the spelling must not differ between them.
            text.Append(m switch { ProfileMember.Carrier => "ClrType", ProfileMember.InitialState => "DefaultInitializer", _ => m.ToString() }).Append(" = ");
            if (slot is ProfileKeySlot.Value) text.Append(m is ProfileMember.ObjectRef ? p.ObjectRef?.KeyText : value);
        }
        return text.Append(" }").ToString();
    }

    /// <summary>The SYNCHRONIZED clause's letter in <see cref="EssentialCharacteristicsKey"/>: one per form, because
    /// §2023:8.5.3.1 compares the clauses and <c>SYNC LEFT</c>, <c>SYNC RIGHT</c> and bare <c>SYNC</c> are three of them
    /// (<see cref="SynchronizedPhrase"/>); the run-time key separates them exactly as
    /// <see cref="SameEssentialCharacteristics"/> does.</summary>
    private static char SynchronizedKey(SynchronizedPhrase? phrase) => phrase switch
    {
        null => '-',
        SynchronizedPhrase.Unqualified => 'Y',
        SynchronizedPhrase.Left => 'L',
        SynchronizedPhrase.Right => 'R',
        _ => throw new ArgumentOutOfRangeException(nameof(phrase), phrase, "a SYNCHRONIZED form with no key letter"),
    };

    /// <summary>The type-name of a declaration in either of its two forms, a TYPEDEF template's own name
    /// (§2023:13.18.58: the TYPEDEF clause "declares and names" the type) or the name a TYPE-clause subject
    /// references (<see cref="DataItem.TypeName"/>). Null when the item is neither.</summary>
    private static string? DeclaredTypeName(DataItem d) => d.IsTypedef ? d.CobolName : d.TypeName;

    /// <summary>"…both have the same presence or absence of … the STRONG phrase" (§2023:8.5.3.1): the template's own
    /// STRONG phrase, or the strength a TYPE subject acquired from the template it references.</summary>
    internal static bool DeclaredStrong(DataItem d) => d.IsTypedef ? d.DeclaresStrongType : d.StrongType;

    /// <summary>"…both have the same presence or absence of the EXTERNAL clause …" At level 1 of the type
    /// declaration (§2023:8.5.3.1 ¶1), so the fact read is the TYPE declaration's own EXTERNAL clause
    /// (<see cref="DataItem.IsExternalTypedef"/>), never the referencing record's
    /// (<see cref="DataItem.Written"/>), and on a TYPE subject the one of the declaration it references
    /// (<see cref="DataItem.TypeDeclaration"/>), whether or not the subject may be external: a refused one keeps its type, so no
    /// second message says that its type is another. A record described with no declaration in hand carries the fact in
    /// <see cref="DataItem.ExternalFromType"/> (§2023:13.18.22.4 GR3).</summary>
    private static bool DeclaredExternal(DataItem d) =>
        d.IsTypedef ? d.IsExternalTypedef : d.TypeDeclaration?.IsExternalTypedef ?? d.ExternalFromType;

    /// <summary>The one home of the STRONG / EXTERNAL conjunct of declaration equivalence: the declaration's STRONG phrase and
    /// EXTERNAL clause as they join its type identity, or null at an edition whose equivalence does not compare them
    /// (<see cref="EditionInfo.TypeEquivalenceComparesStrongAndExternal"/>: §2023:8.5.3.1 has the conjunct, §2002:8.5.3 and
    /// §2014:8.5.3 do not). The relation (<see cref="EquivalentDeclarations"/>) compares two of these and the key
    /// (<see cref="TypeIdentityKey(DataItem)"/>) states them for every edition.</summary>
    private static (bool Strong, bool External)? IdentityPhrases(DataItem d, EditionInfo edition) =>
        edition.TypeEquivalenceComparesStrongAndExternal ? (DeclaredStrong(d), DeclaredExternal(d)) : null;

    /// <summary>ISO §2023:8.5.3.1: "Each pair of corresponding elementary items shall have the same ALIGNED, BLANK
    /// WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, SYNCHRONIZED, and USAGE clauses". The clause's own
    /// eight-item list, one conjunct each (§2002:8.5.3 and §2014:8.5.3 list no ALIGNED,
    /// <see cref="EditionInfo.ClauseIdentityComparesAligned"/>); the PICTURE / SIGN / USAGE trio is answered by the analyzed profile
    /// (<see cref="PicInfo"/> is the canonical PICTURE + USAGE + SIGN analysis).</summary>
    private static bool SameEssentialCharacteristics(DataItem x, DataItem y, Comparison within) =>
        DescriptionClauses.AlignedOrDynamicLengthMismatch(x, y, within.Edition) is null   // ALIGNED §2023:13.18.1 (from COBOL-2023); DYNAMIC LENGTH
                                                                              //   §2023:13.18.19 with LIMIT + structure
        && x.BlankWhenZero == y.BlankWhenZero                                 // BLANK WHEN ZERO §2023:13.18.8
        && x.Justified == y.Justified                                         // JUSTIFIED      §2023:13.18.32
        && x.Synchronized == y.Synchronized                                   // SYNCHRONIZED   §2023:13.18.55
        && SameAnalyzedProfile(x, y, within);                                // PICTURE + SIGN + USAGE

    /// <summary>The PICTURE / SIGN / USAGE conjunct, with §2023:8.5.3.1's two exceptions and its "Additionally"
    /// paragraph.
    /// <para>The comparison is member by member over <see cref="AnalyzedProfile"/>, the one list the key reads too:
    /// each <see cref="ProfileCompare.Value"/> member by its own equality, which is what the record's
    /// equality compared; a member the record gains is refused by <c>AnalyzedProfileMembersDriftTests</c> until it is
    /// classified there. Some members are handled apart (<see cref="ProfileCompare.OwnArm"/>, the exceptions below,
    /// and the elided members after them):</para>
    /// <list type="bullet">
    ///   <item><b>Exceptions 1 and 2</b>, "Currency symbols match if and only if the corresponding currency
    ///   strings are the same", and the period / comma picture symbols match only when DECIMAL-POINT IS COMMA is
    ///   in effect for both declarations or for neither. Both are carried by <see cref="PicInfo.Clause"/>, the
    ///   one PICTURE-clause identity (<see cref="PictureClauseIdentity"/>) that the §2023:14.8 / §2023:9.3
    ///   activation and signature comparator reads too, which holds the canonical character-string, the currency
    ///   string, and the DECIMAL-POINT IS COMMA state whenever the picture has a period or comma symbol. The state
    ///   is carried as the symbols' own fact because two items analyzed under different settings differ through
    ///   <see cref="PicInfo.Scale"/> only when a digit position follows the separator, and the rule is about the
    ///   symbols.</item>
    ///   <item><b>The "Additionally" paragraph</b>, "locale specifications in the PICTURE clauses match if and
    ///   only if" both specify the same SIZE phrase and the same external identification, never the
    ///   locale-NAME, so two locale-names bound to one identification match. Carried on
    ///   <see cref="PicInfo.LocaleEdit"/>, whose <see cref="LocaleEditSpec"/> equality is that rule
    ///   (<see cref="LocaleRef.SameIdentificationAs"/>), the predicate the OoConformance arms read too.</item>
    /// </list>
    /// <para><see cref="PicInfo.EditingRules"/> is an <c>IReadOnlyList</c>, for which the record's synthesized
    /// equality uses the default comparer (reference equality) so two separately-analyzed items with identical
    /// PICTURE EDITING phrases would compare unequal and legal source would be refused. It is elided from the
    /// member compare and compared element-wise.</para>
    /// <para>The restricted-pointer members are elided too, and asked what they name. A
    /// restricted program- or function-pointer's USAGE clause names a prototype, and §2023:8.5.3.1's "the same … USAGE
    /// clauses" compares the TO phrase by the prototype it names, its folded externalized name
    /// (<see cref="PointerRestrictions.NamedRestriction(DataItem)"/>; docs/conformance D-RP1), as an elementary
    /// pointer's description reads it (<c>ItemDescriptions.ElementaryClauses</c>), so
    /// <see cref="PicInfo.RestrictedPrototypeName"/>, the word as written, leaves the member compare. Two pointers
    /// restricted to differently named prototypes of one signature are two USAGE clauses; what each may contain, the
    /// signature class (§2023:13.18.60.4 GR25 / GR26), is the SET relation's and never this one's: a class only a compilation
    /// holding the signature can compute would key one declaration two ways across compilations. A restricted
    /// data-pointer is typed by the declaration its type-name
    /// resolves to (GR23), so <see cref="PicInfo.RestrictedTypeName"/> and its resolution
    /// <see cref="PicInfo.RestrictedTypeDecl"/> leave the member compare and the pair is asked
    /// <see cref="SameRestriction(TypeRestriction, TypeRestriction, EditionInfo)"/>, the relation the elementary arm spends. Neither
    /// can stay in the member compare: the name decided what only the type may, and recursing into the declaration
    /// would not terminate for a type whose pointer member is restricted back to it, which
    /// <paramref name="within"/> settles by assuming the declaration pairs under comparison equivalent.</para>
    /// </summary>
    private static bool SameAnalyzedProfile(DataItem a, DataItem b, Comparison within)
    {
        if (a.Pic is not { } x || b.Pic is not { } y) return a.Pic is null && b.Pic is null;
        if (ReferenceEquals(x, y)) return true;
        // CurrencyClass is not compared (ProfileCompare.Not): exception 1 compares currency strings ("Currency symbols match if and only if the
        // corresponding currency strings are the same"), which Clause carries, and SR28 ties a symbol's literal-7 class to the item's USAGE, which
        // the member compare asks. Asked as a member it made the default '$' (no literal-7 at COBOL-2002) differ from a clause's "$" under another symbol.
        foreach (var m in AnalyzedProfile)
            if (ProfileMemberOf(x, m) is (ProfileCompare.Value, _, var xv) && !Equals(xv, ProfileMemberOf(y, m).Value)) return false;
        if ((x.RestrictedTypeName is not null || y.RestrictedTypeName is not null)
            && !SameRestriction(x, y, within)) return false;
        if ((x.RestrictedPrototypeName is not null || y.RestrictedPrototypeName is not null)
            && !string.Equals(PointerRestrictions.NamedRestriction(a), PointerRestrictions.NamedRestriction(b), StringComparison.Ordinal))
            return false;
        return x.EditingRules is null ? y.EditingRules is null
            : y.EditingRules is { } yr && x.EditingRules.SequenceEqual(yr);
    }

    /// <summary>One §2023:8.5.3.1 comparison in flight: what a pair of declarations being compared
    /// carries down to the pointer members it meets. A restricted data-pointer member is typed by its type declaration
    /// (§2023:13.18.60.4 GR23), which may itself hold a pointer restricted back to it, so the declaration pairs being compared
    /// are assumed equivalent (<see cref="Assume"/>) and the walk terminates. (A restricted program- or function-pointer
    /// member is compared by the prototype it names, <see cref="PointerRestrictions.NamedRestriction(DataItem)"/>, which
    /// never recurses.) Created at
    /// each public entry, so no state outlives one question.</summary>
    private sealed class Comparison(EditionInfo edition)
    {
        /// <summary>The edition whose equivalence is asked (<see cref="IdentityPhrases"/>).</summary>
        public EditionInfo Edition { get; } = edition;

        // Allocated on the first pair: most declarations hold no restricted data-pointer.
        private HashSet<(DataItem, DataItem)>? _assumed;

        /// <summary>True when the pair was not assumed before (it is now); false when it is already being compared.</summary>
        public bool Assume(DataItem a, DataItem b) => (_assumed ??= []).Add((a, b));
    }

    // ── Restricted DATA-POINTERS (ISO Annex D.9.2.2; §2023:13.18.60.4 GR23, §2023:8.4.3.11.4 GR2) ─────────────────────
    // Annex D.9.2.2 names the model's two sources outright: a restricted data-pointer arises "1) by specifying a
    // data description entry that contains a usage clause of the form USAGE POINTER TO type-name-1, or 2) by
    // specifying a data-address-identifier (ADDRESS OF identifier-1, where identifier-1 is a strongly typed group
    // item or another restricted data-pointer)". The second source needs no grammar at all, so the strong-type use
    // restrictions (MOVE, CALL, ACCEPT, STRING, REDEFINES, RENAMES, intrinsics) must reach the pointer rules too.
    // Both sources are reduced here to one thing (a TYPE identity) so the consumption screens
    // (§2023:14.9.3.3 SR4/SR5, §2023:14.9.39.3 SR19, §2023:14.8.2.3.2) all ask the same question of the same model.

    /// <summary>The identity of the TYPE a value is restricted to: the type-name the restriction is spelled with
    /// (§2023:13.18.60.4 GR23 states it as <c>type-name-1</c>) together with the type declaration that name resolves
    /// to. <see langword="default"/> - a null <see cref="Name"/>: is unrestricted.
    /// <para>Both are carried because a restriction's spelling and its declaration answer different halves of
    /// §2023:8.5.3.1: the name is the first conjunct of declaration equivalence, and the declaration is the rest of
    /// it. Within one source element a type-name resolves to exactly one declaration (§2023:8.3.2.2 makes the
    /// type-name unique), so the name alone decides; across source elements two declarations may share a name
    /// and differ, which is why the declaration travels with it.</para></summary>
    /// <param name="Name">The type-name the restriction names, or null when unrestricted.</param>
    /// <param name="Declaration">The type declaration the name resolves to, when the model has it: a TYPE
    /// subject's anchor, or the TYPEDEF template <c>ExpandTypesPass.ResolveRestrictedTypes</c> attached. Null when
    /// only the name is known.</param>
    /// <param name="Member">Null for an item described with a TYPE clause (§2023:8.5.3.1's first alternative: the type
    /// is the declaration). The item itself for one described as a subordinate item of a type declaration (the
    /// second alternative: the type is the declaration PLUS the item's relative position and length in it), so
    /// "the type of" a strongly-typed group nested inside a strong record is that group's own and never the whole
    /// record's (§2023:8.4.3.11.4 GR2).</param>
    public readonly record struct TypeRestriction(string? Name, DataItem? Declaration, DataItem? Member = null)
    {
        /// <summary>True when this is a restriction at all (Annex D.9.2.2, an ordinary data-pointer is not).</summary>
        public bool IsRestricted => Name is not null;

        /// <summary>The identity two same-type restrictions share, as one string: the form a universal dispatch's
        /// activation description spells a pointer's restriction in (<c>ItemDescriptions.Restriction</c>), where
        /// the two restrictions come from two independently compiled source elements. "Of the same type" is §2023:8.5.3.1's
        /// relation, which <see cref="SameRestriction(TypeRestriction, TypeRestriction, EditionInfo)"/> asks of the two declarations, so the key is the declaration's
        /// <see cref="TypeIdentityKey(DataItem)"/> (equal keys ⇔ <see cref="SameType"/>): two non-equivalent declarations of one
        /// type-name key apart, and a subordinate member keys with its §2023:8.5.3.1 second-alternative position and length,
        /// so a description never equates a record's address with its subordinate group's. Only a restriction whose
        /// declaration the model does not hold keys by its type-name alone, under the fold
        /// <see cref="SameRestriction(TypeRestriction, TypeRestriction, EditionInfo)"/> compares names with.</summary>
        public string Key() => Name is null ? "*"
            : (Member ?? Declaration) is { } declared ? TypeIdentityKey(declared)
            : CobolNames.Fold(Name);

        /// <inheritdoc/>
        public override string ToString() => Name is null ? "(unrestricted)"
            : Member is null ? Name
            : $"{Member.DisplayName} (a subordinate item of type '{Name}')";
    }

    /// <summary>The type a data-pointer item's value is restricted to: Annex D.9.2.2 source 1, the declared
    /// <c>USAGE POINTER TO type-name-1</c> (§2023:13.18.60.4 GR23). <see langword="default"/> for an ordinary
    /// data-pointer, and for any item that is not a data-pointer at all.</summary>
    public static TypeRestriction PointerRestriction(DataItem item) =>
        item.Pic is { Category: PicCategory.Pointer } pic && pic.RestrictedTypeName is not null
            ? new TypeRestriction(pic.RestrictedTypeName, pic.RestrictedTypeDecl)
            : default;

    /// <summary>True when <paramref name="pointer"/> is a data-pointer restricted to a type "described with the STRONG
    /// phrase" (§2023:14.9.39.3 SR24, the only restriction that bars <c>SET … UP BY / DOWN BY</c>): its
    /// <see cref="PointerRestriction"/> resolved to a declaration that is a STRONG TYPEDEF
    /// (<see cref="DataItem.TypedefStrong"/>) or a strongly-typed subject (<see cref="DataItem.StrongType"/>). A
    /// restriction whose declaration is not in hand (an unresolved type-name, already refused by §2023:13.18.60.3 SR18's
    /// TYPEDEF requirement) is not decided here, never a rejection of what the model cannot prove strong.</summary>
    public static bool IsRestrictedToStrongType(DataItem pointer) =>
        PointerRestriction(pointer) is { IsRestricted: true, Declaration: { } decl } && DeclaredStrong(decl);

    /// <summary>The type an <c>ADDRESS OF identifier-1</c> VALUE is restricted to, Annex D.9.2.2 source 2, whose
    /// normative statement is §2023:8.4.3.11.4 GR2: "If identifier-1 is a strongly-typed group item or a restricted
    /// data-pointer, the data-address-identifier is a restricted data-pointer that is restricted to the type of
    /// identifier-1." <see langword="default"/> when the operand is neither, i.e. the address is unrestricted.
    /// <para>The strong-group arm deliberately uses <see cref="IsStrongGroup"/>, which is true of a group only,
    /// so no leaf subordinate to a strong group has a restricted address, and none may have an address at all:
    /// §2023:8.4.3.11.3 SR2 forbids <c>ADDRESS OF</c> an elementary item subordinate to a strongly-typed group item
    /// (<c>AddressOfOperandScreen</c>), so a strong record's only address is the group's own, the
    /// restricted data-pointer this method returns for it. (Treating a leaf's address as "unrestricted and
    /// legal" would contradict SR2 and let a strong-record leaf be addressed through an
    /// untyped BASED view.)</para>
    /// <para>"THE TYPE OF identifier-1" is the operand's own TYPE, and never what it points to or encloses. A
    /// restricted data-pointer RP is a typed item whose type is the TYPEDEF it was declared with (§2023:13.18.60.3
    /// SR18 admits the restriction only in a type declaration, so RP always carries a TYPE clause: <c>01 RP TYPE
    /// PT</c> with <c>PT IS TYPEDEF USAGE POINTER TO T-REC</c> is of type PT), the address of RP is restricted to
    /// PT, not to T-REC, which is the type of the item RP's VALUE addresses. (Reading the restriction RP carries
    /// would answer "restricted to T-REC", refusing <c>SET PP TO ADDRESS OF RP</c> for a PP restricted to PT and admitting
    /// <c>SET ADDRESS OF BS TO ADDRESS OF RP</c> for a T-REC-typed BS.) And a strongly-typed group NESTED in a strong
    /// record is typed by its position (<see cref="TypedItemType"/>'s <see cref="TypeRestriction.Member"/>), not as
    /// the enclosing record.</para></summary>
    public static TypeRestriction AddressOfRestriction(DataItem operand) =>
        StrongGroupType(operand) is { IsRestricted: true } r ? r
        : PointerRestriction(operand).IsRestricted ? TypedItemType(operand)
        : default;

    /// <summary>"Restricted to the same type" (§2023:14.9.39.3 SR19, §2023:14.8.2.3.2, §2023:14.9.3.3 SR4/SR5): the same
    /// §2023:8.5.3.1 relation every other same-type rule spends (<see cref="SameType"/>), asked of the item or declaration
    /// each restriction names; only a restriction whose declaration the model does not hold is compared by its type-name
    /// alone.</summary>
    public static bool SameRestriction(TypeRestriction a, TypeRestriction b, EditionInfo edition) =>
        a.IsRestricted && b.IsRestricted
        && ((a.Member ?? a.Declaration) is { } typedA && (b.Member ?? b.Declaration) is { } typedB
            ? SameType(typedA, typedB, edition)
            : CobolNames.Same(a.Name, b.Name) && a.Member is null && b.Member is null);

    /// <summary>What is wrong with storing one data-pointer into another, by the restrictions of the
    /// two (<see cref="DataPointerStore"/>).</summary>
    public enum DataPointerStoreFault
    {
        /// <summary>The store conforms.</summary>
        None,
        /// <summary>The receiver is restricted and the sender is not restricted to the same type (SR19, first sentence).</summary>
        ReceiverRestricted,
        /// <summary>The sender is restricted and the receiver is not restricted at all (SR19, third sentence).</summary>
        SenderRestricted,
    }

    /// <summary>The one §2023:14.9.39.3 SR19 verdict over a (receiving, sending) data-pointer pair: "If identifier-5
    /// references a restricted data-pointer, identifier-6 shall be the predefined address NULL or shall reference a data-pointer
    /// restricted to the same type", and, the other way, a restricted identifier-6 needs an identifier-5 restricted to the same
    /// type. A SET Format 7 asks it per receiver (<c>PointerStoreScreen.ScreenPointerReceiverRestriction</c>), and so does a
    /// data-address-identifier argument (<c>PtrBinder.AddressConformanceReason</c>), whose §2023:14.8.2.3.2 rule ("If either is a
    /// restricted pointer, both shall be restricted and of the same type") is the same relation over the formal (receiver) and
    /// the argument (sender). The caller words the fault; TO NULL is admitted by SR19 and never asked.</summary>
    public static DataPointerStoreFault DataPointerStore(TypeRestriction receiver, TypeRestriction sender, EditionInfo edition) =>
        receiver.IsRestricted && !SameRestriction(receiver, sender, edition) ? DataPointerStoreFault.ReceiverRestricted
        : sender.IsRestricted && !receiver.IsRestricted ? DataPointerStoreFault.SenderRestricted
        : DataPointerStoreFault.None;

    /// <summary>Whether two restricted data-pointer items name the same type in their USAGE clauses, inside a declaration being
    /// compared. Each restriction is to a whole type declaration (§2023:13.18.60.4 GR23), so the question is the equivalence of
    /// the two declarations.</summary>
    private static bool SameRestriction(PicInfo a, PicInfo b, Comparison within) =>
        a.RestrictedTypeName is not null && b.RestrictedTypeName is not null
        && CobolNames.Same(a.RestrictedTypeName, b.RestrictedTypeName)
        && (a.RestrictedTypeDecl is not { } declA || b.RestrictedTypeDecl is not { } declB
            // A declaration whose pointer member is restricted back to it asks this pair again: the pair is assumed
            // equivalent while it is being compared (the greatest fixed point), and a difference anywhere answers
            // false for the whole conjunction whatever was assumed on the way.
            || !within.Assume(declA, declB)
            || EquivalentDeclarations(declA, declB, within));

    /// <summary>The type a typed data item is of: §2023:14.9.3.3 SR4's "shall reference a typed data item, and the
    /// data item referenced by data-name-2 shall be restricted to the type of data-name-1", whose antecedent is
    /// typed, strongly or weakly. <see langword="default"/> when the item is untyped. The declaration travels
    /// with the name: the anchor's own subtree is the type declaration.</summary>
    public static TypeRestriction TypedItemType(DataItem item) =>
        TypeAnchor(item) is { } anchor
            ? new TypeRestriction(anchor.TypeName, anchor, ReferenceEquals(anchor, item) ? null : item)
            : default;

    /// <summary>The type a strongly-typed group item IS (§2023:14.9.3.3 SR5's "the type of data-name-1"), or
    /// <see langword="default"/> when the item is not a strongly-typed group. SR4 and SR5 ask about
    /// different things (SR5's antecedent is a strongly-typed group, SR4's only a typed item) so the two keep
    /// distinct accessors (this one and <see cref="TypedItemType"/>); conflating them rejects legal source.</summary>
    public static TypeRestriction StrongGroupType(DataItem item) =>
        IsStrongGroup(item) ? TypedItemType(item) : default;
}
