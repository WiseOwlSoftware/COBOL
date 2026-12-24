      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_8-p1
      *> rules: [2002-GR-8.8.1.3.8-p1, 2014-GR-8.8.1.3.8-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.8 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UMINUS.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(3) VALUE 25.
       01 R  PIC S9(3).
       01 R2 PIC S9(3).
       01 D  PIC -9(3).
       PROCEDURE DIVISION.
           COMPUTE R = - A
           COMPUTE R2 = -1 * A
           MOVE R TO D
           DISPLAY D
           IF R = R2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           MOVE -7 TO A
           COMPUTE R = - A
           MOVE R TO D
           DISPLAY D
           STOP RUN.
