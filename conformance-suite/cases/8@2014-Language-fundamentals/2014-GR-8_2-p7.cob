      *>--- conformance-case
      *> id: 2014-GR-8_2-p7
      *> rules: [2014-GR-8.2-p7]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.2 p7 (Language fundamentals). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCATS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS CUR.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE LOC-ES IS "es-ES"
           LOCALE LOC-TR IS "tr-TR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2) VALUE "nz".
       01 B PIC X(2) VALUE "ñu".
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO LOC-ES
           SET LOCALE LC_CTYPE TO LOC-TR
           CALL "SETCATSSUB"
           SET LOCALE LC_CTYPE TO SYSTEM-DEFAULT
           IF A < B DISPLAY "COLLATE ES"
           ELSE DISPLAY "COLLATE ROOT" END-IF
           CALL "SETCATSSUB"
           STOP RUN.
       END PROGRAM SETCATS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCATSSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE("i") TO U
           IF U(1:1) = "I" DISPLAY "CTYPE ROOT"
           ELSE DISPLAY "CTYPE TR" END-IF
           EXIT PROGRAM.
       END PROGRAM SETCATSSUB.
