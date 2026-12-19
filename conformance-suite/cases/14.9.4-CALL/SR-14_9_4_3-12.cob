      *>--- conformance-case
      *> id: SR-14_9_4_3-12
      *> rules: [SR-14.9.4.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.4.3 SR12 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.4.3 SR12) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VGRP.
          05 HDR.
             10 H-A PIC X(3) VALUE "ABC".
             10 H-B PIC 9(2) VALUE 12.
          05 CNT PIC 9 VALUE 2.
          05 TBL PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       01  H-B-E PIC Z9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY REFERENCE HDR
           DISPLAY H-A
           MOVE H-B TO H-B-E
           DISPLAY H-B-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-GRP.
          05 L-A PIC X(3).
          05 L-B PIC 9(2).
       PROCEDURE DIVISION USING L-GRP.
           MOVE "XYZ" TO L-A
           ADD 5 TO L-B
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
