      *>--- conformance-case
      *> id: SR-8_5_1_9_1-3
      *> rules: [SR-8.5.1.9.1-3]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.9.1 SR3 (Dynamic-capacity tables). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 E1 PIC X OCCURS DYNAMIC CAPACITY IN C1 FROM 3 TO 10.
       01 G2.
          05 E2 PIC X OCCURS DYNAMIC CAPACITY IN C2.
       01 D PIC 9(4).
       01  D-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE C1 TO D
           MOVE D TO D-E
           DISPLAY "C1=" D-E
           MOVE C2 TO D
           MOVE D TO D-E
           DISPLAY "C2=" D-E
           STOP RUN.
