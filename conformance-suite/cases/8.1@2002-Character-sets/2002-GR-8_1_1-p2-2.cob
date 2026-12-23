      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p2-2
      *> rules: [2002-GR-8.1.1-p2, 2014-GR-8.1.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p2 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Literals may contain any characters of the source coded
      *> character set the implementor allows; this implementor
      *> allows all of these, so they are held unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITCHARS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(14) VALUE "@#!?~[]{}%^\|`".
       01 W2 PIC X(3) VALUE "aéz".
       01 W3 PIC N(3) VALUE N"aéz".
       01 W4 PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY W1
           IF W1 = "@#!?~[]{}%^\|`" DISPLAY "EQ1" ELSE DISPLAY "NE1"
           END-IF
           DISPLAY W2
           MOVE FUNCTION DISPLAY-OF(W3) TO W4
           DISPLAY W4
           STOP RUN.
