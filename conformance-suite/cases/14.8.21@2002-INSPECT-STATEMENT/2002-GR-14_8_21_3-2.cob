      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-2
      *> rules: [2002-GR-14.8.21.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR2 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(5) VALUE "AAAAA".
       01 WS-CNT PIC 9(2) VALUE 0.
       01 WS-T PIC X(4) VALUE "CACA".
       01 WS-N PIC 9(4) VALUE 1212.
       01 WS-R PIC X(5) VALUE "AAAAA".
       01  WS-CNT-E PIC Z9.
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INSPECT WS-STR TALLYING WS-CNT FOR ALL "AA".
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E.
           INSPECT WS-T REPLACING FIRST "A" BY "B".
           DISPLAY WS-T.
           INSPECT WS-N REPLACING FIRST "1" BY "9".
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           INSPECT WS-R REPLACING ALL "AA" BY "XX".
           DISPLAY WS-R.
           STOP RUN.
