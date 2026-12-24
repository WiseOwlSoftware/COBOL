      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-24
      *> rules: [2014-GR-14.9.35.3-24]
      *> accept: [2014]
      *> requires: [2014-A.4.8, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.3 GR24 (SET statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR24UD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS CUR.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE XX IS "xx-NOWHERE"
           LOCALE ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2) VALUE "nz".
       01 B PIC X(2) VALUE "ñu".
       01 VERDICT PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET LOCALE USER-DEFAULT TO ES
           SET LOCALE USER-DEFAULT TO XX
           DISPLAY "SET=done"
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           IF A < B MOVE "<" TO VERDICT ELSE MOVE ">" TO VERDICT END-IF
           DISPLAY "UD=" VERDICT
           STOP RUN.
