      *>--- conformance-case
      *> id: suite14_sign_condition_operand_control
      *> rules: [2014-SR-8.8.4.1.6.2-1, SR-8.8.4.7.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of suite14-sign-condition-alphanumeric.
      *> §2014:8.8.4.1.6.2 SR1 (§2023:8.8.4.7.3 SR1): the operand of a
      *> sign condition is a numeric data item or an arithmetic
      *> expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W652312D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC S9(3) VALUE 5.
       01  X PIC X(3) VALUE "005".
       PROCEDURE DIVISION.
       MAIN-P.
           IF D IS POSITIVE DISPLAY "POSITIVE" END-IF
           IF D - 7 IS NEGATIVE DISPLAY "NEGATIVE" END-IF
           DISPLAY X
           STOP RUN.
