      *>--- conformance-case
      *> id: GR-14_9_42_4-1
      *> rules: [GR-14.9.42.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.42.4 GR1 (STOP statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "MAIN START"
           CALL "SUBPRG"
           DISPLAY "MAIN AFTER CALL"
           PERFORM STOP-PARA
           DISPLAY "MAIN AFTER STOP"
           GOBACK.
       STOP-PARA.
           DISPLAY "MAIN STOPPING"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB RUNNING"
           GOBACK.
       END PROGRAM SUBPRG.
       END PROGRAM MAINPRG.
