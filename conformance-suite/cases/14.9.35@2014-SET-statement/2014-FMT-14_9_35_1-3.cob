      *>--- conformance-case
      *> id: 2014-FMT-14_9_35_1-3
      *> rules: [2014-FMT-14.9.35.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.1 (SET statement). A refusal: the rule forbids
      *> line 13 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF090.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E9 PIC X OCCURS 5 INDEXED BY I9.
       01 P9 PIC 9.
       01 C9 PIC X VALUE "n".
           88 C9-Y VALUE "y".
       PROCEDURE DIVISION.
       MAIN-P.
           SET I9 TO 1
           SET I9 UP TO 2
           SET P9 TO I9
           DISPLAY P9(1:1)
           STOP RUN.
