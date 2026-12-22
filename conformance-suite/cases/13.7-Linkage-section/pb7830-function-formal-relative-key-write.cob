      *>--- conformance-case
      *> id: pb7830-function-formal-relative-key-write
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." A WRITE in sequential access moves the relative
      *> record number to the RELATIVE KEY item (§2023:14.9.51.4 GR29),
      *> here the formal L-X.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       SELECT F ASSIGN TO "f.dat" ORGANIZATION RELATIVE
        ACCESS SEQUENTIAL RELATIVE KEY IS L-X.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(4).
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "WXYZ".
       01 W-N PIC 9(4) VALUE 7.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       OPEN OUTPUT F
       MOVE "AAAA" TO FR WRITE FR
       CLOSE F
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F07.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 77.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F07(A) TO R
       DISPLAY "A=[" A "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M07.
