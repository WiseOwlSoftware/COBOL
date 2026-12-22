      *>--- conformance-case
      *> id: rv_integer_function_in_char_position
      *> rules: [RV-15.8.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> Control of the refusals of a numeric function as argument of CHAR:
      *> ABS of an integer is an integer function and is accepted there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21ACOSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR(FUNCTION ABS(66)) TO C
           DISPLAY C
           STOP RUN.
