      *>--- conformance-case
      *> id: pb7830-function-formal-validate-status
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." VALIDATE stores in the subject of a VALIDATE-STATUS
      *> clause, here the formal L-X.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F11.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "WXYZ".
       01 W-N PIC 9(4) VALUE 7.
       01 W-V PIC 9(4).
       01 W-VX REDEFINES W-V PIC X(4).
       LINKAGE SECTION.
       01 L-X PIC X(4) VALIDATE-STATUS IS "EROR" WHEN ERROR
          FOR W-V.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       MOVE "ABCD" TO W-VX VALIDATE W-V
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M11.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F11(A) TO R
       DISPLAY "A=[" A "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M11.
