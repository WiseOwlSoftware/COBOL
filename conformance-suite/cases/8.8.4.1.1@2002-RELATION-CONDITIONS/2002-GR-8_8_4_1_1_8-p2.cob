      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_8-p2
      *> rules: [2002-GR-8.8.4.1.1.8-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.8 p2 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC X(3) VALUE "ABC".
       01 N-ITEM PIC N(3) VALUE N"ABC".
       01 N-BIG PIC N(3) VALUE N"ABD".
       PROCEDURE DIVISION.
           IF A-ITEM = N-ITEM
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF A-ITEM < N-BIG
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           STOP RUN.
