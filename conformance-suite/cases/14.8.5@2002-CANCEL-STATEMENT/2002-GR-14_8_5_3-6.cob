      *>--- conformance-case
      *> id: 2002-GR-14_8_5_3-6
      *> rules: [GR-14.9.5.4-6, 2002-GR-14.8.5.3-6,
      *>     2014-GR-14.9.5.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.5.4 GR6 is the same rule in 2023. Fails if the
      *> canceled program cannot be called again, or if the CANCEL
      *> itself enters it.
      *> §2002:14.8.5.3 GR6 (CANCEL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP"
           CANCEL "SUBP"
           DISPLAY "AFTER CANCEL"
           CALL "SUBP"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBP"
           EXIT PROGRAM.
       END PROGRAM SUBP.
