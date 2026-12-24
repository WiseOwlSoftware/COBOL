      *>--- conformance-case
      *> id: 2002-GR-8_2-p6-2
      *> rules: [2002-GR-8.2-p6, 2014-GR-8.2-p5, 2014-GR-8.2-p6]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p6 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> SET LOCALE USER-DEFAULT TO a locale-name sets the user default
      *> locale; SET LOCALE LC_ALL TO USER-DEFAULT makes it current.
      *> The order of "nz" and "n-tilde u" tells the Spanish collation
      *> (es-ES) from the root one (en-US), whatever the host provides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDEF.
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
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO LOC-US
           IF A < B DISPLAY "US LT" ELSE DISPLAY "US GT" END-IF
           SET LOCALE USER-DEFAULT TO LOC-ES
           SET LOCALE LC_ALL TO LOC-US
           SET LOCALE LC_ALL TO USER-DEFAULT
           IF A < B DISPLAY "USER DEFAULT IS ES"
           ELSE DISPLAY "USER DEFAULT NOT ES" END-IF
           STOP RUN.
