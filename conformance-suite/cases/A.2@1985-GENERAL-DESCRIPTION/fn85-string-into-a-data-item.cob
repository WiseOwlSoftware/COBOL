      *>--- conformance-case
      *> id: fn85-string-into-a-data-item
      *> rules: [1989-GR-A.2.3-p1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of fn85-function-as-a-string-receiver: the
      *> receiving operand is the data item, and the function is a
      *> sending operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85FI16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-D     PIC X(3) VALUE "xyz".
       PROCEDURE DIVISION.
       P-1.
           STRING FUNCTION UPPER-CASE ("abc") DELIMITED BY SIZE
               INTO WS-D
           DISPLAY "WS-D " WS-D
           STOP RUN.
