*>--- conformance-case
*> id: pb124_vlg_function_argument_control
*> rules: [AR-15.3-p3, 2014-AR-15.3-p3]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*>---
*> The control of pb124-vlg-function-argument: the marked line names the
*> group FG, whose items are all of fixed length.
IDENTIFICATION DIVISION.
PROGRAM-ID. VLGARGC.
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
    MOVE FUNCTION UPPER-CASE(FG) TO R *> <<
    DISPLAY R
    STOP RUN.
