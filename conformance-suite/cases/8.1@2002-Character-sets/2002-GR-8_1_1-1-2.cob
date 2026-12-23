      *>--- conformance-case
      *> id: 2002-GR-8_1_1-1-2
      *> rules: [2002-GR-8.1.1-1, 2014-GR-8.1.1-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 GR1 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2002 8.1.1 GR1: every character of the alphanumeric coded
      *> character set takes the same number of bytes, including
      *> characters outside ASCII; fixed at compile time (BYTE-LENGTH of
      *> a fixed-size item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANBYTES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(1) VALUE "A".
       01 E PIC X(1) VALUE "é".
       01 P PIC X(4) VALUE "Aé@z".
       01 N1 PIC 9(4).
       01 N2 PIC 9(4).
       01 N3 PIC 9(4).
       01 R PIC Z(3)9.
       PROCEDURE DIVISION.
           COMPUTE N1 = FUNCTION BYTE-LENGTH("A")
           COMPUTE N2 = FUNCTION BYTE-LENGTH("é")
           COMPUTE N3 = FUNCTION BYTE-LENGTH("Aé@z")
           IF N1 = N2 DISPLAY "SAME" ELSE DISPLAY "DIFF" END-IF
           MOVE N3 TO R DISPLAY R
           COMPUTE N1 = FUNCTION BYTE-LENGTH(A)
           COMPUTE N2 = FUNCTION BYTE-LENGTH(E)
           COMPUTE N3 = FUNCTION BYTE-LENGTH(P)
           IF N1 = N2 DISPLAY "SAME" ELSE DISPLAY "DIFF" END-IF
           MOVE N3 TO R DISPLAY R
           STOP RUN.
