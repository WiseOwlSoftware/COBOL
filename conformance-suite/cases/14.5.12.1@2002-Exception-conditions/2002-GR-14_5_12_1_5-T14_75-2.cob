      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_75-2
      *> rules: [2002-GR-14.5.12.1.5-T14.75, 2014-GR-14.6.12.1.5-T14.86,
      *>    GR-14.6.13.1.6-T13.111, 2002-GR-14.6.7-2, 2014-GR-14.7.7-2,
      *>    GR-14.7.8-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 75 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EC-RANGE-INVALID (NF): an alphanumeric THROUGH range whose
      *> starting value is greater than its ending value (14.6.7 GR2).
      *> The third range has M at both ends: it is not "greater", so
      *> the range holds M and nothing is raised. A compiler that asks
      *> for a starting value less than the ending one prints RAISED
      *> and OTHER there. The IN phrase names STANDARD-1 because the
      *> sequence of a range without it is the implementor's.
       >>TURN EC-RANGE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGINV2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET SEQ-1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X  PIC X VALUE "M".
       01 WS-LO PIC X VALUE "Z".
       01 WS-HI PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INVALID.
       ERR-P.
           DISPLAY "RAISED".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           EVALUATE WS-X
               WHEN WS-LO THROUGH WS-HI IN SEQ-1
                   DISPLAY "IN RANGE"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE
           MOVE "A" TO WS-LO
           MOVE "Z" TO WS-HI
           EVALUATE WS-X
               WHEN WS-LO THROUGH WS-HI IN SEQ-1
                   DISPLAY "IN RANGE"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE
           MOVE "M" TO WS-LO
           MOVE "M" TO WS-HI
           EVALUATE WS-X
               WHEN WS-LO THROUGH WS-HI IN SEQ-1
                   DISPLAY "IN RANGE"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE
           DISPLAY "DONE"
           STOP RUN.
