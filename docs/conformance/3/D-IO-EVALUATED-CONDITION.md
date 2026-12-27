- **D-IO-EVALUATED-CONDITION — the I-O status of an input-output statement that an exception condition ends while one of its
  operands is evaluated (§2023:9.1.13.1; §2002:9.1.12; §2014:9.1.12).** The status is set "during the execution of a CLOSE,
  DELETE, OPEN, READ, REWRITE, START, UNLOCK or WRITE statement and prior to the execution of ... any applicable exception processing
  statements", so the procedure of a condition such as EC-DATA-PTR-NULL, EC-BOUND-SUBSCRIPT or EC-LOCALE-MISSING, and the statements
  after a RESUME, find in the FILE STATUS item the status of the statement the condition ended, never the one before it. The standard
  names the value for one case and leaves the others:
  - **A SELECT WHEN condition** (READ; WRITE and REWRITE that select an entry; the as-if statements of a SORT or MERGE): no record
    description entry is selected, so the status is **'45'**, the record identification failure (§2023:13.18.51.4 GR4, §2023:9.1.13.7 GR5; §2002:13.16.49.3 GR4; §2014:13.18.51.3 GR4). A READ leaves no
    valid record position and no record lock; a WRITE or REWRITE leaves the file unchanged.
  - **A LINAGE operand** (OPEN OUTPUT; a WRITE that begins a new logical page): the status is **'90'**, the LINAGE value violation
    (A.1 item 110), because an operand with no value gives no page size greater than zero (§2023:13.18.34.4 GR6 b). What follows is
    what follows a violation: from COBOL 2002 the file is open, LINAGE-COUNTER is 0 and every later WRITE is '90' with EC-I-O-LINAGE until the
    CLOSE. The condition processed is the operand's own, not EC-I-O-LINAGE (§2023:14.6.13.1.1).
  - **Any other operand** (a RELATIVE KEY, RECORD VARYING DEPENDING or ASSIGN USING item, an ADVANCING or RETRY amount, a function one of them
    activates): the operation has not begun, and the status is the implementor-defined **'9B'** (A.1 item 110). It is not a permanent
    error, so the next statement on the file is executed. A READ or START leaves no valid record position, as every unsuccessful one does
    (§2023:14.9.30.4 GR18, §2023:14.9.41.4 GR7).
  - **The DEPENDING ON item of the record a FORMAT clause formats**, when it is outside the record description entry (WRITE; the as-if WRITE of a SORT or
    MERGE), is such an operand too: the status is **'9B'** and the file is unchanged. It is not '45', which says that "no record description entry was selected"
    (§2023:9.1.13.7 GR5; §2002:9.1.12.6 GR5; §2014:9.1.12.6 GR5): an entry is selected before the item is read. So is the run-time
    subscript of an item in the record that is a table element (COBOL-2002). A READ evaluates neither: it takes the number of occurrences from the length of the record it reads, so no condition of them ends it.

  The I-O status is not changed by **the FROM phrase**: a WRITE or REWRITE with it is a MOVE statement followed by the same
  statement without it (§2023:14.9.51.4 GR5 and GR8, §2023:14.9.35.4 GR7 and GR9), and a condition of the MOVE ends the statement before the WRITE or REWRITE
  begins. A condition met **after the operation** (storing the record length or the relative key a READ returns, an INTO phrase) finds the
  status of the operation, a successful one. **A nonfatal condition met during the evaluation** (EC-RANGE-INVALID in a SELECT WHEN condition) is
  processed where it occurs, and the evaluation then goes on ("upon completion of any exception processing, execution proceeds as if
  the range of values were empty", §2023:14.7.8 GR2): the statement has no outcome while the procedure runs, so its FILE STATUS item still
  holds the earlier value there, and the statement's own status is stored when the procedure completes, or as above when it executes a
  RESUME. <!-- maintainers: Witnesses: `conformance:cases/9.1.13-I-O-status/pb7912_operand_condition_status`, `pb7912_function_operand_condition_status`, `pb7912_outside_count_condition_status`,
  `conformance:cases/13.18.34-LINAGE/pb7912_linage_operand_condition`, `pb7912_linage_condition_sort_and_open_series`,
  `conformance:cases/13.18.51-SELECT-WHEN-clause/pb7912_select_when_condition`,
  `conformance:wiseowl/cases/9.1.13.11-Implementor-defined-condition/pb7912_condition_status_values`, `pb7912_outside_count_status_value`,
  `conformance:wiseowl/cases/13.16.22@2002-FORMAT-CLAUSE/format_depending_element_subscript_status_value`,
  `conformance:cases/14.9.51-WRITE/file_phrase_operand_condition_leaves_status`, `unit:EvaluatedConditionIoStatusTests`. -->
