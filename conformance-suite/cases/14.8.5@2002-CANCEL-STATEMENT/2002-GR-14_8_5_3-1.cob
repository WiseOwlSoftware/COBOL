      *>--- conformance-case
      *> id: 2002-GR-14_8_5_3-1
      *> rules: [2002-GR-14.8.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.5.3 GR1 (CANCEL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PNAME PIC X(6) VALUE "SUBPRG".
       PROCEDURE DIVISION.
           CALL "SUBPRG"
           CALL "SUBPRG"
           CANCEL "SUBPRG"
           CALL "SUBPRG"
           CANCEL PNAME
           CALL PNAME
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           GOBACK.
       END PROGRAM SUBPRG.
