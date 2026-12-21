      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-3
      *> rules: [2002-GR-A.1.2.3-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR3 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSQ2.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 IN-AREA.
          02 IN-Q      PIC X(12).
          02 IN-SQ1    PIC X(12).
          02 IN-SQ2    PIC X(12).
          02 IN-SQ3    PIC X(12).
          02 IN-MDATE  PIC 9(6).
          02 IN-MTIME  PIC 9(8).
          02 IN-SRC    PIC X(12).
          02 IN-TLEN   PIC 9(4).
          02 IN-EKEY   PIC X.
          02 IN-SKEY   PIC XX.
          02 IN-MCOUNT PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUEA" TO IN-Q
           MOVE SPACES TO IN-SQ1 IN-SQ2 IN-SQ3
           IF IN-SQ1 = SPACES AND IN-SQ2 = SPACES
              AND IN-SQ3 = SPACES
              DISPLAY "SUB-QUEUES UNUSED"
           ELSE
              DISPLAY "SUB-QUEUES SET"
           END-IF
           STOP RUN.
