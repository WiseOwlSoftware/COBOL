      *>--- conformance-case
      *> id: GR-14_9_19_4-4
      *> rules: [GR-14.9.19.4-4, 2014-GR-14.9.18.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.19.4 GR4 (IF statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> "the ELSE phrase, if specified, is ignored": the second and the
      *> third IF have none, and control goes to the next sentence. Fails
      *> if a compiler asks for ELSE after NEXT SENTENCE.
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
           IF WS-A = 1 NEXT SENTENCE.
           DISPLAY "NO ELSE, TRUE".
           IF WS-A = 2 NEXT SENTENCE.
           DISPLAY "NO ELSE, FALSE".
           STOP RUN.
