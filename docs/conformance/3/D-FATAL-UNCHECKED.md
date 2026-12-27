- **D-FATAL-UNCHECKED — every fatal exception condition when checking for it is not enabled (§2023:14.6.13.1.3 GR8,
  §2014:14.6.12.1.2 GR5, §2002:14.5.12.1.2 GR5).** The rule leaves three answers to the implementor: "whether or not execution
  will continue, how it will continue, and how any receiving operands are affected". This table gives them for each name
  that the edition's table of exception-names marks Fatal. No condition is raised in any of these cases, so `FUNCTION
  EXCEPTION-STATUS` does not change and no declarative for an exception-name runs, here or in an activating element.

  Execution goes on where a rule names the outcome, or where it leaves only the content of an item or the results of the
  statement undefined. The run unit ends where nothing is left to go on with: no storage to read, no program, function or
  method to activate, no object, no arithmetic value to store. An end is an abnormal termination (exit code 1) whose message
  names the rule and the condition. "Goes on" means that control passes to the end of the statement unless the row says
  otherwise. The values that arithmetic gives, and the ranges past which it has none, are at the A.1 items (§7) and
  determinations the rows name.

  In the Editions column, "all" is 2002, 2014 and 2023. COBOL-85 has no exception checking; its size errors are at A.1 item 70
  (§7), and its subscripts out of range have the outcome of the rows of EC-BOUND-SUBSCRIPT.

  | Exception-name | Editions | Unchecked | How, and the receiving operands |
  | --- | --- | --- | --- |
  | EC-ARGUMENT-FUNCTION | all | goes on, except without an argument | The function returns the value of A.1 item 90 (§7). An ALL subscript that selects no occurrence gives the function no argument, and the run unit **ends** (section 4, "a table(ALL) intrinsic argument that ranges over NO occurrence"). |
  | EC-BOUND-ODO | all | goes on | The table has the number of occurrences the DEPENDING ON item holds, limited to 0 through the maximum. The DEPENDING ON item keeps its value. A receiving group that holds the item is used at its maximum length, as with a valid value (D-ODO-RECEIVING), and the item takes what is stored. |
  | EC-BOUND-PTR | all | **ends** | A based item whose address is not the address of allocated storage is not read or stored. A description wider than the storage at a valid address is no fault of itself: only a reference that takes a position past the end of that storage is not performed. |
  | EC-BOUND-REF-MOD | all | **ends** | Section 4, "an unchecked out-of-range reference modification ends the run unit". |
  | EC-BOUND-SUBSCRIPT: a value that is not an integer | all | goes on | The fraction is dropped, and the integer is the occurrence number. |
  | EC-BOUND-SUBSCRIPT: a dynamic-capacity table | 2014, 2023 | goes on | A sending operand has the value of a new occurrence. A store past the capacity is no error and makes the table larger, up to the limit of EC-BOUND-TABLE-LIMIT. An argument passed BY REFERENCE past the capacity makes the table larger, whether or not the activated element stores into it. A store at 0 or below is lost, and an argument passed BY REFERENCE from there is an area of the value of a new occurrence that no item of the activating element shares. |
  | EC-BOUND-SUBSCRIPT: every other table | all | goes on | The reference selects no occurrence and names no storage, whatever its other subscripts are and however the record is described or used. A store is lost, and no other item is read or changed. A sending operand has no content: a MOVE of it gives spaces, a numeric item counts as zero, a boolean item as zeros and a pointer as NULL. `ADDRESS OF` such an item is NULL, reference-modified or not. An item of a dynamic-capacity table inside such an occurrence has the value of a new occurrence. An argument passed BY REFERENCE is an area of the empty value that no item of the activating element shares. A reference modification of an item that has no character **ends** the run unit, as for EC-BOUND-REF-MOD. The bound of an OCCURS DEPENDING table is its maximum: an occurrence above the current number and not above the maximum is read and stored. A program that uses a table of one occurrence to reach what follows the table does not work: it needs the real bound of the table, or an OCCURS DEPENDING ON clause. |
  | EC-BOUND-TABLE-LIMIT | 2014, 2023 | goes on | The capacity does not change, and a store into the occurrence is lost. The limit is at A.1 item 60 (§7). |
  | EC-DATA-INCOMPATIBLE | all | goes on | The content is converted as D-INCOMPATIBLE-FIXED and D-INCOMPATIBLE-DYNAMIC say; a floating-point numeric-edited sending operand: D-FLOAT-EDITED-RECEIVER; a signaling NaN or an invalid operation over infinities in standard-decimal arithmetic, which gives a quiet NaN: D-FLOAT-TO-SDIDI. |
  | EC-DATA-NOT-FINITE | 2014, 2023 | goes on | The infinity or the NaN is the value sent. A floating-point receiver holds it, and a fixed-point receiver holds 0 (A.1 item 70, §7); a floating-point numeric-edited one: D-FLOAT-EDITED-RECEIVER. Under standard-decimal arithmetic: D-FLOAT-TO-SDIDI. |
  | EC-DATA-OVERFLOW | 2014, 2023 | goes on | The floating-point receiver holds an infinity with the sign of the value (D-FLOAT-EC-DATA; A.1 item 81, §7), and a floating-point numeric-edited receiver the image farthest from zero (D-FLOAT-EDITED-RECEIVER). |
  | EC-DATA-PTR-NULL | all | **ends**, except in SET | A based item whose address is NULL is not read, stored or passed to a CALL. `SET pointer UP BY` or `DOWN BY` of a pointer that holds NULL references no storage: it goes on, and the pointer keeps NULL. |
  | EC-EXTERNAL-DATA-MISMATCH | 2023 | goes on | Between elements compiled apart, the activation proceeds. In one compilation group the difference is refused (A.1 item 69, §7). |
  | EC-EXTERNAL-FILE-MISMATCH | 2023 | goes on | Between elements compiled apart, the activation proceeds, and both elements use the one file connector as the first described it. In one compilation group the difference is refused (A.1 item 69, §7). |
  | EC-EXTERNAL-FORMAT-CONFLICT | 2023 | goes on | The activation proceeds, and each element sees the one storage area through its own description. The area is as wide as the widest description: the first reference through a wider one adds the positions the area lacks, with that description's initial content. |
  | EC-FLOW-APPLY-COMMIT | 2023 | goes on | The activation proceeds with the APPLY COMMIT clause inactive, and a SET or ALLOCATE statement gives the based item its new address (section 5, A.4.3). |
  | EC-FLOW-COMMIT | 2023 | goes on | The COMMIT is not executed (section 5, A.4.3). |
  | EC-FLOW-GLOBAL-EXIT | all | goes on | The EXIT returns to the activating element. No rule sets the condition at 2023 (D-GLOBAL-EXIT). |
  | EC-FLOW-GLOBAL-GOBACK | all | goes on | The GOBACK returns to the activating element. |
  | EC-FLOW-RELEASE | all | goes on | The record is not released, and standard error says so (D-LOST-RECORDS). Within an executing sort or merge: D-SMA (c). |
  | EC-FLOW-REPORT | all | goes on | The GENERATE, INITIATE or TERMINATE is not executed, and the report does not change. |
  | EC-FLOW-RETURN | all | goes on | The at end condition: the AT END phrase is executed. |
  | EC-FLOW-ROLLBACK | 2023 | goes on | The ROLLBACK is not executed (section 5, A.4.3). |
  | EC-FLOW-SEARCH | 2014, 2023 | goes on | The SET is not executed: the capacity does not change, and the SEARCH goes on. |
  | EC-FLOW-USE | all | goes on | The active USE procedure is not entered again. The statement inside it that met the condition ends with its I-O status stored, and the USE procedure goes on after it. |
  | EC-FUNCTION-ARG-OMITTED | 2023 | goes on | As EC-PROGRAM-ARG-OMITTED. |
  | EC-FUNCTION-NOT-FOUND | 2014, 2023 | **ends**, except in ADDRESS OF | A function-identifier has no function to activate. `ADDRESS OF FUNCTION` goes on, and its value is NULL (D-ADDRNF). |
  | EC-FUNCTION-PTR-INVALID | 2014, 2023 | goes on | The SET is ended, and no receiving pointer changes. A parameter whose argument is such a function-pointer, BY CONTENT or BY VALUE, holds NULL (D-ADDRNF). |
  | EC-FUNCTION-PTR-NULL | 2014, 2023 | **ends** | There is no function to activate. |
  | EC-I-O-LINAGE | all | by the I-O status | The OPEN or WRITE has I-O status 90 (A.1 item 110, §7) and the action of EC-I-O-LOGIC-ERROR. |
  | EC-I-O-LOGIC-ERROR, EC-I-O-PERMANENT-ERROR | all | by the I-O status | Goes on if the file has a FILE STATUS clause or a USE procedure applies, with the status stored; otherwise **ends** (A.1 item 103, §7). |
  | EC-I-O-RECORD-CONTENT | 2023 | by the I-O status | Status 71, with the action of EC-I-O-LOGIC-ERROR. The record is not written. |
  | EC-LOCALE-INCOMPATIBLE | all | goes on | The comparison gives the answer of section 4, LOCALE. |
  | EC-LOCALE-INVALID, EC-LOCALE-MISSING | all | goes on | The root locale's content stands in (section 4, LOCALE; D-KEY-LOCALE for a collating sequence; A.1 item 119, §7). |
  | EC-LOCALE-INVALID-PTR | all | goes on | The SET is not executed, and the current locale does not change. |
  | EC-LOCALE-SIZE | all | goes on | The edited value loses its leftmost characters. |
  | EC-OO-ARG-OMITTED | 2014, 2023 | goes on | As EC-PROGRAM-ARG-OMITTED. |
  | EC-OO-CONFORMANCE | all | **ends**, except for ONLY | An object of another class cannot be held by the reference of the object-view. An object of a subclass, which fails only the ONLY phrase, is viewed, and execution goes on. |
  | EC-OO-EXCEPTION | all | goes on | No exception object is raised (D-OO-EXCEPTION-PROPAGATED), and the activating statement completes. |
  | EC-OO-METHOD | all | **ends** | There is no method to execute (A.1 item 102, §7). |
  | EC-OO-NULL | all | **ends** | There is no object. |
  | EC-OO-RESOURCE | all | goes on | The object reference holds NULL. |
  | EC-OO-UNIVERSAL | all | **ends** | The method is not executed: an argument or a receiver that does not conform has no form in which it can cross. |
  | EC-ORDER-NOT-SUPPORTED | all | goes on | `FUNCTION STANDARD-COMPARE` returns `=`, whatever its operands are (section 4, LOCALE). The tables and levels it has are at A.1 item 42 (§7). |
  | EC-PROGRAM-ARG-MISMATCH | all | goes on | The call proceeds (section 4, the determination on a RETURNING result that does not conform). |
  | EC-PROGRAM-ARG-OMITTED | all | goes on | The parameter reads as spaces, zero or NULL by its class. A store into it reaches no argument, and `IS OMITTED` stays true. `ADDRESS OF` it and its use in an intrinsic function: D-OMITTED-ADDRESS and D-OMITTED-INTRINSIC. |
  | EC-PROGRAM-CANCEL-ACTIVE | all | **ends** | The program is not canceled (A.1 item 18, §7). |
  | EC-PROGRAM-NOT-FOUND, EC-PROGRAM-PTR-NULL, EC-PROGRAM-RECURSIVE-CALL, EC-PROGRAM-RESOURCES | all | **ends**, unless ON EXCEPTION | The program is not called. A CALL with an ON EXCEPTION or ON OVERFLOW phrase executes that phrase, checked or not (A.1 items 14, 16 and 17, §7). `ADDRESS OF PROGRAM` of a program that is not found goes on, and its value is NULL (D-ADDRNF). |
  | EC-RAISING-NOT-SPECIFIED | all | goes on | Nothing is raised in the activating element, and execution goes on after the activating statement. |
  | EC-RANGE-INDEX | all | goes on | The index does not change. The range is at A.1 item 128 (§7). |
  | EC-RANGE-INSPECT-SIZE | all | goes on | REPLACING ALL, LEADING or FIRST with operands of unequal size replaces nothing. REPLACING CHARACTERS BY uses the first character. CONVERTING converts the characters up to the length of the shorter operand. |
  | EC-RANGE-PERFORM-VARYING | all | goes on | The index takes the value of the FROM operand of the VARYING or the AFTER phrase. |
  | EC-RANGE-PTR, EC-SIZE-ADDRESS | all | goes on | The pointer does not change (A.1 item 216, §7). |
  | EC-REPORT-ACTIVE, EC-REPORT-FILE-MODE, EC-REPORT-INACTIVE | all | goes on | The statement is not executed, and the report does not change. |
  | EC-REPORT-SUM-SIZE | all | goes on | The printable item is spaces (D-RW-NEXT-GROUP-SUM-SIZE-CONTROL). |
  | EC-REPORT-VARYING, EC-VALIDATE-VARYING | all | goes on | The counter takes the integer part of the expression. |
  | EC-SIZE-ZERO-DIVIDE, EC-SIZE-EXPONENTIATION | all | **ends**, except with a phrase | There is no value to store or to compare. A statement with an ON SIZE ERROR or a NOT ON SIZE ERROR phrase goes on, and its receivers do not change (A.1 item 70, §7). |
  | EC-SIZE-OVERFLOW, EC-SIZE-UNDERFLOW | all | goes on in binary64, else **ends**, except with a phrase | An operation that A.1 item 123 (§7) evaluates in binary64 has the ISO/IEC 60559 result, an infinity or zero, and execution goes on with it. Every other operation, and a function, has no value past its range (A.1 item 179, §7), and the run unit **ends**. A statement with either SIZE ERROR phrase goes on, and its receivers do not change (A.1 item 70, §7). |
  | EC-SIZE-TRUNCATION: an intermediate value, under INTERMEDIATE ROUNDING IS PROHIBITED | 2014, 2023 | **ends**, except with a phrase | "The results of the operation are undefined" (§2023:11.9.11.2 GR3d, §2014:8.8.1.3.1.3.3, §2014:11.9.9.2 GR4d), so there is no value to store or to compare, and a ROUNDED MODE phrase of the receiver changes nothing. A statement with an ON SIZE ERROR or a NOT ON SIZE ERROR phrase goes on, and its receivers do not change. |
  | EC-SIZE-TRUNCATION: every other value | all | goes on | The receiver takes the part of the result it can hold, as A.1 item 70 (§7) says for its usage, a floating-point one included; a floating-point numeric-edited receiver: D-FLOAT-EDITED-RECEIVER; a result nearer to zero than the receiver permits: D-FLOAT-UNDERFLOW. Under ROUNDED MODE IS PROHIBITED a receiver that cannot represent the result does not change; an unsigned receiver takes the absolute value of a negative result. |
  | EC-SORT-MERGE-ACTIVE | all | goes on | A nested SORT or MERGE is executed. A misplaced RELEASE or RETURN is as EC-FLOW-RELEASE and EC-FLOW-RETURN (D-SMA). |
  | EC-SORT-MERGE-FILE-OPEN | all | by the I-O status | The implicit OPEN has I-O status 41, and then the row of EC-I-O-LOGIC-ERROR applies (D-SMA (c)). |
  | EC-SORT-MERGE-RELEASE | all | goes on | The record is released, cut or filled with spaces to the size the DEPENDING ON item gives (D-SMA (c)). |
  | EC-SORT-MERGE-RETURN | all | goes on | The at end condition again: the AT END phrase is executed. |
  | EC-SORT-MERGE-SEQUENCE | all | goes on | The MERGE takes the records in the order it meets them (D-SMA (c)). |

  The names EC-*-IMP are fatal (A.1 item 100, §7). A RAISE statement that names a fatal exception-name whose checking is not
  enabled ends the run unit: the statement has no other effect to go on with. A GOBACK or EXIT with a RAISING phrase returns,
  and the condition is raised in the activating element only if checking is enabled there.
  <!-- maintainers: Pinned by `conformance:wiseowl/cases/A@2014-Rules/2014-DOC-A_1-63-other-fatal` and the cases `2014-DOC-A_1-63-unchecked-*`
  and `2014-DOC-A_1-63-end-*` beside it, for an intermediate value by
  `conformance:wiseowl/cases/8.8.1.3.1.3@2014-Standard-intermediate-data-item/pb9105_prohibited_standard_ends` and
  `conformance:wiseowl/cases/11.9.11-INTERMEDIATE-ROUNDING/pb9105_prohibited_standard_decimal_ends`, for the names new at 2023 by
  `conformance:wiseowl/cases/A.1-Implementor-defined-language-element-list/doc_a1_70_unchecked_2023_names`, by
  `conformance:cases/8.4.3.5-Object-view/pb1425_object_view_unchecked`, and by the tests of the entries the table names. -->
