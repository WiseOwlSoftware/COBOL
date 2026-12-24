      *>--- conformance-case
      *> id: 2014-GR-12_3_5_3-12
      *> rules: [2014-GR-12.3.5.3-12, 2014-FMT-12.3.6.1,
      *>    2014-GR-14.6.6-4]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.5.3 GR12 (OBJECT-COMPUTER paragraph). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS ESA.
       SPECIAL-NAMES.
           ALPHABET ESA IS LOCALE ES
           LOCALE ES IS "es-ES"
           LOCALE SV IS sv_SE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "a".
       01 C PIC X(2) VALUE "nz".
       01 D PIC X(2) VALUE "ñu".
       PROCEDURE DIVISION.
           SET LOCALE LC_COLLATE TO SV
           IF A < "B" DISPLAY "REL=LOC" ELSE DISPLAY "REL=NAT"
           END-IF
           IF C < D DISPLAY "ES" ELSE DISPLAY "NOT-ES"
           END-IF
           STOP RUN.
