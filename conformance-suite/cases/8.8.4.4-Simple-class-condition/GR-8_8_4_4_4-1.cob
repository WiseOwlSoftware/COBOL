      *>--- conformance-case
      *> id: GR-8_8_4_4_4-1
      *> rules: [GR-8.8.4.4.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.4.4 GR1 (Simple class condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLCLASS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 GRP.
          05 ELT PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE 0 TO N
           IF GRP IS ALPHABETIC
              DISPLAY "ALPHA TRUE"
           ELSE
              DISPLAY "ALPHA FALSE"
           END-IF
           IF GRP IS NOT ALPHABETIC
              DISPLAY "NOT ALPHA TRUE"
           ELSE
              DISPLAY "NOT ALPHA FALSE"
           END-IF
           MOVE 3 TO N
           MOVE "ABC" TO GRP
           IF GRP IS ALPHABETIC
              DISPLAY "ABC ALPHA TRUE"
           ELSE
              DISPLAY "ABC ALPHA FALSE"
           END-IF
           STOP RUN.
