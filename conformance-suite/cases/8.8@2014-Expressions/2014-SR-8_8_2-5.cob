      *>--- conformance-case
      *> id: 2014-SR-8_8_2-5
      *> rules: [2014-SR-8.8.2-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.2 SR5 (Expressions). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r7 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BT5P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       PROCEDURE DIVISION.
      *> ( followed by (, ) followed by ), ( followed by B-NOT.
      *> (1100 B-XOR 1010) = 0110, B-AND 1010 = 0010.
           COMPUTE BR = ((B1 B-XOR B2) B-AND B2)
           IF BR = B"0010" DISPLAY "P1 OK" ELSE DISPLAY "P1 BAD".
      *> 1100 B-AND (B-NOT 1010) = 1100 B-AND 0101 = 0100.
           COMPUTE BR = (B1) B-AND (B-NOT (B2))
           IF BR = B"0100" DISPLAY "P2 OK" ELSE DISPLAY "P2 BAD".
           STOP RUN.
