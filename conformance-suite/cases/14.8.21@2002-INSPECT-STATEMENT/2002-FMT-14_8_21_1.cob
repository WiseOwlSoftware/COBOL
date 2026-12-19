      *>--- conformance-case
      *> id: 2002-FMT-14_8_21_1
      *> rules: [2002-FMT-14.8.21.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.1 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S PIC X(10) VALUE "AABACADAAE".
       01 WS-N PIC 99 VALUE 0.
       01 WS-M PIC 99 VALUE 0.
       01  WS-N-E PIC Z9.
       01  WS-M-E PIC Z9.
       PROCEDURE DIVISION.
           INSPECT WS-S TALLYING WS-N FOR ALL "A".
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           INSPECT WS-S REPLACING FIRST "A" BY "X"
               AFTER INITIAL "B".
           DISPLAY WS-S.
           INSPECT WS-S CONVERTING "AE" TO "12"
               BEFORE INITIAL "D".
           DISPLAY WS-S.
           INSPECT WS-S TALLYING WS-M FOR LEADING "1".
           MOVE WS-M TO WS-M-E
           DISPLAY WS-M-E.
           STOP RUN.
