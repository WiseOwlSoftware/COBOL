      *>--- conformance-case
      *> id: 2014-GR-14_9_47_3-26
      *> rules: [2014-GR-14.9.47.3-26]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.3 GR26 (WRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2RK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RV ASSIGN TO "d2rk.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RV.
       01 RVR PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(10).
       01 BR PIC X(7).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RV.
           MOVE 9999999999 TO RK.
           MOVE "HIGH" TO RVR.
           MOVE "NONE" TO BR.
           WRITE RVR INVALID KEY MOVE "INVALID" TO BR
               NOT INVALID KEY MOVE "VALID" TO BR
           END-WRITE.
           DISPLAY "HIGH=" FS " " BR.
           CLOSE RV.
           STOP RUN.
