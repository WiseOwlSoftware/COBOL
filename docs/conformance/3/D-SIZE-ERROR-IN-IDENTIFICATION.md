- **D-SIZE-ERROR-IN-IDENTIFICATION — an exception condition raised while an arithmetic statement with a SIZE ERROR phrase identifies its operands (COBOL-2002 and later).** §2023:14.7.5 p2
  (§2014:14.7.4 p2, §2002:14.6.4 p2, the same words): "Any exception condition, including EC-SIZE, that is raised during item identification for the operands used during the execution of the
  arithmetic statement is processed as defined for that exception condition and execution of the arithmetic statement ceases. Execution resumes as indicated for that exception condition." The
  steps of item identification are those of §2023:14.6.4: function evaluation (an intrinsic or a user function, its arguments with it), inline method invocation, subscripts, object properties,
  reference modification.
  **Checking on.** The condition's USE declarative or WHEN phrase runs, neither SIZE ERROR phrase does, and the statement ends: for a fatal condition as in any statement, and for a NONFATAL one
  (EC-DATA-CONVERSION of a function argument or a subscript, EC-USER of a user function or a method, an exception object, which no TURN directive has to enable) after a declarative that completes normally, after RESUME AT NEXT STATEMENT, after a
  WHEN phrase, and with no handler at all. No receiver of the statement is stored after it; a receiver stored before a later receiver was identified keeps its new value (§2023:14.7.7 rule 4b:
  "Item identification for the receiving data items is done as each data item is accessed"). A division, or any other operation, the statement itself writes is not item identification, and
  the phrase takes it; nor is reading the content of the statement's own operand, whose EC-DATA-CONVERSION (A.1 item 31) is an ordinary nonfatal condition of the statement: with no procedure, or after one completes normally at COBOL-2002 and COBOL-2014, the statement continues, and
  after one completes normally at COBOL-2023 it is left (§2023:14.9.49.4 GR13 a); D-NONFATAL-PROCEDURE-COMPLETION). The one exception is EC-BOUND-OVERFLOW of a dynamic-capacity table, where
  §2023:8.5.1.9.6 itself says the operation is allowed to continue after RESUME AT NEXT STATEMENT: that is where execution "resumes as indicated for that exception condition". It continues with no
  procedure too, and after one that completes normally at COBOL-2014; COBOL-2023 leaves the statement there, with the table as it was.
  **The phrase alone, EC-SIZE not checked.** No exception condition is raised where checking is not enabled (§2023:14.6.13.1.1), so p2's sentence does not apply, and the text has two readings.
  The phrase enables checking "for the arithmetic operations that take place in developing and storing the result of that arithmetic statement", so an operation of a function argument or a
  subscript is not checked and what follows is the implementor's; or the size error condition exists, "the SIZE ERROR phrase is specified", and it runs. GnuCOBOL 3.2 separates the two
  cases and Wise Owl COBOL does as it does: a VALUE no intermediate data item holds (`ADD FUNCTION EXP10 (400) TO A`, EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW of a function's evaluation) is the
  statement's size error, since the statement cannot use the operand, and the phrase takes it; a zero divisor or an invalid exponentiation in an argument (`ADD FUNCTION SQRT (N / Z) TO A`),
  and any size error of a subscript, a reference modifier or a receiving item's identification, is not, and neither phrase runs. GnuCOBOL then gives the function the argument 0 or ends the
  run unit at the subscript; Wise Owl COBOL ends the run unit in both, as it does for the same operation without the phrase (A.1 item 70).
  **COBOL-85** has no item identification and no such paragraph (§1985:VI.6.4.2): the phrase takes every size error of the statement.
  <!-- maintainers: Witnesses: `conformance:cases/14.7.5-SIZE-ERROR-phrase-and-size-error/pb8201_size_error_in_item_identification`, `pb8201_nonfatal_condition_in_item_identification`,
  `pb8201_item_identification_when_phrase`, `pb8201_object_operands_in_item_identification`, `pb8201_exception_object_in_item_identification`,
  `pb8201_corresponding_in_item_identification`, `pb8201_one_size_name_checked`, `pb8201_table_overflow_at_2023`, `pb4623_function_overflow_alone_and_beside_operator` and `pb1581_binary64_intermediate_range`
  (same directory), `conformance:cases/VI.6.4@1985-COMMON-OPTIONS-AND-RULES-FOR-STATEMENTS/pb8201_function_argument_at_1985`,
  `conformance:wiseowl/cases/14.7.5-SIZE-ERROR-phrase-and-size-error/pb8201_phrase_without_checking`, `pb8201_conversion_of_operand_content_at_2023` (same directory),
  and for COBOL-2014 `conformance:cases/14.7.4@2014-SIZE-ERROR-phrase-and-size-error-condition/pb8201_table_overflow_continues` and, with COBOL-2002,
  `conformance:wiseowl/cases/14.7.4@2014-SIZE-ERROR-phrase-and-size-error-condition/pb8201_conversion_of_operand_content`. -->
