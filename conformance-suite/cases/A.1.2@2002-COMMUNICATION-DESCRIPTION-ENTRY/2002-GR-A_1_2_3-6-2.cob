      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-6-2
      *> rules: [2002-GR-A.1.2.3-6]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR6 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR6.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INITIAL INPUT.
       01  CDIN-REC.
           02  CD-Q    PIC X(12) VALUE "QUEUE".
           02  CD-S1   PIC X(12) VALUE "SUB1".
           02  CD-S2   PIC X(12) VALUE "SUB2".
           02  CD-S3   PIC X(12) VALUE "SUB3".
           02  CD-DATE PIC 9(6)  VALUE 123456.
           02  FILLER  PIC X(33).
       PROCEDURE DIVISION.
       P1.
           IF CD-Q = SPACES AND CD-S1 = SPACES
              AND CD-S2 = SPACES AND CD-S3 = SPACES
               DISPLAY "QUEUE NAMES SPACES"
           ELSE
               DISPLAY "QUEUE NAMES NOT SPACES".
           STOP RUN.
