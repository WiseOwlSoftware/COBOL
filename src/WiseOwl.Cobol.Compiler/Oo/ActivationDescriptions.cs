// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Globalization;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>
/// ⛔ THE ONE BUILDER OF <see cref="ActivationDescription"/>: the description of an operand
/// crossing a UNIVERSAL object-reference dispatch, built from its data description entry for both sides — the caller's
/// argument and RETURNING item (<c>UniversalInvokeBinder.OoBindUniversalInvoke</c>) and the method's formals and returning item
/// (<c>OoEmitter.CobolInvokeCase</c>) — so the two descriptions a run-time relation compares were derived by the
/// same code. The relations themselves (§2023:9.3.6 MATCH, §2023:14.8.2 / §2023:14.8.3 CONFORMANCE) are
/// <see cref="ActivationMatch"/>, <see cref="ArgumentConformance"/> and <see cref="ReturningConformance"/>, in the runtime.
/// <para>It is no string compared for equality, which could not express
/// either relation: a group keyed like a <c>PIC X(n)</c> of its width would match one (§2023:9.3.6 3 e) says it does not), a
/// smaller formal group would not match a larger argument (§2023:14.8.2.2 SR1 admits it), a national, boolean or
/// numeric-edited operand would have no key at all and be refused at bind (COBOL0866), and an ACTIVE-CLASS formal would be keyed
/// by its containing class where §2023:9.3.6 3 d) 4. asks a question of the argument's run-time object.</para>
/// </summary>
public static class ActivationDescriptions
{
    /// <summary>The description of <paramref name="item"/>, or null when the item has no universal crossing form — a
    /// group with neither a character image, a variable-length carrier nor (strongly typed) a leaf vector, or a
    /// PICTURE-less elementary item. An object reference carries its class facts from <paramref name="classes"/>, the
    /// group's class table (<see cref="ObjectReferenceFacts.SetOperand"/>), which §2023:9.3.6 match rule 6 and the
    /// SET conformance of §2023:14.8.2.3.3 / §2023:14.8.3.3 relate at run time; with no table it carries none.</summary>
    /// <param name="item">The data item described.</param>
    /// <param name="classes">The group's class table, null for a reader that asks no class fact.</param>
    /// <remarks>⛔ THE DESCRIPTION IS THE SAME WHICHEVER EDITION COMPILES THE ITEM: it crosses into elements compiled for others, and the edition of the
    /// statement that compares two of them decides which facts it compares (<see cref="ConformanceClauses.ComparesStrongAndAligned"/>).</remarks>
    public static ActivationDescription? Of(DataItem item, OoClassTable? classes)
    {
        bool aligned = item.IsAligned && (item.GroupUsage is GroupUsage.Bit || item.Pic is { Usage: Usage.Bit });
        if (StrongTypeModel.IsStrongGroup(item))
            // §2023:8.5.2.1: "Both the class and the category of a strongly-typed group item are the type-name specified in
            // the TYPE clause" — so match rule 3 c) needs the same type-name, and §2023:14.8.2.2 / §2023:14.8.3.2's "both shall be
            // of the same type" is the §2023:8.5.3.1 identity (StrongTypeModel.TypeIdentityKey).
            return item.IsImageCapable || item.CurrentExtentImageCapable || ActivationCrossing.LeafCarried(item)
                ? new ActivationDescription
                {
                    Shape = ActivationShape.StrongGroup,
                    Category = "type:" + CobolNames.Fold(StrongTypeModel.TypedItemType(item).Name ?? ""),
                    StrongType = StrongTypeModel.TypeIdentityKey(item),
                    Positions = item.IsImageCapable ? item.ImageWidth : 0,
                }
                : null;
        // A bit / national group is "treated as an elementary item" at the activation boundary (§2023:14.8.2.1 / §2023:14.8.3.1
        // NOTE), of class and category boolean / national (§2023:8.5.2.1) — and "treated as though it were an elementary data
        // item of usage bit … described with PICTURE 1(m)" / "of usage national … described with PICTURE N(m)"
        // (§2023:13.18.29.4 GR1b / GR2 b)), so match rule 3 e) compares THAT picture: a national group matches an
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
        // ⛔ The CATEGORY question "is this a group item?" (ItemCategory.IsGroupItem), never the structural IsGroup: a
        // level-66 THROUGH alias has no subordinate entries and carries a composed alphanumeric PICTURE for its carrier,
        // yet §2023:13.18.45.4 GR2 makes it "an alphanumeric group item" — so it is described, matched and conformed as one
        // (its atoms are the elementary items it includes, VariableLengthCompatibility.GroupAtoms).
        if (ItemCategory.IsGroupItem(item))
        {
            // §2023:8.5.2.1: "an alphanumeric group item has class and category alphanumeric". A group carries none of the
            // §2023:9.3.6 3 e) clauses, so its Clauses are empty: two groups match whatever their sizes, and a group never
            // matches an elementary item (whose PICTURE is a clause the group lacks).
            if (item.CurrentExtentImageCapable)
                return new ActivationDescription
                {
                    Shape = ActivationShape.VariableLengthGroup,
                    Category = ActivationCategory.Alphanumeric,
                    Atoms = VariableLengthCompatibility.GroupAtoms(item),
                    StrongType = WeakTypeIdentity(item),
                };
            return item.IsImageCapable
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
        if (p.Category is PicCategory.ObjectReference) return OfObjectReference(p.ObjectRef ?? ObjectRefDescriptor.Universal, classes);
        var (clauses, phrases) = ElementaryClauses(item, aligned);
        return new ActivationDescription
        {
            Shape = ActivationShape.Elementary,
            // §2023:8.5.2.1 Table 2's category name (match rule 3 c)'s coarse half; the PICTURE identity in
            // ElementaryClauses separates every finer distinction), in the compiler's ONE spelling.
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
            Positions = p.Length,
            LocaleExternal = p.LocaleEdit?.Locale.Named?.External,
            LocaleFromLiteral = p.LocaleEdit?.Locale.Named?.FromLiteral ?? false,
            Table16 = Table16Operand.Of(item).Heading,
            BinaryWidth = MoveTable16.IsBinaryWidth(item),
        };
    }

    /// <summary>The description of an object reference described with <paramref name="d"/>: a data item's, or SELF's, which has the ACTIVE-CLASS description of its class.</summary>
    internal static ActivationDescription OfObjectReference(ObjectRefDescriptor d, OoClassTable? classes)
    {
        // The class facts by IDENTITY (the externalized names, DESIGN-external-repository §6.4): a description is
        // compared with one of another, separately compiled group, whose words are its own.
        var facts = classes is null ? (ObjectReferenceOperand?)null : ObjectReferenceFacts.DescribedOperand(classes, d);
        return new ActivationDescription
        {
            Shape = ActivationShape.ObjectReference,
            Category = ActivationCategory.Object,
            ObjectKind = d.RuntimeKind,
            // The containing class of an ACTIVE-CLASS description is not part of its identity (§2023:9.3.8.2.3 GR2
            // d)); the SET table reads it from the class facts (ObjectClasses' first entry).
            // A reader with no class table (classes: null — the signature identity of a prototype, which hashes this
            // text) spells the identity the description was resolved to, as the table does.
            ObjectName = d.IsActiveClass || (facts?.Name ?? d.Identity ?? d.Name) is not { } named ? null : CobolNames.Fold(named),
            Factory = d.Factory,
            Only = d.Only,
            ObjectNameIsParameter = d.Formal,
            ObjectClasses = Folded(facts?.Classes),
            ObjectInterfaces = Folded(facts?.Interfaces),
        };
    }

    /// <summary>One parameter's or returning item's part of a method resolution signature (§2023:9.3.5.3 6), §2014:9.3.5.2 6)): the clauses the
    /// item is described with, as the §2023:9.3.6 match compares them. A group carries none of them, so every group of one category has
    /// one text, whatever its size, and never the text of an elementary item; an object reference has its USAGE clause's class or
    /// interface, FACTORY and ONLY. An item with no crossing form is told apart by its category alone. An external locale identification is written without regard to
    /// case, because an external-locale-name and a literal value of one spelling are the same one (<see cref="LocaleIdentification.SameExternalIdentification"/>); two literal values that
    /// differ in case alone are not, and the conformance of the two methods refuses that pair.</summary>
    public static string SignatureOf(DataItem item, EditionInfo edition) => Of(item, classes: null) switch
    {
        null => "?",
        { Shape: ActivationShape.ObjectReference } o => $"object {o.ObjectKind} {o.ObjectName} {(o.Factory ? "factory" : "")} {(o.Only ? "only" : "")}",
        var d => $"{d.Category} {(edition.ClauseIdentityComparesAligned ? d.Clauses : TypeIdentityText.Common(d.Clauses))} {(d.Aligned && edition.ClauseIdentityComparesAligned ? "aligned" : "")} {(d.AnyLength ? "any" : "")} "
            + (d.LocaleExternal is { } locale ? CobolNames.Fold(locale) : ""),
    };

    /// <summary>The type identity of a WEAKLY-typed group — one described with a TYPE clause, or subordinate to one, whose type
    /// declaration is not strong (<see cref="StrongTypeModel.TypeIdentityKey(DataItem)"/>), null for an untyped
    /// group. The sentences that need only ONE side strongly typed ("If either the formal parameter or the corresponding argument is
    /// a strongly-typed group item, both shall be of the same type", §2002:14.7.1.1; the returning items', §2002:14.7.2.1; a MOVE
    /// into a strongly-typed group, §2002:14.8.24.2 SR2) ask it of the other side: below COBOL-2023 a weak declaration and a STRONG
    /// one of one type-name and layout are equivalent (§2002:8.5.3, §2014:8.5.3), so the weak item is of the strong one's type.
    /// A COBOL-2023 rule compares the STRONG phrase (§2023:8.5.3.1), under which it never equals a strongly-typed group's.</summary>
    private static string? WeakTypeIdentity(DataItem item) =>
        item.Renames is null && StrongTypeModel.TypeAnchor(item) is not null ? StrongTypeModel.TypeIdentityKey(item) : null;

    /// <summary>The description of <paramref name="item"/> as the conformance between two interfaces compares it (ISO
    /// §2023:9.3.8.2.3, §2002:9.3.7.1.2): "An alphanumeric group item that is not strongly typed is, for the purpose of
    /// conformance checking, considered to be equivalent to an elementary alphanumeric data item of the same length" — so a
    /// fixed-length alphanumeric group is described as the elementary <c>PIC X(n) USAGE DISPLAY</c> item of its length,
    /// with none of the other clauses rules 3 / 6 list, and every other item as <see cref="Of"/> describes it. A
    /// strongly-typed group (rule 7) and a variable-length group (the clause's last sentence, §2023:8.5.1.12) keep their own
    /// descriptions. Only the §2023:9.3.8.2.3 askers read it (<c>OoConformance.MethodConformanceMismatches</c>: an override,
    /// IMPLEMENTS, interface to interface): the §2023:9.3.6 match keeps the group distinct from every elementary item (3 e)),
    /// and the "same description" askers (§2023:13.7.3 SR2, §2023:8.4.3.9.3 SR7) state no such equivalence.</summary>
    public static ActivationDescription? OfInterfaceConformance(DataItem item)
    {
        var described = Of(item, classes: null);
        if (described is not { Shape: ActivationShape.AlphanumericGroup }) return described;
        return AsElementary(item, described.Positions, ActivationShape.AsIfElementaryGroup);
    }

    /// <summary>The elementary item <c>PIC X(<paramref name="length"/>) USAGE DISPLAY</c> with none of the other clauses, which an alphanumeric group
    /// of that length is equivalent to (§2023:9.3.8.2.3).</summary>
    private static ActivationDescription AsElementary(DataItem item, int length, ActivationShape shape)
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

    /// <summary>⛔ WHETHER TWO CONFORMING METHODS OF ONE NAME CAN HAVE DIFFERENT METHOD RESOLUTION SIGNATURES AT <paramref name="item"/>, a parameter or a
    /// returning item that is no object reference, and which of the two forms it has: the one statement of it, read by the method ABI
    /// (<see cref="OoMethodSymbol.TakesInvocation"/>) and by the match with the other form (<see cref="OfOtherKind"/>). The conformance between interfaces asks both
    /// items for every clause the signature consists of (§2023:9.3.8.2.3 rules 3 and 6; §2023:9.3.5.3 6)) and rules 1 and 8 for the passing mode and the OPTIONAL
    /// phrase, so one difference is left: "An alphanumeric group item that is not strongly typed is, for the purpose of conformance checking, considered to be equivalent
    /// to an elementary alphanumeric data item of the same length". The answer is <see cref="MethodInvocation.GroupKind"/> for such a group,
    /// <see cref="MethodInvocation.ElementaryKind"/> for an elementary item described exactly as the one it is equivalent to, and
    /// <see cref="MethodInvocation.OnlyKind"/> for every other item. It is a fact of the method ABI, so it is the same at every edition.</summary>
    public static char KindOf(DataItem item)
    {
        if (Of(item, classes: null) is not { } described) return MethodInvocation.OnlyKind;
        if (described.Shape is ActivationShape.AlphanumericGroup) return MethodInvocation.GroupKind;
        return described.Shape is ActivationShape.Elementary && !item.Justified
            && described.Clauses == AsElementary(item, described.Positions, ActivationShape.Elementary).Clauses
            ? MethodInvocation.ElementaryKind : MethodInvocation.OnlyKind;
    }

    /// <summary>The parameter of the other kind (<see cref="KindOf"/>) a conforming method of the name can have where <paramref name="formal"/> stands, for the
    /// §2023:9.3.6 match of an argument with it, or null when every conforming method describes it alike.</summary>
    public static ActivationDescription? OfOtherKind(OoFormal formal)
    {
        if (formal.ByValue || Of(formal.Item, classes: null) is not { } described) return null;
        return KindOf(formal.Item) switch
        {
            MethodInvocation.GroupKind => With(AsElementary(formal.Item, described.Positions, ActivationShape.Elementary) with { Table16 = Table16Category.Alphanumeric },
                formal.Optional, byValue: false),
            MethodInvocation.ElementaryKind => With(new ActivationDescription { Shape = ActivationShape.AlphanumericGroup, Category = ActivationCategory.Alphanumeric,
                Positions = described.Positions }, formal.Optional, byValue: false),
            _ => null,
        };
    }

    /// <summary>The number of positions at which <paramref name="argument"/>, a slice whose length is a run-time value, matches <paramref name="formal"/>
    /// (§2023:9.3.6 match rule 3), or null when it matches at none it can have or is no such slice.</summary>
    public static int? MatchingLength(ActivationDescription argument, ActivationDescription formal, ConformanceClauses clauses) =>
        argument.Slice is SliceMeasure.MaximumExtent && argument.Positions >= formal.Positions
        && ActivationMatch.MatchViolation(argument with { Slice = SliceMeasure.Evaluated, Positions = formal.Positions }, formal, clauses) is null
            ? formal.Positions : null;

    /// <summary>⛔ THE DESCRIPTION OF A REFERENCE-MODIFIED OPERAND — the unique data item ISO §2023:8.4.3.3.4 GR5 creates, which
    /// GR6 makes "an elementary data item without the JUSTIFIED clause" of identifier-1's class, category and usage
    /// (alphanumeric- and national-edited, numeric and numeric-edited read as alphanumeric or national; alphabetic and
    /// boolean kept — the ONE GR6 reader, <see cref="ItemCategory.CategoryName(Place)"/>). It is described as the elementary item of
    /// that category, usage and length is (docs/conformance D-RM1): the symbol of the category once a position, and none of the other
    /// clauses §2023:14.8.2.3.2 lists. Its length is stated apart from the clauses (<see cref="ActivationDescription.Slice"/>), because at
    /// run time it is the EVALUATED length (GR5 c)), which the activating site sets. At compile time it is the length when that is static
    /// (<see cref="RefModPlace.StaticLength"/>), otherwise the slice's MAXIMUM extent — identifier-1's positions from a
    /// static leftmost position on, or all of them — the measure §2023:14.8.2.2 gives the other argument whose length moves
    /// at run time, "the maximum length is used" for an occurs-depending group; it answers rule 1 of an alphanumeric group formal and is
    /// known to be the length of no elementary one. identifier-1's positions are the ONE readers' (<see cref="RefModPlace.StaticInnerPositions"/> for the
    /// exact length, <see cref="RefModPlace.MaximumInnerPositions"/> for the bound), so a slice of an alphanumeric group,
    /// whose length is static, is measured too, and so is a slice of an item whose own length is a run-time value: a
    /// DYNAMIC LENGTH item's slice by its §2023:8.5.1.10.1 maximum size, an ANY LENGTH item's by the carrier's ceiling, which
    /// every group formal fits (§2023:13.18.2.4 GR1b — its length is the argument's).</summary>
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
            Slice = length is null ? SliceMeasure.MaximumExtent : SliceMeasure.Evaluated,
            Category = category,
            Usage = UsageFamilies.Representation(asIf.Usage).ToString(),
            AnyLengthClauses = ClausesAtAnyLength(null, asIf, symbol),
            ClausePhrases = PhrasesOf(null, asIf, [], aligned: false),
            Positions = positions,
            // GR6's category, with the alphabetic rider the ONE ref-mod Table-16 reader keeps (kb/Work PB73).
            Table16 = Table16Operand.Of(r).Heading,
        };
    }

    /// <summary>The most positions a slice whose length is a run-time value can have: identifier-1's
    /// <see cref="RefModPlace.MaximumInnerPositions"/> from a static leftmost position to the end (§2023:8.4.3.3.4 GR5b) /
    /// c)), or all of them when the leftmost position is a run-time value too.</summary>
    private static int MaximumExtent(RefModPlace r)
    {
        int size = r.MaximumInnerPositions;
        return r.Start is PositionConstant { Value: >= 1 } left && left.Value <= size ? size - (int)left.Value + 1 : size;
    }

    /// <summary>The class facts of a description as it carries them: folded, as <see cref="ActivationDescription.ObjectName"/>
    /// is, so a rendered description spells one name one way.</summary>
    private static string[]? Folded(IReadOnlyList<string>? names) => names?.Select(CobolNames.Fold).ToArray();

    /// <summary>⛔ NO CONFORMANCE QUESTION IS ASKED OF A REFUSED DESCRIPTION. Every conformance rule of ISO §2023:14.8 and §2023:9.3.8.2.3
    /// compares the clauses two items are described with, and an item the compiler refused (<see cref="RecordTree.HasRefusedDescription"/>: itself,
    /// or an entry subordinate to it) has a recovery profile in place of a clause its program wrote. A pair with such a side therefore conforms
    /// for the compile-time lanes: the refusal at the entry is the one diagnostic (kb/Work PB9121). Every lane asks this before it describes
    /// either side.</summary>
    public static bool EitherRefused(DataItem? first, DataItem? second) =>
        first is not null && RecordTree.HasRefusedDescription(first) || second is not null && RecordTree.HasRefusedDescription(second)
        || first is not null && second is not null && (LengthUndecided(first, second) || ClassUndecided(first, second));

    /// <summary>Two items of one category, one with a refused ANY LENGTH or DYNAMIC LENGTH clause: what separates them is a length the program did
    /// not give. A difference of category is told all the same.</summary>
    private static bool LengthUndecided(DataItem first, DataItem second) =>
        (first.LengthClauseRefused || second.LengthClauseRefused)
        && first.Pic is { } p && second.Pic is { } q && ItemCategory.CategoryName(p) == ItemCategory.CategoryName(q);

    /// <summary>Two object references, one of a class or interface whose name was refused. An object reference and an item of another class
    /// are told apart all the same.</summary>
    private static bool ClassUndecided(DataItem first, DataItem second) =>
        first.Pic is { Category: PicCategory.ObjectReference } p && second.Pic is { Category: PicCategory.ObjectReference } q
        && (p.ObjectRef is { NameRefused: true } || q.ObjectRef is { NameRefused: true });

    /// <summary>Why <paramref name="item"/> has no description (<see cref="Of"/> answered null), for the refusal of a
    /// bind-time lane that asks a relation of it: a group with no crossing form names its Tier-C leaf
    /// (<see cref="ImagelessGroup.Reason(DataItem, string, string?)"/>), any other item its missing PICTURE clause.
    /// <paramref name="role"/> names the side of the pair the item is (<c>argument</c>, <c>formal parameter</c>,
    /// <c>returning item</c>, <c>receiving item</c>).</summary>
    public static string NoDescriptionReason(DataItem item, string role) =>
        item.IsGroup ? ImagelessGroup.Reason(item, role + " group") : $"the {role} has no PICTURE description";

    /// <summary>The description of a PLACE an activation names — an argument or a RETURNING item: a reference-modified
    /// operand is the unique data item §2023:8.4.3.3.4 GR5 creates (<see cref="OfReferenceModification"/>), any other place
    /// the item whose description it has (<see cref="Of"/> of <see cref="Place.DescribedItem"/>: a level-66 alias has the
    /// renamed item's, §2023:13.18.45.4 GR1). Null for a place that describes no item and is not
    /// reference-modified.</summary>
    public static ActivationDescription? OfPlace(Place p, OoClassTable? classes) =>
        p is RefModPlace r ? OfReferenceModification(r) : p.DescribedItem is { } item ? Of(item, classes) : null;

    /// <summary>⛔ THE DESCRIPTION OF ONE CALL ARGUMENT whose activated program is located by name at run time:
    /// what §2023:14.9.4.4 GR3d compares with the activated program's registered formal
    /// (<c>ArgumentConformance.CallArgumentViolation</c>). An identifier is described as the place it is
    /// (<see cref="OfPlace"/>), an address-identifier as the unique pointer item it creates (<see cref="OfAddress"/>;
    /// <paramref name="prototypeRestriction"/> is a program- or function-address-identifier's prototype's two restrictions), and a BY
    /// CONTENT / BY VALUE argument that has no storage as the sending VALUE §2023:14.8.2.3.3 rule 2 names
    /// (<see cref="OfValue"/>). Null for an omitted argument (§2023:14.9.4.4 GR11), which has nothing to describe.</summary>
    internal static ActivationDescription? OfCallArgument(BoundCallArg a, PrototypeSignatures.PrototypeRestriction? prototypeRestriction,
        OoClassTable? classes)
    {
        if (a.Omitted) return null;
        // §2023:14.9.4.2 Format 2's boolean-expression-1: a boolean value (§2023:8.8.2), with the character image of its bits.
        if (a.ContentBool is not null) return Value(ActivationShape.Literal, ActivationCategory.Boolean, Table16Category.Boolean);
        if (a.Address is { } address) return OfAddress(address, prototypeRestriction);
        if (a.Place is { } p) return OfPlace(p, classes);
        return a.Value is { } v ? OfValue(v) : null;
    }

    /// <summary>The description of a BY CONTENT / BY VALUE argument that has NO STORAGE, as the sending operand ISO
    /// §2023:14.8.2.3.3 rule 2 names — the one description the relation (<c>ArgumentConformance.CallArgumentViolation</c>) is
    /// asked of, at bind time (<c>ParameterConformance.ContentConformanceReason</c>) and at run time alike: a nonnumeric literal is its category's Table 16 row; a
    /// numeric literal the numeric row of its own digits (the binder binds every written one, BY VALUE included, as a
    /// <see cref="BoundNumericLiteral"/>, §2023:14.9.4.4 GR8, so a computed operand is never one: <c>(3)</c> is an expression);
    /// a figurative constant or an ALL literal an alphanumeric value of any category, ZERO also a numeric COMPUTE sender
    /// (§2023:8.8.1.1), and the §2023:14.9.25.3 SR5 / SR6 / SR7 senders read apart (SPACE; ZERO; an ALL literal of boolean
    /// characters); a
    /// intrinsic function its §2023:15.2 type's row, a numeric one a value a MOVE sends whose digits a plain-group formal takes; a
    /// counter register the integer row, sent the same way;
    /// an arithmetic expression a numeric value with no character image, which is no MOVE sender, of the
    /// noninteger row (it carries no compile-time integer guarantee); NULL a SET sender only. Null for a
    /// shape none of these names.</summary>
    public static ActivationDescription? OfValue(BoundOperand value) => value switch
    {
        BoundPredefinedNull => new ActivationDescription { Shape = ActivationShape.PredefinedNull },
        // §2023:14.9.25.3 SR5 / SR6 / SR7 read the sender apart (SPACE, ZERO, an ALL literal of '0' and '1' only): the ONE
        // reader MoveTable16.FigurativeSenderOf, so the run-time relation asks the rules the bound MOVE asks.
        BoundFigurative or BoundAllLiteral => Value(ActivationShape.Literal,
            ActivationCategory.OfFigurative(MoveTable16.FigurativeSenderOf(value)), Table16Category.None),
        BoundStringLiteral s => Value(ActivationShape.Literal, CategoryName(s.Category), MoveTable16.SenderPosition(s).Heading),
        BoundNumericLiteral n => Value(ActivationShape.Literal, ActivationCategory.Numeric, MoveTable16.SenderPosition(n).Heading),
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: not PicCategory.Numeric } ic } character =>
            Value(ActivationShape.Literal, CategoryName(ic.ResultCategory), MoveTable16.SenderPosition(character).Heading),
        // ⛔ A NUMERIC FUNCTION'S VALUE IS A VALUE A MOVE SENDS, NOT AN ARITHMETIC EXPRESSION: §2023:15.4 puts the returned
        // value in "a temporary elementary data item", and a function-identifier is a MOVE sending operand (§2023:14.9.25.4 GR1: "identifier-1 ... is a function-identifier"), so §2023:14.8.2.2
        // rule 2's "the same as for a MOVE statement with the argument as the sending operand" admits it opposite a plain-group formal,
        // where its digits are what GR4's move stores (docs/CONFORMANCE.md D-B4). It does not take the arithmetic expression's
        // shape: a group formal refuses it (an expression is no MOVE sender), and that would refuse legal source.
        // The value of FUNCTION LENGTH of a variable-length group is the same function lowered to a BoundBinary sum
        // (LengthBinder.VariableLengthGroupSum): BoundComputedOperand.FunctionValue says it is no arithmetic expression.
        BoundComputedOperand { IsNumericFunctionValue: true } function =>
            Value(ActivationShape.Literal, ActivationCategory.Numeric, MoveTable16.SenderPosition(function).Heading),
        // LINE-COUNTER, PAGE-COUNTER and LINAGE-COUNTER are identifiers that reference a "temporary unsigned integer data item"
        // (§2023:8.4.3.15.4 GR1, §2023:8.4.3.14.4 GR1): a MOVE sender of the integer row, never the arithmetic expression `(LINE-COUNTER)` is.
        BoundComputedOperand { CounterRegisterValue: true } register =>
            Value(ActivationShape.Literal, ActivationCategory.Numeric, MoveTable16.SenderPosition(register).Heading),
        BoundComputedOperand => Value(ActivationShape.Expression, ActivationCategory.Numeric, Table16Category.NumericNoninteger),
        _ => null,
    };

    private static ActivationDescription Value(ActivationShape shape, string category, Table16Category table16) =>
        new() { Shape = shape, Category = category, Table16 = table16 };

    /// <summary>⛔ THE DATA ITEM A LITERAL ARGUMENT IS CONSIDERED TO BE EQUIVALENT TO "for the purpose of determining an exact match" (§2014:9.3.6, §2023:9.3.6). An alphanumeric, boolean or
    /// national literal is "a data item with no PICTURE clause and a VALUE clause that specifies that literal", to which §2023:13.16.3 SR9 (§2014:13.16.2 SR9) gives an elementary item's
    /// PICTURE clause of the length of the literal (<see cref="ImpliedPicture"/>). A numeric one is an item of usage DISPLAY whose picture has a '9' for each digit, the literal's sign
    /// and its decimal separator. The implied character-string is read by the analyzer that reads a written one, so the two describe one item alike. Null for a literal no picture describes.</summary>
    internal static ActivationDescription? OfLiteral(BoundCallArg argument, EditionContext edition)
    {
        string? picture = (argument.ContentBool, argument.Value) switch
        {
            (BoundBoolLiteral { Bits.Length: > 0 and var length }, _) => new ImpliedPicture(LiteralClass.Boolean, length).Text,
            (_, BoundStringLiteral { Value.Length: > 0 and var length } text) =>
                new ImpliedPicture(text.Category is PicCategory.National ? LiteralClass.National : LiteralClass.Alphanumeric, length).Text,
            (_, BoundNumericLiteral number) => NumericPicture(number.Text),
            _ => null,
        };
        if (picture is null) return null;
        using var probe = edition.Probing();   // a literal longer than a picture may be is described by none, which is no error of the source
        var item = PictureAnalyzer.Analyze(picture, Usage.Display, edition, "");
        return item.IsRecovery || item.Clause is not { } clause ? null : new ActivationDescription
        {
            Shape = ActivationShape.Elementary,
            Category = ItemCategory.CategoryName(item),
            Usage = UsageFamilies.Representation(item.Usage).ToString(),
            Clauses = ClausesOf(null, item, clause.Key, Invariant(item.Length)),
            ClausePhrases = PhrasesOf(null, item, clause.Phrases(), aligned: false),
            Positions = item.Length,
        };

        static string? NumericPicture(string text)
        {
            string digits = text.TrimStart('+', '-');
            return digits.All(c => char.IsAsciiDigit(c) || c is '.')
                ? (text[0] is '+' or '-' ? "S" : "") + new string([.. digits.Select(c => c is '.' ? 'V' : '9')]) : null;   // a floating-point literal has no such picture
        }
    }

    /// <summary>The §2023:8.5.2 category name of a character-valued operand's <see cref="PicCategory"/>.</summary>
    private static string CategoryName(PicCategory c) => c switch
    {
        PicCategory.National => ActivationCategory.National,
        PicCategory.Boolean => ActivationCategory.Boolean,
        _ => ActivationCategory.Alphanumeric,
    };

    /// <summary>The description of a method's formal parameter: its item's, with the OPTIONAL phrase (§2023:9.3.6 match
    /// rules 1 and 3 b)) and the BY VALUE phrase (rule 3 a)). Null when the item has no crossing form.</summary>
    public static ActivationDescription? OfFormal(OoFormal formal, OoClassTable? classes) =>
        Of(formal.Item, classes) is { } d ? With(d, formal.Optional, formal.ByValue) : null;

    /// <summary>The description of an ADDRESS-IDENTIFIER argument: §2023:8.4.3.11.4 GR1 — "a unique data
    /// item of class pointer and category data-pointer", restricted to its operand's type when that is a
    /// strongly-typed group or a restricted data-pointer (GR2, <see cref="StrongTypeModel.AddressOfRestriction"/>) —
    /// §2023:8.4.3.13.4 GR1 a program-address-identifier one of category program-pointer and §2023:8.4.3.12.4 GR1 a
    /// function-address-identifier one of category function-pointer, each restricted by its prototype (GR3). Described exactly as <see cref="Of"/> describes a pointer ITEM of the same restriction.
    /// <paramref name="prototypeRestriction"/> is that prototype's two restrictions — the TO
    /// phrase's name and the identity of the prototype's signature (<see cref="PrototypeSignatures.Identity(RestrictedPrototype)"/>), resolved by the invoking unit's
    /// prototype table — null when it names none. The unique item has no TYPE clause, so it carries no
    /// <see cref="ActivationDescription.PointerType"/>: passed BY REFERENCE (an INVOKE argument, §2023:14.9.23.3 SR9) it is
    /// of the type its USAGE clause states (docs/CONFORMANCE.md D-RP1).</summary>
    internal static ActivationDescription OfAddress(BoundAddressOperand address, PrototypeSignatures.PrototypeRestriction? prototypeRestriction)
    {
        if (address.Data is { } data)
        {
            var type = StrongTypeModel.AddressOfRestriction(data.Item);
            return Pointer(ActivationCategory.DataPointer, Restriction(type), Restriction(type),
                PointerPhrase(Usage.Pointer, TypePhrase(type)));
        }
        // The restrictions are IDENTITIES (the prototype's folded name, its signature class's); the
        // phrase a reader sees names the prototype the identifier wrote (§2023:8.4.3.13.4 GR3: "a program-pointer restricted to
        // program-prototype-name-1").
        return Pointer(address.Function is null ? ActivationCategory.ProgramPointer : ActivationCategory.FunctionPointer,
            prototypeRestriction?.Named ?? ActivationDescription.Unrestricted,
            prototypeRestriction?.Content ?? ActivationDescription.Unrestricted,
            PointerPhrase(address.Usage,
                prototypeRestriction is not null && (address.Program?.Prototype ?? address.Function?.Prototype) is { } prototype ? "TO " + prototype : null));
    }

    private static ActivationDescription Pointer(string category, string clauses, string content, string phrase) => new()
    {
        Shape = ActivationShape.Elementary, Category = category, Usage = category, Clauses = clauses,
        ContentRestriction = content, ClausePhrases = [phrase],
    };

    /// <summary>What a class-pointer ITEM may contain (<see cref="ActivationDescription.ContentRestriction"/>, the SET
    /// relation's restriction): a data-pointer's type identity, which is its USAGE clause's <paramref name="clauses"/> too;
    /// a program- or function-pointer's signature class (<see cref="PrototypeSignatures.SignatureRestriction"/>); empty for
    /// an item that is not of class pointer.</summary>
    private static string ContentRestrictionOf(DataItem item, PicInfo p, string clauses) => p.Category switch
    {
        PicCategory.Pointer => clauses,
        PicCategory.ProgramPointer or PicCategory.FunctionPointer =>
            PrototypeSignatures.SignatureRestriction(item) ?? ActivationDescription.Unrestricted,
        _ => "",
    };

    /// <summary>The §2023:8.5.3.1 type identity of a RESTRICTED class-pointer item that is typed — the key of the type
    /// declaration its TYPE clause references (<see cref="StrongTypeModel.TypedItemType"/>), which §2023:14.8.2.3.2's "of the
    /// same type" compares (<see cref="ActivationDescription.PointerType"/>). Null for an untyped item, an
    /// unrestricted pointer and an item of another class.</summary>
    private static string? PointerTypeOf(DataItem item, PicInfo p, string clauses) =>
        p.Category is PicCategory.Pointer or PicCategory.ProgramPointer or PicCategory.FunctionPointer
        && clauses != ActivationDescription.Unrestricted
        && StrongTypeModel.TypedItemType(item) is { IsRestricted: true } type
            ? type.Key()
            : null;

    /// <summary>A class pointer's USAGE clause as its entry spells it, with its TO phrase (<paramref name="to"/>, null
    /// for an unrestricted pointer) — the reader's half of <see cref="Restriction"/> and
    /// <see cref="PrototypeSignatures.NamedRestriction(DataItem)"/>, which are identities, not spellings.</summary>
    private static string PointerPhrase(Usage usage, string? to) =>
        $"USAGE {UsageFamilies.UsageWord(usage)}{(to is null ? "" : " " + to)}";

    /// <summary>The TO phrase of a data-pointer restricted to <paramref name="type"/> as a reader spells it — the
    /// type-name, and for a subordinate item of a type declaration that item — or null when it is unrestricted.</summary>
    private static string? TypePhrase(StrongTypeModel.TypeRestriction type) => type.IsRestricted ? "TO " + type : null;

    /// <summary>A data-pointer's restriction (§2023:14.8.2.3.2's class-pointer paragraph: "if either is a restricted
    /// pointer, both shall be restricted and of the same type"): the whole TYPE identity it is restricted to,
    /// <see cref="StrongTypeModel.TypeRestriction.Key"/> — the §2023:8.5.3.1 identity of the declaration (so two
    /// non-equivalent declarations of one type-name in two source elements are two restrictions), and for the address
    /// of a strongly-typed group SUBORDINATE to a type declaration its position and length (§2023:8.4.3.11.4 GR2 "restricted to the
    /// type of identifier-1") — so that address never matches a formal restricted to the whole
    /// record's type. A program- or function-pointer's USAGE clause names its prototype
    /// (<see cref="PrototypeSignatures.NamedRestriction(DataItem)"/>), and what it may contain is the prototype's signature
    /// class (<see cref="PrototypeSignatures.SignatureRestriction"/>).</summary>
    private static string Restriction(StrongTypeModel.TypeRestriction type) =>
        type.IsRestricted ? "TO " + type.Key() : ActivationDescription.Unrestricted;

    private static ActivationDescription With(ActivationDescription d, bool optional, bool byValue) =>
        d with { Optional = optional, ByValue = byValue };

    /// <summary>⛔ ISO §2023:9.3.6 match rule 3 e)'s identity of an elementary item — "the same ALIGNED, ANY LENGTH, BLANK
    /// WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses", the ALIGNED clause apart
    /// (<see cref="ActivationDescription.Aligned"/>, which not every edition compares), with 3 e) 1. (currency strings) and 2.
    /// (DECIMAL-POINT IS COMMA) carried by the PICTURE clause's ONE identity (<see cref="PictureClauseIdentity"/>) and
    /// 3. a. (the LOCALE phrase's SIZE) here, 3. b. (its external identification) in
    /// <see cref="ActivationDescription.LocaleExternal"/>. Every relation reads these facts here and nowhere else (the
    /// <c>DataItem</c> compares none of them a second time), so the §2023:9.3.6 match and the
    /// pair-mode identity agree — held by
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
            return (PrototypeSignatures.NamedRestriction(item) ?? ActivationDescription.Unrestricted,
                [PointerPhrase(p.Usage, p.RestrictedPrototypeName is { } prototype ? "TO " + prototype : null)]);
        string[] phrases = PhrasesOf(item, p, p.Clause?.Phrases() ?? [], aligned);
        // An ANY LENGTH item's one-symbol picture has no length of its own (§2023:13.18.2.3 SR1).
        return item.IsAnyLength
            ? (ClausesAtAnyLength(item, p, p.Clause?.CharacterString ?? ""), phrases)
            : (ClausesOf(item, p, p.Clause?.Key ?? "", Invariant(p.Length)), phrases);
    }

    private static string Invariant(int n) => n.ToString(CultureInfo.InvariantCulture);

    /// <summary><see cref="ActivationDescription.AnyLengthClauses"/>: the <see cref="ElementaryClauses"/> of
    /// <paramref name="item"/> as if it were described with the ANY LENGTH clause — §2023:13.18.2.3 SR1's one-symbol PICTURE,
    /// the symbol its expanded character-string repeats, and no length — so that §2023:14.8.2.3.2 "Additionally" d)'s "its
    /// length is considered to match" relaxes the length and nothing else. Null for a PICTURE that repeats no single
    /// symbol, or that carries a currency string, a DECIMAL-POINT IS COMMA state or an EDITING phrase (a one-symbol
    /// ANY LENGTH picture carries none), and for every item without a PICTURE clause.</summary>
    private static string? AnyLengthClausesOf(DataItem item) =>
        !item.IsAnyLength && item.Pic is { Clause: { CharacterString: { Length: > 0 } cs } clause, LocaleEdit: null } pic
        && clause is { CurrencyString: null, DecimalPointIsComma: null, Editing: null } && cs.All(c => c == cs[0])
            ? ClausesAtAnyLength(item, pic, cs[..1])
            : null;

    private static string ClausesAtAnyLength(DataItem? item, PicInfo p, string symbol) => ClausesOf(item, p, "*" + symbol, "*");

    /// <summary>The one spelling of ISO §2023:9.3.6 match rule 3 e)'s clause identity of <paramref name="item"/> described
    /// by <paramref name="p"/> (its own PICTURE, or a bit / national group's as-if one), given the PICTURE and LENGTH
    /// texts. ⛔ Invariant culture throughout: the key is compiled into the program and compared ordinally with a key
    /// another compilation built, and a negative <see cref="PicInfo.Scale"/> (<c>PIC 99P</c>) printed U+2212 under sv-SE
    ///.</summary>
    private static string ClausesOf(DataItem? item, PicInfo p, string picture, string length)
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

    /// <summary>⛔ The reader's spelling of the clauses <see cref="ClausesOf"/> keys, one phrase per clause
    /// (<see cref="ActivationDescription.ClausePhrases"/>): the PICTURE clause's phrases (<paramref name="picture"/>,
    /// <see cref="PictureClauseIdentity.Phrases"/>), then ANY LENGTH, USAGE, a SIGN clause that is not the default
    /// trailing embedded sign, BLANK WHEN ZERO, JUSTIFIED, ALIGNED, DYNAMIC LENGTH and the PICTURE clause's LOCALE
    /// phrase — every clause the key holds and an ALIGNED clause (<paramref name="aligned"/>), so two descriptions whose keys differ name the clause they differ in. Two
    /// facts are named by presence only: an EDITING phrase's rules and a LOCALE phrase's own picture, so a pair that
    /// differs only there names no clause and its refusal cites the rule alone. Built beside the key from the same
    /// item, never parsed back out of it.</summary>
    private static string[] PhrasesOf(DataItem? item, PicInfo p, IEnumerable<string> picture, bool aligned)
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
    private static string? SignPhrase(NumericSign signKind) => signKind switch
    {
        NumericSign.LeadingSeparate => "SIGN LEADING SEPARATE",
        NumericSign.TrailingSeparate => "SIGN TRAILING SEPARATE",
        NumericSign.LeadingOverpunch => "SIGN LEADING",
        _ => null,   // TrailingOverpunch, BinaryMinus
    };
}
