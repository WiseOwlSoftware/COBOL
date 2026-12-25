      *>--- conformance-case
      *> id: GR-10_7_4-1
      *> rules: [GR-10.7.4-1, SR-10.2-p3, GR-10.3-p4, GR-10.3-p1,
      *>    2014-FMT-13.16.1, 2014-GR-10.7.3-1, 2014-SR-10.2-p3,
      *>    2014-GR-10.3-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:10.7.4 GR1 (End markers). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:10.7.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           DISPLAY G
           CALL "INNERP"
           DISPLAY G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           DISPLAY G
           MOVE "INNER" TO G
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
