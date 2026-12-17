      *>--- conformance-case
      *> id: 2002-GR-14_5_8-5
      *> rules: [2002-GR-14.5.8-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.8 GR5 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5).
       01 WS-B PIC X(3).
       01 WS-C PIC A(4).
       PROCEDURE DIVISION.
           MOVE "AB" TO WS-A
           MOVE "ABCDEFG" TO WS-B
           MOVE "XY" TO WS-C
           DISPLAY "[" WS-A "]"
           DISPLAY "[" WS-B "]"
           DISPLAY "[" WS-C "]"
           STOP RUN.
