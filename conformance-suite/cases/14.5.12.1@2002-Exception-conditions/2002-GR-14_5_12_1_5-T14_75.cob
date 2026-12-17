      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_75
      *> rules: [2002-GR-14.5.12.1.5-T14.75]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 75 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGINV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X  PIC 9 VALUE 3.
       01 WS-LO PIC 9 VALUE 5.
       01 WS-HI PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           EVALUATE WS-X
               WHEN WS-LO THROUGH WS-HI
                   DISPLAY "IN RANGE"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE
           DISPLAY "DONE"
           STOP RUN.
