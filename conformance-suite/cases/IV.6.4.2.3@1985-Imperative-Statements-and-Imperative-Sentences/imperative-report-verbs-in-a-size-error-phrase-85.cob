      *>--- conformance-case
      *> id: imperative-report-verbs-in-a-size-error-phrase-85
      *> rules: [1985-SR-IV.6.4.2.3.1-p1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.3.1 lists GENERATE, INITIATE, SUPPRESS and
      *> TERMINATE among the imperative verbs, so a statement of each
      *> may stand in the ON SIZE ERROR phrase of ADD 1 TO N, where N
      *> is 9 and has one digit: the phrase is executed and N stays 9.
      *> INITIATE sets LINE-COUNTER to 0. The group D1 is suppressed,
      *> and the SUPPRESS statement inhibits "The adjustment of
      *> LINE-COUNTER" (§1985:XIII.4.6.4 GR3d), so it stays 0; D2 is
      *> presented on line 1. TERMINATE presents the report footing,
      *> whose declarative shows FOOTING. A compiler that leaves a verb
      *> out of its imperative statements refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPREPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "IMPREPT.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 9.
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD  R.
       01  D1 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "ONE".
       01  D2 TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "TWO".
       01  RF-G TYPE IS REPORT FOOTING LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE BEFORE REPORTING D1.
       U1-P.
           ADD 1 TO N
               ON SIZE ERROR
                   SUPPRESS PRINTING
           END-ADD.
       U2 SECTION.
           USE BEFORE REPORTING RF-G.
       U2-P.
           DISPLAY "FOOTING".
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT RPTF.
           ADD 1 TO N
               ON SIZE ERROR
                   INITIATE R
                   GENERATE D1
                   MOVE LINE-COUNTER TO LC-E
                   DISPLAY "D1 AT" LC-E
                   GENERATE D2
                   MOVE LINE-COUNTER TO LC-E
                   DISPLAY "D2 AT" LC-E
                   TERMINATE R
                   DISPLAY "TERMINATED"
           END-ADD.
           CLOSE RPTF.
           STOP RUN.
