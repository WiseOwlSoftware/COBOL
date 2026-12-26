      *>--- conformance-case
      *> id: linage-counters-of-two-local-files-of-one-name-85-at-2002
      *> rules: [2002-GR-13.3.4.3-3, 2014-GR-13.4.4.3-3, GR-13.4.5.4-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.4.2.4 GR1: "If the file description entry for a
      *> sequential file contains the LINAGE clause and the EXTERNAL
      *> clause, the LINAGE-COUNTER data item is an external data
      *> item." The two separately compiled programs each describe a
      *> file F with a LINAGE clause and without EXTERNAL, so each has
      *> its own counter. The main program writes two records: its
      *> counter goes from 1 to 3 (§1985:VII.3.7.4 GR9). The called
      *> program opens its own F and finds 1, and 2 after one record.
      *> The main program still finds 3. Fails if the counter is kept
      *> by the name of the file for the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18LA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18LA.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS 5 LINES.
       01  R PIC X(5).
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "MAIN" TO R.
           WRITE R.
           MOVE "MAIN" TO R.
           WRITE R.
           CALL "M18LB".
           MOVE LINAGE-COUNTER TO N.
           MOVE N TO A.
           DISPLAY "MAIN " A.
           CLOSE F.
           STOP RUN.
       END PROGRAM M18LA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18LB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18LB.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS 5 LINES.
       01  R PIC X(5).
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  A PIC X.
       PROCEDURE DIVISION.
       SUB-P.
           OPEN OUTPUT F.
           MOVE LINAGE-COUNTER TO N.
           MOVE N TO A.
           DISPLAY "SUB OPEN " A.
           MOVE "SUB" TO R.
           WRITE R.
           MOVE LINAGE-COUNTER TO N.
           MOVE N TO A.
           DISPLAY "SUB WRITE " A.
           CLOSE F.
       SUB-EXIT.
           EXIT PROGRAM.
       END PROGRAM M18LB.
