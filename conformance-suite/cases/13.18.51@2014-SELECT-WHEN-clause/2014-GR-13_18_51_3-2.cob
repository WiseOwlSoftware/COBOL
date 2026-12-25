      *>--- conformance-case
      *> id: 2014-GR-13_18_51_3-2
      *> rules: [2014-GR-13.18.51.3-2, GR-13.18.51.4-2,
      *>    2014-SR-13.18.51.2-1, SR-13.18.51.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-27, A.4.8, A.4.13]
      *> source-format: fixed
      *>---
      *> §2014:13.18.51.3 GR2 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51SCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-REC PIC X(4) VALUE "Bxyz".
       PROCEDURE DIVISION.
       MAIN.
           CALL "D51SCT" USING A-REC
           STOP RUN.
       END PROGRAM D51SCS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51SCT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d51scs.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AL1 RECORD CONTAINS 4 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  WS-REC SELECT WHEN WS-IS-A.
           05  WS-KEY PIC X VALUE "B".
               88  WS-IS-A VALUE "A".
           05  WS-TXT PIC X(3) VALUE "xyz".
       LOCAL-STORAGE SECTION.
       01  LS-REC SELECT WHEN LS-IS-A.
           05  LS-KEY PIC X VALUE "B".
               88  LS-IS-A VALUE "A".
           05  LS-TXT PIC X(3) VALUE "xyz".
       LINKAGE SECTION.
       01  LK-REC SELECT WHEN LK-IS-A.
           05  LK-KEY PIC X.
               88  LK-IS-A VALUE "A".
           05  LK-TXT PIC X(3).
       PROCEDURE DIVISION USING LK-REC.
       MAIN.
           OPEN OUTPUT F
           WRITE FILE F FROM WS-REC
           DISPLAY "WRITE WS " FS
           WRITE FILE F FROM LS-REC
           DISPLAY "WRITE LS " FS
           WRITE FILE F FROM LK-REC
           DISPLAY "WRITE LK " FS
           CLOSE F
           OPEN INPUT F
           READ F INTO WS-REC AT END CONTINUE END-READ
           DISPLAY "READ WS " FS " " WS-REC
           READ F INTO LS-REC AT END CONTINUE END-READ
           DISPLAY "READ LS " FS " " LS-REC
           READ F INTO LK-REC AT END CONTINUE END-READ
           DISPLAY "READ LK " FS " " LK-REC
           CLOSE F
           GOBACK.
       END PROGRAM D51SCT.
