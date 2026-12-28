// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Globalization;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The description identities and statement validities the four activation relations share, one copy each:
/// the ISO §2023:9.3.6 match (<see cref="ActivationMatch"/>), the §2023:9.3.8.2.3 pair-mode identity
/// (<see cref="ActivationSignature"/>), the §2023:14.8.2 argument conformance (<see cref="ArgumentConformance"/>) and the
/// §2023:14.8.3 returning conformance (<see cref="ReturningConformance"/>) each compose these over a pair of
/// <see cref="ActivationDescription"/>s, so a rule two of them read (the clause identity at the formal's length, the
/// object-reference identity, the SET and MOVE validity of a pair, the §2023:8.5.1.12 walk) is written here once and
/// never again in one of them. A helper only one relation reads stays private to that relation.
/// </summary>
internal static class ActivationClauses
{
    /// <summary>Which clauses two elementary descriptions differ in, for a refusal's reader: the
    /// <see cref="ActivationDescription.ClausePhrases"/> one side is described with and the other is not, spelled as
    /// their entries spell them, never the <see cref="ActivationDescription.Clauses"/> identity key, whose segments
    /// are a type declaration's layout or a PICTURE identity's packed fields. Opposite an ANY
    /// LENGTH formal, whose "length is considered to match the length of the corresponding argument" (§2023:14.8.2.3.2
    /// "Additionally" d)), the PICTURE and ANY LENGTH phrases are named only when no other clause differs, so the
    /// refusal names the clause that differs (JUSTIFIED, USAGE, …) and not the one length the rule relaxes, unless
    /// the argument has no ANY LENGTH form (<see cref="ActivationDescription.AnyLengthClauses"/> null: a PICTURE that
    /// repeats no one symbol, or no PICTURE clause at all), where the PICTURE clause is what differs. Two data-
    /// pointers spelled alike are restricted to two type declarations of one type-name that are not equivalent
    /// (§2023:8.5.3.1). The empty string when the phrases name no difference. <paramref name="argumentRole"/> /
    /// <paramref name="formalRole"/> name the two sides (a returning pair's receiving item stands where the argument
    /// stands, its ANY LENGTH-relaxed sending item where the formal does); <paramref name="c"/> is the edition's table the
    /// pointer arm cites.</summary>
    internal static string ClauseDifference(ActivationDescription argument, ActivationDescription formal, ConformanceClauses c,
        string argumentRole = "argument", string formalRole = "formal parameter", bool everyClause = false)
    {
        if (SliceLengthDifference(argument, formal, argumentRole, formalRole) is { } length) return length;
        string[] a = [.. (argument.ClausePhrases ?? []).Except(formal.ClausePhrases ?? [], StringComparer.Ordinal)];
        string[] f = [.. (formal.ClausePhrases ?? []).Except(argument.ClausePhrases ?? [], StringComparer.Ordinal)];
        if (formal.AnyLength && !argument.AnyLength && argument.AnyLengthClauses is not null)
        {
            string[] aOther = [.. a.Where(p => !IsLengthPhrase(p))], fOther = [.. f.Where(p => !IsLengthPhrase(p))];
            if (aOther.Length + fOther.Length > 0) (a, f) = (aOther, fOther);
        }
        if (!everyClause && !c.ComparesStrongAndAligned) (a, f) = ([.. a.Where(p => p != "ALIGNED")], [.. f.Where(p => p != "ALIGNED")]);
        return (a.Length, f.Length) switch
        {
            ( > 0, > 0) => $": the {argumentRole} is described with {string.Join(" ", a)} where the {formalRole} is "
                + $"described with {string.Join(" ", f)}",
            ( > 0, 0) => $": the {argumentRole} is described with {string.Join(" ", a)} and the {formalRole} is not",
            (0, > 0) => $": the {formalRole} is described with {string.Join(" ", f)} and the {argumentRole} is not",
            _ when formal.Category == ActivationCategory.DataPointer && argument.Category == ActivationCategory.DataPointer
                => $": the two are restricted to type declarations that are not equivalent (ISO {c.TypeEquivalence}; {c.ByReference})",
            _ => "",
        };
    }

    /// <summary>The difference of a reference-modified <paramref name="slice"/> and an item described alike but for the length, or null when
    /// the pair has another difference: the two lengths, or that the slice's is known only when the program runs, so that no compile-time
    /// rule can find it to be the other's (§2023:14.8.1).</summary>
    private static string? SliceLengthDifference(ActivationDescription slice, ActivationDescription other, string sliceRole, string otherRole) =>
        !slice.Slice || other.AnyLength || !TypeIdentityText.Same(slice.AnyLengthClauses, other.AnyLengthClauses)
        || SameLength(slice, other) ? null : LengthDifference(slice, other, sliceRole, otherRole);

    /// <summary>How the lengths of two items differ, for a refusal's reader; the empty string when they do not.</summary>
    internal static string LengthDifference(ActivationDescription item, ActivationDescription other, string itemRole, string otherRole) =>
        (item.PositionsAreMaximum, other.PositionsAreMaximum) switch
        {
            (true, true) => $": the lengths of the {itemRole} and the {otherRole} are known only when the program runs",
            (true, false) => KnownAtRunTime(item, itemRole, other, otherRole),
            (false, true) => KnownAtRunTime(other, otherRole, item, itemRole),
            _ => item.Positions == other.Positions ? "" : $": the {itemRole} has {item.Positions} positions and the {otherRole} has {other.Positions}",
        };

    private static string KnownAtRunTime(ActivationDescription varying, string role, ActivationDescription item, string itemRole) =>
        varying.Slice
            ? $": the length of the reference-modified {role} is known only when the program runs, and the {itemRole} has {item.Positions} positions"
            : $": the length of the {role} is known only when the program runs, and the {itemRole} has {item.Positions} positions";

    /// <summary>A phrase §2023:14.8.2.3.2 "Additionally" d) relaxes opposite an ANY LENGTH formal: the PICTURE clause, whose
    /// length the formal's one-symbol picture does not state, and the ANY LENGTH clause itself (the compiler's
    /// <c>ActivationDescriptions</c> spells both).</summary>
    private static bool IsLengthPhrase(string phrase) =>
        phrase.StartsWith("PICTURE ", StringComparison.Ordinal) || phrase == "ANY LENGTH";

    /// <summary>The clause identity of ISO §2023:9.3.6 match rule 3 e), its ANY LENGTH item read through §2023:14.8.2.3.2
    /// "Additionally" d) and e): "If the formal parameter is described with the ANY LENGTH clause, its length is
    /// considered to match the length of the corresponding argument", the argument is compared in the form it would
    /// have were it described with ANY LENGTH (<see cref="ActivationDescription.AnyLengthClauses"/>; null when its
    /// PICTURE repeats no one symbol, so no ANY LENGTH formal is its PICTURE clause), and "If the argument is described
    /// with the ANY LENGTH clause, the corresponding formal parameter shall be described with the ANY LENGTH clause".
    /// The LOCALE phrase's external identification is compared too (3 e) 3. b.; "Additionally" a)).</summary>
    internal static bool SameClausesAtFormalLength(ActivationDescription argument, ActivationDescription formal, ConformanceClauses clauses) =>
        (argument.Slice
            ? SliceIsDescribedAs(argument, formal, clauses)
            : formal.AnyLength && !argument.AnyLength
            ? TypeIdentityText.Same(argument.AnyLengthClauses, formal.Clauses, clauses)
            : argument.AnyLength == formal.AnyLength
              && TypeIdentityText.Same(argument.Clauses, formal.Clauses, clauses))
        && SameAligned(argument, formal, clauses)
        && SameLocaleIdentification(argument, formal);

    /// <summary>Whether a reference-modified operand is described as <paramref name="item"/> is, the one statement of it (docs/conformance
    /// D-RM1): the unique data item is elementary, of identifier-1's class, category and usage and without the JUSTIFIED clause (§2023:8.4.3.3.4
    /// GR6), so it is compared as an item whose PICTURE repeats the symbol of its category once a position, with no other clause. Opposite an ANY
    /// LENGTH item every length is the item's (§2023:13.18.2.4 GR1b)); opposite any other the length has to be known and the same. A group has no
    /// PICTURE clause, so it is described as no slice, except a bit or a national one, which is "described with PICTURE 1(m)" or "N(m)"
    /// (§2023:13.18.29.4).</summary>
    private static bool SliceIsDescribedAs(ActivationDescription slice, ActivationDescription item, ConformanceClauses clauses) =>
        item.AnyLength
            ? TypeIdentityText.Same(slice.AnyLengthClauses, item.Clauses, clauses)
            : item.AnyLengthClauses is { } ofAnyLength && TypeIdentityText.Same(slice.AnyLengthClauses, ofAnyLength, clauses) && SameLength(slice, item);

    /// <summary>Whether two items are known to have the same number of positions: the one answer to every rule that asks for the same
    /// length (§2023:14.8.2.3.2, §2023:14.8.3.2, §2023:14.8.3.3). An item whose length is a run-time value is not known to have another's at compile
    /// time, whatever the most it can have is (<see cref="ActivationDescription.PositionsAreMaximum"/>).</summary>
    internal static bool SameLength(ActivationDescription a, ActivationDescription b) =>
        !a.PositionsAreMaximum && !b.PositionsAreMaximum && a.Positions == b.Positions;

    /// <summary>The ALIGNED half of "the same ... clauses": the same presence or absence of the clause, asked by the
    /// rules that name it (<see cref="ConformanceClauses.ComparesStrongAndAligned"/>).</summary>
    private static bool SameAligned(ActivationDescription a, ActivationDescription b, ConformanceClauses clauses) =>
        a.Aligned == b.Aligned || !clauses.ComparesStrongAndAligned;

    /// <summary>ISO §2023:9.3.6 match rule 3 e) 3. b. (and §2023:14.8.2.3.2 / §2023:14.8.3.3 "Additionally"): "both specify the LOCALE
    /// phrase without a locale-name or both specify the LOCALE phrase with the same external identification".</summary>
    private static bool SameLocaleIdentification(ActivationDescription a, ActivationDescription b) =>
        a.LocaleExternal is null
            ? b.LocaleExternal is null
            : b.LocaleExternal is not null
              && LocaleIdentification.SameExternalIdentification(a.LocaleExternal, a.LocaleFromLiteral,
                  b.LocaleExternal, b.LocaleFromLiteral);

    /// <summary>§2023:14.8.2.3.2's object-reference rules 1-3 (and §2023:9.3.6 match rule 3 d) 1. to 3., their twin): "If either …
    /// is a universal object reference, the corresponding … shall be a universal object reference"; "… described with an
    /// interface-name, … the same interface-name"; "… described with an object-class-name, … the same object-class-name,
    /// and the FACTORY and ONLY phrases shall be the same". Two ACTIVE-CLASS descriptions are the same description when
    /// their FACTORY phrases agree (rule 4 asks the invocation, which only a method has).</summary>
    internal static bool SameObjectReferenceDescription(ActivationDescription argument, ActivationDescription formal) =>
        formal.ObjectKind switch
        {
            ObjectReferenceKind.Universal => argument.ObjectKind is ObjectReferenceKind.Universal,
            ObjectReferenceKind.Interface => argument.ObjectKind is ObjectReferenceKind.Interface
                && CobolNames.Same(argument.ObjectName, formal.ObjectName),
            ObjectReferenceKind.ObjectClass => argument.ObjectKind is ObjectReferenceKind.ObjectClass
                && CobolNames.Same(argument.ObjectName, formal.ObjectName)
                && argument.Factory == formal.Factory && argument.Only == formal.Only,
            ObjectReferenceKind.ActiveClass => argument.ObjectKind is ObjectReferenceKind.ActiveClass
                && argument.Factory == formal.Factory,
            _ => false,
        };

    /// <summary>§2023:14.8.3.3's elementary identity of two returning items: the same class and category, the same clause
    /// identity (<see cref="ActivationDescription.Aligned"/> and <see cref="ActivationDescription.Clauses"/>, ALIGN, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE
    /// with its currency and DECIMAL-POINT IS COMMA facets, SIGN, USAGE and the LOCALE phrase's SIZE) and the same LOCALE
    /// external identification ("Additionally" a)). A reference-modified receiving item is <paramref name="a"/>.</summary>
    internal static bool SameElementaryClauses(ActivationDescription a, ActivationDescription b, ConformanceClauses clauses) =>
        string.Equals(a.Category, b.Category, StringComparison.Ordinal)
        && (a.Slice ? SliceIsDescribedAs(a, b, clauses) : TypeIdentityText.Same(a.Clauses, b.Clauses, clauses))
        && SameAligned(a, b, clauses)
        && SameLocaleIdentification(a, b);

    /// <summary>Whether a description is an item treated as elementary (§2023:14.8.2.1: a bit or national group is one) that is
    /// neither of class object or pointer nor a value without storage, a side of a pair whose length the first rule of
    /// §2023:14.8.2.3.2 and of §2023:14.8.2.3.3 measures, and of an elementary returning pair (§2023:14.8.3.3).
    /// <para>An index data item is one. It is a SET receiver (<see cref="SetClass"/>), but the paragraph that
    /// sends a pair to rules 1 and 2 names only two classes: "If neither the formal parameter nor the argument is of class
    /// object or pointer, the conformance rules are the following" (§2002:14.7.1.2.1; §2023:14.8.2.3.2 adds message-tag, and
    /// index is still not named). So a BY REFERENCE
    /// index formal meets rule 2's "same ... PICTURE, USAGE" clauses, and a PIC 9 argument, whose USAGE differs, does not
    /// conform.</para></summary>
    internal static bool IsElementaryData(ActivationDescription d) =>
        d.Shape is ActivationShape.Elementary or ActivationShape.AsIfElementaryGroup
        && SetClass(d) is null or ActivationCategory.Index;

    /// <summary>The class a SET statement receives a description into (§2023:9.3.6 rule 6's "usage OBJECT REFERENCE,
    /// POINTER or INDEX"; POINTER read as the class, §2023:8.5.2.1 Table 2's three pointer categories, since a
    /// program-pointer or function-pointer receiver is no MOVE operand either, §2023:14.9.25.3 SR1): "object", the pointer
    /// category, "index", or null for a description a MOVE receives.</summary>
    internal static string? SetClass(ActivationDescription d) =>
        d.Shape is ActivationShape.ObjectReference ? ActivationCategory.Object
        : d.Shape is ActivationShape.Elementary && d.Category is ActivationCategory.DataPointer
            or ActivationCategory.ProgramPointer or ActivationCategory.FunctionPointer or ActivationCategory.Index
            ? d.Category
            : null;

    /// <summary>§2023:9.3.6 rule 6: is a SET of <paramref name="sending"/> into <paramref name="receiving"/> (of SET class
    /// <paramref name="setClass"/>) valid by ISO §2023:14.9.39.3?
    /// <list type="bullet">
    /// <item>object, Format 5 SR9: "Identifier-4 shall be an object reference", and SR10 / SR12 / SR14's CLASS
    /// conditions, the sender's class the receiver's class or a subclass, an interface it implements, the ONLY and
    /// FACTORY phrases, through the one table both phases ask (<see cref="ObjectReferenceSet.Refusal"/>), over the class
    /// facts each description carries (<see cref="ActivationDescription.ObjectClasses"/>,
    /// <see cref="ActivationDescription.ObjectInterfaces"/>). A method returning an object of an unrelated class is
    /// therefore not a match, and the search ends in EC-OO-METHOD (§2023:9.3.6 6)).</item>
    /// <item>index, Format 1 SR2: "Identifier-2 shall reference a data item of class index".</item>
    /// <item>data-pointer, Format 7 SR17 / SR19: a data-pointer, and a restricted one on either side needs the other
    /// "restricted to the same type".</item>
    /// <item>program-pointer, Format 9 SR21 / SR22: a program-pointer, and a restricted receiver needs a sender whose
    /// program-prototype has the same signature; an unrestricted receiver takes any.</item>
    /// <item>function-pointer, Format 8 SR20: "The function-prototypes associated with identifier-12 and
    /// identifier-13 shall have the same signature". The prototype of <c>ADDRESS OF FUNCTION identifier-1</c> is the one the content of
    /// identifier-1 names when the statement runs (§2023:8.4.3.12.4 GR1), so <paramref name="sending"/> is what <see cref="SentAddress"/> gives.</item>
    /// <item>the predefined NULL, which is no data item and has no CLASS of its own here: it is the null object
    /// reference opposite an object reference (SR10 to SR14 each list it among their senders) and the null address opposite any
    /// class pointer, restricted or not (SR19, SR20 and SR22: "shall be the predefined address NULL or shall reference ..."), and
    /// no sender of an index item, whose Formats 1 and 2 list none.</item>
    /// </list>
    /// A pointer's restriction here is what it may contain, <see cref="ActivationDescription.ContentRestriction"/>
    /// (<see cref="ActivationDescription.Unrestricted"/> for none): for a prototype pointer the signature class of its
    /// prototype (§2023:13.18.60.4 GR25 / GR26), so two differently named prototypes of one signature share one restriction
    /// and the pair is admitted, which is what "the same signature" of SR20 / SR22 asks; for a
    /// data-pointer its TYPE identity. This is the SET relation's alone; the identity rules ask the TO phrase by name
    /// (<c>ArgumentConformance.RestrictedPointerTypeViolation</c>).</summary>
    internal static bool MaySet(string setClass, ActivationDescription receiving, ActivationDescription sending, ConformanceClauses clauses)
    {
        // The predefined NULL has the class of the item it is associated with (§2023:8.4.3.10.4 GR1-GR3; §2023:8.4.3.7.3 SR2): a SET sends it to
        // every pointer and object reference, restricted or not, and to no index.
        if (sending.Shape is ActivationShape.PredefinedNull) return setClass != ActivationCategory.Index;
        if (!string.Equals(SetClass(sending), setClass, StringComparison.Ordinal)) return false;
        return setClass switch
        {
            ActivationCategory.ProgramPointer => receiving.ContentRestriction == ActivationDescription.Unrestricted
                                                 || SamePointerRestriction(receiving.ContentRestriction, sending.ContentRestriction, clauses),
            ActivationCategory.DataPointer or ActivationCategory.FunctionPointer =>
                SamePointerRestriction(receiving.ContentRestriction, sending.ContentRestriction, clauses),
            ActivationCategory.Object => ObjectReferenceSet.Refusal(ObjectOperand(sending), ObjectOperand(receiving), ObjectReferenceSet.Rules2023) is null,
            _ => true,   // index: SR2 asks only the class, which SetClass compared
        };
    }

    /// <summary>The sending operand of the SET that passes an argument BY CONTENT or BY VALUE, when its value is known. The one description a value
    /// completes is <c>ADDRESS OF FUNCTION identifier-1</c>'s: "Identifier-1 shall reference a function prototype specified in the REPOSITORY
    /// paragraph" (§2023:8.4.3.12.4 GR1), so a prototype is associated with it, as §2023:14.9.39.3 SR20 asks, but only its content says which. The
    /// address then has the signature of the function it located, or is the predefined address NULL when it located none (GR4). Every other address
    /// has its restriction when it is compiled: a function-prototype-name's by GR3, a function-pointer item's by its USAGE clause, and a
    /// program-address-identifier that names no prototype has none, because no rule of §2023:8.4.3.13.4 gives its operand one.</summary>
    /// <param name="described">The argument as its statement was compiled.</param>
    /// <param name="value">The value it has.</param>
    internal static ActivationDescription SentAddress(ActivationDescription described, ManagedPointer? value)
    {
        if (described is not { Shape: ActivationShape.Elementary, Category: ActivationCategory.FunctionPointer, ContentRestriction: ActivationDescription.Unrestricted }
            || value is not ManagedPointer<FunctionPointer> { Value: var address }) return described;
        return address.IsNull ? new ActivationDescription { Shape = ActivationShape.PredefinedNull }
            : RunUnit.Current.Programs.Addresses.SignatureOf(address) is { } signature ? described with { ContentRestriction = signature }
            : described;
    }

    /// <summary>The SET relation's "same restriction" for two class pointers, §2023:14.9.39.3 SR19 ("restricted to the same
    /// type"), SR20 and SR22 ("the same signature"), over their <see cref="ActivationDescription.ContentRestriction"/>s, and
    /// so the rules that send to SET: §2023:14.8.2.3.3 ("the same as if a SET statement were performed") and §2023:9.3.6 match rules
    /// 4 c), 5 c) and 6: the restrictions are equal. Every prototype a restricted pointer names has a compile-time
    /// signature, the group's, or the external repository entry's (ISO §2023:12.3.8.4 GR10c / GR11 c), read from the
    /// assembly that publishes it), so a program- or function-pointer's restriction is
    /// always its signature class and a pair is the same exactly when the classes are (there is no
    /// "no compile-time signature" arm). The identity rules, §2023:14.8.2.3.2's "of the same type"
    /// (<c>ArgumentConformance.RestrictedPointerTypeViolation</c>) and the clause identity of §2023:9.3.6 3) e) and §2023:14.8.3.3, compare the TO
    /// phrase by the prototype it names and never ask a signature.</summary>
    private static bool SamePointerRestriction(string a, string b, ConformanceClauses clauses) => TypeIdentityText.Same(a, b, clauses);

    /// <summary>An object-reference description as the §2023:14.9.39 Format 5 table reads it. An ACTIVE-CLASS description
    /// names its containing class through its class facts (the first of <see cref="ActivationDescription.ObjectClasses"/>),
    /// since the class is not part of the description's §2023:9.3.6 3) d) identity (<see cref="ActivationDescription.ObjectName"/>
    /// is null for it).</summary>
    internal static ObjectReferenceOperand ObjectOperand(ActivationDescription d) =>
        new(d.ObjectKind,
            d.ObjectKind is ObjectReferenceKind.ActiveClass ? d.ObjectClasses is [var containing, ..] ? containing : null
                : d.ObjectName,
            d.Factory, d.Only, d.ObjectClasses, d.ObjectInterfaces);

    /// <summary>§2023:9.3.6 rule 7 and §2023:14.8.2.3.3 rule 2 d): is a MOVE of <paramref name="sending"/> to
    /// <paramref name="receiving"/> valid by ISO §2023:14.9.25.3? Its syntax rules over two descriptions, in SR order: SR1
    /// (neither of class index, object or pointer), SR2 (a
    /// strongly-typed group receiver takes only a group of the same type), SR5's SPACE arm / SR6 / SR7 (SPACE into a
    /// numeric or numeric-edited receiver, a figurative constant into an alphabetic or a boolean receiver), SR8 (a
    /// binary-char/-short/-long/-double sender needs a numeric or numeric-edited receiver), SR9 (a variable-length group
    /// only to or from a compatible group, §2023:8.5.1.12) and SR10 (Table 16). SR5-SR7, SR8 and SR10 are the one copy the
    /// compiler's MOVE screens read (<see cref="MoveValidity"/>).
    /// Null when the move is valid, else the rule it breaks.</summary>
    internal static string? MoveViolation(ActivationDescription sending, ActivationDescription receiving, ConformanceClauses c)
    {
        // SR1. The predefined NULL is of class object or pointer (§2023:8.4.3.7.3 SR2, §2023:8.4.3.10.1), whichever it is associated with.
        if (SetClass(sending) is not null || sending.Shape is ActivationShape.PredefinedNull)
            return $"the sending operand is of class index, object or pointer, which no MOVE sends (ISO {c.MoveClass})";
        // The receiving side reaches this only opposite a group: a formal of these classes and an elementary argument take a SET's rules.
        if (SetClass(receiving) is not null)
            return $"the receiving operand is of class index, object or pointer, which no MOVE stores into (ISO {c.MoveClass})";
        // A message-tag reaches only a message-tag: §2023:14.8.2.3.3 sends it to this MOVE, which SR1 forbids both ways, though §2023:14.9.23.3 SR15 passes one
        // BY VALUE, so the pair of two is admitted as a SET's is (§2023:14.9.39.1) and the pair of one is refused.
        if (IsMessageTag(sending) != IsMessageTag(receiving))
            return $"the {(IsMessageTag(sending) ? "sending" : "receiving")} operand is of class message-tag, which no MOVE takes (ISO {c.MoveClass})";
        // "a group item of the same type": a strongly-typed one, or below COBOL-2023 a weakly-typed group of an equivalent
        // declaration (§2002:8.5.3 p6 has no STRONG conjunct), whose description carries its type identity too.
        if (receiving.Shape is ActivationShape.StrongGroup
            && !TypeIdentityText.Same(receiving.StrongType, sending.StrongType, c))
            return $"the sending operand shall be a group item of the same type (ISO {c.MoveStrongType})"; // SR2
        if (FigurativeSenderOf(sending) is { } figurative                                                     // SR5-SR7
            && MoveValidity.FigurativeRefusal(figurative, receiving.Table16, c.Move) is { } figurativeWhy)
            return figurativeWhy;
        if (MoveValidity.BinaryWidthRefusal(sending.BinaryWidth, receiving.Table16, c.Move) is { } binaryWhy)       // SR8
            return binaryWhy;
        if ((sending.Shape is ActivationShape.VariableLengthGroup || receiving.Shape is ActivationShape.VariableLengthGroup)
            && VariableLengthViolation(sending, receiving, "sending item", "receiving item", c) is { } lengthWhy)
            return lengthWhy + $" (ISO {c.MoveVariableLength})";                                                      // SR9
        return MoveValidity.Table16Refusal(sending.Table16, receiving.Table16, c.Move);                               // SR10
    }

    private static bool IsMessageTag(ActivationDescription d) =>
        d.Shape is ActivationShape.Elementary && d.Category is ActivationCategory.MessageTag;

    /// <summary>The §2023:14.9.25.3 sender a figurative-constant or ALL-literal argument stands for, or null when
    /// <paramref name="d"/> is no such argument.</summary>
    internal static FigurativeSender? FigurativeSenderOf(ActivationDescription d) =>
        d.Shape is ActivationShape.Literal ? ActivationCategory.FigurativeSenderOf(d.Category) : null;

    /// <summary>The side of a §2023:14.8.3.2 alphanumeric-group pair: an alphanumeric group, or an elementary item of
    /// category alphanumeric (whose <see cref="ActivationDescription.Positions"/> is its length).</summary>
    internal static bool IsAlphanumericGroupPartner(ActivationDescription d) =>
        d.Shape is ActivationShape.AlphanumericGroup
        || d.Shape is ActivationShape.Elementary && d.Category is ActivationCategory.Alphanumeric;

    /// <summary>§2023:14.8.3.3 "Additionally" 2) / 3): a bit group and a bit group or elementary bit item, a national group
    /// and a national group or elementary national item, of the same number of positions.</summary>
    internal static bool AsIfElementaryPartners(ActivationDescription a, ActivationDescription b)
    {
        static bool Partner(ActivationDescription group, ActivationDescription other) =>
            SameLength(other, group)
            && (other.Shape is ActivationShape.AsIfElementaryGroup
                    ? string.Equals(other.Category, group.Category, StringComparison.Ordinal)
                    : other.Shape is ActivationShape.Elementary
                      && string.Equals(other.Usage, group.Usage, StringComparison.Ordinal));
        return a.Shape is ActivationShape.AsIfElementaryGroup ? Partner(a, b) : Partner(b, a);
    }

    /// <summary>§2023:14.8.2.2 / §2023:14.8.3.2: "If either … is a variable length group, … shall be compatible, as described
    /// in 8.5.1.12", the one §2023:8.5.1.12 walk (<see cref="GroupCompatibility.Walk(GroupAtom[], GroupAtom[], GroupCharTally)"/>, the walk the compiler's bind-time
    /// screen asks) over the atoms both descriptions carry. A variable-length group is compatible only with a GROUP
    /// (§2023:8.5.1.12.1: "unless the other operand is a compatible group"). A fixed-length partner is converted over the two
    /// shapes by the same walk (<see cref="VarGroupConversion.Reshape"/>), so the walk is the whole
    /// compatibility question; <paramref name="widths"/>, when not null, receives the pair-relative character lengths
    /// (<paramref name="a"/>'s first) that §2023:14.8.2.2 SR1 compares opposite a fixed group; <paramref name="c"/> is the
    /// edition's table the reason cites. Null when compatible.</summary>
    internal static string? VariableLengthViolation(ActivationDescription a, ActivationDescription b, string aRole,
        string bRole, ConformanceClauses c, GroupCharTally? widths = null)
    {
        string Refusal(string why) => $"the {aRole} ({a}) and the {bRole} ({b}) are not compatible: {why}";
        if (!IsGroupPartner(a) || !IsGroupPartner(b))
            return Refusal($"a variable-length group is compatible only with a group (ISO {c.VariableLengthGeneral})");
        if (GroupCompatibility.Walk(AtomsOf(a), AtomsOf(b), tally: widths) is { } why)
            return Refusal($"{GroupMismatchText(why)} (ISO {c.VariableLengthGroups})");
        return null;
    }

    /// <summary>A side §2023:8.5.1.12 can pair: a variable-length group or a fixed-length alphanumeric group.</summary>
    private static bool IsGroupPartner(ActivationDescription d) =>
        d.Shape is ActivationShape.VariableLengthGroup or ActivationShape.AlphanumericGroup;

    /// <summary>A group description's atoms: one run of its positions when it carries none (a group with a USAGE BIT
    /// leaf).</summary>
    internal static GroupAtom[] AtomsOf(ActivationDescription d) => d.Atoms ?? GroupCompatibility.FixedRun(d.Positions);

    /// <summary>A §2023:8.5.1.12 reason in run-time words: the descriptions carry no item names, so it names the rule and the
    /// relative byte position.</summary>
    private static string GroupMismatchText(GroupMismatch m) => m.Kind switch
    {
        GroupMismatchKind.DynamicLengthUnpaired =>
            $"a dynamic-length item at relative byte position {m.Position} has no dynamic-length item opposite it",
        GroupMismatchKind.DynamicLengthBeyondEnd =>
            "a dynamic-length item lies beyond the last byte of the other group",
        GroupMismatchKind.DynamicTableOppositeNonTable or GroupMismatchKind.DynamicTableUnpaired =>
            $"a dynamic-capacity table at relative byte position {m.Position} has no table opposite it",
        GroupMismatchKind.ElementBytesDiffer =>
            $"the corresponding tables at relative byte position {m.Position} have elements of different byte lengths",
        _ => $"the corresponding tables at relative byte position {m.Position} have incompatible elements",
    };
}
