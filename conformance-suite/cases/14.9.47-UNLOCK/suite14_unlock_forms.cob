      *>--- conformance-case
      *> id: suite14_unlock_forms
      *> rules: [FMT-14.9.47.2, 2014-FMT-14.9.43.1, 2002-FMT-14.8.43.1]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:14.9.43.1: UNLOCK file-name-1, with RECORD, with
      *> RECORDS, or with neither.
      *> Each form is executed on an open file, on which no record is
      *> locked: "The presence or absence of any record locks does not
      *> affect the success of the execution of the UNLOCK statement"
      *> (§2014:14.9.43.3 GR1), so each is successful. "The execution
      *> of the UNLOCK statement causes the value of the I-O status of
      *> the file connector referenced by file-name-1 to be updated"
      *> (GR3): the status item holds ** before each statement and 00
      *> after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14UNLFM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s14unlfm.dat"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(5).
       WORKING-STORAGE SECTION.
       01  ST PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ALPHA" TO R
           WRITE R
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "?" END-READ
           MOVE "**" TO ST
           UNLOCK F
           DISPLAY "UNLOCK " ST
           MOVE "**" TO ST
           UNLOCK F RECORD
           DISPLAY "UNLOCK RECORD " ST
           MOVE "**" TO ST
           UNLOCK F RECORDS
           DISPLAY "UNLOCK RECORDS " ST
           DISPLAY R
           CLOSE F
           STOP RUN.
