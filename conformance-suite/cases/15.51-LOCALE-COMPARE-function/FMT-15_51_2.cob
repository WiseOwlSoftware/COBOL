      *>--- conformance-case
      *> id: FMT-15_51_2
      *> rules: [FMT-15.51.2, RV-15.51.1-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.51.2 (LOCALE-COMPARE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(5) VALUE "HELLO".
       01 A2 PIC X(5) VALUE "HELLO".
       01 R  PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE (A1 A2) TO R
           DISPLAY "[" R "]"
           IF FUNCTION LOCALE-COMPARE (A1 A2) = "="
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
