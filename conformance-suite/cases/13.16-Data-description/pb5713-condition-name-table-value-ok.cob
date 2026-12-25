*>--- conformance-case
*> id: pb5713-condition-name-table-value-ok
*> rules: [FMT-13.16.2, SR-13.16.3-24, 2014-SR-13.18.63.2-10,
*>    2002-SR-13.16.61.2-9, 2002-FMT-13.16.61.1, 2014-FMT-13.18.63.1, FMT-13.18.63.2]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb5713-condition-name-table-value: the same program
      *> without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C2618A0BCE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 H.
   05 B PIC 9 OCCURS 2 VALUE 2.
      88 B-TWO VALUES 2.
PROCEDURE DIVISION.
    IF B-TWO (1) DISPLAY "B IS TWO" END-IF
    SET B-TWO (1) TO TRUE
    DISPLAY "DONE"
    STOP RUN.
