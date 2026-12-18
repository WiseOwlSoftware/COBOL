      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-16
      *> rules: [2002-SR-14.8.4.2-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR16 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(2) VALUE 10.
       01 B PIC 9(2) VALUE 20.
       PROCEDURE DIVISION.
           CALL "SUBPG" USING BY CONTENT A BY REFERENCE B
           DISPLAY A
           DISPLAY B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(2).
       01 Y PIC 9(2).
       PROCEDURE DIVISION USING BY REFERENCE X Y.
           DISPLAY X
           DISPLAY Y
           MOVE 11 TO X
           MOVE 22 TO Y
           EXIT PROGRAM.
       END PROGRAM SUBPG.
       END PROGRAM MAINPG.
