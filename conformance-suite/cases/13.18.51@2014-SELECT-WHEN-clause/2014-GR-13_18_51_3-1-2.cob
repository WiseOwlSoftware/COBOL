      *>--- conformance-case
      *> id: 2014-GR-13_18_51_3-1-2
      *> rules: [2014-GR-13.18.51.3-1]
      *> accept: [2014]
      *> portable: unverified
      *> requires: [2014-A.4.7, 2014-A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:13.18.51.3 GR1 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51WFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d51wff.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
           05  F-A-TXT PIC X(3).
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
           05  F-B-TXT PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  SRC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "Bone" TO SRC
           WRITE FILE F FROM SRC
           DISPLAY "WRITE B " FS
           MOVE "Ztwo" TO SRC
           WRITE FILE F FROM SRC
           DISPLAY "WRITE Z " FS
           CLOSE F
           STOP RUN.
