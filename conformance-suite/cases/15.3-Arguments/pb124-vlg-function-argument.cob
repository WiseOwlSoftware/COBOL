*>--- conformance-case
*> id: pb124-vlg-function-argument
*> rules: [AR-15.3-p3, 2014-AR-15.3-p3]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: pb124_vlg_function_argument_control
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:15.3 p3 (§2014:15.3 p3): "A variable-length group shall be
*> referenced as an argument to a function only when explicitly permitted
*> in the function definition." VG is one because a dynamic-length
*> elementary item is subordinate to it (§2023:8.5.1.12), and the rules of
*> UPPER-CASE (§2023:15.97.3) permit none. Fails in a compiler that looks
*> for a dynamic-capacity table only (kb/Work PB124).
IDENTIFICATION DIVISION.
PROGRAM-ID. VLGARGF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 VG.
    05 VF PIC X(2) VALUE "ab".
    05 VD PIC X DYNAMIC LENGTH.
01 FG.
    05 FF PIC X(2) VALUE "ab".
    05 FL PIC X VALUE "c".
01 R PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION UPPER-CASE(VG) TO R *> <<
    DISPLAY R
    STOP RUN.
