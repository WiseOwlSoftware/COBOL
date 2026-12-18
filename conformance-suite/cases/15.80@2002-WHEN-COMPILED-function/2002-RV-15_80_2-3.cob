      *>--- conformance-case
      *> id: 2002-RV-15_80_2-3
      *> rules: [2002-RV-15.80.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.80.2 RV3 (WHEN-COMPILED function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WC1 PIC X(21).
       01 WC2 PIC X(21).
       01 I   PIC 9(7) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION WHEN-COMPILED TO WC1
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2000000
               CONTINUE
           END-PERFORM
           MOVE FUNCTION WHEN-COMPILED TO WC2
           IF WC1 = WC2
               DISPLAY "SAME COMPILE TIME"
           ELSE
               DISPLAY "DIFFERENT COMPILE TIME"
           END-IF
           IF FUNCTION WHEN-COMPILED = WC1
               DISPLAY "STABLE"
           ELSE
               DISPLAY "UNSTABLE"
           END-IF
           STOP RUN.
