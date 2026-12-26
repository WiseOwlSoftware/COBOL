      *>--- conformance-case
      *> id: SR-13_18_60_3-9
      *> rules: [SR-13.18.60.3-9, 2014-SR-13.18.60.2-9,
      *>    2014-GR-13.18.60.3-22]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR9 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 X  PIC X(4) VALUE "ABCD".
       01 Y  PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
           SET P1 TO ADDRESS OF X
           SET P2 TO P1
           IF P1 = P2
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           SET P2 TO ADDRESS OF Y
           IF P1 NOT = P2
              DISPLAY "DIFFERENT"
           ELSE
              DISPLAY "SAME"
           END-IF
           INITIALIZE P1
           IF P1 = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
