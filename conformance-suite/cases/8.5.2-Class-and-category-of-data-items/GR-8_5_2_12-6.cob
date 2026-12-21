      *>--- conformance-case
      *> id: GR-8_5_2_12-6
      *> rules: [GR-8.5.2.12-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.12 GR6 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> 2023 hand audit of the API drafts (checked against the 2023
      *> text, §2023:8.5.2.12 GR6) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99.
       01  X-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION MAX(3 7 5) + 1
           MOVE X TO X-E
           DISPLAY X-E
           IF FUNCTION MAX(3 7 5) > 6
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
