      *>--- conformance-case
      *> id: 2002-GR-7_2_14_3-1
      *> rules: [2002-GR-7.2.14.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.14.3 GR1 (LEAP-SECOND directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DT  PIC X(21).
       01 WS-SEC PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE TO WS-DT
           MOVE WS-DT(13:2) TO WS-SEC
           IF WS-SEC < 60
               DISPLAY "SECONDS IN 00-59"
           ELSE
               DISPLAY "SECONDS 60"
           END-IF
           STOP RUN.
