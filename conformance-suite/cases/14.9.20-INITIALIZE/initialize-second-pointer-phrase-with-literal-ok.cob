*>--- conformance-case
*> id: initialize-second-pointer-phrase-with-literal-ok
*> rules: [2002-SR-14.8.19.2-2, 2014-SR-14.9.19.2-2,
*>    SR-14.9.20.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of initialize-second-pointer-phrase-with-literal:
*> both phrases have identifier-2, and each receiver takes the
*> address of the phrase of its category.
IDENTIFICATION DIVISION.
PROGRAM-ID. INIPP2LC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  X  PIC X.
01  P1 USAGE POINTER.
01  P2 USAGE POINTER.
01  R1 USAGE PROGRAM-POINTER.
01  R2 USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN-P.
    SET P2 TO ADDRESS OF X
    SET R2 TO ADDRESS OF PROGRAM "INIPP2LC"
    INITIALIZE P1 R1 REPLACING DATA-POINTER DATA BY P2 PROGRAM-POINTER DATA BY R2
    IF P1 = P2 AND P1 NOT = NULL
        DISPLAY "DATA-POINTER"
    END-IF
    IF R1 = R2 AND R1 NOT = NULL
        DISPLAY "PROGRAM-POINTER"
    END-IF
    STOP RUN.
END PROGRAM INIPP2LC.
