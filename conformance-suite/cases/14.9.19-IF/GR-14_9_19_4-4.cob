      *>--- conformance-case
      *> id: GR-14_9_19_4-4
      *> rules: [GR-14.9.19.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.19.4 GR4 (IF statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXTSEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE"
           IF WS-A = 1 NEXT SENTENCE
           ELSE DISPLAY "ELSE-TAKEN"
                DISPLAY "STILL-ELSE".
           DISPLAY "AFTER".
           STOP RUN.
