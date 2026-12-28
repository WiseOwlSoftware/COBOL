- **D-OPERAND-ORDER — the operands of an evaluation are evaluated from left to right, each completely, before an operator of it is performed
  (COBOL-2002, 2014 and 2023).** "The identifiers within a statement are evaluated in left to right order as the first operation of the execution
  of that statement" (§2023:14.6.4 p2, §2014:14.6.4 p2, §2002:14.5.4 p2), and for an arithmetic statement "All item identification for the data items
  involved in the initial evaluation is done at the start of the execution of the statement" (§2023:14.7.7 GR4a, §2014:14.7.6 GR4a, §2002:14.6.6
  GR4a). With Z zero and I beyond the table, `COMPUTE R = 1 / Z + T (I)` sets EC-BOUND-SUBSCRIPT and never the size error, with a SIZE ERROR phrase or
  without (§2023:14.7.5 p2; D-SIZE-ERROR-IN-IDENTIFICATION).
  **The rule.** Work is done in units. In a unit: (1) the operands, from left to right, each one completely: it is identified in the steps of §2023:14.6.4
  with its bounds tested, a function is evaluated, and the content of a sending operand is read; (2) the operators, in the order of §2023:8.8.1 or
  §2023:8.8.2; (3) the comparison or the store. A unit is evaluated when its turn comes and never earlier.
  **The units.**
  - The initial evaluation of an arithmetic statement; then each receiving item "as each data item is accessed" (§2023:14.7.7 GR4b), so
    `COMPUTE T (I) = 1 / Z` is a size error.
  - Each simple condition of a complex condition, if and when it is evaluated (§2023:8.8.4.13 GR1, GR2): `IF I <= 3 AND T (I) = 2` sets nothing for an I of 4. Each
    test of a PERFORM UNTIL phrase and of a SEARCH WHEN phrase is a condition.
  - The selection subjects of an EVALUATE statement, together, "at the beginning of the execution of the EVALUATE statement" (§2023:14.9.13.4 GR3), then each
    comparison of a subject with an object when it is reached (GR4), a range being two: `EVALUATE 1 / Z WHEN T (I)` is a size error, and
    `EVALUATE 1 / Z ALSO T (I)` a subscript out of range.
  - Each argument of a function, "evaluated individually in the order specified in the list of arguments" (§2023:8.4.3.2.4 GR2).
  - Each expression in a subscript or a reference modifier, "done in full before proceeding to the next step" (§2023:14.6.4 p1).
  - Any other statement as a whole, the arguments of CALL and INVOKE included.
  **What is Wise Owl COBOL's choice.** The standard orders the identification of the operands. It does not say when the content of a sending operand is read: an
  EC-DATA-INCOMPATIBLE is set when the content "is referenced during the execution of a statement" (§2023:14.6.13.2 GR2). Wise Owl COBOL reads it with the
  identification, in the operand's turn: with BAD holding no number, `1 / Z + BAD` and `BAD + T (I)` set EC-DATA-INCOMPATIBLE and `T (I) + BAD` sets EC-BOUND-SUBSCRIPT.
  In `DIVIDE A INTO B` and `SUBTRACT A FROM B`, A is the operand written first. <!-- maintainers: No test of the portable suite asserts this part. -->
  **COBOL-85** states the same order for subscripting and reference modification, and has no exception condition by which a program could tell it.
  **In the compiled program.** Where an operand of a unit would be evaluated after an operator that can fail, the operands up to that one are held in local
  variables first. Nothing is evaluated twice, and a statement that
  checks no condition of an operand is compiled as if the rule did not exist, FUNCTION RANDOM apart. An operand before a user-defined function's activation is held in the same way.
  <!-- maintainers: The lowering names each operand and each operator to the unit it builds (`OperandUnit`, `NumericRenderer.OpenUnit`); the binder holds an
  operand before a function's activation (`OperandOrder`). Witnesses: `conformance:cases/14.6.4-Item-identification/operand_order_operands_before_operators`, `operand_order_functions_before_operators`,
  `operand_order_invoke_arguments`, `pb8290_function_before_a_tested_bound` (same directory), and for the choice
  `conformance:wiseowl/cases/14.6.4-Item-identification/operand_order_content_before_operators`. -->
