      *>--- conformance-case
      *> id: 2002-GR-14_8_38_3-2
      *> rules: [2002-GR-14.8.38.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.38.3 GR2 (STOP statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: ERROR phrase means the OS 'will indicate an
      *> error termination ... if such a capability exists'; GR6:
      *> execution of the run unit terminates. DISPLAY can show only
      *> GR6; what the text leaves to the implementor, which this test
      *> does not show: 'if such a capability exists within the
      *> operating system' leaves whether and how error termination is
      *> indicated to the processor; GR5 makes constraints on the STATUS
      *> value implementor-defined. The test also DISPLAYs unedited
      *> numeric WS-COUNT (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-31); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. STOPERR.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "BEFORE STOP"
000600     STOP RUN WITH ERROR.
000700 OTHER-PARA.
000800     DISPLAY "NOT REACHED"
000900     STOP RUN.
