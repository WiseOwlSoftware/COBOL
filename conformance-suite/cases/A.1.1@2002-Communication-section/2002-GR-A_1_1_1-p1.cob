      *>--- conformance-case
      *> id: 2002-GR-A_1_1_1-p1
      *> rules: [2002-GR-A.1.1.1-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.1.1 p1 (Communication section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X    PIC X(3) VALUE "END".
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-REC.
           05  CD-Q      PIC X(12).
           05  FILLER    PIC X(75).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "INQUEUEABCDE" TO CD-Q
           DISPLAY CD-Q
           DISPLAY WS-X
           STOP RUN.
