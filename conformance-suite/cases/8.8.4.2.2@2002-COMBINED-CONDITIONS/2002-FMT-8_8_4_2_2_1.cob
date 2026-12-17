      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_2_2_1
      *> rules: [2002-FMT-8.8.4.2.2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.2.2.1 (Combined conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           IF A = 1 AND B = 2
               DISPLAY "AND-TRUE"
           ELSE
               DISPLAY "AND-FALSE"
           END-IF
           IF A = 1 AND B = 3
               DISPLAY "AND2-TRUE"
           ELSE
               DISPLAY "AND2-FALSE"
           END-IF
           IF A = 3 OR B = 2
               DISPLAY "OR-TRUE"
           ELSE
               DISPLAY "OR-FALSE"
           END-IF
           IF A = 3 OR B = 4 OR A = 5
               DISPLAY "OR2-TRUE"
           ELSE
               DISPLAY "OR2-FALSE"
           END-IF
           STOP RUN.
