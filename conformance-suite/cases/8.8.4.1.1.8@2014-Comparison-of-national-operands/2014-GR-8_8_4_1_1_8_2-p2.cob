      *>--- conformance-case
      *> id: 2014-GR-8_8_4_1_1_8_2-p2
      *> rules: [2014-GR-8.8.4.1.1.8.2-p2]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.8.2 p2 (Comparison of national operands). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCUR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS LN.
       SPECIAL-NAMES.
           ALPHABET LN FOR NATIONAL IS LOCALE
           LOCALE ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(2) VALUE N"nz".
       01 N2 PIC N(2) VALUE NX"00F10075".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N1 < N2 DISPLAY "FIRST <" ELSE DISPLAY "FIRST >".
           SET LOCALE LC_COLLATE TO ES.
           IF N1 < N2 DISPLAY "ES <" ELSE DISPLAY "ES >".
           SET LOCALE LC_COLLATE TO USER-DEFAULT.
           IF N1 < N2 DISPLAY "LAST <" ELSE DISPLAY "LAST >".
           STOP RUN.
