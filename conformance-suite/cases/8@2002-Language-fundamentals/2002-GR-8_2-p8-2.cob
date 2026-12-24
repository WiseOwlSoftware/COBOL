      *>--- conformance-case
      *> id: 2002-GR-8_2-p8-2
      *> rules: [2002-GR-8.2-p8, 2014-GR-8.2-p8, 2014-GR-8.2-p5]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p8 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> SET LOCALE category TO locale-name makes the locale named
      *> in the LOCALE clause current; a saved locale (SET pointer TO
      *> LOCALE LC_ALL) can be made current again (SET LOCALE LC_ALL
      *> TO pointer). The collation of es-ES differs from en-US ("nz"
      *> before "n-tilde u" only in es-ES).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS CUR.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE LOC-US IS "en-US"
           LOCALE LOC-ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(2) VALUE "nz".
       01  B PIC X(2) VALUE "ñu".
       01  SAVED USAGE POINTER.
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO LOC-ES
           IF A < B DISPLAY "ES LT" ELSE DISPLAY "ES GT" END-IF
           SET SAVED TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO LOC-US
           IF A < B DISPLAY "US LT" ELSE DISPLAY "US GT" END-IF
           SET LOCALE LC_ALL TO SAVED
           IF A < B DISPLAY "SAVED LT" ELSE DISPLAY "SAVED GT" END-IF
           STOP RUN.
