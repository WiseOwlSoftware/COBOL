      *>--- conformance-case
      *> id: pb7830_function_formal_file_status_no_io
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." The rule is about a receiving operand of a
      *> statement. No statement refers to F, so nothing stores in its
      *> FILE STATUS item, the formal L-X: A keeps AB.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f9.dat" FILE STATUS L-X.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC PIC X(4).
       LINKAGE SECTION.
       01 L-X PIC XX.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           MOVE "DONE" TO L-R
           GOBACK.
       END FUNCTION PB7830F14.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M14.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC XX VALUE "AB".
       01 R PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION PB7830F14(A) TO R
           DISPLAY A " " R
           STOP RUN.
       END PROGRAM PB7830M14.
