      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-20
      *> rules: [2002-SR-14.8.4.2-20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR20 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       PROCEDURE DIVISION.
           CALL "SUBPG" USING BY VALUE 42
           CALL "SUBPG" USING BY VALUE 7
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-OUT PIC 99.
       LINKAGE SECTION.
       01 N BINARY-LONG SIGNED.
       PROCEDURE DIVISION USING BY VALUE N.
           MOVE N TO W-OUT
           DISPLAY W-OUT
           ADD 1 TO N GIVING W-OUT
           DISPLAY W-OUT
           EXIT PROGRAM.
       END PROGRAM SUBPG.
       END PROGRAM MAINPG.
