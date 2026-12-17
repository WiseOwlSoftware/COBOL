      *>--- conformance-case
      *> id: 2002-GR-14_1_3-2
      *> rules: [2002-GR-14.1.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR2 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "AAA".
       01 B PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
           CALL "SUBP" USING B A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X Y.
           DISPLAY X
           DISPLAY Y
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
