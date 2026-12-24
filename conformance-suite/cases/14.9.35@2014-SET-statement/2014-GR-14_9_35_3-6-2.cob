      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-6-2
      *> rules: [2014-GR-14.9.35.3-6]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.3 GR6 (SET statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR6DYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 10.
          88 D-ON VALUE "AB" WHEN SET TO FALSE "CD".
       PROCEDURE DIVISION.
           SET D-ON TO TRUE
           DISPLAY "D1=[" D "]"
           SET D-ON TO FALSE
           DISPLAY "D2=[" D "]"
           MOVE "XYZ" TO D
           SET D-ON TO TRUE
           DISPLAY "D3=[" D "]"
           STOP RUN.
