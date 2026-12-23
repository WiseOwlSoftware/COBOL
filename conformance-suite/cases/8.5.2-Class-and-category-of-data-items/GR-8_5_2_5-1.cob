      *>--- conformance-case
      *> id: GR-8_5_2_5-1
      *> rules: [GR-8.5.2.5-1, GR-8.5.2.1-p4, 2014-GR-8.5.2.4-1,
      *>    GR-8.5.2.5-p2, GR-8.5.2.1-p1, GR-8.5.2.1-T2.3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.5 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-BOOL PIC 1(3) VALUE B"101".
       PROCEDURE DIVISION.
           DISPLAY WS-BOOL
           IF WS-BOOL = B"101"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE B"11" TO WS-BOOL
           DISPLAY WS-BOOL
           STOP RUN.
