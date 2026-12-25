      *>--- conformance-case
      *> id: logical_operators_and_or_not_2023
      *> rules: [SR-8.7.6-p1, GR-8.8.4.9-T1.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.7.6: the logical operators AND, OR and NOT; the
      *> DISPLAY lines of its .out are the truth values they give.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGOPSX3.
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
