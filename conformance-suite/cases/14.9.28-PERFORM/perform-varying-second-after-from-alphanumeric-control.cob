*>--- conformance-case
*> id: perform-varying-second-after-from-alphanumeric-control
*> rules: [SR-14.9.28.3-2, 2014-SR-14.9.27.2-2, 2002-SR-14.8.27.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of perform-varying-second-after-from-alphanumeric: the FROM phrase of the second AFTER phrase has a
*> numeric item. P1 is executed for two values of each of three items, 8 times.
IDENTIFICATION DIVISION.
PROGRAM-ID. PFVSA2C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
01 J PIC 9 VALUE 0.
01 K PIC 9 VALUE 0.
01 M PIC 9 VALUE 1.
01 X PIC X VALUE "1".
01 C PIC 9 VALUE 0.
01 C-E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM P1 VARYING N FROM M BY 1 UNTIL N > 2 AFTER J FROM M BY 1 UNTIL J > 2 AFTER K FROM M BY 1 UNTIL K > 2
    MOVE C TO C-E
    DISPLAY C-E
    STOP RUN.
P1.
    ADD 1 TO C.
