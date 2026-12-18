      *>--- conformance-case
      *> id: 2002-GR-12_2_5_3-2
      *> rules: [2002-GR-12.2.5.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.5.3 GR2 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: What equipment configuration, if any, does a
      *> computer-name-1 such as TEST-MACHINE imply, and what observable
      *> effect must a program show? The 2002 text leaves both to the
      *> implementor. Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJCOMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. TEST-MACHINE.
       OBJECT-COMPUTER. TEST-MACHINE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           ADD 7 TO W
           DISPLAY "W=" W
           DISPLAY "OBJECT-COMPUTER OK"
           STOP RUN.
