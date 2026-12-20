      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-4
      *> rules: [2002-GR-14.8.21.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR4 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(10) VALUE "ABXABYABZZ".
       01 WS-PAT PIC X(2) VALUE "AB".
       01 WS-REP PIC X(2) VALUE "QQ".
       01 WS-CNT PIC 9(2) VALUE 0.
       01  WS-CNT-E PIC Z9.
       PROCEDURE DIVISION.
           INSPECT WS-TEXT TALLYING WS-CNT FOR ALL WS-PAT.
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E.
           INSPECT WS-TEXT REPLACING ALL WS-PAT BY WS-REP.
           DISPLAY WS-TEXT.
           STOP RUN.
