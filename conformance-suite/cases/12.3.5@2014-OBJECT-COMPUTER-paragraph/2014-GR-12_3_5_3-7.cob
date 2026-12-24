      *>--- conformance-case
      *> id: 2014-GR-12_3_5_3-7
      *> rules: [2014-GR-12.3.5.3-7]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.5.3 GR7 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19GR7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION FOR NATIONAL IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NDOT PIC N VALUE N"ı".
       01 NSP PIC N(5) VALUE N"ab cd".
       01 NLOW PIC N(2) VALUE N"ıi".
       01 NUPP PIC N(2) VALUE N"İI".
       01 ASP PIC X(5) VALUE "ab cd".
       PROCEDURE DIVISION.
           IF NDOT IS ALPHABETIC DISPLAY "N-ALPHA=YES"
               ELSE DISPLAY "N-ALPHA=NO" END-IF
           IF NSP IS ALPHABETIC DISPLAY "N-SPACE=YES"
               ELSE DISPLAY "N-SPACE=NO" END-IF
           IF NLOW IS ALPHABETIC-LOWER DISPLAY "N-LOWER=YES"
               ELSE DISPLAY "N-LOWER=NO" END-IF
           IF NUPP IS ALPHABETIC-UPPER DISPLAY "N-UPPER=YES"
               ELSE DISPLAY "N-UPPER=NO" END-IF
           IF ASP IS ALPHABETIC DISPLAY "A-SPACE=YES"
               ELSE DISPLAY "A-SPACE=NO" END-IF
           STOP RUN.
