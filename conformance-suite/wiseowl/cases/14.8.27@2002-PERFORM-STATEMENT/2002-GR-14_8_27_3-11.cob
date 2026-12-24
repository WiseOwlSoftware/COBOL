*>--- conformance-case
*> id: 2002-GR-14_8_27_3-11
*> rules: [2002-GR-14.8.27.3-11]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.27.3 GR11: "The results of executing the following sequence of PERFORM statements are undefined". WiseOwl
*> COBOL's choice: a PERFORM returns only at the exit of its own range, so when the second PERFORM passes through the
*> exit of the first, control goes on to the next paragraph, and the first returns when its own exit is reached after
*> the second has ended. The row is ruled implementor-only (conformance-suite/implementor-only.json); this test pins the
*> choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. PRFCROSS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-N PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-PARA.
    PERFORM PARA-A THRU PARA-B
    DISPLAY "MAIN"
    STOP RUN.
PARA-A.
    ADD 1 TO WS-N
    IF WS-N > 2 DISPLAY "LIMIT" STOP RUN END-IF
    DISPLAY "A"
    IF WS-N = 1 PERFORM PARA-B THRU PARA-C DISPLAY "A-END" END-IF.
PARA-B.
    DISPLAY "B".
PARA-C.
    DISPLAY "C".
