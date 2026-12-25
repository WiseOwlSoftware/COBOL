      *>--- conformance-case
      *> id: 2002-GR-14_6_4-5
      *> rules: [2002-GR-14.6.4-5, 2014-GR-14.7.4-1, 2002-GR-14.6.4-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.6.4 GR5 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE 0.
       01 B PIC S9(3) VALUE 0.
       01 R PIC 9(5) VALUE 7.
       01  R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = A ** B
               ON SIZE ERROR
                   DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR
                   DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
