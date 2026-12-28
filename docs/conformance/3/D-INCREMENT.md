- **D-INCREMENT — the arithmetic of a value that the standard increments or sets without naming a statement (§2023:14.9.28.4 GR13,
  §2023:14.9.22.4 GR12, §2023:14.9.37.4 GR3, §2023:14.9.48.4 GR6)**: the general rules of PERFORM with the VARYING phrase say that an induction variable "is
  incremented by the augment value", those of INSPECT TALLYING, UNSTRING TALLYING and SEARCH VARYING that a counter is incremented, and none of them
  says by which statement. The choice shows in two places: where the items are of different descriptions, and under ARITHMETIC IS STANDARD,
  where an operation is native when one of its operands is of a native usage (§2002:8.8.1.3, §2014:8.8.1.3).
  **Determination:** each of them is what an ADD statement without a ROUNDED or SIZE ERROR phrase does with the same two operands:
  `PERFORM VARYING V FROM F BY B` leaves in V what `ADD B TO V` leaves, in every edition and in every arithmetic mode. So a fixed-point
  item takes a FLOAT-LONG augment of 0.29 as 0.29, as `ADD` does, and under ARITHMETIC IS STANDARD the addition is
  native when the variable or the augment value is of a native usage. The implicit addition is outside the list of statements that have the
  size error condition (§2023:14.7.5), so no exception condition exists for it, and an item too small for the sum keeps the
  low-order digits (Annex A.1 item 70, section 7). GnuCOBOL adds the augment value as an ADD statement does too.
  The initialization value is no arithmetic: the variable "is set" to it (§2023:14.9.28.4 GR13), an elementary MOVE of the FROM
  operand to the variable, whatever the arithmetic mode. `VARYING V FROM F` with F a FLOAT-LONG item and V a PIC 9V9(9) item leaves in V
  what `MOVE F TO V` leaves (D-FLOAT-TO-FIXED).
  The other values that a program does not send by a statement of its own follow the statement that their rule names: a report item takes its SOURCE identifier by a MOVE and its SOURCE
  expression by a COMPUTE (§2023:13.18.53.4 GR1, GR2), a sum counter takes each addend by an ADD, or by a COMPUTE for an expression
  (§2023:13.18.54.4 GR3), which from 2002 goes into a total of that addend alone, the counter being the sum of the totals (GR9), and a numeric formal parameter takes an argument passed by content or by value by a COMPUTE
  (§2023:14.2.3 GR9, GR10), whether the program is known when the CALL is compiled or located when it runs. <!-- maintainers: `NumericStoreEmitter.StoreSum`, `VaryingLevel.InitialMove`. Pinned by
  `conformance:wiseowl/cases/14.9.28-PERFORM/varying_sets_by_a_move_and_augments_by_an_add` (from 2014),
  `conformance:wiseowl/cases/8.8.1.3@2002-Standard-arithmetic/a_value_no_statement_names_is_native_beside_a_native_usage`,
  `conformance:cases/13.18.54-SUM/sum_adds_each_addend_by_itself` (from 2002),
  `conformance:cases/XIII.3.19@1985-SUM-CLAUSE/sum_adds_each_addend_by_itself_85`,
  `conformance:wiseowl/cases/13.18.54-SUM/sum_of_an_expression_is_a_compute_of_the_counter` (from 2002),
  `conformance:wiseowl/cases/8.8.1.3@2002-Standard-arithmetic/source_expression_under_standard_lands_as_a_compute` and
  `conformance:wiseowl/cases/14.2-Procedure-division-structure/content_lands_as_a_compute_in_a_program_known_at_run_time` (from 2014). -->
