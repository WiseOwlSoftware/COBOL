      *>--- conformance-case
      *> id: 2002-GR-8_8_4_2_4_3-2
      *> rules: [2002-GR-8.8.4.2.4.3-2, 2002-GR-8.8.4.2.4.3-1,
      *>    2014-GR-8.8.4.2.4.3-1, GR-8.8.4.12.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.2.4.3 GR2 (Abbreviated combined relation
      *> conditions). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOTABB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 1.
       01 C PIC 9 VALUE 2.
       01 D PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           IF A NOT EQUAL B OR C
               DISPLAY "B1 TRUE"
           ELSE
               DISPLAY "B1 FALSE"
           END-IF
           MOVE 1 TO C
           IF NOT A = B OR C
               DISPLAY "C1 TRUE"
           ELSE
               DISPLAY "C1 FALSE"
           END-IF
           MOVE 5 TO A
           MOVE 9 TO C
           IF A > B AND NOT < C OR D
               DISPLAY "T1 TRUE"
           ELSE
               DISPLAY "T1 FALSE"
           END-IF
           STOP RUN.
