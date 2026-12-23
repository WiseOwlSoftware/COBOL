      *>--- conformance-case
      *> id: table21_boolean_of_integer_argument_control
      *> rules: [RV-15.6-T21.7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.7):
      *> "BOOLEAN-OF-INTEGER | Int1, Int2 | Bool | A boolean item
      *> representing the binary value equivalent of the numeric value
      *> in argument-1"
      *> The control of table21_boolean_of_integer_argument_refused: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "1234".
       01 R PIC S9(9)V9(9).
       01 B PIC 1(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(5, 8) TO B
           DISPLAY "OK"
           STOP RUN.
