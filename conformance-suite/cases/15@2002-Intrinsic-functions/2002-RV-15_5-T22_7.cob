      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_7
      *> rules: [2002-RV-15.5-T22.7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 7 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A5   PIC X(5).
       01  A10  PIC X(10).
       01  N    PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION BYTE-LENGTH(A5) TO N
           IF N > 0
               DISPLAY "POSITIVE"
           ELSE
               DISPLAY "NOT POSITIVE"
           END-IF
           IF FUNCTION BYTE-LENGTH(A10) =
              2 * FUNCTION BYTE-LENGTH(A5)
               DISPLAY "DOUBLE"
           ELSE
               DISPLAY "NOT DOUBLE"
           END-IF
           STOP RUN.
