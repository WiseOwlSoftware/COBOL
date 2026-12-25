      *>--- conformance-case
      *> id: GR-13_18_60_4-14
      *> rules: [GR-13.18.60.4-14, 2014-GR-13.18.60.3-13,
      *>    2014-FMT-13.18.60.1, 2014-GR-14.6.8.1-1, DOC-A.3-17,
      *>    GR-14.6.8.2-1]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR14 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.60.4 GR14) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FB32TEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F32          USAGE FLOAT-BINARY-32.
       01  N8           PIC 9(8).
       01  N8-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE 16777215 TO F32
           MOVE F32 TO N8
           MOVE N8 TO N8-E
           DISPLAY N8-E
           MOVE 16777217 TO F32
           MOVE F32 TO N8
           MOVE N8 TO N8-E
           DISPLAY N8-E
           STOP RUN.
