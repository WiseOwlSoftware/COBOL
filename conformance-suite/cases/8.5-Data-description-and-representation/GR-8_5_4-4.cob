      *>--- conformance-case
      *> id: GR-8_5_4-4
      *> rules: [GR-8.5.4-4, GR-8.5.4-p1, 2014-GR-8.5.4-4]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.4 GR4 (Data description and representation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DYN PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH(DYN) = 0
               DISPLAY "ZERO"
           ELSE
               DISPLAY "NONZERO"
           END-IF
           DISPLAY "[" DYN "]"
           MOVE "ABC" TO DYN
           IF FUNCTION LENGTH(DYN) = 3
               DISPLAY "THREE"
           ELSE
               DISPLAY "NOTTHREE"
           END-IF
           DISPLAY "[" DYN "]"
           STOP RUN.
