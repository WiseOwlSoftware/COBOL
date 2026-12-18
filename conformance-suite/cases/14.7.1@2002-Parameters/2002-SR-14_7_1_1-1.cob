      *>--- conformance-case
      *> id: 2002-SR-14_7_1_1-1
      *> rules: [2002-SR-14.7.1.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.1 SR1 (Parameters). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
           CALL "SUBPGM" USING BY REFERENCE WS-ARG
           DISPLAY WS-ARG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-PARM PIC X(5).
       PROCEDURE DIVISION USING LK-PARM.
           DISPLAY LK-PARM
           MOVE "VWXYZ" TO LK-PARM
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
       END PROGRAM MAINPGM.
