- **D-FUNCTION-NOT-ACTIVATED — a function or a method in line that a condition in one of its arguments keeps from being activated ends the statement it is written in (COBOL-2002 and later).**
  §2023:8.4.3.2.4 GR6a (§2014:8.4.2.2.3 GR6a; §2002:8.4.2.2.3 GR5a, with 5f): "If an exception condition exists, no function is activated and execution proceeds as specified in General rule 6f."
  GR6f runs an associated declarative (at COBOL-2023 also a WHEN phrase of a PERFORM statement), and "Execution then proceeds as defined for the exception condition and execution of the
  declarative". For a fatal condition, for RESUME, and at COBOL-2023 after a procedure that completes normally (§2023:14.9.49.4 GR13 a; §2023:14.9.28.4 GR20), those rules leave the statement. For a
  nonfatal condition that no procedure takes, in every edition, and at COBOL-2002 and COBOL-2014 after a procedure that completes normally, they say that execution continues as the statement's own
  rules say (§2002:14.5.12.1.3; §2014:14.6.12.1.3; §2023:14.6.13.1.4). The text then has a gap: the function-identifier "references a temporary data item whose value is determined when the
  function is referenced at runtime" (GR1), no function was activated, so there is no value, and no statement has a rule for an operand without one.
  **The statement ends there, and control goes to the next executable statement.** Every other outcome shows, stores or tests a value the program did not compute. It is what the text itself
  says of the other form: an inline method invocation is an INVOKE statement (§2023:8.4.3.4.4 GR1), whose GR7a says "no method is invoked", and "If an exception occurs during the execution of a
  statement containing this format, the resumption point is the next executable statement" (§2023:8.4.3.4.4 GR2; §2014:8.4.2.4.3 GR2; §2002:8.4.2.4.3 GR2). It is also what a CALL or INVOKE
  statement does (§2023:14.9.4.4 GR3a, §2023:14.9.23.4 GR7a).
  So a MOVE stores nothing more, a DISPLAY displays nothing, an IF or EVALUATE executes no branch, a PERFORM executes its range no more, and no conditional phrase runs. What the statement stored before a
  later receiver's function was evaluated stays. The rule holds for an exception object, which no TURN directive has to enable (§2023:14.6.13.1.5), for an argument of an intrinsic function, at every
  level of nesting, for the object a method is invoked on, and for a function in the subscript of a clause's operand, where the statement that refers to the clause ends. A condition whose checking is not
  enabled is not raised (§2023:14.6.13.1.1), and the function is activated.
  It does not matter what raised the condition. The content of an argument read as storage can raise EC-DATA-CONVERSION (A.1 item 31), the one nonfatal condition that evaluating an operand raises without
  activating anything; every other condition of an argument's own evaluation (EC-SIZE, EC-BOUND, EC-DATA-INCOMPATIBLE, EC-ARGUMENT) is fatal. A condition of the value a function returns, as CONVERT's
  substitution character (§2023:15.19.4), is not one of its own arguments: the function was activated, and only a function it is itself an argument of is not.
  **A report item.** GENERATE and TERMINATE have the rule the other statements lack: "execution resumes at the next report item, line, or report group, whichever follows in logical order"
  (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5; §2014:14.9.15.3 GR8; §2002:14.8.15.3 GR8). The rule does not ask which clause met the condition, so what is left out is what the clause gives the value for,
  and the statement goes on with what follows it:
  an item whose SOURCE operand or VARYING expression has no value is not presented and moves no column, as an absent item does not;
  an entry whose PRESENT WHEN condition has no value is absent, with everything subordinate to it, and the conditions of the other entries are evaluated;
  a SUM addend without a value adds nothing, and the others are added, because "the result is the same as when all the addends were summed separately" (§2023:13.18.54.4 GR9);
  a VARYING counter without a value leaves without one the SUM addends and the PRESENT WHEN conditions that name it, and no other;
  a CODE identifier without a value leaves the one in force, which "is used until the next evaluation" (§2023:13.18.12.4 GR3). Before any evaluation has given one, the characters of the code are spaces. The text gives no value for this case, and it does not allow the
  characters to be left out: they "are included in the logical record size" (GR2), so without them the line would start in the columns of the code. A space is what the text puts in a position of a line that no
  item fills ("Any unoccupied columns in each print line are filled with space characters", §2023:13.18.14.4 GR10), and it shows no code that the program did not compute.
  The OCCURS DEPENDING phrase of a report entry names a data item alone, so no function can stand there.
  **Not the same case:** a condition the activated function itself propagates. It is a condition of the statement's operand, and the value the function returned stands (D-NONFATAL-PROCEDURE-COMPLETION).
  <!-- maintainers: Witnesses: `conformance:cases/8.4.3.2-Function-identifier/pb8330_no_function_is_activated`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8330_statement_of_a_function_not_activated`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8330_report_item_of_a_function_not_activated`,
  `conformance:wiseowl/cases/8.4.2.2@2002-FUNCTION-IDENTIFIER/pb8330-clause-of-a-function-not-activated-2002`,
  `conformance:cases/8.4.3.2-Function-identifier/pb8351_fatal_condition_in_an_argument`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8351_condition_of_an_argument_s_own_content`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8351_condition_of_a_function_pointer_argument`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8351_condition_of_a_returned_value`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8352_report_clause_of_a_function_not_activated`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8352_report_clause_with_no_procedure`,
  `conformance:wiseowl/cases/13.18.54-SUM/pb8481_sum_varying_counter_without_value`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8352_code_of_a_function_not_activated`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8352_code_before_any_value`. -->
