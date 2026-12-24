      *>--- conformance-case
      *> id: 2002-GR-8_2-p7-2
      *> rules: [2002-GR-8.2-p7, 2014-GR-8.2-p7]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p7 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> SET LOCALE ... TO SYSTEM-DEFAULT makes the system default
      *> current; COBOL cannot change it (8.2 p9 NOTE), so setting the
      *> USER default to es-ES leaves what SYSTEM-DEFAULT yields as it
      *> was. The system default's own content is implementor-defined:
      *> only its stability is shown (the same order before and after).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDEF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS CUR.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE LOC-ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(2) VALUE "nz".
       01  B PIC X(2) VALUE "ñu".
       01  BEF-ORD PIC X VALUE "G".
       01  AFTER-SET PIC X VALUE "G".
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           IF A < B MOVE "L" TO BEF-ORD END-IF
           SET LOCALE USER-DEFAULT TO LOC-ES
           SET LOCALE LC_ALL TO LOC-ES
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           IF A < B MOVE "L" TO AFTER-SET END-IF
           IF BEF-ORD = AFTER-SET DISPLAY "SYSTEM DEFAULT UNMOVED"
           ELSE DISPLAY "SYSTEM DEFAULT FOLLOWED USER" END-IF
           STOP RUN.
