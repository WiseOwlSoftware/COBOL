      *>--- conformance-case
      *> id: 2002-GR-8_7_6-p1
      *> rules: [2002-GR-8.7.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.6 p1 (Operators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGOPS.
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
           IF A = 2 OR B = 2
              DISPLAY "OR-TRUE"
           ELSE
              DISPLAY "OR-FALSE"
           END-IF
           IF A = 2 OR B = 3
              DISPLAY "OR2-TRUE"
           ELSE
              DISPLAY "OR2-FALSE"
           END-IF
           IF NOT A = 2
              DISPLAY "NOT-TRUE"
           ELSE
              DISPLAY "NOT-FALSE"
           END-IF
           IF NOT (A = 1 AND B = 2)
              DISPLAY "NOTAND-TRUE"
           ELSE
              DISPLAY "NOTAND-FALSE"
           END-IF
           IF A = 1 OR A = 2 AND B = 3
              DISPLAY "PREC-TRUE"
           ELSE
              DISPLAY "PREC-FALSE"
           END-IF
           STOP RUN.
