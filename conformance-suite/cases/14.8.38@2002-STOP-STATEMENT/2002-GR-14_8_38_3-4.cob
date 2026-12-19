      *>--- conformance-case
      *> id: 2002-GR-14_8_38_3-4
      *> rules: [2002-GR-14.8.38.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.38.3 GR4 (STOP statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR4: with neither ERROR nor NORMAL, the OS
      *> indicates normal termination 'if such a capability exists';
      *> GR6: the run unit terminates, so nothing after STOP RUN is
      *> displayed; what the text leaves to the implementor, which this
      *> test does not show: 'if such a capability exists within the
      *> operating system unless error termination has been indicated by
      *> an implementor-defined mechanism' leaves open whether any
      *> normal-termination status exists, and its form; DISPLAY cannot
      *> show it (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-31); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01 WS-COUNT-ED PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-ED
           DISPLAY "COUNT " WS-COUNT-ED
           DISPLAY "BEFORE STOP"
           STOP RUN.
       NEVER-PARA.
           DISPLAY "AFTER STOP"
           STOP RUN.
