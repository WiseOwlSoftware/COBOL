      *>--- conformance-case
      *> id: pb7830-function-formal-set-condition-true
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." §2023:14.9.39.4 GR6: SET condition-name TO TRUE
      *> places the VALUE literal in the conditional variable, here the
      *> formal L-X, which the statement changes without writing its
      *> name (§2023:14.6.7).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "ABCD".
           88 W-ON VALUE "YYYY".
       LINKAGE SECTION.
       01 L-X PIC X(4).
           88 L-ON VALUE "YYYY".
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           SET L-ON TO TRUE
           MOVE W-S TO L-R
           GOBACK.
       END FUNCTION PB7830F01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 R PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION PB7830F01(A) TO R
           DISPLAY A " " R
           STOP RUN.
       END PROGRAM PB7830M01.
