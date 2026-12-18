      *>--- conformance-case
      *> id: 2002-GR-7_2_8_2-3
      *> rules: [2002-GR-7.2.8.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.8.2 GR3 (CALL-CONVENTION directive). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Which 'other details needed to interact with a
      *> function, method, or program' does CALL-CONVENTION determine,
      *> and with what observable effect? The 2002 text leaves this to
      *> the implementor. Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>CALL-CONVENTION COBOL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           CALL "SUBP" USING N
           DISPLAY N
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC 9(3).
       PROCEDURE DIVISION USING M.
           DISPLAY "IN SUBP"
           ADD 10 TO M
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
