*>--- conformance-case
*> id: variable-length-group-as-argument
*> rules: [2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8, AR-15.3-p3,
*>    2014-AR-15.3-p3]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: variable_length_group_as_argument_control
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8 and §2014:8.4.2.2.2 SR8, a syntax rule: "Specific
*> rules governing the number, class, category, and type of argument-1 are
*> given for intrinsic functions in the definition of that intrinsic
*> function".
*> §2023:15.3 p3 (§2014:15.3 p3) is part of them: "A variable-length group
*> shall be referenced as an argument to a function only when explicitly
*> permitted in the function definition." The rules of UPPER-CASE
*> (§2023:15.97.3) permit none, and VG, which holds a dynamic-capacity
*> table, is one.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGVLGF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 VG.
    05 E OCCURS DYNAMIC TO 5 PIC X.
01 FG.
    05 E5 OCCURS 5 PIC X VALUE "a".
01 R PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION UPPER-CASE(VG) TO R *> <<
    DISPLAY R
    STOP RUN.
