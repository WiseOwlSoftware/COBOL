      *>--- conformance-case
      *> id: 2002-GR-8_8_2-8
      *> rules: [2002-GR-8.8.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 GR8 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: 8.8.2 GR7/GR8:
      *> 0001 B-OR 11 is taken as 0001 B-OR 1100, giving a 4-position
      *> result 1101. The value is right, but the test DISPLAYs BR, a
      *> boolean item; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BA PIC 1(4) USAGE DISPLAY VALUE B"0001".
       01  BS PIC 1(2) USAGE DISPLAY VALUE B"11".
       01  BR PIC 1(4) USAGE DISPLAY VALUE B"0000".
       01  BL PIC 1(6) USAGE DISPLAY VALUE B"000000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE BR = BA B-OR BS
           IF BR = B"1101"
               DISPLAY "BR=1101"
           ELSE
               DISPLAY "BR WRONG"
           END-IF
           COMPUTE BL = BS B-OR BA
           IF BL = B"110100"
               DISPLAY "BL=110100"
           ELSE
               DISPLAY "BL WRONG"
           END-IF
           STOP RUN.
