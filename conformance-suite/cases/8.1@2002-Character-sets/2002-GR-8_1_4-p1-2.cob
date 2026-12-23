      *>--- conformance-case
      *> id: 2002-GR-8_1_4-p1-2
      *> rules: [2002-GR-8.1.4-p1, 2014-GR-8.1.4-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.4 p1 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NAT-REV.
       SPECIAL-NAMES.
           ALPHABET NAT-REV FOR NATIONAL IS N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N VALUE N"A".
       01 N2 PIC N VALUE N"B".
       01 X1 PIC X VALUE "A".
       01 X2 PIC X VALUE "B".
       PROCEDURE DIVISION.
           IF N1 > N2 DISPLAY "N A AFTER B" ELSE DISPLAY "N NOT" END-IF
           IF X1 > X2 DISPLAY "X A AFTER B" ELSE DISPLAY "X NOT" END-IF
           STOP RUN.
