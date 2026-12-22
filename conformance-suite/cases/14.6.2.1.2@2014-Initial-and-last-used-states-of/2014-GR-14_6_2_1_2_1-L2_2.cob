      *>--- conformance-case
      *> id: 2014-GR-14_6_2_1_2_1-L2_2
      *> rules: [2014-GR-14.6.2.1.2.1-L2.2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.2.1.2.1 GRL2.2 (Initial and last-used states of
      *> data). An output test: the program must translate and run at
      *> 2014 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by
      *> inventory-2014 r15 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> draft 2014-GR-14.6.2.1.2.1-L2.2: a function's internal file
      *> connector is not open in its initial state
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNCONN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fnconn.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
       M-P.
           MOVE SPACES TO R
           CLOSE F
           MOVE FS TO R(1:2)
           OPEN OUTPUT F
           MOVE FS TO R(4:2)
           CLOSE F
           GOBACK.
       END FUNCTION FNCONN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNCONM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNCONN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION FNCONN TO X
           DISPLAY "FIRST " X(1:2) " " X(4:2)
           STOP RUN.
       END PROGRAM FNCONM.
