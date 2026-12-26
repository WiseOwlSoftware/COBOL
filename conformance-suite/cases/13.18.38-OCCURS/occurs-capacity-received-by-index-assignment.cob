*>--- conformance-case
*> id: occurs-capacity-received-by-index-assignment
*> rules: [SR-13.18.38.3-32, 2014-SR-13.18.38.2-32]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: occurs-capacity-received-by-index-assignment-control
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2023:13.18.38.3 SR32 and §2014:13.18.38.2 SR32: "Data-name-3 shall not be referenced as a receiving item, except as
*> the operand of a variable-table format SET statement." The SET statement of the marked line is of the index-assignment
*> format (§2023:14.9.39.2, format 1): it has two receiving items and the value of an index-name. N may be one; the
*> capacity item C is not allowed there, though it is an integer item.
*> A compiler that takes the exception for every SET statement accepts the line.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2CAPX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R.
   05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 9 INDEXED BY IX.
01 N PIC 9.
PROCEDURE DIVISION.
MAIN-PARA.
    SET IX TO 3
    SET N C TO IX *> <<
    DISPLAY "OK"
    STOP RUN.
