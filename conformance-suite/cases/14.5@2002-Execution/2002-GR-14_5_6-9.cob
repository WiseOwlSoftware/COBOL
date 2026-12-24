      *>--- conformance-case
      *> id: 2002-GR-14_5_6-9
      *> rules: [2002-GR-14.5.6-9]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.6 GR9 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does the 2002 text define any locale-dependent result that a
      *> program can DISPLAY, so that the locale current after return
      *> from SUBP must give a fixed output differing from the caller's
      *> prior locale? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           DISPLAY "CALLER BEFORE CALL"
           CALL "SUBP"
           DISPLAY "CALLER AFTER CALL"
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           DISPLAY "CALLER RESTORED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
       SUB-PARA.
           SET LOCALE LC_ALL TO USER-DEFAULT
           DISPLAY "CALLEE SWITCHED LOCALE"
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
