      *>--- conformance-case
      *> id: 2002-SR-14_1_2-6
      *> rules: [2002-SR-14.1.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR6 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN PIC 9(4) VALUE 21.
       01 WS-OUT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           CALL "DOUBLER" USING WS-IN RETURNING WS-OUT
           DISPLAY WS-OUT
           DISPLAY WS-IN
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-IN PIC 9(4).
       01 LS-OUT PIC 9(4).
       PROCEDURE DIVISION USING LS-IN RETURNING LS-OUT.
           COMPUTE LS-OUT = LS-IN * 2
           ADD 1 TO LS-IN
           EXIT PROGRAM.
       END PROGRAM DOUBLER.
       END PROGRAM MAINP.
