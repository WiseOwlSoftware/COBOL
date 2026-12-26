      *>--- conformance-case
      *> id: FMT-8_7_5_1
      *> rules: [FMT-8.7.5.1, GR-8.7.5-p1, GR-8.8.4.2.1-p1,
      *>    SR-8.7.5.2-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.7.5.1 (Relational operators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> T22 to T25 leave out the optional words IS and THAN of NOT
      *> GREATER THAN and NOT LESS THAN, with A = 5 and B = 3 on each
      *> side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           IF A IS GREATER THAN B DISPLAY "T01 Y"
              ELSE DISPLAY "T01 N" END-IF
           IF A IS > B DISPLAY "T02 Y" ELSE DISPLAY "T02 N" END-IF
           IF B IS LESS THAN A DISPLAY "T03 Y"
              ELSE DISPLAY "T03 N" END-IF
           IF B IS < A DISPLAY "T04 Y" ELSE DISPLAY "T04 N" END-IF
           IF A IS EQUAL TO 5 DISPLAY "T05 Y"
              ELSE DISPLAY "T05 N" END-IF
           IF A IS = 5 DISPLAY "T06 Y" ELSE DISPLAY "T06 N" END-IF
           IF A IS GREATER THAN OR EQUAL TO 5 DISPLAY "T07 Y"
              ELSE DISPLAY "T07 N" END-IF
           IF A IS >= B DISPLAY "T08 Y" ELSE DISPLAY "T08 N" END-IF
           IF A IS NOT LESS THAN 5 DISPLAY "T09 Y"
              ELSE DISPLAY "T09 N" END-IF
           IF A IS NOT < B DISPLAY "T10 Y"
              ELSE DISPLAY "T10 N" END-IF
           IF B IS LESS THAN OR EQUAL TO 3 DISPLAY "T11 Y"
              ELSE DISPLAY "T11 N" END-IF
           IF B IS <= A DISPLAY "T12 Y" ELSE DISPLAY "T12 N" END-IF
           IF B IS NOT GREATER THAN 3 DISPLAY "T13 Y"
              ELSE DISPLAY "T13 N" END-IF
           IF B IS NOT > A DISPLAY "T14 Y"
              ELSE DISPLAY "T14 N" END-IF
           IF A IS NOT EQUAL TO B DISPLAY "T15 Y"
              ELSE DISPLAY "T15 N" END-IF
           IF A IS NOT = B DISPLAY "T16 Y"
              ELSE DISPLAY "T16 N" END-IF
           IF A IS <> B DISPLAY "T17 Y" ELSE DISPLAY "T17 N" END-IF
           IF A IS <> 5 DISPLAY "T18 Y" ELSE DISPLAY "T18 N" END-IF
           IF A IS <= B DISPLAY "T19 Y" ELSE DISPLAY "T19 N" END-IF
           IF A IS < B DISPLAY "T20 Y" ELSE DISPLAY "T20 N" END-IF
           IF B IS >= A DISPLAY "T21 Y" ELSE DISPLAY "T21 N" END-IF
           IF A NOT GREATER B DISPLAY "T22 Y"
              ELSE DISPLAY "T22 N" END-IF
           IF B NOT GREATER A DISPLAY "T23 Y"
              ELSE DISPLAY "T23 N" END-IF
           IF A NOT LESS B DISPLAY "T24 Y"
              ELSE DISPLAY "T24 N" END-IF
           IF B NOT LESS A DISPLAY "T25 Y"
              ELSE DISPLAY "T25 N" END-IF
           STOP RUN.
