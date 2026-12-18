      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_4
      *> rules: [2002-SR-14.7.2.2-L3.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SRL3.4 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-RES PIC X(5).
       PROCEDURE DIVISION.
           MOVE SPACES TO W-RES
           CALL "MIDP" USING W-RES
           DISPLAY "[" W-RES "]"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M-RES PIC X ANY LENGTH.
       PROCEDURE DIVISION USING M-RES.
           CALL "SUBP" RETURNING M-RES
           GOBACK.
       END PROGRAM MIDP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE "HELLO" TO L-RES
           GOBACK.
       END PROGRAM SUBP.
