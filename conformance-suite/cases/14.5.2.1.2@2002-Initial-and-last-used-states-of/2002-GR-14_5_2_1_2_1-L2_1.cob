      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_1-L2_1
      *> rules: [2002-GR-14.5.2.1.2.1-L2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.1.2.1 GRL2.1 (Initial and last-used states of
      *> data). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-N PIC 9(3) VALUE 42.
       01  WS-N-E PIC ZZ9.
       LOCAL-STORAGE SECTION.
       01 LS-B PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           DISPLAY WS-A
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           DISPLAY LS-B
           STOP RUN.
