      *>--- conformance-case
      *> id: 2002-GR-14_6_7-p1
      *> rules: [2002-GR-14.6.7-p1, 2014-GR-14.7.7-p1,
      *>    2014-GR-14.7.7-p2, 2002-GR-14.6.7-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.6.7 p1 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 5.
          88 LOW-R VALUE 1 THROUGH 9.
       PROCEDURE DIVISION.
           IF LOW-R
               DISPLAY "LOW 5"
           ELSE
               DISPLAY "NOT LOW 5"
           END-IF
           MOVE 10 TO N
           IF LOW-R
               DISPLAY "LOW 10"
           ELSE
               DISPLAY "NOT LOW 10"
           END-IF
           EVALUATE N
               WHEN 1 THROUGH 9
                   DISPLAY "E1"
               WHEN 10 THROUGH 20
                   DISPLAY "E2"
               WHEN OTHER
                   DISPLAY "E3"
           END-EVALUATE
           STOP RUN.
