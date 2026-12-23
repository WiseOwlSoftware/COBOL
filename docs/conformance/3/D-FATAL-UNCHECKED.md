- **D-FATAL-UNCHECKED — every fatal exception condition when checking for it is not enabled (§2023:14.6.13.1.3 GR8,
  §2014:14.6.12.1.2 GR5, §2002:14.5.12.1.2 GR5).** The rule leaves three answers to the implementor: "whether or not execution
  will continue, how it will continue, and how any receiving operands are affected". This table gives them for each name
  that the edition's table of exception-names marks Fatal. No condition is raised in any of these cases, so `FUNCTION
  EXCEPTION-STATUS` does not change and no declarative for an exception-name runs, here or in an activating element.

  **The principle.** Execution goes on where a rule names the outcome, or where it leaves only the content of an item or the
  results of the statement undefined; the receiving operands then take that outcome. The run unit ends where nothing is left
  to go on with: no storage to read, no program, function or method to activate, no object, no arithmetic value to store. A
  statement that its rule calls unsuccessful is not executed, except where its row says what it does all the same: a RELEASE of
  a record outside the record range releases it (EC-SORT-MERGE-RELEASE), a nested SORT or MERGE is executed
  (EC-SORT-MERGE-ACTIVE), and a report line whose VARYING value is not an integer is printed (EC-REPORT-VARYING).
  An end is an abnormal termination (exit code 1) whose message names the rule and the condition. "Goes on" means that control
  passes to the end of the statement unless the row says otherwise.

  In the Editions column, "all" is 2002, 2014 and 2023. COBOL-85 has no exception checking; its size errors are at A.1 item 70
  (§7).

  | Exception-name | Editions | Unchecked | How, and what the receiving operands hold |
  | --- | --- | --- | --- |
  | EC-ARGUMENT-FUNCTION | all | goes on, except without an argument | The function returns the value of A.1 item 90 (§7): `FUNCTION SQRT(-1)` is 0. An ALL subscript that selects no occurrence gives the function no argument, and the run unit **ends** (section 4, "a table(ALL) intrinsic argument that ranges over NO occurrence"). |
  | EC-BOUND-ODO | all | goes on | The table has the number of occurrences the DEPENDING ON item holds, limited to 0 through the maximum: with `OCCURS 1 TO 3`, a value of 5 gives 3 occurrences, and 0 or a negative value none. The size of a group that holds the table follows that number, `FUNCTION LENGTH` included. The DEPENDING ON item keeps its value. A subscript past the number and inside the maximum reaches the storage of that occurrence. An argument of CALL is the storage at its largest size. |
  | EC-BOUND-PTR | all | **ends** | A based item whose address is not the address of allocated storage is not read or stored. |
  | EC-BOUND-REF-MOD | all | **ends** | Section 4, "an unchecked out-of-range reference modification ends the run unit", for a sending operand, a receiving operand, an argument and the value of a function alike. A literal position out of range is refused when the program is compiled. |
  | EC-BOUND-SUBSCRIPT: a record that nothing reaches as characters | all | goes on | The reference selects no occurrence. As a sending operand it is an empty value: DISPLAY shows no character, a MOVE gives spaces, and a numeric item is zero. A MOVE, an arithmetic statement or a STRING into it is lost (STRING meets its overflow condition), and the table does not change. A reference modification of it is out of range (EC-BOUND-REF-MOD), and the run unit **ends**. |
  | EC-BOUND-SUBSCRIPT: a record held as characters | all | goes on | A record that a REDEFINES clause or an argument of CALL reaches is held as its characters. The reference is the characters where the occurrence would stand. Inside the record it reads the neighbouring item, a store changes that item, and a CALL passes it. Before the record it reads the first characters of the record, and past the record a character item reads as spaces and a numeric item as zero; a store that starts outside the record is lost. PB8251 is the open work item for one behavior in both forms. |
  | EC-BOUND-SUBSCRIPT: a subscript that is not an integer | all | goes on | The fraction is dropped: 2.5 is occurrence 2, and 0.5 is occurrence 0, which is out of range. |
  | EC-BOUND-SUBSCRIPT: a dynamic-capacity table | 2014, 2023 | goes on | A read past the capacity gives the value a new occurrence has (the INITIALIZED value, else spaces or zero) and does not change the capacity. SET of an index is EC-RANGE-INDEX or D-SET-INDEX-UNCHECKED. |
  | EC-BOUND-TABLE-LIMIT | 2014, 2023 | goes on | The capacity does not change, and a store into the occurrence is lost. The limit is at A.1 item 60 (§7). |
  | EC-DATA-INCOMPATIBLE | all | goes on | The content is converted as D-INCOMPATIBLE-FIXED and D-INCOMPATIBLE-DYNAMIC say: a `PIC 9(3)` item holding `1A3` is read as 13. `GO TO` with a DEPENDING ON item whose content is not numeric makes no transfer. A floating-point numeric-edited sending operand: D-FLOAT-EDITED-RECEIVER. A signaling NaN in standard-decimal arithmetic: D-FLOAT-TO-SDIDI. |
  | EC-DATA-NOT-FINITE | 2014, 2023 | goes on | A fixed-point receiver of an infinity or a NaN, numeric-edited or not, holds 0 (A.1 item 70, §7). A floating-point receiver holds the infinity or the NaN. A floating-point numeric-edited receiver of an infinity is the row of EC-DATA-OVERFLOW, and of a NaN the image of zero. In a comparison an infinity is farther from zero than every finite value and equal to itself, and a NaN is not equal to a value, nor greater, nor less. Under standard-decimal arithmetic an infinity in an expression is EC-SIZE-OVERFLOW (D-FLOAT-TO-SDIDI). |
  | EC-DATA-OVERFLOW | 2014, 2023 | goes on | The floating-point receiver holds an infinity with the sign of the value (D-FLOAT-EC-DATA; A.1 item 81, §7). A floating-point numeric-edited receiver holds the image farthest from zero with the sign of the value, `+9.99E+99` for `PIC +9.99E+99` (D-FLOAT-EDITED-RECEIVER). |
  | EC-DATA-PTR-NULL | all | **ends**, except in SET | A based item whose address is NULL is not read, stored or passed to a CALL. Its length and `ADDRESS OF` it reference no storage and are available. `SET pointer UP BY` or `DOWN BY` of a pointer that holds NULL references no storage either: it goes on, and the pointer keeps NULL, as the other conditions of that SET format leave it unchanged. |
  | EC-EXTERNAL-DATA-MISMATCH | 2023 | goes on | The activation proceeds. A difference in the FILE STATUS item within one compilation group is refused when the program is compiled. |
  | EC-EXTERNAL-FILE-MISMATCH | 2023 | goes on | The activation proceeds, and both elements use the one file connector as the first described it. A difference in the ASSIGN clause within one compilation group is refused when the program is compiled. |
  | EC-EXTERNAL-FORMAT-CONFLICT | 2023 | goes on | The activation proceeds, and each element sees the one storage area through its own description. |
  | EC-FLOW-APPLY-COMMIT | 2023 | goes on | The activation proceeds with the APPLY COMMIT clause inactive (section 5, A.4.3). |
  | EC-FLOW-COMMIT | 2023 | goes on | The COMMIT is not executed (section 5, A.4.3). |
  | EC-FLOW-GLOBAL-EXIT | all | goes on | The EXIT returns to the activating element. No rule sets the condition at 2023 (D-GLOBAL-EXIT). |
  | EC-FLOW-GLOBAL-GOBACK | all | goes on | The GOBACK returns to the activating element. |
  | EC-FLOW-RELEASE | all | goes on | The record is not released. Within an executing sort or merge: D-SMA (c). |
  | EC-FLOW-REPORT | all | goes on | The GENERATE, INITIATE or TERMINATE is not executed, and the report does not change. |
  | EC-FLOW-RETURN | all | goes on | The at end condition: the AT END phrase is executed. |
  | EC-FLOW-ROLLBACK | 2023 | goes on | The ROLLBACK is not executed (section 5, A.4.3). |
  | EC-FLOW-SEARCH | 2014, 2023 | goes on | The SET is not executed: the capacity does not change, and the SEARCH goes on. |
  | EC-FLOW-USE | all | goes on | The active USE procedure is not entered again. The statement inside it that met the condition ends with its I-O status stored, and the USE procedure goes on after it. |
  | EC-FUNCTION-ARG-OMITTED | 2023 | goes on | As EC-PROGRAM-ARG-OMITTED: the parameter of a function has the values that row gives. The behavior is the same at 2002 and 2014. |
  | EC-FUNCTION-NOT-FOUND | 2014, 2023 | **ends**, except in ADDRESS OF | A function-identifier has no function to activate. `ADDRESS OF FUNCTION` goes on, and its value is NULL (D-ADDRNF). At 2002 the condition of a function-identifier is EC-PROGRAM-NOT-FOUND, and the run unit ends. |
  | EC-FUNCTION-PTR-INVALID | 2014, 2023 | goes on | The SET is ended, and no receiving pointer changes (D-ADDRNF). |
  | EC-FUNCTION-PTR-NULL | 2014, 2023 | **ends** | There is no function to activate. |
  | EC-I-O-LINAGE | all | by the I-O status | The OPEN or WRITE has I-O status 90 (A.1 item 110, §7) and the action of EC-I-O-LOGIC-ERROR. The WRITE writes nothing. LINAGE-COUNTER is then 0, and each later WRITE has status 90 until the file is closed. |
  | EC-I-O-LOGIC-ERROR, EC-I-O-PERMANENT-ERROR | all | by the I-O status | Goes on if the file has a FILE STATUS clause or a USE procedure applies, with the status stored; otherwise **ends** (A.1 item 103, §7). |
  | EC-I-O-RECORD-CONTENT | 2023 | by the I-O status | Status 71, with the action of EC-I-O-LOGIC-ERROR. The record is not written. |
  | EC-LOCALE-INCOMPATIBLE | all | goes on | The comparison gives the answer of section 4, LOCALE. |
  | EC-LOCALE-INVALID, EC-LOCALE-MISSING | all | goes on | The root locale's content stands in: `FUNCTION LOCALE-DATE` gives `01/02/2014` for 2 January 2014 (section 4, LOCALE; D-KEY-LOCALE for a collating sequence; A.1 item 119, §7). |
  | EC-LOCALE-INVALID-PTR | all | goes on | The SET is not executed, and the current locale does not change. |
  | EC-LOCALE-SIZE | all | goes on | The edited value loses its leftmost characters: 1234.50 in `LOCALE en-US SIZE 7` is `,234.50`. |
  | EC-OO-ARG-OMITTED | 2014, 2023 | goes on | As EC-PROGRAM-ARG-OMITTED: the parameter of a method has the values that row gives. The behavior is the same at 2002. |
  | EC-OO-CONFORMANCE | all | **ends**, except for ONLY | An object of another class cannot be held by the reference of the object-view. An object of a subclass, which fails only the ONLY phrase, is viewed, and execution goes on. |
  | EC-OO-EXCEPTION | all | goes on | No exception object is raised (D-OO-EXCEPTION-PROPAGATED), and the activating statement completes. |
  | EC-OO-METHOD | all | **ends** | There is no method to execute (A.1 item 102, §7). |
  | EC-OO-NULL | all | **ends** | There is no object. |
  | EC-OO-RESOURCE | all | goes on | The object reference holds NULL, and a later INVOKE of it is EC-OO-NULL. |
  | EC-OO-UNIVERSAL | all | **ends** | The method is not executed. The formal parameters and the returning item of a method are native typed items, and an argument or a receiver that does not conform has no form in which it can cross; the items of a program cross as the characters of its records (EC-PROGRAM-ARG-MISMATCH). |
  | EC-ORDER-NOT-SUPPORTED | all | goes on | `FUNCTION STANDARD-COMPARE` compares at the table and level of A.1 item 42 (§7): `"A"` and `"B"` at level 999 give `=`. |
  | EC-PROGRAM-ARG-MISMATCH | all | goes on | The call proceeds (section 4, the determination on a RETURNING result that does not conform): a missing argument is an omitted one, an excess argument is ignored, and the result is stored in the receiver's own description. A parameter larger than its argument reads the argument with spaces after it, and a store changes the characters of the argument alone. |
  | EC-PROGRAM-ARG-OMITTED | all | goes on | The parameter reads as spaces for an alphanumeric, a national or an edited item, as zero for a numeric item, a floating-point item included, as zeros for a boolean item, and as NULL for a pointer; a group reads as its items do. A store into it is kept until the activated element returns and reaches no argument, and `IS OMITTED` stays true. `ADDRESS OF` it and its use in an intrinsic function: D-OMITTED-ADDRESS and D-OMITTED-INTRINSIC. |
  | EC-PROGRAM-CANCEL-ACTIVE | all | **ends** | The program is not canceled (A.1 item 18, §7). |
  | EC-PROGRAM-NOT-FOUND, EC-PROGRAM-PTR-NULL, EC-PROGRAM-RECURSIVE-CALL, EC-PROGRAM-RESOURCES | all | **ends**, unless ON EXCEPTION | The program is not called. A CALL with an ON EXCEPTION or ON OVERFLOW phrase executes that phrase, checked or not (A.1 items 14, 16 and 17, §7). `ADDRESS OF PROGRAM` of a program that is not found goes on, and its value is NULL (D-ADDRNF). |
  | EC-RAISING-NOT-SPECIFIED | all | goes on | Nothing is raised in the activating element, and execution goes on after the activating statement. |
  | EC-RANGE-INDEX | all | goes on | The index does not change. The range is at A.1 item 128 (§7). |
  | EC-RANGE-INSPECT-SIZE | all | goes on | REPLACING ALL, LEADING or FIRST with operands of unequal size replaces nothing. REPLACING CHARACTERS BY uses the first character. CONVERTING converts the characters up to the length of the shorter operand. |
  | EC-RANGE-PERFORM-VARYING | all | goes on | The index takes the value of the FROM operand of the VARYING or the AFTER phrase: `FROM -1 UNTIL IX > 2` executes the range 4 times. |
  | EC-RANGE-PTR, EC-SIZE-ADDRESS | all | goes on | The pointer does not change (A.1 item 216, §7). |
  | EC-REPORT-ACTIVE, EC-REPORT-FILE-MODE, EC-REPORT-INACTIVE | all | goes on | The statement is not executed, and the report does not change. |
  | EC-REPORT-SUM-SIZE | all | goes on | The printable item is spaces (D-RW-NEXT-GROUP-SUM-SIZE-CONTROL). |
  | EC-REPORT-VARYING, EC-VALIDATE-VARYING | all | goes on | The counter takes the integer part of the expression: from 1.5 by 1 it is 1, then 2; from -1.5 by 1.5 it is -1, 0, 1. The report line is printed. |
  | EC-SIZE-ZERO-DIVIDE, EC-SIZE-EXPONENTIATION | all | **ends**, except with a phrase | There is no value to store or to compare. A statement with an ON SIZE ERROR or a NOT ON SIZE ERROR phrase goes on, and its receivers do not change: ON SIZE ERROR is executed, and NOT ON SIZE ERROR alone is not (A.1 item 70, §7). |
  | EC-SIZE-OVERFLOW, EC-SIZE-UNDERFLOW | all | goes on with a floating-point intermediate, else **ends** | A native operation with a floating-point data item as an operand is evaluated in binary64 (A.1 item 123, §7) and has the ISO/IEC 60559 result: an infinity with the sign of the value, or zero. A floating-point receiver holds it, and a fixed-point receiver holds 0. Every other intermediate, the exact one of native fixed-point operands and that of standard arithmetic, has no value past its range, so the run unit ends; with either SIZE ERROR phrase the statement goes on as in the row above (A.1 items 70 and 179, §7). |
  | EC-SIZE-TRUNCATION | all | goes on | A fixed-point receiver, numeric-edited or not, holds the low-order digits of the result, and a native binary one (COMP-5, BINARY-CHAR and its family) the low-order bits. A floating-point receiver holds the finite value farthest from zero, or an infinity where its ROUNDED mode does not round toward zero. A floating-point numeric-edited receiver holds the image of the EC-DATA-OVERFLOW row. Either one holds zero for a result nearer to zero than it permits (D-FLOAT-UNDERFLOW). Under ROUNDED MODE IS PROHIBITED a receiver does not change when it cannot represent the result exactly: the result has more low-order digits than it holds, or is farther from zero or nearer to zero than it permits (A.1 item 70, §7). |
  | EC-SORT-MERGE-ACTIVE | all | goes on | A nested SORT or MERGE is executed. A misplaced RELEASE or RETURN is as EC-FLOW-RELEASE and EC-FLOW-RETURN (D-SMA). |
  | EC-SORT-MERGE-FILE-OPEN | all | by the I-O status | The implicit OPEN has I-O status 41, and then the row of EC-I-O-LOGIC-ERROR applies (D-SMA (c)). |
  | EC-SORT-MERGE-RELEASE | all | goes on | The record is released, cut or filled with spaces to the size the DEPENDING ON item gives (D-SMA (c)): 0 releases a record of no characters. A RETURN gives the DEPENDING ON item the size released. |
  | EC-SORT-MERGE-RETURN | all | goes on | The at end condition again: the AT END phrase is executed. |
  | EC-SORT-MERGE-SEQUENCE | all | goes on | The MERGE takes the records in the order it meets them (D-SMA (c)). |

  The names EC-*-IMP are fatal (A.1 item 100, §7). A RAISE statement that names a fatal exception-name whose checking is not
  enabled ends the run unit: the statement has no other effect to go on with. A GOBACK or EXIT with a RAISING phrase returns,
  and the condition is raised in the activating element only if checking is enabled there.
  Pinned by `conformance:wiseowl/cases/A@2014-Rules/2014-DOC-A_1-63-other-fatal` and the cases `2014-DOC-A_1-63-unchecked-*`
  and `2014-DOC-A_1-63-end-*` beside it, for the names new at 2023 by
  `conformance:wiseowl/cases/A.1-Implementor-defined-language-element-list/doc_a1_70_unchecked_2023_names`, by
  `conformance:cases/8.4.3.5-Object-view/pb1425_object_view_unchecked` and
  `conformance:cases/14.9.29-RAISE/pb6298_raise_fatal_unchecked_raises_no_condition`, and by the tests of the entries the table names.
