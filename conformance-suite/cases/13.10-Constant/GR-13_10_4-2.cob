      *>--- conformance-case
      *> id: GR-13_10_4-2
      *> rules: [GR-13.10.4-2, GR-8.3.2.2.5-p1, 2014-GR-13.10.3-2,
      *>    2014-GR-8.3.1.1.1.6-p1, 2014-FMT-13.10.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.10.4 GR2 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-NUM CONSTANT AS 42.
       01 C-DEC CONSTANT AS 1.5.
       01 C-ALPHA CONSTANT AS "ABC".
       01 W-NUM PIC 99.
       01 W-ED PIC 9.9.
       01 W-X PIC X(5).
       01  W-NUM-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE W-NUM = C-NUM + 1
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           COMPUTE W-ED = C-DEC * 2
           DISPLAY W-ED
           MOVE C-ALPHA TO W-X
           DISPLAY "[" W-X "]"
           IF C-NUM = 42.0
               DISPLAY "NUMERIC EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
