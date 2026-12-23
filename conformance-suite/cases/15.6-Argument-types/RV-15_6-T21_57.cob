      *>--- conformance-case
      *> id: RV-15_6-T21_57
      *> rules: [RV-15.6-T21.57]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6. The argument types of this row of Table 21. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11L57.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(3) VALUE N"ABD".
       01 N2 PIC N(3) VALUE N"ABC".
       01 R PIC N(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION MIN(N1 N2) TO R
           DISPLAY R
           STOP RUN.
