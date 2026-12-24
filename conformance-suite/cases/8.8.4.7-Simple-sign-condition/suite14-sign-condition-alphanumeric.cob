      *>--- conformance-case
      *> id: suite14-sign-condition-alphanumeric
      *> rules: [2014-SR-8.8.4.1.6.2-1, SR-8.8.4.7.3-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_sign_condition_operand_control
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.6.2 SR1: "Arithmetic-expression-1 shall be any
      *> single numeric data item described with a usage other than a
      *> standard floating-point usage, or any form of arithmetic
      *> expression." §2023:8.8.4.7.3 SR1 is the same. X is
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5AF2400.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC S9(3) VALUE 5.
       01  X PIC X(3) VALUE "005".
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF X IS POSITIVE DISPLAY "POSITIVE" END-IF
           IF D - 7 IS NEGATIVE DISPLAY "NEGATIVE" END-IF
           DISPLAY X
           STOP RUN.
