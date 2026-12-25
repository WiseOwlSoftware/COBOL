      *>--- conformance-case
      *> id: 2002-GR-11_9_3-3
      *> rules: [2002-GR-11.9.3-3, 2014-GR-13.5-p1, 2002-GR-13.4-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:11.9.3 GR3 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBPROG"
           CALL "SUBPROG"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S-COUNT PIC 9 VALUE 0.
       01  S-COUNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO S-COUNT
           MOVE S-COUNT TO S-COUNT-E
           DISPLAY "SUB " S-COUNT-E
           CALL "INNERPRG"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I-COUNT PIC 9 VALUE 0.
       01  I-COUNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO I-COUNT
           MOVE I-COUNT TO I-COUNT-E
           DISPLAY "INNER " I-COUNT-E
           EXIT PROGRAM.
       END PROGRAM INNERPRG.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
