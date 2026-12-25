      *>--- conformance-case
      *> id: GR-14_9_19_4-6
      *> rules: [GR-14.9.19.4-6, 2014-GR-14.9.18.3-6, FMT-14.9.19.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.19.4 GR6 (IF statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           IF A = 2
               DISPLAY "THEN-1"
               DISPLAY "THEN-2"
           ELSE
               NEXT SENTENCE.
           DISPLAY "AFTER".
           STOP RUN.
