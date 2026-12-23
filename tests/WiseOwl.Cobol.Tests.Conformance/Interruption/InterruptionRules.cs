// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Tests.Conformance.Interruption;

/// <summary>One rule that the interpreter or a form's step list applies, as each edition's own text states it: a citation and the words quoted from it. An edition whose text has no
/// such rule carries null, and a cell of that edition that needs it fails (<see cref="At"/>). The citation audit resolves every citation in this file and refuses a quotation that stands under another rule; <c>StatementInterruptionTableTests</c> refuses one that the edition does not have.</summary>
/// <param name="In2002">The rule in COBOL-2002.</param>
/// <param name="In2014">The rule in COBOL-2014.</param>
/// <param name="In2023">The rule in COBOL-2023.</param>
internal sealed record Rule(string? In2002, string? In2014, string? In2023)
{
    /// <summary>The rule's text at <paramref name="edition"/>.</summary>
    public string At(int edition) =>
        (edition switch { 2002 => In2002, 2014 => In2014, 2023 => In2023, _ => null })
        ?? throw new InvalidOperationException($"a trace applies a rule that COBOL-{edition} does not have: {In2023 ?? In2014 ?? In2002}");
}

/// <summary>The rules the expected traces of the interruption matrix are computed from (<c>docs/rearchitecture/DESIGN-statement-interruption.md</c>, section 2).</summary>
internal static class Rules
{
    // ---- the order of evaluation ----

    /// <summary>The default order: every identifier, left to right, before the statement does anything.</summary>
    public static readonly Rule LeftToRight = new(
        """§2002:14.5.4 "the identifiers within a statement are evaluated in left to right order as the first operation of the execution of that statement" """,
        """§2014:14.6.4 "the identifiers within a statement are evaluated in left to right order as the first operation of the execution of that statement" """,
        """§2023:14.6.4 "the identifiers within a statement are evaluated in left to right order as the first operation of the execution of that statement" """);

    /// <summary>The sender of a MOVE is evaluated once, before the first move.</summary>
    public static readonly Rule MoveSender = new(
        """§2002:14.8.24.3 GR1 "the reference modifier, subscript, or function-identifier is evaluated only once, immediately before data is moved to the first of the receiving operands" """,
        """§2014:14.9.24.3 GR1 "the reference modifier, subscript, or function-identifier is evaluated only once, immediately before data is moved to the first of the receiving operands" """,
        """§2023:14.9.25.4 GR1 "the reference modifier, subscript, or function-identifier is evaluated only once, immediately before data is moved to the first of the receiving operands" """);

    /// <summary>Each receiver of a MOVE is identified when its move is made.</summary>
    public static readonly Rule MoveReceiver = new(
        """§2002:14.8.24.3 GR1 "Item identification for identifier-2 is performed immediately before the data is moved to the respective data item" """,
        """§2014:14.9.24.3 GR1 "Item identification for identifier-2 is performed immediately before the data is moved to the respective data item" """,
        """§2023:14.9.25.4 GR1 "Item identification for identifier-2 is performed immediately before the data is moved to the respective data item" """);

    /// <summary>The operands of the initial evaluation of an arithmetic statement are identified first.</summary>
    public static readonly Rule InitialEvaluation = new(
        """§2002:14.6.6 GR4a "All item identification for the data items involved in the initial evaluation is done at the start of the execution of the statement" """,
        """§2014:14.7.6 GR4a "All item identification for the data items involved in the initial evaluation is done at the start of the execution of the statement" """,
        """§2023:14.7.7 GR4a "All item identification for the data items involved in the initial evaluation is done at the start of the execution of the statement" """);

    /// <summary>Each receiver of an arithmetic statement is identified when it is accessed.</summary>
    public static readonly Rule ArithmeticReceiver = new(
        """§2002:14.6.6 GR4b "Item identification for the receiving data items is done as each data item is accessed unless it was already done in step a" """,
        """§2014:14.7.6 GR4b "Item identification for the receiving data items is done as each data item is accessed unless it was already done in step a" """,
        """§2023:14.7.7 GR4b "Item identification for the receiving data items is done as each data item is accessed unless it was already done in step a" """);

    /// <summary>A size error in the initial evaluation: no receiver is accessed.</summary>
    public static readonly Rule SizeErrorInInitialEvaluation = new(
        """§2002:14.6.6 GR4a "If the size error condition is raised during the initial evaluation, none of the resultant data items are changed" """,
        """§2014:14.7.6 GR4a "If the size error condition is raised during the initial evaluation, none of the resultant data items are changed" """,
        """§2023:14.7.7 GR4a "If the size error condition is raised during the initial evaluation, none of the resultant data items are changed" """);

    /// <summary>A size error in one store leaves that receiver alone.</summary>
    public static readonly Rule SizeErrorInStore = new(
        """§2002:14.6.6 GR4b "only that data item remains unchanged and processing proceeds to the next resulting data item to the right" """,
        """§2014:14.7.6 GR4b "only that data item remains unchanged and processing proceeds to the next resulting data item to the right" """,
        """§2023:14.7.7 GR4b "only that data item remains unchanged and processing proceeds to the next resulting data item to the right" """);

    /// <summary>INSPECT identifies every identifier once, first.</summary>
    public static readonly Rule InspectIdentifiers = new(
        """§2002:14.8.21.3 GR5 "Item identification for any identifier is done only once as the first operation in the execution of the INSPECT statement" """,
        """§2014:14.9.21.3 GR6 "Item identification for any identifier is done only once as the first operation in the execution of the INSPECT statement" """,
        """§2023:14.9.22.4 GR6 "Item identification for any identifier is done only once as the first operation in the execution of the INSPECT statement" """);

    /// <summary>Each receiver of SET is identified just before it is changed.</summary>
    public static readonly Rule SetReceiver = new(
        """§2002:14.8.35.3 GR2 "item identification of the data item referenced by identifier-1 is done immediately before the value of that data item is changed" """,
        """§2014:14.9.35.3 GR2 "item identification of the data item referenced by identifier-1 is done immediately before the value of that data item is changed" """,
        """§2023:14.9.39.4 GR2 "item identification of the data item referenced by identifier-1 is done immediately before the value of that data item is changed" """);

    /// <summary>SET of several condition-names is several SET statements.</summary>
    public static readonly Rule SetConditionSeries = new(
        """§2002:14.8.35.3 GR7 "the results are the same as if a separate SET statement had been written for each condition-name-1 in the same order" """,
        """§2014:14.9.35.3 GR8 "the results are the same as if a separate SET statement had been written for each condition-name-1 in the same order" """,
        """§2023:14.9.39.4 GR8 "the results are the same as if a separate SET statement had been written for each condition-name-1 in the same order" """);

    /// <summary>INITIALIZE of several items is several INITIALIZE statements.</summary>
    public static readonly Rule InitializeSeries = new(
        """§2002:14.8.19.3 GR3 "the same as if a separate INITIALIZE statement had been written for each identifier-1 in the same order" """,
        """§2014:14.9.19.3 GR3 "the same as if a separate INITIALIZE statement had been written for each identifier-1 in the same order" """,
        """§2023:14.9.20.4 GR3 "the same as if a separate INITIALIZE statement had been written for each identifier-1 in the same order" """);

    /// <summary>RESUME AT NEXT STATEMENT inside such a series.</summary>
    public static readonly Rule InitializeResume = new(
        """§2002:14.8.19.3 GR3 "processing resumes at the next implicit INITIALIZE statement, if any" """,
        """§2014:14.9.19.3 GR3 "processing resumes at the next implicit INITIALIZE statement, if any" """,
        """§2023:14.9.20.4 GR3 "processing resumes at the next implicit INITIALIZE statement, if any" """);

    /// <summary>FREE of several pointers is several FREE statements.</summary>
    public static readonly Rule FreeSeries = new(
        """§2002:14.8.14.3 GR2 "the same as if a separate FREE statement had been written for each data-name-1 in the same order" """,
        """§2014:14.9.14.3 GR2 "the same as if a separate FREE statement had been written for each data-name-1 in the same order" """,
        """§2023:14.9.15.4 GR2 "the same as if a separate FREE statement had been written for each data-name-1 in the same order" """);

    /// <summary>An exception condition inside such a series.</summary>
    public static readonly Rule FreeResume = new(
        """§2002:14.8.14.3 GR2 "processing resumes at the next implicit FREE statement, if any" """,
        """§2014:14.9.14.3 GR2 "processing resumes at the next implicit FREE statement, if any" """,
        """§2023:14.9.15.4 GR2 "processing resumes at the next implicit FREE statement, if any" """);

    /// <summary>RESUME AT NEXT STATEMENT inside such a series.</summary>
    public static readonly Rule OpenResume = new(
        """§2002:14.8.26.3 GR19 "processing resumes at the next implicit OPEN statement, if any" """,
        """§2014:14.9.26.3 GR19 "processing resumes at the next implicit OPEN statement, if any" """,
        """§2023:14.9.27.4 GR20 "processing resumes at the next implicit OPEN statement, if any" """);

    /// <summary>RESUME AT NEXT STATEMENT inside such a series.</summary>
    public static readonly Rule CloseResume = new(
        """§2002:14.8.6.3 GR10 "processing resumes at the next implicit CLOSE statement, if any" """,
        """§2014:14.9.6.3 GR10 "processing resumes at the next implicit CLOSE statement, if any" """,
        """§2023:14.9.6.4 GR10 "processing resumes at the next implicit CLOSE statement, if any" """);

    /// <summary>The conditions of an IF, left to right, until the truth value is known.</summary>
    public static readonly Rule ConnectedConditions = new(
        """§2002:8.8.4.3 GR1 "are evaluated in order from left to right, and evaluation of that hierarchical level terminates as soon as a truth value for it is determined" """,
        """§2014:8.8.4.3 GR1 "are evaluated in order from left to right, and evaluation of that hierarchical level terminates as soon as a truth value for it is determined" """,
        """§2023:8.8.4.13 GR1 "are evaluated in order from left to right, and evaluation of that hierarchical level terminates as soon as a truth value for it is determined" """);

    /// <summary>The selection subjects of an EVALUATE are evaluated first.</summary>
    public static readonly Rule EvaluateSubjects = new(
        """§2002:14.8.12.3 GR3 "At the beginning of the execution of the EVALUATE statement, each selection subject is evaluated" """,
        """§2014:14.9.12.3 GR3 "At the beginning of the execution of the EVALUATE statement, each selection subject is evaluated" """,
        """§2023:14.9.13.4 GR3 "At the beginning of the execution of the EVALUATE statement, each selection subject is evaluated" """);

    /// <summary>The WHEN phrases of an EVALUATE are processed one by one.</summary>
    public static readonly Rule EvaluateObjects = new(
        """§2002:14.8.12.3 GR4 "proceeds by processing each WHEN phrase from left to right" """,
        """§2014:14.9.12.3 GR4 "proceeds by processing each WHEN phrase from left to right" """,
        """§2023:14.9.13.4 GR4 "proceeds by processing each WHEN phrase from left to right" """);

    /// <summary>The count of a PERFORM TIMES is taken once, at the start.</summary>
    public static readonly Rule PerformTimes = new(
        """§2002:14.8.27.3 GR7 "the value of the data item referenced by identifier-1 at the start of the execution of the PERFORM statement" """,
        """§2014:14.9.27.3 GR7 "the value of the data item referenced by identifier-1 at the start of the execution of the PERFORM statement" """,
        """§2023:14.9.28.4 GR9 "the value of the data item referenced by identifier-1 at the start of the execution of the PERFORM statement" """);

    /// <summary>A FROM or BY operand is identified at each use.</summary>
    public static readonly Rule PerformAugment = new(
        """§2002:14.8.27.3 GR9 "is used in a setting or augmenting operation" """,
        """§2014:14.9.27.3 GR9 "is used in a setting or augmenting operation" """,
        """§2023:14.9.28.4 GR12 "is used in a setting or augmenting operation" """);

    /// <summary>The operands of the UNTIL condition are identified at each test.</summary>
    public static readonly Rule PerformCondition = new(
        """§2002:14.8.27.3 GR9 "is done each time the condition is tested" """,
        """§2014:14.9.27.3 GR9 "is done each time the condition is tested" """,
        """§2023:14.9.28.4 GR12 "is done each time the condition is tested" """);

    /// <summary>The operands of a WHEN phrase of SEARCH are evaluated at each test.</summary>
    public static readonly Rule SearchCondition = new(
        """§2002:14.8.34.3 GR1 "Any subscripting specified in a WHEN phrase is evaluated each time the conditions in that WHEN phrase are evaluated" """,
        """§2014:14.9.34.3 GR1 "Any subscripting specified in a WHEN phrase is evaluated each time the conditions in that WHEN phrase are evaluated" """,
        """§2023:14.9.37.4 GR1 "Any subscripting specified in a WHEN phrase is evaluated each time the conditions in that WHEN phrase are evaluated" """);

    /// <summary>The arguments of a CALL are evaluated first; a condition there means that no program is called.</summary>
    public static readonly Rule CallArguments = new(
        """§2002:14.8.4.3 GR3a "at the beginning of the execution of the CALL statement. If an exception condition exists, no program is called" """,
        """§2014:14.9.4.3 GR3a "at the beginning of the execution of the CALL statement. If an exception condition exists, no program is called" """,
        """§2023:14.9.4.4 GR3a "at the beginning of the execution of the CALL statement. If an exception condition exists, no program is called" """);

    /// <summary>The arguments of an INVOKE are evaluated first; a condition there means that no method is invoked.</summary>
    public static readonly Rule InvokeArguments = new(
        """§2002:14.8.22.3 GR7a "at the beginning of the execution of the INVOKE statement. If an exception condition exists, no method is invoked" """,
        """§2014:14.9.22.3 GR7a "at the beginning of the execution of the INVOKE statement. If an exception condition exists, no method is invoked" """,
        """§2023:14.9.23.4 GR7a "at the beginning of the execution of the INVOKE statement. If an exception condition exists, no method is invoked" """);

    /// <summary>The arguments of a function are evaluated first; a condition there means that no function is activated.</summary>
    public static readonly Rule FunctionArguments = new(
        """§2002:8.4.2.2.3 GR5a "is evaluated at the beginning of the evaluation of the function-identifier. If an exception condition exists, no function is activated" """,
        """§2014:8.4.2.2.3 GR6a "is evaluated at the beginning of the evaluation of the function-identifier. If an exception condition exists, no function is activated" """,
        """§2023:8.4.3.2.4 GR6a "is evaluated at the beginning of the evaluation of the function-identifier. If an exception condition exists, no function is activated" """);

    /// <summary>A function-identifier references the value the function returned, so one that is not activated references none (determination D-FUNCTION-NOT-ACTIVATED: the statement
    /// ends).</summary>
    public static readonly Rule FunctionValue = new(
        """§2002:8.4.2.2.3 GR1 "whose value is determined when the function is referenced at runtime" """,
        """§2014:8.4.2.2.3 GR1 "whose value is determined when the function is referenced at runtime" """,
        """§2023:8.4.3.2.4 GR1 "whose value is determined when the function is referenced at runtime" """);

    /// <summary>The INTO item of a READ is identified after the record is read.</summary>
    public static readonly Rule IntoItem = new(
        """§2002:14.8.29.3 GR4 "is done after the record has been read and immediately before it is moved to the data item" """,
        """§2014:14.9.29.3 GR4b "is done after the record has been read and immediately before it is moved to the data item" """,
        """§2023:14.9.30.4 GR4b "is done after the record has been read and immediately before it is moved to the data item" """);

    /// <summary>The INTO item of a RETURN is identified after the record is returned.</summary>
    public static readonly Rule ReturnIntoItem = new(
        """§2002:14.8.32.3 GR5b "is done after the record has been read and immediately before it is moved to the data item" """,
        """§2014:14.9.32.3 GR5b "is done after the record has been read and immediately before it is moved to the data item" """,
        """§2023:14.9.34.4 GR5b "is done after the record has been read and immediately before it is moved to the data item" """);

    /// <summary>WRITE FROM is a MOVE and a WRITE.</summary>
    public static readonly Rule WriteFrom = new(
        """§2002:14.8.47.3 GR3 "is equivalent to the execution of the following statements in the order specified" """,
        """§2014:14.9.47.3 GR3 "is equivalent to the execution of the following statements in the order specified" """,
        """§2023:14.9.51.4 GR5 "is equivalent to the execution of the following statements in the order specified" """);

    /// <summary>REWRITE FROM is a MOVE and a REWRITE.</summary>
    public static readonly Rule RewriteFrom = new(
        """§2002:14.8.33.3 GR6 "is equivalent to the execution of the following statements in the order specified" """,
        """§2014:14.9.33.3 GR6 "is equivalent to the execution of the following statements in the order specified" """,
        """§2023:14.9.35.4 GR7 "is equivalent to the execution of the following statements in the order specified" """);

    /// <summary>RELEASE FROM is a MOVE and a RELEASE.</summary>
    public static readonly Rule ReleaseFrom = new(
        """§2002:14.8.30.3 GR4 "is equivalent to the execution of the following statements in the order specified" """,
        """§2014:14.9.30.3 GR4 "is equivalent to the execution of the following statements in the order specified" """,
        """§2023:14.9.32.4 GR4 "is equivalent to the execution of the following statements in the order specified" """);

    /// <summary>The conditions of PRESENT WHEN clauses are evaluated before the group is presented.</summary>
    public static readonly Rule PresentWhen = new(
        """§2002:13.16.39.3 GR2 "condition-1 of each PRESENT WHEN clause is evaluated before the processing of any LINE clauses for the report group" """,
        """§2014:13.18.41.3 GR2 "condition-1 of each PRESENT WHEN clause is evaluated before the processing of any LINE clauses for the report group" """,
        """§2023:13.18.41.4 GR2 "condition-1 of each PRESENT WHEN clause is evaluated before the processing of any LINE clauses for the report group" """);

    /// <summary>The addends of a SUM clause are added as if each were summed alone.</summary>
    public static readonly Rule SumAddends = new(
        """§2002:13.16.52.3 GR9 "the result is the same as when all the addends were summed separately" """,
        """§2014:13.18.54.3 GR9 "the result is the same as when all the addends were summed separately" """,
        """§2023:13.18.54.4 GR9 "the result is the same as when all the addends were summed separately" """);

    /// <summary>A nonfatal condition in a GENERATE: the statement goes on with the next report item.</summary>
    public static readonly Rule GenerateItems = new(
        """§2002:14.8.15.3 GR8 "execution resumes at the next report item, line, or report group, whichever follows in logical order" """,
        """§2014:14.9.15.3 GR8 "execution resumes at the next report item, line, or report group, whichever follows in logical order" """,
        """§2023:14.9.16.4 GR8 "execution resumes at the next report item, line, or report group, whichever follows in logical order" """);

    /// <summary>A nonfatal condition in a TERMINATE: the statement goes on with the next report item.</summary>
    public static readonly Rule TerminateItems = new(
        """§2002:14.8.42.3 GR5 "execution resumes at the next report item, line, or report group, whichever follows in logical order" """,
        """§2014:14.9.42.3 GR5 "execution resumes at the next report item, line, or report group, whichever follows in logical order" """,
        """§2023:14.9.46.4 GR5 "execution resumes at the next report item, line, or report group, whichever follows in logical order" """);

    // ---- a condition and its handler ----

    /// <summary>The condition of a subscript past the table.</summary>
    public static readonly Rule Subscript = new(
        """§2002:8.4.1.2.3 GR1b "the EC-BOUND-SUBSCRIPT exception condition is set to exist" """,
        """§2014:8.4.1.2.3 GR1b "the EC-BOUND-SUBSCRIPT exception condition is set to exist" """,
        """§2023:8.4.2.3.4 GR2 "the EC-BOUND-SUBSCRIPT exception condition is set to exist" """);

    /// <summary>The condition of a content read as storage: "€" has no byte in the storage image of USAGE DISPLAY (determination DOC-A.1-31).</summary>
    public static readonly Rule DataConversion = new(
        """§2002:14.5.12.1.5 "Conversion failed because of incomplete character correspondence" """,
        """§2014:14.6.12.1.5 "Conversion failed because of incomplete character correspondence" """,
        """§2023:14.6.13.1.6 "Conversion failed because of incomplete character correspondence" """);

    /// <summary>A nonfatal condition whose checking is not enabled.</summary>
    public static readonly Rule NotChecked = new(
        """§2002:14.5.12.1.3 "the exception condition is ignored and processing is as if the exception condition was not set to exist" """,
        """§2014:14.6.12.1.3 "the exception condition is ignored and processing is as if the exception condition was not set to exist" """,
        """§2023:14.6.13.1.4 "If checking is not enabled, execution continues as if the exception did not occur" """);

    /// <summary>A nonfatal condition no phrase and no procedure takes.</summary>
    public static readonly Rule NoHandler = new(
        """§2002:14.5.12.1.3 GR3 "Execution of the statement continues as specified in the rules for that statement" """,
        """§2014:14.6.12.1.3 GR3 "Execution of the statement continues as specified in the rules for that statement" """,
        """§2023:14.6.13.1.4 GR4 "Execution of the statement continues as specified in the rules for that statement" """);

    /// <summary>A USE procedure for a nonfatal condition completes normally: 2002 and 2014 finish the statement, 2023 leaves it.</summary>
    public static readonly Rule UseCompletes = new(
        """§2002:14.5.12.1.3 GR2 "If execution of the declarative completes normally, execution continues as specified in the statement for normal execution" """,
        """§2014:14.6.12.1.3 GR2 "If execution of the declarative completes normally, execution continues as specified in the statement for normal execution" """,
        """§2023:14.9.49.4 GR13a "If the exception condition is not fatal, control is returned to an implicit CONTINUE statement following the statement whose execution caused the exception" """);

    /// <summary>The same for an EC-I-O condition: the statement is left at every edition.</summary>
    public static readonly Rule UseCompletesInputOutput = new(
        """§2002:14.8.45.3 GR12 "returns control to the next executable statement following the input-output statement whose execution caused the exception" """,
        """§2014:14.9.45.3 GR12 "returns control to the next executable statement following the input-output statement whose execution caused the exception" """,
        """§2023:14.9.49.4 GR12b "control is returned to an implicit CONTINUE statement following the input-output statement whose execution caused the exception" """);

    /// <summary>The NOT phrase of an interrupted statement whose condition a handler took.</summary>
    public static readonly Rule NotPhraseSkipped = new(
        """§2002:14.5.12.1.3 GR2 "If a conditional phrase with a NOT phrase is specified in the interrupted statement, imperative-statement in that phrase is not executed" """,
        """§2014:14.6.12.1.3 GR2 "If a conditional phrase with a NOT phrase is specified in the interrupted statement, imperative-statement in that phrase is not executed" """,
        """§2023:14.6.13.1.4 GR3 "If a conditional phrase with a NOT phrase is specified in the interrupted statement, the imperative-statement in that phrase is not executed" """);

    /// <summary>Any condition while a statement with the SIZE ERROR phrase identifies its operands.</summary>
    public static readonly Rule SizeErrorPhraseCeases = new(
        """§2002:14.6.4 "is processed as defined for that exception condition and execution of the arithmetic statement ceases" """,
        """§2014:14.7.4 "is processed as defined for that exception condition and execution of the arithmetic statement ceases" """,
        """§2023:14.7.5 "is processed as defined for that exception condition and execution of the arithmetic statement ceases" """);

    /// <summary>A WHEN phrase takes a nonfatal condition: the statement in which it arose is left.</summary>
    public static readonly Rule WhenNonfatal = new(
        null,
        null,
        """§2023:14.9.28.4 GR20 "execution continues with an implicit CONTINUE statement immediately following the statement in imperative-statement-1 in which the exception condition occurred" """);

    /// <summary>A WHEN phrase takes the condition from the USE procedures.</summary>
    public static readonly Rule WhenBeforeUse = new(
        null,
        null,
        """§2023:14.9.28.4 GR17 "Any USE declarative that would normally match the exception condition is ignored" """);

    /// <summary>RESUME AT NEXT STATEMENT leaves the statement in which the condition arose.</summary>
    public static readonly Rule ResumeNext = new(
        """§2002:14.8.31.3 GR2 "control is transferred to an implicit CONTINUE statement that immediately follows the end of the statement that was executing when control was transferred to the declarative" """,
        """§2014:14.9.31.3 GR2a "the implicit CONTINUE statement immediately follows the end of the statement that was executing when control was transferred to the declarative" """,
        """§2023:14.9.33.4 GR2a "the implicit CONTINUE statement immediately follows the end of the statement that was executing when control was transferred to the exception processing procedure" """);

    /// <summary>A RESUME statement is no normal completion of a USE procedure.</summary>
    public static readonly Rule ResumeIsNotNormal = new(
        """§2002:14.5.12.1.1 GR1 "RESUME, or STOP statement that is specified in this function, method, or program is executed" """,
        """§2014:14.6.12.1.1 GR1 "RESUME, or STOP statement that is specified in this function, method, or program is executed" """,
        """§2023:14.6.13.1.2 GR1 "RESUME, or STOP statement that is specified in this function, method, or program is executed" """);

    /// <summary>A USE procedure that does not complete normally terminates the format 1 SORT that is active. MERGE has no such rule.</summary>
    public static readonly Rule SortTerminated = new(
        """§2002:14.8.36.3 GR16 "If a USE procedure invoked while a format 1 SORT statement is active does not complete normally, the SORT statement is terminated" """,
        """§2014:14.9.36.3 GR17 "If a USE procedure invoked while a format 1 SORT statement is active does not complete normally, the SORT statement is terminated" """,
        """§2023:14.9.40.4 GR17 "If a USE procedure invoked while a format 1 SORT statement is active does not complete normally, the SORT statement is terminated" """);

    /// <summary>RESUME AT procedure-name transfers control.</summary>
    public static readonly Rule ResumeAt = new(
        """§2002:14.8.31.3 GR3 "control is transferred to procedure-name-1 as if a GO TO procedure-name-1 were executed" """,
        """§2014:14.9.31.3 GR3 "control is transferred to procedure-name-1 as if a GO TO procedure-name-1 were executed" """,
        """§2023:14.9.33.4 GR3 "control is transferred to procedure-name-1 as if a GO TO procedure-name-1 were executed" """);

    /// <summary>A fatal condition stops the statement where it is.</summary>
    public static readonly Rule FatalInterrupts = new(
        """§2002:14.5.12.1.2 "If a fatal exception condition exists, processing of the statement is interrupted" """,
        """§2014:14.6.12.1.2 "If a fatal exception condition exists, processing of the statement is interrupted" """,
        """§2023:14.6.13.1.3 "If a fatal exception condition exists, processing of the statement is interrupted" """);

    /// <summary>A USE procedure for a fatal condition that completes normally ends the run unit.</summary>
    public static readonly Rule FatalUseCompletes = new(
        """§2002:14.5.12.1.2 GR2 "If execution of the declarative completes normally the execution of the run unit is terminated abnormally" """,
        """§2014:14.6.12.1.2 GR2 "If execution of the declarative completes normally the execution of the run unit is terminated abnormally" """,
        """§2023:14.6.13.1.3 GR5 "If execution of the declarative completes normally the execution of the run unit is terminated abnormally" """);

    /// <summary>A fatal condition nothing takes ends the run unit.</summary>
    public static readonly Rule FatalNoHandler = new(
        """§2002:14.5.12.1.2 GR4 "If checking for the exception condition is enabled, execution of the run unit is terminated abnormally" """,
        """§2014:14.6.12.1.2 GR4 "If checking for the exception condition is enabled, execution of the run unit is terminated abnormally" """,
        """§2023:14.6.13.1.3 GR7 "If checking for the exception condition is enabled, execution of the run unit is terminated abnormally" """);

    /// <summary>A WHEN phrase for a fatal condition that completes normally ends the run unit.</summary>
    public static readonly Rule FatalWhenCompletes = new(
        null,
        null,
        """§2023:14.6.13.1.3 GR4 "Execution of the last imperative statement is terminated abnormally" """);

    // ---- the conditions of the operations and their phrases ----

    /// <summary>The SIZE ERROR phrase takes the size error condition; no USE procedure runs.</summary>
    public static readonly Rule SizeErrorPhrase = new(
        """§2002:14.6.4 "no EC-SIZE exception declaratives are performed" """,
        """§2014:14.7.4 "no EC-SIZE exception declaratives are performed" """,
        """§2023:14.7.5 "no statements in an applicable WHEN phrase in a containing PERFORM statement are executed and no EC-SIZE exception declaratives are performed" """);

    /// <summary>Division by zero with no SIZE ERROR phrase.</summary>
    public static readonly Rule ZeroDivide = new(
        """§2002:14.6.4 "the EC-SIZE-ZERO-DIVIDE exception condition is set to exist" """,
        """§2014:14.7.4 "the EC-SIZE-ZERO-DIVIDE exception condition is set to exist" """,
        """§2023:14.7.5 "the EC-SIZE-ZERO-DIVIDE exception condition is set to exist" """);

    /// <summary>The overflow of a STRING.</summary>
    public static readonly Rule StringOverflow = new(
        """§2002:14.8.39.3 GR8b "The EC-OVERFLOW-STRING exception condition is set to exist" """,
        """§2014:14.9.39.3 GR8b "The EC-OVERFLOW-STRING exception condition is set to exist" """,
        """§2023:14.9.43.4 GR8b "The EC-OVERFLOW-STRING exception condition is set to exist" """);

    /// <summary>The ON OVERFLOW phrase of a STRING takes it.</summary>
    public static readonly Rule StringOverflowPhrase = new(
        """§2002:14.8.39.3 GR8c "If the ON OVERFLOW phrase is specified, control is transferred to imperative-statement-1" """,
        """§2014:14.9.39.3 GR8c "If the ON OVERFLOW phrase is specified, control is transferred to imperative-statement-1" """,
        """§2023:14.9.43.4 GR8c "If the ON OVERFLOW phrase is specified, control is transferred to imperative-statement-1" """);

    /// <summary>The NOT ON OVERFLOW phrase is ignored after it.</summary>
    public static readonly Rule StringOverflowNotPhrase = new(
        """§2002:14.8.39.3 GR8e "The NOT ON OVERFLOW phrase, if specified, is ignored" """,
        """§2014:14.9.39.3 GR8e "The NOT ON OVERFLOW phrase, if specified, is ignored" """,
        """§2023:14.9.43.4 GR8e "The NOT ON OVERFLOW phrase, if specified, is ignored" """);

    /// <summary>The overflow of an UNSTRING.</summary>
    public static readonly Rule UnstringOverflow = new(
        """§2002:14.8.44.3 GR16b "The EC-OVERFLOW-UNSTRING exception condition is set to exist" """,
        """§2014:14.9.44.3 GR16b "The EC-OVERFLOW-UNSTRING exception condition is set to exist" """,
        """§2023:14.9.48.4 GR16b "The EC-OVERFLOW-UNSTRING exception condition is set to exist" """);

    /// <summary>The ON OVERFLOW phrase of an UNSTRING takes it.</summary>
    public static readonly Rule UnstringOverflowPhrase = new(
        """§2002:14.8.44.3 GR16c "If the ON OVERFLOW phrase is specified, control is transferred to imperative-statement-1" """,
        """§2014:14.9.44.3 GR16c "If the ON OVERFLOW phrase is specified, control is transferred to imperative-statement-1" """,
        """§2023:14.9.48.4 GR16c "If the ON OVERFLOW phrase is specified, control is transferred to imperative-statement-1" """);

    /// <summary>The NOT ON OVERFLOW phrase is ignored after it.</summary>
    public static readonly Rule UnstringOverflowNotPhrase = new(
        """§2002:14.8.44.3 GR16e "The NOT ON OVERFLOW phrase, if specified, is ignored" """,
        """§2014:14.9.44.3 GR16e "The NOT ON OVERFLOW phrase, if specified, is ignored" """,
        """§2023:14.9.48.4 GR16e "The NOT ON OVERFLOW phrase, if specified, is ignored" """);

    /// <summary>A CALL whose program cannot be located.</summary>
    public static readonly Rule ProgramNotFound = new(
        """§2002:14.8.4.3 GR3 "the EC-PROGRAM-NOT-FOUND exception condition is set to exist" """,
        """§2014:14.9.4.3 GR3 "the EC-PROGRAM-NOT-FOUND exception condition is set to exist" """,
        """§2023:14.9.4.4 GR3 "the EC-PROGRAM-NOT-FOUND exception condition is set to exist" """);

    /// <summary>The ON EXCEPTION phrase takes the conditions of the activation.</summary>
    public static readonly Rule CallExceptionPhrase = new(
        """§2002:14.8.4.3 GR3g.1 "phrase is specified in the CALL statement, control is transferred to imperative-statement-1" """,
        """§2014:14.9.4.3 GR3g1 "phrase is specified in the CALL statement, control is transferred to imperative-statement-1" """,
        """§2023:14.9.4.4 GR3h.1 "phrase is specified in the CALL statement, control is transferred to imperative-statement-1" """);

    /// <summary>The INVALID KEY phrase takes the condition; no USE procedure runs.</summary>
    public static readonly Rule InvalidKeyPhrase = new(
        """§2002:9.1.13 GR2 "is not executed and control is transferred to the imperative-statement specified in the INVALID KEY phrase" """,
        """§2014:9.1.13 GR2 "is not executed and control is transferred to the imperative-statement specified in the INVALID KEY phrase" """,
        """§2023:9.1.14 GR2 "any applicable exception processing statements are not executed, and control is transferred to the imperative-statement specified in the INVALID KEY phrase" """);

    /// <summary>Without the phrase and without a procedure control goes to the end of the statement.</summary>
    public static readonly Rule InvalidKeyNoPhrase = new(
        """§2002:9.1.13 GR4 "control is transferred to the end of the input-output statement" """,
        """§2014:9.1.13 GR4 "control is transferred to the end of the input-output statement" """,
        """§2023:9.1.14 GR4 "control is transferred to the end of the input-output statement" """);

    /// <summary>The AT END phrase takes the at end condition; no USE procedure runs.</summary>
    public static readonly Rule AtEndPhrase = new(
        """§2002:14.8.29.3 GR21b "If the AT END phrase is specified in the statement causing the condition, control is transferred to the AT END imperative-statement-1" """,
        """§2014:14.9.29.3 GR22b "If the AT END phrase is specified in the statement causing the condition, control is transferred to the AT END imperative-statement-1" """,
        """§2023:14.9.30.4 GR24c "If the AT END phrase is specified in the READ statement causing the condition, control is transferred to imperative-statement-1" """);

    /// <summary>Without the phrase and without a procedure control goes to the end of the READ.</summary>
    public static readonly Rule AtEndNoPhrase = new(
        """§2002:14.8.29.3 GR21d "control is transferred to the end of the READ statement" """,
        """§2014:14.9.29.3 GR22d "control is transferred to the end of the READ statement" """,
        """§2023:14.9.30.4 GR24d "control is transferred to the end of the READ statement" """);

    /// <summary>The I-O status is set before any phrase or procedure runs.</summary>
    public static readonly Rule InputOutputStatus = new(
        """§2002:9.1.12 "prior to the execution of any imperative statement associated with that input-output statement" """,
        """§2014:9.1.12 "prior to the execution of any imperative statement associated with that input-output statement" """,
        """§2023:9.1.13.1 "prior to the execution of any imperative statement associated with that input-output statement" """);

    /// <summary>The at end condition.</summary>
    public static readonly Rule AtEnd = new(
        """§2002:14.8.29.3 GR21 "the at end condition exists, the following occurs in the order specified" """,
        """§2014:14.9.29.3 GR22 "the at end condition exists, the following occurs in the order specified" """,
        """§2023:14.9.30.4 GR24 "the at end condition exists, the following occurs in the order specified" """);

    /// <summary>I-O status 23.</summary>
    public static readonly Rule RecordNotFound = new(
        """§2002:9.1.12.4 GR3a "an attempt is made to randomly access a record that does not exist in the physical file" """,
        """§2014:9.1.12.4 GR3a "an attempt is made to randomly access a record that does not exist in the physical file" """,
        """§2023:9.1.13.5 GR3a "an attempt is made to randomly access a record that does not exist in the physical file" """);

    /// <summary>The invalid key condition of START.</summary>
    public static readonly Rule StartNotSatisfied = new(
        """§2002:14.8.37.3 GR9c "If the comparison is not satisfied by any record in the file, the invalid key condition exists" """,
        """§2014:14.9.37.3 GR9c "If the comparison is not satisfied by any record in the file, the invalid key condition exists" """,
        """§2023:14.9.41.4 GR9c "If the comparison is not satisfied by any record in the file, the invalid key condition exists" """);

    /// <summary>I-O status 22.</summary>
    public static readonly Rule DuplicateKey = new(
        """§2002:9.1.12.4 GR2a "to write a record that would create a duplicate key in a physical relative file" """,
        """§2014:9.1.12.4 GR2a "to write a record that would create a duplicate key in a physical relative file" """,
        """§2023:9.1.13.5 GR2a "to write a record that would create a duplicate key in a physical relative file" """);

    /// <summary>I-O status 35.</summary>
    public static readonly Rule FileNotPresent = new(
        """§2002:9.1.12.5 GR4 "is attempted on a file that is not described as optional and the physical file is not present" """,
        """§2014:9.1.12.5 GR4 "is attempted on a file that is not described as optional and the physical file is not present" """,
        """§2023:9.1.13.6 GR5 "is attempted on a file that is not described as optional and the physical file is not present" """);

    /// <summary>I-O status 42.</summary>
    public static readonly Rule CloseNotOpen = new(
        """§2002:9.1.12.6 GR2 "A CLOSE or UNLOCK statement is attempted for a file connector that is not in an open mode" """,
        """§2014:9.1.12.6 GR2 "A CLOSE or UNLOCK statement is attempted for a file connector that is not in an open mode" """,
        """§2023:9.1.13.7 GR2 "A CLOSE or UNLOCK statement is attempted for a file connector that is not in an open mode" """);
}
