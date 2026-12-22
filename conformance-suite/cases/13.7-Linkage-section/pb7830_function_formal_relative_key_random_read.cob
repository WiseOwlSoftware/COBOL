      *>--- conformance-case
      *> id: pb7830_function_formal_relative_key_random_read
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." A random READ takes the record number from the
      *> RELATIVE KEY item. The rule that moves a number to it is a
      *> rule of Format 1, the sequential READ (§2023:14.9.30.4 GR25),
      *> in every edition: L-X is a sending operand here and keeps 5.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F16.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       SELECT F ASSIGN TO "f.dat" ORGANIZATION RELATIVE
        ACCESS RANDOM RELATIVE KEY IS L-X.
       SELECT H ASSIGN TO "f.dat" ORGANIZATION RELATIVE
        ACCESS RANDOM RELATIVE KEY IS W-N.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(4).
       FD H.
       01 HR PIC X(4).
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "WXYZ".
       01 W-N PIC 9(4) VALUE 7.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       MOVE 5 TO W-N OPEN OUTPUT H MOVE "AAAA" TO HR WRITE HR
       INVALID KEY CONTINUE END-WRITE CLOSE H
       OPEN INPUT F READ F INVALID KEY CONTINUE END-READ
       CLOSE F
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F16.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M16.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 A-E PIC ZZZ9.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F16(A) TO R
       MOVE A TO A-E
       DISPLAY "A=[" A-E "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M16.
