      *>--- conformance-case
      *> id: 2002-GR-8_2-p11-2
      *> rules: [2002-GR-8.2-p11, 2014-GR-8.2-p11]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p11 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A locale not found makes EC-LOCALE-MISSING exist and the SET
      *> unsuccessful: the current locale (es-ES, set first) stays,
      *> so the Spanish order (n z before the n-tilde u) still holds.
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
           DISPLAY "LOCALE MISSING"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET LOCALE LC_ALL TO ES
           SET LOCALE LC_ALL TO XX
           IF A < B DISPLAY "LT" ELSE DISPLAY "GT" END-IF
           STOP RUN.
