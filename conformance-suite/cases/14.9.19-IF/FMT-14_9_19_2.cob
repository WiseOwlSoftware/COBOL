      *>--- conformance-case
      *> id: FMT-14_9_19_2
      *> rules: [FMT-14.9.19.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.19.2 (IF statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X > 3 THEN
               DISPLAY "GT"
           ELSE
               DISPLAY "LE"
           END-IF
           IF X < 3 THEN
               DISPLAY "LT"
           ELSE
               DISPLAY "GE"
           END-IF
           DISPLAY "A".
           IF X = 5 THEN NEXT SENTENCE
           ELSE DISPLAY "NOT5"
               DISPLAY "SKIPPED".
           DISPLAY "B"
           STOP RUN.
