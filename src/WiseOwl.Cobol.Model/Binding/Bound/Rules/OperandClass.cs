// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The class and category of an operand (§2023:8.5.2.1): what class a data item, a literal, a figurative constant, an expression or a
/// function has or can present, and whether two operands can be of one class. Every statement's operand rules, the relation conditions and
/// the §2023:15.3 argument screens (<see cref="IntrinsicArgumentRules"/>) ask here.</summary>
/// <remarks>An operand whose class the source text does not decide has no class here, and no rule refuses it.</remarks>
internal static class OperandClass
{
    /// <summary>The ISO §2023:8.5.2.1 Table-2 class of an operand, or <see langword="null"/> when it is not statically
    /// decidable (an index item and other PIC-less leaves included, those are simply not screened).</summary>
    /// <remarks>
    /// this is a view of <see cref="CandidateClasses"/>, not a second classifier. "The class of this operand"
    /// is the right question only for an operand that has one; a figurative constant does not (§2023:8.3.3.6.4 GR4,
    /// ZERO is "the numeric value '0' … or … the character '0' … DEPENDING ON CONTEXT"). Modelling the answer as
    /// a set and reading the singleton off it keeps both questions on one table.
    /// <para>The two arms below are one table, not two. Everything except a figurative constant and an ALL
    /// literal reaches <see cref="CandidateClasses"/>'s own <c>_ =&gt; ClassOf1(op)</c> arm, so calling
    /// <see cref="ClassOf1"/> directly for those shapes is the same lookup with the one-element array elided:
    /// the two multi-candidate shapes still go through the set. This matters because the §2023:8.8.4.2.2 Format 3
    /// relation screen asks this of both operands of every relation in the program, and a
    /// throwaway array per operand per relation is a bind-path allocation with nothing to show for it. If a
    /// third multi-candidate shape is ever added to <see cref="CandidateClasses"/>, it must be added to the
    /// first arm here as well, hence the type test names the shapes rather than defaulting to them.</para>
    /// </remarks>
    public static Table2Class? ClassOf(BoundOperand op) =>
        op is BoundFigurative or BoundAllLiteral or BoundPredefinedNull
            ? (CandidateClasses(op) is [var only] ? only : null)
            : ClassOf1(op);

    /// <summary>The one ISO §2023:8.8.1.1 operand-class answer: "An arithmetic expression may be an identifier referencing a numeric data item, a numeric literal,
    /// the figurative constant ZERO …", so an operand is admissible in an arithmetic-expression position iff its
    /// class is (or, for a figurative, may be) NUMERIC.
    /// <para>
    /// Expressing the rule over <see cref="CandidateClasses"/> covers the index, pointer, object and bit/national-group
    /// operands in one place. A numeric-edited item is refused by construction (Table 2 puts category numeric-edited in
    /// class alphanumeric, which this table reports as <see cref="Table2Class.NumericEditedDeEditing"/>, never Numeric).
    /// </para>
    /// <para>An empty candidate set means "not statically decidable", and fails open: the screen exists to reject
    /// what the standard names, never to reject what this compiler cannot classify.</para></summary>
    public static bool IsArithmeticOperandClass(BoundOperand op) =>
        CandidateClasses(op) is var set && (set.Length == 0 || set.Contains(Table2Class.Numeric));

    /// <summary>Whether an operand §2023:8.8.1.1 refuses can still be read by the <c>--permissive</c> digit-decoding
    /// extension (an alphanumeric item's digit characters decoded as an unsigned integer). An
    /// item of class object or class pointer (§2023:8.5.2.1 Table 2) holds a REFERENCE, not characters, so there is
    /// nothing to decode and the extension cannot reach it: `COMPUTE N = SELF` or `= O` with O an object reference
    /// goes on to a C# conversion error in the generated program. A boolean operand holds boolean values and no digits, and a figurative constant other than ZERO, or an ALL literal, stands for
    /// characters whose number its context decides (§2023:8.3.3.6.4 GR3), so neither has a number to decode.</summary>
    public static bool IsDigitDecodable(BoundOperand op) =>
        op is not (BoundFigurative { Kind: not 'Z' } or BoundAllLiteral)
        && ClassOf(op) is not (Table2Class.MessageTag or Table2Class.Object or Table2Class.Pointer or Table2Class.Boolean);

    /// <summary>Whether an operand a character position refuses can still be read by the <c>--permissive</c> coercion, as the text of its
    /// value. An item of class index (§2023:8.5.2.1 Table 2) holds an occurrence number the program never writes as characters, and one of
    /// class object, pointer or message-tag a reference: neither has a text.</summary>
    public static bool HasCharacters(BoundOperand op) =>
        ClassOf(op) is not (Table2Class.MessageTag or Table2Class.Object or Table2Class.Pointer or Table2Class.Index);

    /// <summary>Is the operand of class numeric or index in every reading it has: one compared as a number, never as text?</summary>
    public static bool IsNumberOnly(BoundOperand op) =>
        CandidateClasses(op) is { Length: > 0 } classes && Array.TrueForAll(classes, c => c is Table2Class.Numeric or Table2Class.Index);

    /// <summary>Has the operand no numeric reading: is it one compared as text only?</summary>
    public static bool IsTextOnly(BoundOperand op) =>
        CandidateClasses(op) is { Length: > 0 } classes && Array.TrueForAll(classes, c => c is not (Table2Class.Numeric or Table2Class.Index));

    /// <summary>The §2023:8.8.1.1 answer for a resolved data item: the <see cref="ItemClass.ClassOfItem"/> lane, for the
    /// <c>ReferenceResolver</c> fast path that never builds a <see cref="Place"/>.</summary>
    public static bool IsArithmeticOperandClass(DataItem item) =>
        ItemClass.ClassOfItem(item) is not { } cls || cls == Table2Class.Numeric;

    /// <summary>
    /// Every ISO §2023:8.5.2.1 Table-2 class this operand is capable of presenting: a singleton for everything with a
    /// fixed class, empty when the class is not statically decidable, and genuinely plural only for a figurative
    /// constant, whose class is chosen by the context it appears in.
    /// </summary>
    /// <remarks>
    /// <para>
    /// <b>§2023:8.3.3.6.4 GR1 + GR4-GR8, read as the table they are.</b> GR1: "When a figurative constant is used in a
    /// context requiring national characters, the figurative constant represents a national character value.
    /// Otherwise, when a figurative constant represents a character value, the figurative constant represents an
    /// alphanumeric character value." GR4 (Format 1) then makes ZERO the exceptional one: it "represents the
    /// numeric value '0', one or more of the boolean character '0', or one or more of the character '0' in the
    /// computer's runtime coded character set, depending on context." GR5/GR6/GR7/GR8 give SPACE, HIGH-VALUE,
    /// LOW-VALUE and QUOTE a character reading only, none of them names a numeric or boolean value.
    /// </para>
    /// <para>
    /// So the asymmetry is the point, and it is what a scalar column could not express: <b>ZERO is admissible
    /// in a numeric argument position and in a string one; SPACE and its siblings are admissible only in a string
    /// one.</b> §2023:8.3.3.6.3 SR1a says the same thing from the other side ("If the literal is restricted to a
    /// numeric literal, the only figurative constant permitted is ZERO (ZEROS, ZEROES) without the ALL phrase")
    /// and §2023:8.8.1.1 lists exactly one figurative among the operands an arithmetic expression may be built from.
    /// </para>
    /// <para>
    /// <c>ALL literal-1</c> is not class-neutral and is deliberately screened here: SR1a's "without the ALL
    /// phrase" bars even <c>ALL "5"</c> from a numeric position, so it carries its literal's own class and
    /// <c>FUNCTION ABS(ALL "5")</c> is refused at compile time.
    /// </para>
    /// </remarks>
    public static Table2Class[] CandidateClasses(BoundOperand op) => op switch
    {
        // §2023:8.3.3.6.4 GR4: the zero format is the numeric value '0', the boolean character '0', OR the character
        // '0'; GR1 makes that character national in a national context. Four candidates, and the context picks.
        BoundFigurative { Kind: 'Z' } =>
            [Table2Class.Numeric, Table2Class.Alphanumeric, Table2Class.National, Table2Class.Boolean],
        // GR5/GR6/GR7/GR8: SPACE, HIGH-VALUE, LOW-VALUE, QUOTE are character values, alphanumeric by GR1 or
        // national in a national context. Never numeric, never boolean.
        BoundFigurative { Kind: 'S' or 'H' or 'L' or 'Q' } => [Table2Class.Alphanumeric, Table2Class.National],
        // NULL is not a figurative constant: §2023:8.3.3.6.2 lists Formats 1-7 and NULL is none of them. It is the predefined address (§2023:8.4.3.10.1, class pointer) / object reference (§2023:8.4.3.7), an
        // identifier with its own grammar rule and bound node: class pointer, so every
        // class-closed slot of an SR1 context (an INITIALIZE MOVE-form category, a non-slot formal) rejects it.
        BoundPredefinedNull => [Table2Class.Pointer],
        BoundFigurative => [],                                   // an unmodelled kind screens as before: fail open
        // A literal its edition gate refuses has no class a rule may judge: the empty set, which fails open.
        BoundStringLiteral { IsRefused: true } or BoundAllLiteral { IsRefused: true } => [],
        BoundAllLiteral all => ItemClass.ClassOfCategory(all.Category) is { } ac ? [ac] : [],
        _ => ClassOf1(op) is { } c ? [c] : [],
    };

    /// <summary>The character category a figurative constant takes beside <paramref name="op"/>: national when the operand is of
    /// class national, else alphanumeric (§2023:8.3.3.6.4 GR1; STRING, §2023:14.9.43.4 GR2, and UNSTRING, §2023:14.9.48.4 GR7).</summary>
    public static PicCategory CharacterCategoryBeside(BoundOperand op) =>
        ClassOf(op) is Table2Class.National ? PicCategory.National : PicCategory.Alphanumeric;

    /// <summary>The single-class classifier for every operand whose class is fixed: the original body of
    /// <see cref="ClassOf"/>, now reached through <see cref="CandidateClasses"/> so there is one table.</summary>
    private static Table2Class? ClassOf1(BoundOperand op) => op switch
    {
        // A literal has a category: `BoundStringLiteral` carries `Category` (Alphanumeric by default, but National
        // for N"…" and BOOLEAN for B"…"). Returning a flat Alphanumeric would make the §2023:15.45.3 AR1
        // boolean screen reject the legal `FUNCTION INTEGER-OF-BOOLEAN(B"00000101")`.
        BoundStringLiteral { IsRefused: true } => null,   // a literal its edition gate refuses
        BoundStringLiteral sl => ItemClass.ClassOfCategory(sl.Category) ?? Table2Class.Alphanumeric,
        BoundNumericLiteral => Table2Class.Numeric,
        BoundFieldOperand f => ClassOfPlace(f.Place),
        // An arithmetic expression is a numeric argument (§2023:15.3 types 6 and 10 admit one outright); a nested
        // intrinsic contributes the class of its result category, resolved through the same
        // type the binder gave the call (BoundIntrinsicCall.ResultType): §2023:15.2 GR6
        // makes MAX/MIN over index arguments an INDEX function ("these are of the class and category index"),
        // and the storage model's ResultCategory folds Index into Numeric, so reading the category alone would let
        // FUNCTION SQRT(FUNCTION MAX(IX1 IX2)) pass a class-numeric screen.
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } =>
            ic.ResultType is IntrinsicType.Index
                ? Table2Class.Index : ItemClass.ClassOfCategory(ic.ResultCategory),
        // An index-name operand: class index (§2023:8.5.2.1 Table 2), which no §15 argument rule
        // admits. This arm comes before the generic computed arm, whose is-numeric answer would let `FUNCTION INTEGER(IX)`
        // compute the occurrence number silently.
        BoundComputedOperand { Expr: BoundIndexRef } => Table2Class.Index,
        BoundComputedOperand => Table2Class.Numeric,
        BoundBoolOperand => Table2Class.Boolean,   // a boolean expression argument (§2023:8.4.3.2.3 SR8)
        BoundAddressOperand => Table2Class.Pointer,   // §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1: "a unique data item of class pointer"
        _ => null,
    };

    /// <summary>The ISO §2023:8.5.2.1 class of a place spelled for a diagnostic that names why an operand was refused:
    /// <see cref="ClassOfPlace"/>'s answer through <see cref="Name"/>, so a message never states a class of its own.
    /// <para>One rule, one place: a <c>GROUP-USAGE BIT</c> group (class boolean, §2023:8.5.2.5 GR3), a
    /// <c>GROUP-USAGE NATIONAL</c> group (class national, §2023:8.5.2.10 GR3) and a reference-modified national item
    /// (class national, §2023:8.4.3.3.4 GR6 b)/c)) are named for the class they have, never as alphanumeric.</para>
    /// <para>The one place this differs from <see cref="ItemClass.ClassOfItem"/> is the strongly-typed group, and it is
    /// a reading, not a fork: §2023:8.5.2.1, "Both the class and the category of a strongly-typed group item are the
    /// type-name specified in the TYPE clause", while <see cref="ItemClass.ClassOfItem"/> answers ALPHANUMERIC for it on
    /// §2023:15.3 AR2's ARGUMENT-position reading. A diagnostic outside a function argument names §2023:8.5.2.1's class.
    /// A strongly-typed subordinate group (§2023:8.5.3.1: "subordinate to a group item described with the TYPE clause")
    /// writes no TYPE clause of its own, so it names the type of the nearest TYPE clause it is typed by.</para>
    /// <para>Three overloads, one reading: a caller holding a <see cref="Place"/>, a
    /// resolved <see cref="DataItem"/> (a procedure-header formal) or an operand whose class its screen already
    /// computed asks this family, never <see cref="Name"/> over <see cref="ItemClass.ClassOfItem"/>, that pair states
    /// "alphanumeric" for a strongly-typed group outside a function argument (<c>StrongGroupClassNameTests</c>).</para></summary>
    internal static string ClassNameOf(Place p) =>
        (p.DenotedItem is not null ? StrongGroupClassName(p.Item) : null)
            ?? (ClassOfPlace(p) is { } cls ? Name(cls) : "unknown");

    /// <summary><see cref="ClassNameOf(Place)"/> for a caller holding only the resolved data item.</summary>
    internal static string ClassNameOf(DataItem item) =>
        StrongGroupClassName(item) ?? (ItemClass.ClassOfItem(item) is { } cls ? Name(cls) : "unknown");

    /// <summary><see cref="ClassNameOf(Place)"/> for an operand whose screen already holds its class
    /// (<paramref name="cls"/>, from <see cref="ClassOf"/> or a screen-specific reading of it): a field operand that
    /// denotes a strongly-typed group names its type-name; every other operand names <paramref name="cls"/>.</summary>
    internal static string ClassNameOf(BoundOperand op, Table2Class cls) =>
        (StrongGroupOf(op) is { } group ? StrongGroupClassName(group) : null) ?? Name(cls);

    /// <summary>"Of the same class" for two operands outside a function argument: the identity a
    /// pair rule worded in CLASS asks (§2023:14.9.13.3 SR4's range-expression, "The two operands in a range-expression
    /// shall be of the same class"). <paramref name="ca"/> and <paramref name="cb"/> are the lattice's answers
    /// (<see cref="ClassOf"/>, projected through <see cref="ItemClass.TableTwoClass"/> where the rule says class), and they
    /// are not enough: for a strongly-typed group the lattice answers ALPHANUMERIC (§2023:15.3 AR2's reading of a
    /// function argument) while §2023:8.5.2.1 makes its class the type-name, so comparing the answers would call a strongly
    /// typed group "the same class" as any alphanumeric item and as a strongly-typed group of another type. A
    /// strongly-typed group is of the class of another operand only when that operand is a strongly-typed group of
    /// the same type (§2023:8.5.3.3; the type identity the relation checkpoint asks too).</summary>
    internal static bool SameClass(BoundOperand a, Table2Class ca, BoundOperand b, Table2Class cb, EditionInfo edition) =>
        (StrongGroupOf(a), StrongGroupOf(b)) switch
        {
            (null, null) => ca == cb,
            ({ } ga, { } gb) => StrongTypeModel.SameType(ga, gb, edition),
            _ => false,
        };

    /// <summary>"Of the same class" when an end can present more than one class: a figurative constant
    /// (§2023:14.9.13.3 SR4; §1985:VI.6.13.3 SR4). <see cref="ClassOf"/> abstains for such an operand, and a screen that
    /// skips its same-class test on an abstention lets <c>SPACE THRU 9</c> through though no class SPACE can present is
    /// numeric: SPACE, QUOTE, HIGH-VALUE and LOW-VALUE represent character values, alphanumeric (national in a national
    /// context), never numeric (§2023:8.3.3.6.4 GR1; §1985:IV.4.2.2.2.3 and IV.4.2.2.2.1.3 GR3 make them nonnumeric
    /// literals, of category alphanumeric), while ZERO alone also stands for the numeric value 0 and so pairs with any class (§2023:8.3.3.6.4 GR4: "The zero format represents the
    /// numeric value '0'"; GR1 governs only the character-value representation).
    /// Two operands can be of the same class exactly when their <see cref="CandidateClasses"/>, projected through
    /// <see cref="ItemClass.TableTwoClass"/>, intersect; an empty set is "not statically decidable" and fails open, like every
    /// screen here. For two single-class operands this IS <see cref="SameClass"/>'s equality.</summary>
    internal static bool CanShareClass(BoundOperand a, BoundOperand b)
    {
        var ca = CandidateClasses(a);
        var cb = CandidateClasses(b);
        return ca.Length == 0 || cb.Length == 0 || ca.Any(x => cb.Any(y => ItemClass.TableTwoClass(x) == ItemClass.TableTwoClass(y)));
    }

    /// <summary>The classes an operand can present, spelled for a diagnostic (<see cref="CandidateClasses"/>).</summary>
    internal static string DescribeClasses(BoundOperand op, EditionInfo edition) => Describe(CandidateClasses(op), edition);

    /// <summary>The strongly-typed group an operand denotes, or null, a whole data item (a reference-modified view
    /// denotes none, §2023:8.4.3.3.4 GR6: it is an elementary alphanumeric item).</summary>
    private static DataItem? StrongGroupOf(BoundOperand op) =>
        op is BoundFieldOperand { Place: { DescribedItem: { } item } } && StrongTypeModel.IsStrongGroup(item)
            ? item : null;

    /// <summary>§2023:8.5.2.1's class of a strongly-typed group item (its type-name) spelled for a diagnostic, or null
    /// when <paramref name="item"/> is not a strongly-typed group.</summary>
    private static string? StrongGroupClassName(DataItem item) =>
        StrongTypeModel.IsStrongGroup(item) && StrongTypeModel.TypeAnchor(item)?.TypeName is { } typeName
            ? $"{typeName}, the type-name of a strongly-typed group item"
            : null;

    /// <summary>Every lattice member whose §2023:8.5.2.1 Table-2 CLASS is one of <paramref name="classes"/>, in the
    /// rule's own wording order with each class's refinements following it: how a CLASS-worded §15 argument rule
    /// states its admissible set, so a refined member is admitted by its class and never by being remembered in
    /// the list.</summary>
    /// <remarks>The members are derived through <see cref="ItemClass.TableTwoClass"/>, so a refined member added later is
    /// admitted by every rule of its class. A category-worded rule is not a set here at all: it is a class set plus the
    /// <see cref="ArgPredicateKind.CharacterCategory"/> predicate, because the class column cannot
    /// derive a category set.</remarks>
    internal static Table2Class[] ByClass(params Table2Class[] classes) =>
        [.. classes.SelectMany(cls => Enum.GetValues<Table2Class>().Where(m => ItemClass.TableTwoClass(m) == cls)).Distinct()];

    /// <summary>The operand's class for a diagnostic: the one it has, or the choice it offers.</summary>
    internal static string Describe(Table2Class[] candidates, EditionInfo edition) => candidates.Length == 1
        ? Name(candidates[0])
        : string.Join(" or ", candidates.Where(c => edition.HasClassNational || c is not (Table2Class.National or Table2Class.Boolean)).Select(Name));

    internal static string Name(Table2Class c) => c switch
    {
        Table2Class.Alphabetic => "alphabetic",
        Table2Class.Alphanumeric => "alphanumeric",
        Table2Class.NumericEditedDeEditing => "alphanumeric (numeric-edited)",
        Table2Class.Boolean => "boolean",
        Table2Class.National => "national",
        Table2Class.NumericEditedNational => "national (numeric-edited)",
        Table2Class.Numeric => "numeric",
        Table2Class.MessageTag => "message-tag",
        Table2Class.Object => "object",
        Table2Class.Pointer => "pointer",
        Table2Class.Index => "index",
        // Exhaustive: a member added to Table2Class is spelled here, never by its C# name.
        _ => throw new System.Diagnostics.UnreachableException($"Table2Class.{c} has no §2023:8.5.2.1 Table 2 class name"),
    };

    /// <summary>
    /// ISO §2023:8.5.2.1: the data category of a bound operand, TOTAL over the statically categorized
    /// shapes the one definition; <c>IntrinsicBinder</c> reads it from here rather
    /// than keeping its own copy, and so does
    /// <see cref="CollatingSelection.OperandCategory"/>, the comparison/collation face of the same question.
    /// <para>There is one reader, so a shape added here is seen by both faces. The shapes matter:
    /// <see cref="CollatingSelection.ForComparison"/> reads a null as the ALPHANUMERIC arm, so an EVALUATE THROUGH range
    /// with arithmetic-expression ends (§2023:14.9.13.2's arithmetic-expression-3/-4, numeric by §2023:8.8.1.1) that
    /// answered null would get past §2023:14.9.13.3 SR3's class screen.</para>
    /// A categorized literal (plain or ALL,
    /// §2023:8.3.3.6.4 GR9 gives an ALL literal its literal's category), a field reference, a nested intrinsic's own
    /// result category, or numeric for a computed arithmetic expression; null only for the genuinely
    /// context-dependent shapes (figuratives, §2023:8.3.3.6.4 GR1/GR4; error operands).
    /// <para>
    /// A ref-mod view takes §2023:8.4.3.3.4 GR6's rewrites through the one reader (<see cref="RefModPlace.CategoryOf"/>):
    /// GR6c rewrites a numeric view to class-and-category ALPHANUMERIC, so <c>FUNCTION MAX(N9(1:1) "A")</c> is a uniform
    /// alphanumeric list (§2023:15.59.3 AR2) whose answer is "A" by the §2023:8.8.4.2.7 relation.
    /// </para>
    /// <para>
    /// A group answers its §2023:8.5.2.1 class ("an alphanumeric group item has class and category alphanumeric"),
    /// not null: a group with no GROUP-USAGE clause that is not strongly typed is an alphanumeric group item
    /// (§2023:13.18.29.4 GR3), a fixed, statically known category. A null answer would make
    /// <c>FUNCTION MAX(G1 G2)</c> take the numeric row of its result type while its body compares strings, and would
    /// let <c>DISPLAY-OF(group)</c> past the §2023:15.26.3 AR1 class-national screen. A bit or national group never reaches the Alphanumeric fallback: it
    /// answers its as-if picture's category through <c>OperandPic</c> (§2023:13.18.29.4 GR1b/GR2b). A strongly-typed
    /// group does reach it, though its class is its type-name (§2023:8.5.2.1): Alphanumeric is §2023:15.3 AR2's reading
    /// of it as an argument ("treated as though they were of class and category alphanumeric"), and the relation
    /// screen asks <c>StrongTypeModel</c> before this (§2023:8.8.4.2.3 SR1).
    /// </para>
    /// </summary>
    public static PicCategory? OperandCategory(BoundOperand op) => op switch
    {
        // A literal its edition gate refuses has no category a rule may judge: "not statically decidable",
        // as a recovery profile is.
        BoundStringLiteral { IsRefused: true } or BoundAllLiteral { IsRefused: true } => null,
        BoundStringLiteral sl => sl.Category,
        BoundNumericLiteral => PicCategory.Numeric,
        BoundFieldOperand { Place: RefModPlace rmp } => rmp.Category,
        // A table(ALL) argument is its element as a static classifier sees it (TableAllPlace's own contract): `NE (ALL) (3:1)` is a
        // TableAllPlace over the reference-modified element, and reading the decorator's Item answered the numeric item's category
        // where §2023:8.4.3.3.4 GR6c makes the view alphanumeric, so `FUNCTION MAX (NE (ALL) (3:1))` would type NUMERIC while
        // `MAX (NE (1) (3:1) NE (2) (3:1))` types alphanumeric (the COBOL-85 placement screen asks the type).
        BoundFieldOperand { Place: TableAllPlace all } => OperandCategory(new BoundFieldOperand(all.Element)),
        // The one reader: a bit / national group answers its as-if picture's category (§2023:13.18.29.4
        // GR1a/GR2a), an alphanumeric group ALPHANUMERIC (§2023:8.5.2.1), an elementary item its own.
        // Through <c>DataItem.OperandPic</c>, never <c>Pic</c> guarded by <c>IsGroup</c>. The
        // guarded pair spells out exactly what OperandPic (<c>Pic ?? AsIfPic</c>) already is, two
        // spellings of one reading, and the only part that is not
        // OperandPic's is the alphanumeric-group fallback, which is §2023:8.5.2.1's own answer for the item whose
        // OperandPic is null because it is an ordinary group (an elementary PICTURE-less usage, INDEX, keeps
        // its honest null).
        // The analyzed category: a recovery profile answers null ("not statically decidable")
        // never its storage placeholder's Alphanumeric.
        BoundFieldOperand f => f.Place.Item.OperandPic is { } opPic ? opPic.AnalyzedCategory
            : f.Place.Item.IsGroup ? PicCategory.Alphanumeric : null,
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } => ic.ResultCategory,
        BoundComputedOperand => PicCategory.Numeric,
        BoundAllLiteral al => al.Category,
        // A boolean expression operand (the B-op tier, §2023:8.8.2) is class and category boolean: the classifier is
        // TOTAL over the operand kinds so the relation checkpoint asks it instead of re-deriving.
        BoundBoolOperand => PicCategory.Boolean,
        // An address-identifier operand: §2023:8.4.3.11.4 GR1 data-pointer / §2023:8.4.3.13.4 GR1
        // program-pointer, the category §2023:8.8.4.2.3 SR5's same-category test reads.
        BoundAddressOperand ao => ao.Category,
        _ => null,
    };

    internal static Table2Class? ClassOfPlace(Place p)
    {
        // ISO §2023:8.4.3.3.4 GR6: the unique data item reference modification creates has the same class and
        // category as identifier-1 except for the three lettered rewrites, so a ref-modified boolean item is class
        // BOOLEAN and a ref-modified national item class NATIONAL.
        // A table(ALL) argument is its element as a static classifier sees it (TableAllPlace's own contract):
        // `N-EL (ALL) (1:1)` is a TableAllPlace over the reference-modified element, and testing only `p is RefModPlace`
        // fell to the decorator's Item, the numeric element, where §1985:IV.4.3.8.4.4 GR3a applies the reference-modifier
        // to each implicitly specified element and GR5 makes each class and category alphanumeric (§2023:8.4.3.3.4 GR6
        // the same). OperandCategory peels it too, so the two readers of one class agree.
        if (p is TableAllPlace all)
            return ClassOfPlace(all.Element);
        // A ref-modded GROUP is an elementary alphanumeric item (GR6). A ref-modded ALPHABETIC item stays class
        // alphabetic (GR6 rewrites only the edited and numeric categories; §1985:IV.4.3.8.4.4 GR5 the same): the storage model
        // folds PIC A into PicCategory.Alphanumeric, so the category alone cannot answer and the one place classifier's
        // alphabetic rider does, as ClassOfPic reads IsAlphabetic for the whole item.
        if (p is RefModPlace rmp)
            return Table16Operand.Of(rmp).IsAlphabetic ? Table2Class.Alphabetic : ItemClass.ClassOfCategory(rmp.Category);
        return ItemClass.ClassOfItem(p.Item);
    }

    /// <summary>The one "is this operand an integer" classifier (§2023:15.2 type 5 for a function result; a scale-0
    /// numeric elementary item for a data item; a literal without a decimal point): the §15.x integer-argument
    /// rows ask it, and so does every statement rule that says "shall be an integer" (§2023:14.9.28.3 SR2 for the
    /// PERFORM … TIMES count).</summary>
    public static bool IsIntegerOperand(BoundOperand op) => op switch
    {
        // §2023:8.3.3.3.2's closing sentence is this test: "An integer literal is a fixed-point numeric literal that
        // contains no decimal point" (--check verified). It is deliberately the form, not the value: `1.0` is
        // not an integer literal though its value is integral, and no §2023:8.3.3.3.3 floating-point literal can be
        // one either, r2 requires its significand to "include a decimal point", so the test excludes the whole
        // floating form without naming it.
        // A folded function value answers by its function's §2023:15.2 type, never by its text's form: §2023:8.4.3.2.3 SR11
        // refuses a numeric function where an integer is required "even though a particular reference … might
        // yield an integer value" (HIGHEST-ALGEBRAIC of a numeric-edited item folds to 999).
        BoundNumericLiteral { FunctionType: { } ft } => ft is IntrinsicType.Integer,
        BoundNumericLiteral n => WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(n.Text),
        // The one §2023:5.5 2)b)2. primitive, PicInfo.IsIntegerDescription, which the §2023:15.3 type-6 argument
        // screen reads as its complement. Scale alone is not enough: a floating-point item is PICTURE-less, so
        // PicInfo.FloatItem gives it Scale 0, and `PERFORM … F TIMES` over a COMP-2 holding 3.7 would iterate
        // with no diagnostic (§2023:14.9.28.3 SR2).
        // A reference-modified operand is never one: the unique data item it creates takes "class and
        // category national if the usage is national; otherwise ... alphanumeric" for a numeric base (§2023:8.4.3.3.4 GR6;
        // RefModPlace.CategoryOf rewrites numeric away in both directions), so reading the base item's PICTURE through
        // the reference modification would let `PERFORM N2 (1:1) TIMES` and SEND's `WITH I9 (1:1)` pass as integer items.
        BoundFieldOperand { Place: RefModPlace } => false,
        BoundFieldOperand { Place.Item: { IsGroup: false } item } =>
            item.Pic is { IsIntegerDescription: true },
        // A nested call is asked for its resolved TYPE, not its declared one. Reading `ic.Sig.Type` here would
        // answer NUMERIC for `FUNCTION SUM(FUNCTION ABS(I) J)` (ABS's row declares Numeric and resolves to
        // Integer only against its own argument) so the outer "all arguments integer" row would never be
        // selected through a nested integer function. The recursion is bounded by expression nesting depth.
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } =>
            ic.ResultType is IntrinsicType.Integer,
        // The run-time LENGTH / BYTE-LENGTH of a variable-length group is the binder's BoundBinary sum marked
        // FunctionValue: an INTEGER function's value (§2023:15.50.4 RV3 with the lengths of RV4 and RV7; §2023:15.14.4 RV1).
        BoundComputedOperand { FunctionValue: true, Expr: BoundBinary } => true,
        BoundComputedOperand { Expr: BoundHeldValue held } computed => IsIntegerOperand(computed with { Expr = held.Source }),
        // A counter register is "a temporary unsigned integer data item" (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1) that
        // the binder carries as a computed operand, and §2023:8.4.3.15.3 SR1 admits PAGE-COUNTER / LINE-COUNTER "in any
        // context where an integer data item may appear": `PERFORM PAGE-COUNTER TIMES` among them, which this
        // classifier accepts.
        BoundComputedOperand { Expr: var register } when AlgebraicRanges.IsCounterRegister(register) => true,
        // The figurative ZERO read numerically is the integer 0 (§2023:8.3.3.6.4 GR4, "the numeric value '0'";
        // §2023:8.8.1.1 admits it as an arithmetic operand). It reaches here only in an all-numeric list, because any
        // argument with a character category makes AllIntegerArgs fail on that argument first.
        BoundFigurative { Kind: 'Z' } => true,
        _ => false,
    };

    /// <summary>The EXPRESSION-side entry to the one integer classifier above (§2023:14.9.28.3 SR4a
    /// "shall reference an integer data item", SR4 c) / SR5 c) "shall be a … integer"). The varying-phrase's
    /// FROM/BY operands are bound as <see cref="BoundExpr"/>, so this reduces the shapes that slot can hold to
    /// their <see cref="BoundOperand"/> twins and asks <see cref="IsIntegerOperand(BoundOperand)"/>: it does not
    /// restate the test, so the §2023:5.5 2)b) primitive stays in exactly one place. A leading sign is part of the numeric literal for this
    /// purpose (§2023:8.3.3.3.2 SR2), so <see cref="BoundNegate"/> asks its operand.</summary>
    public static bool IsIntegerOperand(BoundExpr e) => e switch
    {
        BoundNumLiteral l => IsIntegerOperand(l.AsOperand()),
        BoundNumRef r => IsIntegerOperand(r.AsOperand()),
        BoundIntrinsicCall c => IsIntegerOperand(new BoundComputedOperand(c)),
        BoundNegate n => IsIntegerOperand(n.Operand),
        BoundHeldValue h => IsIntegerOperand(h.Source),
        _ when AlgebraicRanges.IsCounterRegister(e) => IsIntegerOperand(new BoundComputedOperand(e)),
        _ => false,
    };
}
