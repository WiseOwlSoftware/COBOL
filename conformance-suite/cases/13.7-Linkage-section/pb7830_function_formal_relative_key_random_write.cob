      *>--- conformance-case
      *> id: pb7830_function_formal_relative_key_random_write
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." A random WRITE takes the record number from the
      *> RELATIVE KEY item: a sending operand. The formal L-X keeps 2.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F15.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       SELECT F ASSIGN TO "f.dat" ORGANIZATION RELATIVE
        ACCESS RANDOM RELATIVE KEY IS L-X.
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
       MOVE "AAAA" TO FR WRITE FR INVALID KEY CONTINUE END-WRITE
       CLOSE F
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F15.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M15.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 2.
       01 A-E PIC ZZZ9.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F15(A) TO R
       MOVE A TO A-E
       DISPLAY "A=[" A-E "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M15.
