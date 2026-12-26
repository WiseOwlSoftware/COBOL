      *>--- conformance-case
      *> id: SR-13_18_60_3-9
      *> rules: [SR-13.18.60.3-9, 2014-SR-13.18.60.2-9,
      *>    2014-GR-13.18.60.3-22, GR-13.18.60.4-23,
      *>    2002-GR-13.16.58.3-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR9 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:13.16.58.3 GR15, §2023:13.18.60.4 GR23: a data item of
      *> usage POINTER "may contain the address of a data item". P1 and
      *> P2 are not restricted to a type. They are equal with the
      *> address of X in both, and different when P2 has that of Y.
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
