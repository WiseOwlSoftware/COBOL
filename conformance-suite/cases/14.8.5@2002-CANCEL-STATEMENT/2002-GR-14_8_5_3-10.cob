      *>--- conformance-case
      *> id: 2002-GR-14_8_5_3-10
      *> rules: [2002-GR-14.8.5.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.5.3 GR10 (CANCEL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR10: if the program to be canceled is other than
      *> a COBOL program, the effects of the CANCEL statement are
      *> implementor-defined; what the text leaves to the implementor,
      *> which this test does not show: 'the effects of the CANCEL
      *> statement are implementor-defined' leaves wholly open what
      *> CANCEL of a non-COBOL program does. No portable program can
      *> show it. The test cancels a COBOL program (GR3) and DISPLAYs
      *> unedited numeric CNT (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.1-19); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBPROG"
           CALL "SUBPROG"
           CANCEL "SUBPROG"
           CALL "SUBPROG"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01 CNT-E PIC Z.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
