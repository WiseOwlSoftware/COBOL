      *>--- conformance-case
      *> id: 2002-GR-8_8_4-p1
      *> rules: [2002-GR-8.8.4-p1, 2014-GR-8.8.4-p1, GR-8.8.4.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.8.4 p1 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       01 WS-B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           IF ((WS-A = 1))
               DISPLAY "T1"
           ELSE
               DISPLAY "F1"
           END-IF
           IF (((WS-A = 1) AND ((WS-B = 3))))
               DISPLAY "T2"
           ELSE
               DISPLAY "F2"
           END-IF
           IF NOT ((WS-A = 2)) OR (((WS-B = 9)))
               DISPLAY "T3"
           ELSE
               DISPLAY "F3"
           END-IF
           IF ((((WS-B = 2))) AND (NOT (WS-A = 1)))
               DISPLAY "T4"
           ELSE
               DISPLAY "F4"
           END-IF
           STOP RUN.
