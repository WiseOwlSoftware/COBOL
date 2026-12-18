      *>--- conformance-case
      *> id: 2002-SR-14_7_1_1-2
      *> rules: [2002-SR-14.7.1.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.1 SR2 (Parameters). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-A PIC X(2) VALUE "AB".
          05 WS-B PIC X(3) VALUE "CDE".
       01 WS-NUM PIC 9(3) VALUE 42.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING BY CONTENT WS-GRP WS-NUM
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-ARG PIC X(5).
       01 LK-NUM PIC X(3).
       PROCEDURE DIVISION USING LK-ARG LK-NUM.
           DISPLAY LK-ARG
           DISPLAY LK-NUM
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
