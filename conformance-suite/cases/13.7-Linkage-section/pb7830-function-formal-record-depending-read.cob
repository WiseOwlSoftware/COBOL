      *>--- conformance-case
      *> id: pb7830-function-formal-record-depending-read
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." READ places the number of bytes of the record read
      *> in the DEPENDING ON item of RECORD VARYING, here the formal
      *> L-X.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F09.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       SELECT F ASSIGN TO "f.dat".
       SELECT H ASSIGN TO "f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
          DEPENDING ON L-X.
       01 FR PIC X(8).
       FD H RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
          DEPENDING ON W-N.
       01 HR PIC X(8).
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "WXYZ".
       01 W-N PIC 9(4) VALUE 7.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       MOVE "AAAAAAAA" TO HR MOVE 5 TO W-N
       OPEN OUTPUT H WRITE HR CLOSE H
       OPEN INPUT F READ F AT END CONTINUE END-READ CLOSE F
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F09.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M09.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 3.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F09(A) TO R
       DISPLAY "A=[" A "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M09.
