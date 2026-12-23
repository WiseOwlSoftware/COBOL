      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_8-p1
      *> rules: [2002-GR-8.3.1.1.1.8-p1, 2014-GR-8.3.1.1.1.7-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.8 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-A    PIC X(3) VALUE "ABC".
           05  WS-B    PIC 9(2) VALUE 42.
       77  WS-C        PIC X(4) VALUE "WXYZ".
       01  WS-B-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           DISPLAY WS-C
           DISPLAY WS-REC
           MOVE "XYZ" TO WS-A
           MOVE 7 TO WS-B
           DISPLAY WS-REC
           STOP RUN.
