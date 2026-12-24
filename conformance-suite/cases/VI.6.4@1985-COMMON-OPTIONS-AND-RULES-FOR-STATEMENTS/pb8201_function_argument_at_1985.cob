      *>--- conformance-case
      *> id: pb8201_function_argument_at_1985
      *> rules: [1985-GR-VI.6.4.2-2, 1985-GR-VI.6.4.2-p3]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB8201. COBOL-85 has no item identification and
      *> no exception conditions: "Division by zero always
      *> terminates the arithmetic operation and always causes a
      *> size error condition" (1985 VI-6.4.2), and with the SIZE
      *> ERROR phrase its imperative statement is executed and the
      *> resultant keeps its value, wherever in the statement the
      *> division stands. From COBOL-2002 a division in a function
      *> argument is not the phrase's:
      *> pb8201_size_error_in_item_identification.
      *> Control: SQRT(4) is no size error (7 + 2 = 9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8201A5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 5.
       01 Z PIC 9(4) VALUE 0.
       01 A PIC 9(4) VALUE 7.
       01 SA PIC X(4).
       PROCEDURE DIVISION.
       MP.
           COMPUTE A = FUNCTION SQRT (N / Z)
             ON SIZE ERROR DISPLAY "ON"
             NOT ON SIZE ERROR DISPLAY "NOT"
           END-COMPUTE
           MOVE A TO SA
           DISPLAY SA.
           COMPUTE A = A + FUNCTION SQRT (N / Z)
             ON SIZE ERROR DISPLAY "ON"
             NOT ON SIZE ERROR DISPLAY "NOT"
           END-COMPUTE
           MOVE A TO SA
           DISPLAY SA.
           COMPUTE A = A + FUNCTION SQRT (N - 1)
             ON SIZE ERROR DISPLAY "ON"
             NOT ON SIZE ERROR DISPLAY "NOT"
           END-COMPUTE
           MOVE A TO SA
           DISPLAY SA.
           STOP RUN.
