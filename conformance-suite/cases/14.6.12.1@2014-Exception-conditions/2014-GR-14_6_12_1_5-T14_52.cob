      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_52
      *> rules: [2014-GR-14.6.12.1.5-T14.52]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 52 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMISS2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS CUR.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE ES IS "es-ES"
           LOCALE XX IS "xx-NOWHERE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC X(2) VALUE "nz".
       01  B               PIC X(2) VALUE "ñu".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "LOCALE MISSING".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET LOCALE LC_ALL TO ES
           SET LOCALE LC_ALL TO XX
           IF A < B DISPLAY "LT" ELSE DISPLAY "GT" END-IF
           STOP RUN.
