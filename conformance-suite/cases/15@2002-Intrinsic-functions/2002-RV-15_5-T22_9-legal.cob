      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_9-legal
      *> rules: [2002-RV-15.5-T22.9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 9 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N.
       01 N2 PIC N.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR-NATIONAL(1) TO N1
           MOVE FUNCTION CHAR-NATIONAL(2) TO N2
           IF N1 < N2
               DISPLAY "ORDER OK"
           ELSE
               DISPLAY "ORDER BAD"
           END-IF
           IF N1 = FUNCTION CHAR-NATIONAL(1)
               DISPLAY "SAME OK"
           ELSE
               DISPLAY "SAME BAD"
           END-IF
           IF N2 NOT = N1
               DISPLAY "DIFF OK"
           ELSE
               DISPLAY "DIFF BAD"
           END-IF
           STOP RUN.
