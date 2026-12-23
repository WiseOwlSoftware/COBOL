      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-argument-length
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-PROGRAM-ARG-MISMATCH. A parameter of 8 characters whose
      *>   argument has 4 reads the argument with spaces after it, and a
      *>   store reaches the 4 characters of the argument alone. A
      *>   missing argument reads as spaces, and an excess argument is
      *>   ignored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63B4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABCD".
       01 S PIC X(8) VALUE "D14A63C4".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL S USING X.
           DISPLAY "SHORT [" X "]".
           CALL S.
           CALL S USING X X.
           DISPLAY "BACK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63C4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(8).
       PROCEDURE DIVISION USING A.
       S-P.
           DISPLAY "[" A "]".
           MOVE "12345678" TO A.
           GOBACK.
       END PROGRAM D14A63C4.
       END PROGRAM D14A63B4.
