      *>--- conformance-case
      *> id: SR-8_8_4_2_5-p1
      *> rules: [SR-8.8.4.2.5-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-8_8_4_2_5-p1-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.5. A literal compared with an alphanumeric operand is an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2) VALUE "15".
       PROCEDURE DIVISION.
<<         IF 1.5 = X DISPLAY "EQ" ELSE DISPLAY "NE".
           STOP RUN.
