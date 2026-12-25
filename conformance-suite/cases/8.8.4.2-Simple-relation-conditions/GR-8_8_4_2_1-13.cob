      *>--- conformance-case
      *> id: GR-8_8_4_2_1-13
      *> rules: [GR-8.8.4.2.1-13, GR-8.5.2.1-T2.2, GR-8.8.4.2.1-p5,
      *>    GR-8.5.2.1-p2, GR-8.5.2.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.1 GR13 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G-N PIC 9(3).
          05 G-X PIC X(2).
       01 E1 PIC ZZ9.
       01 E2 PIC Z99.
       PROCEDURE DIVISION.
           MOVE 12 TO G-N
           MOVE "AB" TO G-X
           IF G = "012AB"
               DISPLAY "GROUP EQ"
           ELSE
               DISPLAY "GROUP NE"
           END-IF
           MOVE 5 TO E1
           MOVE 5 TO E2
           IF E1 = E2
               DISPLAY "EDITED EQ"
           ELSE
               DISPLAY "EDITED NE"
           END-IF
           IF E1 = "  5"
               DISPLAY "E1 EQ"
           ELSE
               DISPLAY "E1 NE"
           END-IF
           STOP RUN.
