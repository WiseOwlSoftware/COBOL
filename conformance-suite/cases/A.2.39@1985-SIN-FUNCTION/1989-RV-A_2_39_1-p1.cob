      *>--- conformance-case
      *> id: 1989-RV-A_2_39_1-p1
      *> rules: [1989-RV-A.2.39.1-p1, 1989-FMT-A.2.39.2]
      *> accept: [85, 2002]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> Also the accepted witness of §1989:A.2.39.2, the general format
      *> FUNCTION SIN ( argument-1 ): each reference below writes that
      *> form (kb/Work PB5740).
      *> §1989:A.2.39.1 p1 (THE SIN FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21SIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION SIN(0).
           IF NOT (R = 0)
               DISPLAY "BAD SIN1" MOVE 1 TO E.
           COMPUTE R ROUNDED = FUNCTION SIN(1.5707963268).
           IF NOT (R = 1)
               DISPLAY "BAD SIN2" MOVE 1 TO E.
           COMPUTE R = FUNCTION SIN(0.5).
           IF NOT (R >= 0.479425 AND R < 0.479427)
               DISPLAY "BAD SIN3" MOVE 1 TO E.
           COMPUTE W = FUNCTION SIN(0) + 0.
           IF E = 0 DISPLAY "S21SIN OK" ELSE DISPLAY "S21SIN FAIL".
           STOP RUN.
