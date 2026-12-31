// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime.Misc;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// A place of the grammar where the general formats of some editions print nothing. The grammar is the
/// superset of the four editions, and an element of a later edition's format is refused below it by its own gate. A word
/// that the edition reserves for another place passes the reservation test of <c>EditionWordPredicates.PrintsKeyword</c>: at
/// COBOL-85 POINTER is the word of STRING and UNSTRING, and no usage. A diagnostic that names what is expected therefore asks
/// for the place as well as the word.
/// </summary>
/// <param name="Rule">The grammar rule that writes the element, or <see cref="AnyRule"/> for a token that is one element wherever it is written
/// (a class of literal, a separator).</param>
/// <param name="Token">The token of that rule, or <see cref="AnyToken"/> for everything that enters the rule.</param>
/// <param name="Construct">The construct whose edition window says which editions print the place; null when no edition does
/// (the grammar parses it so that a later phase can refuse it by name).</param>
/// <param name="Under">A rule the place is written in, or <see cref="AnyRule"/> when the rule alone names the place.</param>
/// <param name="But">A token of the rule that the edition does print there, or <see cref="AnyToken"/> for none.</param>
internal readonly record struct EditionPlace(int Rule, int Token, string? Construct, int Under = EditionPlace.AnyRule, int But = EditionPlace.AnyToken)
{
    /// <summary>Every token by which the rule is entered.</summary>
    public const int AnyToken = 0;

    /// <summary>No rule is asked: as <c>Rule</c>, the token alone names the place; as <c>Under</c>, no enclosing rule is.</summary>
    public const int AnyRule = -1;

    /// <summary>The places whose words some edition reserves without printing them there. A place whose words are all words
    /// the edition lacks needs no row: the reservation test leaves them out.</summary>
    private static readonly EditionPlace[] All =
    [
        // The rule reads a word the edition reserves where a user-defined word stands, for COBOL0901 to refuse it by name.
        new(CobolParserCore.RULE_reservedGatedWord, AnyToken, null),
        // The classes of literal and the operators a later edition added: no word, so the reservation test does not ask them.
        new(AnyRule, CobolLexer.NATLIT, Constructs.NationalLiteral2002),
        new(AnyRule, CobolLexer.BOOLLIT, Constructs.BooleanLiteral2002),
        new(AnyRule, CobolLexer.FLOATLIT, Constructs.FloatingPointLiteral2002),
        new(AnyRule, CobolLexer.COMMA_FLOATLIT, Constructs.FloatingPointLiteral2002),
        new(AnyRule, CobolLexer.AMPERSAND, Constructs.ConcatOperator2002),
        new(AnyRule, CobolLexer.COLONCOLON, Constructs.InlineMethodInvocation2002),
        new(CobolParserCore.RULE_dataPointerUsage, AnyToken, Constructs.UsagePointer2002),
        new(CobolParserCore.RULE_occursClause, CobolLexer.DYNAMIC, Constructs.OccursDynamic2014),
        // CALL ... USING prints identifiers alone in 1985 (§1985:X.5.2.2); the parse takes one as an expression.
        new(CobolParserCore.RULE_callArgument, CobolLexer.OMITTED, Constructs.OmittedArguments2002),
        new(CobolParserCore.RULE_callByReference, CobolLexer.OMITTED, Constructs.OmittedArguments2002),
        new(CobolParserCore.RULE_callByValue, AnyToken, Constructs.CallByValue2002),
        new(CobolParserCore.RULE_expressionArgument, AnyToken, Constructs.CallLiteralExpressionArgument2002, CobolParserCore.RULE_callArgument, But: CobolLexer.IDENTIFIER),
        new(CobolParserCore.RULE_expressionArgument, AnyToken, Constructs.CallLiteralExpressionArgument2002, CobolParserCore.RULE_callByContent, But: CobolLexer.IDENTIFIER),
        new(CobolParserCore.RULE_comparisonExpression, CobolLexer.OMITTED, Constructs.OmittedArguments2002),
        new(CobolParserCore.RULE_partialExpression, AnyToken, Constructs.EvaluatePartialExpression2002),
        // A function-name without the word FUNCTION is the REPOSITORY paragraph's permission.
        new(CobolParserCore.RULE_reservedIntrinsicArgFn, AnyToken, Constructs.RepositoryFunction2002),
        new(CobolParserCore.RULE_functionCall, CobolLexer.RANDOM, Constructs.RepositoryFunction2002),
        new(CobolParserCore.RULE_setLastExceptionStatement, CobolLexer.LAST, Constructs.SetLastException2002),
        new(CobolParserCore.RULE_setContentStatement, CobolLexer.CONTENT, Constructs.SetNumericContent2014),
        new(CobolParserCore.RULE_setSizeStatement, CobolLexer.SIZE, Constructs.SetDynLengthSize2023),
        new(CobolParserCore.RULE_setEntryStatement, CobolLexer.ENTRY, Constructs.SetProgramPointer2002),
        // SET ... TO prints an index-name, an identifier or an integer in 1985 (§1985:VI.6.23.2).
        new(CobolParserCore.RULE_primaryExpression, CobolLexer.LPAREN, Constructs.SetArithmeticExpression2002, CobolParserCore.RULE_setToSender),
        new(CobolParserCore.RULE_primaryExpression, CobolLexer.ALL, Constructs.SetArithmeticExpression2002, CobolParserCore.RULE_setToSender),
        new(CobolParserCore.RULE_primaryExpression, CobolParserCore.ZERO_ARITH, Constructs.SetArithmeticExpression2002, CobolParserCore.RULE_setToSender),
        new(CobolParserCore.RULE_functionCall, CobolLexer.FUNCTION, Constructs.SetArithmeticExpression2002, CobolParserCore.RULE_setToSender),
        new(CobolParserCore.RULE_setConditionPhrase, CobolLexer.FALSE_, Constructs.SetConditionFalse2002),
        new(CobolParserCore.RULE_writeStatement, CobolLexer.FILE, Constructs.WriteRewriteFilePhrase2002),
        new(CobolParserCore.RULE_rewriteStatement, CobolLexer.FILE, Constructs.WriteRewriteFilePhrase2002),
        new(CobolParserCore.RULE_deleteFileStatement, CobolLexer.FILE, Constructs.DeleteFile2023),
        // CLOSE prints WITH NO REWIND and no LOCK phrase from 2023 (§2023:14.9.6.2).
        new(CobolParserCore.RULE_closeOption, CobolLexer.LOCK, Constructs.CloseWithLockRemoved2023),
        // STOP is followed by RUN alone from 2002 (§2002:14.8.38.1), and by a literal as well in 1985 (§1985:VI.6.24.2).
        new(CobolParserCore.RULE_literal, AnyToken, Constructs.StopLiteralRemoved2002, CobolParserCore.RULE_stopStatement),
        new(CobolParserCore.RULE_cobolWord, AnyToken, Constructs.StopLiteralRemoved2002, CobolParserCore.RULE_stopStatement),
        new(CobolParserCore.RULE_arithmeticMethod, CobolLexer.STANDARD, Constructs.ArithmeticStandard2002),
        new(CobolParserCore.RULE_useStatement, CobolLexer.FOR, Constructs.UseForDebuggingRemoved2002),
        new(CobolParserCore.RULE_useStatement, CobolLexer.DEBUGGING, Constructs.UseForDebuggingRemoved2002),
        // No edition's INSPECT tallies FIRST or TRAILING or replaces TRAILING; the binder refuses each by name (COBOL2269).
        new(CobolParserCore.RULE_inspectCountPhrase, CobolLexer.FIRST, null),
        new(CobolParserCore.RULE_inspectCountPhrase, CobolLexer.TRAILING, null),
        new(CobolParserCore.RULE_inspectReplacingItem, CobolLexer.TRAILING, null),
        // The nonstandard extensions (§2023:4.2.10) whose words an edition reserves: no general format prints them there.
        new(CobolParserCore.RULE_lengthOfPhrase, AnyToken, null),
        new(CobolParserCore.RULE_exitValuePhrase, AnyToken, null),
        new(CobolParserCore.RULE_acceptSource, CobolLexer.ENVIRONMENT, null),
        new(CobolParserCore.RULE_gobackStatement, CobolLexer.RETURNING, null),
        new(CobolParserCore.RULE_gobackStatement, CobolLexer.GIVING, null),
        new(CobolParserCore.RULE_exitStatement, CobolLexer.RETURNING, null),
        new(CobolParserCore.RULE_exitStatement, CobolLexer.GIVING, null),
    ];

    /// <summary>The classes of literal among them. A position that takes every other literal takes "a literal" in the terms of an edition without them.</summary>
    public static readonly IntervalSet LiteralClasses = new([CobolLexer.NATLIT, CobolLexer.BOOLLIT, CobolLexer.FLOATLIT, CobolLexer.COMMA_FLOATLIT]);

    /// <summary>The places <paramref name="edition"/> prints nothing at.</summary>
    public static EditionPlace[] LackedBy(EditionInfo edition) =>
        [.. All.Where(p => p.Construct is null || !ConstructRegistry.IsAvailable(edition, p.Construct))];
}
