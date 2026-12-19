      *>--- conformance-case
      *> id: GR-14_9_14_4-2
      *> rules: [GR-14.9.14.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.14.4 GR2 (EXIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITPGM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE EXIT"
           EXIT PROGRAM.
           DISPLAY "AFTER EXIT"
           STOP RUN.
