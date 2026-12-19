      *>--- conformance-case
      *> id: 2002-GR-12_2_5_3-6
      *> rules: [2002-GR-12.2.5.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.5.3 GR6 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR6:
      *> without CHARACTER CLASSIFICATION, classification is that of the
      *> runtime coded character set; 'xyz' is ALPHABETIC-LOWER,
      *> UPPER-CASE gives XYZ; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CLSDEF2.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 OBJECT-COMPUTER. SUITE-COMPUTER.
000600 DATA DIVISION.
000700 WORKING-STORAGE SECTION.
000800 01 WS-L PIC X(3) VALUE "xyz".
000900 PROCEDURE DIVISION.
001000     IF WS-L IS ALPHABETIC-LOWER
001100         DISPLAY "L IS LOWER"
001200     ELSE
001300         DISPLAY "L NOT LOWER"
001400     END-IF
001500     DISPLAY FUNCTION UPPER-CASE (WS-L)
001600     STOP RUN.
