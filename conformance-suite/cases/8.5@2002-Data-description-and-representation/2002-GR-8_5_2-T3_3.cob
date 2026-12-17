      *>--- conformance-case
      *> id: 2002-GR-8_5_2-T3_3
      *> rules: [2002-GR-8.5.2-T3.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 Table 3 row 3 (Data description and
      *> representation). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAGS PIC 1(4) VALUE B"1010".
       01 FLAGS2 PIC 1(4).
       PROCEDURE DIVISION.
           MOVE FLAGS TO FLAGS2
           IF FLAGS2 IS BOOLEAN
               DISPLAY "BOOLEAN"
           ELSE
               DISPLAY "NOT BOOLEAN"
           END-IF
           DISPLAY FLAGS2
           STOP RUN.
