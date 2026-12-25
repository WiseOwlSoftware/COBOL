      *>--- conformance-case
      *> id: format-one-of-two-records-without-select-when
      *> rules: [2002-SR-13.16.22.2-1, 2014-SR-13.18.24.2-1,
      *>    SR-13.18.24.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: format-each-of-two-records-with-select-when
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.3 SR1 (§2014:13.18.24.2 and §2002:13.16.22.2
      *> the same): "If more than one record description entry is
      *> associated with a file description entry in which the FORMAT
      *> clause is specified, each of these record description entries
      *> shall contain a SELECT WHEN clause."
      *> REC-ONE has the clause, REC-TWO has not (§2023:13.18.51.3 SR2
      *> asks for it too).
      *> Fails if one SELECT WHEN clause for the file is enough.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMT1OF2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMT1OF2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 FORMAT CHARACTER DATA
           RECORD CONTAINS 6 TO 8 CHARACTERS.
       01  REC-ONE SELECT WHEN TYPE-A.
           05 R1-TYPE PIC X.
              88 TYPE-A VALUE "A".
           05 R1-DATA PIC X(5).
<<     01  REC-TWO.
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
