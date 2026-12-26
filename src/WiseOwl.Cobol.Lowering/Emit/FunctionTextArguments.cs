// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>An argument as characters, or as its storage's image: every numeric-kind argument renders through the ONE <see cref="NumericRenderer"/> under
/// <see cref="ReceiverContext.None"/>, for a string-channel call has no numeric receiver.</summary>
internal sealed class FunctionTextArguments(EmitContext ctx, NumericRenderer num, FunctionArgumentLists lists)
{
    /// <summary>A string-kind argument (the §2023:15.3 alphanumeric-argument shapes): literals, field display
    /// images, and nested alphanumeric intrinsics. A numeric-category operand in a string-argument position
    /// stays loud — §15's string functions take alphanumeric/national/boolean arguments (the named channel).
    /// ⛔ THE DEFAULT IS NON-ADMITTING AND MUST STAY SO: NUMVAL/NUMVAL-F carry open rows (AR-15.67.3-1 /
    /// AR-15.69.3-1) DEMANDING a compile-time rejection of a numeric literal — widening this default would
    /// turn their wrong-stage defect into a silently-wrong one.</summary>
    internal EmitExpr Str(BoundOperand op) => op.Accept(_strArg ??= new StrArgVisitor(num, admitNumeric: false));

    private StrArgVisitor? _strArg;

    /// <summary>The NUMERIC-ADMITTING string-argument entry (RV-15.12.4-1, RV-15.18.4-1, RV-15.19.4-1) —
    /// for EXACTLY the functions whose §15.x.3 argument rules admit a numeric literal: BASECONVERT argument-1
    /// (§2023:15.12.3 AR1 — "a usage display or national data item or literal, and, if the base … is less than 11,
    /// … an unsigned integer data item or literal"), CONCAT (§2023:15.18.3 AR1 — class numeric is in its list) and CONVERT's
    /// character source formats (§2023:15.19.3 names no class, and §2023:15.3 Table 21 lists Num1 for CONVERT).
    /// The literal renders through the ONE <c>OperandCharacters.AsString</c> image (raw source text — correct for
    /// §2023:15.18.4 RV1; r3's value conditions are NOT the renderer's to enforce and stay recorded on the
    /// ArgumentRule.Unscreened rows). Never a blanket route — the drift test pins the caller set.</summary>
    internal EmitExpr StrNum(BoundOperand op) => op.Accept(_strArgNum ??= new StrArgVisitor(num, admitNumeric: true));

    private StrArgVisitor? _strArgNum;

    /// <summary>The string-argument dispatch — an exhaustive generated-visitor implementation (a new
    /// <see cref="BoundOperand"/> leaf is a compile error), INSTANCE-bound so the nested-intrinsic arm
    /// re-enters the instance <see cref="RenderString"/>. ONE class, two cached flagged instances: <paramref name="admitNumeric"/>'s ONLY difference is the
    /// <see cref="BoundNumericLiteral"/> arm — a second visitor CLASS would silently join the drift test's
    /// end-of-file body slice.</summary>
    private sealed class StrArgVisitor(NumericRenderer num, bool admitNumeric) : IBoundOperandVisitor<EmitExpr>
    {
        private static EmitExpr Loud(BoundOperand n) => K.Loud(NumNodes.Str, $"intrinsic string argument '{n.GetType().Name}'");
        public EmitExpr Visit(BoundStringLiteral n) => Txt(n.Value);
        // An intrinsic function READS its argument's characters and never reads them back, so a strongly-typed group
        // holding a pointer/object leaf (§2023:15.3 type 2: "treated as though they were of class and category
        // alphanumeric") takes the one-way transfer image, not the two-way Tier-C refusal.
        public EmitExpr Visit(BoundFieldOperand n) => new OperandCharacters(num).AsTransferString(n, "intrinsic function argument");
        // THE CURRENT RECORD is built only for a READ/RETURN INTO implicit MOVE, so no intrinsic
        // argument list can hold one today — but its image is alphanumeric and already written down once, so this
        // DELEGATES rather than going loud (the same delegation the field arm above makes; a loud arm here would
        // be a wrong-stage failure, as for figuratives).
        public EmitExpr Visit(BoundCurrentRecord n) => new OperandCharacters(num).AsString(n);
        public EmitExpr Visit(BoundComputedOperand n) =>
            n.Expr is BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } nested
                ? num.Intrinsics.RenderStringNode(nested)   // string-class results incl. national (§2023:15.66) + boolean (§2023:15.13 — the '0'/'1' substrate)
            // ⛔ THE --permissive COERCION OF A PARENTHESIZED ITEM OR LITERAL AT A CHARACTER POSITION: the
            // binder makes `(X9)` an arithmetic expression, so strict mode refuses it at a string function (COBOL0844 / COBOL1627) and
            // --permissive warns and coerces — the coercion offered every other operand that holds characters is its own image, and the
            // enclosed item or literal is that operand. The two
            // numeric-admitting positions (CONCAT, BASECONVERT argument-1) are no coercion site: their "data item or literal" rule
            // refuses the expression's SHAPE in every mode (IntrinsicArgumentRules.IsCoercible), so this arm never serves them.
            : n.EnclosedOperand is { } enclosed
                ? enclosed.Accept(this)
            // ⛔ A NUMERIC FUNCTION'S RETURNED VALUE AT A NUMERIC-ADMITTING POSITION. CONCAT §2023:15.18.3 AR1
            // lists class numeric and BASECONVERT §2023:15.12.3 AR1 a numeric argument-1 below base 11, and §2023:8.4.3.2.3 SR12
            // exempts "the integer form of the ABS function" from the bar on integer functions at an unsigned-integer
            // position — so `FUNCTION CONCAT(FUNCTION ABS(3) "A")` is LEGAL and must not compile clean and abort at run
            // time on this arm (the wrong-stage family). Its text is the ONE numeric-function image,
            // OperandCharacters.AsString's (DOC-A.1-92: the significant digits, no padding), exactly what a numeric LITERAL
            // argument renders beside it. The binder bars every other numeric/integer function here (SR11/SR12), so a
            // non-admitting position still reaches Loud only through a --permissive coercion.
            : admitNumeric && n.Expr is BoundIntrinsicCall { ResultCategory: PicCategory.Numeric }
                ? new OperandCharacters(num).AsString(n)
            // ⛔ A COUNTER REGISTER AS A CHARACTER ARGUMENT. LINAGE-COUNTER, LINE-COUNTER and PAGE-COUNTER each a
            // "temporary unsigned integer data item" of class and category numeric (§2023:8.4.3.14.4 GR1, §2023:8.4.3.15.4 GR1), a DATA ITEM
            // like the numeric field the field arm above images without asking which position it is at, so CONCAT (§2023:15.18.3 AR1) and
            // BASECONVERT argument-1 (§2023:15.12.3 AR1) admit it bare and it compiled clean and died on the loud arm below (the
            // wrong-stage family). Its image is the unsigned integer item's, the ONE form OperandCharacters.AsString gives a register in a
            // string context (its digits zero-filled to the register's implicit digit count, AlgebraicRanges.CounterRegisterDigits).
            // The usage screens see the register through OperandUsage.StaticUsageOf (its description's usage), so CONCAT
            // r2/r3 and BASECONVERT r1 refuse LINE-/PAGE-COUNTER (binary) as they refuse a declared BINARY item, and only
            // LINAGE-COUNTER (a DISPLAY item) reaches this arm; it renders.
            : OperandCharacters.IsCounterRegister(n)
                ? new OperandCharacters(num).AsString(n)
            // ⛔ THE --permissive COERCION OF A COMPOUND ARITHMETIC EXPRESSION AT A CHARACTER POSITION: `TRIM (I2 + 1)`
            // is refused in every strict mode (an arithmetic expression is class numeric where TRIM requires a character class,
            // COBOL1627), and --permissive demotes the refusal to a warning and coerces. An expression holds no characters, so its
            // image is its VALUE's text, the one form a numeric function's returned value has at a character position
            // (OperandCharacters.AsString, DOC-A.1-92): TRIM (I2 + 1) of I2 = 2 is "3". Reaching the loud arm below would die at run
            // time with NotImplementedCobolFeatureException on legal-shaped, warned source (the wrong-stage family). A parenthesized
            // item or literal is the enclosed operand's own image (above); the positions that read characters keep the error
            // (IntrinsicArgumentRules.IsCoercible), so this arm never serves them.
            : n.Expr is BoundBinary or BoundNegate or BoundPower or BoundHeldValue
                ? new OperandCharacters(num).AsString(n)
                : Loud(n);
        public EmitExpr Visit(BoundOperandError n) => K.Loud(NumNodes.Str, n.Feature);
        // An address-identifier is class pointer: the binder admits it only as a relation operand, which
        // ConditionRenderer's pointer arms render, and an INVOKE argument, which InvokeArgumentEmitter renders — never a
        // character or numeric value. A class-screened intrinsic position refuses it even under --permissive, whose
        // coercion is offered only for an operand that holds characters (IntrinsicArgumentRules.IsClassCoercible;
        // UPPER-CASE (ADDRESS OF X) is refused). Reaching this is a binder hole, so it is LOUD, never a guessed value.
        public EmitExpr Visit(BoundAddressOperand n) => K.Loud(NumNodes.Str, "address-identifier as a character argument");
        // Admitted PER-FUNCTION: the raw source-text image via the ONE OperandCharacters channel where the
        // function's §15.x.3 rule admits a numeric literal (see StrNum); Loud everywhere else — see Str's ⛔.
        public EmitExpr Visit(BoundNumericLiteral n) => admitNumeric ? new OperandCharacters(num).AsString(n) : Loud(n);
        // ⛔ A FIGURATIVE CONSTANT IS A LEGAL INTRINSIC ARGUMENT, AND ITS IMAGE IS ALREADY WRITTEN DOWN ONCE.
        // §2023:8.3.3.6.3 SR1 admits a figurative constant "whenever 'literal' appears in a format",
        // and §2023:8.4.3.2.3 SR8 makes a literal a valid argument-1 — so `FUNCTION LOWER-CASE(SPACE)` is legal source.
        // Rendering EmitText.LoudValue here would compile CLEAN and abort at RUN TIME with
        // "intrinsic string argument 'BoundFigurative'": the wrong-stage family, on legal input.
        // The image is §2023:8.3.3.6.4 GR3's, for the case where "the length of the string is NOT specified in the
        // rules for the context" — which is exactly a bare function argument: (b) a figurative other than
        // ALL literal-1 is ONE character, (c) otherwise the length of literal-1. OperandCharacters.AsString
        // implements precisely that, PCS-aware (its BoundFigurative interception is collating-context sensitive,
        // which a local copy here could not be, since this visitor cannot reach the renderer's collating state).
        // So these delegate rather than re-deriving it — the same delegation the BoundFieldOperand arm above
        // already makes.
        public EmitExpr Visit(BoundFigurative n) => new OperandCharacters(num).AsString(n);
        public EmitExpr Visit(BoundAllLiteral n) => new OperandCharacters(num).AsString(n);
        public EmitExpr Visit(BoundPredefinedNull n) => new OperandCharacters(num).AsString(n);   // throws — never an intrinsic argument
        // A boolean EXPRESSION argument (§2023:8.4.3.2.3 SR8): its '0'/'1' image through the ONE boolean
        // renderer — INTEGER-OF-BOOLEAN(BIT-A B-AND BIT-B) reads the combined bit string.
        public EmitExpr Visit(BoundBoolOperand n) => BooleanRenderer.Node(n.Expr, num);
    }

    /// <summary>The variadic string-argument list. <paramref name="admitNumeric"/> defaults FALSE and is passed
    /// true by exactly one caller (CONCAT — §2023:15.18.3 AR1 lists class numeric): four arms with three different
    /// §15.x.3 argument rules share this helper, so the admission is a parameter, never a global flip
    /// (§2023:15.26.3 AR1 / §2023:15.66.3 AR1 exclude class numeric outright).</summary>
    internal EmitExpr[] StrArgList(BoundIntrinsicCall ic, bool admitNumeric = false) =>
        lists.ArgArray(ic, 0, NumNodes.Str, a => StrBeside(ic, a, admitNumeric)) is { } array ? [array]   // a table(ALL) enumerates
        : [.. ic.Args.Select(a => StrBeside(ic, a, admitNumeric))];

    /// <summary>One argument of a list whose rules make it uniform in class. A figurative constant takes its characters from the context: "When a figurative
    /// constant is used in a context requiring national characters, the figurative constant represents a national character value" (§2023:8.3.3.6.4 GR1), so
    /// beside a national argument HIGH-VALUE and LOW-VALUE are the national collating sequence's (GR6, GR7).</summary>
    internal EmitExpr StrBeside(BoundIntrinsicCall ic, BoundOperand a, bool admitNumeric = false) =>
        a is BoundFigurative && IntrinsicResultType.HasNationalArgument(ic.Args) ? new OperandCharacters(num).AsString(a, category: PicCategory.National)
        : admitNumeric ? StrNum(a) : Str(a);

    /// <summary>CONVERT's ANY-source argument: the STORAGE of argument-1, one character per byte (§2023:15.19.3 AR7: any usage, contents need not be
    /// valid for it, so never the display image). It is the representation a group MOVE preserves, asked of the one codec
    /// (<see cref="StorageImage.GroupMoveSender"/>): an item's bytes, a national literal or function's UTF-16BE pairs, a boolean function's packed
    /// bits (§2023:15.2 GR2, GR3), a boolean literal's characters (docs/CONFORMANCE.md D-B3), a numeric literal or function's digits (D-B4), a
    /// figurative's one character. Three operands are no MOVE sender and have their own arm: a class-boolean item in grouping parentheses, "a
    /// boolean expression enclosed in parentheses" (§2023:8.8.2), whose parentheses leave the item's own bits or characters as they are; a counter
    /// register, whose storage is its description's; and an arithmetic expression, a numeric value like a function's.</summary>
    internal EmitExpr StorageArg(BoundOperand op) => op switch
    {
        BoundBoolOperand { Expr: BoundBoolRef { Place: var p } } => StorageOf(p),
        BoundComputedOperand c when OperandCharacters.IsCounterRegister(c) => StorageImage.OfCounterRegister(c, num),
        BoundComputedOperand { Expr: not BoundIntrinsicCall { ResultCategory: not PicCategory.Numeric } } c => B.Call(RuntimeRefs.NumericText.GroupDigits, null,
            new OperandCharacters(num).AsString(c.EnclosedOperand ?? c, deSign: true)),
        _ => StorageImage.GroupMoveSender(ctx.RequiredTree(nameof(FunctionTextArguments)), new OperandCharacters(num), op, "FUNCTION CONVERT of"),
    };

    /// <summary>The raw storage of an argument under a one-way transfer (CONVERT's ANY source, §2023:15.19.3 AR7; BYTE-LENGTH's argument): <see cref="PlaceTree.StorageImage"/>.</summary>
    internal EmitExpr StorageOf(Place p) => ctx.RequiredTree(nameof(FunctionTextArguments)).Places.StorageImage(p, transfer: true);
}
