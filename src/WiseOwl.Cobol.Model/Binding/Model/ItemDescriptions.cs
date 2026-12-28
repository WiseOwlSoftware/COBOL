// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Globalization;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Globalization;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The activation description of a data item, read from the item alone: the clauses the rules of the ISO §2023:9.3.6 match, the
/// §2023:9.3.8.2.3 conformance and the §2023:14.8 conformance compare, of an item, of a slice of one and of a formal parameter, and the reader's
/// phrases for them. What a description needs of the class table, and the description of an argument that is no data item, is
/// <c>ActivationDescriptions</c>'s, which reads this.</summary>
internal static class ItemDescriptions
{
    /// <summary>The description of <paramref name="item"/>, or null when the item has no universal crossing form: a
    /// group with neither a character image, a variable-length carrier nor (strongly typed) a leaf vector, or a
    /// PICTURE-less elementary item. An object reference carries none of the class facts §2023:9.3.6 match rule 6 and the
    /// SET conformance of §2023:14.8.2.3.3 / §2023:14.8.3.3 relate at run time: they are the class table's
    /// (<c>ActivationDescriptions.Of</c>).</summary>
    /// <param name="item">The data item described.</param>
    /// <remarks>The description is the same whichever edition compiles the item: it crosses into elements compiled for others, and the edition of the
    /// statement that compares two of them decides which facts it compares (<see cref="ConformanceClauses.ComparesStrongAndAligned"/>).</remarks>
    public static ActivationDescription? Of(DataItem item)
    {
        bool aligned = item.IsAligned && (item.GroupUsage is GroupUsage.Bit || item.Pic is { Usage: Usage.Bit });
        if (StrongTypeModel.IsStrongGroup(item))
            // §2023:8.5.2.1: "Both the class and the category of a strongly-typed group item are the type-name specified in
            // the TYPE clause": so match rule 3 c) needs the same type-name, and §2023:14.8.2.2 / §2023:14.8.3.2's "both shall be
            // of the same type" is the §2023:8.5.3.1 identity (StrongTypeModel.TypeIdentityKey).
            return item.BoundaryImageCapable || ActivationCrossing.LeafCarried(item)
                ? new ActivationDescription
                {
                    Shape = ActivationShape.StrongGroup,
                    Category = "type:" + CobolNames.Fold(StrongTypeModel.TypedItemType(item).Name ?? ""),
                    StrongType = StrongTypeModel.TypeIdentityKey(item),
                    Positions = item.OccurrenceImageCapable ? item.ImageWidth : 0,
                }
                : null;
        // A bit / national group is "treated as an elementary item" at the activation boundary (§2023:14.8.2.1 / §2023:14.8.3.1
        // NOTE), of class and category boolean / national (§2023:8.5.2.1), and "treated as though it were an elementary data
        // item of usage bit … described with PICTURE 1(m)" / "of usage national … described with PICTURE N(m)"
        // (§2023:13.18.29.4 GR1b / GR2 b)), so match rule 3 e) compares that picture: a national group matches an
        // elementary PIC N(m) USAGE NATIONAL of its length and no national group of another length
        // (the typed lane's answer, §2023:14.8.2.3.2 "Additionally" b) / c); a description without clauses would make the
        // universal lane refuse the first pair and match the second).
        if (item.IsAsIfElementary)
        {
            var asIf = item.AsIfPic!;
            string symbol = item.GroupUsage is GroupUsage.Bit ? "1" : "N";
            var picture = PictureClauseIdentity.Of(string.Concat(Enumerable.Repeat(symbol, asIf.Length)), '$', "$",
                decimalPointIsComma: false);
            return new ActivationDescription
            {
                Shape = ActivationShape.AsIfElementaryGroup,
                Category = item.GroupUsage is GroupUsage.Bit ? ActivationCategory.Boolean : ActivationCategory.National,
                Usage = item.GroupUsage is GroupUsage.Bit ? nameof(Usage.Bit) : nameof(Usage.National),
                Clauses = ClausesOf(item, asIf, picture.Key, Invariant(asIf.Length)),
                ClausePhrases = PhrasesOf(item, asIf, picture.Phrases(), aligned),
                Aligned = aligned,
                AnyLengthClauses = ClausesAtAnyLength(item, asIf, symbol),
                Positions = asIf.Length,
                Table16 = Table16Operand.Of(item).Heading,
            };
        }
        // The category question "is this a group item?" (ItemCategory.IsGroupItem), never the structural IsGroup: a
        // level-66 THROUGH alias has no subordinate entries and carries a composed alphanumeric PICTURE for its carrier,
        // yet §2023:13.18.45.4 GR2 makes it "an alphanumeric group item", so it is described, matched and conformed as one
        // (its atoms are the elementary items it includes, VariableLengthCompatibility.GroupAtoms).
        if (ItemCategory.IsGroupItem(item))
        {
            // §2023:8.5.2.1: "an alphanumeric group item has class and category alphanumeric". A group carries none of the
            // §2023:9.3.6 3) e) clauses, so its Clauses are empty: two groups match whatever their sizes, and a group never
            // matches an elementary item (whose PICTURE is a clause the group lacks).
            if (item.CurrentExtentImageCapable)
                return new ActivationDescription
                {
                    Shape = ActivationShape.VariableLengthGroup,
                    Category = ActivationCategory.Alphanumeric,
                    Atoms = VariableLengthCompatibility.GroupAtoms(item),
                    StrongType = WeakTypeIdentity(item),
                };
            return item.OccurrenceImageCapable
                ? new ActivationDescription
                {
                    Shape = ActivationShape.AlphanumericGroup,
                    Category = ActivationCategory.Alphanumeric,
                    Positions = item.ImageWidth,
                    Atoms = VariableLengthCompatibility.GroupAtoms(item),
                    StrongType = WeakTypeIdentity(item),
                }
                : null;
        }
        if (item.Pic is not { } p) return null;
        if (p.Category is PicCategory.ObjectReference) return OfObjectReference(p.ObjectRef ?? ObjectRefDescriptor.Universal);
        var (clauses, phrases) = ElementaryClauses(item, aligned);
        return new ActivationDescription
        {
            Shape = ActivationShape.Elementary,
            // §2023:8.5.2.1 Table 2's category name (match rule 3 c)'s coarse half; the PICTURE identity in
            // ElementaryClauses separates every finer distinction), in the compiler's one spelling.
            Category = ItemCategory.CategoryName(p),
            // COMP and BINARY are one usage here (UsageFamilies.Representation); the phrases are the clause identity's.
            Usage = UsageFamilies.Representation(p.Usage).ToString(),
            Clauses = clauses,
            ClausePhrases = phrases,
            Aligned = aligned,
            ContentRestriction = ContentRestrictionOf(item, p, clauses),
            PointerType = PointerTypeOf(item, p, clauses),
            AnyLength = item.IsAnyLength,
            AnyLengthClauses = AnyLengthClausesOf(item),
            Positions = RefModPlace.MaximumPositions(item) ?? p.Length,
            PositionsAreMaximum = RefModPlace.MaximumPositions(item) is not null,
            LocaleExternal = p.LocaleEdit?.Locale.Named?.External,
            LocaleFromLiteral = p.LocaleEdit?.Locale.Named?.FromLiteral ?? false,
            Table16 = Table16Operand.Of(item).Heading,
            BinaryWidth = Table16Operand.IsBinaryWidth(item),
        };
    }

    /// <summary>The description of an object reference described with <paramref name="d"/>, without the class facts a class table adds
    /// (<c>ActivationDescriptions.OfObjectReference</c>).</summary>
    internal static ActivationDescription OfObjectReference(ObjectRefDescriptor d) => new()
    {
        Shape = ActivationShape.ObjectReference,
        Category = ActivationCategory.Object,
        ObjectKind = d.RuntimeKind,
        // The containing class of an ACTIVE-CLASS description is not part of its identity (§2023:9.3.8.2.3 GR2
        // d)); the SET table reads it from the class facts (ObjectClasses' first entry).
        // A reader with no class table (the signature identity of a prototype, which hashes this
        // text) spells the identity the description was resolved to, as the table does.
        ObjectName = d.IsActiveClass || (d.Identity ?? d.Name) is not { } named ? null : CobolNames.Fold(named),
        Factory = d.Factory,
        Only = d.Only,
        ObjectNameIsParameter = d.Formal,
    };

    /// <summary>One parameter's or returning item's part of a method resolution signature (§2023:9.3.5.3 6), §2014:9.3.5.2 6)): the clauses the
    /// item is described with, as the §2023:9.3.6 match compares them. A group carries none of them, so every group of one category has
    /// one text, whatever its size, and never the text of an elementary item; an object reference has its USAGE clause's class or
    /// interface, FACTORY and ONLY. An item with no crossing form is told apart by its category alone. An external locale identification is written without regard to
    /// case, because an external-locale-name and a literal value of one spelling are the same one (<see cref="LocaleIdentification.SameExternalIdentification"/>); two literal values that
    /// differ in case alone are not, and the conformance of the two methods refuses that pair.</summary>
    public static string SignatureOf(DataItem item, EditionInfo edition) => Of(item) switch
    {
        null => "?",
        { Shape: ActivationShape.ObjectReference } o => $"object {o.ObjectKind} {o.ObjectName} {(o.Factory ? "factory" : "")} {(o.Only ? "only" : "")}",
        var d => $"{d.Category} {(edition.ClauseIdentityComparesAligned ? d.Clauses : TypeIdentityText.Common(d.Clauses))} {(d.Aligned && edition.ClauseIdentityComparesAligned ? "aligned" : "")} {(d.AnyLength ? "any" : "")} "
            + (d.LocaleExternal is { } locale ? CobolNames.Fold(locale) : ""),
    };

    /// <summary>The type identity of a WEAKLY-typed group: one described with a TYPE clause, or subordinate to one, whose type
    /// declaration is not strong (<see cref="StrongTypeModel.TypeIdentityKey(DataItem)"/>), null for an untyped
    /// group. The sentences that need only one side strongly typed ("If either the formal parameter or the corresponding argument is
    /// a strongly-typed group item, both shall be of the same type", §2002:14.7.1.1; the returning items', §2002:14.7.2.1; a MOVE
    /// into a strongly-typed group, §2002:14.8.24.2 SR2) ask it of the other side: below COBOL-2023 a weak declaration and a STRONG
    /// one of one type-name and layout are equivalent (§2002:8.5.3, §2014:8.5.3), so the weak item is of the strong one's type.
    /// A COBOL-2023 rule compares the STRONG phrase (§2023:8.5.3.1), under which it never equals a strongly-typed group's.</summary>
    internal static string? WeakTypeIdentity(DataItem item) =>
        item.Renames is null && StrongTypeModel.TypeAnchor(item) is not null ? StrongTypeModel.TypeIdentityKey(item) : null;

    /// <summary>The description of <paramref name="item"/> as the conformance between two interfaces compares it (ISO
    /// §2023:9.3.8.2.3, §2002:9.3.7.1.2): "An alphanumeric group item that is not strongly typed is, for the purpose of
    /// conformance checking, considered to be equivalent to an elementary alphanumeric data item of the same length", so a
    /// fixed-length alphanumeric group is described as the elementary <c>PIC X(n) USAGE DISPLAY</c> item of its length,
    /// with none of the other clauses rules 3 / 6 list, and every other item as <see cref="Of"/> describes it. A
    /// strongly-typed group (rule 7) and a variable-length group (the clause's last sentence, §2023:8.5.1.12) keep their own
    /// descriptions. Only the §2023:9.3.8.2.3 askers read it (<c>OoConformance.MethodConformanceMismatches</c>: an override,
    /// IMPLEMENTS, interface to interface): the §2023:9.3.6 match keeps the group distinct from every elementary item (3 e)),
    /// and the "same description" askers (§2023:13.7.3 SR2, §2023:8.4.3.9.3 SR7) state no such equivalence.</summary>
    public static ActivationDescription? OfInterfaceConformance(DataItem item)
    {
        var described = Of(item);
        if (described is not { Shape: ActivationShape.AlphanumericGroup }) return described;
        return AsElementary(item, described.Positions, ActivationShape.AsIfElementaryGroup);
    }

    /// <summary>The elementary item <c>PIC X(<paramref name="length"/>) USAGE DISPLAY</c> with none of the other clauses, which an alphanumeric group
    /// of that length is equivalent to (§2023:9.3.8.2.3).</summary>
    internal static ActivationDescription AsElementary(DataItem item, int length, ActivationShape shape)
    {
        var asIf = new PicInfo(PicCategory.Alphanumeric, Usage.Display, length, Digits: 0, Scale: 0, Signed: false);
        var picture = PictureClauseIdentity.Of(new string('X', length), '$', "$", decimalPointIsComma: false);
        return new ActivationDescription
        {
            Shape = shape,
            Category = ActivationCategory.Alphanumeric,
            Usage = nameof(Usage.Display),
            Clauses = ClausesOf(item, asIf, picture.Key, Invariant(length)),
            ClausePhrases = PhrasesOf(item, asIf, picture.Phrases(), aligned: false),
            AnyLengthClauses = ClausesAtAnyLength(item, asIf, "X"),
            Positions = length,
        };
    }

    /// <summary>Whether two conforming methods of one name can have different method resolution signatures at <paramref name="item"/>, a parameter or a
    /// returning item that is no object reference, and which of the two forms it has: the one statement of it, read by the method ABI
    /// (<see cref="OoMethodSymbol.TakesInvocation"/>) and by the match with the other form (<see cref="OfOtherKind"/>). The conformance between interfaces asks both
    /// items for every clause the signature consists of (§2023:9.3.8.2.3 rules 3 and 6; §2023:9.3.5.3 6)) and rules 1 and 8 for the passing mode and the OPTIONAL
    /// phrase, so one difference is left: "An alphanumeric group item that is not strongly typed is, for the purpose of conformance checking, considered to be equivalent
    /// to an elementary alphanumeric data item of the same length". The answer is <see cref="MethodInvocation.GroupKind"/> for such a group,
    /// <see cref="MethodInvocation.ElementaryKind"/> for an elementary item described exactly as the one it is equivalent to, and
    /// <see cref="MethodInvocation.OnlyKind"/> for every other item, an item described with the DYNAMIC LENGTH or the ANY LENGTH clause among them, which is equivalent to a
    /// group of no length. It is a fact of the method ABI, so it is the same at every edition.</summary>
    public static char KindOf(DataItem item)
    {
        if (Of(item) is not { } described) return MethodInvocation.OnlyKind;
        if (described.Shape is ActivationShape.AlphanumericGroup) return MethodInvocation.GroupKind;
        return described is { Shape: ActivationShape.Elementary, PositionsAreMaximum: false } && !item.Justified
            && described.Clauses == AsElementary(item, described.Positions, ActivationShape.Elementary).Clauses
            ? MethodInvocation.ElementaryKind : MethodInvocation.OnlyKind;
    }

    /// <summary>The parameter of the other kind (<see cref="KindOf"/>) a conforming method of the name can have where <paramref name="formal"/> stands, for the
    /// §2023:9.3.6 match of an argument with it, or null when every conforming method describes it alike.</summary>
    public static ActivationDescription? OfOtherKind(OoFormal formal)
    {
        if (formal.ByValue || Of(formal.Item) is not { } described) return null;
        return KindOf(formal.Item) switch
        {
            MethodInvocation.GroupKind => With(AsElementary(formal.Item, described.Positions, ActivationShape.Elementary) with { Table16 = Table16Category.Alphanumeric },
                formal.Optional, byValue: false),
            MethodInvocation.ElementaryKind => With(new ActivationDescription { Shape = ActivationShape.AlphanumericGroup, Category = ActivationCategory.Alphanumeric,
                Positions = described.Positions }, formal.Optional, byValue: false),
            _ => null,
        };
    }

    /// <summary>The description of a reference-modified operand, the unique data item ISO §2023:8.4.3.3.4 GR5 creates, which
    /// GR6 makes "an elementary data item without the JUSTIFIED clause" of identifier-1's class, category and usage
    /// (alphanumeric- and national-edited, numeric and numeric-edited read as alphanumeric or national; alphabetic and
    /// boolean kept, the one GR6 reader, <see cref="ItemCategory.CategoryName(Place)"/>). It is described as the elementary item of
    /// that category, usage and length is (docs/conformance D-RM1): the symbol of the category once a position, and none of the other
    /// clauses §2023:14.8.2.3.2 lists. Its length is stated apart from the clauses (<see cref="ActivationDescription.Slice"/>), because at
    /// run time it is the evaluated length (GR5 c)), which the activating site sets. At compile time it is the length when that is static
    /// (<see cref="RefModPlace.StaticLength"/>), otherwise the slice's maximum extent, identifier-1's positions from a
    /// static leftmost position on, or all of them, the measure §2023:14.8.2.2 gives the other argument whose length moves
    /// at run time, "the maximum length is used" for an occurs-depending group; it answers rule 1 of an alphanumeric group formal and is
    /// known to be the length of no elementary one. identifier-1's positions are the one readers' (<see cref="RefModPlace.StaticInnerPositions"/> for the
    /// exact length, <see cref="RefModPlace.MaximumInnerPositions"/> for the bound), so a slice of an alphanumeric group,
    /// whose length is static, is measured too, and so is a slice of an item whose own length is a run-time value: a
    /// DYNAMIC LENGTH item's slice by its §2023:8.5.1.10.1 maximum size, an ANY LENGTH item's by the carrier's ceiling, which
    /// every group formal fits (§2023:13.18.2.4 GR1b, its length is the argument's).</summary>
    public static ActivationDescription OfReferenceModification(RefModPlace r)
    {
        int? length = r.StaticLength(r.StaticInnerPositions);
        int positions = length ?? MaximumExtent(r);
        // An alphanumeric group has usage display (§2002:8.4.2.3.3 GR6 d)).
        var asIf = new PicInfo(r.Category, r.Inner.Item.OperandPic?.Usage ?? Usage.Display, positions, Digits: 0, Scale: 0, Signed: false);
        string category = ItemCategory.CategoryName(r)!;
        string symbol = r.Category switch
        {
            PicCategory.National => "N",
            PicCategory.Boolean => "1",
            _ => category == "alphabetic" ? "A" : "X",
        };
        return new()
        {
            Shape = ActivationShape.Elementary,
            Slice = true,
            PositionsAreMaximum = length is null,
            Category = category,
            Usage = UsageFamilies.Representation(asIf.Usage).ToString(),
            AnyLengthClauses = ClausesAtAnyLength(null, asIf, symbol),
            ClausePhrases = PhrasesOf(null, asIf, [], aligned: false),
            Positions = positions,
            // GR6's category, with the alphabetic rider the one ref-mod Table-16 reader keeps.
            Table16 = Table16Operand.Of(r).Heading,
        };
    }

    /// <summary>The most positions a slice whose length is a run-time value can have: identifier-1's
    /// <see cref="RefModPlace.MaximumInnerPositions"/> from a static leftmost position to the end (§2023:8.4.3.3.4 GR5b) /
    /// c)), or all of them when the leftmost position is a run-time value too.</summary>
    internal static int MaximumExtent(RefModPlace r)
    {
        int size = r.MaximumInnerPositions;
        return r.Start is PositionConstant { Value: >= 1 } left && left.Value <= size ? size - (int)left.Value + 1 : size;
    }

    /// <summary>No CONFORMANCE question is asked of a refused description. Every conformance rule of ISO §2023:14.8 and §2023:9.3.8.2.3
    /// compares the clauses two items are described with, and an item the compiler refused (<see cref="RecordTree.HasRefusedDescription"/>: itself,
    /// or an entry subordinate to it) has a recovery profile in place of a clause its program wrote. A pair with such a side therefore conforms
    /// for the compile-time lanes: the refusal at the entry is the one diagnostic. Every lane asks this before it describes
    /// either side.</summary>
    public static bool EitherRefused(DataItem? first, DataItem? second) =>
        first is not null && RecordTree.HasRefusedDescription(first) || second is not null && RecordTree.HasRefusedDescription(second)
        || first is not null && second is not null && (LengthUndecided(first, second) || ClassUndecided(first, second));

    /// <summary>Two items of one category, one with a refused ANY LENGTH or DYNAMIC LENGTH clause: what separates them is a length the program did
    /// not give. A difference of category is told all the same.</summary>
    internal static bool LengthUndecided(DataItem first, DataItem second) =>
        (first.LengthClauseRefused || second.LengthClauseRefused)
        && first.Pic is { } p && second.Pic is { } q && ItemCategory.CategoryName(p) == ItemCategory.CategoryName(q);

    /// <summary>Two object references, one of a class or interface whose name was refused. An object reference and an item of another class
    /// are told apart all the same.</summary>
    internal static bool ClassUndecided(DataItem first, DataItem second) =>
        first.Pic is { Category: PicCategory.ObjectReference } p && second.Pic is { Category: PicCategory.ObjectReference } q
        && (p.ObjectRef is { NameRefused: true } || q.ObjectRef is { NameRefused: true });

    /// <summary>Why <paramref name="item"/> has no description (<see cref="Of"/> answered null), for the refusal of a
    /// bind-time lane that asks a relation of it: a group with no crossing form names its Tier-C leaf
    /// (<see cref="ImagelessGroup.Reason(DataItem, string)"/>), any other item its missing PICTURE clause.
    /// <paramref name="role"/> names the side of the pair the item is (<c>argument</c>, <c>formal parameter</c>,
    /// <c>returning item</c>, <c>receiving item</c>).</summary>
    public static string NoDescriptionReason(DataItem item, string role) =>
        item.IsGroup ? ImagelessGroup.Reason(item, role + " group") : $"the {role} has no PICTURE description";

    /// <summary>What a class-pointer item may contain (<see cref="ActivationDescription.ContentRestriction"/>, the SET
    /// relation's restriction): a data-pointer's type identity, which is its USAGE clause's <paramref name="clauses"/> too;
    /// a program- or function-pointer's signature class (<see cref="PointerRestrictions.SignatureRestriction"/>); empty for
    /// an item that is not of class pointer.</summary>
    internal static string ContentRestrictionOf(DataItem item, PicInfo p, string clauses) => p.Category switch
    {
        PicCategory.Pointer => clauses,
        PicCategory.ProgramPointer or PicCategory.FunctionPointer =>
            PointerRestrictions.SignatureRestriction(item) ?? ActivationDescription.Unrestricted,
        _ => "",
    };

    /// <summary>The §2023:8.5.3.1 type identity of a restricted class-pointer item that is typed: the key of the type
    /// declaration its TYPE clause references (<see cref="StrongTypeModel.TypedItemType"/>), which §2023:14.8.2.3.2's "of the
    /// same type" compares (<see cref="ActivationDescription.PointerType"/>). Null for an untyped item, an
    /// unrestricted pointer and an item of another class.</summary>
    internal static string? PointerTypeOf(DataItem item, PicInfo p, string clauses) =>
        p.Category is PicCategory.Pointer or PicCategory.ProgramPointer or PicCategory.FunctionPointer
        && clauses != ActivationDescription.Unrestricted
        && StrongTypeModel.TypedItemType(item) is { IsRestricted: true } type
            ? type.Key()
            : null;

    /// <summary>A class pointer's USAGE clause as its entry spells it, with its TO phrase (<paramref name="to"/>, null
    /// for an unrestricted pointer): the reader's half of <see cref="Restriction"/> and
    /// <see cref="PointerRestrictions.NamedRestriction(DataItem)"/>, which are identities, not spellings.</summary>
    internal static string PointerPhrase(Usage usage, string? to) =>
        $"USAGE {UsageFamilies.UsageWord(usage)}{(to is null ? "" : " " + to)}";

    /// <summary>The TO phrase of a data-pointer restricted to <paramref name="type"/> as a reader spells it (the
    /// type-name, and for a subordinate item of a type declaration that item) or null when it is unrestricted.</summary>
    internal static string? TypePhrase(StrongTypeModel.TypeRestriction type) => type.IsRestricted ? "TO " + type : null;

    /// <summary>A data-pointer's restriction (§2023:14.8.2.3.2's class-pointer paragraph: "if either is a restricted
    /// pointer, both shall be restricted and of the same type"): the whole TYPE identity it is restricted to,
    /// <see cref="StrongTypeModel.TypeRestriction.Key"/>, the §2023:8.5.3.1 identity of the declaration (so two
    /// non-equivalent declarations of one type-name in two source elements are two restrictions), and for the address
    /// of a strongly-typed group subordinate to a type declaration its position and length (§2023:8.4.3.11.4 GR2 "restricted to the
    /// type of identifier-1"), so that address never matches a formal restricted to the whole
    /// record's type. A program- or function-pointer's USAGE clause names its prototype
    /// (<see cref="PointerRestrictions.NamedRestriction(DataItem)"/>), and what it may contain is the prototype's signature
    /// class (<see cref="PointerRestrictions.SignatureRestriction"/>).</summary>
    internal static string Restriction(StrongTypeModel.TypeRestriction type) =>
        type.IsRestricted ? "TO " + type.Key() : ActivationDescription.Unrestricted;

    internal static ActivationDescription With(ActivationDescription d, bool optional, bool byValue) =>
        d with { Optional = optional, ByValue = byValue };

    /// <summary>ISO §2023:9.3.6 match rule 3 e)'s identity of an elementary item: "the same ALIGNED, ANY LENGTH, BLANK
    /// WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses", the ALIGNED clause apart
    /// (<see cref="ActivationDescription.Aligned"/>, which not every edition compares), with 3 e) 1. (currency strings) and 2.
    /// (DECIMAL-POINT IS COMMA) carried by the PICTURE clause's one identity (<see cref="PictureClauseIdentity"/>) and
    /// 3. a. (the LOCALE phrase's SIZE) here, 3. b. (its external identification) in
    /// <see cref="ActivationDescription.LocaleExternal"/>. Every relation reads these facts here and nowhere else (the
    /// <c>DataItem</c> compares none of them a second time), so the §2023:9.3.6 match and the
    /// pair-mode identity agree: held by
    /// <c>PictureClauseIdentityDriftTests.ActivationMatch_AgreesWithThePairModeRelation_OverEveryElementaryPair</c>. A
    /// class pointer's USAGE clause carries its TO phrase, by what it names: a data-pointer's type identity, a program- or
    /// function-pointer's prototype.</summary>
    public static (string Clauses, string[] Phrases) ElementaryClauses(DataItem item, bool aligned = false)
    {
        var p = item.Pic!;
        if (p.Category is PicCategory.Pointer)
        {
            var type = StrongTypeModel.PointerRestriction(item);
            return (Restriction(type), [PointerPhrase(p.Usage, TypePhrase(type))]);
        }
        if (p.Category is PicCategory.ProgramPointer or PicCategory.FunctionPointer)
            return (PointerRestrictions.NamedRestriction(item) ?? ActivationDescription.Unrestricted,
                [PointerPhrase(p.Usage, p.RestrictedPrototypeName is { } prototype ? "TO " + prototype : null)]);
        string[] phrases = PhrasesOf(item, p, p.Clause?.Phrases() ?? [], aligned);
        // An ANY LENGTH item's one-symbol picture has no length of its own (§2023:13.18.2.3 SR1).
        return item.IsAnyLength
            ? (ClausesAtAnyLength(item, p, p.Clause?.CharacterString ?? ""), phrases)
            : (ClausesOf(item, p, p.Clause?.Key ?? "", Invariant(p.Length)), phrases);
    }

    internal static string Invariant(int n) => n.ToString(CultureInfo.InvariantCulture);

    /// <summary><see cref="ActivationDescription.AnyLengthClauses"/>: the <see cref="ElementaryClauses"/> of
    /// <paramref name="item"/> as if it were described with the ANY LENGTH clause (§2023:13.18.2.3 SR1's one-symbol PICTURE,
    /// the symbol its expanded character-string repeats, and no length) so that §2023:14.8.2.3.2 "Additionally" d)'s "its
    /// length is considered to match" relaxes the length and nothing else. Null for a PICTURE that repeats no single
    /// symbol, or that carries a currency string, a DECIMAL-POINT IS COMMA state or an EDITING phrase (a one-symbol
    /// ANY LENGTH picture carries none), and for every item without a PICTURE clause.</summary>
    internal static string? AnyLengthClausesOf(DataItem item) =>
        !item.IsAnyLength && item.Pic is { Clause: { CharacterString: { Length: > 0 } cs } clause, LocaleEdit: null } pic
        && clause is { CurrencyString: null, DecimalPointIsComma: null, Editing: null } && cs.All(c => c == cs[0])
            ? ClausesAtAnyLength(item, pic, cs[..1])
            : null;

    internal static string ClausesAtAnyLength(DataItem? item, PicInfo p, string symbol) => ClausesOf(item, p, "*" + symbol, "*");

    /// <summary>The one spelling of ISO §2023:9.3.6 match rule 3 e)'s clause identity of <paramref name="item"/> described
    /// by <paramref name="p"/> (its own PICTURE, or a bit / national group's as-if one), given the PICTURE and LENGTH
    /// texts. Invariant culture throughout: the key is compiled into the program and compared ordinally with a key
    /// another compilation built, and a negative <see cref="PicInfo.Scale"/> (<c>PIC 99P</c>) would print U+2212 under a
    /// culture such as sv-SE.</summary>
    internal static string ClausesOf(DataItem? item, PicInfo p, string picture, string length)
    {
        string locale = p.LocaleEdit is { } le
            ? string.Create(CultureInfo.InvariantCulture, $"|LOCALE {(le.Locale.IsCurrent ? "-" : "N")} SIZE {le.Size} {le.Picture}") : "";
        string dynamic = item is { IsDynamicLength: true }
            ? string.Create(CultureInfo.InvariantCulture, $"|DYNAMIC LENGTH {item.DynMaxSize} {DynamicLengthStructure.KeyOf(item.DynStructure)}") : "";
        return string.Create(CultureInfo.InvariantCulture,
            $"USAGE {UsageSpecification.Of(p).Key}|SIGN {(p.Signed ? "S" : "U")} {p.SignKind}|DIGITS {p.Digits}.{p.Scale}|LENGTH {length}"
            + $"|{(item is { BlankWhenZero: true } ? "BLANK WHEN ZERO" : "-")}|{(item is { Justified: true } ? "JUSTIFIED" : "-")}"
            + $"{dynamic}|PICTURE {picture}{locale}");
    }

    /// <summary>The reader's spelling of the clauses <see cref="ClausesOf"/> keys, one phrase per clause
    /// (<see cref="ActivationDescription.ClausePhrases"/>): the PICTURE clause's phrases (<paramref name="picture"/>,
    /// <see cref="PictureClauseIdentity.Phrases"/>), then ANY LENGTH, USAGE, a SIGN clause that is not the default
    /// trailing embedded sign, BLANK WHEN ZERO, JUSTIFIED, ALIGNED, DYNAMIC LENGTH and the PICTURE clause's LOCALE
    /// phrase, every clause the key holds and an ALIGNED clause (<paramref name="aligned"/>), so two descriptions whose keys differ name the clause they differ in. Two
    /// facts are named by presence only: an EDITING phrase's rules and a LOCALE phrase's own picture, so a pair that
    /// differs only there names no clause and its refusal cites the rule alone. Built beside the key from the same
    /// item, never parsed back out of it.</summary>
    internal static string[] PhrasesOf(DataItem? item, PicInfo p, IEnumerable<string> picture, bool aligned)
    {
        List<string> phrases = [.. picture];
        if (item is { IsAnyLength: true }) phrases.Add("ANY LENGTH");
        phrases.Add("USAGE " + UsageFamilies.UsageWord(p.Usage) + UsageSpecification.Of(p).PhraseWords);
        if (p.Signed && SignPhrase(p.SignKind) is { } sign) phrases.Add(sign);
        if (item is { BlankWhenZero: true }) phrases.Add("BLANK WHEN ZERO");
        if (item is { Justified: true }) phrases.Add("JUSTIFIED");
        if (aligned) phrases.Add("ALIGNED");
        if (item is { IsDynamicLength: true })
            phrases.Add("DYNAMIC LENGTH" + (item.DynStructure?.Name is { } structure ? " " + structure : "")
                + (item.DynMaxSize != CobolDynString.MaxLength ? " LIMIT " + Invariant(item.DynMaxSize) : ""));
        if (p.LocaleEdit is { } le)
            phrases.Add(string.Create(CultureInfo.InvariantCulture,
                $"LOCALE{(le.Locale.Named is { } named ? " " + named.External : "")} SIZE {le.Size}"));
        return [.. phrases];
    }

    /// <summary>The SIGN clause a signed item's <see cref="PicInfo.SignKind"/> was analyzed from
    /// (<see cref="PicInfo.SignKindFor"/>), or null for the default trailing embedded sign and a binary or
    /// packed sign, which no SIGN clause states.</summary>
    internal static string? SignPhrase(NumericSign signKind) => signKind switch
    {
        NumericSign.LeadingSeparate => "SIGN LEADING SEPARATE",
        NumericSign.TrailingSeparate => "SIGN TRAILING SEPARATE",
        NumericSign.LeadingOverpunch => "SIGN LEADING",
        _ => null,   // TrailingOverpunch, BinaryMinus
    };

    /// <summary>The key of an object reference's description: the kind, the folded class-name or interface-name, and the FACTORY and ONLY phrases (§2023:9.3.8.2.3 GR2; an ACTIVE-CLASS description its
    /// FACTORY phrase alone).</summary>
    public static string ObjectKey(ActivationDescription d) => "OBJECT " + (d.ObjectNameIsParameter ? "PARAMETER " : "") + d.ObjectKind switch
    {
        ObjectReferenceKind.Interface => "INTERFACE " + CobolNames.Fold(d.ObjectName ?? ""),
        ObjectReferenceKind.ObjectClass => "CLASS " + CobolNames.Fold(d.ObjectName ?? "")
            + (d.Factory ? " FACTORY" : "") + (d.Only ? " ONLY" : ""),
        ObjectReferenceKind.ActiveClass => "ACTIVE-CLASS" + (d.Factory ? " FACTORY" : ""),
        var kind => kind.ToString(),
    };
}
