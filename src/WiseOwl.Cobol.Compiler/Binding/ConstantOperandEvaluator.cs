// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
/// <summary>The AS and FROM operands of a constant entry, evaluated (ISO §2023:13.10.4 GR1/GR2/GR4, one job of the
/// constant-entry binder): AS literal-1 (a string literal, or one constant-name standing for its literal), AS
/// arithmetic-expression-1 through the shared compile-time evaluator, and FROM compilation-variable-name-1 read in the
/// &gt;&gt;DEFINE table where the entry stands (<see cref="CompilationVariableScope"/>). The entry's declaration, its order and its cycles are
/// <see cref="ConstantEntryBinder"/>'s, which constructs this evaluator and asks it for an entry's value; a constant-name operand
/// that re-enters an entry being evaluated is that binder's cycle to report (<paramref name="closesCycle"/>).</summary>
internal sealed class ConstantOperandEvaluator(DataBinder owner, Func<Antlr4.Runtime.ParserRuleContext, bool> closesCycle,
    Func<WrittenReference, ConstantDef?> constantOf)
{
    /// <summary>The constant an AS operand written as one constant-name spells, or null for any other operand. The word
    /// is literal-1, "constant-name-1 may be used anywhere that a format specifies a literal of the class and category of
    /// constant-name-1" (ISO §2023:13.10.3 SR2), and §2023:13.10.2 specifies literal-1 here, so the entry is "as if literal-1 …
    /// were written" (§2023:13.10.4 GR1) and takes that literal's class, category and text (GR2), whatever its class: an
    /// alphanumeric, national or boolean constant-name is no operand of arithmetic-expression-1, which refuses it,
    /// and a numeric one is a single numeric literal, "treated as a literal, not as an
    /// arithmetic-expression" (§2023:13.10.3 SR1), so <c>AS K</c> keeps K's 0.25 where the expression form truncates
    /// (§2023:13.10.4 GR4). A word that closes a circular dependence is left to the arithmetic path, which reports it
    /// once (§2023:13.10.3 SR5). The caller restates only the entry's own name, GLOBAL and specification (the word, SR9's
    /// subject); the named constant's <see cref="ConstantDef.WrittenLiteral"/> is literal-1 here too and is kept.</summary>
    internal ConstantDef? ConstantLiteralOperand(Core.ArithmeticExpressionContext operand) =>
        SoleOperand.DataRef(operand) is { } word && !closesCycle(word) ? constantOf(word) : null;

    /// <summary>FROM compilation-variable-name-1. The name is read in the &gt;&gt;DEFINE
    /// table where this entry stands (<paramref name="entryStart"/>, its first token; <see cref="CompilationVariableScope"/>), §2023:7.3.11.4 GR1 scopes a definition to "text that follows a DEFINE directive
    /// specifying compilation-variable-name-1 without the OFF phrase", and the one place that may be used outside
    /// conditional compilation includes "a constant entry where the FROM phrase is specified":
    /// <list type="bullet">
    /// <item>§2023:13.10.3 SR8, "Compilation-variable-name-1 shall be a compilation-variable-name for which the defined
    /// condition is currently true": never defined before the entry, last defined with OFF (§2023:7.3.11.4 GR2), or a
    /// PARAMETER the environment supplied no value for (GR4), each refused here.</item>
    /// <item>§2023:13.10.4 GR1, the constant is "as if … the text represented by compilation-variable-name-1 were written
    /// where constant-name-1 is written", and GR2, its class and category are those of "the literal represented by
    /// compilation-variable-name-1" (<see cref="CtValue.Category"/>).</item>
    /// </list>
    /// The value is the one step 2b of text manipulation substitutes (§2002:7.1 GR2b "substitution of compilation-variable
    /// values into constant entries", §2014:7.2, §2023:7.2.1): step 2 runs in encounter order, so the definition in force where
    /// the entry stands is the one it meets, and it runs before the REPLACE statements of step 3, so the text stage keeps
    /// every REPLACE operand off the name read here (<c>ConstantEntryFromPhrase.SubstitutedOperands</c>) and the word is the
    /// one the source wrote.
    /// The name lives in the compilation-variable namespace, never the data division's: §2023:8.3.2.2 1) lets it be spelled
    /// like any other user-defined word, so <c>FROM CQ</c> beside <c>01 CQ CONSTANT AS …</c> reads the variable.
    /// A numeric variable's text is the directive's literal, written with a period (NOTE 4 of §2023:12.3.7.4, directives are
    /// processed before DECIMAL-POINT IS COMMA takes effect), so under the comma mode its decimal separator becomes the
    /// comma that writes the same value in this source unit.</summary>
    internal ConstantDef? BindConstantFrom(
        string name, bool isGlobal, Core.CobolWordContext variable, Antlr4.Runtime.IToken entryStart, string where)
    {
        string word = variable.GetText();
        if (owner.CompilationVariables.DefinitionAt(word, entryStart) is not { Value: { } value })
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.FromCompilationVariableName1Compilation, where, word);
            return null;
        }
        // §2023:13.10.3 SR9 compares the specification as written; FROM and the name are the whole of it.
        string spec = "FROM " + word;
        if (value.Category == CtCategory.Numeric)
        {
            string text = owner.State.Configuration.DecimalPointIsComma ? value.Text.Replace('.', ',') : value.Text;
            string? integer = NumericLiteral.IsIntegerLiteralForm(value.Text) ? CtNumeric.ToIntegerText(value.Number) : null;
            return new ConstantDef(name, PicCategory.Numeric, text, integer, isGlobal, text, spec, WrittenLiteral: null);
        }
        var folded = VariableStringValue(value, where);
        return new ConstantDef(name, folded.Category, folded.Value, null, isGlobal, folded.RawText, spec, value.WrittenLiteral);
    }

    /// <summary>The class, category and value a STRING-class compilation variable gives the constant entry that names it
    /// in its FROM phrase (§2023:13.10.4 GR2: "the class and category of constant-name-1 is the same as that of … the
    /// literal represented by compilation-variable-name-1"). The one reading, shared by the data bind
    /// (<see cref="BindConstantFrom"/>) and the pre-bind reader (<c>PreBindConstants.Identify</c>), so the two cannot
    /// disagree on what a FROM constant is.</summary>
    internal static ConcatFolder.Folded VariableStringValue(CtValue value, string where) =>
        // Every string category is named: a new CtCategory fails loudly here instead of binding as the last one.
        value.Category switch
        {
            CtCategory.Alphanumeric => new ConcatFolder.Folded(PicCategory.Alphanumeric, value.Text),
            CtCategory.National => new ConcatFolder.Folded(PicCategory.National, value.Text),
            CtCategory.Boolean => new ConcatFolder.Folded(PicCategory.Boolean, value.Bits!.Bits),
            _ => throw new InvalidOperationException($"{where}: compile-time category {value.Category} has no "
                + "constant-entry class — CtCategory grew a member this binder does not read"),
        };

    /// <summary>AS literal-1 for the STRING classes (§2023:13.10.4 GR1/GR2, the constant is the literal; class and
    /// category preserved). A §2023:8.8.3 concatenation expression folds to its equivalent single literal FIRST
    /// (GR3 of §2023:8.8.3.3, the ConcatFolder chokepoint), so <c>AS "A" &amp; "B"</c> is the literal "AB". A
    /// figurative constant is rejected (§2023:13.10.3 SR6).</summary>
    internal ConstantDef? BindConstantStringLiteral(
        string name, bool isGlobal, string spec, Core.NonNumericLiteralContext nn, string where, bool isLevel78)
    {
        // A level-number 78 entry (an extension) may name a figurative constant, and is that figurative constant wherever it stands.
        if (isLevel78 && nn.figurativeConstant() is { } written)
        {
            var figurative = owner.LiteralEnv.FigurativeOf(written);
            if (ConcatFolder.FoldAllLiteral(figurative, owner.LiteralEnv, owner.Edition) is { } literal1)
                return new ConstantDef(name, literal1.Category, literal1.Value, null, isGlobal, "ALL" + literal1.RawText, spec, WrittenLiteral: null)
                    { NoValue = literal1.NoValue, Figurative = figurative };
            if (ConcatFolder.FigurativeChar(figurative, PicCategory.Alphanumeric, owner.LiteralEnv) is { } character)
            {
                bool isZero = figurative.zeroWord() is not null;
                string text = character.ToString();
                return new ConstantDef(name, isZero ? PicCategory.Numeric : PicCategory.Alphanumeric, text, isZero ? text : null, isGlobal,
                    figurative.GetText(), spec, WrittenLiteral: null) { Figurative = figurative };
            }
        }
        if (nn.concatenationExpression() is { } ce)
        {
            // A concatenation is "equivalent to a literal" (§2023:8.8.3.3 GR3), never one written literal token.
            var folded = ConcatFolder.Fold(ce, owner.Edition, owner.LiteralEnv);
            return new ConstantDef(name, folded.Category, folded.Value, null, isGlobal, folded.RawText, spec, WrittenLiteral: null) { NoValue = folded.NoValue };
        }
        if (nn.figurativeConstant() is not null)
        {
            owner.Edition.Error(DiagnosticArms.ConstantEntryRule.Literal1NotFigurativeConstant, where, WrittenSource.Of(nn));
            return null;
        }
        // The predefined NULL is an identifier, not literal-1, and §2023:13.10.3 SR7 makes every operand of
        // arithmetic-expression-1 a literal, so no alternative of the AS operand admits it (taking it for the boolean arm would make this decoder throw).
        if (nn.predefinedNull() is not null)
        {
            PredefinedNullRule.Report(owner.Edition, $"the AS operand of {where}, which is literal-1 or an arithmetic "
                + "expression whose operands are all literals ("
                + owner.Edition.Edition.CiteRule("§1985:I.1.5.2.5.2", "§2023:13.10.2", y2002: "§2002:13.9.1", y2014: "§2014:13.10.1") + "; "
                + owner.Edition.Edition.Cite("§1985:I.1.5.2.5.2", "§2023:13.10.3 SR7", y2002: "§2002:13.9.2 SR7", y2014: "§2014:13.10.2 SR7") + ")");
            return null;
        }
        var token = LiteralTokenValue(nn, where);
        return new ConstantDef(name, token.Category, token.Value, null, isGlobal, token.RawText, spec, nn.GetText()) { NoValue = token.NoValue };
    }

    /// <summary>The class, category and value of a nonnumeric literal written as one literal token: an alphanumeric,
    /// hexadecimal, national or boolean literal (§2023:13.10.4 GR2 for a constant entry's literal-1). The caller has already
    /// taken the concatenation, figurative and NULL alternatives. The one decoder, shared by the data bind
    /// (<see cref="BindConstantStringLiteral"/>), the pre-bind reader (<c>PreBindConstants.Identify</c>) and the AS-phrase
    /// screen (<see cref="ExternalizedName"/>), whose literal and constant-name operands therefore decode alike.</summary>
    internal static ConcatFolder.Folded LiteralTokenValue(Core.NonNumericLiteralContext nn, string where) =>
        // The quoted literal is read by the one QuotedLiteral reader; any other nonNumericLiteral arm
        // fails loudly here instead of being decoded as a literal.
        QuotedLiteral.In(nn) is { } literal ? ConcatFolder.Folded.Of(literal)
        : throw new InvalidOperationException($"{where}: nonNumericLiteral alternative '{WrittenSource.Of(nn)}' has no "
            + "decoding — the grammar rule grew an arm this decoder does not read");

    /// <summary>The arithmetic-expression AS form. §2023:13.10.3 SR1 first: an operand that is a single numeric
    /// literal is a literal, not an arithmetic expression, <c>AS 0.25</c> keeps class/category numeric with
    /// its non-integer value (GR1/GR2), where the expression form would have truncated to an integer (GR4).
    /// Otherwise the expression evaluates per §2023:7.3.6 and the result is an integer (§2023:13.10.4 GR4 + §2023:7.3.6.3 GR3).</summary>
    internal ConstantDef? BindConstantArithmetic(
        string name, bool isGlobal, string spec, Core.ArithmeticExpressionContext expr, string where, bool isLevel78)
    {
        // §2023:7.3.6 evaluation via the one shared evaluator: §2023:7.3.11.4 GR5 (single-literal reclassification, so
        // AS 0.25 keeps 0.25) and §2023:7.3.6.3 GR3 (integer truncation of an expression's final result) are applied at
        // its public boundary. The binder supplies numeric-name resolution (a numeric constant substitutes
        // its literal, §2023:13.10.3 SR2/GR1), routes the evaluator's diagnostics to its own codes, and names the
        // operand source per §2023:13.10.3.
        bool restsOnRefused = false;
        var evaluator = new CompileTimeExpressionEvaluator(
            edition: owner.Edition.Edition,
            resolveName: word => ResolveConstantName(word, ref restsOnRefused),
            diag: new ConstantEvaluatorDiagnostics(owner, isLevel78),
            vocab: new CtOperandVocabulary(
                "numeric constant-names substituting them", owner.Edition.Edition.CiteRule("§1985:I.1.5.2.5.2", "§2023:13.10.3 SR6, SR7 / §2023:7.3.6.2 SR1b", y2002: "§2002:13.9.2 SR6, SR7 / §2002:7.2.5.1 SR1b", y2014: "§2014:13.10.2 SR6, SR7 / §2014:7.3.5.1 SR1b")),
            decimalPointIsComma: owner.State.Configuration.DecimalPointIsComma) { AppliesOperatorsInWrittenOrder = isLevel78 };
        // A constant whose value depends on a refused entry has no value of its own: the recovery operand keeps the evaluator quiet
        // and is never this constant's literal, whose class a reference would then be judged by.
        if (evaluator.EvaluateArithmeticOperand(expr, where) is not { } n || restsOnRefused) return null;
        // The constant carries the literal as written (§2023:13.10.4 GR1), never a normalized form; its
        // value, where an integer position needs one, is the evaluator's: derived once, from the one literal parser.
        return new ConstantDef(name, PicCategory.Numeric, n.Literal,
            n.IsInteger ? CtNumeric.ToIntegerText(n.Value) : null, isGlobal, n.Literal, spec, WrittenLiteral: null);
    }

    /// <summary>The value of a bare constant-name (§2023:7.3.6.2 SR1b; substituted by §2023:13.10.4 GR1), or null when the
    /// name is not a currently-defined constant: the shared compile-time evaluator's name-resolution callback.
    /// The CONSTANT-entry arithmetic path uses only the NUMERIC case (§2023:7.3.6.2 SR1b), so a non-numeric constant
    /// resolves to null and is rejected there, and so does a floating-point constant (§2023:7.3.6.2 SR1b, its
    /// substituted literal is not fixed-point). A constant's <see cref="ConstantDef.Text"/> is its literal as written,
    /// so its value is read the way the written literal's is: through the one numeric-literal
    /// normalizer in this program's DECIMAL-POINT mode (§2023:12.3.7.4 GR14a, already screened when the constant was
    /// bound, so no issue can arise here) and the one literal parser; it enters the expression in the edition's
    /// arithmetic mode at the evaluator. <paramref name="restsOnRefused"/> is set when the constant has no value because its own entry was
    /// reported (a circular dependence, a bad operand).</summary>
    private CtValue? ResolveConstantName(Core.CobolWordContext word, ref bool restsOnRefused)
    {
        // A constant that closes a circular dependence (§2023:13.10.3 SR4/SR5, reported by ReportConstantCycle) or whose
        // own entry failed reads 1 (never 0: a recovered PICTURE repetition or divisor stays legal), so the evaluator
        // adds no second "not a constant-name" error for the same mistake (the compile has already failed, the
        // ExpandPicConstants "(1)" recovery precedent).
        if (closesCycle(word)) { restsOnRefused = true; return FailedConstantOperand; }
        if (owner.Symbols.Identify(word, NameClasses.Constant, report: true)?.Symbol is { Category: PicCategory.Numeric } d
            && NumericLiteral.Normalize(d.Text, owner.State.Configuration.DecimalPointIsComma, out _) is var canonical
            && !NumericLiteral.IsFloatingPointForm(canonical)
            && CtNumeric.TryParseLiteral(canonical, out var v))
            return CtValue.Numeric(v, d.Text);
        if (!owner.Symbols.Constants.IsFailedConstant(word)) return null;
        restsOnRefused = true;
        return FailedConstantOperand;
    }

    /// <summary>The recovery operand of a constant whose own entry was reported.</summary>
    private static readonly CtValue FailedConstantOperand = CtValue.Numeric(new WiseOwl.Cobol.Runtime.Values.Numeric.CobolDec(1, 0), "1");

    /// <summary>Routes the shared compile-time evaluator's diagnostics to the CONSTANT-entry binder's own codes: an
    /// arithmetic rule → the <c>ConstantEntryRule</c> descriptor; a §2023:12.3.7.4 GR14a separator violation →
    /// COBOL0895.</summary>
    private sealed class ConstantEvaluatorDiagnostics(DataBinder owner, bool isLevel78) : WiseOwl.Cobol.Frontend.Expressions.ICtDiagnostics
    {
        public void Report(WiseOwl.Cobol.Frontend.Expressions.CtDiagCode code, string message, string about = "")
        {
            if (code == WiseOwl.Cobol.Frontend.Expressions.CtDiagCode.NumericSeparator)
                owner.Edition.Error(DiagnosticArms.NumericLiteralDecimalSeparator.InConstantExpression, message);
            // Below COBOL-2002 the constant entry is its gate's alone: the §2023:13.10.3 and §2023:7.3.6 rules
            // of its operand are not asked (a literal's own capacity is the literal's rule, reported where it is written).
            else if (isLevel78 || !owner.Edition.GateRefuses(WiseOwl.Cobol.Editions.Constructs.ConstantEntry2002))
                owner.Edition.Error(DiagnosticArms.ConstantEntryRule.InConstantExpression, message);
        }
    }
}
