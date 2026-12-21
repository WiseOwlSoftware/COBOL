      *>--- conformance-case
      *> id: GR-8_8_3_3-2
      *> rules: [GR-8.8.3.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.3.3 GR2 (Concatenation expressions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONCAT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABC" & "DEF".
       01 Y PIC X(8) VALUE "12" & "34" & "56".
       PROCEDURE DIVISION.
           DISPLAY X
           DISPLAY "[" Y "]"
           STOP RUN.
