      *>--- conformance-case
      *> id: pb7805-function-without-word-receiving-control
      *> rules: [SR-8.4.3.2.3-1, 2002-SR-8.4.2.2.2-1,
      *>    2014-SR-8.4.2.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7805-function-without-word-receiving:
      *> the function-identifier is the sending operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7805FRC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 T PIC X(3).
       PROCEDURE DIVISION.
           MOVE UPPER-CASE (A) TO T
           DISPLAY A " " T
           STOP RUN.
       END PROGRAM PB7805FRC.
