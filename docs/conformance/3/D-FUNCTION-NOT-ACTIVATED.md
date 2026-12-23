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
  **A report item.** GENERATE and TERMINATE have the rule the other statements lack: "execution resumes at the next report item, line, or report group, whichever follows in logical order"
  (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5; §2014:14.9.15.3 GR8; §2002:14.8.15.3 GR8). An item whose SOURCE operand has no value is not presented, as an absent item is not, and the statement goes on
  with the next one.
  **Not the same case:** a condition the activated function itself propagates. It is a condition of the statement's operand, and the value the function returned stands (D-NONFATAL-PROCEDURE-COMPLETION).
  Witnesses: `conformance:cases/8.4.3.2-Function-identifier/pb8330_no_function_is_activated`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8330_statement_of_a_function_not_activated`,
  `conformance:wiseowl/cases/8.4.3.2-Function-identifier/pb8330_report_item_of_a_function_not_activated`,
  `conformance:wiseowl/cases/8.4.2.2@2002-FUNCTION-IDENTIFIER/pb8330-clause-of-a-function-not-activated-2002`.
