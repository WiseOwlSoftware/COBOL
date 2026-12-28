// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>Which shape of data description an <see cref="ActivationDescription"/> describes: the arm of the two
/// relations (<see cref="ActivationMatch"/>, <see cref="ArgumentConformance"/>, <see cref="ReturningConformance"/>) that decides it.</summary>
public enum ActivationShape
{
    /// <summary>A spelled OMITTED argument (ISO §2023:14.9.23.2): it has no description, and §2023:9.3.6 match rule 3 b)
    /// admits it against an OPTIONAL formal only.</summary>
    Omitted,
    /// <summary>An elementary item that is not an object reference (every PICTURE category, the class-pointer
    /// usages).</summary>
    Elementary,
    /// <summary>An object reference (§2023:13.18.60.2): <see cref="ActivationDescription.ObjectKind"/> and its phrases.</summary>
    ObjectReference,
    /// <summary>A fixed-length alphanumeric group item that is not strongly typed.</summary>
    AlphanumericGroup,
    /// <summary>A bit group or national group, "treated as an elementary item" at the activation boundary (ISO
    /// §2023:14.8.2.1 / §2023:14.8.3.1 NOTE).</summary>
    AsIfElementaryGroup,
    /// <summary>A variable-length group (§2023:8.5.1.12.1) that is not strongly typed.</summary>
    VariableLengthGroup,
    /// <summary>A strongly-typed group item (§2023:8.5.3): its class and category are its type-name (§2023:8.5.2.1).</summary>
    StrongGroup,
    /// <summary>A BY CONTENT / BY VALUE argument that is a VALUE with a character image and no storage of the activating
    /// element's: a literal, a figurative constant, an ALL literal or an intrinsic function's value, a numeric one included
    /// (a function-identifier is a MOVE sender, whose digits a plain-group formal's record takes).
    /// <see cref="ActivationDescription.Category"/> is its category (a figurative constant's is
    /// <see cref="ActivationCategory.Figurative"/>, <see cref="ActivationCategory.FigurativeZero"/>,
    /// <see cref="ActivationCategory.FigurativeSpace"/> or <see cref="ActivationCategory.FigurativeBoolean"/>, whose category
    /// the receiving context chooses, §2023:8.3.3.6.4 GR1) and <see cref="ActivationDescription.Table16"/> its §2023:14.9.25.3 Table 16
    /// row.</summary>
    Literal,
    /// <summary>A BY CONTENT / BY VALUE argument that is an arithmetic expression: a numeric COMPUTE sender that is no MOVE
    /// sender, with no character image, so a group formal's §2023:14.9.25.4 GR4 character copy has nothing to copy.
    /// A numeric FUNCTION's value is not one (<see cref="Literal"/>).</summary>
    Expression,
    /// <summary>The predefined NULL written as an argument (§2023:8.4.3.10.3 SR1a): an identifier whose category is the
    /// formal's class, so only a formal of class pointer or object reference takes it, by a SET (§2023:14.8.2.3.3).</summary>
    PredefinedNull,
}

/// <summary>The §2023:13.18.60.2 kind of an object-reference description.</summary>
public enum ObjectReferenceKind
{
    /// <summary>Not an object reference.</summary>
    None,
    /// <summary>A universal object reference (no class or interface phrase).</summary>
    Universal,
    /// <summary>Described with an interface-name.</summary>
    Interface,
    /// <summary>Described with an object-class-name.</summary>
    ObjectClass,
    /// <summary>Described with the ACTIVE-CLASS phrase.</summary>
    ActiveClass,
}

/// <summary>The ISO §2023:8.5.2 class-and-category names an <see cref="ActivationDescription.Category"/> carries that the
/// relations themselves read (every other category name is compared only for equality). §2023:8.5.2.1: "an alphanumeric
/// group item has class and category alphanumeric", a bit group boolean, a national group national.</summary>
public static class ActivationCategory
{
    /// <summary>Category alphanumeric: the elementary partner of an alphanumeric group (§2023:14.8.2.2 / §2023:14.8.3.2).</summary>
    public const string Alphanumeric = "alphanumeric";
    /// <summary>Class and category boolean.</summary>
    public const string Boolean = "boolean";
    /// <summary>Class and category national.</summary>
    public const string National = "national";
    /// <summary>Class object (an object reference).</summary>
    public const string Object = "object";
    /// <summary>Class pointer, category data-pointer.</summary>
    public const string DataPointer = "data-pointer";
    /// <summary>Class pointer, category program-pointer.</summary>
    public const string ProgramPointer = "program-pointer";
    /// <summary>Class pointer, category function-pointer.</summary>
    public const string FunctionPointer = "function-pointer";
    /// <summary>Class and category index (a USAGE INDEX item).</summary>
    public const string Index = "index";
    /// <summary>Category message-tag (§2023:8.5.2.1 Table 2).</summary>
    public const string MessageTag = "message-tag";
    /// <summary>Class and category numeric: the sending operand a COMPUTE takes (§2023:8.8.1.1; §2023:14.8.2.3.3 rule 2 a)).</summary>
    public const string Numeric = "numeric";
    /// <summary>A figurative constant or an ALL literal of which no fact is stated (a <see cref="ActivationShape.Literal"/>; <see cref="OfFigurative"/> adds a word for
    /// each fact the MOVE rules read): an alphanumeric value whose category the receiving context chooses
    /// (§2023:8.3.3.6.4 GR1), which §2023:14.9.25.3 SR7 keeps out of a boolean receiver.</summary>
    public const string Figurative = "figurative";
    /// <summary>The figurative constant ZERO (a <see cref="ActivationShape.Literal"/>): a <see cref="Figurative"/> that is
    /// also the one figurative constant a COMPUTE takes as a sending operand (§2023:8.8.1.1), that §2023:14.9.25.3 SR6 keeps out of
    /// an alphabetic receiver, and whose characters are boolean zeros in a boolean context (§2023:8.3.3.6.4 GR4).</summary>
    public const string FigurativeZero = "figurative-zero";
    /// <summary>An ALL literal every one of whose characters is a boolean character ('0' or '1'; a
    /// <see cref="ActivationShape.Literal"/>): a <see cref="Figurative"/> that §2023:14.9.25.3 SR7 lets move to a boolean
    /// receiver.</summary>
    public const string FigurativeBoolean = "figurative-boolean";
    /// <summary>The figurative constant SPACE (a <see cref="ActivationShape.Literal"/>): a <see cref="Figurative"/> that
    /// §2023:14.9.25.3 SR5 keeps out of a numeric or numeric-edited receiver at every edition.</summary>
    public const string FigurativeSpace = "figurative-space";

    /// <summary>What a figurative category says after <see cref="Figurative"/> for each fact of its §2023:14.9.25.3 sender, in the order the facts are
    /// written: the one table both directions read (<see cref="OfFigurative"/> when the compiler describes an argument, <see cref="FigurativeSenderOf"/>
    /// when a relation asks the MOVE rules of it), so a fact cannot exist on one side only.</summary>
    private static readonly (string Suffix, FigurativeSender Fact)[] FigurativeFacts =
    [
        ("-zero", FigurativeSender.Zero),
        ("-space", FigurativeSender.Space),
        ("-boolean", FigurativeSender.BooleanCharacters),
        ("-digits", FigurativeSender.Digits),
        ("-string", FigurativeSender.MultiCharacter),
        ("-accepted", FigurativeSender.RemovedMovesAccepted),
    ];

    /// <summary>The category of a figurative-constant or ALL-literal argument whose §2023:14.9.25.3 sender is
    /// <paramref name="sender"/>.</summary>
    /// <param name="sender">What §2023:14.9.25.3 asks of the figurative constant or ALL literal as a sender.</param>
    public static string OfFigurative(FigurativeSender sender) =>
        Figurative + string.Concat(FigurativeFacts.Where(f => sender.HasFlag(f.Fact)).Select(f => f.Suffix));

    /// <summary>The §2023:14.9.25.3 sender a figurative <paramref name="category"/> stands for, or null when the category is
    /// no figurative one.</summary>
    /// <param name="category">The category name an activation description carries, or null for none.</param>
    public static FigurativeSender? FigurativeSenderOf(string? category)
    {
        if (category is null || !category.StartsWith(Figurative, StringComparison.Ordinal)) return null;
        var rest = category.AsSpan(Figurative.Length);
        var sender = FigurativeSender.Other;
        foreach (var (suffix, fact) in FigurativeFacts)
            if (rest.StartsWith(suffix, StringComparison.Ordinal))
            {
                sender |= fact;
                rest = rest[suffix.Length..];
            }
        return rest.IsEmpty ? sender : null;
    }

    /// <summary>How a refusal names a figurative argument.</summary>
    internal static string Spelled(FigurativeSender sender) =>
        sender.HasFlag(FigurativeSender.Zero) ? "the figurative constant ZERO"
        : sender.HasFlag(FigurativeSender.Space) ? "the figurative constant SPACE"
        : sender.HasFlag(FigurativeSender.BooleanCharacters) ? "an ALL literal of boolean characters"
        : "a figurative constant or an ALL literal";
}

/// <summary>
/// The description of one operand of an activation, as it crosses a UNIVERSAL object-reference dispatch.
/// Through a universal receiver the method is chosen at run time (ISO §2023:9.3.6: "it is the
/// class of the actual object referenced at runtime that is used in resolving a method invocation"), so both sides'
/// descriptions must travel to the generated <c>__CobolInvoke</c> switch, which asks the standard's two relations of
/// them, §2023:9.3.6's match (resolution; a failure is EC-OO-METHOD after the INHERITS walk) and §2023:14.8.2 / §2023:14.8.3's
/// conformance (asked of the bound method by §2023:14.9.23.4 GR7c; a failure is EC-OO-UNIVERSAL): <see cref="ActivationMatch"/>
/// and <see cref="ArgumentConformance"/> / <see cref="ReturningConformance"/>.
/// <para>The same description crosses a CALL. A CALL whose activated program is located by name at run
/// time has no compile-time formal to check an argument against (a dynamic Format-1 CALL, or a program-prototype whose
/// details §2023:12.3.8.4 GR10c takes from the external repository) so §2023:14.9.4.4 GR3d's "rules for conformance specified
/// in 14.8.2, Parameters and 14.8.3, Returning items" are asked at call initiation: the activating element states each
/// argument's and its RETURNING item's description on its <see cref="CobolArg"/>, the activated program registers its
/// formals' and its RETURNING item's (<see cref="BoundaryItem.Description"/>), and <see cref="ArgumentConformance.CallArgumentViolation"/> /
/// <see cref="ReturningConformance.CallReturningViolation"/> compare them. A BY CONTENT or BY VALUE argument with no
/// storage is described as the value it is (<see cref="ActivationShape.Literal"/>, <see cref="ActivationShape.Expression"/>,
/// <see cref="ActivationShape.PredefinedNull"/>).</para>
/// <para>A description is not one string compared for equality, which could answer only "the two strings are
/// equal": that is neither relation. Match rule 3 e) is an identity of a clause
/// list (a group carries none of the clauses, so two groups match whatever their sizes and a group never matches a
/// <c>PIC X(n)</c>), and conformance is not identity (§2023:14.8.2.2 SR1 admits a smaller formal group, §2023:8.5.1.12.3
/// admits a dynamic-capacity table opposite a fixed one). Every field here is read by one of the two relations.</para>
/// <para>The compiler builds every description in one place (<c>ActivationDescriptions</c>) from the data
/// description entry; the generated code constructs it with an object initializer. It is a record so that a fact only
/// the run time knows, the length of an argument whose length is a run-time value (<see cref="PositionsAreMaximum"/>),
/// is set with <c>with</c>, never by a second field-by-field copy.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed record ActivationDescription
{
    /// <summary>The parameterless constructor generated code calls.</summary>
    [GeneratedCodeCallable]
    public ActivationDescription() { }

    /// <summary>The spelled OMITTED argument's description.</summary>
    [GeneratedCodeCallable]
    public static ActivationDescription Omitted { get; } = new() { Shape = ActivationShape.Omitted };

    /// <summary>Which arm of the relations decides this operand.</summary>
    [GeneratedCodeCallable]
    public ActivationShape Shape { get; init; }

    /// <summary>ISO §2023:9.3.6 match rule 3 c) "is the same class and category": the §2023:8.5.2 class and category of the
    /// item. A strongly-typed group's is its type-name (§2023:8.5.2.1), a bit / national group's is boolean / national,
    /// an alphanumeric group's alphanumeric.</summary>
    [GeneratedCodeCallable]
    public string Category { get; init; } = "";

    /// <summary>The <see cref="Clauses"/> and the <see cref="ContentRestriction"/> of a class pointer described without a
    /// TO phrase (an unrestricted pointer).</summary>
    public const string Unrestricted = "*";

    /// <summary>ISO §2023:9.3.6 match rule 3 e): the identity of "the same ALIGNED, ANY LENGTH, BLANK WHEN ZERO, DYNAMIC
    /// LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses", the ALIGNED clause apart (<see cref="Aligned"/>), with rule 3 e) 1.'s currency strings and 2.'s
    /// DECIMAL-POINT IS COMMA state folded into the PICTURE part, as one canonical text (empty for a group, which
    /// carries none of the clauses); §2023:14.8.2.3.2 rule 2 and §2023:14.8.3.3 ask the same identity. A class pointer's USAGE
    /// clause carries its TO phrase, compared by what it names: <c>TO</c> a data-pointer's TYPE identity, or <c>TO</c> the
    /// folded externalized name of a program- or function-pointer's prototype, never that prototype's signature, which is
    /// the SET relation's question (<see cref="ContentRestriction"/>; docs/conformance D-RP1: the standard
    /// lists exceptions for the clause texts that match on meaning, and none for the TO phrase); <see cref="Unrestricted"/>
    /// for none. The LOCALE phrase's external identification is not an identity (<see cref="LocaleExternal"/>).</summary>
    [GeneratedCodeCallable]
    public string Clauses { get; init; } = "";

    /// <summary>Whether a bit item or a bit group is described with the ALIGNED clause, which no other item may be (§2023:13.18.1.3 SR1). Stated at every
    /// edition and compared by COBOL-2023's rules alone (<see cref="ConformanceClauses.ComparesStrongAndAligned"/>).</summary>
    [GeneratedCodeCallable]
    public bool Aligned { get; init; }

    /// <summary>ISO §2023:13.18.60.4 GR23 / GR25 / GR26, what a restricted class pointer may contain, the restriction the SET
    /// relation compares (§2023:14.9.39.3 SR19 "a data-pointer restricted to the same type", SR20 / SR22 "the same signature")
    /// and with it every rule that sends to SET (§2023:14.8.2.3.3; §2023:9.3.6 match rules 4 c), 5 c) and 6): <c>TO</c> a
    /// data-pointer's TYPE identity (its <see cref="Clauses"/>), or the signature class of a program- or function-pointer's
    /// prototype, every prototype has one, since a REPOSITORY specifier that no provider answers is refused
    /// (REPO-1), and <see cref="Unrestricted"/> for an unrestricted pointer. Empty for every
    /// item that is not of class
    /// pointer.</summary>
    [GeneratedCodeCallable]
    public string ContentRestriction { get; init; } = "";

    /// <summary>ISO §2023:14.8.2.3.2's class-pointer paragraph, "If either is a restricted pointer, both shall be restricted and
    /// of the same type": the §2023:8.5.3.1 type identity of a restricted pointer that is a typed item, the type declaration its
    /// TYPE clause references, keyed so two descriptions are "of the same type" exactly when they are equal (§2023:13.18.60.3
    /// SR18 / SR19 require the TYPEDEF clause on every entry that restricts a data- or program-pointer, so such an item
    /// is always typed). Null for an untyped item (a FUNCTION-POINTER TO entry, which no TYPEDEF rule governs, or the
    /// unique item an address-identifier creates, each of the type its USAGE clause states, so that only the clauses are
    /// compared opposite it) and for every item that is not a restricted pointer.</summary>
    [GeneratedCodeCallable]
    public string? PointerType { get; init; }

    /// <summary>The <see cref="Clauses"/> as a reader spells them: one phrase per clause the item is described with,
    /// in the words of its data description entry (<c>PICTURE 9(6)</c>, <c>USAGE PACKED-DECIMAL</c>, <c>JUSTIFIED</c>,
    /// <c>USAGE POINTER TO T-REC</c>, …), the source element's <c>DECIMAL-POINT IS COMMA</c> and currency string
    /// among them (§2023:9.3.6 match rule 3 e) 1. / 2.). Never compared: <see cref="Clauses"/> is the identity. A refusal
    /// quotes the description (<see cref="ToString"/>) and names the clause that differs
    /// (<see cref="ActivationMatch.MatchViolation"/>) with these, so no identity key (a type declaration's
    /// layout, a PICTURE identity's packed fields) reaches a user's diagnostic. Null for a
    /// shape that is described by no clause.</summary>
    [GeneratedCodeCallable]
    public string[]? ClausePhrases { get; init; }

    /// <summary>ISO §2023:9.3.6 match rule 3 e) 3. b.: the external identification of the PICTURE clause's LOCALE phrase,
    /// the external-locale-name or literal value as written, or null for a LOCALE phrase without a locale-name and
    /// for a picture with no LOCALE phrase (the presence and SIZE of the phrase are in <see cref="Clauses"/>).</summary>
    [GeneratedCodeCallable]
    public string? LocaleExternal { get; init; }

    /// <summary>True when <see cref="LocaleExternal"/> came from a literal (compared character for character) rather
    /// than an external-locale-name word (§2023:8.1.3.2 GR3a, compared without regard to case).</summary>
    [GeneratedCodeCallable]
    public bool LocaleFromLiteral { get; init; }

    /// <summary>True when the item is described with the ANY LENGTH clause (§2023:13.18.2): §2023:14.9.23.4 GR7c bars it from
    /// a method bound through a universal receiver.</summary>
    [GeneratedCodeCallable]
    public bool AnyLength { get; init; }

    /// <summary>The <see cref="Clauses"/> this elementary item would carry were it described with the ANY LENGTH clause,
    /// its PICTURE the one symbol its character-string repeats (§2023:13.18.2.3 SR1) and its length unstated, or null when
    /// the character-string repeats no single symbol, so that no ANY LENGTH item has its PICTURE clause. ISO §2023:14.8.2.3.2
    /// "Additionally" d) makes an ANY LENGTH formal's length "considered to match the length of the corresponding
    /// argument", and every other clause is still compared, so §2023:9.3.6 match rule 3 e)'s ANY LENGTH item
    /// (<see cref="ActivationMatch.MatchViolation"/>) compares this with the ANY LENGTH formal's <see cref="Clauses"/>
    /// (docs/conformance D-RM1 b)).</summary>
    [GeneratedCodeCallable]
    public string? AnyLengthClauses { get; init; }

    /// <summary>The item's character positions: an alphanumeric group's image width (§2023:14.8.2.2 SR1 / §2023:14.8.3.2 compare
    /// it), a bit / national group's boolean / national positions (§2023:14.8.2.3.2 "Additionally" b) / c)), an elementary item's
    /// positions and a reference-modified operand's (<see cref="Slice"/>). Zero for every other shape. The length of an item can be a run-time
    /// value (<see cref="PositionsAreMaximum"/>).</summary>
    [GeneratedCodeCallable]
    public int Positions { get; init; }

    /// <summary>Whether <see cref="Positions"/> are the most the item can have, because its length is a run-time value and the description is made at compile time:
    /// a DYNAMIC LENGTH item's maximum size (§2023:8.5.1.10.1), the largest character string the run time holds for an ANY LENGTH item, whose
    /// description fixes no bound (§2023:13.18.2.4 GR1), and the longest slice of a reference-modified operand whose length is not constant
    /// (docs/conformance D-RM1). It is the measure of §2023:14.8.2.2 rule 1, which counts such an item as it counts an occurs-depending group ("the maximum length
    /// is used"), and no rule that asks for the same length finds the item to be as long as another
    /// (<see cref="ActivationClauses.SameLength"/>). An argument compared when the statement runs states its length then, with this false.</summary>
    [GeneratedCodeCallable]
    public bool PositionsAreMaximum { get; init; }

    /// <summary>Whether the operand is reference-modified, the unique data item of §2023:8.4.3.3.4 GR5 and GR6. A slice is an elementary item of
    /// identifier-1's class, category and usage, described as an item whose PICTURE repeats the symbol of its category once a position,
    /// and with no other clause (docs/conformance D-RM1). The length is a run-time value, so that description is stated in its
    /// <see cref="AnyLengthClauses"/> form and the length in <see cref="Positions"/>; <see cref="Clauses"/> is empty.</summary>
    [GeneratedCodeCallable]
    public bool Slice { get; init; }

    /// <summary>An elementary item's USAGE (the clause's name): the half of §2023:14.8.3.3 "Additionally" 2) / 3) that pairs
    /// a bit group with an elementary item of usage BIT and a national group with one of usage NATIONAL; for a bit /
    /// national group, the usage its GROUP-USAGE gives its positions.</summary>
    [GeneratedCodeCallable]
    public string Usage { get; init; } = "";

    /// <summary>The item's heading in ISO §2023:14.9.25.3 Table 16, an elementary item's, a bit / national group's as-if
    /// PICTURE's (§2023:13.18.29.4 GR1b / GR2 b)), or <see cref="Table16Category.None"/> for a group and for every class
    /// SR1 governs. §2023:9.3.6 match rule 7's "may be a sending item in a MOVE statement" reads it
    /// (<see cref="MoveValidity.Table16Refusal"/>). The compiler derives it through the one mapping its
    /// own MOVE screens use (<c>Table16Operand.Heading</c>).</summary>
    [GeneratedCodeCallable]
    public Table16Category Table16 { get; init; }

    /// <summary>True when the item is described with usage binary-char, binary-short, binary-long or binary-double:
    /// §2023:14.9.25.3 SR8's antecedent, which a MOVE from it needs a numeric or numeric-edited receiver for
    /// (<see cref="MoveValidity.BinaryWidthRefusal"/>).</summary>
    [GeneratedCodeCallable]
    public bool BinaryWidth { get; init; }

    /// <summary>A typed group's type identity (<see cref="TypeIdentityText"/>), the same text whatever edition compiled its unit: its
    /// type-name, the position, length and clauses of every elementary item, and a digest of the whole, STRONG and EXTERNAL included. Two
    /// descriptions name "the same type" when they agree in what the edition of the asking statement compares: from COBOL-2023 all of it
    /// (§2023:8.5.3.1), before it all but the digest (§2002:8.5.3 p6 and §2014:8.5.3 do not compare STRONG and EXTERNAL)
    /// (§2023:14.8.2.2 / §2023:14.8.3.2: "both shall be of the same type"). A strongly-typed group always carries it; a
    /// weakly-typed group carries it too, because the sentences that need only one side strongly typed ask it of the other
    /// side, and below COBOL-2023 a weak declaration and a STRONG one of one type-name and layout are one type. Null for an
    /// untyped item.</summary>
    [GeneratedCodeCallable]
    public string? StrongType { get; init; }

    /// <summary>A group's ISO §2023:8.5.1.12 layout as positional atoms (<see cref="GroupAtom"/>: REDEFINES subtrees dropped,
    /// subordinate groups flattened, tables whole with their element's atoms), what the §2023:8.5.1.12 compatibility walk
    /// (<see cref="GroupCompatibility.Walk(GroupAtom[], GroupAtom[], GroupCharTally)"/>) compares and what the carrier conversions between two shapes of group read
    /// (<see cref="UniversalGroupCarrier"/>). Null for a non-group, and for a group with a USAGE BIT leaf (§2023:8.5.1.6.3's
    /// shared-byte runs make a character position non-positional), which then stands as one run of
    /// <see cref="Positions"/>.</summary>
    [GeneratedCodeCallable]
    public GroupAtom[]? Atoms { get; init; }

    /// <summary>An object reference's §2023:13.18.60.2 kind.</summary>
    [GeneratedCodeCallable]
    public ObjectReferenceKind ObjectKind { get; init; }

    /// <summary>The class-name or interface-name of an object reference (folded; null for universal and
    /// ACTIVE-CLASS).</summary>
    [GeneratedCodeCallable]
    public string? ObjectName { get; init; }

    /// <summary>The FACTORY phrase of an object reference.</summary>
    [GeneratedCodeCallable]
    public bool Factory { get; init; }

    /// <summary>The ONLY phrase of an object reference.</summary>
    [GeneratedCodeCallable]
    public bool Only { get; init; }

    /// <summary>True when <see cref="ObjectName"/> is a parameter-name of the parameterized class or interface definition
    /// being bound as itself, not a class-name or interface-name: ISO §2023:9.3.8.2.4 makes each expansion
    /// "treated as if the actual parameter classes or interfaces were substituted for the parameters throughout the class
    /// definition", so whether such a description names the same class as another one is each expansion's question. Only
    /// a skeleton's own binders describe one, and nothing emits a skeleton, so no run-time description carries it; the
    /// pair-mode identity reads it (<see cref="ActivationSignature.SignatureDifference"/>).</summary>
    [GeneratedCodeCallable]
    public bool ObjectNameIsParameter { get; init; }

    /// <summary>The classes an object-reference description's objects belong to, as ISO §2023:14.9.39.3 SR12 a) 2. / b) 2. and
    /// SR10 relate them (<see cref="ObjectReferenceOperand.Classes"/>): the class the description names, for
    /// ACTIVE-CLASS, "the class containing the data item", followed by every class it inherits from, folded. Null for a
    /// universal or interface-name description and for an ACTIVE-CLASS one with no containing class. §2023:9.3.6 match rule
    /// 6 reads it: a method returning an object of an unrelated class is not a match.</summary>
    [GeneratedCodeCallable]
    public string[]? ObjectClasses { get; init; }

    /// <summary>The interfaces an object-reference description's objects implement, as ISO §2023:14.9.39.3 SR10 relates them
    /// (<see cref="ObjectReferenceOperand.Interfaces"/>): for an interface-name description that interface and every
    /// interface it inherits from; for an object-class-name or ACTIVE-CLASS description the §2023:11.8.4 GR2 closure of the
    /// class's IMPLEMENTS clauses (its factory definition's when the FACTORY phrase is written), folded. Null for a
    /// universal description.</summary>
    [GeneratedCodeCallable]
    public string[]? ObjectInterfaces { get; init; }

    /// <summary>A formal parameter described with the OPTIONAL phrase (§2023:9.3.6 match rules 1 and 3 b)).</summary>
    [GeneratedCodeCallable]
    public bool Optional { get; init; }

    /// <summary>A formal parameter specified BY VALUE, never a match for a universal invocation, every argument of
    /// which is BY REFERENCE (§2023:14.9.23.3 SR6; §2023:9.3.6 match rule 3 a)).</summary>
    [GeneratedCodeCallable]
    public bool ByValue { get; init; }

    /// <summary>How the description reads in a refusal: an EC-OO-UNIVERSAL or CALL-lane message at run time and the
    /// typed INVOKE's compile-time COBOL0828, which quote one relation's text.</summary>
    public override string ToString() => Shape switch
    {
        ActivationShape.Omitted => "OMITTED",
        ActivationShape.ObjectReference => ObjectKind switch
        {
            ObjectReferenceKind.Universal => "OBJECT REFERENCE",
            ObjectReferenceKind.Interface => $"OBJECT REFERENCE {ObjectName}",
            ObjectReferenceKind.ActiveClass => $"OBJECT REFERENCE {(Factory ? "FACTORY OF " : "")}ACTIVE-CLASS",
            _ => $"OBJECT REFERENCE {(Factory ? "FACTORY OF " : "")}{ObjectName}{(Only ? " ONLY" : "")}",
        },
        ActivationShape.AlphanumericGroup => $"an alphanumeric group of {Positions} character positions",
        // An alphanumeric group described as the elementary item of its length (§2023:9.3.8.2.3's conformance equivalence).
        ActivationShape.AsIfElementaryGroup when Category is ActivationCategory.Alphanumeric
            => $"an alphanumeric group of {Positions} character positions",
        ActivationShape.AsIfElementaryGroup => $"a {Category} group of {Positions} positions",
        ActivationShape.VariableLengthGroup => $"a variable-length group ({GroupCompatibility.Describe(Atoms ?? [])})",
        // The category is "type:" + the type-name (§2023:8.5.2.1: a strongly-typed group's class and category are its
        // type-name), so the reader is shown the type-name alone.
        ActivationShape.StrongGroup => $"a strongly-typed group of type {Category[(Category.IndexOf(':') + 1)..]}",
        ActivationShape.Literal => Category switch
        {
            _ when ActivationCategory.FigurativeSenderOf(Category) is { } sender => ActivationCategory.Spelled(sender),
            ActivationCategory.Alphanumeric => "an alphanumeric value",
            _ => $"a {Category} value",
        },
        ActivationShape.Expression => "an arithmetic expression",
        ActivationShape.PredefinedNull => "NULL",
        // The unique data item of a reference-modified operand (§2023:8.4.3.3.4 GR6).
        _ when Slice => $"a reference-modified {Category} item"
            + (PositionsAreMaximum ? "" : $" of {Positions} positions")
            + (ClausePhrases is { Length: > 0 } sliced ? $" described with {string.Join(" ", sliced)}" : ""),
        // The clauses are spelled as the entry spells them, never as their identity key.
        _ => ClausePhrases is not { Length: > 0 } phrases ? $"an elementary {Category} item"
            : $"an elementary {Category} item described with {string.Join(" ", phrases)}",
    };
}
