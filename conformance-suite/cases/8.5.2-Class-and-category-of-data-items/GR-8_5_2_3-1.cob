      *>--- conformance-case
      *> id: GR-8_5_2_3-1
      *> rules: [GR-8.5.2.3-1, GR-8.5.2.1-p4, 2014-GR-8.5.2.2-1,
      *>    GR-8.5.2.3-p2, GR-8.5.2.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.3 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> 2023 hand audit of the WEAK drafts (checked against the 2023
      *> text, §2023:8.5.2.3) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5).
       01 WS-B PIC XXX.
       PROCEDURE DIVISION.
           MOVE "AB" TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE "ABCDE" TO WS-B
           DISPLAY "[" WS-B "]"
           STOP RUN.
