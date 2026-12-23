      *>--- conformance-case
      *> id: 2002-FMT-14_8_13_1
      *> rules: [2002-FMT-14.8.13.1, 2014-FMT-14.9.13.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.1 (EXIT statement). A refusal: the rule forbids
      *> line 10 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2269 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               IF I = 2
                   EXIT CYCLE
               END-IF
               DISPLAY I
           END-PERFORM
           STOP RUN.
