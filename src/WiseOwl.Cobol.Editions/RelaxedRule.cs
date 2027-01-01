// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Editions;

/// <summary>
/// One rule of the standard that a compilation need not enforce: a row of <see cref="RelaxedRules"/>. §2023:4.2.2 asks an implementation for a
/// warning mechanism that indicates a violation of a rule, not that it refuse the program; here the warning is not
/// optional: every use of a row is reported, a rule the binder or a screen checks under the refusal's own code with <see cref="Effect"/>
/// added to its text, and a form the grammar does not read under COBOL3147.
/// <para>The standard's reading always wins. A row is asked only where the compiler has found the violation, so a program the standard accepts
/// draws no such warning and means what the standard says, whatever the options.</para>
/// </summary>
/// <param name="Class">What decides which options accept it (<see cref="EditionSeverityPolicy.For(RelaxedRule, EditionInfo)"/>).</param>
/// <param name="Id">The stable kebab-case id.</param>
/// <param name="Rule">The clause the program violates, of the 2023 text unless only an earlier edition has it.</param>
/// <param name="Refusals">The codes of the diagnostics that report the violation where it is an error.</param>
/// <param name="Accepted">The source form that is accepted.</param>
/// <param name="Effect">What the program then does, the sentence the warning ends with.</param>
/// <param name="StandardForm">What the standard writes for the same thing.</param>
public sealed record RelaxedRule(
    RelaxedRuleClass Class, string Id, string Rule, IReadOnlyList<string> Refusals, string Accepted, string Effect, string StandardForm);

/// <summary>What the use of a relaxed rule says of the program that has it.</summary>
public enum RelaxedRuleClass
{
    /// <summary>A reader of the source has one reading of it and the program does exactly that. Accepted without an option.</summary>
    Clear,

    /// <summary>A programmer can have written it by mistake, and the program then runs and gives a wrong result. Accepted under <c>--permissive</c>.</summary>
    MayHideMistake,
}

/// <summary>
/// The register of the relaxed rules, one row each. A row is reported through <see cref="EditionSeverityPolicy.Judge"/>
/// and nowhere else; <c>docs/conformance</c> §3.14 documents each, held equal to this register by <c>RelaxedRuleRegisterDriftTests</c>, which
/// also refuses a row that no compiler source names. The effect of each row is what GnuCOBOL 3.2 was observed to do.
/// </summary>
public static class RelaxedRules
{
    public static readonly RelaxedRule SeparatorSpaceAtLiteral = Clear("separator-space-at-literal", "§2023:8.3.5 SR5",
        [DiagnosticCatalog.SeparatorLiteralDelimiter.Code],
        "A literal that touches the word before or after it: `DISPLAY\"A\"N`.",
        "the literal and the word beside it are read as if a space stood between them.",
        "A space before the literal and after it.");

    public static readonly RelaxedRule SeparatorSpaceAtOperator = Clear("separator-space-at-operator", "§2023:8.7.1",
        [DiagnosticCatalog.SeparatorOperatorSpacing.Code, DiagnosticCatalog.SeparatorConditionOperatorSpacing.Code],
        "An operator with no space beside it: `COMPUTE N = A+B`, `IF A=B`. A hyphen between two words stays part of one word.",
        "the operator is read as if a space stood on each side of it.",
        "A space before the operator and after it.");

    public static readonly RelaxedRule SeparatorSpaceAfterComma = Clear("separator-space-after-comma", "§2023:8.3.5 SR2",
        [DiagnosticCatalog.SeparatorCommaWithoutSpace.Code, "COBOL5506"],
        "A comma or semicolon with no space after it: `ADD A,B TO C`, `T(1,I)`, and `ADD 1,2 TO C` in a source with no DECIMAL-POINT IS COMMA clause.",
        "the comma or semicolon separates the operands.",
        "A space after the comma or semicolon.");

    public static readonly RelaxedRule SeparatorSpaceAfterPeriod = Clear("separator-space-after-period", "§2023:8.3.5 SR3",
        [DiagnosticCatalog.SeparatorPeriodWithoutSpace.Code],
        "A period with no space after it: `DISPLAY A.DISPLAY B.`.",
        "the period ends the sentence.",
        "A space after the period.");

    public static readonly RelaxedRule KeyCategory = MayHideMistake("record-key-category", "§2023:12.4.5.12.3 SR2",
        [DiagnosticCatalog.FileKeyClauseRule.Code],
        "A RECORD KEY or ALTERNATE RECORD KEY that is a numeric or an edited item.",
        "the records are ordered by the bytes of the key as it is stored: keys of zero and above are in the order of their values, and negative keys are not. For a signed DISPLAY key without SIGN SEPARATE that needs --sign-encoding ascii; with ibm, the default, keys above zero are out of order too, and a WRITE of the next higher value can fail.",
        "A key of category alphanumeric or national; redefine a numeric item as one.");

    public static readonly RelaxedRule MoreThan31Digits = Clear("more-than-31-digits", "§2023:13.18.40.3 SR14",
        [DiagnosticCatalog.DigitCapacityOver31.Code, DiagnosticCatalog.ArithmeticCompositeTooWide.Code],
        "A numeric or numeric-edited item or a numeric literal of 32 to 38 digits, and a composite of operands of more than 31 digits, at COBOL-2002 and later.",
        "Every digit is kept, and native arithmetic with the item is exact, except that a function whose value is an approximation or a quotient (SQRT, MEAN) gives 34 significant digits at most. Under ARITHMETIC IS STANDARD-DECIMAL an operation rounds the item to 34 digits, and under ARITHMETIC IS STANDARD it truncates it to 32 and rounds a result stored without ROUNDED to 31, with the warning COBOL3150. FUNCTION NUMVAL, NUMVAL-C and NUMVAL-F keep the standard's limit of 31 digits.",
        "An item of 31 digits at most, or two items that hold the parts of the number.");

    public static readonly RelaxedRule PointerInGroup = Clear("pointer-in-group", "§2023:13.18.60.3 SR14",
        [DiagnosticCatalog.UsageDeclarationPlacement.Code],
        "An item of USAGE POINTER, PROGRAM-POINTER or FUNCTION-POINTER subordinate to a group.",
        "the group holds the pointer.",
        "The item at level 01 or 77, or a group described with a TYPE whose TYPEDEF has the STRONG phrase.");

    public static readonly RelaxedRule CallArgumentLiteral = Clear("call-argument-literal", "§2023:14.9.4.2",
        [DiagnosticCatalog.CallContentOperandFormat.Code],
        "A literal or a figurative constant in the USING phrase of a CALL that names no program-prototype, after BY CONTENT, BY REFERENCE or no phrase. An expression stays refused.",
        "the value of the literal is passed in storage of its own: a numeric literal is converted to the parameter, and any other literal is its characters. What the called program stores in it is lost.",
        "CALL ... AS NESTED, a program-prototype-name, or a data item that holds the value.");

    public static readonly RelaxedRule CallByValue = Clear("call-by-value", "§2023:14.9.4.2",
        [DiagnosticCatalog.CallContentOperandFormat.Code],
        "BY VALUE in a CALL that names no program-prototype, of an integer literal, a numeric function, or an item of class numeric, object or pointer.",
        "the value is converted to the parameter, which the called program must describe with BY VALUE.",
        "CALL ... AS NESTED or a program-prototype-name.");

    public static readonly RelaxedRule CallArgumentOmitted = Clear("call-argument-omitted", "§2023:14.9.4.2",
        [DiagnosticCatalog.CallContentOperandFormat.Code],
        "OMITTED as an argument of a CALL that names no program-prototype.",
        "nothing is passed for the parameter, and the called program finds the condition `IS OMITTED` true of it.",
        "CALL ... AS NESTED or a program-prototype-name.");

    public static readonly RelaxedRule CallArgumentFunction = Clear("call-argument-function", "§2023:14.9.4.3 SR3",
        [DiagnosticCatalog.CallOperandSection.Code],
        "A function-identifier, or the vendor form `LENGTH OF`, as an argument of a CALL that names no program-prototype.",
        "the value of the function is passed in storage of its own, a number converted to the parameter, and what the called program stores in it is lost.",
        "A data item that holds the value, CALL ... AS NESTED, or a program-prototype-name.");

    public static readonly RelaxedRule ProgramNameReused = Clear("program-name-reused", "§2023:8.3.2.2",
        [DiagnosticCatalog.UserWordTypeConflict.Code],
        "The program-name used as a data-name, paragraph-name, section-name or file-name of the same program.",
        "the word names the program in PROGRAM-ID and END PROGRAM and the other thing everywhere else.",
        "Two different words.");

    public static readonly RelaxedRule ExitNotAlone = MayHideMistake("exit-not-alone", "§2023:14.9.14.3 SR1",
        [DiagnosticCatalog.ExitNotAlone.Code],
        "An EXIT statement among other statements, or in a paragraph that has other sentences.",
        "EXIT does nothing and control goes on with the next statement; it does not leave the paragraph.",
        "CONTINUE for a statement that does nothing, EXIT PARAGRAPH to leave the paragraph.");

    public static readonly RelaxedRule StatementAfterTransfer = MayHideMistake("statement-after-transfer", "§2023:14.9.17.3 SR2",
        [DiagnosticCatalog.GoToNotLast.Code, DiagnosticCatalog.StopNotLast.Code],
        "A statement after GO TO or STOP RUN in the same sequence of statements.",
        "the statements after it are never executed.",
        "GO TO or STOP RUN as the last statement of the sequence.");

    public static readonly RelaxedRule OccursAtRecordLevel = Clear("occurs-at-record-level", "§2023:13.18.38.3 SR1",
        [DiagnosticCatalog.DataClausePlacement.Code],
        "An OCCURS clause in a data description entry of level 01 or 77. It stays refused in the FILE SECTION, beside EXTERNAL, BASED or TYPEDEF, and for an item that the procedure division header names.",
        "the entry describes a table, as an entry of level 02 does.",
        "A group of level 01 that holds the table at level 02.");

    public static readonly RelaxedRule AnyLengthArgument = Clear("any-length-argument", "§2023:14.9.4.3 SR11",
        [DiagnosticCatalog.AnyLengthCallArgument.Code],
        "An item described with ANY LENGTH as an argument of a CALL that names no program-prototype.",
        "the item is passed with the length it has.",
        "CALL with a program-prototype-name, or an item of a fixed length.");

    public static readonly RelaxedRule IndexNameAsOperand = Clear("index-name-as-operand", "§2023:13.18.38.3 SR7",
        [DiagnosticCatalog.IndexNameContext.Code],
        "An index-name as an operand of DISPLAY or the sending operand of MOVE.",
        "the operand is the occurrence number the index holds, a signed integer of nine digits.",
        "SET an integer item TO the index-name, and that item as the operand.");

    public static readonly RelaxedRule ConfigurationOrder = Clear("configuration-order", "§2023:5.2.1",
        [DiagnosticCatalog.FormatElementOutOfOrder.Code],
        "The paragraphs of the configuration section, or the clauses of the SPECIAL-NAMES paragraph, in another order than the format prints.",
        "each paragraph and clause means what it means in its place.",
        "SOURCE-COMPUTER, OBJECT-COMPUTER, SPECIAL-NAMES, REPOSITORY; the clauses in the order of the format.");

    public static readonly RelaxedRule RecordLargerThanRecordClause = MayHideMistake("record-larger-than-record-clause", "§2023:13.18.43.3 SR3",
        [DiagnosticCatalog.RecordClauseDescriptionSize.Code],
        "A record description larger than the integer of RECORD CONTAINS.",
        "the records of the file have the size of the largest record description.",
        "The size of the largest record description in the clause, or no clause.");

    public static readonly RelaxedRule ValueLongerThanItem = MayHideMistake("value-longer-than-item", "§2023:13.18.63.3 SR4",
        [DiagnosticCatalog.ValueLiteralOversize.Code],
        "An alphanumeric VALUE literal of more characters than the item has. A numeric literal out of the item's range stays refused.",
        "the characters beyond the size of the item are left out.",
        "A literal that fits the item.");

    public static readonly RelaxedRule ConditionalAsImperative = MayHideMistake("conditional-as-imperative", "§2023:14.5.1",
        [DiagnosticCatalog.ConditionalStatementAsImperative.Code],
        "A statement with a conditional phrase and no scope terminator where an imperative statement is required: an IF without END-IF in an inline PERFORM.",
        "the statement ends where the phrase or the statement that holds it ends.",
        "The scope terminator of the statement: END-IF, END-READ and so on.");

    public static readonly RelaxedRule ParagraphOutsideSection = Clear("paragraph-outside-section", "§2023:14.4.1",
        [DiagnosticCatalog.ProcedureDivisionFormatMixed.Code],
        "Sentences and paragraphs before the first section header of a procedure division that has sections.",
        "they are executed in the order written, before the sections, and PERFORM and GO TO reach the paragraphs.",
        "A section header before the first sentence or paragraph.");

    public static readonly RelaxedRule FileStatusCategory = Clear("file-status-category", "§2023:12.4.5.8.3 SR2",
        [DiagnosticCatalog.FileStatusItemRule.Code],
        "A FILE STATUS item that is a two-digit integer of USAGE DISPLAY: `PIC 99`. An item with an OCCURS or a BASED clause stays refused.",
        "the two digits of the I-O status are stored in it.",
        "A two-character item of category alphanumeric: `PIC XX`.");

    public static readonly RelaxedRule NextSentenceWithEndIf = MayHideMistake("next-sentence-with-end-if", "§2023:14.9.19.2",
        [DiagnosticCatalog.NextSentenceWithEndIf.Code],
        "NEXT SENTENCE in an IF statement that ends with END-IF.",
        "control goes past the next period, not to the statement after END-IF, and leaves every loop it stands in.",
        "CONTINUE to go on after END-IF, or a period in place of END-IF.");

    public static readonly RelaxedRule LineSequentialRecordContains = Clear("line-sequential-record-contains", "§2023:13.4.5.3 SR4",
        [DiagnosticCatalog.LineSequentialBlockOrRecordContains.Code],
        "BLOCK CONTAINS or RECORD CONTAINS in the file description entry of a line sequential file.",
        "the clause has no effect; the record descriptions give the size of a line.",
        "The entry without the clause.");

    public static readonly RelaxedRule AnyLengthInOutermostProgram = Clear("any-length-in-outermost-program", "§2023:13.18.2.3 SR2",
        [DiagnosticCatalog.AnyLengthPlacement.Code],
        "ANY LENGTH for a formal parameter of an outermost program.",
        "the item has the length of the argument the caller passes.",
        "A function or a contained program, or a parameter of a fixed length.");

    public static readonly RelaxedRule LabelRecordAre = Clear("label-record-are", "§1985:VII.3.6.2",
        ["COBOL5506"],
        "LABEL RECORD ARE or LABEL RECORDS IS in a file description entry, and the same for DATA RECORD.",
        "the clause has no effect, as LABEL RECORDS ARE has none.",
        "LABEL RECORD IS or LABEL RECORDS ARE at COBOL-85; neither clause at a later edition.");

    public static readonly RelaxedRule ProgramNameLiteral = Clear("program-name-literal", "§2023:11.10.2",
        ["COBOL5506"],
        "A literal as the program-name in PROGRAM-ID and END PROGRAM: `PROGRAM-ID. \"MY-PROG\".`. At COBOL-85 its characters shall be those of a word.",
        "the characters of the literal are the name of the program, and CALL finds the program by them.",
        "A word as the program-name, with AS \"literal\" when the external name differs.");

    public static readonly RelaxedRule ProgramNameReservedWord = Clear("program-name-reserved-word", "§2023:8.3.2.1",
        ["COBOL0901", "COBOL5506"],
        "A reserved word as the program-name: `PROGRAM-ID. TEST.`.",
        "the word is the name of the program here, and its meaning elsewhere is what it was.",
        "A user-defined word.");

    public static readonly RelaxedRule AlternateKeyWithoutRecord = Clear("alternate-key-without-record", "§2023:12.4.5.6.2",
        ["COBOL5506"],
        "ALTERNATE KEY without the word RECORD.",
        "it is the ALTERNATE RECORD KEY clause.",
        "ALTERNATE RECORD KEY.");

    public static readonly RelaxedRule RedundantPeriod = Clear("redundant-period", "§2023:14.5.1",
        ["COBOL9641", DiagnosticCatalog.ParagraphInteriorPeriod.Code],
        "A period that ends no statement or entry: a second period, or a period alone.",
        "the period is ignored.",
        "One period after the sentence or entry.");

    public static readonly RelaxedRule EmptyPerform = MayHideMistake("empty-perform", "§2023:14.9.28.2",
        ["COBOL2072"],
        "An inline PERFORM with no statement before END-PERFORM.",
        "the loop runs with no statement in it: the operands of VARYING change and the condition is tested.",
        "CONTINUE between PERFORM and END-PERFORM.");

    public static readonly RelaxedRule DependingWithoutTo = Clear("occurs-depending-without-to", "§2023:13.18.38.2",
        [DiagnosticCatalog.OccursFormatNotPrinted.Code],
        "DEPENDING ON without integer-1 TO: `OCCURS 5 DEPENDING ON N`.",
        "the table has as many elements as the item says, up to the number written.",
        "`OCCURS 1 TO 5 TIMES DEPENDING ON N`.");

    public static readonly RelaxedRule SignedRecordDepending = Clear("record-depending-on-signed-item", "§2023:13.18.43.3 SR6",
        [DiagnosticCatalog.RecordDependingOperand.Code],
        "A signed integer item in the DEPENDING ON phrase of the RECORD clause: `PIC S9(4) COMP`.",
        "the item holds the length of the record, as an unsigned one does.",
        "An unsigned integer item, such as `PIC 9(4) COMP`.");

    public static readonly RelaxedRule SequentialFormatOfSortFile = Clear("sort-file-organization", "§2023:12.4.5.2 SR11",
        [DiagnosticCatalog.FileControlFormatOnSortMerge.Code],
        "ORGANIZATION IS LINE SEQUENTIAL or RECORD DELIMITER in the file control entry of a sort or merge file.",
        "the clause has no effect.",
        "A file control entry with SELECT and ASSIGN only.");

    public static readonly RelaxedRule CommentWithoutSpace = Clear("comment-without-space", "§2023:6.2.3.2 SR2",
        [DiagnosticCatalog.FloatingCommentNotSeparated.Code],
        "A comment that touches the text before it: `PIC 9.*> count`.",
        "the comment begins at `*>`.",
        "A space before `*>`.");

    public static readonly RelaxedRule ParagraphBeforeProgramId = Clear("paragraph-before-program-id", "§1985:VI.3.2",
        ["COBOL5506"],
        "AUTHOR, INSTALLATION, DATE-WRITTEN, DATE-COMPILED or SECURITY before the PROGRAM-ID paragraph.",
        "the paragraph is a comment.",
        "The PROGRAM-ID paragraph first; from COBOL 2002 a comment line for the others.");

    public static readonly RelaxedRule StringIntoPart = Clear("string-into-part-of-item", "§2023:14.9.43.3 SR4",
        [DiagnosticCatalog.StringUnstringOperandRule.Code],
        "STRING INTO a reference-modified item: `STRING A DELIMITED BY SIZE INTO B(3:4)`.",
        "the characters go into that part of the item alone, and the statement overflows when the part is full.",
        "STRING INTO an item of that size, and MOVE of it to the part.");

    public static readonly RelaxedRule StringSendsFraction = MayHideMistake("string-sends-fraction", "§2023:14.9.43.3 SR8",
        [DiagnosticCatalog.StringUnstringOperandRule.Code],
        "A numeric item with a fraction as a sending operand of STRING: `PIC 9(3)V99`.",
        "its digits are sent and no decimal point: 12.34 in `PIC 9(3)V99` is sent as 01234. The last character of a negative value is its digit with the sign, as the item stores it.",
        "A MOVE to a numeric-edited item, which has the decimal point, and STRING of that item.");

    public static readonly RelaxedRule UnstringEditedItem = Clear("unstring-edited-item", "§2023:14.9.48.3 SR2",
        [DiagnosticCatalog.StringUnstringOperandRule.Code],
        "A numeric-edited item as the sending operand of UNSTRING.",
        "the characters of the item are examined, its editing characters included.",
        "A MOVE of the item to an alphanumeric item, and UNSTRING of that item.");

    public static readonly RelaxedRule CommentEntryHeaderWithoutPeriod = Clear("comment-entry-header-without-period", "§1985:IV.2.1.6",
        [DiagnosticCatalog.CommentEntryHeaderWithoutPeriod.Code],
        "AUTHOR, INSTALLATION, DATE-WRITTEN, DATE-COMPILED or SECURITY with no period after the word.",
        "the rest of the line is the comment-entry.",
        "A period after the word at COBOL-85; a comment line at a later edition.");

    /// <summary>Every row, in the order the documentation lists them.</summary>
    public static IReadOnlyList<RelaxedRule> All { get; } =
    [
        SeparatorSpaceAtLiteral, SeparatorSpaceAtOperator, SeparatorSpaceAfterComma, SeparatorSpaceAfterPeriod, RedundantPeriod,
        LabelRecordAre, ProgramNameLiteral, ProgramNameReservedWord, AlternateKeyWithoutRecord, CommentWithoutSpace,
        ParagraphBeforeProgramId, CommentEntryHeaderWithoutPeriod, SequentialFormatOfSortFile, SignedRecordDepending, DependingWithoutTo,
        KeyCategory, FileStatusCategory,
        LineSequentialRecordContains, OccursAtRecordLevel, AnyLengthInOutermostProgram, AnyLengthArgument, ProgramNameReused,
        CallArgumentLiteral, CallByValue, CallArgumentOmitted, CallArgumentFunction,
        IndexNameAsOperand, ConfigurationOrder, RecordLargerThanRecordClause, ValueLongerThanItem, StringIntoPart, StringSendsFraction, UnstringEditedItem,
        MoreThan31Digits, PointerInGroup, ExitNotAlone, StatementAfterTransfer, ConditionalAsImperative, NextSentenceWithEndIf, EmptyPerform, ParagraphOutsideSection,
    ];

    private static RelaxedRule Clear(string id, string rule, string[] refusals, string accepted, string effect, string standardForm) =>
        new(RelaxedRuleClass.Clear, id, rule, refusals, accepted, effect, standardForm);

    private static RelaxedRule MayHideMistake(string id, string rule, string[] refusals, string accepted, string effect, string standardForm) =>
        new(RelaxedRuleClass.MayHideMistake, id, rule, refusals, accepted, effect, standardForm);
}
