      *>--- conformance-case
      *> id: pb7830-function-formal-set-condition-group
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." The conditional variable is the group formal itself.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F03.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "WXYZ".
       01 W-N PIC 9(4) VALUE 7.
       LINKAGE SECTION.
       01 L-X.
          88 L-ON VALUE "YYYY".
          05 L-S PIC X(4).
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       SET L-ON TO TRUE
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F03.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F03(A) TO R
       DISPLAY "A=[" A "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M03.
