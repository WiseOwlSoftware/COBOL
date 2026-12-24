      *>--- conformance-case
      *> id: 2002-GR-8_2-p9-2
      *> rules: [2002-GR-8.2-p9, 2014-GR-8.2-p9]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p9 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A locale switch made by an activated COBOL runtime module is
      *> utilized on return by the activating module. The caller is in
      *> en-US (nz after n-tilde u); the callee switches to es-ES; on
      *> return the caller's order is the Spanish one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS CUR.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE LOC-US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(2) VALUE "nz".
       01  B PIC X(2) VALUE "ñu".
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO LOC-US
           IF A < B DISPLAY "BEFORE LT"
           ELSE DISPLAY "BEFORE GT" END-IF
           CALL "LOCSUB"
           IF A < B DISPLAY "CALLEE SWITCH KEPT"
           ELSE DISPLAY "CALLEE SWITCH UNDONE" END-IF
           STOP RUN.
       END PROGRAM LOCMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LOC-ES IS "es-ES".
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO LOC-ES
           EXIT PROGRAM.
       END PROGRAM LOCSUB.
