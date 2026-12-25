      *>--- conformance-case
      *> id: format-each-of-two-records-with-select-when
      *> rules: [2002-SR-13.16.22.2-1, 2014-SR-13.18.24.2-1,
      *>    SR-13.18.24.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of format-one-of-two-records-without-select-when:
      *> each of the two record description entries has a SELECT WHEN
      *> clause. The two records written are read back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMT2OF2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMT2OF2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 FORMAT CHARACTER DATA
           RECORD CONTAINS 6 TO 8 CHARACTERS.
       01  REC-ONE SELECT WHEN TYPE-A.
           05 R1-TYPE PIC X.
              88 TYPE-A VALUE "A".
           05 R1-DATA PIC X(5).
       01  REC-TWO SELECT WHEN OTHER.
           05 R2-TYPE PIC X.
           05 R2-DATA PIC X(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AHELLO" TO REC-ONE
           WRITE REC-ONE
           MOVE "BGOODBYE" TO REC-TWO
           WRITE REC-TWO
           CLOSE F1
           OPEN INPUT F1
           READ F1 AT END DISPLAY "END" END-READ
           DISPLAY R1-DATA
           READ F1 AT END DISPLAY "END" END-READ
           DISPLAY R2-DATA
           CLOSE F1
           STOP RUN.
