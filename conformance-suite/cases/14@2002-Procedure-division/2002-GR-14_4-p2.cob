      *>--- conformance-case
      *> id: 2002-GR-14_4-p2
      *> rules: [2002-GR-14.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4 p2 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDSTMT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNCONDITIONAL"
           IF WS-N > 3
               DISPLAY "CONDITION TRUE"
           END-IF
           IF WS-N < 3
               DISPLAY "NOT SHOWN"
           END-IF
           DISPLAY "END"
           STOP RUN.
