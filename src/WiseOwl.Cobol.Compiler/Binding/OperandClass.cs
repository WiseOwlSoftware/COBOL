// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The class and category of an operand (§2023:8.5.2.1): what class a data item, a literal, a figurative constant, an expression or a
/// function has or can present, and whether two operands can be of one class. Every statement's operand rules, the relation conditions and
/// the §2023:15.3 argument screens (<see cref="IntrinsicArgumentRules"/>) ask here.</summary>
/// <remarks>An operand whose class the source text does not decide has no class here, and no rule refuses it.</remarks>
internal static class OperandClass
{
    /// <summary>The ISO §2023:8.5.2.1 Table-2 class of an operand, or <see langword="null"/> when it is not statically
    /// decidable (an index item and other PIC-less leaves included — those are simply not screened).</summary>
    /// <remarks>
    /// ⛔ THIS IS A VIEW OF <see cref="CandidateClasses"/>, NOT A SECOND CLASSIFIER. "The class of this operand"
    /// is the right question only for an operand that HAS one; a figurative constant does not (§2023:8.3.3.6.4 GR4 —
    /// ZERO is "the numeric value '0' … or … the character '0' … DEPENDING ON CONTEXT"). Modelling the answer as
    /// a SET and reading the singleton off it keeps both questions on one table
    /// (<c>feedback_model_the_rule_shape_not_one_case</c>); the previous scalar-only shape is why a figurative
    /// had to fall out of the screen entirely as "not statically decidable".
    /// <para>⚠ THE TWO ARMS BELOW ARE ONE TABLE, NOT TWO. Everything except a figurative constant and an ALL
    /// literal reaches <see cref="CandidateClasses"/>'s own <c>_ =&gt; ClassOf1(op)</c> arm, so calling
    /// <see cref="ClassOf1"/> directly for those shapes is the SAME lookup with the one-element array elided —
    /// the two multi-candidate shapes still go through the set. This matters because the §2023:8.8.4.2.2 Format 3
    /// relation screen asks this of BOTH operands of EVERY relation in the program, and a
    /// throwaway array per operand per relation is a bind-path allocation with nothing to show for it. If a
    /// third multi-candidate shape is ever added to <see cref="CandidateClasses"/>, it must be added to the
    /// first arm here as well — hence the type test names the shapes rather than defaulting to them.</para>
    /// </remarks>
    public static CobolClass? ClassOf(BoundOperand op) =>
        op is BoundFigurative or BoundAllLiteral or BoundPredefinedNull
            ? (CandidateClasses(op) is [var only] ? only : null)
            : ClassOf1(op);

    /// <summary>⛔ THE ONE ISO §2023:8.8.1.1 OPERAND-CLASS ANSWER: "An arithmetic expression may be an identifier referencing a numeric data item, a numeric literal,
    /// the figurative constant ZERO …", so an operand is admissible in an arithmetic-expression position iff its
    /// class is (or, for a figurative, may be) NUMERIC.
    /// <para>
    /// Before this, that question was answered by FOUR independent mechanisms — <c>ArithmeticOperandScreen</c>'s private
    /// <c>NonNumericOperandKind</c> category switch (which had no index-data-item arm, so
    /// <c>COMPUTE N = IDX + 1</c> compiled clean under STRICT and returned the occurrence number), its
    /// <c>BindPrimary</c> <c>ResultCategory</c> test (which folds §2023:15.2 GR6's INDEX functions into numeric),
    /// the receiving-side <c>ScreenResultant</c> (which DID have the index arm), and this table, which nothing in
    /// the arithmetic funnel used. Expressing the rule over <see cref="CandidateClasses"/> closes the index hole,
    /// the pointer/object hole and the bit/national-group hole in one stroke, and preserves the owner
    /// decision on numeric-edited BY CONSTRUCTION (Table 2 puts category numeric-edited in class alphanumeric,
    /// which this table reports as <see cref="CobolClass.NumericEditedDeEditing"/> — never Numeric).
    /// </para>
    /// <para>An EMPTY candidate set means "not statically decidable", and fails OPEN: the screen exists to reject
    /// what the standard names, never to reject what this compiler cannot classify.</para></summary>
    public static bool IsArithmeticOperandClass(BoundOperand op) =>
        CandidateClasses(op) is var set && (set.Length == 0 || set.Contains(CobolClass.Numeric));

    /// <summary>Whether an operand §2023:8.8.1.1 refuses can still be read by the <c>--permissive</c> digit-decoding
    /// extension (an alphanumeric item's digit characters decoded as an unsigned integer). An
    /// item of class object or class pointer (§2023:8.5.2.1 Table 2) holds a REFERENCE, not characters, so there is
    /// nothing to decode and the extension cannot reach it: `COMPUTE N = SELF` or `= O` with O an object reference
    /// goes on to a C# conversion error in the generated program. A boolean operand holds boolean values and no digits, and a figurative constant other than ZERO, or an ALL literal, stands for
    /// characters whose number its context decides (§2023:8.3.3.6.4 GR3), so neither has a number to decode.</summary>
    public static bool IsDigitDecodable(BoundOperand op) =>
        op is not (BoundFigurative { Kind: not 'Z' } or BoundAllLiteral)
        && ClassOf(op) is not (CobolClass.MessageTag or CobolClass.Object or CobolClass.Pointer or CobolClass.Boolean);

    /// <summary>Whether an operand a character position refuses can still be read by the <c>--permissive</c> coercion, as the text of its
    /// value. An item of class index (§2023:8.5.2.1 Table 2) holds an occurrence number the program never writes as characters, and one of
    /// class object, pointer or message-tag a reference: neither has a text.</summary>
    public static bool HasCharacters(BoundOperand op) =>
        ClassOf(op) is not (CobolClass.MessageTag or CobolClass.Object or CobolClass.Pointer or CobolClass.Index);

    /// <summary>Is the operand of class numeric or index in every reading it has: one compared as a number, never as text?</summary>
    public static bool IsNumberOnly(BoundOperand op) =>
        CandidateClasses(op) is { Length: > 0 } classes && Array.TrueForAll(classes, c => c is CobolClass.Numeric or CobolClass.Index);

    /// <summary>Has the operand no numeric reading: is it one compared as text only?</summary>
    public static bool IsTextOnly(BoundOperand op) =>
        CandidateClasses(op) is { Length: > 0 } classes && Array.TrueForAll(classes, c => c is not (CobolClass.Numeric or CobolClass.Index));

    /// <summary>The §2023:8.8.1.1 answer for a resolved data item — the <see cref="ClassOfItem"/> lane, for the
    /// <c>ReferenceResolver</c> fast path that never builds a <see cref="Place"/>.</summary>
    public static bool IsArithmeticOperandClass(DataItem item) =>
        ClassOfItem(item) is not { } cls || cls == CobolClass.Numeric;

    /// <summary>
    /// Every ISO §2023:8.5.2.1 Table-2 class this operand is capable of presenting — a singleton for everything with a
    /// fixed class, EMPTY when the class is not statically decidable, and genuinely plural only for a figurative
    /// constant, whose class is chosen by the context it appears in.
    /// </summary>
    /// <remarks>
    /// <para>
    /// <b>§2023:8.3.3.6.4 GR1 + GR4–GR8, read as the table they are.</b> GR1: "When a figurative constant is used in a
    /// context requiring national characters, the figurative constant represents a national character value.
    /// Otherwise, when a figurative constant represents a character value, the figurative constant represents an
    /// alphanumeric character value." GR4 (Format 1) then makes ZERO the exceptional one: it "represents the
    /// numeric value '0', one or more of the boolean character '0', or one or more of the character '0' in the
    /// computer's runtime coded character set, depending on context." GR5/GR6/GR7/GR8 give SPACE, HIGH-VALUE,
    /// LOW-VALUE and QUOTE a CHARACTER reading only — none of them names a numeric or boolean value.
    /// </para>
    /// <para>
    /// ⛔ SO THE ASYMMETRY IS THE POINT, and it is what a scalar column could not express: <b>ZERO is admissible
    /// in a numeric argument position and in a string one; SPACE and its siblings are admissible only in a string
    /// one.</b> §2023:8.3.3.6.3 SR1a says the same thing from the other side — "If the literal is restricted to a
    /// numeric literal, the only figurative constant permitted is ZERO (ZEROS, ZEROES) without the ALL phrase" —
    /// and §2023:8.8.1.1 lists exactly one figurative among the operands an arithmetic expression may be built from.
    /// </para>
    /// <para>
    /// ⚠ <c>ALL literal-1</c> is NOT class-neutral and is deliberately screened here: SR1a's "without the ALL
    /// phrase" bars even <c>ALL "5"</c> from a numeric position, so it carries its literal's own class. Before
    /// this, <c>FUNCTION ABS(ALL "5")</c> compiled clean and aborted at run time on <c>bound operand
    /// 'BoundAllLiteral'</c> — the wrong-stage family again, on source the standard rejects.
    /// </para>
    /// </remarks>
    public static CobolClass[] CandidateClasses(BoundOperand op) => op switch
    {
        // §2023:8.3.3.6.4 GR4 — the zero format is the numeric value '0', the boolean character '0', OR the character
        // '0'; GR1 makes that character national in a national context. Four candidates, and the context picks.
        BoundFigurative { Kind: 'Z' } =>
            [CobolClass.Numeric, CobolClass.Alphanumeric, CobolClass.National, CobolClass.Boolean],
        // GR5/GR6/GR7/GR8 — SPACE, HIGH-VALUE, LOW-VALUE, QUOTE are CHARACTER values, alphanumeric by GR1 or
        // national in a national context. Never numeric, never boolean.
        BoundFigurative { Kind: 'S' or 'H' or 'L' or 'Q' } => [CobolClass.Alphanumeric, CobolClass.National],
        // NULL is NOT a figurative constant — §2023:8.3.3.6.2 lists Formats 1–7 and NULL is none of them. It is the predefined address (§2023:8.4.3.10.1, class pointer) / object reference (§2023:8.4.3.7), an
        // identifier with its own grammar rule and bound node: class pointer, so every
        // class-closed slot of an SR1 context (an INITIALIZE MOVE-form category, a non-slot formal) rejects it.
        BoundPredefinedNull => [CobolClass.Pointer],
        BoundFigurative => [],                                   // an unmodelled kind screens as before: fail open
        // A literal its edition gate refuses has no class a rule may judge (kb/Work PB7431): the empty set, which fails open.
        BoundStringLiteral { IsRefused: true } or BoundAllLiteral { IsRefused: true } => [],
        BoundAllLiteral all => ClassOfCategory(all.Category) is { } ac ? [ac] : [],
        _ => ClassOf1(op) is { } c ? [c] : [],
    };

    /// <summary>The single-class classifier for every operand whose class is fixed — the original body of
    /// <see cref="ClassOf"/>, now reached through <see cref="CandidateClasses"/> so there is one table.</summary>
    private static CobolClass? ClassOf1(BoundOperand op) => op switch
    {
        // ⛔ A LITERAL HAS A CATEGORY, AND THIS IGNORED IT — the PB1 trap, sprung a second time and caught by the
        // corpus, not by reading. `BoundStringLiteral` carries `Category` (Alphanumeric by default, but National
        // for N"…" and BOOLEAN for B"…"), and returning a flat Alphanumeric made the brand-new §2023:15.45.3 AR1
        // boolean screen REJECT `FUNCTION INTEGER-OF-BOOLEAN(B"00000101")` — legal source, written in
        // `conformance:cases/15.2-Types-of-functions/intrinsics_boolean_conv` and in a spec-derived unit test. A screen is only as good as its
        // classifier, and a classifier that flattens a category is how a correct rule rejects a correct program.
        BoundStringLiteral { IsRefused: true } => null,   // a literal its edition gate refuses (kb/Work PB7431)
        BoundStringLiteral sl => ClassOfCategory(sl.Category) ?? CobolClass.Alphanumeric,
        BoundNumericLiteral => CobolClass.Numeric,
        BoundFieldOperand f => ClassOfPlace(f.Place),
        // An arithmetic expression IS a numeric argument (§2023:15.3 types 6 and 10 admit one outright); a nested
        // intrinsic contributes the class of ITS result category — resolved through the SAME
        // type the binder gave the call (BoundIntrinsicCall.ResultType): §2023:15.2 GR6
        // makes MAX/MIN over index arguments an INDEX function ("these are of the class and category index"),
        // and the storage model's ResultCategory folds Index into Numeric, so reading the category alone let
        // FUNCTION SQRT(FUNCTION MAX(IX1 IX2)) pass a class-numeric screen (GR-15.2-6 / AR-15.3-10).
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } =>
            ic.ResultType is IntrinsicType.Index
                ? CobolClass.Index : ClassOfCategory(ic.ResultCategory),
        // An INDEX-NAME operand (kb/Work R27): class index (§2023:8.5.2.1 Table 2), which no §15 argument rule
        // admits — BEFORE the generic computed arm, whose is-numeric answer let `FUNCTION INTEGER(IX)`
        // compute the occurrence number silently.
        BoundComputedOperand { Expr: BoundIndexRef } => CobolClass.Index,
        BoundComputedOperand => CobolClass.Numeric,
        BoundBoolOperand => CobolClass.Boolean,   // a boolean EXPRESSION argument (§2023:8.4.3.2.3 SR8)
        BoundAddressOperand => CobolClass.Pointer,   // §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1 — "a unique data item of class pointer"
        _ => null,
    };

    /// <summary>The ISO §2023:8.5.2.1 class of a place SPELLED for a diagnostic that names why an operand was refused —
    /// <see cref="ClassOfPlace"/>'s answer through <see cref="Name"/>, so a message never states a class of its own.
    /// <para>⛔ ONE RULE, ONE PLACE. <c>ArithmeticOperandScreen.NonNumericOperandKind</c> spelled the class
    /// itself — <c>"group item … (class alphanumeric, ISO §2023:8.5)"</c> for EVERY group and <c>"class alphanumeric"</c>
    /// for every reference-modified operand — so a <c>GROUP-USAGE BIT</c> group (class boolean, §2023:8.5.2.5 GR3), a
    /// <c>GROUP-USAGE NATIONAL</c> group (class national, §2023:8.5.2.10 GR3) and a reference-modified national item
    /// (class national, §2023:8.4.3.3.4 GR6 b)/c)) were each told they were alphanumeric while LENGTH, MOVE and the
    /// class screen itself read them correctly.</para>
    /// <para>⚠ The ONE place this differs from <see cref="ClassOfItem"/> is the strongly-typed group, and it is
    /// a reading, not a fork: §2023:8.5.2.1 — "Both the class and the category of a strongly-typed group item are the
    /// type-name specified in the TYPE clause" — while <see cref="ClassOfItem"/> answers ALPHANUMERIC for it on
    /// §2023:15.3 AR2's ARGUMENT-position reading. A diagnostic outside a function argument names §2023:8.5.2.1's class.
    /// A strongly-typed SUBORDINATE group (§2023:8.5.3.1: "subordinate to a group item described with the TYPE clause")
    /// writes no TYPE clause of its own, so it names the type of the nearest TYPE clause it is typed by.</para>
    /// <para>Three overloads, one reading: a caller holding a <see cref="Place"/>, a
    /// resolved <see cref="DataItem"/> (a procedure-header formal) or an operand whose class its screen already
    /// computed asks THIS family, never <see cref="Name"/> over <see cref="ClassOfItem"/> — that pair states
    /// "alphanumeric" for a strongly-typed group outside a function argument (<c>ClassSpellingDriftTests</c>).</para></summary>
    internal static string ClassNameOf(Place p) =>
        (p.DenotedItem is not null ? StrongGroupClassName(p.Item) : null)
            ?? (ClassOfPlace(p) is { } cls ? Name(cls) : "unknown");

    /// <summary><see cref="ClassNameOf(Place)"/> for a caller holding only the resolved data item.</summary>
    internal static string ClassNameOf(DataItem item) =>
        StrongGroupClassName(item) ?? (ClassOfItem(item) is { } cls ? Name(cls) : "unknown");

    /// <summary><see cref="ClassNameOf(Place)"/> for an operand whose screen already holds its class
    /// (<paramref name="cls"/>, from <see cref="ClassOf"/> or a screen-specific reading of it): a field operand that
    /// denotes a strongly-typed group names its type-name; every other operand names <paramref name="cls"/>.</summary>
    internal static string ClassNameOf(BoundOperand op, CobolClass cls) =>
        (StrongGroupOf(op) is { } group ? StrongGroupClassName(group) : null) ?? Name(cls);

    /// <summary>⛔ "OF THE SAME CLASS" FOR TWO OPERANDS OUTSIDE A FUNCTION ARGUMENT — the identity a
    /// pair rule worded in CLASS asks (§2023:14.9.13.3 SR4's range-expression, "The two operands in a range-expression
    /// shall be of the same class"). <paramref name="ca"/> and <paramref name="cb"/> are the lattice's answers
    /// (<see cref="ClassOf"/>, projected through <see cref="TableTwoClass"/> where the rule says class), and they
    /// are NOT enough: for a strongly-typed group the lattice answers ALPHANUMERIC — §2023:15.3 AR2's reading of a
    /// function ARGUMENT — while §2023:8.5.2.1 makes its class the type-name, so comparing the answers called a strongly
    /// typed group "the same class" as any alphanumeric item and as a strongly-typed group of another type. A
    /// strongly-typed group is of the class of another operand only when that operand is a strongly-typed group of
    /// the same type (§2023:8.5.3.3; the type identity the relation checkpoint asks too).</summary>
    internal static bool SameClass(BoundOperand a, CobolClass ca, BoundOperand b, CobolClass cb, EditionInfo edition) =>
        (StrongGroupOf(a), StrongGroupOf(b)) switch
        {
            (null, null) => ca == cb,
            ({ } ga, { } gb) => StrongTypeModel.SameType(ga, gb, edition),
            _ => false,
        };

    /// <summary>⛔ "OF THE SAME CLASS" WHEN AN END CAN PRESENT MORE THAN ONE CLASS — a figurative constant
    /// (§2023:14.9.13.3 SR4; §1985:VI.6.13.3 SR4). <see cref="ClassOf"/> abstains for such an operand, and a screen that
    /// skips its same-class test on an abstention lets <c>SPACE THRU 9</c> through though no class SPACE can present is
    /// numeric: SPACE, QUOTE, HIGH-VALUE and LOW-VALUE represent character values, alphanumeric (national in a national
    /// context), never numeric (§2023:8.3.3.6.4 GR1; §1985:IV.4.2.2.2.3 and IV.4.2.2.2.1.3 GR3 make them nonnumeric
    /// literals, of category alphanumeric), while ZERO alone also stands for the numeric value 0 and so pairs with any class (§2023:8.3.3.6.4 GR4: "The zero format represents the
    /// numeric value '0'"; GR1 governs only the character-value representation).
    /// Two operands can be of the same class exactly when their <see cref="CandidateClasses"/>, projected through
    /// <see cref="TableTwoClass"/>, intersect; an empty set is "not statically decidable" and fails open, like every
    /// screen here. For two single-class operands this IS <see cref="SameClass"/>'s equality.</summary>
    internal static bool CanShareClass(BoundOperand a, BoundOperand b)
    {
        var ca = CandidateClasses(a);
        var cb = CandidateClasses(b);
        return ca.Length == 0 || cb.Length == 0 || ca.Any(x => cb.Any(y => TableTwoClass(x) == TableTwoClass(y)));
    }

    /// <summary>The classes an operand can present, spelled for a diagnostic (<see cref="CandidateClasses"/>).</summary>
    internal static string DescribeClasses(BoundOperand op, EditionInfo edition) => Describe(CandidateClasses(op), edition);

    /// <summary>The strongly-typed group an operand denotes, or null — a whole data item (a reference-modified view
    /// denotes none, §2023:8.4.3.3.4 GR6: it is an elementary alphanumeric item).</summary>
    private static DataItem? StrongGroupOf(BoundOperand op) =>
        op is BoundFieldOperand { Place: { DescribedItem: { } item } } && StrongTypeModel.IsStrongGroup(item)
            ? item : null;

    /// <summary>§2023:8.5.2.1's class of a strongly-typed group item — its type-name — spelled for a diagnostic, or null
    /// when <paramref name="item"/> is not a strongly-typed group.</summary>
    private static string? StrongGroupClassName(DataItem item) =>
        StrongTypeModel.IsStrongGroup(item) && StrongTypeModel.TypeAnchor(item)?.TypeName is { } typeName
            ? $"{typeName}, the type-name of a strongly-typed group item"
            : null;

    /// <summary>The ISO §2023:8.5.2.1 Table-2 class of a DATA ITEM — the half of <see cref="ClassOfPlace"/> that does
    /// not need a <see cref="Place"/>, so a caller holding only the resolved item asks the SAME table.
    /// <para>⛔ IT IS A SPLIT, NOT A SECOND CLASSIFIER. <c>ReferenceResolver</c> resolves a
    /// subscript / reference-modification operand to a <see cref="DataItem"/> and renders its position read
    /// WITHOUT ever building a <c>Place</c> or entering the expression binder, so the §2023:8.8.1.1 screen could not
    /// reach it: <c>T(XE)</c> with <c>XE PIC X(4)</c> compiled clean and digit-decoded under STRICT. Giving that
    /// path its own category switch would have been the FIFTH place answering "is this operand class numeric";
    /// this entry is what lets it ask the first.</para></summary>
    internal static CobolClass? ClassOfItem(DataItem item)
    {
        // §2023:8.5.2.1 — an alphanumeric group item has class alphanumeric, a bit group boolean, a national group
        // national. A group has no PICTURE of its own, so it cannot fall through to the category table.
        // ⚠ A STRONGLY-TYPED group answers Alphanumeric TOO, and that is the §2023:15.3 reading, not a missing arm (refuted
        // reading): §2023:8.5.2.1 gives it the class and category of its TYPE-NAME, but §2023:15.3 AR2 says "Strongly-typed
        // group items are treated as though they were of class and category alphanumeric, unless they are prohibited as
        // arguments of a function" — this classifier answers ARGUMENT positions, where that sentence governs, and the
        // functions that do prohibit one (MAX, MIN, ORD-MAX, ORD-MIN) carry ArgPredicateKind.NotStrongGroup. Every
        // other consumer that must tell a strong group apart (STRING / UNSTRING, the MOVE table, a relation) asks
        // StrongTypeModel itself, so a new CobolClass member would change none of them and would reject
        // UPPER-CASE(G), which §2023:15.3 admits.
        if (item.IsGroup)
        {
            return item.AsIfPic?.Category switch   // D20 — a bit / national group's as-if picture
            {
                PicCategory.National => CobolClass.National,
                PicCategory.Boolean => CobolClass.Boolean,
                _ => CobolClass.Alphanumeric,
            };
        }
        return item.Pic is { } pic ? ClassOfPic(pic) : null;
    }

    /// <summary>The ISO §2023:8.5.2.1 Table-2 class of an ELEMENTARY item's description — the half of
    /// <see cref="ClassOfItem"/> a caller holding only the <see cref="PicInfo"/> (a VALUE clause's initializer) asks,
    /// so it reads the SAME table rather than the raw category.</summary>
    internal static CobolClass? ClassOfPic(PicInfo pic)
    {
        // The USAGE-keyed arm rides BEFORE the category table (kb/Work R27): an index DATA item's PicInfo
        // carries category NUMERIC for the storage model (PicInfo.IndexItem), but §2023:8.5.2.1 Table 2 puts it in
        // class INDEX — a distinct class no §15 argument rule admits. Keying the usage first is what stops the
        // storage category from answering the CLASS question.
        if (pic is { Usage: Usage.Index }) return CobolClass.Index;
        // Class ALPHABETIC before the category table: the storage model folds PIC A
        // into PicCategory.Alphanumeric, so the category cannot answer — IsAlphabetic can, exactly as the
        // Usage.Index arm above un-folds the index item's storage category.
        if (pic.IsAlphabetic) return CobolClass.Alphabetic;
        // Table 2 splits the numeric-edited row on USAGE — class alphanumeric "if usage is display", national "if
        // usage is national" — so the category table below cannot answer it alone.
        if (pic is { AnalyzedCategory: PicCategory.NumericEdited, Usage: Usage.National })
            return CobolClass.NumericEditedNational;
        // ⛔ THE ANALYZED category, never the storage one: a recovery profile — the placeholder
        // for an entry whose PICTURE was already rejected — has NO class, so it reads "not statically decidable"
        // and every screen over this table fails OPEN instead of re-diagnosing the item as alphanumeric.
        return pic.AnalyzedCategory is { } category ? ClassOfCategory(category) : null;
    }

    /// <summary>⛔ THE CHARACTER CONTEXT OF A CLASS, written once: the category whose characters,
    /// coded character set and program collating sequence a figurative constant reads against an operand of
    /// class <paramref name="cls"/>. §2023:8.3.3.6.4 GR1 makes a figurative "a national character value" in "a context
    /// requiring national characters" and an alphanumeric one otherwise; §2023:14.9.25.4 Table 17 spells that out for
    /// the MOVE statement by the receiving operand — national for categories national, national-edited and
    /// numeric-edited "if usage is national", which is exactly Table 2's class national (§2023:8.5.2.1) — and gives
    /// SPACE and ZERO a boolean category against a boolean receiver (GR4's boolean zero, determination D-B2's
    /// boolean space). So the answer is the CLASS projected through <see cref="TableTwoClass"/>: National,
    /// Boolean, or Alphanumeric for every other class and for an operand with no decidable class. It is never
    /// the raw PICTURE category, which is how a <c>PIC ZZ9 USAGE NATIONAL</c> receiver took the ALPHANUMERIC
    /// program collating sequence's HIGH-VALUE and LOW-VALUE.</summary>
    public static PicCategory CharacterContext(CobolClass? cls) => cls is { } c
        ? TableTwoClass(c) switch
        {
            CobolClass.National => PicCategory.National,
            CobolClass.Boolean => PicCategory.Boolean,
            _ => PicCategory.Alphanumeric,
        }
        : PicCategory.Alphanumeric;

    /// <summary>The character a figurative of a kind NO collating sequence changes fills a receiver of character context <paramref name="context"/> with
    /// (§2023:14.9.25.4 Table 17; §2023:8.3.3.6.4 GR4 ZERO, GR5 SPACE, GR8 QUOTE): ZERO is '0', QUOTE is '"', SPACE is ' ' and, against a BOOLEAN receiver, '0'
    /// (DETERMINATION D-B2, <see cref="FigurativeConstants.FillChar"/>'s remarks); null for HIGH-VALUE and LOW-VALUE, which a sequence decides, and
    /// the NULL kinds the caller has already mapped. <see cref="FigurativeConstants.FillChar"/> reads this, so the rule is written once.</summary>
    public static char? ConstantFill(char kind, PicCategory? context) => kind switch
    {
        'Z' => '0',
        'S' when context is PicCategory.Boolean => '0',
        'S' => ' ',
        'Q' => '"',
        'H' or 'L' => null,
        _ => ' ',
    };

    /// <summary>ISO §2023:8.5.2.1 Table 2, read as written.</summary>
    internal static CobolClass? ClassOfCategory(PicCategory category) => category switch
    {
        PicCategory.Alphanumeric => CobolClass.Alphanumeric,
        // ⛔ NumericEdited sits under ALPHANUMERIC in Table 2 when its usage is display — which is why it is not
        // a legal argument to a rule demanding CLASS NUMERIC (ABS). It is reported as its own REFINED member so
        // that a CATEGORY-worded rule can still see the category Table 2 folds away (§2023:15.68.3 AR1, "shall be of
        // category alphanumeric or national"); every CLASS-worded rule reads it through TableTwoClass.
        // ⚠ A numeric-edited item does NOT de-edit into a rule demanding §2023:15.3's INTEGER TYPE: the owner decision
        // refutes that reading, and the member's own doc comment says so.
        PicCategory.NumericEdited => CobolClass.NumericEditedDeEditing,
        PicCategory.National => CobolClass.National,
        PicCategory.Numeric => CobolClass.Numeric,
        PicCategory.Boolean => CobolClass.Boolean,
        PicCategory.ObjectReference => CobolClass.Object,
        // ISO §2023:8.5.2.1 Table 2 collapses all THREE pointer categories — data-pointer, function-pointer and
        // program-pointer — into class Pointer, and all three are now declarable, so all three are named
        // here. USAGE FUNCTION-POINTER is a real declaration, not a staged-loud refusal, and the
        // justification "documented non-support, COBOL1564, Annex A.3" is false in every
        // clause — A.3 does not contain function-pointer, A.4's entire SET inventory is three items and
        // contains neither format 8 nor format 15, and docs/CONFORMANCE.md §4 carries no such item.
        PicCategory.Pointer or PicCategory.ProgramPointer or PicCategory.FunctionPointer => CobolClass.Pointer,
        PicCategory.MessageTag => CobolClass.MessageTag,    // Table 2's class message-tag (§2023:13.18.60.4 GR9)
        _ => null,                                         // Group is handled by the caller
    };

    /// <summary>
    /// ISO §2023:8.5.2.1 Table 2's CLASS column, read over THIS LATTICE'S REFINED MEMBERS — the ONE answer to
    /// "what class is this operand, for a rule that says CLASS".
    /// </summary>
    /// <remarks>
    /// <para>
    /// ⛔ <see cref="CobolClass"/> IS NOT THE CLASS COLUMN. One of its members is FINER than the class it
    /// belongs to, kept apart on purpose so a CATEGORY-worded rule can see the category Table 2 folds away:
    /// <see cref="CobolClass.NumericEditedDeEditing"/> is category numeric-edited, whose CLASS is alphanumeric.
    /// §2023:8.4.3.3.4 GR6c says it in words — "the categories numeric and numeric-edited are considered class and
    /// category national if the usage is national; otherwise they are considered class and category
    /// alphanumeric" — and §2023:8.5.2.1's own closing sentence is why the distinction has to exist at all: "Use of
    /// the name of a data class or data category in the rules of COBOL refers to the category unless class is
    /// specifically indicated." §2023:15.68.3 is the proof that BOTH readings are needed of the same operand: r1 is
    /// category-worded ("shall be of category alphanumeric or national") and r2 is class-worded ("shall be of
    /// the same class as argument-1").
    /// <para>⚠ <see cref="CobolClass.Alphabetic"/> is NOT such a member and must not be folded here — Table 2
    /// gives category alphabetic its own CLASS row. Cross rules merge it with alphanumeric by a rule-level
    /// exception they each state (see <see cref="IntrinsicArgumentRules.CrossBlock"/>), which is a different fact.</para>
    /// </para>
    /// <para>
    /// ⛔ IT IS A PROJECTION AND NOT A FOLD, and that distinction is the point.
    /// A hand-written ONE-CASE fold (Alphabetic → Alphanumeric) in <see cref="IntrinsicArgumentRules.CrossViolation"/> would
    /// reject <c>FUNCTION FIND-STRING(&lt;PIC ZZ9 item&gt; "5")</c> — legal under §2023:15.37.3
    /// r2, which admits "a data item or literal of either class alphabetic or alphanumeric" — as COBOL1627 with a
    /// message that NAMES the operand's class "alphanumeric (numeric-edited)" in the same
    /// sentence in which it refuses it for not being alphanumeric. TEN catalogued functions would inherit it, because
    /// every cross rule intersects these same candidate sets. A class the lattice refines is un-refined ONCE,
    /// here, never remembered at each screen.
    /// </para>
    /// <para>
    /// The national half of GR6 c) is <see cref="CobolClass.NumericEditedNational"/> (a <c>PIC ZZ9 USAGE NATIONAL</c>
    /// item, witnessed by <c>conformance:cases/13.18.63-VALUE/pb876_national_value_no_editing_bwz_inert</c>);
    /// this projection un-refines it to <see cref="CobolClass.National"/> exactly as it un-refines its display twin.
    /// </para>
    /// </remarks>
    public static CobolClass TableTwoClass(CobolClass c) => c switch
    {
        CobolClass.NumericEditedDeEditing => CobolClass.Alphanumeric,
        CobolClass.NumericEditedNational => CobolClass.National,
        _ => c,
    };

    /// <summary>Every lattice member whose §2023:8.5.2.1 Table-2 CLASS is one of <paramref name="classes"/>, in the
    /// rule's own wording order with each class's refinements following it — how a CLASS-worded §15 argument rule
    /// states its admissible set, so a refined member is admitted BY ITS CLASS and never by being remembered in
    /// the list.</summary>
    /// <remarks>⛔ THE LITERAL LISTS IT REPLACES WERE THE HAND-MAINTAINED FORM OF <see cref="TableTwoClass"/>
    /// (CLAUDE.md rule 5 — "never a hand-maintained list where a structure belongs"). The AlphabeticAlphanumericOrNational,
    /// Concat, Numeric, Integer and Boolean arms each spelled out which refined members their class admits, so the NEXT refined
    /// member would have to be remembered at five sites plus <see cref="IntrinsicArgumentRules.CrossViolation"/> — and the sixth site
    /// had already been forgotten. A CATEGORY-worded rule is not a set here at all: it is a class set plus the
    /// <see cref="ArgPredicateKind.CharacterCategory"/> predicate, because the class column cannot
    /// derive a category set.</remarks>
    internal static CobolClass[] ByClass(params CobolClass[] classes) =>
        [.. classes.SelectMany(cls => Enum.GetValues<CobolClass>().Where(m => TableTwoClass(m) == cls)).Distinct()];

    /// <summary>The operand's class for a diagnostic — the one it has, or the choice it offers.</summary>
    internal static string Describe(CobolClass[] candidates, EditionInfo edition) => candidates.Length == 1
        ? Name(candidates[0])
        : string.Join(" or ", candidates.Where(c => edition.HasClassNational || c is not (CobolClass.National or CobolClass.Boolean)).Select(Name));

    internal static string Name(CobolClass c) => c switch
    {
        CobolClass.Alphabetic => "alphabetic",
        CobolClass.Alphanumeric => "alphanumeric",
        CobolClass.NumericEditedDeEditing => "alphanumeric (numeric-edited)",
        CobolClass.Boolean => "boolean",
        CobolClass.National => "national",
        CobolClass.NumericEditedNational => "national (numeric-edited)",
        CobolClass.Numeric => "numeric",
        CobolClass.MessageTag => "message-tag",
        CobolClass.Object => "object",
        CobolClass.Pointer => "pointer",
        CobolClass.Index => "index",
        // Exhaustive: a member added to CobolClass is spelled here, never by its C# name.
        _ => throw new System.Diagnostics.UnreachableException($"CobolClass.{c} has no §2023:8.5.2.1 Table 2 class name"),
    };

    /// <summary>
    /// ISO §2023:8.5.2.1 — the data category of a bound OPERAND, TOTAL over the statically categorized
    /// shapes THE one definition; <c>IntrinsicBinder</c> reads it from here rather
    /// than keeping its own copy (<c>feedback_one_rule_one_place</c>), and so does
    /// <see cref="CollatingSelection.OperandCategory"/>, the comparison/collation face of the same question.
    /// <para>⛔ IT WAS WRITTEN DOWN TWICE, AND THE SECOND COPY DROPPED THREE SHAPES.
    /// <c>CollatingSelection.OperandCategory</c> carried its own switch that answered NULL for a
    /// <c>BoundComputedOperand</c>, for a numeric-result <c>BoundIntrinsicCall</c> and for a
    /// <c>BoundBoolOperand</c>, and <see cref="CollatingSelection.ForComparison"/> reads a null as the
    /// ALPHANUMERIC arm — so an EVALUATE THROUGH range with ARITHMETIC-EXPRESSION ends (§2023:14.9.13.2's
    /// arithmetic-expression-3/-4, numeric by §2023:8.8.1.1) classified ALPHANUMERIC and slipped past §2023:14.9.13.3
    /// SR3's class screen: <c>EVALUATE N WHEN A + 1 THRU B + 2 IN AL</c> compiled clean and was evaluated as a
    /// STRING range under AL (measured). One reader now, so a shape added here is seen by both faces.</para>
    /// A categorized literal (plain or ALL —
    /// §2023:8.3.3.6.4 GR9 gives an ALL literal its literal's category), a field reference, a nested intrinsic's own
    /// result category, or numeric for a computed arithmetic expression; null only for the genuinely
    /// context-dependent shapes (figuratives, §2023:8.3.3.6.4 GR1/GR4; error operands).
    /// <para>
    /// ⛔ A REF-MOD VIEW TAKES §2023:8.4.3.3.4 GR6's REWRITES THROUGH THE ONE READER (<see cref="RefModPlace.CategoryOf"/>).
    /// An earlier revision read the INNER item's category while its own comment cited GR6 — GR6c rewrites a
    /// numeric view to class-and-category ALPHANUMERIC, so <c>FUNCTION MAX(N9(1:1) "A")</c> is a UNIFORM
    /// alphanumeric list (§2023:15.59.3 AR2) whose answer is "A" by the §2023:8.8.4.2.7 relation — and the skipped rewrite
    /// sent it down the numeric row, where it ANSWERED 0 (measured). One citation, two behaviors — the code now
    /// implements the clause it names.
    /// </para>
    /// <para>
    /// ⛔ A GROUP ANSWERS ITS §2023:8.5.2.1 CLASS — "an alphanumeric group item has class and category alphanumeric"
    /// — NOT null. The former null was defended as "the honest answer", and its OWN analysis refuted that: a group
    /// with no GROUP-USAGE clause that is not strongly typed is an alphanumeric group item (§2023:13.18.29.4 GR3), a
    /// fixed, statically-known category that null mis-reported as unknowable. The cost was measured twice:
    /// <c>FUNCTION MAX(G1 G2)</c> resolved its TYPE through the numeric row while <c>IsStringOperand</c> chose the string
    /// BODY, and the two halves of one decision disagreeing crashed at run time ("no numeric render recipe" —
        /// the shape both sites' comments warn about); and <c>DISPLAY-OF(group)</c> sailed past the
    /// §2023:15.26.3 AR1 class-national screen. A bit or national group never reaches the Alphanumeric fallback: it
    /// answers its as-if picture's category through <c>OperandPic</c> (§2023:13.18.29.4 GR1b/GR2b). A strongly-typed
    /// group does reach it, though its class is its type-name (§2023:8.5.2.1): Alphanumeric is §2023:15.3 AR2's reading
    /// of it as an argument ("treated as though they were of class and category alphanumeric"), and the relation
    /// screen asks <c>StrongTypeModel</c> before this (§2023:8.8.4.2.3 SR1).
    /// </para>
    /// </summary>
    public static PicCategory? OperandCategory(BoundOperand op) => op switch
    {
        // A literal its edition gate refuses has no category a rule may judge (kb/Work PB7431): "not statically decidable",
        // as a recovery profile is.
        BoundStringLiteral { IsRefused: true } or BoundAllLiteral { IsRefused: true } => null,
        BoundStringLiteral sl => sl.Category,
        BoundNumericLiteral => PicCategory.Numeric,
        BoundFieldOperand { Place: RefModPlace rmp } => rmp.Category,
        // ⛔ A table(ALL) ARGUMENT IS ITS ELEMENT AS A STATIC CLASSIFIER SEES IT (TableAllPlace's own contract): `NE (ALL) (3:1)` is a
        // TableAllPlace OVER the reference-modified element, and reading the decorator's Item answered the numeric item's category
        // where §2023:8.4.3.3.4 GR6c makes the view alphanumeric — so `FUNCTION MAX (NE (ALL) (3:1))` typed NUMERIC while
        // `MAX (NE (1) (3:1) NE (2) (3:1))` typed alphanumeric (the COBOL-85 placement screen asks the type).
        BoundFieldOperand { Place: TableAllPlace all } => OperandCategory(new BoundFieldOperand(all.Element)),
        // D20 — THE ONE READER: a bit / national group answers its as-if picture's category (§2023:13.18.29.4
        // GR1a/GR2a), an alphanumeric group ALPHANUMERIC (§2023:8.5.2.1), an elementary item its own.
        // ⛔ THROUGH <c>DataItem.OperandPic</c>, NEVER <c>Pic</c> GUARDED BY <c>IsGroup</c>. The
        // guarded pair spells out exactly what OperandPic (<c>Pic ?? AsIfPic</c>) already is — the same two
        // spellings of one reading that D20 keeps out of the renderer — and the ONLY part that is not
        // OperandPic's is the alphanumeric-group fallback, which is §2023:8.5.2.1's own answer for the item whose
        // OperandPic is null BECAUSE it is an ordinary group (an elementary PICTURE-less usage — INDEX — keeps
        // its honest null).
        // The ANALYZED category: a recovery profile answers null — "not statically decidable" —
        // never its storage placeholder's Alphanumeric.
        BoundFieldOperand f => f.Place.Item.OperandPic is { } opPic ? opPic.AnalyzedCategory
            : f.Place.Item.IsGroup ? PicCategory.Alphanumeric : null,
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } => ic.ResultCategory,
        BoundComputedOperand => PicCategory.Numeric,
        BoundAllLiteral al => al.Category,
        // A boolean EXPRESSION operand (the B-op tier, §2023:8.8.2) is class and category boolean — the classifier is
        // TOTAL over the operand kinds so the relation checkpoint asks it instead of re-deriving.
        BoundBoolOperand => PicCategory.Boolean,
        // An ADDRESS-IDENTIFIER operand: §2023:8.4.3.11.4 GR1 data-pointer / §2023:8.4.3.13.4 GR1
        // program-pointer — the category §2023:8.8.4.2.3 SR5's same-category test reads.
        BoundAddressOperand ao => ao.Category,
        _ => null,
    };

    internal static CobolClass? ClassOfPlace(Place p)
    {
        // ISO §2023:8.4.3.3.4 GR6 — the unique data item reference modification creates has the SAME class and
        // category as identifier-1 except for the three lettered rewrites. This said "class alphanumeric,
        // always", on the authority of a clause number that DOES NOT EXIST (the old text cited "8.4.2.4";
        // cite.py --check reports no such clause). The rule now lives in ONE
        // place; a ref-modified boolean item is class BOOLEAN and a ref-modified national item class NATIONAL.
        // ⛔ A table(ALL) ARGUMENT IS ITS ELEMENT AS A STATIC CLASSIFIER SEES IT (TableAllPlace's own contract):
        // `N-EL (ALL) (1:1)` is a TableAllPlace OVER the reference-modified element, and testing only `p is RefModPlace`
        // fell to the decorator's Item, the numeric element, where §1985:IV.4.3.8.4.4 GR3a applies the reference-modifier
        // to each implicitly specified element and GR5 makes each class and category alphanumeric (§2023:8.4.3.3.4 GR6
        // the same). OperandCategory already peels it, so the two readers of one class now agree.
        if (p is TableAllPlace all)
            return ClassOfPlace(all.Element);
        // A ref-modded GROUP is an elementary alphanumeric item (GR6). A ref-modded ALPHABETIC item stays class
        // alphabetic (GR6 rewrites only the edited and numeric categories; §1985:IV.4.3.8.4.4 GR5 the same): the storage model
        // folds PIC A into PicCategory.Alphanumeric, so the category alone cannot answer and the ONE place classifier's
        // alphabetic rider does, as ClassOfPic reads IsAlphabetic for the whole item.
        if (p is RefModPlace rmp)
            return Table16Operand.Of(rmp).IsAlphabetic ? CobolClass.Alphabetic : ClassOfCategory(rmp.Category);
        return ClassOfItem(p.Item);
    }

    /// <summary>The ONE "is this operand an integer" classifier (§2023:15.2 type 5 for a function result; a scale-0
    /// numeric elementary item for a data item; a literal without a decimal point) — the §15.x integer-argument
    /// rows ask it, and so does every statement rule that says "shall be an integer" (§2023:14.9.28.3 SR2 for the
    /// PERFORM … TIMES count).</summary>
    public static bool IsIntegerOperand(BoundOperand op) => op switch
    {
        // §2023:8.3.3.3.2's closing sentence IS this test: "An integer literal is a fixed-point numeric literal that
        // contains no decimal point" (--check verified). ⚠ It is deliberately the FORM, not the value: `1.0` is
        // not an integer literal though its value is integral, and no §2023:8.3.3.3.3 floating-point literal can be
        // one either — r2 requires its significand to "include a decimal point", so the test excludes the whole
        // floating form without naming it.
        // A FOLDED function value answers by its function's §2023:15.2 type, never by its text's form: §2023:8.4.3.2.3 SR11
        // refuses a numeric function where an integer is required "even though a particular reference … might
        // yield an integer value" (HIGHEST-ALGEBRAIC of a numeric-edited item folds to 999).
        BoundNumericLiteral { FunctionType: { } ft } => ft is IntrinsicType.Integer,
        BoundNumericLiteral n => WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsIntegerLiteralForm(n.Text),
        // ⛔ THE ONE §2023:5.5 2)b)2. PRIMITIVE. This arm read the SCALE alone —
        // `{ Category: Numeric, Scale: <= 0, Usage: not Index }` — and a floating-point item is PICTURE-less, so
        // PicInfo.FloatItem gives it Scale 0 and it answered TRUE: `PERFORM … F TIMES` over a COMP-2 holding 3.7
        // iterated three times with no diagnostic (§2023:14.9.28.3 SR2), and every all-integer-arguments result row
        // selected INTEGER for a floating-point argument. The missing "fixed-point" conjunct now lives in
        // PicInfo.IsIntegerDescription, which the §2023:15.3 type-6 argument screen reads as its complement.
        // ⛔ A REFERENCE-MODIFIED operand is never one: the unique data item it creates takes "class and
        // category national if the usage is national; otherwise ... alphanumeric" for a numeric base (§2023:8.4.3.3.4 GR6;
        // RefModPlace.CategoryOf rewrites numeric away in both directions), so reading the base item's PICTURE through
        // the reference modification let `PERFORM N2 (1:1) TIMES` and SEND's `WITH I9 (1:1)` pass as integer items.
        BoundFieldOperand { Place: RefModPlace } => false,
        BoundFieldOperand { Place.Item: { IsGroup: false } item } =>
            item.Pic is { IsIntegerDescription: true },
        // ⚠ A NESTED CALL IS ASKED FOR ITS RESOLVED TYPE, NOT ITS DECLARED ONE. Reading `ic.Sig.Type` here would
        // answer NUMERIC for `FUNCTION SUM(FUNCTION ABS(I) J)` — ABS's row DECLARES Numeric and resolves to
        // Integer only against its own argument — so the outer "all arguments integer" row would never be
        // selected through a nested integer function. The recursion is bounded by expression nesting depth.
        BoundComputedOperand { Expr: BoundIntrinsicCall ic } =>
            ic.ResultType is IntrinsicType.Integer,
        // The run-time LENGTH / BYTE-LENGTH of a variable-length group is the binder's BoundBinary sum marked
        // FunctionValue: an INTEGER function's value (§2023:15.50.4 RV1 and §2023:15.14.4: the returned value is an integer).
        BoundComputedOperand { FunctionValue: true, Expr: BoundBinary } => true,
        BoundComputedOperand { Expr: BoundHeldValue held } computed => IsIntegerOperand(computed with { Expr = held.Source }),
        // A COUNTER REGISTER is "a temporary unsigned integer data item" (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1) that
        // the binder carries as a computed operand, and §2023:8.4.3.15.3 SR1 admits PAGE-COUNTER / LINE-COUNTER "in any
        // context where an integer data item may appear" — `PERFORM PAGE-COUNTER TIMES` among them, which this
        // classifier accepts.
        BoundComputedOperand { Expr: var register } when AlgebraicRanges.IsCounterRegister(register) => true,
        // The figurative ZERO read numerically IS the integer 0 (§2023:8.3.3.6.4 GR4 — "the numeric value '0'";
        // §2023:8.8.1.1 admits it as an arithmetic operand). It reaches here only in an all-numeric list, because any
        // argument with a character category makes AllIntegerArgs fail on that argument first.
        BoundFigurative { Kind: 'Z' } => true,
        _ => false,
    };

    /// <summary>The EXPRESSION-side entry to the ONE integer classifier above (§2023:14.9.28.3 SR4a
    /// "shall reference an integer data item", SR4 c) / SR5 c) "shall be a … integer"). The varying-phrase's
    /// FROM/BY operands are bound as <see cref="BoundExpr"/>, so this REDUCES the shapes that slot can hold to
    /// their <see cref="BoundOperand"/> twins and asks <see cref="IsIntegerOperand(BoundOperand)"/> — it does not
    /// restate the test. ⛔ A hand-written second copy is how one of two arms rots (feedback two_arm_dispatch):
    /// the §2023:5.5 2)b) primitive stays in exactly one place. A leading sign is part of the numeric literal for this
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
