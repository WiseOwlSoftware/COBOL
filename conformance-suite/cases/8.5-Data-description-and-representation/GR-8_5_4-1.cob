      *>--- conformance-case
      *> id: GR-8_5_4-1
      *> rules: [GR-8.5.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.4 GR1 (Data description and representation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:8.5.4 GR1)
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZEROODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 GRP.
          05 ELT PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           MOVE "VWXYZ" TO GRP
           MOVE 0 TO N
           MOVE GRP TO X
           DISPLAY "[" X "]"
           STOP RUN.
