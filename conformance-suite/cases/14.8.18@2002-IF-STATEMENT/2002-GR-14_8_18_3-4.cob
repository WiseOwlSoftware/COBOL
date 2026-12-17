      *>--- conformance-case
      *> id: 2002-GR-14_8_18_3-4
      *> rules: [2002-GR-14.8.18.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.18.3 GR4 (IF statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXTSEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "START".
           IF A = 1 NEXT SENTENCE ELSE DISPLAY "ELSE-TAKEN" END-IF
           DISPLAY "SKIPPED".
           DISPLAY "END".
           STOP RUN.
