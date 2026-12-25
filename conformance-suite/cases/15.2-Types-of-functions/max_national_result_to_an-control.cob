*>--- conformance-case
*> id: max_national_result_to_an-control
*> rules: [GR-15.2-3, 2014-GR-15.2-3, 2002-GR-15.1-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of max_national_result_to_an: the same program with a national receiving item.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGV54K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N1 PIC N(3) VALUE N"ABC".
01 W-X PIC N(6).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION MAX(W-N1 W-N1) TO W-X.
    IF W-X = N"ABC" DISPLAY "NATIONAL" ELSE DISPLAY "WRONG" END-IF.
    STOP RUN.
