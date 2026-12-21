      *>--- conformance-case
      *> id: GR-14_2_3-2
      *> rules: [GR-14.2.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.3 GR2 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "AAA".
       01 B PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
           CALL "SUBPG" USING B A
           DISPLAY A
           DISPLAY B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(3).
       01 B PIC X(3).
       PROCEDURE DIVISION USING A B.
           DISPLAY A
           DISPLAY B
           MOVE "111" TO A
           GOBACK.
       END PROGRAM SUBPG.
       END PROGRAM MAINPG.
