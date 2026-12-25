      *>--- conformance-case
      *> id: 2002-FMT-13_16_61_1
      *> rules: [FMT-13.18.63.2, 2002-FMT-13.16.61.1,
      *>    2002-GR-8.4.3-p2, 2014-GR-8.4.3-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.1 (VALUE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:13.18.63.2 keeps formats 1 and 3. Fails if FLAG-ON or
      *> NUM-LOW does not have the literals written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
          88 FLAG-ON VALUE IS "Y" WHEN SET TO FALSE IS "N".
       01 WS-NUM PIC 9 VALUE 3.
          88 NUM-LOW VALUES ARE 1 THRU 5.
       PROCEDURE DIVISION.
           SET FLAG-ON TO TRUE.
           DISPLAY WS-FLAG.
           SET FLAG-ON TO FALSE.
           DISPLAY WS-FLAG.
           IF NUM-LOW
               DISPLAY "IN RANGE"
           ELSE
               DISPLAY "OUT RANGE"
           END-IF.
           MOVE 7 TO WS-NUM.
           IF NUM-LOW
               DISPLAY "IN RANGE"
           ELSE
               DISPLAY "OUT RANGE"
           END-IF.
           STOP RUN.
