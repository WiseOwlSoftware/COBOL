      *>--- conformance-case
      *> id: GR-8_5_2_10-4
      *> rules: [GR-8.5.2.10-4, GR-8.5.2.10-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.10 GR4 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3).
       01 WS-L PIC 9(2).
       01  WS-L-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF("ABC") TO WS-N
           IF WS-N = N"ABC"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "DIFF"
           END-IF
           MOVE FUNCTION LENGTH(FUNCTION NATIONAL-OF("ABC"))
               TO WS-L
           MOVE WS-L TO WS-L-E
           DISPLAY WS-L-E
           STOP RUN.
