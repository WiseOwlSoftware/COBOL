      *>--- conformance-case
      *> id: 2002-FMT-7_2_14_1
      *> rules: [2002-FMT-7.2.14.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.14.1 (LEAP-SECOND directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>LEAP-SECOND ON
       >>LEAP-SECOND OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION CURRENT-DATE) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "LEN " WS-LEN-E
           DISPLAY "LEAP DIRECTIVE OK"
           STOP RUN.
