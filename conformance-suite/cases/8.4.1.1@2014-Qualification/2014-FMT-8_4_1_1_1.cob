      *>--- conformance-case
      *> id: 2014-FMT-8_4_1_1_1
      *> rules: [2014-FMT-8.4.1.1.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.1.1.1 (Qualification). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "qia.dat".
           SELECT FB ASSIGN TO "qib.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 RA.
          05 TAB PIC 9 OCCURS 3 INDEXED BY IX.
       FD FB.
       01 RB.
          05 TAB PIC 9 OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       P-1.
           SET IX OF FA TO 2.
           SET IX IN TAB IN FB TO 3.
           IF IX IN FA = 2 AND IX OF RB OF FB = 3
               DISPLAY "IX OK" ELSE DISPLAY "IX BAD".
           STOP RUN.
