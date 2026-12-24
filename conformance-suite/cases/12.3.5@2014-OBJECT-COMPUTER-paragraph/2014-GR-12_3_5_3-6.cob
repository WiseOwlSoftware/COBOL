      *>--- conformance-case
      *> id: 2014-GR-12_3_5_3-6
      *> rules: [2014-GR-12.3.5.3-6, 2014-GR-8.2-p5]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.5.3 GR6 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19GR6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       PROCEDURE DIVISION.
           SET LOCALE LC_CTYPE TO TR
           CALL "S19GR6P"
           STOP RUN.
       END PROGRAM S19GR6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19GR6P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS PIC N(4).
       01 K PIC 9(5).
       01 NSP PIC N(5) VALUE N"ab cd".
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE(N"i") TO NS
           MOVE FUNCTION ORD(NS(1:1)) TO K
           DISPLAY "N=" K
           IF NSP IS ALPHABETIC
               DISPLAY "SPACE ALPHABETIC"
           ELSE
               DISPLAY "SPACE NOT ALPHABETIC"
           END-IF
           EXIT PROGRAM.
       END PROGRAM S19GR6P.
