      *>--- conformance-case
      *> id: GR-14_6_8_2-3
      *> rules: [GR-14.6.8.2-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.8.2 GR3 (Alignment and transfer of data into data
      *> items). An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC   PIC 9(3)V99 VALUE 123.45.
       01  DST   PIC 9(5).
       01  DST2  PIC 99.
       PROCEDURE DIVISION.
           MOVE SRC TO DST
           DISPLAY DST
           MOVE SRC TO DST2
           DISPLAY DST2
           MOVE 7.9 TO DST
           DISPLAY DST
           STOP RUN.
