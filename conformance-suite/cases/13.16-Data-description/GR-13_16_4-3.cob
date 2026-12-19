      *>--- conformance-case
      *> id: GR-13_16_4-3
      *> rules: [GR-13.16.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.4 GR3 (Data description entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC 99 VALUE 5.
          88 IS-ONE VALUE 1.
          88 IS-ODD-SMALL VALUE 1 3 5 7 9.
          88 IS-TEEN VALUE 13 THRU 19.
       01  WS-CODE-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF IS-ONE
              DISPLAY "ONE"
           ELSE
              DISPLAY "NOT ONE"
           END-IF
           IF IS-ODD-SMALL
              DISPLAY "ODD"
           ELSE
              DISPLAY "NOT ODD"
           END-IF
           IF IS-TEEN
              DISPLAY "TEEN"
           ELSE
              DISPLAY "NOT TEEN"
           END-IF
           MOVE 15 TO WS-CODE
           IF IS-ONE
              DISPLAY "ONE"
           ELSE
              DISPLAY "NOT ONE"
           END-IF
           IF IS-ODD-SMALL
              DISPLAY "ODD"
           ELSE
              DISPLAY "NOT ODD"
           END-IF
           IF IS-TEEN
              DISPLAY "TEEN"
           ELSE
              DISPLAY "NOT TEEN"
           END-IF
           SET IS-ONE TO TRUE
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY WS-CODE-E
           STOP RUN.
