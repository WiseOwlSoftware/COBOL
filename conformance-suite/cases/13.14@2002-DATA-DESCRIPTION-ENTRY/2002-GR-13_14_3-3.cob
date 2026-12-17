      *>--- conformance-case
      *> id: 2002-GR-13_14_3-3
      *> rules: [2002-GR-13.14.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.3 GR3 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNDNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC 99 VALUE 5.
           88  LOW-CODE VALUE 1 THRU 9.
           88  SPECIAL-CODE VALUES 10 20 30.
       PROCEDURE DIVISION.
           IF LOW-CODE
               DISPLAY "LOW"
           ELSE
               DISPLAY "NOT LOW"
           END-IF
           MOVE 20 TO WS-CODE
           IF SPECIAL-CODE
               DISPLAY "SPECIAL"
           ELSE
               DISPLAY "NOT SPECIAL"
           END-IF
           IF LOW-CODE
               DISPLAY "LOW"
           ELSE
               DISPLAY "NOT LOW"
           END-IF
           STOP RUN.
